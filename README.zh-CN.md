[English](README.md) | [简体中文](README.zh-CN.md)

# Surge 5.0 系列（5.x）Dashboard 修复脚本

为 macOS 上无法打开请求查看器的 Surge 5 用户安装一个独立的 Dashboard。脚本从 Surge 官方补丁包提取原签名 Dashboard，再复制本机 Surge 5 的 `Bugsnag.framework`，补齐独立运行所需的依赖。

针对的问题是 macOS 27.2 系列系统上旧版 Dashboard 在窗口初始化时崩溃，已观察到 `_trailingItemAtDividerIndex:` 异常。本项目不处理增强模式、网络连通性或其他原因导致的启动失败。

这是一个独立请求查看器的兼容方案，**不是官方支持 Surge 5 的补丁，也不修改 Surge 5 自带的 Dashboard**。Surge 主程序菜单中的“请求查看器”仍可能启动旧版并崩溃，请使用下面的独立启动路径。

## 验证范围

已在以下环境中验证：

- Surge 主程序：**5.10.5，build 3350**。
- 系统：**macOS 27.2.1，Apple Silicon（arm64）**。
- 独立 Dashboard：**官方 6.11.0，build 12580**。
- 已验证：请求列表、搜索、请求详情和 HTTP 响应头。

**响应体查看、Intel Mac、其他 Surge 5.x 版本，以及真正的 5.0.0 均未验证。** 项目名称中的“5.0 系列（5.x）”表示目标范围，不代表每个版本都已测试。

## 界面截图

以下为真实应用的局部截图，界面语言为中文，仅展示发送至 `captive.apple.com` 的受控示例请求。侧栏、IP 详情和带有识别信息的响应头已裁除。

### 请求列表

独立查看器已打开，列表仅显示筛选后的示例请求。

![独立 Dashboard 中筛选后的示例请求列表](docs/images/dashboard-requests.png)

### 请求详情

查看选中的受控示例请求，包括请求头和查询参数。

![受控示例请求的详情](docs/images/dashboard-request-details.png)

### HTTP 响应头

查看该示例请求的 HTTP 响应头。

![受控示例请求的 HTTP 响应头](docs/images/dashboard-response-headers.png)

## 安装

需要本机已安装 Surge 5，并能通过 HTTPS 访问 Surge 官方下载地址。获取项目并执行：

```bash
git clone https://github.com/XF-FS/surge5-dashboard-fix.git
cd surge5-dashboard-fix
bash install.sh
```

默认读取 `/Applications/Surge.app`，安装到 `~/Applications/Surge 5 Dashboard`。也可以指定两个路径：

```bash
bash install.sh "/Applications/Surge.app" "$HOME/Applications/Surge 5 Dashboard"
```

命令格式：

```text
bash install.sh [Surge.app路径] [安装目录]
```

安装过程不使用 `sudo`，也不会自动启动 Dashboard。重复执行会复用完整、有效且版本相同的安装；遇到同名冲突时不会覆盖已有文件。

## 启动

保持 Surge 主程序运行。默认安装完成后执行：

```bash
open "$HOME/Applications/Surge 5 Dashboard/Surge Dashboard.app"
```

如果指定了其他安装目录，请将路径改为该目录下的 `Surge Dashboard.app`。请使用完整路径启动，避免按应用名称打开 Surge 自带的旧版查看器。

安装目录结构如下：

```text
Surge 5 Dashboard/
├── Surge Dashboard.app -> Contents/Applications/Surge Dashboard.app
└── Contents/
    ├── Applications/
    │   └── Surge Dashboard.app
    └── Frameworks/
        └── Bugsnag.framework
```

根目录中的启动入口是相对符号链接。Dashboard 和依赖都保存在独立安装目录内。

## 脚本做了什么

1. 通过 HTTPS 下载[官方 Surge Dashboard Patcher 压缩包](https://dl.nssurge.com/mac/Surge-Dashboard-Patcher-27.2.zip)。
2. 校验压缩包 SHA-256，并核验相关组件的官方签名。
3. 提取包内的 `Surge Dashboard Patcher.app/Contents/Resources/Surge Dashboard.zip`，**不运行 Patcher 本体**。
4. 将未修改的 Dashboard 与本机 Surge 5 的 `Bugsnag.framework` 复制到独立目录，并创建启动链接。

锁定的官方压缩包 SHA-256 为：

```text
d91e8f2a9e67a6248ded5c44989b4bf0f5dfc7481e9af36201b57a58f37f6d8a
```

如果官方替换了下载内容，脚本会因校验不匹配而停止，需要先核对新包。脚本不会修改 Surge 主应用、许可、配置或抓包设置，也不修改或重新签名 Dashboard 二进制。

## 回退与卸载

退出独立 Dashboard 后，将整个安装目录移到废纸篓即可。默认目录为 `~/Applications/Surge 5 Dashboard`。

不要删除 `/Applications/Surge.app` 内的 Dashboard 或其他组件。删除本项目的脚本目录不会自动删除已安装的独立 Dashboard；卸载独立 Dashboard 也不会删除项目目录或 Surge 配置。

## 来源与许可

- [官方 Dashboard 崩溃说明与 Patcher 使用范围](https://kb.nssurge.com/surge-knowledge-base/faq/mac-dashboard-crash)：官方 Patcher 仅支持 Surge Mac 6。
- [Surge Terms and End User License Agreement](https://www.nssurge.com/legal/terms/)。

本仓库包含自行编写的脚本、文档和界面截图，不包含或分发 Surge、Dashboard、Patcher、Bugsnag 等厂商程序或二进制。MIT 许可仅适用于本仓库自行编写的代码；Surge 和第三方组件仍遵循各自许可。脚本不授予任何新版本使用权，也没有官方背书，不能保证不存在许可争议。
