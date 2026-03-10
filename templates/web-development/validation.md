# Web 开发 - 验证方法

## 验证概述

Web 开发任务需要端到端验证，确保功能在真实浏览器环境中正常工作。

---

## 验证方法

### 1. 浏览器自动化测试

使用 Puppeteer / Playwright 进行自动化测试。

**优点**：
- 最接近真实用户体验
- 可以测试 UI 交互
- 可以捕获视觉问题

**步骤**：
1. 启动开发服务器
2. 打开浏览器
3. 导航到目标页面
4. 执行用户操作（点击、输入等）
5. 验证页面状态
6. 截图记录

### 2. API 测试

使用 curl / Postman / httpie 测试后端 API。

**优点**：
- 快速验证后端逻辑
- 可以测试边界情况
- 易于自动化

**示例**：
```bash
# 健康检查
curl http://localhost:8080/api/health

# 登录测试
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123"}'

# 获取数据
curl -H "Authorization: Bearer {token}" \
  http://localhost:8080/api/users
```

### 3. 前端构建测试

验证前端可以正常构建。

```bash
cd frontend
npm run build
npm run preview
```

---

## 验证步骤模板

### 功能验证步骤

```markdown
1. 启动服务
   - 前端：cd frontend && npm run dev
   - 后端：cd backend && ./mvnw spring-boot:run

2. 访问页面
   - 打开 http://localhost:5173
   - 确认页面正常加载

3. 执行操作
   - [具体操作步骤]

4. 验证结果
   - [预期结果]

5. 检查控制台
   - 无错误信息
   - 无警告信息
```

---

## 验证清单

### 功能验证

- [ ] 页面可以正常访问
- [ ] 用户操作响应正确
- [ ] 数据显示正确
- [ ] 错误处理正确
- [ ] 加载状态正确

### UI 验证

- [ ] 布局正确
- [ ] 样式符合设计
- [ ] 响应式布局正常
- [ ] 无视觉 bug（白底白字等）
- [ ] 交互动画流畅

### 性能验证

- [ ] 页面加载时间合理
- [ ] 无内存泄漏
- [ ] API 响应时间合理

### 安全验证

- [ ] 认证机制正常
- [ ] 权限控制正确
- [ ] 无敏感信息泄露

---

## 常见问题

### 问题 1：前端无法连接后端

**原因**：CORS 配置问题

**解决**：
```java
@CrossOrigin(origins = "http://localhost:5173")
```

### 问题 2：页面白屏

**原因**：JavaScript 错误

**解决**：检查浏览器控制台，修复错误

### 问题 3：API 返回 401

**原因**：未登录或 token 过期

**解决**：重新登录获取新 token

---

## 验证工具

| 工具 | 用途 |
|------|------|
| Puppeteer | 浏览器自动化 |
| curl | API 测试 |
| Chrome DevTools | 调试和检查 |
| Lighthouse | 性能审计 |
