# HarmonyOS SM-2 英语单词智能学习助手（`1-1enWord`）

基于 HarmonyOS ArkTS（客户端）与 Node.js / TypeScript / Supabase（后端 API）构建的英语单词记忆与测试应用，核心集成了 SM-2 间隔重复调度算法、CET-4 / CET-6 词库导入与测验统计组件。

> **English Overview**: A HarmonyOS ArkTS vocabulary learning client (~13.4k SLOC across 78 `.ets` files) paired with a Node.js/TypeScript Supabase API (`api/src/`), implementing SM-2 spaced repetition (`entry/src/main/ets/utils/ReviewAlgorithm.ets`, 445 lines) and built-in CET-4 / CET-6 wordbook importers.

## 系统架构 / Architecture

```mermaid
flowchart LR
    UI["HarmonyOS ArkTS Client (78 .ets files)"] --> SRS["ReviewAlgorithm.ets (SM-2 Scheduler, 445L)"]
    UI --> IMP["CET4/6WordImporter.ets + rawfile/*.json"]
    UI --> COMP["components/ (LearningCard, Quiz, BarChart)"]
    UI --> API["api/src/ (Node.js + TypeScript Express API)"]
    API --> SB["Supabase (Auth / Database)"]
```

## 核心模块与目录 / Key Modules

| 路径 | 说明 |
| --- | --- |
| `entry/src/main/ets/utils/ReviewAlgorithm.ets` | SM-2 间隔重复复习调度实现（445 行） |
| `entry/src/main/ets/interfaces/ReviewAlgorithm.ets` | 复习算法接口定义（61 行） |
| `entry/src/main/ets/dbUtil/CET4WordImporter.ets` / `CET6WordImporter.ets` | 四六级词库解析与本地导入 |
| `entry/src/main/ets/pages/TestPage.ets` | 单词测验页面（680 行，选择/拼写题型） |
| `entry/src/main/ets/components/` | 学习卡片、打卡日历、进度条、柱状图等复用组件 |
| `api/src/` | 后端 Supabase 配置与认证路由/控制器（`auth.routes.ts`、`auth.controller.ts`） |
| `PROJECT_DESIGN_DOCUMENT.md` | 系统架构与设计文档 |

## 运行与配置说明 / Quick Start

1. **客户端**：使用 DevEco Studio 打开仓库根目录，同步 `ohpm` 依赖，配置本地调试签名后在模拟器或真机运行。
2. **后端 API**：
   ```bash
   cd api
   cp .env.example .env   # 填入自己的 SUPABASE_URL 与 SUPABASE_ANON_KEY
   npm install
   npm run build
   npm start
   ```

## 隐私、已知局限与待补充材料

- 本仓库**不包含** `api/.env`、`local.properties`、`oh_modules/`、`node_modules/` 及构建产物。
- `User.ets` 中的默认手机号已替换为占位符 `13800138000`；`AppScope/app.json5` 的 `bundleName` 已替换为 `com.example.enword`。
- 仓库内尚保留早期测试命名文件 `WeatherConstants.ets` 与 `AppConstants1.ets`（未做重构删除）。
- **展示材料待补充**：DevEco Studio 模拟器运行截图（学习页、测验页、统计图）与 `hvigorw assembleHap` 编译输出摘要；Supabase 建表 SQL 尚未随仓提供。

## 后续展望 / Future Work

- 补充 Supabase 数据库 Schema SQL 与 SM-2 调度算法单元测试。
- 清理历史冗余常量文件并补充离线/在线双向同步异常处理。
- 补充真实真机/模拟器运行截图与演示说明。
