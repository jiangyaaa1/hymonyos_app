# Windows / DevEco Studio 26.0.1

## 本次配置变更

| 位置 | 字段 | 当前值 |
| --- | --- | --- |
| 根目录 `build-profile.json5` | `compileSdkVersion` | `26.0.1` |
| 根目录 `build-profile.json5` | `targetSdkVersion` | `6.0.0(20)`，保留原有应用目标行为 |
| 根目录 `build-profile.json5` | `compatibleSdkVersion` | `5.0.0(12)`，保留原最低兼容版本 |
| 根目录 `oh-package.json5` | `modelVersion` | `26.0.1` |
| `hvigor/hvigor-config.json5` | `modelVersion` | `26.0.1` |
| `entry/build-profile.json5` | `buildOption.arkOptions.arkTSVersion` | `1.0`，当前 ArkUI 代码使用的语言配置 |

官方配套文档注明，DevEco Studio 26.0.1 Beta1（26.0.1.290）对应 SDK 26.0.1、modelVersion 26.0.1、Hvigor 6.26.20。不要把 modelVersion 写成 Hvigor 的 6.26.20，也不要把 SDK 写成 26.0.1(20)。

[官方配套关系](https://developer.huawei.com/consumer/cn/doc/harmonyos-releases/deveco-studio-new-features-2601/)

## 打开工程

1. 下载新版源码 ZIP，用 Windows 的「全部解压缩」解压到一个新目录，例如 `D:\HarmonyProjects\qingjian-26`，避免混入旧工程缓存。
2. 解压后找到内层 `qingjian` 文件夹，确认它下面直接有 `AppScope`、`entry`、`hvigor` 和 `build-profile.json5`。
3. 在 DevEco Studio 欢迎页选择 **Open**，打开这个 `qingjian` 文件夹。不要打开 ZIP，也不要只打开 `entry`。
4. 在 **Help → About DevEco Studio** 核对 IDE 版本；在 **Help → About HarmonyOS SDK** 核对配套 SDK 版本。
5. 等待自动同步；如果右上角出现 **Sync Now**，点击并等待完成。使用 IDE 自带的工具链，无需安装 Linux、Python 或 Node.js 来构建应用。
6. 使用 IDE 的构建操作编译 `entry` 模块。暂不连接手机也可以先检查源码编译；连接真机运行还需要设备与签名配置。

工程没有提供或覆盖 `local.properties`、`.idea`、`.sign` 和个人证书，Windows 的本机 SDK 路径与签名由你的 IDE 管理。原配置备份只保存在当前工作区 `backups/before-deveco-26.0.1.zip`，不包含在新源码包里。

## 如果仍然失败

Windows 也有 Build 错误窗口。打开 IDE 底部的 **Build**，选中失败任务并展开输出，找到**最先出现的具体错误**：

- SDK/version 错误：请保留包含版本号的整行。
- ArkTSCheck 错误：请保留文件路径、行号、错误编号与错误说明。
- 签名/设备错误：这与 ArkTS 源码编译是不同阶段，按对应错误处理。

可以选中错误文本复制，或把该窗口截图发到当前对话。只发最后一行 `BUILD FAILED` 无法定位是哪一个文件或配置失败。

## 验证边界

当前已完成配套版本核对、配置修改和本地静态检查；未在 Windows / DevEco Studio 26.0.1 中实编译，不能承诺已经解决所有编译错误。收到具体 Build 错误后，才能继续逐条修正源码或本机环境问题。
