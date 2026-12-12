# Cat ClashLinuxweb

Linux x86_64 便携网页管理器，基于 clash-web-manager，使用 Mihomo 内核。发行包自带 Linux Node.js、Mihomo 与依赖，无需安装 Node.js 或 npm；源码仓库不包含这些运行时二进制。已在 Ubuntu 22.04 x86_64 测试；其他发行版需兼容其 glibc 和系统库。

## 启动

解压发行包，进入目录，设置管理密码后运行：

```sh
mkdir -p runtime
chmod 700 runtime
umask 077
printf '%s' '替换为自己的强密码' > runtime/web-password
./start.sh
```

浏览器访问 `http://Linux机器IP:8787`。也可通过 `CLASH_WEB_PASSWORD` 环境变量设置密码，它优先于密码文件。密码文件存在但为空时无需登录；密码文件不存在时程序拒绝启动。`./start.sh` 前台运行，按 Ctrl+C 停止；`./stop.sh` 停止当前目录的管理器；`./restart.sh` 停止后在后台启动，日志写入 `runtime/manager.log`。停止或重启管理器也会停止它启动的内核。迁移时复制整个目录；`runtime/` 包含订阅地址、配置和密码，应妥善保护。

默认管理端口 8787，控制接口默认监听所有 IPv4 地址的 19090，代理混合端口 7893 且默认不允许局域网代理。管理端口、监听地址和控制端口可分别用 `CLASH_WEB_PORT`、`CLASH_WEB_HOST`、`CLASH_CONTROLLER_PORT` 设置。HTTP 不加密密码或订阅内容，应仅用于可信网络，远程访问请使用 SSH 隧道或 HTTPS 反向代理。

支持 Clash YAML 文件与 HTTPS 订阅、配置切换、内核启停、模式和策略选择、连接和规则查看。未整合系统代理、TUN 管理及开机自启；管理进程退出时会停止其启动的内核。订阅需为 Clash YAML，不支持通用订阅转换。

使用 Mihomo v1.19.34 和 Node.js v24.23.0。内核取自虚拟机上参考 Cat Clash 项目构建所用的 Linux sidecar。

没有导入配置时也可以启动内核，此时使用默认直连规则；导入配置后可切换到所需配置。删除当前配置时，运行中的内核会切换到剩余配置或默认直连配置。

## 统一设置

项目根目录的 `settings.json` 集中设置管理监听、密码文件位置、内核端口和默认语言。相对路径以项目目录为准。修改此文件后重启管理程序；网页上的代理监听设置会写回此文件。

`ui.language` 支持 `zh-CN` 和 `en`，只对未保存语言偏好的浏览器生效；网页中选择语言后，浏览器自己的选择优先。`CLASH_WEB_HOST`、`CLASH_WEB_PORT`、`CLASH_CONTROLLER_PORT` 和 `CLASH_WEB_PASSWORD` 环境变量优先于文件。设置 `CLASH_WEB_PASSWORD` 为空，或将指定的密码文件清空，会关闭网页登录；所有能够连接管理端口的人都能控制代理。

如果 `settings.json` 不存在，程序会按默认设置创建该文件。

连接页面在显示时每两秒刷新，展示内核累计上传和下载、连接流量与采样速率，可搜索或关闭单条及全部连接。已关闭记录最多保留 500 条，仅保存在当前页面内，刷新或关闭页面后清空；未打开连接页面期间结束的连接无法记录。

控制接口地址由 `core.controller_host` 设置，默认 `0.0.0.0`，仅本机访问可设为 `127.0.0.1`。控制接口使用 `runtime/controller-secret` 中的密钥（HTTP `Authorization: Bearer <密钥>`）；网页管理密码与此密钥是两回事。控制接口使用 HTTP，请限制于可信网络或使用安全隧道。代理端口的局域网开关 `core.allow_lan` 与控制接口设置互相独立。

## 从源码运行

源码仓库不包含 Node.js、Mihomo 二进制或 npm 依赖。在 Linux x86_64 上准备 Node.js 20 或更高版本，执行 `npm ci`，将 Linux x86_64 版 Mihomo 放在 `bin/mihomo-linux-amd64` 并赋予执行权限。准备好 `runtime/web-password` 后，可运行 `CLASH_WEB_PASSWORD=你的密码 node server.js`。需要完整便携目录时，请使用发行包。

## 来源

网页管理器基于本地参考项目 clash-web-manager；小蓝猫图标来自 [Cat Clash](https://github.com/qia7767/cat-clash-verge-portable)。内核为 [Mihomo](https://github.com/MetaCubeX/mihomo)，Node.js 和其他依赖各自适用其许可证。GeoIP 数据包含 MaxMind 创建的 GeoLite2 数据，详见 [MaxMind](https://www.maxmind.com/)。
