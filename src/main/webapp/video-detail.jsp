<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>视频详情 - Vibe Music</title>
    
    <%@ include file="common.jsp" %>
    
    <style>
        .video-detail-page {
            background: linear-gradient(135deg, #000000 0%, #ffffff 100%);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            animation: fadeIn 0.5s ease;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .video-player-section {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
            box-shadow: 0 8px 32px rgba(102, 126, 234, 0.3);
        }
        
        .video-player {
            width: 100%;
            aspect-ratio: 16 / 9;
            background: #000;
            border-radius: 8px;
            overflow: hidden;
            position: relative;
        }
        
        .video-player video {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }
        
        .video-info-section {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 24px;
            border: 1px solid rgba(102, 126, 234, 0.2);
        }
        
        .video-title {
            font-size: 24px;
            font-weight: 700;
            color: #fff;
            margin-bottom: 16px;
            line-height: 1.4;
        }
        
        .video-meta {
            display: flex;
            gap: 24px;
            margin-bottom: 16px;
            flex-wrap: wrap;
        }
        
        .video-meta-item {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .video-meta-item span {
            font-weight: 600;
            color: #fff;
        }
        
        .video-description {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.9);
            line-height: 1.6;
            margin-bottom: 16px;
        }
        
        .video-tags {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        
        .video-tag {
            padding: 6px 14px;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 20px;
            font-size: 13px;
            color: #fff;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .video-tag:hover {
            background: rgba(255, 255, 255, 0.25);
            border-color: rgba(255, 255, 255, 0.5);
        }
        
        .creator-section {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
            border: 1px solid rgba(102, 126, 234, 0.2);
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .creator-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            overflow: hidden;
            border: 3px solid rgba(255, 255, 255, 0.3);
            flex-shrink: 0;
        }
        
        .creator-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .creator-info {
            flex: 1;
        }
        
        .creator-name {
            font-size: 18px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 8px;
        }
        
        .creator-stats {
            display: flex;
            gap: 24px;
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .creator-stats span {
            font-weight: 600;
            color: #fff;
        }
        
        .comment-section {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(102, 126, 234, 0.3);
            animation: fadeInUp 0.6s ease 0.6s both;
        }
        
        .comment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 12px;
            border-bottom: 2px solid rgba(255, 255, 255, 0.3);
        }
        
        .comment-title {
            font-size: 18px;
            font-weight: 600;
            color: #fff;
        }
        
        .comment-count {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.9);
        }
        
        .comment-input-area {
            display: flex;
            gap: 12px;
            margin-bottom: 24px;
        }
        
        .comment-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .comment-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .comment-input-wrapper {
            flex: 1;
        }
        
        .comment-input {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            background: rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            font-size: 14px;
            resize: vertical;
            min-height: 80px;
            transition: all 0.3s ease;
            color: #fff;
        }
        
        .comment-input::placeholder {
            color: rgba(255, 255, 255, 0.6);
        }
        
        .comment-input:focus {
            outline: none;
            border-color: rgba(255, 255, 255, 0.6);
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 0 2px rgba(255, 255, 255, 0.2);
        }
        
        .comment-submit {
            display: flex;
            justify-content: flex-end;
            margin-top: 12px;
        }
        
        .submit-btn {
            padding: 10px 24px;
            background: #1890ff;
            color: #fff;
            border: none;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .submit-btn:hover {
            background: #40a9ff;
        }
        
        .comment-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .comment-item {
            display: flex;
            gap: 12px;
            padding-bottom: 20px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .comment-item:last-child {
            border-bottom: none;
        }
        
        .comment-content {
            flex: 1;
            min-width: 0;
        }
        
        .comment-user {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 8px;
        }
        
        .comment-user-name {
            font-size: 14px;
            font-weight: 500;
            color: #fff;
        }
        
        .comment-time {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.7);
        }
        
        .comment-text {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.9);
            line-height: 1.6;
            margin-bottom: 8px;
        }
        
        .comment-actions {
            display: flex;
            gap: 16px;
        }
        
        .comment-action {
            font-size: 13px;
            color: rgba(255, 255, 255, 0.7);
            cursor: pointer;
            transition: color 0.3s ease;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .comment-action:hover {
            color: #fff;
        }
        
        .comment-action.liked {
            color: #ff6b6b;
        }
        
        .loading {
            text-align: center;
            padding: 48px 0;
            color: #999;
            font-size: 14px;
        }
        
        .no-results {
            text-align: center;
            padding: 48px 0;
            color: #999;
        }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @media (max-width: 768px) {
            .video-detail-page {
                padding: 16px;
            }
            
            .video-title {
                font-size: 18px;
            }
            
            .video-meta {
                flex-direction: column;
                gap: 8px;
            }
            
            .creator-section {
                flex-direction: column;
                text-align: center;
            }
            
            .creator-avatar {
                margin: 0 auto;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <main class="main-content">
            <header class="top-bar">
                <div class="logo-mobile">音乐网站</div>
                <div class="search-container">
                    <form action="search-results.jsp" method="get">
                        <input type="text" class="search-input" name="keywords" placeholder="搜索歌曲、歌手、专辑...">
                    </form>
                </div>
                <div class="user-actions">
                    <a href="login.jsp" class="login-btn">登录</a>
                    <a href="register.jsp" class="register-btn">注册</a>
                </div>
            </header>
            
            <div class="content-area">
                <div class="video-detail-page">
                    <div class="video-player-section">
                        <div class="video-player" id="video-player">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                    
                    <div class="video-info-section" id="video-info">
                        <div class="loading">加载中...</div>
                    </div>
                    
                    <div class="creator-section" id="creator-info">
                        <div class="loading">加载中...</div>
                    </div>
                    
                    <div class="comment-section">
                        <div class="comment-header">
                            <h3 class="comment-title">评论</h3>
                            <span class="comment-count" id="comment-count">0 条评论</span>
                        </div>
                        
                        <div class="comment-input-area">
                            <div class="comment-avatar">
                                <img src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20minimalist&image_size=square" alt="用户头像">
                            </div>
                            <div class="comment-input-wrapper">
                                <textarea class="comment-input" id="comment-input" placeholder="发表你的评论..."></textarea>
                                <div class="comment-submit">
                                    <button class="submit-btn" onclick="submitComment()">发表评论</button>
                                </div>
                            </div>
                        </div>
                        
                        <div class="comment-list" id="comment-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
    //]]>
    </script>
    
    <script src="static/js/video-detail.js"></script>
</body>
</html>
