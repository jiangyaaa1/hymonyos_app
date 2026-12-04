# 轻笺 · 原生鸿蒙应用

让每一天，有条不紊。帮助同学安排今天、整理学习、规划小组项目，也留下一点生活。

这是 **HarmonyOS 原生安装式应用**，采用 **ArkTS + ArkUI + Stage 模型**，不是网页、WebView 或 Android 工程。项目位于 `/home/jhh/create/qingjian`。

![轻笺界面设计示意](docs/design-preview.png)

> 图片是按原生页面设计绘制的示意图，使用示例内容，不是真机截图。实际应用首次打开为空白个人空间，不自动写入示例日记、成员或任务。

## 当前交付

| 范围 | 状态 |
| --- | --- |
| 今日 / 学习 / 小组 / 生活 / 我的 | 已写入原生页面源码 |
| 任务创建、编辑、删除、完成、课程与项目关联 | 已实现本地逻辑 |
| 课程创建、笔记、知识卡片、复习日期 | 已实现本地逻辑 |
| 项目创建、项目任务、进度 | 已实现本地逻辑；当前只有自己 |
| 私密日记、单张照片、地点愿望清单 | 已实现本地逻辑 |
| 专注开始、暂停、恢复、结束、用时统计 | 已实现本地逻辑；跨页面按结束时间恢复 |
| 资料导入到应用私有目录 | 已接入系统文件选择器，待真机验证 |
| 图片 / 文件预览 | 已接入 PreviewKit；先判断系统是否支持该格式 |
| 桌面「今日轻笺」卡片 | 已提供 FormExtensionAbility、配置和任务变更刷新代码，待真机验证 |
| 本地存储 | ArkData RDB，加密创建，记录按 kind/id 隔离 |
| 多人同步、账号、成员权限、碰一碰 | 未实现；界面明确提示需接入服务 |
| AI 拆解 / 会议纪要 | 未实现；界面明确提示尚未配置 |
| 系统定时提醒 / 专注结束提醒 | 未实现，不以后台 JS 定时器代替系统提醒 |
| 个人数据导出恢复 | 未实现；页面明确说明卸载风险 |

当前版本无网络权限，不会自动上传日记、照片、任务或资料。没有伪造在线成员、AI 回答、邀请成功或云端同步结果。

## 在 DevEco Studio 中打开

1. 本版本适配 **Windows 上的 DevEco Studio 26.0.1**，使用随 IDE 提供的 **HarmonyOS SDK 26.0.1**。工程与 Hvigor 的 `modelVersion` 都设为 `26.0.1`，`compileSdkVersion` 为 `26.0.1`。
2. 选择打开现有项目，选中含有根目录 `build-profile.json5` 的文件夹，让 IDE 同步工程。Hvigor 和 SDK 由 DevEco Studio 提供，工程没有绑定 Linux 路径或签名证书。Windows 具体操作见 [Windows 26.0.1 打开说明](docs/windows-26.0.1.md)。
3. 如果 IDE 提示升级工程模型，使用 IDE 提供的迁移功能，并保留 `runtimeOS: HarmonyOS` 与 ArkTS/Stage 配置。先不要改为元服务。
4. 在项目签名配置中，为自己的开发者账号和测试设备配置签名。当前 `signingConfigs` 为空，不包含任何证书或账号密钥。`com.qingjian.campus` 是开发用包名，正式发布时换成自己的唯一包名。
5. 先在模拟器检查首页、编辑弹层、学习和生活页面，再在鸿蒙手机验证文件选择、照片、持久化和桌面卡片。
6. 真机运行后，在桌面长按轻笺图标，按设备系统提供的卡片入口添加「今日轻笺」。

**本次执行环境没有 DevEco Studio、HarmonyOS SDK、Hvigor 或 hdc，尚未进行 ArkTS 编译、HAP 打包、签名或真机运行。**下面的脚本只做有限的静态与业务验证，不能替代鸿蒙编译器。

此次只升级编译工具链：显式保留 `targetSdkVersion: 6.0.0(20)` 和 `compatibleSdkVersion: 5.0.0(12)`，没有把最低可运行的手机系统提升到 26.0.1。ArkUI 页面继续使用 ArkTS 1.0 编译配置。没有用户的 Build 错误输出，不能认定这就是原始报错的全部原因。

## 可在当前环境运行的检查

```bash
cd /home/jhh/create/qingjian
python3 tools/check_project.py
node tools/test_domain.js
```

- 配置 JSON、媒体资源、相对 import、路由页面、Ability 与桌面卡片入口是否齐全。
- SVG 是否有效；工程是否保持原生安装式应用、是否未申请网络权限。
- 执行源码中的 SQL，检查参数绑定、同 ID 的不同类型隔离、更新与删除。
- 对实际业务函数做小范围类型擦除后执行，验证日期、逾期任务排序、项目进度、复习安排、专注剩余时间。该脚本不是 ArkTS 语法编译器。

## 目录职责

| 路径 | 用途 |
| --- | --- |
| `AppScope/` | 应用名、图标、包名、版本 |
| `entry/src/main/module.json5` | 安装式应用、主 Ability、桌面卡片声明 |
| `entry/src/main/ets/pages/Index.ets` | 五页导航、编辑弹层、数据读写与页面交互 |
| `entry/src/main/ets/pages/Focus.ets` | 专注计时与中断恢复 |
| `entry/src/main/ets/views/` | 五个业务页面 |
| `entry/src/main/ets/components/` | 标题、标签、空状态、任务行等复用组件 |
| `entry/src/main/ets/model/` | 数据实体 |
| `entry/src/main/ets/data/` | 本地 RDB 存储 |
| `entry/src/main/ets/services/` | 文件、照片与卡片服务 |
| `entry/src/main/ets/cards/` | 桌面卡片视图与生命周期 |
| `entry/src/main/ets/common/` | 主题、日期与业务规则 |
| `docs/` | 设计规范、功能边界、演示流程、预览图 |
| `tools/` | 检查、测试、矢量资源和设计示意图生成 |

## 后续接入顺序

1. 使用实际安装的 SDK 完成编译与真机校正。
2. 接入系统提醒、完整备份恢复；验证通知拒绝、重启、锁屏与时间变更。
3. 完成账号及小组服务，再接入双机任务同步、权限校验与离线冲突处理。
4. 基于有时效的邀请令牌接入碰一碰，同时保留二维码和链接；以服务端成员写入成功为加入标准。
5. 通过服务端调用 AI，先预览、编辑、确认后写入任务；密钥不放客户端。

详细规则见 [设计与实现说明](docs/design.md) 和 [真机验收清单](docs/device-checklist.md)。
