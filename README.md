# 长时间运行代理框架 (Long-Running Agent Framework)

基于 [Anthropic 的工程博客](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) 实现，用于支持 AI 代理在多个会话中持续工作的通用框架。

---

## 核心问题

AI 代理在多个上下文窗口中工作时面临挑战：

| 问题 | 描述 |
|------|------|
| 无记忆 | 每个新会话没有之前的记忆 |
| 上下文溢出 | 一次性做太多导致上下文耗尽 |
| 过早完成 | 容易过早宣布项目完成 |
| 状态混乱 | 会话间可能留下破损的代码状态 |

---

## 解决方案

采用**双代理模式** + **严格边界限制**。

---

## 工作流程

```
┌─────────────────────────────────────────────────────────────┐
│                    首次会话：初始化                          │
│                  Initializer Agent                          │
├─────────────────────────────────────────────────────────────┤
│  用户输入:                                                   │
│  "请阅读 prompts/initializer.md 并按照指示工作"              │
│                                                             │
│  代理执行:                                                   │
│  1. 选择任务模板（web-development / data-analysis 等）       │
│  2. 填写任务规格 → core/task_spec.md                        │
│  3. 拆解功能列表 → core/feature_list.json                   │
│  4. 初始化进度 → core/progress.md                           │
│  5. Git 提交                                                │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                   后续会话：工作                             │
│                    Worker Agent                             │
├─────────────────────────────────────────────────────────────┤
│  用户输入:                                                   │
│  "请阅读 prompts/worker.md 并按照指示工作"                   │
│                                                             │
│  代理执行:                                                   │
│  1. 读取 core/progress.md 了解进度                          │
│  2. 读取 core/feature_list.json                             │
│  3. 选择一个 passes: false 的功能                           │
│  4. 实现该功能                                              │
│  5. 验证功能完成                                            │
│  6. 更新 passes: true（只能改这个字段）                      │
│  7. 更新 core/progress.md                                   │
│  8. Git 提交                                                │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │  还有未完成功能？│
                    └────────┬────────┘
                             │
              ┌──────────────┴──────────────┐
              │ Yes                         │ No
              ▼                             ▼
        开启新会话                      项目完成！
        继续执行 Worker Agent
```

---

## 核心文件说明

| 文件 | 作用 | 谁可以修改 |
|------|------|------------|
| `core/config.json` | 任务配置 | 仅 Initializer Agent |
| `prompts/task_spec.md` | 任务规格说明 | 仅 Initializer Agent |
| `core/feature_list.json` | 功能列表 | Worker Agent **只能改 passes 字段** |
| `core/progress.md` | 进度记录 | Worker Agent 每次会话更新 |
| `core/known_issues.md` | 已知问题记录 | Worker Agent 遇到问题时更新 |

---

## 如何使用

### 第一步：复制框架

```bash
# 复制到你的项目目录
cp -r lrf-test-template-01 my-project
cd my-project
```

### 第二步：启动 AI 工具

```bash
opencode
# 或其他 AI 编码工具
```

### 第三步：首次会话 - 初始化

在对话中输入：

```
请阅读 prompts/initializer.md 并按照其中的指示开始工作。
```

代理将引导你：
1. 选择任务模板
2. 描述你的任务需求
3. 自动生成功能列表

### 第四步：后续会话 - 工作

每次新会话输入：

```
请阅读 prompts/worker.md 并按照其中的指示继续工作。
```

代理将：
1. 自动了解当前进度
2. 选择下一个未完成的功能
3. 实现并验证
4. 提交进度

重复此步骤直到所有功能完成。

---

## 预置模板

| 模板 | 用途 | 功能数建议 |
|------|------|------------|
| `web-development` | 前后端 Web 应用开发 | 200+ |
| `data-analysis` | 数据处理、分析、可视化 | 100+ |
| `research` | 文献调研、实验分析 | 80+ |
| `documentation` | 技术文档、教程编写 | 60+ |
| `product-requirements` | 产品需求拆解、技术方案 | 80+ |
| `custom` | 自定义任务 | 用户定义 |

---

## 边界限制（重要！）

### 核心规则

| 规则 | 说明 |
|------|------|
| **只改 passes** | 只能将 `passes: false` 改为 `passes: true` |
| **一次一个** | 每次会话只完成一个功能 |
| **先验证后标记** | 必须验证通过后才能标记完成 |
| **干净退出** | 会话结束时代码必须可工作 |
| **必须提交** | 每次会话必须 git commit |

### 禁止行为

- ❌ 删除功能列表中的任何功能
- ❌ 修改功能的描述或步骤
- ❌ 跳过验证就标记完成
- ❌ 一次尝试多个功能

---

## 目录结构

```
lrf-test-template-01/
├── core/                       # 框架核心（任务运行时数据）
│   ├── config.json             # 任务配置
│   ├── feature_list.json       # 功能列表
│   └── progress.md             # 进度记录
│
├── prompts/                    # 代理提示词
│   ├── initializer.md          # 初始化代理
│   ├── worker.md               # 工作代理
│   ├── template_wizard.md      # 模板创建向导
│   └── task_spec.md            # 任务规格模板
│
├── templates/                  # 任务模板
│   ├── web-development/        # Web 开发
│   ├── data-analysis/          # 数据分析
│   ├── research/               # 研究任务
│   ├── documentation/          # 文档编写
│   ├── product-requirements/   # 产品需求拆解
│   └── _custom/                # 自定义模板
│
└── docs/                       # 文档
    ├── theory/                 # 理论文档
    │   └── 长时间运行代理框架翻译.md
    └── guides/                 # 使用指南
        ├── quick-start.md      # 快速开始
        ├── create-template.md  # 创建自定义模板
        ├── best-practices.md   # 最佳实践
        ├── boundaries.md       # 边界限制详解
        └── auto-run.md         # 自动化运行指南
```

---

## 文档指南

| 文档 | 内容 | 适合谁 |
|------|------|--------|
| [快速开始](docs/guides/quick-start.md) | 详细的使用步骤 | 新用户 |
| [创建自定义模板](docs/guides/create-template.md) | 如何创建自己的任务模板 | 需要自定义任务的用户 |
| [最佳实践](docs/guides/best-practices.md) | 使用技巧和常见问题 | 所有用户 |
| [边界限制详解](docs/guides/boundaries.md) | 为什么需要边界、如何遵守 | 所有用户 |
| [边界保护实现](docs/guides/protection-implementation.md) | 三重保护机制的实现方案 | 想了解技术细节的用户 |
| [自动化运行指南](docs/guides/auto-run.md) | 自动化脚本使用方法 | 想要自动运行的用户 |
| [理论翻译](docs/theory/长时间运行代理框架翻译.md) | Anthropic 原文翻译 | 想深入了解的用户 |

---

## 自动化运行

如果不想手动输入提示词触发每次工作会话，可以使用自动化脚本：

```bash
# 基本使用
./scripts/auto-run.sh

# 指定项目路径
./scripts/auto-run.sh /path/to/project

# 自定义参数
MAX_ITERATIONS=100 DELAY_SECONDS=10 ./scripts/auto-run.sh
```

**脚本能力**：

| 能力 | 说明 |
|------|------|
| 循环调用 opencode | 每次会话独立，避免上下文累积 |
| 进度检查 | 自动检查 feature_list.json 中的任务完成情况 |
| 无进展检测 | 连续 N 次无进展自动停止 |
| 日志记录 | 带时间戳的彩色输出 |
| 优雅退出 | Ctrl+C 时显示当前进度 |

**详细文档**：[自动化运行指南](docs/guides/auto-run.md)

---

## 创建自定义模板

如果预置模板不满足需求：

```
请阅读 prompts/template_wizard.md 并按照指示创建新的任务模板。
```

---

## 支持的 AI 工具

| 工具 | 状态 | 说明 |
|------|------|------|
| **opencode** | ✅ 推荐 | 当前已配置，直接使用 |
| Claude Code | 可选 | 需要额外配置 |

---

## 参考资料

- [Anthropic 工程博客](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [GitHub: claude-quickstarts](https://github.com/anthropics/claude-quickstarts/tree/main/autonomous-coding)
