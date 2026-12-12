<div align="center">
  <img src="public/cat-logo.png" alt="Cat Clash 小蓝猫" width="120" />
  <h1>Cat Clash Linux Web</h1>
  <p>轻量、便携的 Linux 代理管理面板，基于 Mihomo 内核。</p>
  <p>
    <a href="https://github.com/qia7767/cat-clash-Linux-web/releases">下载发行版</a> ·
    <a href="#快速开始">快速开始</a> ·
    <a href="#配置说明">配置说明</a> ·
    <a href="#从源码运行">从源码运行</a>
  </p>
</div>

## 界面预览

![Cat Clash Linux Web 概览页面](docs/overview.png)

## 功能

- **便携运行**：Linux x86_64 发行包包含 Node.js、Mihomo 和依赖，无需系统安装 Node.js 或 npm。配置和运行数据保存在程序目录中。
- **配置管理**：导入 Clash YAML 文件或 HTTPS 订阅，支持更新、切换和删除；没有配置时也可以直连模式启动内核。
- **代理控制**：切换规则、全局和直连模式，选择策略组和节点，测试节点延迟。
- **连接与规则**：查看活动连接、流量、速率、链路和规则，搜索并关闭连接；已关闭记录保留在当前页面。
- **多语言**：支持简体中文和英文，每个浏览器可以保存自己的语言偏好。

## 快速开始

### 1. 下载并解压

从 [Releases](https://github.com/qia7767/cat-clash-Linux-web/releases) 下载 `cat-clashLinuxweb-linux-x64.tar.gz`：

```bash
tar -xzf cat-clashLinuxweb-linux-x64.tar.gz
cd cat-clashLinuxweb
```

发行包适用于 **Linux x86_64**，已在 Ubuntu 22.04 测试。其他发行版需要兼容包内 Node.js 所需的系统库。

### 2. 设置密码并启动

```bash
mkdir -p runtime
chmod 700 runtime
umask 077
printf '%s' '替换成你的管理密码' > runtime/web-password
./start.sh
```

在浏览器访问 `http://Linux机器IP:8787`，输入管理密码。`start.sh` 在前台运行，按 `Ctrl+C` 可停止。

> 密码文件存在但为空时，网页无需登录；文件不存在时，管理器不会启动。关闭登录后，能访问管理端口的设备都可以控制程序。

### 3. 管理进程

```bash
./stop.sh       # 停止当前目录的管理器
./restart.sh    # 停止后在后台启动管理器
```

`restart.sh` 的输出记录在 `runtime/manager.log`。停止或重启管理器时，它启动的内核也会停止；需要时可在网页中重新启动内核。

## 配置说明

程序设置集中在项目根目录的 [`settings.json`](settings.json)：

| 设置 | 默认值 | 说明 |
| --- | --- | --- |
| `web.host` | `0.0.0.0` | 网页管理器监听地址 |
| `web.port` | `8787` | 网页管理端口 |
| `web.password_file` | `runtime/web-password` | 网页管理密码文件 |
| `core.controller_host` | `0.0.0.0` | Mihomo 控制接口监听地址 |
| `core.controller_port` | `19090` | Mihomo 控制接口端口 |
| `core.mixed_port` | `7893` | HTTP / SOCKS 混合代理端口 |
| `core.allow_lan` | `false` | 是否允许局域网设备使用代理端口 |
| `ui.language` | `zh-CN` | 默认语言，可设为 `zh-CN` 或 `en` |

修改配置文件后重启管理器。网页中的代理监听设置会写回该文件；浏览器里手动选择的语言优先于默认语言。`CLASH_WEB_HOST`、`CLASH_WEB_PORT`、`CLASH_CONTROLLER_PORT` 和 `CLASH_WEB_PASSWORD` 环境变量优先于文件中的相应设置。

控制接口使用 `runtime/controller-secret` 中自动生成的密钥，通过 `Authorization: Bearer <密钥>` 验证。控制接口与代理端口的局域网设置相互独立；将 `core.controller_host` 设为 `127.0.0.1` 可限制为本机访问。

**网页和控制接口默认使用 HTTP，不加密密码或订阅内容。**请在可信网络中使用；跨网络访问时可使用 SSH 隧道或 HTTPS 反向代理，并按需限制防火墙。

## 数据与连接记录

`runtime/` 保存导入的配置、订阅信息、密码文件、控制密钥和运行日志。迁移时复制整个程序目录，并妥善保管该目录。

连接页面每两秒刷新一次。已关闭记录最多保留 500 条，仅保存在当前页面；刷新或关闭页面后会清空，未打开连接页面期间结束的连接无法记录。

## 从源码运行

源码仓库不包含 Node.js、Mihomo 二进制或 npm 依赖。在 Linux x86_64 上准备 Node.js 20 或更高版本，并将 Linux x86_64 版 Mihomo 放到 `bin/mihomo-linux-amd64`：

```bash
npm ci
chmod +x bin/mihomo-linux-amd64
mkdir -p runtime
chmod 700 runtime
umask 077
printf '%s' '替换成你的管理密码' > runtime/web-password
node server.js
```

如需开箱即用的便携目录，请使用发行包。

## 当前范围

目前支持 Clash YAML 文件和 HTTPS 订阅，不支持通用订阅自动转换。系统代理、TUN 管理和开机自启尚未集成。

## 来源与致谢

网页管理器基于本地参考项目 `clash-web-manager`；小蓝猫图标来自 [Cat Clash](https://github.com/qia7767/cat-clash-verge-portable)，代理内核使用 [Mihomo](https://github.com/MetaCubeX/mihomo)。第三方组件与许可信息见 [THIRD_PARTY.md](THIRD_PARTY.md)。
