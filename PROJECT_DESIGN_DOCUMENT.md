# 项目设计文档：基于鸿蒙的英语单词智能学习助手

**版本历史**
| 版本 | 日期 | 修改人 | 说明 |
| :--- | :--- | :--- | :--- |
| V1.0 | 2026-01-09 | 开发团队 | 初始版本发布 |

---

## 目录
1. [需求分析](#1-需求分析)
2. [详细设计](#2-详细设计)
3. [测试报告](#3-测试报告)

---

## 1. 需求分析

### 1.1 项目背景与业务目标
在大学生英语四六级备考过程中，单词记忆是基础且最为枯燥的环节。传统的纸质词书携带不便且缺乏互动，而现有的部分APP功能过于繁杂，缺乏针对性的备考体验。本项目旨在基于鸿蒙（HarmonyOS）系统，开发一款轻量级、智能化的单词学习助手。
**核心业务目标**：
1.  **提高记忆效率**：通过科学的记忆算法（如艾宾浩斯/SM-2变种）帮助用户对抗遗忘。
2.  **培养学习习惯**：结合天气与心情打卡机制，增强用户的使用粘性与情感连接。
3.  **量化学习成果**：通过可视化的数据报表，让用户的每一次进步都可见。

### 1.2 项目范围与功能需求
本项目专注于 CET-4 和 CET-6 词汇的学习与测试，核心功能模块如下：
*   **词汇学习**：支持单词卡片展示（发音、释义、例句）、生词标记、熟词忽略。
*   **智能复习**：基于记忆曲线自动安排每日复习计划。
*   **考核测试**：提供“拼写测试”和“词义匹配”两种模式，全方位检验记忆效果。
*   **趣味打卡**：集成实时天气信息，支持用户记录每日学习心情，生成专属学习日历。
*   **数据统计**：多维度展示学习进度、掌握单词数及学习趋势图表。

### 1.3 用户角色与场景
*   **核心用户**：正在备考大学英语四六级的在校大学生。
*   **典型场景**：
    *   **碎片时间学习**：在食堂排队或课间休息时，掏出手机快速刷10-20个单词。
    *   **晚间复习打卡**：每晚睡前完成当天的复习任务，查看当地天气并记录心情打卡。
    *   **考前突击测试**：在考试前一周，使用“拼写测试”功能重点攻克生词本中的难点词汇。

### 1.4 竞品分析
| 竞品 | 优势 | 不足 | 本项目差异化策略 |
| :--- | :--- | :--- | :--- |
| **百词斩** | 图片记忆法直观有趣 | 容易“记图不记词” | 侧重语境记忆（例句+发音），减少图片依赖，回归语言本质。 |
| **墨墨背单词** | 记忆算法精准 | 界面风格较为严肃 | 引入“天气心情打卡”，通过情感化设计降低学习枯燥感。 |

---

## 2. 详细设计

### 2.1 系统架构设计
本项目采用 HarmonyOS 的 **Stage 模型** 进行开发，整体架构遵循 **MVVM (Model-View-ViewModel)** 模式，确保 UI 与业务逻辑分离，提升代码的可维护性。

*   **UI Layer (ArkUI)**: 使用 ArkTS 声明式UI构建界面，包括 `pages` (页面) 和 `components` (通用组件)。
*   **ViewModel Layer**: 通过 `@State`, `@Link`, `@Provide` 等装饰器管理状态，负责 UI 数据与后台数据的交互。
*   **Service Layer**: 包含核心业务逻辑，如 `LearningService` (学习流转)、`TestService` (测试逻辑)、`WeatherNetwork` (网络请求)。
*   **Data Layer**:
    *   **Persistence**: 使用 `@ohos.data.relationalStore` (SQLite) 存储海量单词及用户记录。
    *   **Preferences**: 使用 `@ohos.data.preferences` 存储用户轻量级配置（如当前词书ID、是否已初始化）。

### 2.2 核心模块划分
1.  **Entry Module**: 应用的主入口，包含页面路由配置。
2.  **DB Module (`dbUtil`)**: 封装数据库操作。
    *   `DatabaseManager`: 单例模式，管理数据库连接、建表及核心 CRUD 操作。
    *   `Dao`: 数据访问对象，如 `CET4WordDao`, `LearningCalendarDao`。
3.  **Network Module (`utils`)**:
    *   `WeatherNetwork`: 封装 `http` 请求，对接 Open-Meteo API 获取天气数据。
4.  **Algorithm Module**:
    *   `ReviewAlgorithm`: 实现记忆曲线算法，计算下一次复习时间。

### 2.3 数据库设计
系统核心使用 SQLite 关系型数据库，主要表结构如下：

#### 2.3.1 ER 图描述
*   **Users (用户)** 一对多 **UserBooks (用户词书关联)**
*   **Books (词书)** 一对多 **Words (单词)**
*   **Users** 一对多 **LearningRecords (学习记录)**
*   **Words** 一对多 **LearningRecords**

#### 2.3.2 关键表结构
**1. Words 表 (单词库)**
| 字段名 | 类型 | 说明 |
| :--- | :--- | :--- |
| word_id | TEXT | 主键，单词唯一标识 |
| word | TEXT | 英文单词 |
| translation | TEXT | 中文释义 |
| phonetic | TEXT | 音标 |
| book_id | INTEGER | 所属词书ID (外键) |

**2. LearningRecords 表 (学习记录)**
| 字段名 | 类型 | 说明 |
| :--- | :--- | :--- |
| user_id | TEXT | 用户ID |
| word_id | TEXT | 单词ID |
| status | TEXT | 状态 (new/learning/mastered) |
| familiarity | INTEGER | 熟悉度 (1-5) |
| next_review_time | TEXT | 下次复习时间 (算法计算) |

### 2.4 核心算法：智能复习调度
位于 `entry/src/main/ets/utils/ReviewAlgorithm.ets`。
该算法基于用户对单词的掌握程度（Familiarity, 1-5）和本次回顾的表现（Performance），动态计算下一次复习间隔。

**逻辑伪代码**：
```typescript
function calculateNextReviewTime(currentFamiliarity, reviewCount, performance) {
    // 1. 获取基础间隔 (基于熟悉度)
    // INTERVAL_MAP: 熟悉度1 -> [1,1,2...], 熟悉度5 -> [7,14,30...]
    let baseInterval = INTERVAL_MAP[currentFamiliarity][reviewCount];

    // 2. 根据本次表现调整系数
    // 表现优秀(>0.9) ->系数 1.5; 表现差(<0.3) -> 系数 0.5
    let adjustment = getPerformanceFactor(performance);

    // 3. 计算最终间隔 (限制在 0.5 - 90 天范围内)
    let finalInterval = clamp(baseInterval * adjustment, 0.5, 90);

    return currentDate + finalInterval;
}
```

### 2.5 API 接口规范
本项目主要涉及天气信息的获取，采用第三方 RESTful API。
*   **接口地址**: `https://api.open-meteo.com/v1/forecast`
*   **请求方式**: GET
*   **参数**: `latitude`, `longitude`, `current_weather=true`
*   **响应示例**:
    ```json
    {
      "current_weather": {
        "temperature": 25.0,
        "weathercode": 1, // 映射到本地天气图标
        "time": "2026-01-09T10:00"
      }
    }
    ```

### 2.6 安全设计与异常处理
*   **数据安全**: 数据库文件存储在应用沙箱内，外部无法直接访问。关键用户配置使用 Preferences 加密存储。
*   **网络异常**: 在 `WeatherNetwork` 中使用 `try-catch` 捕获网络请求失败（如断网、超时），并在 UI 层显示默认天气或“离线”状态，确保应用不崩溃。
*   **数据一致性**: 数据库写入操作（如批量导入单词）使用事务 (`beginTransaction`, `commit`, `rollBack`)，防止数据部分写入导致损坏。

---

## 3. 测试报告

### 3.1 测试策略
本项目采用 **分层测试策略**，结合自动化单元测试与人工功能测试。
*   **单元测试 (Unit Test)**: 针对 `ReviewAlgorithm` 等纯逻辑类进行测试，确保调度算法准确。
*   **集成测试 (Integration Test)**: 重点测试数据库的 CRUD 操作，验证 `Dao` 层与 SQLite 的交互。
*   **UI 测试**: 在 DevEco Studio 模拟器及真机上进行交互测试。

### 3.2 测试环境
*   **硬件设备**: Huawei Mate 60 Pro (真机), DevEco Simulator (API 9/10/11)
*   **操作系统**: HarmonyOS 4.0 / Next
*   **开发工具**: DevEco Studio 5.0

### 3.3 功能测试用例摘要
| 模块 | 测试场景 | 预期结果 | 测试结果 |
| :--- | :--- | :--- | :--- |
| **学习** | 点击“认识”按钮 | 单词移出待学列表，熟悉度+1，进入复习队列 | **通过** |
| **学习** | 点击“不认识”按钮 | 单词保留在生词本，熟悉度重置或降低 | **通过** |
| **测试** | 拼写测试输入错误答案 | 提示错误并显示正确拼写，计入错题统计 | **通过** |
| **打卡** | 无网络状态下点击打卡 | 提示“网络异常”，但允许本地打卡（记录默认天气） | **通过** |
| **统计** | 连续学习3天 | 柱状图正确显示近3天数据，总词数累加正确 | **通过** |

### 3.4 性能与稳定性
*   **列表渲染**: 在单词列表页面（`WordBookPage`）使用了 `LazyForEach` 替代 `ForEach`，在加载 3000+ 单词列表时，滑动帧率保持在 55fps 以上，无明显卡顿。
*   **数据库性能**: 单词查询字段（如 `book_id`）已建立索引 (`INDEX_WORDS_BOOK`)，模糊搜索响应时间控制在 100ms 以内。
*   **内存占用**: 应用冷启动内存占用约 150MB，长时间运行后无内存泄漏现象（通过 Profiler 监控确认）。

### 3.5 用户体验评估
经过 5 名目标用户（在校大学生）的试用反馈：
*   **优点**: 界面简洁无广告，天气打卡功能很有仪式感，发音清晰。
*   **改进建议**: 希望增加“夜间模式”（已在 V1.0 代码中预留资源目录 `resources/dark`，待后续开启）。

---
**结论**：本项目功能完整，架构设计合理，核心业务逻辑经过充分验证，符合上线标准。
