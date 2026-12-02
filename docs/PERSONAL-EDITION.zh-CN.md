# Megrim 简体中文个人版

- Android／Flutter 界面启用已有简体中文，跟随系统语言，也可在支持每应用语言的 Android 上单独设置。简体中文桌面快捷入口可直接开始记录。
- 构建默认关闭天气查询，不显示新手引导的天气步骤、设置开关、日记详情的气象字段及统计或 PDF 中的气压图。
- 原有天气数据和 JSON/CSV 兼容字段保留，普通日记、症状、用药和记录日期不会因切换而改变。手动地点搜索不是天气查询，仍可联网；经纬度和 Plus Code 可以离线输入。
- 一期 PDF 仍用英文模板，避免中文界面开启后现有 PDF 字体无法绘制中文标题。原始中文内容以 JSON 备份为准。

Android 试用：在 `app` 下运行 `flutter build apk --debug`，使用上游的独立 debug 包名，与原版并存。先在旧版导出 JSON，再在试用版导入；不要为安装试用版卸载原版。

回归：`flutter test test/personal_edition_test.dart`；上游的天气功能测试使用 `flutter test --dart-define=MEGRIM_ENABLE_WEATHER=true`。
