# 快速设置指南

按照以下步骤完成环境配置：

## 1. 设置环境变量

### Windows (PowerShell)

```powershell
# 设置 API Key（必需）
setx ANTHROPIC_API_KEY "your-api-key-here"

# 设置 Git Bash 路径（如果还没设置）
setx CLAUDE_CODE_GIT_BASH_PATH "D:\2_env\Git\bin\bash.exe"
```

**重要**：设置后需要重新打开终端才能生效。

### 或者创建 .env 文件

```bash
# 复制示例文件
cp .env.example .env

# 编辑 .env 文件，填入你的 API Key
```

## 2. 放入现有代码

```bash
# 将你的 Vue 项目放入 frontend 目录
# 例如：
# frontend/
# ├── src/
# ├── package.json
# └── vite.config.js

# 将你的 SpringBoot 项目放入 backend 目录
# 例如：
# backend/
# ├── src/
# ├── pom.xml
# └── ...
```

## 3. 更新项目规格

编辑 `prompts/app_spec.txt`，填写：
- 项目名称和概述
- 已实现的功能
- 待实现的功能
- API 端点
- UI 布局要求

## 4. 测试启动脚本

```bash
# 在 Git Bash 中运行
./init.sh
```

## 5. 开始使用 Claude Code

```bash
# 启动 Claude Code
claude

# 或使用初始化代理提示词
claude
# 然后在对话中粘贴 prompts/initializer_agent.md 的内容
```

## 已安装组件

| 组件 | 版本 | 状态 |
|------|------|------|
| Claude Code CLI | 2.1.39 | ✅ |
| Puppeteer | 本地 | ✅ |
| Puppeteer MCP | - | ✅ |
| Node.js | 22.14.0 | ✅ |
| Java | 17.0.0.1 | ✅ |

## 常见问题

### Q: claude 命令找不到
A: 确保 npm 全局目录在 PATH 中，或重新打开终端。

### Q: Puppeteer MCP 连接失败
A: 首次使用时会自动下载 Chromium，可能需要等待。

### Q: Git Bash 路径错误
A: 检查 Git 安装位置，更新 CLAUDE_CODE_GIT_BASH_PATH 环境变量。
