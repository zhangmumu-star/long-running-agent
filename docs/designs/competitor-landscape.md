# 竞品与生态调研：长时运行 Agent 框架全景分析

> 日期：2026-05-24
> 状态：调研完成
> 关联文档：[方案选型](./plugin-tool-solution.md)

---

## 一、opencode 生态中的相关插件

### 第一梯队：与 LRF 高度相关

#### 1. oh-my-openagent (OmO) — 59k stars

- **GitHub**: https://github.com/code-yeongyu/oh-my-openagent
- **定位**: "Ubuntu of OpenCode" — 全功能 agent harness
- **核心能力**:
  - 纪律代理：Sisyphus（编排者）、Hephaestus（深度工作者）、Prometheus（规划者）、Oracle（架构/调试）、Librarian（文档搜索）
  - Team Mode (v4.0): Lead + 8 并行成员，tmux 实时可视化
  - ultrawork/ulw: 一键激活所有代理，不停止直到完成
  - Ralph Loop / /ulw-loop: 自引用循环，不停直到 100% 完成
  - Todo Enforcer: Agent 空闲时系统强制拉回
  - Hash-Anchored Edit Tool (Hashline): LINE#ID 内容哈希验证每次编辑
  - 54+ 生命周期 hooks
- **与 LRF 的交集**:
  - 任务分解: ✅✅ Prometheus 访谈式规划，Sisyphus 编排
  - 进度跟踪: ✅ Todo Enforcer、Ralph Loop
  - 保护机制: ✅ Hashline 编辑验证
  - 自动运行: ✅✅ ultrawork 一键全自动
- **LRF 的独特优势**: OmO 没有 feature_list.json 声明式任务定义、没有红/黄/绿三层文件保护

#### 2. micode — 398 stars

- **GitHub**: https://github.com/vtemian/micode
- **定位**: 结构化 Brainstorm→Plan→Implement 工作流
- **核心能力**:
  - 三阶段工作流: Brainstorm → Plan → Implement
  - 12 个专用 Agent: commander、brainstormer、planner、executor、implementer、reviewer 等
  - 高并行度: 10-20 个并发微任务（每个 2-5 分钟）
  - Session Continuity: `/ledger` 创建 CONTINUITY 文件跨会话保持上下文
  - Auto-Compact: 50% 上下文使用率时自动压缩
  - TDD 强制: 实施器+审查者循环
- **与 LRF 的交集**:
  - 任务分解: ✅✅ 结构化三阶段，bite-sized 任务
  - 进度跟踪: ✅ Ledger 系统
  - 保护机制: ✅ Auto-Compact、TDD 循环验证
  - 自动运行: ✅ executor 编排
- **LRF 的独特优势**: micode 没有 feature_list.json、没有红/黄/绿分层保护

#### 3. opencode-conductor — 98 stars

- **GitHub**: https://github.com/derekbar90/opencode-conductor
- **定位**: 协议驱动开发生命周期
- **核心能力**:
  - Track 系统: 每个功能/修复是一个 Track，包含 spec.md + plan.md
  - 自动实现: `/conductor:implement` 按 plan.md checklist 自动执行
  - Smart Revert: Git 感知的逻辑回退（Track/Phase/Task 级别）
  - 19+ 风格模板
- **与 LRF 的交集**:
  - 任务分解: ✅✅ Spec→Plan→Implement 结构化
  - 进度跟踪: ✅ Track 级别状态管理
  - 保护机制: ✅✅ Smart Revert（类似三层保护的理念）
  - 自动运行: ✅ Checklist 自动实现
- **可借鉴**: Smart Revert 的 Track/Phase/Task 三级回退理念

#### 4. opencode-workspace — 448 stars

- **GitHub**: https://github.com/kdcokenny/opencode-workspace
- **定位**: 多代理编排套件（16 组件捆绑包）
- **核心能力**:
  - 4 插件: delegation（委托）、planning（规划）、notifications（通知）、worktrees（工作树）
  - 4 Agents: researcher、coder、scribe、reviewer
  - 4 Skills: plan protocol、code review、code philosophy、frontend philosophy
  - 权限边界: webfetch deny、agent sandboxing、每个代理不同权限
- **与 LRF 的交集**:
  - 任务分解: ✅ plan/build 编排器 + 专家代理
  - 进度跟踪: ✅ 通知系统
  - 保护机制: ✅✅ 细粒度权限边界（coder 完全权限、scribe 仅写无 bash）
  - 自动运行: ✅ 编排器自动委派
- **可借鉴**: 每个代理细粒度权限的配置模式

### 第二梯队：部分能力相关

#### 5. @openspoon/subtask2 — 212 stars

- **GitHub**: https://github.com/spoons-and-mirrors/subtask2
- **核心能力**: 将 opencode `/commands` 扩展为编排系统
  - 链式执行: `return` 顺序链接 prompts、/commands 和 subagents
  - 循环执行: `loop` + `until:` 条件循环，LLM 评估条件
  - 并行执行: `parallel` 同时运行多个 subtask
  - 上下文传递: `$TURN[n]` 引用历史、`$RESULT[name]` 捕获命名结果
- **与 LRF 的交集**: 编排能力最强，但缺乏文件保护和进度持久化

#### 6. opencode-background-agents — 259 stars

- **GitHub**: https://github.com/kdcokenny/opencode-background-agents
- **核心能力**: 异步后台代理，fire-and-forget 委托，持久化结果为 markdown
- **局限**: 仅支持只读子代理

#### 7. opencode-scheduler — 368 stars

- **GitHub**: https://github.com/different-ai/opencode-scheduler
- **核心能力**: 定时运行 AI 代理，Cron 语法，防重叠，超时保护
- **与 LRF 的交集**: 可靠性保障最好（防重叠、超时），但只做单任务调度

#### 8. opencode-supermemory — 1.2k stars

- **GitHub**: https://github.com/supermemoryai/opencode-supermemory
- **核心能力**: 跨会话持久记忆
- **与 LRF 的交集**: 状态持久化，但没有任务分解和保护

#### 9. opencode-worktree — 558 stars

- **GitHub**: https://github.com/kdcokenny/opencode-worktree
- **核心能力**: Git worktree 隔离，自动创建/清理
- **与 LRF 的交集**: 可替代 LRF 的沙盒机制做任务隔离

### opencode 生态对比矩阵

| 插件 | 任务分解 | 进度跟踪 | 保护机制 | 自动运行 | Stars |
|------|----------|----------|----------|----------|-------|
| **oh-my-openagent** | ✅✅ | ✅ | ✅ | ✅✅ | 59k |
| **micode** | ✅✅ | ✅ | ✅ | ✅ | 398 |
| **conductor** | ✅✅ | ✅ | ✅✅ | ✅ | 98 |
| **workspace** | ✅ | ✅ | ✅✅ | ✅ | 448 |
| **subtask2** | ✅ | ⚠️ | ⚠️ | ✅ | 212 |
| **background-agents** | ⚠️ | ✅ | ✅ | ✅ | 259 |
| **scheduler** | ⚠️ | ✅ | ✅✅ | ✅✅ | 368 |

**结论**: 现有 opencode 生态中没有完整覆盖 LRF 所有能力的插件。最接近的是 OmO（最全面）和 conductor（保护最好）。

---

## 二、外部开源工具

### 最接近 LRF 的工具

#### 1. Taskmaster（原 Claude Task Master）— 27.2k stars — 相似度 85%

- **GitHub**: https://github.com/eyaltoledano/claude-task-master
- **定位**: AI 驱动的任务管理系统，可嵌入 Cursor、Lovable、Windsurf 等
- **核心能力**:
  - PRD 文档自动生成任务树（带依赖、子任务）
  - `task-master parse-prd` 从 PRD 生成任务
  - `task-master next` 建议下一任务
  - `task-master expand` 细化子任务
  - 任务状态管理（pending/in-progress/done）
  - 作为 MCP server 运行，跨编辑器使用
- **与 LRF 对比**:
  - 同样采用 PRD→任务分解→进度追踪模式
  - 区别: LRF 使用 `feature_list.json` + 双 agent 角色 + 三层保护
  - Taskmaster 更偏向通用任务管理，LRF 更聚焦 agent 编排框架
- **可借鉴**: `parse-prd` → 任务树、`next` → 优先级排序、`expand` → 子任务细化

#### 2. Cline Kanban — 908 stars — 相似度 75%

- **GitHub**: https://github.com/cline/kanban
- **定位**: Web 化多 agent 并行任务板
- **核心能力**:
  - 每个卡片独立 worktree
  - 支持依赖链
  - 自动提交
  - 多 agent 并行执行
- **与 LRF 对比**: 最接近 LRF 的多 agent 任务管理理念，但缺乏声明式任务定义和三层保护

#### 3. MetaGPT — 68.2k stars — 相似度 70%

- **GitHub**: https://github.com/FoundationAgents/MetaGPT
- **定位**: 多 agent 框架，模拟软件公司
- **核心理念**: `Code = SOP(Team)` — 产品经理、架构师、工程师等角色协作
- **核心能力**: 自动生成用户故事、竞品分析、需求、API 设计、完整代码仓库
- **与 LRF 对比**: 概念上最接近"多角色 agent"理念，但更偏向从零生成项目，LRF 聚焦增量开发中的长时任务管理

#### 4. AutoGPT — 184k stars — 相似度 50%

- **GitHub**: https://github.com/Significant-Gravitas/AutoGPT
- **定位**: AI agent 平台
- **核心能力**: Block 工作流构建器、低代码 agent Builder、持续运行的 agent、监控面板
- **与 LRF 对比**: 通用 agent 平台，工作流编排理念类似

#### 5. OpenHands（原 OpenDevin）— 74.5k stars — 相似度 50%

- **GitHub**: https://github.com/OpenHands/OpenHands
- **定位**: AI 驱动的全流程开发平台
- **核心能力**: Software Agent SDK、REST API + Web UI 监控、Docker 沙箱隔离、支持大规模并行 agent
- **与 LRF 对比**: 企业级部署能力强，但核心 agent 层面缺少声明式任务分解

#### 6. Claude Squad — 7.6k stars — 相似度 45%

- **GitHub**: https://github.com/smtg-ai/claude-squad
- **定位**: 终端 TUI 管理多个 AI agent
- **核心能力**: tmux + git worktree 实现多 agent 并行、Diff 预览、auto-accept 模式
- **与 LRF 对比**: 多 agent 编排层，但不做任务分解

### 其他值得关注的工具

| 工具 | Stars | 定位 | 与 LRF 的关系 |
|------|-------|------|--------------|
| [SWE-agent](https://github.com/SWE-agent/SWE-agent) | 19.3k | 从 GitHub issue 自动修复 bug | YAML 配置的 agent-computer interface 理念可借鉴 |
| [Claude Code](https://github.com/anthropics/claude-code) | 126k | 终端 agentic 编码工具 | 无显式任务分解，LRF 更强 |
| [Aider](https://github.com/Aider-AI/aider) | 45.1k | 终端 AI 结对编程 | 不具备长时运行、任务分解能力 |
| [OpenAI Codex CLI](https://github.com/openai/codex) | 84.6k | 终端轻量级编码 agent | 类似 Claude Code 的竞品 |
| [Goose](https://github.com/aaif-goose/goose) | 45.7k | Rust 构建的开源通用 AI agent | 通用 agent 框架 |

### 外部工具对比矩阵

| 工具 | 任务分解 | 进度追踪 | 多会话 | 保护机制 | 与 LRF 相似度 |
|------|---------|---------|--------|---------|-------------|
| **Taskmaster** | PRD→任务树+依赖 | 状态+标签 | MCP跨编辑器 | 规则配置 | **85%** |
| **Cline Kanban** | 手动/LLM分解 | Diff+Commit | 多agent并行 | worktree隔离 | **75%** |
| **MetaGPT** | SOP多角色分解 | 文档生成 | 多agent角色 | SOP约束 | **70%** |
| **AutoGPT** | Block工作流 | 监控面板 | 持续agent | Docker隔离 | **50%** |
| **OpenHands** | SDK组合 | Web UI | 大规模并行 | Docker沙箱 | **50%** |
| **Claude Squad** | 手动 | Diff预览 | 多agent并行 | worktree隔离 | **45%** |

---

## 三、值得借鉴的模式与工具

### 编排/状态管理模式

#### LangGraph — Checkpoint + Durable Execution

- **核心理念**: 将 agent 执行建模为状态图（StateGraph），每个节点是一个 agent 步骤
- **关键机制**:
  - **Checkpoint**: 自动保存每个节点的状态快照，支持中断恢复
  - **Interrupt**: 在特定节点暂停执行，等待人工审批后继续
  - **Durable Execution**: 即使进程崩溃，也能从最后一个 checkpoint 恢复
- **与 LRF 的映射**:
  - `feature_list.json` ↔ LangGraph checkpoint
  - Worker 的 9 步工作流 ↔ StateGraph 的节点
  - `known_issues.md` ↔ Interrupt 机制
- **可借鉴**: 为 LRF 添加 `core/session_state.json`（checkpoint 模式）

#### Temporal.io — 持久工作流引擎

- **核心理念**: 专为"持久执行"设计的工作流引擎，代码级抽象
- **关键机制**:
  - Workflow → Activity 模型: Workflow 定义流程，Activity 是具体操作
  - 自动重试、超时、取消
  - 事件溯源（Event Sourcing）: 所有状态变化是不可变事件
- **与 LRF 的映射**:
  - Worker Agent 循环 ↔ Temporal Workflow
  - 单个功能的实现 ↔ Temporal Activity
  - `auto-run.sh` ↔ Temporal Worker 进程
- **实际应用**: Replit 已用 Temporal 编排 Coding Agent
- **可借鉴**: Workflow→Activity 模型可抽象 LRF 的执行循环

#### Event Sourcing — 完整审计追踪

- **核心理念**: 所有状态变更记录为不可变事件流，当前状态 = 所有事件的重放
- **与 LRF 的关系**: 可为 LRF 添加 `event_log.jsonl` 记录结构化事件流
- **示例格式**:
  ```jsonl
  {"ts":"2026-05-24T10:00:00Z","type":"feature.started","feature":"F001","agent":"worker"}
  {"ts":"2026-05-24T10:15:00Z","type":"feature.verified","feature":"F001","agent":"worker"}
  {"ts":"2026-05-24T10:15:30Z","type":"feature.completed","feature":"F001","agent":"worker"}
  {"ts":"2026-05-24T10:16:00Z","type":"git.committed","hash":"abc123","features":["F001"]}
  ```

### 其他可借鉴的模式

| 模式 | 来源 | 可借鉴之处 |
|------|------|-----------|
| **Feature Flag 驱动** | 渐进式发布 | 每个 feature 可作为 feature flag，控制"上线"顺序 |
| **Pulumi Preview→Apply** | IaC 工具 | Worker Agent 提交前先 preview git diff（先预览变更再确认执行） |
| **Git Worktree 隔离** | opencode-worktree | 每个功能在独立 worktree 中开发，完成后合并 |
| **pre-commit Hook** | Git 钩子 | 将三层保护从 prompt 指令升级为 pre-commit hook 自动执行 |
| **功能依赖图** | Taskmaster | 在 `feature_list.json` 中添加 `depends_on` 字段 |
| **SOP 约束** | MetaGPT | 标准操作流程约束 agent 行为（类似 LRF 的边界规则） |

---

## 四、LRF 的独特差异化总结

对比所有竞品后，LRF 仍然有 4 个独特优势：

| 差异点 | LRF | 最接近的竞品 |
|--------|-----|-------------|
| **feature_list.json 声明式任务定义** | 每个 feature 有 id + steps + passes 布尔值 | Taskmaster（但无 steps 验证步骤） |
| **双 Agent 角色分离** | Initializer（规划）vs Worker（执行） | Cline Plan/Act（但不区分 agent 实例） |
| **三层文件保护** | 红/黄/绿分层 + 沙盒 + Git 检测 | conductor Smart Revert（但无文件级分层） |
| **会话中断恢复** | feature_list + progress.md + git commit | LangGraph checkpoint（但不是 opencode 原生） |

---

## 五、对方案 E 实施的影响

### 可以组合使用的现有插件

| 能力 | 现有插件 | LRF 自研 | 理由 |
|------|---------|---------|------|
| 后台执行 | opencode-background-agents | ✅ 用现成 | 已有成熟方案 |
| 定时调度 | opencode-scheduler | ✅ 用现成 | 增强 auto-run.sh |
| 记忆持久化 | opencode-supermemory | ✅ 用现成 | 跨会话记忆 |
| worktree 隔离 | opencode-worktree | ✅ 用现成 | 替代沙盒机制 |
| 任务编排 | subtask2 | ❌ 自研 | LRF 需要声明式任务定义 |
| 文件保护 | 无 | ❌ 自研 | 现有插件无此能力 |
| 状态管理 | 无 | ❌ 自研 | 现有插件无 feature_list 模式 |

### 可借鉴的架构参考

| 参考来源 | 借鉴内容 |
|---------|---------|
| **micode** | 三阶段工作流 + 12 Agent 架构 |
| **conductor** | Track 系统（spec.md + plan.md）、Smart Revert |
| **Taskmaster** | PRD→任务树分解 + next / expand 命令 |
| **LangGraph** | Checkpoint 状态快照 + Interrupt 机制 |
| **Temporal.io** | Workflow→Activity 持久执行模型 |
| **opencode-workspace** | 每个代理的细粒度权限配置 |

### 建议的增强方向

1. 添加 `core/session_state.json`（类似 LangGraph checkpoint）
2. 在 `feature_list.json` 中添加 `depends_on` 功能依赖字段
3. 将 Git 变更检测从 prompt 指令升级为 `pre-commit` hook
4. 添加 `event_log.jsonl` 记录结构化事件流（Event Sourcing）

---

## 六、关键结论

1. **opencode 生态中没有完整覆盖 LRF 的插件**。最接近的是 oh-my-openagent（功能最全面）和 conductor（保护最好），但都没有声明式任务定义 + 三层文件保护。

2. **外部工具中 Taskmaster 最接近 LRF**（85% 相似度），但 Taskmaster 是通用任务管理，LRF 是 agent 编排框架，定位不同。

3. **LRF 的独特价值**在于 `feature_list.json` 声明式任务定义 + 双 Agent 角色分离 + 三层文件保护 + 会话中断恢复，这四点组合在所有竞品中都是独一无二的。

4. **方案 E 的实施应组合使用现有插件**（background-agents、scheduler、worktree），只自研 LRF 独有的部分（任务编排、文件保护、状态管理）。
