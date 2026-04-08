-- 网易云音乐网站数据库架构设计
-- 根据网易云音乐API接口文档规范设计

-- 创建数据库
CREATE DATABASE IF NOT EXISTS netease_music_db 
    DEFAULT CHARACTER SET utf8mb4 
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE netease_music_db;

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT COMMENT '用户ID',
    user_id BIGINT UNIQUE NOT NULL COMMENT '网易云用户ID',
    nickname VARCHAR(100) NOT NULL COMMENT '昵称',
    avatar_url VARCHAR(500) COMMENT '头像URL',
    phone VARCHAR(20) COMMENT '手机号',
    email VARCHAR(100) COMMENT '邮箱',
    password_hash VARCHAR(255) COMMENT '密码哈希',
    vip_type TINYINT DEFAULT 0 COMMENT 'VIP类型 0-非VIP 1-普通VIP 2-音乐包 3-豪华VIP',
    vip_status TINYINT DEFAULT 0 COMMENT 'VIP状态 0-过期 1-有效',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    last_login_time BIGINT COMMENT '最后登录时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-禁用 1-正常',
    PRIMARY KEY (id),
    INDEX idx_user_id (user_id),
    INDEX idx_phone (phone),
    INDEX idx_email (email),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 音乐表
CREATE TABLE IF NOT EXISTS songs (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    song_id BIGINT UNIQUE NOT NULL COMMENT '歌曲ID',
    name VARCHAR(255) NOT NULL COMMENT '歌曲名称',
    alias VARCHAR(500) COMMENT '歌曲别名',
    duration INT NOT NULL COMMENT '时长（毫秒）',
    album_id BIGINT COMMENT '专辑ID',
    album_name VARCHAR(255) COMMENT '专辑名称',
    artist_id BIGINT COMMENT '歌手ID',
    artist_name VARCHAR(255) COMMENT '歌手名称',
    artists JSON COMMENT '歌手列表',
    mv_id BIGINT COMMENT 'MV ID',
    fee TINYINT DEFAULT 0 COMMENT '付费类型 0-免费 1-VIP 2-购买 3-非会员免费',
    copyright_id BIGINT COMMENT '版权ID',
    br INT COMMENT '比特率',
    size BIGINT COMMENT '文件大小',
    url VARCHAR(1000) COMMENT '播放URL',
    cover_url VARCHAR(500) COMMENT '封面URL',
    publish_time BIGINT COMMENT '发布时间',
    popularity INT DEFAULT 0 COMMENT '流行度',
    play_count BIGINT DEFAULT 0 COMMENT '播放次数',
    comment_count BIGINT DEFAULT 0 COMMENT '评论数',
    share_count BIGINT DEFAULT 0 COMMENT '分享数',
    like_count BIGINT DEFAULT 0 COMMENT '喜欢数',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-下架 1-正常',
    PRIMARY KEY (id),
    INDEX idx_song_id (song_id),
    INDEX idx_album_id (album_id),
    INDEX idx_artist_id (artist_id),
    INDEX idx_name (name),
    INDEX idx_publish_time (publish_time),
    INDEX idx_popularity (popularity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='歌曲表';

-- 专辑表
CREATE TABLE IF NOT EXISTS albums (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    album_id BIGINT UNIQUE NOT NULL COMMENT '专辑ID',
    name VARCHAR(255) NOT NULL COMMENT '专辑名称',
    alias VARCHAR(500) COMMENT '专辑别名',
    artist_id BIGINT COMMENT '歌手ID',
    artist_name VARCHAR(255) COMMENT '歌手名称',
    company VARCHAR(255) COMMENT '发行公司',
    description TEXT COMMENT '专辑描述',
    cover_url VARCHAR(500) COMMENT '封面URL',
    size INT COMMENT '歌曲数量',
    publish_time BIGINT COMMENT '发布时间',
    sub_type VARCHAR(50) COMMENT '专辑类型',
    comment_count BIGINT DEFAULT 0 COMMENT '评论数',
    share_count BIGINT DEFAULT 0 COMMENT '分享数',
    like_count BIGINT DEFAULT 0 COMMENT '喜欢数',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-下架 1-正常',
    PRIMARY KEY (id),
    INDEX idx_album_id (album_id),
    INDEX idx_artist_id (artist_id),
    INDEX idx_name (name),
    INDEX idx_publish_time (publish_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='专辑表';

-- 歌手表
CREATE TABLE IF NOT EXISTS artists (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    artist_id BIGINT UNIQUE NOT NULL COMMENT '歌手ID',
    name VARCHAR(255) NOT NULL COMMENT '歌手名称',
    alias VARCHAR(500) COMMENT '歌手别名',
    trans VARCHAR(255) COMMENT '音译名',
    cover_url VARCHAR(500) COMMENT '封面URL',
    music_size INT DEFAULT 0 COMMENT '音乐数量',
    album_size INT DEFAULT 0 COMMENT '专辑数量',
    mv_size INT DEFAULT 0 COMMENT 'MV数量',
    brief_desc TEXT COMMENT '简介',
    followed BOOLEAN DEFAULT FALSE COMMENT '是否关注',
    follow_count BIGINT DEFAULT 0 COMMENT '关注数',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-禁用 1-正常',
    PRIMARY KEY (id),
    INDEX idx_artist_id (artist_id),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='歌手表';

-- 歌单表
CREATE TABLE IF NOT EXISTS playlists (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    playlist_id BIGINT UNIQUE NOT NULL COMMENT '歌单ID',
    name VARCHAR(255) NOT NULL COMMENT '歌单名称',
    cover_url VARCHAR(500) COMMENT '封面URL',
    creator_id BIGINT NOT NULL COMMENT '创建者ID',
    creator_name VARCHAR(100) COMMENT '创建者名称',
    description TEXT COMMENT '歌单描述',
    tags VARCHAR(500) COMMENT '标签',
    play_count BIGINT DEFAULT 0 COMMENT '播放次数',
    track_count INT DEFAULT 0 COMMENT '歌曲数量',
    subscribed_count BIGINT DEFAULT 0 COMMENT '收藏数',
    comment_count BIGINT DEFAULT 0 COMMENT '评论数',
    share_count BIGINT DEFAULT 0 COMMENT '分享数',
    subscribed BOOLEAN DEFAULT FALSE COMMENT '是否收藏',
    privacy TINYINT DEFAULT 0 COMMENT '隐私设置 0-公开 1-隐私',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-删除 1-正常',
    PRIMARY KEY (id),
    INDEX idx_playlist_id (playlist_id),
    INDEX idx_creator_id (creator_id),
    INDEX idx_name (name),
    INDEX idx_create_time (create_time),
    INDEX idx_play_count (play_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='歌单表';

-- 歌单歌曲关联表
CREATE TABLE IF NOT EXISTS playlist_tracks (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    playlist_id BIGINT NOT NULL COMMENT '歌单ID',
    song_id BIGINT NOT NULL COMMENT '歌曲ID',
    track_order INT DEFAULT 0 COMMENT '歌曲顺序',
    add_time BIGINT NOT NULL COMMENT '添加时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_playlist_song (playlist_id, song_id),
    INDEX idx_playlist_id (playlist_id),
    INDEX idx_song_id (song_id),
    INDEX idx_track_order (track_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='歌单歌曲关联表';

-- 用户收藏表
CREATE TABLE IF NOT EXISTS user_favorites (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    target_type TINYINT NOT NULL COMMENT '收藏类型 1-歌曲 2-歌单 3-专辑 4-歌手',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    create_time BIGINT NOT NULL COMMENT '收藏时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    INDEX idx_user_id (user_id),
    INDEX idx_target_type (target_type),
    INDEX idx_target_id (target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户收藏表';

-- 播放历史表
CREATE TABLE IF NOT EXISTS play_history (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    song_id BIGINT NOT NULL COMMENT '歌曲ID',
    play_time BIGINT NOT NULL COMMENT '播放时间',
    duration INT COMMENT '播放时长（秒）',
    source VARCHAR(50) COMMENT '播放来源',
    PRIMARY KEY (id),
    INDEX idx_user_id (user_id),
    INDEX idx_song_id (song_id),
    INDEX idx_play_time (play_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='播放历史表';

-- 评论表
CREATE TABLE IF NOT EXISTS comments (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    comment_id BIGINT UNIQUE NOT NULL COMMENT '评论ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    nickname VARCHAR(100) NOT NULL COMMENT '用户昵称',
    avatar_url VARCHAR(500) COMMENT '用户头像',
    target_type TINYINT NOT NULL COMMENT '评论类型 1-歌曲 2-歌单 3-专辑 4-MV',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    content TEXT NOT NULL COMMENT '评论内容',
    like_count INT DEFAULT 0 COMMENT '点赞数',
    reply_count INT DEFAULT 0 COMMENT '回复数',
    parent_id BIGINT DEFAULT 0 COMMENT '父评论ID',
    create_time BIGINT NOT NULL COMMENT '评论时间',
    status TINYINT DEFAULT 1 COMMENT '状态 0-删除 1-正常',
    PRIMARY KEY (id),
    INDEX idx_comment_id (comment_id),
    INDEX idx_user_id (user_id),
    INDEX idx_target (target_type, target_id),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论表';

-- 搜索历史表
CREATE TABLE IF NOT EXISTS search_history (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    keyword VARCHAR(255) NOT NULL COMMENT '搜索关键词',
    search_time BIGINT NOT NULL COMMENT '搜索时间',
    result_count INT DEFAULT 0 COMMENT '结果数量',
    PRIMARY KEY (id),
    INDEX idx_user_id (user_id),
    INDEX idx_keyword (keyword),
    INDEX idx_search_time (search_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='搜索历史表';

-- 系统配置表
CREATE TABLE IF NOT EXISTS system_config (
    id BIGINT AUTO_INCREMENT COMMENT '自增ID',
    config_key VARCHAR(100) UNIQUE NOT NULL COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    description VARCHAR(500) COMMENT '配置描述',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT NOT NULL COMMENT '更新时间',
    PRIMARY KEY (id),
    INDEX idx_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统配置表';

-- 插入默认配置数据
INSERT INTO system_config (config_key, config_value, description, create_time, update_time) VALUES
('netease_api_base_url', 'http://localhost:3000', '网易云API基础URL', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
('default_page_size', '20', '默认分页大小', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
('max_search_history', '50', '最大搜索历史记录数', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
('cache_expire_time', '300', '缓存过期时间（秒）', UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

-- 创建视图：热门歌曲视图
CREATE VIEW hot_songs_view AS
SELECT 
    s.song_id, s.name, s.artist_name, s.album_name, s.duration, 
    s.cover_url, s.play_count, s.like_count, s.popularity,
    RANK() OVER (ORDER BY s.popularity DESC, s.play_count DESC) as hot_rank
FROM songs s
WHERE s.status = 1
ORDER BY s.popularity DESC, s.play_count DESC
LIMIT 100;

-- 创建视图：用户推荐歌曲视图
CREATE VIEW user_recommendations_view AS
SELECT 
    s.song_id, s.name, s.artist_name, s.album_name, s.duration,
    s.cover_url, s.popularity,
    COUNT(ph.id) as play_count,
    RANK() OVER (ORDER BY COUNT(ph.id) DESC, s.popularity DESC) as recommend_rank
FROM songs s
LEFT JOIN play_history ph ON s.song_id = ph.song_id
WHERE s.status = 1
GROUP BY s.song_id
ORDER BY recommend_rank
LIMIT 100;


ALTER TABLE playlists ADD COLUMN source VARCHAR(20) DEFAULT 'local' COMMENT '歌单来源 local-本地 netease-网易云' AFTER status;

UPDATE playlists SET source = 'netease' WHERE playlist_id < 1000000000000;