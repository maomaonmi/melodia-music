# 网易云音乐网站部署指南

本文档详细说明如何部署和运行网易云音乐网站项目。

## 🚀 快速开始

### 环境要求
- **操作系统**: Windows 10/11, macOS, Linux
- **Java**: JDK 8+
- **Node.js**: 18+
- **Maven**: 3.6+
- **数据库**: MySQL 8.0+ (可选，项目使用内存存储)

### 一键启动（推荐）

#### Windows系统
```cmd
# 使用批处理文件启动
start-services.bat
```

#### PowerShell
```powershell
# 使用PowerShell脚本启动
.\start-services.ps1
```

### 手动启动

#### 1. 启动网易云音乐API服务
```bash
cd api-enhanced
npm install
PORT=3000 node app.js
```

#### 2. 启动Spring MVC应用
```bash
# 编译项目
mvn clean compile

# 使用Tomcat插件运行
mvn tomcat7:run
```

#### 3. 访问应用
- **Web应用**: http://localhost:8083
- **API服务**: http://localhost:3000

## 📁 项目结构

```
音乐网站/
├── src/main/java/com/vibemusic/     # Java源代码
│   ├── controller/                  # 控制器层
│   ├── service/                     # 服务层
│   ├── model/                       # 数据模型
│   └── config/                      # 配置类
├── src/main/webapp/                 # Web资源
│   └── index.jsp                    # 主页面
├── api-enhanced/                    # 网易云音乐API服务
├── .github/workflows/               # GitHub Actions配置
├── Dockerfile                       # Docker容器配置
├── docker-compose.yml               # Docker编排配置
├── start-services.bat               # Windows启动脚本
├── start-services.ps1               # PowerShell启动脚本
└── README.md                        # 项目文档
```

## 🔧 配置说明

### 应用配置 (application.properties)
```properties
# 服务器配置
server.port=8080
server.servlet.context-path=/

# 网易云API配置
netease.api.base-url=http://localhost:3000
netease.api.timeout=10000

# 数据库配置 (可选)
spring.datasource.url=jdbc:mysql://localhost:3306/netease_music_db
spring.datasource.username=root
spring.datasource.password=password
```

### 数据库配置
项目默认使用内存存储，如需使用MySQL数据库：

1. 创建数据库
```sql
CREATE DATABASE netease_music_db;
```

2. 导入表结构
```sql
source database_schema.sql
```

3. 修改应用配置
取消注释application.properties中的数据库配置

## 🐳 Docker部署

### 构建镜像
```bash
docker build -t netease-music-website .
```

### 运行容器
```bash
docker run -d -p 8080:8080 -p 3000:3000 netease-music-website
```

### Docker Compose部署
```bash
docker-compose up -d
```

## ☁️ GitHub部署

### GitHub Actions自动部署
项目配置了GitHub Actions工作流，支持：
- 自动构建和测试
- Docker镜像构建和推送
- 多平台部署（Vercel、GitHub Pages等）

### 环境变量配置
在GitHub仓库的Settings → Secrets中配置：
- `DOCKER_USERNAME`: Docker Hub用户名
- `DOCKER_PASSWORD`: Docker Hub密码
- `VERCEL_TOKEN`: Vercel部署令牌
- `SLACK_WEBHOOK`: 部署通知Webhook

## 📊 API接口文档

### 用户管理接口
- `POST /api/user/register` - 用户注册
- `POST /api/user/login` - 用户登录
- `GET /api/user/info` - 获取用户信息

### 音乐管理接口
- `GET /api/music/search` - 搜索音乐
- `GET /api/music/detail` - 获取音乐详情
- `GET /api/music/url` - 获取播放链接
- `GET /api/music/lyric` - 获取歌词

### 收藏管理接口
- `POST /api/music/favorite/add` - 添加收藏
- `POST /api/music/favorite/remove` - 移除收藏
- `GET /api/music/favorites` - 获取收藏列表

## 🛠️ 开发指南

### 代码规范
- 遵循Google Java代码风格
- 使用RESTful API设计规范
- 统一的错误处理机制

### 测试
```bash
# 运行单元测试
mvn test

# 运行集成测试
mvn verify
```

### 代码检查
```bash
# 代码格式检查
mvn checkstyle:check

# 静态代码分析
mvn pmd:check
```

## 🔍 故障排除

### 常见问题

#### 1. API服务无法启动
```bash
# 检查Node.js版本
node --version

# 检查端口占用
netstat -ano | findstr :3000

# 重新安装依赖
cd api-enhanced
rm -rf node_modules
npm install
```

#### 2. Java应用无法启动
```bash
# 检查Java版本
java -version

# 清理Maven缓存
mvn clean

# 重新下载依赖
mvn dependency:purge-local-repository
```

#### 3. 数据库连接失败
```bash
# 检查MySQL服务状态
sudo systemctl status mysql

# 检查数据库连接
mysql -u root -p -h localhost
```

### 日志查看
```bash
# 查看应用日志
tail -f target/tomcat/logs/catalina.out

# 查看API服务日志
cd api-enhanced && tail -f logs/app.log
```

## 📈 性能优化

### 缓存配置
```properties
# Redis缓存配置
spring.redis.host=localhost
spring.redis.port=6379
spring.cache.type=redis
```

### 数据库优化
```sql
-- 创建索引
CREATE INDEX idx_song_name ON songs(name);
CREATE INDEX idx_artist_name ON songs(artist_name);
CREATE INDEX idx_user_id ON users(user_id);
```

### 前端优化
- 启用Gzip压缩
- 使用CDN加速静态资源
- 实现懒加载和分页

## 🔒 安全配置

### HTTPS配置
```properties
# 启用HTTPS
server.ssl.enabled=true
server.ssl.key-store=classpath:keystore.p12
server.ssl.key-store-password=password
server.ssl.key-store-type=PKCS12
```

### 安全头配置
```java
@Configuration
public class SecurityConfig extends WebSecurityConfigurerAdapter {
    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.headers()
            .contentSecurityPolicy("default-src 'self'")
            .and()
            .frameOptions().sameOrigin();
    }
}
```

## 📞 技术支持

### 联系方式
- **项目主页**: https://github.com/your-username/netease-music-website
- **问题反馈**: https://github.com/your-username/netease-music-website/issues
- **邮箱**: your-email@example.com

### 社区支持
- [GitHub Discussions](https://github.com/your-username/netease-music-website/discussions)
- [Stack Overflow](https://stackoverflow.com) (使用标签 `netease-music-api`)

## 📄 许可证

本项目采用MIT许可证，详见[LICENSE](LICENSE)文件。

---

**最后更新**: 2024年1月30日  
**版本**: v1.0.0