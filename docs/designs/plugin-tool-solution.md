# 方案选型：LRF 框架的跨项目复用方案

> 日期：2026-05-22（选型），2026-05-24（竞品调研补充）
> 状态：已选型 + 竞品调研完成，待实施
> 选定方案：方案 E（opencode Plugin + Custom Tool）
> 竞品调研：[competitor-landscape.md](./competitor-landscape.md)

---

## 背景

当前 LRF（Long Running Agent Framework）通过 `cp -r` 复制到目标项目使用。这种方式存在以下问题：

- 框架升级需要逐个项目手动同步
- `core/`、`prompts/`、`templates/` 目录混入目标项目，结构混乱
- 保护机制依赖 prompt 自觉遵守，缺少程序化强制执行
- 每个项目都带一套完整的框架文件，冗余

**目标**：找到一种方式，让 LRF 框架能优雅地复用到任何 opencode 项目中。

---

## 方案对比

### 方案 A：复制框架到目标项目（当前方式）

**做法**：`cp -r long-running-agent my-project && cd my-project`

| 维度 | 评价 |
|------|------|
| 安装 | 每个项目 `cp -r` |
| 项目侵入 | `core/`、`prompts/`、`templates/` 混入项目 |
| 保护机制 | 靠 prompt + git 手动检查 |
| 状态管理 | Agent 直接读写 JSON |
| 升级框架 | 逐个项目手动同步 |
| 复杂度 | 低 |

**结论**：适合一次性项目，不可复用。

---

### 方案 B：全局 Skill

**做法**：将核心逻辑封装为 `~/.config/opencode/skills/long-running-agent/SKILL.md`

**问题**：
- Skill 只是纯指令文本，不能携带 `templates/` 目录、`template.json` 等资源文件
- 不能保存 `feature_list.json`、`progress.md` 到特定位置
- 没有执行脚本的逻辑
- Skill 无法定义权限、无法切换模型

**结论**：Skill 太薄，只能承载 prompt 部分，无法承载整个框架。

---

### 方案 C：全局 Agents

**做法**：将 Initializer 和 Worker 定义为 `~/.config/opencode/agents/lrf-initializer.md` 和 `lrf-worker.md`

**优点**（相比 Skill）：
- 可以配置独立的模型、温度、权限、最大步数
- opencode 原生机制，全局可用

**问题**：
- Agent 也是纯 prompt + 配置，不能携带资源文件
- 模板资源（`template.json`、`task_spec.md`、`validation.md`）需要另行解决
- `auto-run.sh` 无法集成

**结论**：比 Skill 更强，但仍然无法携带资源文件。

---

### 方案 D：Hybrid — Skill + Agent + 模板仓库

**做法**：将框架拆分为三层：

```
第 1 层：全局 Agent（角色定义）
~/.config/opencode/agents/
├── lrf-initializer.md
└── lrf-worker.md

第 2 层：全局 Skill（工作流指令）
~/.config/opencode/skills/long-running-agent/SKILL.md

第 3 层：项目级模板（资源文件）
目标项目中：
.lrf/
├── templates/
├── core/
└── auto-run.sh
```

**优点**：Agent 和 Skill 全局复用，项目只带 `.lrf/` 目录
**缺点**：保护机制仍靠 prompt，缺少程序化强制执行

---

### 方案 E（选定）：Plugin + Custom Tool

**做法**：用 TypeScript 编写 opencode 插件和自定义工具，将整个框架注册为 opencode 扩展。

```
全局安装（~/.config/opencode/）
├── agents/
│   ├── lrf-initializer.md        # 角色：初始化 Agent
│   └── lrf-worker.md             # 角色：执行 Agent
├── skills/
│   └── long-running-agent/
│       ├── SKILL.md              # 指令集：工作流 + 边界规则
│       └── resources/
│           ├── templates/        # 资源：任务模板
│           └── scripts/
│               └── auto-run.sh   # 资源：自动运行脚本
├── plugins/
│   └── lrf-plugin.ts            # 引擎：三重保护 + 上下文注入
└── tools/
    └── lrf.ts                   # 工具：init/status/next/complete/protect
```

目标项目中（自动生成）：
```
my-project/
├── .lrf/
│   ├── core/
│   │   ├── config.json
│   │   ├── feature_list.json
│   │   ├── progress.md
│   │   └── known_issues.md
│   └── task_spec.md
├── src/
└── AGENTS.md
```

---

## 选定理由

方案 E 的核心优势：

1. **程序化保护**：Plugin 的 `tool.execute.before` hook 可以在 Edit/Write 执行前拦截，阻止修改红色层文件。这比方案 A-D 纯靠 prompt 约束强得多。

2. **Tool 封装状态修改**：`lrf complete` 是修改 `feature_list.json` 的唯一合法路径，保证只改 `passes` 字段。Agent 不能直接 Edit 该文件。

3. **自动上下文注入**：Plugin 的 `session.created` hook 检测到 `.lrf/` 目录后，自动注入进度和已知问题上下文，不需要 Agent 手动读文件。

4. **全局复用**：所有组件安装在 `~/.config/opencode/`，任何项目都能用。框架升级只需更新全局文件。

5. **项目侵入最小**：目标项目只有 `.lrf/` 一个目录，不污染项目结构。

6. **opencode 原生机制**：Agent、Skill、Plugin、Tool 都是 opencode 的一等公民，不是 hack。

---

## 方案 E 详细设计

### 组件 1：Custom Tool `lrf.ts`

位置：`~/.config/opencode/tools/lrf.ts`

5 个子命令：

| 命令 | 参数 | 功能 | 调用者 |
|------|------|------|--------|
| `lrf init` | template, name, description | 创建 `.lrf/` 目录 + 从 resources 复制模板 | Initializer Agent |
| `lrf status` | 无 | 读取 feature_list.json，返回进度统计 | 任何 Agent |
| `lrf next` | 无 | 返回下一个待完成功能（按优先级排序） | Worker Agent |
| `lrf complete` | feature_id | 安全地将 passes: false 改为 passes: true | Worker Agent |
| `lrf protect` | 无 | 运行 git diff 检查，返回违规列表 | Worker Agent |

关键设计：
- `lrf complete` 是修改 `feature_list.json` 的**唯一合法路径**
- `lrf init` 从 skill resources 复制模板到项目的 `.lrf/` 目录
- `lrf protect` 用 `Bun.$` 执行 `git diff --name-only` 检查变更

### 组件 2：Plugin `lrf-plugin.ts`

位置：`~/.config/opencode/plugins/lrf-plugin.ts`

两个核心 hook：

#### `tool.execute.before`

```
触发时机：Agent 调用 Edit/Write 工具前
逻辑：
  1. 检查目标文件路径
  2. 如果是红色层文件（.lrf/core/config.json, prompts/, templates/）→ 抛错阻止
  3. 如果是黄色层文件（.lrf/core/feature_list.json）且非 lrf complete 调用 → 抛错阻止
  4. 其他文件 → 放行
```

#### `session.created`

```
触发时机：新会话创建时
逻辑：
  1. 检测项目根目录下是否存在 .lrf/ 目录
  2. 如果存在，读取 config.json、progress.md、known_issues.md
  3. 将内容作为上下文注入到会话中
```

### 组件 3：Agents

#### `lrf-initializer.md`

位置：`~/.config/opencode/agents/lrf-initializer.md`

```
Frontmatter 配置：
- description: 长时任务初始化代理 - 拆解任务生成功能列表
- mode: primary
- steps: 50
- permission: edit:allow, bash:allow, skill:allow

Prompt 内容：
- 复用现有 prompts/initializer.md 的逻辑
- 调整为调用 lrf init 工具创建 .lrf/ 目录
- 模板从 skill resources 中获取
```

#### `lrf-worker.md`

位置：`~/.config/opencode/agents/lrf-worker.md`

```
Frontmatter 配置：
- description: 长时任务工作代理 - 每次会话完成一个功能
- mode: primary
- steps: 100
- permission: edit:allow, bash:allow, skill:allow

Prompt 内容：
- 复用现有 prompts/worker.md 的 9 步工作流
- 调整为调用 lrf next / lrf complete / lrf protect 工具
- .lrf/ 替代 core/ 目录
```

### 组件 4：Skill `SKILL.md`

位置：`~/.config/opencode/skills/long-running-agent/SKILL.md`

内容：
- 边界规则（只改 passes、一次一个、先验证后标记等）
- 功能分类定义（functional / style / performance / security）
- 优先级定义（high / medium / low）
- 验证原则和验证方式选择
- known_issues 记录格式
- 进度文件更新格式

资源文件（`resources/`）：
- `templates/web-development/` — Web 开发模板
- `templates/data-analysis/` — 数据分析模板
- `templates/research/` — 研究任务模板
- `templates/documentation/` — 文档编写模板
- `templates/product-requirements/` — 产品需求模板
- `scripts/auto-run.sh` — 自动运行脚本

### 组件 5：安装脚本 `install.sh`

一个 shell 脚本，将所有组件安装到 `~/.config/opencode/`：

```bash
./install.sh
# 复制 agents → ~/.config/opencode/agents/
# 复制 skills → ~/.config/opencode/skills/
# 复制 plugins → ~/.config/opencode/plugins/
# 复制 tools → ~/.config/opencode/tools/
```

---

## 使用流程

### 安装（一次性）

```bash
cd long-running-agent
./install.sh
```

### 新项目使用

```bash
cd my-project
opencode

# 方式 1：切换到 LRF Initializer Agent
# 在 opencode 中按 Tab 切换到 @lrf-initializer
# 描述任务需求，Agent 自动调用 lrf init

# 方式 2：在 build agent 中直接调用
# lrf init --template web-development --name "我的项目" --description "..."
```

### 后续会话

```bash
opencode
# 切换到 @lrf-worker
# Agent 自动获取上下文（Plugin 注入）
# 调用 lrf next 获取下一个功能
# 实现功能后调用 lrf complete F001 标记完成
# 调用 lrf protect 检查变更合规性
```

### 自动运行

```bash
# auto-run.sh 从 skill resources 复制到项目中
~/.config/opencode/skills/long-running-agent/resources/scripts/auto-run.sh
```

---

## 与当前方案的完整对比

| 维度 | 当前（复制框架） | 方案 E（Plugin + Tool） |
|------|------------------|------------------------|
| 安装 | 每个项目 `cp -r` | 一次安装，全局可用 |
| 项目侵入 | `core/`、`prompts/`、`templates/` | 仅 `.lrf/` 目录 |
| 保护机制 | prompt + git 手动检查 | Plugin 自动拦截 + Tool 强制路径 |
| 状态管理 | Agent 直接读写 JSON | Tool 封装，保证只改 passes |
| 升级框架 | 逐个项目手动同步 | 更新全局文件即可 |
| 上下文恢复 | Agent 手动读文件 | Plugin 自动注入 |
| 模板选择 | 手动交互 | `lrf init --template xxx` |
| 复杂度 | 低 | 中高（需要写 TS 代码） |

---

## 分步实施路线图

### Phase 1：核心工具（优先）

- [ ] 实现 `lrf.ts`（init / status / next / complete / protect）
- [ ] 实现 `lrf-plugin.ts`（tool.execute.before 保护）
- [ ] 编写 `install.sh`

### Phase 2：Agent 迁移

- [ ] 将 `prompts/initializer.md` 迁移为 `lrf-initializer.md` Agent
- [ ] 将 `prompts/worker.md` 迁移为 `lrf-worker.md` Agent
- [ ] 调整 Agent prompt 中的路径（core/ → .lrf/）

### Phase 3：Skill + 资源

- [ ] 创建 `SKILL.md`（边界规则 + 工作流指令）
- [ ] 将 `templates/` 迁移到 `resources/templates/`
- [ ] 将 `auto-run.sh` 迁移到 `resources/scripts/`

### Phase 4：验证 + 文档

- [ ] 在一个新项目中完整测试流程
- [ ] 更新 README.md
- [ ] 编写迁移指南

---

## 参考资料

- [opencode 官方文档](https://opencode.ai/docs)
- [opencode Plugin API](https://opencode.ai/docs/plugins)
- [opencode Custom Tools](https://opencode.ai/docs/tools)
- [opencode Agents](https://opencode.ai/docs/agents)
- [opencode Skills](https://opencode.ai/docs/skills)
- [Anthropic Engineering Blog: Effective Harnesses for Long Running Agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [Anthropic: Building Effective Agents](https://anthropic.com/engineering/building-effective-agents)
- [Claude Agent SDK](https://platform.claude.com/docs/en/agent-sdk/overview)

---

## 竞品调研补充（2026-05-24）

> 详细调研见 [competitor-landscape.md](./competitor-landscape.md)

### 可组合使用的现有插件

| 能力 | 现有插件 | 说明 |
|------|---------|------|
| 后台执行 | [opencode-background-agents](https://github.com/kdcokenny/opencode-background-agents) (259 stars) | 异步后台代理，fire-and-forget 委托 |
| 定时调度 | [opencode-scheduler](https://github.com/different-ai/opencode-scheduler) (368 stars) | Cron 定时执行，防重叠，超时保护 |
| 记忆持久化 | [opencode-supermemory](https://github.com/supermemoryai/opencode-supermemory) (1.2k stars) | 跨会话持久记忆 |
| worktree 隔离 | [opencode-worktree](https://github.com/kdcokenny/opencode-worktree) (558 stars) | Git worktree 自动创建/清理 |

### 必须自研的部分

| 能力 | 原因 |
|------|------|
| 声明式任务定义（feature_list.json） | 现有插件无此模式 |
| 三层文件保护（红/黄/绿分层） | 现有插件无文件级保护 |
| 双 Agent 角色（Initializer + Worker） | 现有插件无角色分离编排 |
| 任务编排循环（auto-run + 进度检测） | 现有插件无 feature_list 驱动的循环 |

### 可借鉴的架构参考

| 来源 | 借鉴内容 |
|------|---------|
| [micode](https://github.com/vtemian/micode) | 三阶段工作流 + 12 Agent 架构、Ledger 跨会话状态 |
| [conductor](https://github.com/derekbar90/opencode-conductor) | Track 系统（spec.md + plan.md）、Smart Revert |
| [Taskmaster](https://github.com/eyaltoledano/claude-task-master) | PRD→任务树分解 + `next` / `expand` 命令 |
| [LangGraph](https://github.com/langchain-ai/langgraph) | Checkpoint 状态快照 + Interrupt 机制 |
| [Temporal.io](https://temporal.io) | Workflow→Activity 持久执行模型 |

### LRF 的 4 个独特优势

1. **feature_list.json 声明式任务定义** — 每个 feature 有 id + steps + passes 布尔值
2. **双 Agent 角色分离** — Initializer（规划）vs Worker（执行）
3. **三层文件保护** — 红/黄/绿分层 + 沙盒 + Git 检测
4. **会话中断恢复** — feature_list + progress.md + git commit

### 建议的增强方向

- 在 `feature_list.json` 中添加 `depends_on` 功能依赖字段
- 添加 `core/session_state.json`（类似 LangGraph checkpoint）
- 将 Git 变更检测升级为 `pre-commit` hook
- 添加 `event_log.jsonl` 记录结构化事件流
