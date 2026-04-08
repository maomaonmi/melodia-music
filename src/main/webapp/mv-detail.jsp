<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MV详情 - Vibe Music</title>
    
    <%@ include file="common.jsp" %>
    
    <style>
        .mv-detail-container {
            max-width: 1400px;
            margin: 0 auto;
            display: flex;
            gap: 30px;
        }
        
        .mv-main {
            flex: 1;
            min-width: 0;
        }
        
        .mv-sidebar {
            width: 320px;
            flex-shrink: 0;
        }
        
        .mv-video-container {
            background: #000;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.3);
            margin-bottom: 24px;
            position: relative;
            aspect-ratio: 16 / 9;
            animation: slideIn 0.6s ease;
        }
        
        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .mv-video-container video {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }
        
        .mv-info-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(102, 126, 234, 0.3);
            margin-bottom: 24px;
            animation: fadeInUp 0.6s ease 0.2s both;
        }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .mv-title {
            font-size: 28px;
            font-weight: 700;
            color: #fff;
            margin-bottom: 16px;
            line-height: 1.4;
            text-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        .mv-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 24px;
            margin-bottom: 20px;
            padding-bottom: 20px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .meta-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            color: rgba(255, 255, 255, 0.9);
        }
        
        .meta-icon {
            font-size: 16px;
        }
        
        .meta-value {
            color: #fff;
            font-weight: 500;
        }
        
        .mv-artist-info {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
        }
        
        .artist-avatar {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .artist-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-details {
            flex: 1;
            min-width: 0;
        }
        
        .artist-name {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
        }
        
        .artist-followers {
            font-size: 13px;
            color: #999;
        }
        
        .follow-btn {
            padding: 8px 20px;
            border: 1px solid #1890ff;
            background: #fff;
            color: #1890ff;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .follow-btn:hover {
            background: #1890ff;
            color: #fff;
        }
        
        .mv-actions {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }
        
        .action-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 10px 20px;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 1px solid #d9d9d9;
            background: #fff;
            color: #333;
        }
        
        .action-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
            background: #f0f9ff;
        }
        
        .action-btn.primary {
            background: #1890ff;
            border-color: #1890ff;
            color: #fff;
        }
        
        .action-btn.primary:hover {
            background: #40a9ff;
            border-color: #40a9ff;
        }
        
        .action-btn.collected {
            background: #ff6b6b;
            border-color: #ff6b6b;
            color: #fff;
        }
        
        .action-btn.collected:hover {
            background: #ff8787;
            border-color: #ff8787;
        }
        
        .mv-description {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.9);
            line-height: 1.8;
            margin-top: 16px;
        }
        
        .sidebar-card {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            border-radius: 16px;
            padding: 20px;
            box-shadow: 0 8px 32px rgba(240, 147, 251, 0.3);
            margin-bottom: 20px;
            animation: fadeInUp 0.6s ease 0.4s both;
        }
        
        .sidebar-title {
            font-size: 18px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 2px solid rgba(255, 255, 255, 0.3);
        }
        
        .related-mv-item {
            display: flex;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-bottom: 8px;
        }
        
        .related-mv-item:hover {
            background: #f5f5f5;
        }
        
        .related-mv-cover {
            width: 120px;
            height: 68px;
            border-radius: 6px;
            overflow: hidden;
            flex-shrink: 0;
            position: relative;
        }
        
        .related-mv-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .related-mv-play-count {
            position: absolute;
            top: 4px;
            right: 4px;
            background: rgba(0, 0, 0, 0.6);
            color: #fff;
            padding: 2px 6px;
            border-radius: 3px;
            font-size: 10px;
        }
        
        .related-mv-info {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .related-mv-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .related-mv-artist {
            font-size: 12px;
            color: #999;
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
        
        /* 热门评论和最新评论 */
        .hot-comments-section,
        .new-comments-section {
            margin-bottom: 32px;
        }
        
        .hot-comments-title,
        .new-comments-title {
            font-size: 16px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .comments-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        /* 回复输入框 */
        .reply-input-container {
            margin-top: 12px;
            padding: 12px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            display: none;
        }
        
        .reply-textarea {
            width: 100%;
            min-height: 60px;
            padding: 8px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            background: rgba(255, 255, 255, 0.1);
            border-radius: 4px;
            font-size: 13px;
            font-family: inherit;
            resize: vertical;
            outline: none;
            transition: border-color 0.3s ease;
            color: #fff;
        }
        
        .reply-textarea:focus {
            border-color: rgba(255, 255, 255, 0.6);
        }
        
        .reply-buttons {
            display: flex;
            gap: 8px;
            margin-top: 8px;
            justify-content: flex-end;
        }
        
        .reply-submit-btn {
            padding: 6px 16px;
            background: #1890ff;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-submit-btn:hover {
            background: #40a9ff;
        }
        
        .reply-cancel-btn {
            padding: 6px 16px;
            background: rgba(255, 255, 255, 0.2);
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-cancel-btn:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        /* 楼层评论 */
        .floor-comments {
            margin-top: 12px;
            padding: 12px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            display: none;
        }
        
        .floor-comment-item {
            display: flex;
            gap: 8px;
            padding: 8px 0;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .floor-comment-item:last-child {
            border-bottom: none;
        }
        
        .floor-comment-avatar {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .floor-comment-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .floor-comment-content {
            flex: 1;
            min-width: 0;
        }
        
        .floor-comment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 4px;
        }
        
        .floor-comment-user {
            font-size: 13px;
            font-weight: 500;
            color: #fff;
        }
        
        .floor-comment-time {
            font-size: 11px;
            color: rgba(255, 255, 255, 0.6);
        }
        
        .floor-comment-text {
            font-size: 13px;
            color: rgba(255, 255, 255, 0.85);
            line-height: 1.5;
        }
        
        .floor-comment-actions {
            display: flex;
            gap: 12px;
            margin-top: 4px;
        }
        
        .floor-comment-likes {
            font-size: 11px;
            color: rgba(255, 255, 255, 0.6);
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .floor-comment-likes:hover {
            color: #fff;
        }
        
        .show-floor-btn {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.7);
            cursor: pointer;
            margin-top: 8px;
            transition: color 0.3s ease;
        }
        
        .show-floor-btn:hover {
            color: #fff;
        }
        
        /* 分页控件 */
        .pagination-container {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 16px;
            margin-top: 24px;
            padding-top: 16px;
            border-top: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .pagination-btn {
            padding: 8px 20px;
            background: rgba(255, 255, 255, 0.1);
            color: #fff;
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .pagination-btn:hover:not(:disabled) {
            background: rgba(255, 255, 255, 0.2);
            border-color: rgba(255, 255, 255, 0.5);
        }
        
        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination-info {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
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
        
        @media (max-width: 1024px) {
            .mv-detail-container {
                flex-direction: column;
            }
            
            .mv-sidebar {
                width: 100%;
            }
        }
        
        @media (max-width: 768px) {
            .mv-title {
                font-size: 22px;
            }
            
            .mv-info-card {
                padding: 16px;
            }
            
            .mv-actions {
                flex-wrap: wrap;
            }
            
            .action-btn {
                flex: 1;
                min-width: 120px;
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
                <div class="mv-detail-container">
                    <div class="mv-main">
                        <div class="mv-video-container" id="mv-video-container">
                            <div class="loading">加载中...</div>
                        </div>
                        
                        <div class="mv-info-card" id="mv-info-card">
                            <div class="loading">加载中...</div>
                        </div>
                        
                        <div class="comment-section">
                            <div class="comment-header">
                                <h3 class="comment-title">评论</h3>
                                <span class="comment-count" id="comment-total-count">0 条评论</span>
                            </div>
                            
                            <!-- 热门评论 -->
                            <div class="hot-comments-section">
                                <h3 class="hot-comments-title">热门评论</h3>
                                <div class="comments-list" id="hot-comments-list">
                                    <!-- 热门评论将通过JavaScript动态生成 -->
                                </div>
                            </div>
                            
                            <!-- 最新评论 -->
                            <div class="new-comments-section">
                                <h3 class="new-comments-title">最新评论</h3>
                                
                                <!-- 发送评论 -->
                                <div class="comment-input-area">
                                    <div class="comment-avatar">
                                        <img src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%20icon%2C%20simple%20design&image_size=square" alt="用户头像">
                                    </div>
                                    <div class="comment-input-wrapper">
                                        <textarea class="comment-input" id="comment-textarea" placeholder="写下你的评论..."></textarea>
                                        <div class="comment-submit">
                                            <button class="submit-btn" onclick="submitComment()">发送评论</button>
                                        </div>
                                    </div>
                                </div>
                                
                                <!-- 评论列表 -->
                                <div class="comments-list" id="comments-list">
                                    <!-- 评论列表将通过JavaScript动态生成 -->
                                </div>
                                
                                <!-- 分页控件 -->
                                <div class="pagination-container" id="pagination-container" style="display: none;">
                                    <button class="pagination-btn" id="prev-page" onclick="changePage(-1)">上一页</button>
                                    <div class="pagination-info">
                                        <span id="current-page">1</span> / <span id="total-pages">1</span>
                                    </div>
                                    <button class="pagination-btn" id="next-page" onclick="changePage(1)">下一页</button>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="mv-sidebar">
                        <div class="sidebar-card">
                            <h3 class="sidebar-title">相关MV</h3>
                            <div id="related-mvs">
                                <div class="loading">加载中...</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
    //]]>
    </script>
    
    <script src="static/js/mv-detail.js"></script>
</body>
</html>
