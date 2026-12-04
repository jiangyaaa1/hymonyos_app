# 轻笺设计与实现说明

## 产品形态

本轮按用户最新要求开发原生鸿蒙安装式应用。使用 ArkTS、ArkUI 和 Stage 模型，`installationFree: false`。保留未来提取元服务入口的可能，但当前没有声称已提供元服务发布包。

## 视觉与布局

- 纸张感：米白 `#F8F6F0` 背景、白色内容卡片，避免过多阴影。
- 强调色：森林绿 `#426555` 承担主要操作，暖橙 `#D97557` 用于提示和轻量点缀。
- 分区色：浅绿用于今日与专注，浅紫用于课程，暖米用于生活。
- 页面边距 22vp，主要卡片圆角 24vp，内容卡片 18–22vp。
- 标题 32fp、卡片标题 16–21fp、正文 13–15fp、辅助文字 10–12fp。
- 原生 Tabs 固定底部，五个图标入口；正文使用 Scroll。新增和编辑使用原生 Sheet，日期与时间使用原生选择器。
- 文案保持克制，状态和错误信息明确；空白页提供可执行的第一步。
- 所有图标和插画是本项目 SVG，未引入第三方 UI 运行库或大图包。

辅助文字字号偏小，真机需专门检查系统大字体和低视力使用效果；桌面卡片不显示日记、照片或生活内容。

## 页面交互

| 页面 | 输入与操作 | 输出 |
| --- | --- | --- |
| 今日 | 新建任务、日期/时间、分类、关联课程和项目；完成/撤销；进入专注 | 今天与逾期任务，按完成状态和时间排序；学习统计 |
| 学习 | 创建课程、写笔记、创建问答卡片；翻面与复习反馈；选择文件 | 课程筛选、笔记列表、知识卡片、待复习与资料列表 |
| 小组 | 创建本机项目、添加任务、展开项目任务、完成任务 | 同一份任务进入今日页；项目进度按完成任务比例计算 |
| 生活 | 记录标题、正文、心情、日期与一张照片；收藏地点、标记已去过 | 私密日记列表与地点愿望清单 |
| 我的 | 查看统计、卡片入口说明、隐私、数据说明 | 当前真实统计与版本能力说明 |
| 专注 | 25/45/60 分钟，开始、暂停、继续、结束 | 以结束时间恢复倒计时，用时落库；不会自动把任务标记为完成 |

任务当前使用一个安排日期和时间，没有实现独立的“计划开始 / 提交截止 / 多次提醒”三组时间。项目有单独截止日期。后续增加提醒前需先扩展这一模型。

## 数据与可靠性

- RDB 创建时启用加密；统一 `records(kind, id, payload, updated_at)` 保存不同实体。
- 业务类型包括 task/course/note/project/journal/place/focus/focus_session/attachment/form。
- 当前 JSON 内容存储适合原型规模。复杂检索、多人冲突合并与大规模数据需要迁移成独立业务表，增加 schema 版本与迁移流程。
- 本机项目只有自己；项目任务依靠 `projectId` 关联，不复制个人任务，因此进度与今日状态一致。
- 资料和照片通过用户主动选择的系统 Picker 获取，拷贝到应用私有目录，避免临时 URI 失效后丢失访问能力。
- 仅支持一张日记照片；替换或取消编辑后未引用的附件暂未自动回收，后续需要孤立文件清理。
- 笔记与知识卡片支持编辑、删除；课程和项目当前仅提供创建，不提供重命名和级联删除。地点当前支持创建及已去过切换。
- RDB 写入失败不会显示保存成功；数据库无法打开时显示重试，不把损坏数据静默变为空白空间。
- 专注会话在开始与暂停时写入；运行中按 `endAt - now` 计算剩余时间。跨午夜的整段用时暂归入结束当天；系统时间被手动修改时可能改变剩余时间，后续需补充单调时钟策略。
- 专注记录使用固定会话 ID 幂等写入，避免恢复时重复累计。
- 桌面卡片持久化 formId，页面变更后推送刷新；卡片新建先返回占位，再异步读取数据库。未引用 Preferences 的跨进程缓存。
- 开发版不含导出备份，不应作为唯一的长期资料库。

## 集成接口设计

这些是后续接口契约，当前没有后台服务或可调用的生产 API。

| 接口 | 输入 | 结果与规则 |
| --- | --- | --- |
| `POST /projects` | 名称、目标、截止时间 | 返回项目 ID；当前登录用户成为创建者 |
| `POST /projects/{id}/invitations` | 时效、使用次数 | 返回不可猜测的邀请令牌和邀请链接 |
| `GET /invitations/{token}` | 邀请令牌 | 返回可公开展示的项目及邀请人摘要，不返回共享文件 |
| `POST /invitations/{token}/accept` | 当前账号、确认动作 | 服务端校验时效和权限，幂等建立成员关系 |
| `GET /projects/{id}/changes` | 同步游标 | 返回当前成员有权查看的变更与新游标 |
| `PATCH /tasks/{id}` | 内容、预期版本、客户端操作 ID | 版本匹配才更新；冲突返回可比较的最新内容 |
| `POST /projects/{id}/files` | 用户选中的文件 | 校验成员权限后返回文件记录，下载也需鉴权 |
| `POST /ai/task-draft` | 用户选中的项目说明与成员信息 | 返回结构化草稿；不自动创建任务 |
| `POST /ai/meeting-draft` | 用户主动提交的文字 | 返回纪要和待办草稿；缺失负责人/日期标记待确认 |

碰一碰只分享邀请入口。用户接受系统分享并不代表加入项目，必须在应用中确认且由服务器完成成员写入。私密日记不进入同步负载；私人笔记分享时创建独立共享副本。

## 官方参考

- [原生 ArkTS / Stage 工程](https://developer.huawei.com/consumer/cn/doc/harmonyOS-guides/start-with-ets-stage/)
- [模块配置](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/module-configuration-file/)
- [ArkData RDB](https://developer.huawei.com/consumer/en/doc/harmonyos-references/arkts-apis-data-relationalstore/)
- [FormExtensionAbility](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/js-apis-app-form-formextensionability/)
- [PreviewKit 文件预览](https://developer.huawei.com/consumer/cn/doc/harmonyos-Guides/preview-filepreview/)

SDK 配置和代码根据官方接口资料编写，兼容性以 DevEco Studio 编译与目标设备验证结果为准。

## DevEco Studio 26.0.1 适配

工程和 Hvigor 开发态版本已统一为 `26.0.1`，编译 SDK 改为 `26.0.1`；目标运行版本显式保留 `6.0.0(20)`，最低兼容版本保留 `5.0.0(12)`。ArkUI 页面仍使用 ArkTS 1.0，没有在升级工具链时改写业务逻辑。Windows 打开方法见 [Windows 26.0.1 说明](windows-26.0.1.md)。
