# 🚀 Onboarding 快速启动指南

## ⚠️ 页面不显示问题已修复

之前的问题：`onboarding.jsp` 直接引用 TypeScript 源码导致 404 错误。

**解决方案**：使用 iframe 嵌入 Vue 开发服务器

## 📝 使用步骤

### 1️⃣ 启动 Vue 开发服务器

**双击运行：**
```
start-onboarding.bat
```

这会自动：
- 启动 Vite 服务器（端口 5173）
- 打开浏览器访问 onboarding 页面

**或手动运行：**
```bash
cd ai-music-onboarding
npm run dev:integration
```

### 2️⃣ 访问页面

现在有两种访问方式：

#### 方式 A：直接访问 Vue 服务器（推荐）
```
http://localhost:5173/onboarding/?uid=17412370851
```

#### 方式 B：通过 JSP（使用 iframe）
```
http://localhost:8083/onboarding.jsp?uid=17412370851
```

### 3️⃣ 测试主页跳转

访问主页：
```
http://localhost:8083/index.jsp?uid=17412370851
```

如果未完成 onboarding，会自动跳转到 onboarding 页面！

## 🔧 工作原理

```
用户访问 index.jsp
    ↓
onboarding-check.js 检查
    ↓
检查 Vue 服务器是否运行（端口 5173）
    ↓
如果未运行 → 显示警告，不跳转
如果运行中 → 跳转到 onboarding.jsp
    ↓
onboarding.jsp 使用 iframe 加载 Vue 应用
    ↓
用户完成 onboarding
    ↓
跳回 index.jsp
```

## 🎯 关键改进

### ✅ 1. 服务器检测

现在会先检查 Vue 开发服务器是否可用：

```javascript
// 检查服务器
fetch('http://localhost:5173/onboarding/')
    .then(() => { /* 可用 */ })
    .catch(() => { /* 不可用，不跳转 */ })
```

### ✅ 2. iframe 嵌入

`onboarding.jsp` 使用 iframe：

```html
<iframe src="http://localhost:5173/onboarding/"></iframe>
```

这样：
- 不需要构建到 JSP 目录
- 支持热重载
- 开发体验更好

### ✅ 3. 加载提示

显示友好的加载界面，服务器未启动时显示提示。

## 🐛 常见问题

### Q: 页面显示"Vue 开发服务器未启动"
**A**: 运行 `start-onboarding.bat`

### Q: 主页没有自动跳转
**A**: 检查浏览器控制台是否有 `[Onboarding]` 日志

### Q: iframe 显示空白
**A**: 
1. 确认 Vite 服务器已启动
2. 检查端口 5173 是否被占用
3. 查看浏览器控制台错误

### Q: 清除状态重新测试
**A**: 
```javascript
// 浏览器控制台执行
localStorage.clear();
location.reload();
```

## 📊 完整测试流程

1. **启动服务器**
   ```bash
   start-onboarding.bat
   ```

2. **访问主页**
   ```
   http://localhost:8083/index.jsp?uid=17412370851
   ```
   应该自动跳转到 onboarding

3. **完成 onboarding**
   完成 10 步流程

4. **验证跳转**
   完成后应该跳回 index.jsp

5. **再次访问**
   刷新页面，应该正常显示（不再跳转）

## 🎨 开发模式 vs 生产模式

### 开发模式（推荐）
```bash
npm run dev:integration
```
- ✅ 热重载
- ✅ 实时编译
- ❌ 需要运行服务器

### 生产模式
```bash
npm run build:integration
```
- ✅ 不需要运行服务器
- ✅ 加载更快
- ❌ 需要重新构建

## 💡 提示

1. **保持服务器运行**
   - onboarding 检查需要访问端口 5173
   - 关闭服务器后，主页不会跳转

2. **测试不同用户**
   ```javascript
   localStorage.setItem('userId', 'test_user_2');
   location.reload();
   ```

3. **查看日志**
   打开浏览器控制台，查看 `[Onboarding]` 开头的日志

4. **跳过检查**
   某些页面不需要检查时，在页面顶部添加：
   ```javascript
   window.SKIP_ONBOARDING_CHECK = true;
   ```

## 📞 故障排查

### 检查服务器状态
```bash
# 查看端口 5173
netstat -ano | findstr 5173
```

### 重启服务器
```bash
# 停止：Ctrl+C
# 重新启动
start-onboarding.bat
```

### 清除缓存
```javascript
// 浏览器控制台
localStorage.clear();
sessionStorage.clear();
location.reload();
```

## ✅ 验证成功

成功的标志：
- ✅ 访问 index.jsp 自动跳转到 onboarding
- ✅ 完成 onboarding 后跳回
- ✅ 再次访问不再跳转
- ✅ 浏览器控制台无错误

🎉 现在可以正常使用了！
