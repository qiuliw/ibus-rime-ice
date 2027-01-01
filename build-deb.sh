#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-1.0.0}"
RIME_SRC="${2:-}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

PKG_DIR="${WORK_DIR}/ibus-rime-ice_${VERSION}_all"
mkdir -p "${PKG_DIR}/DEBIAN" "${PKG_DIR}/usr/share/ibus-rime-ice" "${PKG_DIR}/usr/local/bin"

if [ -z "${RIME_SRC}" ]; then
  git clone --depth 1 https://github.com/iDvel/rime-ice.git "${WORK_DIR}/rime-ice"
  RIME_SRC="${WORK_DIR}/rime-ice"
fi

# Copy rime-ice data, excluding git/build/personal files
for item in "${RIME_SRC}"/*; do
  name="$(basename "${item}")"
  case "${name}" in
    .git|build|sync|*.userdb|installation.yaml|user.yaml|*.bak) continue ;;
  esac
  cp -a "${item}" "${PKG_DIR}/usr/share/ibus-rime-ice/"
done

# Apply custom config and setup script
cp -a "${ROOT_DIR}/default.custom.yaml" "${PKG_DIR}/usr/share/ibus-rime-ice/default.custom.yaml"
install -m 0755 "${ROOT_DIR}/ibus-rime-ice-setup" "${PKG_DIR}/usr/local/bin/ibus-rime-ice-setup"

cat > "${PKG_DIR}/DEBIAN/postinst" <<'EOF'
#!/usr/bin/env bash
set -e

if [ "$1" = "configure" ] && [ -n "${SUDO_USER:-}" ] && [ "${SUDO_USER}" != "root" ]; then
  USER_HOME=$(getent passwd "${SUDO_USER}" | cut -d: -f6)
  USER_UID=$(id -u "${SUDO_USER}")
  if [ -n "${USER_HOME}" ] && [ -d "${USER_HOME}" ]; then
    RIME_DIR="${USER_HOME}/.config/ibus/rime"
    mkdir -p "${RIME_DIR}"
    cp -a /usr/share/ibus-rime-ice/. "${RIME_DIR}/"
    chown -R "${SUDO_USER}:${SUDO_USER}" "${USER_HOME}/.config/ibus"
    if [ -S "/run/user/${USER_UID}/bus" ]; then
      su - "${SUDO_USER}" -c "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/${USER_UID}/bus /usr/local/bin/ibus-rime-ice-setup" || true
    else
      su - "${SUDO_USER}" -c "/usr/local/bin/ibus-rime-ice-setup" || true
    fi
  fi
fi
exit 0
EOF
chmod 0755 "${PKG_DIR}/DEBIAN/postinst"

INSTALLED_KB=$(du -sk "${PKG_DIR}" | awk '{print $1}')
cat > "${PKG_DIR}/DEBIAN/control" <<EOF
Package: ibus-rime-ice
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: all
Installed-Size: ${INSTALLED_KB}
Depends: ibus, ibus-rime, librime-plugin-lua, librime-plugin-octagram, im-config
Maintainer: ibus-rime-ice <noreply@localhost>
Description: IBus Rime with rime-ice (Wusong Pinyin) schema and configuration
 Pre-configured IBus Rime input method bundle using the rime-ice (Wusong Pinyin)
 schema with horizontal 9-candidate menu and Shift commit_code settings.
EOF

OUT_DEB="${ROOT_DIR}/ibus-rime-ice_${VERSION}_all.deb"
dpkg-deb --root-owner-group -Zxz --build "${PKG_DIR}" "${OUT_DEB}"
echo "Built: ${OUT_DEB}"
