<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>话题详情 - Vibe Music</title>
    <link rel="stylesheet" href="static/css/common.css">
    <style type="text/css">
        /* 话题详情页样式 */
        .topic-detail-container {
            max-width: 1000px;
            margin: 0 auto;
            padding: 32px;
        }
        
        .topic-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 16px;
            padding: 40px;
            margin-bottom: 32px;
            color: white;
            position: relative;
            overflow: hidden;
        }
        
        .topic-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="40" fill="rgba(255,255,255,0.05)"/></svg>');
            background-size: 200px;
            opacity: 0.5;
        }
        
        .topic-header-content {
            position: relative;
            z-index: 1;
        }
        
        .topic-title {
            font-size: 32px;
            font-weight: bold;
            margin-bottom: 16px;
            text-shadow: 0 2px 4px rgba(0,0,0,0.2);
        }
        
        .topic-stats {
            display: flex;
            gap: 32px;
            margin-bottom: 16px;
        }
        
        .topic-stat-item {
            display: flex;
            flex-direction: column;
            align-items: center;
        }
        
        .topic-stat-value {
            font-size: 24px;
            font-weight: bold;
        }
        
        .topic-stat-label {
            font-size: 13px;
            opacity: 0.8;
        }
        
        .topic-description {
            font-size: 15px;
            line-height: 1.6;
            opacity: 0.9;
            max-width: 600px;
        }
        
        .topic-cover {
            position: absolute;
            right: 40px;
            top: 50%;
            transform: translateY(-50%);
            width: 160px;
            height: 160px;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        }
        
        .topic-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        /* 热门动态区域 */
        .hot-events-section {
            margin-bottom: 32px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .section-title::before {
            content: '🔥';
        }
        
        .event-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .event-card {
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            transition: all 0.3s ease;
        }
        
        .event-card:hover {
            box-shadow: 0 4px 16px rgba(0,0,0,0.12);
            transform: translateY(-2px);
        }
        
        .event-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 12px;
        }
        
        .event-avatar {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            overflow: hidden;
        }
        
        .event-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .event-user-info {
            flex: 1;
        }
        
        .event-username {
            font-size: 15px;
            font-weight: 600;
            color: #333;
        }
        
        .event-time {
            font-size: 12px;
            color: #999;
        }
        
        .event-content {
            font-size: 15px;
            line-height: 1.6;
            color: #333;
            margin-bottom: 12px;
        }
        
        .event-images {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
            margin-bottom: 12px;
        }
        
        .event-images.single {
            grid-template-columns: 1fr;
            max-width: 300px;
        }
        
        .event-images.double {
            grid-template-columns: repeat(2, 1fr);
            max-width: 400px;
        }
        
        .event-image {
            aspect-ratio: 1;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
        }
        
        .event-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .event-image:hover img {
            transform: scale(1.05);
        }
        
        .event-music {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            background: #f5f5f5;
            border-radius: 8px;
            margin-bottom: 12px;
        }
        
        .event-music-cover {
            width: 48px;
            height: 48px;
            border-radius: 6px;
            overflow: hidden;
        }
        
        .event-music-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .event-music-info {
            flex: 1;
        }
        
        .event-music-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
        }
        
        .event-music-artist {
            font-size: 12px;
            color: #999;
        }
        
        .event-music-play {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #1890ff;
            color: white;
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .event-music-play:hover {
            background: #40a9ff;
            transform: scale(1.1);
        }
        
        .event-mv {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 8px;
            margin-bottom: 12px;
            cursor: pointer;
            transition: transform 0.3s ease;
        }
        
        .event-mv:hover {
            transform: scale(1.02);
        }
        
        .event-mv-cover {
            width: 80px;
            height: 45px;
            border-radius: 6px;
            overflow: hidden;
            position: relative;
        }
        
        .event-mv-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .mv-play-icon {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 30px;
            height: 30px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            color: #667eea;
        }
        
        .event-mv-info {
            flex: 1;
        }
        
        .event-mv-name {
            font-size: 14px;
            font-weight: 500;
            color: white;
        }
        
        .event-mv-artist {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .event-actions {
            display: flex;
            gap: 24px;
            padding-top: 12px;
            border-top: 1px solid #f0f0f0;
        }
        
        .event-action {
            display: flex;
            align-items: center;
            gap: 6px;
            color: #666;
            font-size: 13px;
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .event-action:hover {
            color: #1890ff;
        }
        
        .event-action-icon {
            font-size: 16px;
        }
        
        /* 加载状态 */
        .loading-state {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .loading-spinner {
            width: 40px;
            height: 40px;
            border: 3px solid #f0f0f0;
            border-top-color: #1890ff;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 16px;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        
        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        
        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
        }
        
        /* 响应式 */
        @media (max-width: 768px) {
            .topic-detail-container {
                padding: 16px;
            }
            
            .topic-header {
                padding: 24px;
            }
            
            .topic-cover {
                display: none;
            }
            
            .topic-title {
                font-size: 24px;
            }
            
            .topic-stats {
                gap: 20px;
            }
            
            .event-images {
                grid-template-columns: repeat(2, 1fr);
            }
        }
    </style>
</head>
<body>
    <%@ include file="common.jsp" %>
    
    <main class="main-content">
        <div class="topic-detail-container">
            <!-- 话题头部 -->
            <div class="topic-header" id="topicHeader">
                <div class="topic-header-content">
                    <h1 class="topic-title" id="topicTitle">加载中...</h1>
                    <div class="topic-stats" id="topicStats">
                        <div class="topic-stat-item">
                            <span class="topic-stat-value" id="topicParticipateCount">-</span>
                            <span class="topic-stat-label">参与</span>
                        </div>
                        <div class="topic-stat-item">
                            <span class="topic-stat-value" id="topicViewCount">-</span>
                            <span class="topic-stat-label">浏览</span>
                        </div>
                    </div>
                    <p class="topic-description" id="topicDescription">-</p>
                </div>
                <div class="topic-cover" id="topicCover">
                    <img src="" alt="话题封面" id="topicCoverImg">
                </div>
            </div>
            
            <!-- 热门动态 -->
            <div class="hot-events-section">
                <h2 class="section-title">热门动态</h2>
                <div class="event-list" id="eventList">
                    <div class="loading-state">
                        <div class="loading-spinner"></div>
                        <p>加载中...</p>
                    </div>
                </div>
            </div>
        </div>
    </main>
    
    <script src="static/js/topic-detail.js"></script>
</body>
</html>
