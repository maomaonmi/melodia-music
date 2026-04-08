# 网易云音乐网站 API 文档

本文档详细描述了网易云音乐网站的所有API接口，包括请求参数、响应格式和错误码说明。

## 基础信息

- **基础URL**: `http://localhost:8080/api`
- **请求格式**: JSON / Form Data
- **响应格式**: JSON
- **认证方式**: Bearer Token

## 统一响应格式

所有API接口都返回统一的响应格式：

```json
{
  "code": 200,
  "message": "success",
  "data": {},
  "timestamp": 1769347066067
}
```

### 响应状态码说明

| 状态码 | 描述 |
|--------|------|
| 200 | 成功 |
| 400 | 请求参数错误 |
| 401 | 未授权/未登录 |
| 403 | 权限不足 |
| 404 | 资源不存在 |
| 500 | 服务器内部错误 |

## 用户管理 API

### 1. 用户注册

**接口地址**: `/user/register`
**请求方式**: POST
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| phone | String | 是（与邮箱二选一） | 手机号 |
| email | String | 是（与手机号二选一） | 邮箱 |
| password | String | 是 | 密码 |
| nickname | String | 否 | 昵称 |

**响应示例**:
```json
{
  "code": 200,
  "message": "注册成功",
  "data": {
    "userId": 123456789,
    "nickname": "测试用户",
    "avatarUrl": "https://picsum.photos/100/100?random=123456789"
  },
  "timestamp": 1769347066067
}
```

### 2. 用户登录

**接口地址**: `/user/login`
**请求方式**: POST
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| phone | String | 是（与邮箱二选一） | 手机号 |
| email | String | 是（与手机号二选一） | 邮箱 |
| password | String | 是 | 密码 |

**响应示例**:
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "userId": 123456789,
    "nickname": "测试用户",
    "avatarUrl": "https://picsum.photos/100/100?random=123456789",
    "vipType": 1,
    "vipStatus": 1
  },
  "timestamp": 1769347066067
}
```

### 3. 获取用户信息

**接口地址**: `/user/info`
**请求方式**: GET
**是否需要认证**: 是

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "userId": 123456789,
    "nickname": "测试用户",
    "avatarUrl": "https://picsum.photos/100/100?random=123456789",
    "phone": "13800138000",
    "email": "user@example.com",
    "vipType": 1,
    "vipStatus": 1,
    "createTime": 1769347066067,
    "lastLoginTime": 1769347066067
  },
  "timestamp": 1769347066067
}
```

## 音乐管理 API

### 1. 搜索音乐

**接口地址**: `/music/search`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| keyword | String | 是 | 搜索关键词 |
| limit | Integer | 否 | 返回数量，默认30 |
| offset | Integer | 否 | 偏移量，默认0 |

**响应示例**:
```json
{
  "code": 200,
  "message": "搜索成功",
  "data": {
    "songs": [
      {
        "id": "186016",
        "title": "七里香",
        "artist": "周杰伦",
        "album": "七里香",
        "duration": 299,
        "coverUrl": "https://p2.music.126.net/..."
      }
    ],
    "total": 1,
    "keyword": "周杰伦"
  },
  "timestamp": 1769347066067
}
```

### 2. 获取音乐详情

**接口地址**: `/music/detail`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| musicId | String | 是 | 音乐ID |

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "id": "186016",
    "title": "七里香",
    "artist": "周杰伦",
    "album": "七里香",
    "duration": 299,
    "coverUrl": "https://p2.music.126.net/...",
    "publishTime": 1091232000000
  },
  "timestamp": 1769347066067
}
```

### 3. 获取音乐播放URL

**接口地址**: `/music/url`
**请求方式**: GET
**是否需要认证**: 是

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| musicId | String | 是 | 音乐ID |
| level | String | 否 | 音质等级（standard/higher/exhigh/lossless/hires） |

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "url": "https://m701.music.126.net/...",
    "musicId": "186016",
    "level": "exhigh"
  },
  "timestamp": 1769347066067
}
```

### 4. 获取歌词

**接口地址**: `/music/lyric`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| musicId | String | 是 | 音乐ID |

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "lyric": "[00:00.00]窗外的麻雀在电线杆上多嘴...",
    "musicId": "186016"
  },
  "timestamp": 1769347066067
}
```

## 收藏管理 API

### 1. 添加收藏

**接口地址**: `/music/favorite/add`
**请求方式**: POST
**是否需要认证**: 是

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| musicId | String | 是 | 音乐ID |

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "收藏成功",
  "data": null,
  "timestamp": 1769347066067
}
```

### 2. 移除收藏

**接口地址**: `/music/favorite/remove`
**请求方式**: POST
**是否需要认证**: 是

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| musicId | String | 是 | 音乐ID |

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "取消收藏成功",
  "data": null,
  "timestamp": 1769347066067
}
```

### 3. 获取收藏列表

**接口地址**: `/music/favorites`
**请求方式**: GET
**是否需要认证**: 是

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "favorites": [
      {
        "id": "186016",
        "title": "七里香",
        "artist": "周杰伦",
        "album": "七里香",
        "duration": 299,
        "coverUrl": "https://p2.music.126.net/..."
      }
    ],
    "total": 1
  },
  "timestamp": 1769347066067
}
```

## 推荐系统 API

### 1. 获取推荐歌单

**接口地址**: `/music/recommend/playlists`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| limit | Integer | 否 | 返回数量，默认10 |

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "playlists": [
      {
        "id": "123456",
        "name": "每日推荐歌单",
        "coverUrl": "https://p2.music.126.net/...",
        "playCount": 1000000
      }
    ],
    "total": 10
  },
  "timestamp": 1769347066067
}
```

### 2. 获取新歌速递

**接口地址**: `/music/new`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| type | String | 否 | 类型（0-全部，1-华语，2-欧美，3-韩国，4-日本） |

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "songs": [
      {
        "id": "2082700997",
        "title": "新歌标题",
        "artist": "歌手名称",
        "album": "专辑名称",
        "duration": 240,
        "coverUrl": "https://p2.music.126.net/..."
      }
    ],
    "total": 20,
    "type": "全部"
  },
  "timestamp": 1769347066067
}
```

### 3. 获取排行榜

**接口地址**: `/music/top`
**请求方式**: GET
**是否需要认证**: 否

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| idx | String | 否 | 榜单索引（0-飙升榜，1-新歌榜，2-原创榜，3-热歌榜） |

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "songs": [
      {
        "id": "186016",
        "title": "七里香",
        "artist": "周杰伦",
        "album": "七里香",
        "duration": 299,
        "coverUrl": "https://p2.music.126.net/..."
      }
    ],
    "total": 100,
    "idx": "飙升榜"
  },
  "timestamp": 1769347066067
}
```

## 播放历史 API

### 1. 获取播放历史

**接口地址**: `/music/history`
**请求方式**: GET
**是否需要认证**: 是

**请求参数**:
| 参数名 | 类型 | 必须 | 描述 |
|--------|------|------|------|
| limit | Integer | 否 | 返回数量，默认20 |

**请求头**:
```
Authorization: Bearer {token}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "history": [
      {
        "id": "186016",
        "title": "七里香",
        "artist": "周杰伦",
        "album": "七里香",
        "duration": 299,
        "coverUrl": "https://p2.music.126.net/..."
      }
    ],
    "total": 15
  },
  "timestamp": 1769347066067
}
```

## 健康检查 API

### 1. 服务健康检查

**接口地址**: `/music/health`
**请求方式**: GET
**是否需要认证**: 否

**响应示例**:
```json
{
  "code": 200,
  "message": "音乐服务正常",
  "data": null,
  "timestamp": 1769347066067
}
```

## 错误处理

### 常见错误码

| 错误码 | 描述 | 解决方案 |
|--------|------|----------|
| 1001 | 音乐不存在 | 检查音乐ID是否正确 |
| 1002 | 用户不存在 | 检查用户ID或重新登录 |
| 1003 | 密码错误 | 检查密码是否正确 |
| 1004 | 手机号已存在 | 使用其他手机号注册 |
| 1005 | 邮箱已存在 | 使用其他邮箱注册 |
| 1006 | Token已过期 | 重新登录获取新Token |
| 1007 | 权限不足 | 检查用户权限或升级VIP |

### 错误响应示例

```json
{
  "code": 401,
  "message": "未登录",
  "data": null,
  "timestamp": 1769347066067
}
```

## 使用示例

### JavaScript Fetch API 示例

```javascript
// 搜索音乐
async function searchMusic(keyword) {
  const response = await fetch(`/api/music/search?keyword=${encodeURIComponent(keyword)}`);
  const result = await response.json();
  
  if (result.code === 200) {
    return result.data.songs;
  } else {
    throw new Error(result.message);
  }
}

// 用户登录
async function login(phone, password) {
  const formData = new FormData();
  formData.append('phone', phone);
  formData.append('password', password);
  
  const response = await fetch('/api/user/login', {
    method: 'POST',
    body: formData
  });
  
  const result = await response.json();
  
  if (result.code === 200) {
    localStorage.setItem('token', result.data.token);
    return result.data;
  } else {
    throw new Error(result.message);
  }
}

// 获取音乐播放URL（需要认证）
async function getMusicUrl(musicId) {
  const token = localStorage.getItem('token');
  
  const response = await fetch(`/api/music/url?musicId=${musicId}&level=exhigh`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  const result = await response.json();
  
  if (result.code === 200) {
    return result.data.url;
  } else {
    throw new Error(result.message);
  }
}
```

## 注意事项

1. **API调用频率**: 请合理控制API调用频率，避免频繁请求
2. **Token安全**: Token请妥善保管，避免泄露
3. **数据缓存**: 建议对静态数据进行适当缓存
4. **错误处理**: 请妥善处理各种错误情况
5. **版本兼容**: API接口可能会向后兼容，但建议关注版本更新

---

**最后更新**: 2024年1月30日  
**版本**: v1.0.0