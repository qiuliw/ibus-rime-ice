# ibus-rime-ice

Ubuntu / Debian 开箱即用的 **IBus + Rime + 雾凇拼音（`rime-ice`）** `.deb` 安装包。

## 安装

从 [Releases](../../releases/latest) 下载最新的 `.deb` 后执行：

```bash
sudo apt install ./ibus-rime-ice_*_all.deb
```

- 自动安装 `ibus-rime` 及 Lua / Octagram 插件依赖
- 自动部署方案到 `~/.config/ibus/rime`（保留已有 `*.userdb` 个人词频）
- 默认横向 9 候选、Shift 上屏编码；自动识别 GNOME Wayland / X11
- 若未立即出现 Rime，注销重登一次，或手动运行 `ibus-rime-ice-setup`

## 本地构建

```bash
./build-deb.sh 1.0.1
```

词库与方案来自 [iDvel/rime-ice](https://github.com/iDvel/rime-ice)。
