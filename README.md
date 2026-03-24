# Capture App (Flutter MVP)

一个可运行的「生活灵感捕捉」MVP，强调 **3 秒记录 + 本地优先 + 快速回顾**。

## 当前已实现

- 快速记录灵感（文本 + `#tag` 自动提取）
- 本地持久化（`SharedPreferences`，重启不丢）
- 首页搜索（按正文和标签）
- 收藏筛选（全部 / 仅收藏）
- 灵感详情（查看、编辑、删除、收藏）
- 每日回顾（当日推荐 3 条历史灵感）
- 设置页一键硬删除（本地数据清空）

## 目录

```text
lib/
  main.dart
  models/spark_note.dart
  services/local_spark_store.dart
  screens/
    home_screen.dart
    spark_detail_screen.dart
    daily_review_screen.dart
    settings_screen.dart
```

## 启动方式

1. 安装 Flutter SDK（建议 stable）
2. 安装依赖：

```bash
flutter pub get
```

3. 运行：

```bash
flutter run
```

4. 测试：

```bash
flutter test
```

## AI 构建 Prompt（可直接复制）

你是资深 Flutter 产品工程师。请基于已有的 Capture App 继续迭代，并遵守以下要求：

1. 产品目标
- 用最短路径记录生活灵感，记录动作不超过 3 秒。
- 强化“记录 -> 整理 -> 回顾 -> 复用”的闭环。

2. 体验要求
- 首屏直接可输入，避免多层跳转。
- 每个操作都要有反馈（成功、失败、加载中）。
- 保持极简视觉，不新增复杂导航层级。

3. 技术要求
- 延续 Local-First 架构，服务层统一管理数据。
- 数据模型必须可序列化，兼容后续云同步。
- 新功能必须附最小可用测试（Widget 或单元测试）。
- 禁止破坏现有功能：记录、搜索、收藏、详情、每日回顾、硬删除。

4. 本轮输出格式
- 先给「变更摘要」（不超过 8 条）
- 再给「代码 diff」
- 最后给「验证步骤」和「回滚方案」

5. 本轮待实现优先级（示例）
- P0：语音记录入口（先做 UI 占位与接口抽象）
- P0：灵感导出 JSON
- P1：标签管理页（重命名/删除标签）
- P1：回顾卡片增加“为什么推荐”文案

请直接输出可执行改动，不要只给建议。
