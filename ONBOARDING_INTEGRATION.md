# Onboarding 集成方案

## 🎯 功能说明

现在当用户访问 `index.jsp` 时，会自动检查是否完成 onboarding：
- **未完成** → 自动跳转到 `onboarding.jsp`
- **已完成** → 正常显示 `index.jsp`

## 📁 新增文件

1. **`static/js/onboarding-check.js`** - 前端检查逻辑
2. **`index-entry.jsp`** - 入口页面（可选）

## 🔧 集成步骤

### 方法一：自动检查（推荐）

已在 `common.jsp` 中添加了检查脚本，所有引用了 `common.jsp` 的页面都会自动检查。

**工作原理：**
```javascript
// 页面加载时
1. 获取用户 ID（从 URL 或 localStorage）
2. 检查 localStorage 中的完成状态
3. 如未完成，保存当前 URL 并跳转到 onboarding.jsp
4. 完成后跳回原页面
```

### 方法二：手动检查

在特定页面中添加检查：

```jsp
<%@ include file="/static/js/onboarding-check.js" %>
<script>
  // 页面加载时调用
  window.OnboardingCheck.check();
</script>
```

## 🚀 使用流程

### 1. 用户首次访问

```
用户访问 http://localhost:8083/index.jsp?uid=17412370851
    ↓
onboarding-check.js 检测到未完成
    ↓
跳转到 http://localhost:8083/onboarding.jsp?uid=17412370851
    ↓
用户完成 10 步 onboarding
    ↓
保存到 Redis + localStorage
    ↓
跳回 http://localhost:8083/index.jsp?uid=17412370851
```

### 2. 用户再次访问

```
用户访问 http://localhost:8083/index.jsp?uid=17412370851
    ↓
onboarding-check.js 检测到已完成
    ↓
正常显示 index.jsp 内容
```

## 📝 配置说明

### localStorage 键值

- `onboarding_completed_{uid}` - 完成状态（true/false）
- `onboarding_return_url` - 完成后返回的 URL
- `userId` - 用户 ID（未登录时）

### URL 参数

- `uid` - 用户 ID，例如：`?uid=17412370851`

## 🎨 Vue 开发服务器

### 启动方式

**双击启动：**
```
start-onboarding.bat
```

**命令行启动：**
```bash
cd ai-music-onboarding
npm run dev:integration
```

### 访问地址

- **开发模式**：`http://localhost:5173/onboarding/?uid=17412370851`
- **生产模式**：`http://localhost:8083/onboarding.jsp?uid=17412370851`

## ⚙️ 高级配置

### 1. 修改检查逻辑

编辑 `static/js/onboarding-check.js`：

```javascript
// 添加自定义检查条件
if (/* 你的条件 */) {
    // 跳转到 onboarding
    window.location.href = `/onboarding.jsp?uid=${uid}`;
}
```

### 2. 跳过检查

某些页面可能不需要检查（如登录页）：

```jsp
<!-- 在 common.jsp 之前添加 -->
<script>
  window.SKIP_ONBOARDING_CHECK = true;
</script>
<%@ include file="common.jsp" %>
```

然后在 `onboarding-check.js` 中添加：

```javascript
if (window.SKIP_ONBOARDING_CHECK) {
    return;
}
```

### 3. 自定义返回 URL

```javascript
// 在 onboarding 完成前设置
localStorage.setItem('onboarding_return_url', '/custom-page.jsp');
```

## 🐛 调试技巧

### 查看检查日志

打开浏览器控制台，会看到：

```
[Onboarding] 用户未完成 onboarding，跳转...
[Onboarding] 保存返回 URL: http://localhost:8083/index.jsp
```

### 强制重新显示 onboarding

```javascript
// 清除完成状态
localStorage.removeItem('onboarding_completed_17412370851');
// 刷新页面
location.reload();
```

### 测试不同用户

```javascript
// 设置不同用户 ID
localStorage.setItem('userId', 'test_user_123');
// 清除状态
localStorage.removeItem('onboarding_completed_test_user_123');
// 刷新
location.reload();
```

## 📊 数据流

```
用户完成 onboarding
    ↓
Vue 应用保存到 Redis
    ↓
同时设置 localStorage
    ↓
跳转到原页面
    ↓
onboarding-check.js 检查 localStorage
    ↓
允许访问 index.jsp
```

## ⚠️ 注意事项

1. **脚本加载顺序**
   - `onboarding-check.js` 必须在 `common.jsp` 之前加载
   - 确保在其他脚本之前执行检查

2. **跨域问题**
   - Vue 开发服务器（5173）→ 后端（8083）需要 CORS
   - 已在 `vite.integration.config.ts` 中配置

3. **用户状态同步**
   - 已登录：数据存 Redis + localStorage
   - 未登录：数据存 localStorage

4. **性能优化**
   - 检查逻辑在 DOMContentLoaded 后 100ms 执行
   - 避免阻塞页面渲染

## 🎯 完整测试流程

1. 清除浏览器数据
   ```javascript
   localStorage.clear();
   ```

2. 访问 `http://localhost:8083/index.jsp?uid=17412370851`

3. 应该自动跳转到 onboarding 页面

4. 完成 10 步流程

5. 应该自动跳回 index.jsp

6. 刷新页面，应该正常显示（不再跳转）

7. 再次测试新用户
   ```javascript
   localStorage.removeItem('onboarding_completed_17412370851');
   location.reload();
   ```

## 📞 故障排查

### Q: 没有自动跳转
A: 检查浏览器控制台是否有 `[Onboarding]` 日志

### Q: 完成后没有跳回
A: 检查 `onboarding_return_url` 是否正确设置

### Q: Vue 页面空白
A: 确保 Vite 开发服务器已启动，访问正确的端口

### Q: 样式加载失败
A: 检查 base 路径配置，确保是 `/onboarding/`
