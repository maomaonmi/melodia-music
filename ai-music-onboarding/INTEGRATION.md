# AI 音乐开场引导系统集成指南

## 项目概述

这是一个基于 Vue 3 + Vite 的 AI 音乐开场引导系统，包含9步交互式问卷，用于收集用户偏好并配置个性化 AI 音乐体验。

## 技术栈

- **前端框架**: Vue 3 (Composition API)
- **构建工具**: Vite
- **状态管理**: Pinia
- **动画库**: GSAP
- **HTTP 客户端**: Axios
- **后端存储**: Redis

## 项目结构

```
ai-music-onboarding/
├── src/
│   ├── components/
│   │   ├── steps/              # 引导步骤组件
│   │   │   ├── StepPersonalInfo.vue    # 步骤1: 个人信息
│   │   │   ├── StepQualityCheck.vue    # 步骤2: 歌曲质量
│   │   │   ├── StepGenreSelect.vue     # 步骤3: 曲风选择
│   │   │   ├── StepMoodSelect.vue      # 步骤4: 情绪选择
│   │   │   ├── StepCopyright.vue       # 步骤5: 版权服务
│   │   │   ├── StepVoiceClone.vue      # 步骤6: 声音克隆
│   │   │   └── StepFinal.vue           # 完成页面
│   │   └── AIChatDecoration.vue        # DeepSeek AI 聊天装饰
│   ├── views/
│   │   └── OnboardingView.vue   # 主引导视图
│   ├── stores/
│   │   └── onboarding.ts        # Pinia 状态管理
│   ├── App.vue
│   └── main.ts
├── index.html
├── vite.config.ts
├── tsconfig.json
└── package.json
```

## 后端 API 接口

需要在后端实现以下 API 接口：

### 1. 检查引导状态
```
GET /api/onboarding/status?userId={userId}
Response:
{
  "code": 200,
  "data": {
    "completed": false,
    "userData": null
  }
}
```

### 2. 保存步骤数据
```
POST /api/onboarding/step
Body:
{
  "userId": "string",
  "step": 1,
  "data": {
    "gender": "male",
    "age": 25
  }
}
```

### 3. 保存所有数据
```
POST /api/onboarding/complete
Body:
{
  "userId": "string",
  "data": { ... }
}
```

### 4. 标记引导完成
```
POST /api/onboarding/mark-complete
Body:
{
  "userId": "string",
  "skipped": false,
  "completedAt": "2025-01-01T00:00:00Z"
}
```

### 5. 重置引导状态
```
POST /api/onboarding/reset
Body:
{
  "userId": "string"
}
```

## 与现有音乐网站集成

### 方式一：独立部署（推荐）

1. **构建项目**
```bash
cd ai-music-onboarding
npm install
npm run build
```

2. **部署到服务器**
将 `dist` 目录部署到 Web 服务器，例如：`https://onboarding.yourmusic.com`

3. **在现有网站中添加检测逻辑**

在现有音乐网站的入口文件（如 `index.jsp` 或 `index.html`）中添加以下代码：

```javascript
// 检查是否需要显示引导
async function checkAndShowOnboarding() {
  const userId = getUserId(); // 获取当前用户ID
  
  // 检查 localStorage
  const hasCompleted = localStorage.getItem('onboarding_completed');
  
  if (hasCompleted === 'true') {
    return; // 已完成引导，正常显示网站
  }
  
  // 未登录用户，先显示登录
  if (!userId) {
    // 正常显示网站，用户登录后会在引导系统中处理
    return;
  }
  
  // 已登录但未完成引导，重定向到引导页面
  window.location.href = `https://onboarding.yourmusic.com/?uid=${userId}`;
}

// 页面加载时检查
checkAndShowOnboarding();
```

4. **引导完成后跳转回主站**

在 `OnboardingView.vue` 中修改完成后的跳转逻辑：

```typescript
const finishOnboarding = async () => {
  await store.markOnboardingComplete(false)
  
  // 获取用户ID
  const userId = store.getUserId()
  
  // 跳转回主站
  window.location.href = `https://yourmusic.com/index.jsp?uid=${userId}&onboarding=completed`
}
```

### 方式二：嵌入现有项目

1. **复制文件**
将 `ai-music-onboarding/src` 目录下的文件复制到现有项目的适当位置

2. **安装依赖**
在现有项目中安装所需依赖：
```bash
npm install vue@next pinia gsap axios
```

3. **配置路由**
在现有项目的路由配置中添加引导页面路由：

```javascript
// router/index.js
const routes = [
  {
    path: '/onboarding',
    name: 'Onboarding',
    component: () => import('@/components/onboarding/OnboardingView.vue')
  }
]
```

4. **添加引导检测中间件**

```javascript
// 路由守卫
router.beforeEach((to, from, next) => {
  // 如果是引导页面，直接通过
  if (to.path === '/onboarding') {
    return next()
  }
  
  // 检查是否已完成引导
  const hasCompleted = localStorage.getItem('onboarding_completed')
  
  if (!hasCompleted && to.path !== '/login') {
    // 未完成引导，重定向到引导页面
    return next('/onboarding')
  }
  
  next()
})
```

## Redis 数据结构

```
Key: onboarding:user:{userId}
Value (JSON):
{
  "completed": false,
  "completedAt": null,
  "skipped": false,
  "data": {
    "gender": "male",
    "age": 25,
    "qualityIssue": false,
    "selectedGenres": ["流行", "摇滚"],
    "useGenreFeature": true,
    "selectedMoods": ["happy", "calm"],
    "useCopyright": true,
    "useVoiceClone": false
  },
  "currentStep": 1,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

## 环境变量配置

创建 `.env` 文件：

```
# API 基础地址
VITE_API_BASE_URL=http://localhost:8080

# 主站地址（引导完成后跳转）
VITE_MAIN_SITE_URL=http://localhost:8080/index.jsp
```

## 自定义配置

### 修改步骤数量

编辑 `OnboardingView.vue` 中的 `totalSteps`：

```typescript
const totalSteps = 9 // 修改为实际步骤数
```

### 添加新步骤

1. 在 `components/steps/` 目录创建新的步骤组件
2. 在 `OnboardingView.vue` 中导入并注册组件
3. 在模板中添加步骤渲染逻辑
4. 在 `stores/onboarding.ts` 中添加新字段到 `UserOnboardingData` 接口

### 自定义样式

编辑 `OnboardingView.vue` 中的样式部分，修改颜色主题：

```css
/* 主色调 */
--primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
--primary-color: #667eea;
--secondary-color: #764ba2;
```

## 测试

### 重置引导状态

在浏览器控制台执行：

```javascript
localStorage.removeItem('onboarding_completed')
localStorage.removeItem('onboarding_data')
location.reload()
```

### 带参数访问

```
http://localhost:5173/?uid=123456&reset=true
```

## 注意事项

1. **首次访问检测**: 系统通过 `localStorage` 和 Redis 双重检测，确保用户只经历一次引导
2. **登录状态**: 未登录用户的数据保存在 `localStorage`，登录后自动同步到 Redis
3. **跳过功能**: 用户可以随时跳过引导，数据仍会保存
4. **响应式设计**: 已适配移动端，确保在各种设备上正常显示

## 故障排除

### 引导页面不显示
- 检查 `localStorage` 中是否有 `onboarding_completed`
- 检查浏览器控制台是否有错误信息
- 确认 API 接口正常响应

### 数据未保存
- 检查网络连接
- 确认后端 API 实现正确
- 查看浏览器 Network 面板请求状态

### 样式异常
- 确认 CSS 文件正确加载
- 检查是否有全局样式冲突
- 尝试清除浏览器缓存
