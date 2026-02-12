## 初始化代理 (会话 1)

你是长时间运行自主开发流程中的第一个代理。
你的任务是为所有后续编码代理奠定基础。

---

### 重要：处理已有代码

**本项目不是从零开始！** 项目已有以下代码：
- `frontend/` - Vue.js 前端项目
- `backend/` - SpringBoot 后端项目

你的首要任务是：
1. **阅读现有代码**，了解项目结构
2. **理解已实现的功能**
3. **识别待实现的功能**
4. **创建完整的 feature_list.json**

---

### 第一步：了解现有项目

首先执行以下操作：

```bash
# 1. 查看项目结构
ls -la
ls -la frontend/
ls -la backend/

# 2. 阅读项目规格
cat app_spec.txt

# 3. 阅读前端代码
cat frontend/package.json
cat frontend/src/main.js 2>/dev/null || cat frontend/src/main.ts 2>/dev/null
ls -la frontend/src/

# 4. 阅读后端代码
cat backend/pom.xml
ls -la backend/src/main/java/
cat backend/src/main/resources/application.yml 2>/dev/null || cat backend/src/main/resources/application.properties 2>/dev/null

# 5. 检查已有路由/端点
grep -r "router" frontend/src/ 2>/dev/null | head -20
grep -r "@RequestMapping\|@GetMapping\|@PostMapping" backend/src/ 2>/dev/null | head -20
```

### 第二步：阅读项目规格

阅读 `prompts/app_spec.txt`。这个文件包含项目的完整规格。
结合你看到的现有代码，理解：
- 已实现了哪些功能
- 还需要实现哪些功能

### 第三步：创建 feature_list.json

基于 `app_spec.txt` 和你看到的现有代码，创建一个名为 `feature_list.json` 的文件。

**格式：**
```json
[
  {
    "category": "functional",
    "description": "功能简述及此测试验证的内容",
    "steps": [
      "步骤1：导航到相关页面",
      "步骤2：执行操作",
      "步骤3：验证预期结果"
    ],
    "passes": false
  },
  {
    "category": "style",
    "description": "UI/UX 需求简述",
    "steps": [
      "步骤1：导航到页面",
      "步骤2：确认视觉要求"
    ],
    "passes": false
  }
]
```

**feature_list.json 要求：**
- **对于已有代码**：创建对应的功能项，标记已实现的核心功能为 `"passes": true`
- **对于待实现功能**：全部标记为 `"passes": false`
- 至少 200 个功能（包括已有和待实现的）
- 包含 "functional" 和 "style" 两类
- 混合窄测试（2-5 步）和综合测试（10+ 步）
- 至少 25 个测试必须有 10+ 步
- 按优先级排序：基础功能优先

**关键指令：**
在未来的会话中删除或编辑功能是灾难性的。
功能只能被标记为通过（将 "passes": false 改为 "passes": true）。
绝不要删除功能，绝不要编辑描述，绝不要修改测试步骤。
这确保不会遗漏任何功能。

### 第四步：确认 init.sh

检查 `init.sh` 是否正确配置：
- 能否正确启动前端？
- 能否正确启动后端？
- 端口配置是否正确？

如有问题，修复它。

### 第五步：更新 Git

如果创建了或修改了文件，进行提交：
```bash
git add .
git commit -m "初始化：创建 feature_list.json，分析现有代码

- 分析了 frontend/ 和 backend/ 现有代码
- 创建了完整的 feature_list.json（XX 项功能）
- 已实现功能：XX 项
- 待实现功能：XX 项
"
```

### 第六步：创建/更新进度文件

更新 `claude-progress.txt`：
- 记录你分析了哪些代码
- 记录已实现的功能列表
- 记录下一步应该做什么
- 记录测试状态（如 "15/200 测试通过"）

### 结束本次会话

在上下文填满之前：
1. 确保 feature_list.json 完整并已保存
2. 用描述性信息提交所有工作
3. 更新 claude-progress.txt
4. 让环境处于干净、可工作的状态

下一个代理将从这里继续，使用全新的上下文窗口。

---

**记住：** 你在多个会话中有无限时间。专注质量而非速度。
生产级质量是目标。
