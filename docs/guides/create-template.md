# 创建自定义模板

如果预置模板不满足你的需求，可以创建自定义任务模板。

---

## 方式一：使用向导（推荐）

### 启动向导

```
请阅读 prompts/template_wizard.md 并按照指示创建新的任务模板。
```

### 回答问题

向导会询问：

1. **基本信息**
   - 模板名称（英文）
   - 显示名称（中文）
   - 任务描述
   - 任务分类

2. **工作流程**
   - 主要工作内容
   - 需要的工具
   - 输入和输出

3. **验证方法**
   - 如何验证完成
   - 验证工具
   - 验证严格程度

4. **功能列表结构**
   - 预计功能数量
   - 功能分类
   - 优先级定义

### 确认并保存

向导会生成模板文件，确认后保存到 `templates/_custom/`。

---

## 方式二：手动创建

### 1. 创建目录

```bash
mkdir -p templates/_custom/my-template
```

### 2. 创建 template.json

```json
{
  "name": "my-template",
  "display_name": "我的模板",
  "description": "模板描述",
  "category": "other",
  "version": "1.0.0",
  "validation": {
    "methods": ["checklist"],
    "strictness": "moderate",
    "requires_manual": false
  },
  "features": {
    "suggested_count": 100,
    "categories": ["category1", "category2"],
    "priority_levels": ["high", "medium", "low"]
  },
  "workflow": {
    "tools": ["工具列表"],
    "inputs": ["输入列表"],
    "outputs": ["输出列表"]
  },
  "constraints": {
    "can_modify_passes_only": true,
    "one_feature_per_session": true,
    "must_verify_before_mark": true,
    "must_commit_before_exit": true
  }
}
```

### 3. 创建 task_spec.md

任务规格模板，定义：
- 任务概述
- 工作流程
- 验证标准
- 输出产物

### 4. 创建 validation.md

验证方法说明，定义：
- 验证方式
- 验证步骤
- 验证清单
- 常见问题

### 5. 创建 init.sh（可选）

如果需要初始化脚本：

```bash
#!/bin/bash
# 初始化脚本
```

---

## 模板字段说明

### template.json

| 字段 | 类型 | 必需 | 说明 |
|------|------|------|------|
| name | string | ✅ | 模板标识（英文） |
| display_name | string | ✅ | 显示名称 |
| description | string | ✅ | 模板描述 |
| category | string | ✅ | 分类 |
| version | string | ✅ | 版本号 |
| validation | object | ✅ | 验证配置 |
| features | object | ✅ | 功能配置 |
| workflow | object | ✅ | 工作流配置 |
| constraints | object | ✅ | 边界限制 |

### validation 对象

| 字段 | 类型 | 说明 |
|------|------|------|
| methods | array | 验证方法列表 |
| strictness | string | 严格程度：strict/moderate/loose |
| requires_manual | boolean | 是否需要人工验证 |

### features 对象

| 字段 | 类型 | 说明 |
|------|------|------|
| suggested_count | number | 建议功能数量 |
| categories | array | 功能分类列表 |
| priority_levels | array | 优先级列表 |

### constraints 对象

| 字段 | 类型 | 说明 |
|------|------|------|
| can_modify_passes_only | boolean | 只能修改 passes 字段 |
| one_feature_per_session | boolean | 每次会话一个功能 |
| must_verify_before_mark | boolean | 验证后才能标记完成 |
| must_commit_before_exit | boolean | 退出前必须提交 |

---

## 使用自定义模板

创建后，在初始化时选择：

```
我选择 custom 模板
模板名称是：my-template
```

或直接指定：

```
我使用自定义模板：my-template
```

---

## 示例：创建测试任务模板

### template.json

```json
{
  "name": "testing",
  "display_name": "测试任务",
  "description": "适用于编写测试用例和测试脚本",
  "category": "development",
  "version": "1.0.0",
  "validation": {
    "methods": ["automated-test", "coverage-check"],
    "strictness": "strict",
    "requires_manual": false
  },
  "features": {
    "suggested_count": 80,
    "categories": ["unit-test", "integration-test", "e2e-test"],
    "priority_levels": ["high", "medium", "low"]
  },
  "workflow": {
    "tools": ["Jest", "Mocha", "Cypress"],
    "inputs": ["源代码", "需求文档"],
    "outputs": ["测试用例", "测试报告"]
  },
  "constraints": {
    "can_modify_passes_only": true,
    "one_feature_per_session": true,
    "must_verify_before_mark": true,
    "must_commit_before_exit": true,
    "coverage_threshold": 80
  }
}
```

### task_spec.md

```markdown
# 测试任务 - 任务规格模板

## 概述
此模板用于编写测试用例和测试脚本。

## 测试范围
- 单元测试
- 集成测试
- 端到端测试

## 验证标准
- 测试通过率 100%
- 代码覆盖率 ≥ 80%
```

### validation.md

```markdown
# 测试任务 - 验证方法

## 验证方式
1. 运行测试套件
2. 检查覆盖率

## 命令
npm test
npm run coverage
```
