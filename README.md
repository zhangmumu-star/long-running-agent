# 长时间运行代理的有效框架

基于 [Anthropic 的工程博客](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) 实现。

## 核心问题

AI 代理在多个上下文窗口中工作时面临挑战：
- 每个新会话没有之前的记忆
- 容易一次性做太多事情导致上下文溢出
- 容易过早宣布项目完成
- 会话间可能留下破损的代码状态

## 解决方案

采用两种代理模式：

### 1. 初始化代理（首次运行）

**任务**：设置项目的初始环境

**产出**：
- `init.sh` - 项目初始化和启动脚本
- `feature_list.json` - 详细的功能需求列表
- 初始代码框架
- 初始 git commit

**提示词**：参见 `prompts/initializer_agent.md`

### 2. 编码代理（后续会话）

**任务**：增量完成功能，保持环境整洁

**流程**：
1. 运行 `pwd` 确认目录
2. 读取 git 日志和进度文件
3. 读取功能列表，选择一个未完成的功能
4. 运行 `init.sh` 并验证现有功能
5. 实现**一个**功能
6. 进行端到端测试
7. 更新功能状态和进度文件
8. 提交 git

**提示词**：参见 `prompts/coding_agent.md`

## 文件结构

```
.
├── init.sh              # 初始化和启动脚本
├── feature_list.json    # 功能需求列表
├── claude-progress.txt  # 进度记录
├── prompts/
│   ├── initializer_agent.md  # 初始化代理提示词
│   └── coding_agent.md       # 编码代理提示词
└── .gitignore           # Git 忽略文件
```

## 关键实践

| 问题 | 解决方案 |
|------|----------|
| 过早宣布完成 | 使用详细的 feature_list.json，标记每个功能的通过状态 |
| 上下文溢出 | 一次只做一个功能，增量开发 |
| 代码状态混乱 | 每次会话结束必须提交 git，保持干净状态 |
| 缺乏记忆 | 使用 claude-progress.txt 记录进度 |
| 测试不充分 | 必须进行端到端测试，像真实用户一样测试 |

## 使用方法

### 第一次使用（初始化）

将 `prompts/initializer_agent.md` 的内容作为系统提示，然后描述你的项目需求。

### 后续开发

将 `prompts/coding_agent.md` 的内容作为系统提示，代理会自动：
- 了解当前进度
- 选择下一个要做的功能
- 完成并测试
- 记录进度

## 注意事项

- 功能列表要足够细粒度
- 不要修改或删除测试步骤
- 使用 JSON 而非 Markdown 存储功能列表（更不容易被意外修改）
- 端到端测试是必须的
