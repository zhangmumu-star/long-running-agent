# 快速开始指南

本指南帮助你快速上手长时间运行代理框架。

---

## 1. 准备工作

### 确认环境

```bash
# 检查 opencode
opencode --version

# 检查 git
git --version
```

### 复制框架

```bash
# 复制到你的项目目录
cp -r lrf-test-template-01 my-project
cd my-project
```

---

## 2. 初始化任务

### 启动 opencode

```bash
opencode
```

### 输入初始化提示词

```
请阅读 prompts/initializer.md 并按照其中的指示开始工作。
```

### 选择模板

代理会询问任务类型，选择一个：

| 选项 | 模板 | 适合场景 |
|------|------|----------|
| 1 | web-development | Web 应用开发 |
| 2 | data-analysis | 数据分析 |
| 3 | research | 研究任务 |
| 4 | documentation | 文档编写 |
| 5 | product-requirements | 产品需求拆解 |
| 6 | custom | 自定义任务 |

### 填写任务信息

根据代理提示填写：
- 任务名称
- 任务目标
- 主要工作内容

### 确认功能列表

代理会生成功能列表，确认后继续。

---

## 3. 开始工作

### 新会话开始

每次新会话输入：

```
请阅读 prompts/worker.md 并按照其中的指示继续工作。
```

### 工作流程

代理会自动执行：

1. **了解状态** - 读取进度和配置
2. **验证已有功能** - 确保之前的功能正常
3. **选择新功能** - 从列表中选择一个
4. **实现功能** - 编写代码/内容
5. **验证完成** - 测试功能
6. **更新状态** - 标记功能完成
7. **提交进度** - git commit

### 结束会话

代理会在完成一个功能后结束会话。你也可以在任意时刻结束，代理会保存进度。

---

## 4. 监控进度

### 查看进度文件

```bash
cat core/progress.md
```

### 统计完成情况

```bash
# 已完成
grep -c '"passes": true' core/feature_list.json

# 未完成
grep -c '"passes": false' core/feature_list.json
```

### 查看 Git 历史

```bash
git log --oneline -20
```

---

## 5. 常见操作

### 中途修改任务

如果需要修改任务规格：

1. 编辑 `core/task_spec.md`
2. 在新会话中告诉代理规格已更新

### 添加新功能

**注意**：通常不建议添加新功能，可能导致遗漏。

如果确实需要：
1. 编辑 `core/feature_list.json`
2. 添加新功能项
3. 更新 `core/progress.md` 记录

### 回滚到之前状态

```bash
# 查看历史
git log --oneline

# 回滚到某个提交
git checkout <commit-hash>
```

---

## 下一步

- 阅读 [边界限制说明](./boundaries.md)
- 了解 [自定义模板](./create-template.md)
- 参考 [最佳实践](./best-practices.md)
