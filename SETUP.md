# 快速设置指南

## 当前环境状态

| 组件 | 状态 | 说明 |
|------|------|------|
| opencode | ✅ v1.1.61 | 已安装，已配置 GLM-5 |
| Git | ✅ | 已安装 |
| Node.js | ✅ v22.14.0 | 已安装 |
| Java | ✅ v17.0.0.1 | 已安装 |

**无需额外配置，可以直接使用！**

---

## 开始使用 opencode

### 1. 放入现有代码

```bash
# 将你的 Vue 项目放入 frontend 目录
cp -r /path/to/your/vue-project/* frontend/

# 将你的 SpringBoot 项目放入 backend 目录
cp -r /path/to/your/springboot-project/* backend/
```

### 2. 更新项目规格

编辑 `prompts/app_spec.txt`，填写：
- 项目名称和概述
- 已实现的功能
- 待实现的功能
- API 端点
- UI 布局要求

### 3. 测试启动脚本

```bash
# 在 Git Bash 中运行
./init.sh

# 或分别启动
cd frontend && npm run dev
cd backend && ./mvnw spring-boot:run
```

### 4. 开始开发

```bash
# 启动 opencode
opencode
```

**首次会话**（初始化）：
```
请阅读 prompts/initializer_agent.md 文件，按照其中的指示开始工作。
项目规格在 prompts/app_spec.txt 中。
这是一个 Vue + SpringBoot 项目，前端在 frontend/，后端在 backend/。
请先阅读现有代码，了解项目结构和当前功能，然后创建 feature_list.json。
```

**后续会话**（编码）：
```
请阅读 prompts/coding_agent.md 文件，按照其中的指示继续开发工作。
```

---

## opencode 可用工具

opencode 自带以下工具，无需额外安装：

| 工具 | 用途 |
|------|------|
| Read | 读取文件内容 |
| Write | 写入文件 |
| Edit | 编辑文件（字符串替换） |
| Bash | 执行 shell 命令 |
| Glob | 文件模式匹配搜索 |
| Grep | 文件内容搜索 |
| Task | 启动子任务代理 |
| WebFetch | 获取网页内容 |
| TodoWrite | 任务列表管理 |

---

## 如果想使用 Claude Code（可选）

### 1. 安装

```bash
npm install -g @anthropic-ai/claude-code
```

### 2. 配置环境变量

```powershell
# Git Bash 路径
setx CLAUDE_CODE_GIT_BASH_PATH "D:\2_env\Git\bin\bash.exe"

# API Key（使用 Claude 需要）
setx ANTHROPIC_API_KEY "your-api-key-here"
```

### 3. 配置 MCP（浏览器自动化）

```bash
claude mcp add puppeteer -- npx -y @modelcontextprotocol/server-puppeteer
```

### 4. 开始使用

```bash
claude
```

---

## 常见问题

### Q: opencode 和 Claude Code 有什么区别？

| 特性 | opencode | Claude Code |
|------|----------|-------------|
| 模型 | GLM-5 等 | Claude 系列 |
| MCP | 不需要 | 需要 |
| 浏览器测试 | 通过 Bash + curl | Puppeteer MCP |
| 配置复杂度 | 低 | 中等 |

### Q: 如何选择？

- **使用 opencode**：如果已配置好 GLM-5，无需额外配置
- **使用 Claude Code**：如果需要 Claude 模型或 Puppeteer 自动化测试

### Q: 浏览器测试怎么做？

opencode 可以通过以下方式测试：
1. 启动开发服务器
2. 使用 `curl` 测试 API
3. 手动在浏览器中验证 UI
4. 或使用 Playwright/Puppeteer 脚本

---

## 下一步

1. ✅ 环境已就绪
2. ⏳ 放入现有代码到 `frontend/` 和 `backend/`
3. ⏳ 更新 `prompts/app_spec.txt`
4. ⏳ 运行 `opencode` 开始开发
