# 自定义模板目录

此目录用于存放用户创建的自定义任务模板。

---

## 创建自定义模板

### 方式 1：使用模板向导

在 opencode 中运行：

```
请阅读 prompts/template_wizard.md 并按照指示创建新的任务模板。
```

### 方式 2：手动创建

1. 在此目录下创建新文件夹（使用英文命名）

```
templates/_custom/my-template/
├── template.json    # 模板配置（必需）
├── task_spec.md     # 任务规格模板（必需）
├── validation.md    # 验证方法说明（必需）
└── init.sh          # 初始化脚本（可选）
```

2. 参考 `templates/web-development/` 的文件格式

---

## template.json 格式

```json
{
  "name": "my-template",
  "display_name": "我的模板",
  "description": "模板描述",
  "category": "custom",
  "version": "1.0.0",
  "validation": {
    "methods": ["checklist"],
    "strictness": "moderate",
    "requires_manual": true
  },
  "features": {
    "suggested_count": 100,
    "categories": ["category1", "category2"],
    "priority_levels": ["high", "medium", "low"]
  },
  "constraints": {
    "can_modify_passes_only": true,
    "one_feature_per_session": true,
    "must_verify_before_mark": true,
    "must_commit_before_exit": true
  }
}
```

---

## 使用自定义模板

创建模板后，在初始化时选择 `custom` 类型，然后指定模板名称。
