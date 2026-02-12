# 长时间运行代理的有效框架

基于 [Anthropic 的工程博客](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) 和 [官方示例代码](https://github.com/anthropics/claude-quickstarts/tree/main/autonomous-coding) 实现。

## 支持的 AI 工具

本框架是一个**方法论**，支持多种 AI 编码工具：

| 工具 | 状态 | 模型 | 说明 |
|------|------|------|------|
| **opencode** | ✅ 推荐使用 | GLM-5 等 | 当前已配置，直接使用 |
| Claude Code | 可选 | Claude 系列 | 需要额外配置 |

**当前环境**：opencode v1.1.61 + GLM-5 ✅

---

## 快速开始 (opencode)

### 1. 前置条件（已完成）

- ✅ opencode 已安装
- ✅ GLM-5 模型已配置
- ✅ Git 已安装

### 2. 无需额外配置

opencode 自带以下工具，无需额外安装 MCP：
- 文件读写 (Read, Write, Edit)
- Bash 命令执行
- Glob 文件搜索
- Grep 内容搜索
- Task 子任务
- WebFetch 网页获取

### 3. 开始使用

```bash
# 在项目目录启动 opencode
cd D:\1_work\self\test
opencode
```

然后在对话中：

**首次会话（初始化）**：
```
请阅读 prompts/initializer_agent.md 文件，按照其中的指示开始工作。
app_spec.txt 在 prompts/ 目录下。
```

**后续会话（编码）**：
```
请阅读 prompts/coding_agent.md 文件，按照其中的指示继续开发工作。
```

---

## 快速开始 (Claude Code - 可选)

如果你想使用 Claude Code 而非 opencode：

### 1. 安装

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```

### 2. 配置环境变量

```powershell
# Git Bash 路径
setx CLAUDE_CODE_GIT_BASH_PATH "D:\2_env\Git\bin\bash.exe"

# API Key
setx ANTHROPIC_API_KEY "your-api-key-here"
```

### 3. 配置 MCP

```bash
claude mcp add puppeteer -- npx -y @modelcontextprotocol/server-puppeteer
```

### 4. 开始使用

```bash
claude
```

---

## 核心问题

AI 代理在多个上下文窗口中工作时面临挑战：
- 每个新会话没有之前的记忆
- 容易一次性做太多事情导致上下文溢出
- 容易过早宣布项目完成
- 会话间可能留下破损的代码状态

## 解决方案

采用**双代理模式**：

### 1. 初始化代理（会话 1）

**任务**：设置项目的初始环境

**产出**：
- `feature_list.json` - **200+ 个**详细的端到端测试用例（核心！）
- `init.sh` - 项目初始化和启动脚本
- `app_spec.txt` - 项目规格说明
- 初始代码框架
- 初始 git commit

**提示词**：`prompts/initializer_agent.md`

### 2. 编码代理（会话 2+）

**任务**：增量完成功能，保持环境整洁

**10 步工作流程**：
1. **了解状态** - pwd, ls, 读取进度文件和 git log
2. **启动服务器** - 运行 init.sh
3. **验证测试** - 确认已有功能仍然工作
4. **选择功能** - 选一个 passes=false 的功能
5. **实现功能** - 编写代码
6. **浏览器验证** - 必须通过 UI 端到端测试
7. **更新状态** - 只改 passes 字段
8. **提交进度** - git commit
9. **更新笔记** - 更新 claude-progress.txt
10. **干净结束** - 确保代码可工作

**提示词**：`prompts/coding_agent.md`

## 文件结构

```
.
├── init.sh              # 初始化和启动脚本
├── feature_list.json    # 功能需求列表（200+ 测试用例）
├── claude-progress.txt  # 进度记录
├── app_spec.txt         # 项目规格
└── prompts/
    ├── app_spec.txt          # 项目规格模板
    ├── initializer_agent.md  # 初始化代理提示词
    └── coding_agent.md       # 编码代理提示词
```

## 关键实践

| 问题 | 解决方案 |
|------|----------|
| 过早宣布完成 | 使用 200+ 功能的 feature_list.json，标记每个功能的通过状态 |
| 上下文溢出 | 一次只做一个功能，增量开发 |
| 代码状态混乱 | 每次会话结束必须提交 git，保持干净状态 |
| 缺乏记忆 | 使用 claude-progress.txt 记录进度 |
| 测试不充分 | **必须**进行端到端浏览器自动化测试 |
| 功能遗漏 | 只能修改 passes 字段，绝不能删除或编辑测试 |

## feature_list.json 格式

```json
[
  {
    "category": "functional",
    "description": "功能描述及测试验证内容",
    "steps": [
      "步骤1：导航到相关页面",
      "步骤2：执行操作",
      "步骤3：验证预期结果"
    ],
    "passes": false
  }
]
```

**重要规则**：
- 初始化时创建 200+ 功能
- 至少 25 个功能有 10+ 测试步骤
- 只能将 passes 从 false 改为 true
- **绝不能**删除功能、编辑描述或修改测试步骤

## 使用方法 (opencode)

### 第一次使用（初始化）

1. 编辑 `prompts/app_spec.txt` 描述你的项目需求
2. 启动 opencode：
   ```bash
   opencode
   ```
3. 在对话中输入：
   ```
   请阅读 prompts/initializer_agent.md 并按照其中的指示工作。
   ```

### 后续开发

1. 启动 opencode
2. 在对话中输入：
   ```
   请阅读 prompts/coding_agent.md 并按照其中的指示继续开发。
   ```
3. 每次会话完成后，开启新会话直到所有功能完成

## 与官方实现的对比

本框架实现了官方代码的核心概念：

| 官方组件 | 本实现 |
|----------|--------|
| initializer_prompt.md | prompts/initializer_agent.md |
| coding_prompt.md | prompts/coding_agent.md |
| app_spec.txt | prompts/app_spec.txt（模板）|
| feature_list.json | feature_list.json（模板）|
| claude-progress.txt | claude-progress.txt |
| Claude Agent SDK | opencode / Claude Code |

## 注意事项

- 功能列表要足够细粒度（200+ 项）
- 使用 JSON 存储（比 Markdown 更不容易被意外修改）
- **端到端测试是必须的**，单元测试不够
- 测试要像真实用户一样操作（点击、输入、滚动）
- 每次截图验证视觉外观

## 参考资料

- [Anthropic 工程博客：Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [GitHub: claude-quickstarts/autonomous-coding](https://github.com/anthropics/claude-quickstarts/tree/main/autonomous-coding)

---

## Vue + SpringBoot 项目配置

如果你的项目是 Vue 前端 + SpringBoot 后端分离架构，按以下方式配置：

### 项目目录结构

```
.
├── frontend/              # Vue 项目
│   ├── src/
│   ├── package.json
│   └── vite.config.js
├── backend/               # SpringBoot 项目
│   ├── src/
│   ├── pom.xml
│   └── ...
├── init.sh                # 启动脚本
├── feature_list.json      # 功能列表
├── claude-progress.txt    # 进度记录
└── app_spec.txt           # 项目规格
```

### 放入现有代码

1. 将你的 Vue 项目放入 `frontend/` 目录
2. 将你的 SpringBoot 项目放入 `backend/` 目录
3. 修改 `prompts/app_spec.txt` 描述你的项目需求

### 首次运行流程

```bash
# 1. 启动 opencode
opencode

# 2. 在对话中说明：
#    "这是一个 Vue + SpringBoot 项目，前端在 frontend/，后端在 backend/
#     请阅读 prompts/initializer_agent.md 并按照指示工作。
#     首先阅读现有代码，了解项目结构和当前功能，然后创建 feature_list.json"

# 3. 后续会话使用 coding_agent.md 提示词继续开发
```
