# ibus-rime-ice

开箱即用的 Ubuntu / Debian **IBus + Rime + 雾凇拼音（`rime-ice`）** `.deb` 安装包。

## 安装

从 [Releases](../../releases/latest) 下载 `ibus-rime-ice_*_all.deb` 后执行：

```bash
sudo apt install ./ibus-rime-ice_1.0.0_all.deb
```

安装后会自动完成：
1. 拉齐依赖：`ibus`、`ibus-rime`、`librime-plugin-lua`、`librime-plugin-octagram`、`im-config`
2. 部署雾凇拼音方案与词库到 `~/.config/ibus/rime`（保留已有 `*.userdb` 个人词频库）
3. 启用横向 9 候选与 Shift 上屏编码（`default.custom.yaml`）
4. 自动检测桌面环境：GNOME Wayland 下走原生 IBus（避免 `im-config` 强设 `GTK_IM_MODULE=ibus` 导致回车/退格失效），X11 下自动启用 `im-config -n ibus`，并添加 Rime 输入源

> 如果切换输入法里未立即出现 Rime，注销重新登录一次即可；也可随时手动运行 `ibus-rime-ice-setup` 重新部署。

## 从源码构建

```bash
./build-deb.sh 1.0.0
```

如需使用本地已有的 `rime-ice` 目录：

```bash
./build-deb.sh 1.0.0 /path/to/rime-ice
```

## 致谢

- 词库与方案来自 [iDvel/rime-ice](https://github.com/iDvel/rime-ice)
