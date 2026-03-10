# Web 开发 - 任务规格模板

## 概述

此模板用于前后端分离的 Web 应用开发任务。

---

## 基本信息

| 字段 | 内容 |
|------|------|
| **项目名称** | [填写项目名称] |
| **前端技术栈** | [如 Vue 3 + Vite + TypeScript] |
| **后端技术栈** | [如 Spring Boot 3 + Java 17] |
| **UI 框架** | [如 Element Plus / Naive UI] |

---

## 项目概述

### 描述

[描述项目的主要功能和目标用户]

### 核心功能

- [核心功能 1]
- [核心功能 2]
- [核心功能 3]

---

## 技术架构

### 前端

| 组件 | 技术 |
|------|------|
| 框架 | [框架名称和版本] |
| 构建工具 | [Vite / Webpack] |
| 状态管理 | [Pinia / Vuex] |
| 路由 | [Vue Router / React Router] |
| UI 组件库 | [Element Plus / Naive UI / Ant Design] |
| HTTP 客户端 | [Axios / Fetch] |

### 后端

| 组件 | 技术 |
|------|------|
| 运行时 | [Java 17 / Node.js / Python] |
| 框架 | [Spring Boot / Express / FastAPI] |
| 数据库 | [MySQL / PostgreSQL / MongoDB] |
| 认证 | [JWT / Session / OAuth2] |

### 通信

- API 风格：RESTful / GraphQL
- 数据格式：JSON
- 跨域处理：CORS

---

## 目录结构

```
project/
├── frontend/           # 前端项目
│   ├── src/
│   │   ├── views/      # 页面组件
│   │   ├── components/ # 通用组件
│   │   ├── api/        # API 请求
│   │   ├── stores/     # 状态管理
│   │   ├── router/     # 路由配置
│   │   ├── utils/      # 工具函数
│   │   └── assets/     # 静态资源
│   └── package.json
│
├── backend/            # 后端项目
│   ├── src/
│   │   └── main/
│   │       ├── java/   # Java 代码
│   │       └── resources/
│   └── pom.xml
│
└── core/               # 代理框架核心
    ├── config.json
    ├── feature_list.json
    └── progress.md
```

---

## API 端点

### 认证

| 方法 | 端点 | 描述 |
|------|------|------|
| POST | /api/auth/login | 用户登录 |
| POST | /api/auth/register | 用户注册 |
| POST | /api/auth/logout | 用户登出 |
| GET | /api/auth/me | 获取当前用户 |

### 资源操作

| 方法 | 端点 | 描述 |
|------|------|------|
| GET | /api/{resource} | 列表查询 |
| POST | /api/{resource} | 创建 |
| GET | /api/{resource}/{id} | 详情查询 |
| PUT | /api/{resource}/{id} | 更新 |
| DELETE | /api/{resource}/{id} | 删除 |

---

## UI 布局

### 页面结构

- 顶部导航栏
- 侧边菜单（可选）
- 主内容区域
- 页脚（可选）

### 主要页面

- 登录/注册页
- 首页/仪表盘
- [功能页面 1]
- [功能页面 2]

---

## 设计规范

### 颜色

| 用途 | 颜色值 |
|------|--------|
| 主色调 | #409EFF |
| 成功色 | #67C23A |
| 警告色 | #E6A23C |
| 危险色 | #F56C6C |
| 信息色 | #909399 |

### 字体

- 主字体：Inter, system-ui, sans-serif
- 代码字体：JetBrains Mono, monospace

---

## 验证标准

### 功能验证

1. 启动开发服务器
2. 使用浏览器自动化工具访问页面
3. 执行用户操作
4. 验证预期结果

### API 验证

```bash
# 测试 API 端点
curl http://localhost:8080/api/health
curl -X POST http://localhost:8080/api/auth/login -d '{"username":"test","password":"test"}'
```

### 前端验证

```bash
# 构建并预览
cd frontend && npm run build && npm run preview
```

---

## 已有代码（如适用）

### 当前状态

- [已实现的功能 1]
- [已实现的功能 2]

### 待实现

- [待实现功能 1]
- [待实现功能 2]
