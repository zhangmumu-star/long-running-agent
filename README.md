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

## 解决方案

采用**双代理模式** + **严格边界限制**：

### 1. 初始化代理（会话 1）

- 设置项目的初始环境
- 创建任务配置和功能列表
- 建立进度追踪机制

**提示词**：`prompts/initializer.md`

### 2. 工作代理（会话 2+）

- 增量完成功能，每次一个
- 验证功能完成
- 保持环境整洁

**提示词**：`prompts/worker.md`

---

## 框架特点

| 特点 | 说明 |
|------|------|
| **任务无关** | 支持 Web 开发、数据分析、研究、文档等多种任务 |
| **模板化** | 预置多种任务模板，支持自定义 |
| **边界保护** | 严格限制代理可修改的内容，防止功能遗漏 |
| **增量工作** | 一次只做一个功能，避免上下文溢出 |
| **验证驱动** | 必须验证后才能标记功能完成 |

---

## 目录结构

```
lrf-test-template-01/
├── core/                       # 框架核心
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
│   └── _custom/                # 自定义模板
│
└── docs/                       # 文档
    ├── theory/                 # 理论文档
    └── guides/                 # 使用指南
```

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

## 快速开始

### 1. 复制框架

```bash
# 复制整个目录到你的项目
cp -r lrf-test-template-01 my-project
cd my-project
```

### 2. 启动 opencode

```bash
opencode
```

### 3. 首次会话（初始化）

```
请阅读 prompts/initializer.md 并按照其中的指示开始工作。
```

代理将引导你：
1. 选择任务模板
2. 填写任务规格
3. 创建功能列表

### 4. 后续会话（工作）

```
请阅读 prompts/worker.md 并按照其中的指示继续工作。
```

每次会话完成一个功能，直到所有功能完成。

---

## 边界限制

### 核心规则

| 规则 | 说明 |
|------|------|
| 只改 passes | 只能将 `passes: false` 改为 `passes: true` |
| 一次一个 | 每次会话只完成一个功能 |
| 先验证后标记 | 必须验证通过后才能标记完成 |
| 干净退出 | 会话结束时代码必须可工作 |
| 必须提交 | 每次会话必须 git commit |
| 更新进度 | 每次会话必须更新 progress.md |

### 禁止行为

- ❌ 删除功能列表中的任何功能
- ❌ 修改功能的描述或步骤
- ❌ 跳过验证就标记完成
- ❌ 一次尝试多个功能
- ❌ 在代码破损状态下结束会话

---

## 创建自定义模板

如果预置模板不满足需求，可以创建自定义模板：

```
请阅读 prompts/template_wizard.md 并按照指示创建新的任务模板。
```

向导将引导你：
1. 定义任务类型
2. 确定验证方法
3. 生成模板文件

---

## 理论基础

详见 [长时间运行代理框架翻译.md](docs/theory/长时间运行代理框架翻译.md)

核心思想来自 Anthropic 的研究：
- 使用功能列表追踪进度（200+ 功能）
- 一次只做一个功能
- 端到端验证
- 保持代码状态整洁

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
