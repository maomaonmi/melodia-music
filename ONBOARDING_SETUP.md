# AI Music Onboarding 集成指南

## 🚀 快速启动

### 方法一：一键启动（推荐）

在项目根目录双击运行：
```bash
start-onboarding.bat
```

这会自动：
1. 启动 Vite 开发服务器（端口 5173）
2. 配置代理到后端（http://localhost:8084）
3. 自动打开浏览器访问 onboarding 页面

### 方法二：手动启动

```bash
cd ai-music-onboarding
npm run dev:integration
```

然后访问：
- http://localhost:5173/onboarding/?uid=17412370851
- 或 http://localhost:8084/onboarding.jsp?uid=17412370851

## 📁 文件结构

```
音乐网站/
├── ai-music-onboarding/          # Vue onboarding 应用
│   ├── src/
│   │   ├── components/
│   │   │   └── steps/           # onboarding 步骤组件
│   │   ├── views/
│   │   │   └── OnboardingView.vue  # 主页面
│   │   ├── stores/
│   │   │   └── onboarding.ts    # 状态管理
│   │   └── main.ts              # 入口文件
│   ├── vite.integration.config.ts  # 集成配置
│   └── package.json
├── src/main/webapp/
│   ├── onboarding.jsp           # JSP 包装页面
│   └── onboarding/              # 构建输出目录（自动生成）
└── start-onboarding.bat         # 一键启动脚本
```

## 🔧 配置说明

### Vite 集成配置

`vite.integration.config.ts` 关键配置：
- **输出目录**: `src/main/webapp/onboarding`
- **Base 路径**: `/onboarding/`
- **代理**: `/api` → `http://localhost:8084`
- **CORS**: 已启用

### JSP 页面

`onboarding.jsp` 简单包装：
```jsp
<div id="app"></div>
<script type="module" src="${pageContext.request.contextPath}/onboarding/main.ts"></script>
```

## 🎯 使用流程

### 1. 首次访问（未完成 onboarding）

访问：`http://localhost:8084/onboarding.jsp?uid=17412370851`

- ✅ 显示 10 步 onboarding 流程
- ✅ 数据保存到 Redis
- ✅ 完成后跳转到主页

### 2. 已完成 onboarding

访问：`http://localhost:8084/onboarding.jsp?uid=17412370851`

- ✅ 自动检测已完成
- ✅ 直接跳转到 `index.jsp?uid=17412370851`

### 3. 未登录用户

访问：`http://localhost:5173/onboarding/`

- ✅ 使用 localStorage 存储数据
- ✅ 不强制跳转

## 📝 API 接口

### 检查 onboarding 状态
```
GET /api/onboarding/status?userId=17412370851
```

响应：
```json
{
  "code": 200,
  "data": {
    "completed": true,
    "userData": { ... }
  }
}
```

### 保存步骤数据
```
POST /api/onboarding/step
```

请求体：
```json
{
  "userId": "17412370851",
  "step": 1,
  "data": {
    "gender": "male",
    "age": 25
  }
}
```

## 🛠️ 开发模式

### 独立开发（不连接后端）
```bash
npm run dev
```
访问：http://localhost:5173/

### 集成开发（连接后端）
```bash
npm run dev:integration
```
访问：http://localhost:5173/onboarding/?uid=17412370851

## 📦 生产构建

### 构建到 JSP 目录
```bash
npm run build:integration
```

输出：`src/main/webapp/onboarding/`

### 验证构建
1. 启动 Tomcat/Jetty 服务器
2. 访问：`http://localhost:8084/onboarding.jsp`

## 🎨 Onboarding 步骤

1. **个人信息** - 性别、年龄
2. **音质检测** - 是否关注音质问题
3. **曲风选择** - 喜欢的音乐类型
4. **心情选择** - 偏好的情绪
5. **版权服务** - 是否使用版权保护
6. **声音克隆** - 是否使用声音克隆
7. **AI 翻唱** - 一键翻唱功能
8. **模型组件** - 音乐效果选择
9. **音乐播放器** - Stable Audio 引擎
10. **最终功能** - MV 制作等

## ⚠️ 注意事项

1. **端口要求**:
   - Vite 开发服务器：5173
   - 后端服务器：8084

2. **跨域配置**:
   - Vite 已配置 CORS
   - 后端需要允许跨域请求

3. **用户状态**:
   - 已登录：数据存 Redis，根据完成状态跳转
   - 未登录：数据存 localStorage，不跳转

4. **测试重置**:
   - 访问时加 `?reset=1` 参数清除本地状态
   - 例如：`http://localhost:5173/onboarding/?reset=1`

## 🐛 常见问题

### Q: 样式加载失败
A: 检查 base 路径配置，确保是 `/onboarding/`

### Q: API 请求失败
A: 检查后端是否在 8084 端口运行

### Q: 无法跳转
A: 检查 localStorage 中的 `onboarding_completed` 标志

### Q: 数据未保存
A: 检查 Redis 连接和 API 接口

## 📞 技术支持

如有问题，请检查：
1. 浏览器控制台错误
2. Vite 服务器日志
3. 后端 API 日志
