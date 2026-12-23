# HarmonyOS SM-2 Vocabulary Learning Assistant (`1-1enWord`)

基于 HarmonyOS ArkTS 的英语单词智能学习助手（集成 SM-2 间隔重复算法思路与 `api/` 后端接口）。

## 目录结构

- `entry/`：HarmonyOS 客户端页面、模型、服务与内置词库（CET-4 / CET-6）
- `AppScope/`：应用级配置与资源（已使用占位 `bundleName`）
- `api/`：Node.js / TypeScript + Supabase 后端源码（`api/src/`、`package.json`、`tsconfig.json`）
- `PROJECT_DESIGN_DOCUMENT.md`：项目设计说明文档

## 隐私与环境说明

- 本仓库**不包含** `api/.env`、`local.properties`、`node_modules/`、`oh_modules/` 及构建产物。
- `User.ets` 中的默认手机号已替换为示例占位符 `13800138000`。
- 运行前请通过 DevEco Studio 打开并配置本地签名，并在 `api/` 下自行提供 `.env`。

## 后续展望

- 补充 `api/.env.example` 与 Supabase 表结构 SQL。
- 完善 SM-2 复习调度单元测试与离线缓存同步机制。
- 增加真机/模拟器运行截图与演示视频链接。
