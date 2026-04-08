<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户详情 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 引入FontAwesome图标库 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        .container {
            max-width: 160vh !important;
            margin: 0 auto;
            padding: 20px;
        }
        
        .user-detail-page {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            margin: 80px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .user-info-section {
            display: flex;
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .user-avatar-large {
            width: 200px;
            height: 200px;
            border-radius: 50%;
            overflow: hidden;
            margin-right: 32px;
            flex-shrink: 0;
        }
        
        .user-avatar-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .user-info-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .user-name-large {
            font-size: 32px;
            font-weight: bold;
            margin-bottom: 16px;
            color: #333;
        }
        
        .user-signature {
            font-size: 14px;
            color: #666;
            margin-bottom: 16px;
            line-height: 1.5;
        }
        
        .user-details {
            display: flex;
            flex-wrap: wrap;
            gap: 12px 24px;
            margin-bottom: 20px;
            font-size: 13px;
        }
        
        .user-detail-item {
            display: flex;
            align-items: center;
        }
        
        .user-detail-label {
            color: #999;
            margin-right: 6px;
        }
        
        .user-detail-value {
            color: #333;
        }
        
        .user-meta {
            display: flex;
            align-items: center;
            margin-bottom: 24px;
            color: #666;
        }
        
        .user-meta-item {
            margin-right: 24px;
            font-size: 14px;
        }
        
        .user-meta-link {
            color: #1890ff;
            cursor: pointer;
            transition: color 0.3s ease;
            text-decoration: none;
        }
        
        .user-meta-link:hover {
            color: #40a9ff;
            text-decoration: underline;
        }
        
        .user-meta-link-count {
            font-weight: bold;
            color: #1890ff;
        }
        
        .user-buttons {
            display: flex;
            align-items: center;
        }
        
        .follow-btn {
            background-color: #1890ff;
            color: white;
            border: none;
            padding: 10px 24px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            margin-right: 16px;
            transition: all 0.3s ease;
        }
        
        .follow-btn:hover {
            background-color: #40a9ff;
        }
        
        .follow-btn.following {
            background-color: #f0f0f0;
            color: #666;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            margin-bottom: 16px;
            color: #333;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 16px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: #f9f9f9;
            border-radius: 8px;
            padding: 16px;
            text-align: center;
        }
        
        .stat-value {
            font-size: 24px;
            font-weight: bold;
            color: #1890ff;
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 14px;
            color: #666;
        }
        
        .level-section {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 32px;
            color: white;
        }
        
        .level-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .level-badge {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 20px;
            padding: 8px 20px;
            font-weight: bold;
        }
        
        .user-level-badge {
            background: linear-gradient(135deg, #000000 0%, #ffffff 100%);
            color: #fff;
            padding: 6px 16px;
            /* border-radius: 12px; */
            font-size: 14px;
            font-weight: bold;
            display: inline-block;
            margin-bottom: 12px;
            box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
        }
        
        .user-level-badge.level-0 {
            background: linear-gradient(135deg, #a8a8a8 0%, #d4d4d4 100%);
        }
        
        .user-level-badge.level-1 {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .user-level-badge.level-2 {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        
        .user-level-badge.level-3 {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        
        .user-level-badge.level-4 {
            background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
        }
        
        .user-level-badge.level-5 {
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
        }
        
        .user-level-badge.level-6 {
            background: linear-gradient(135deg, #30cfd0 0%, #330867 100%);
        }
        
        .user-level-badge.level-7 {
            background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
        }
        
        .user-level-badge.level-8 {
            background: linear-gradient(135deg, #ff9a9e 0%, #fecfef 100%);
        }
        
        .user-level-badge.level-9 {
            background: linear-gradient(135deg, #f6d365 0%, #fda085 100%);
        }
        
        .user-level-badge.level-10 {
            background: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
        }
        
        .level-progress {
            flex: 1;
            margin-left: 20px;
        }
        
        .progress-bar {
            background: rgba(255, 255, 255, 0.3);
            border-radius: 10px;
            height: 8px;
            overflow: hidden;
            margin-bottom: 8px;
        }
        
        .progress-fill {
            background: #fff;
            height: 100%;
            border-radius: 10px;
            transition: width 0.3s ease;
        }
        
        .progress-text {
            font-size: 12px;
            opacity: 0.9;
        }
        
        .tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 12px;
            padding: 4px;
        }
        
        .tab {
            flex: 1;
            padding: 12px 24px;
            border: none;
            background: transparent;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 500;
            color: #666;
        }
        
        .tab.active {
            background: #1890ff;
            color: white;
            box-shadow: 0 4px 12px rgba(24, 144, 255, 0.3);
        }
        
        .tab:hover:not(.active) {
            background: rgba(24, 144, 255, 0.1);
            color: #1890ff;
        }
        
        .tab-content {
            display: none;
        }
        
        .tab-content.active {
            display: block;
            animation: fadeIn 0.3s ease;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .comment-item {
            background: #f9f9f9;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 12px;
        }
        
        .comment-content {
            font-size: 14px;
            color: #333;
            margin-bottom: 8px;
        }
        
        .comment-meta {
            font-size: 12px;
            color: #999;
        }
        
        .user-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
            margin-top: 20px;
        }
        
        .user-list-card {
            background: #fff;
            border-radius: 8px;
            padding: 16px;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .user-list-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
        }
        
        .user-list-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            margin-bottom: 12px;
        }
        
        .user-list-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .user-list-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .user-list-meta {
            font-size: 12px;
            color: #999;
        }
        
        .event-item {
            background: #fff;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .event-cover {
            width: 100%;
            max-width: 400px;
            aspect-ratio: 1;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 16px;
        }
        
        .event-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .event-info {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .event-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }
        
        .event-play-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #1890ff;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
            width: fit-content;
        }
        
        .event-play-btn:hover {
            background: #40a9ff;
        }
        
        .event-play-btn i {
            font-size: 16px;
        }
        
        .event-comments {
            margin-top: 16px;
            padding-top: 16px;
            border-top: 1px solid #e5e7eb;
        }
        
        .event-comments-title {
            font-size: 14px;
            font-weight: 600;
            color: #666;
            margin-bottom: 12px;
        }
        
        .event-comment-item {
            display: flex;
            gap: 12px;
            padding: 12px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .event-comment-item:last-child {
            border-bottom: none;
        }
        
        .event-comment-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .event-comment-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .event-comment-content {
            flex: 1;
        }
        
        .event-comment-user {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
        }
        
        .event-comment-text {
            font-size: 14px;
            color: #666;
            margin-bottom: 4px;
        }
        
        .event-comment-time {
            font-size: 12px;
            color: #999;
        }
        
        /* 新的事件样式 - 匹配图片设计 */
        .event-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 16px;
        }
        
        .event-user-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .event-user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            overflow: hidden;
        }
        
        .event-user-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .event-user-details {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        
        .event-user-name {
            font-weight: 600;
            font-size: 14px;
            color: #333;
        }
        
        .event-action {
            font-size: 12px;
            color: #666;
        }
        
        .event-time {
            font-size: 12px;
            color: #999;
        }
        
        .song-info {
            margin-bottom: 12px;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            background: #f8f8f8;
            border-radius: 8px;
        }
        
        .song-cover-small {
            position: relative;
            width: 50px;
            height: 50px;
            border-radius: 4px;
            overflow: hidden;
        }
        
        .song-cover-small img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-play-btn {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 30px;
            height: 30px;
            border-radius: 50%;
            background: rgba(0,0,0,0.6);
            color: white;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            font-size: 12px;
            transition: all 0.3s ease;
        }
        
        .song-play-btn:hover {
            background: rgba(0,0,0,0.8);
            transform: translate(-50%, -50%) scale(1.1);
        }
        
        .song-details {
            flex: 1;
            min-width: 0;
        }
        
        .song-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .song-artist {
            font-size: 12px;
            color: #666;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .event-topics {
            margin-bottom: 16px;
        }
        
        .topic-tag {
            font-size: 12px;
            color: #1890ff;
            text-decoration: none;
            margin-right: 8px;
        }
        
        .topic-tag:hover {
            text-decoration: underline;
        }
        
        .event-cover-large {
            width: 100%;
            max-width: 300px;
            margin-bottom: 16px;
            border-radius: 8px;
            overflow: hidden;
        }
        
        .event-cover-large img {
            width: 100%;
            height: auto;
            object-fit: cover;
        }
        
        .event-interactions {
            display: flex;
            gap: 32px;
            padding-top: 12px;
            border-top: 1px solid #f0f0f0;
        }
        
        .interaction-btn {
            display: flex;
            align-items: center;
            gap: 6px;
            background: none;
            border: none;
            color: #666;
            cursor: pointer;
            font-size: 14px;
            padding: 4px 0;
            transition: all 0.3s ease;
        }
        
        .interaction-btn:hover {
            color: #1890ff;
        }
        
        .interaction-btn i {
            font-size: 16px;
        }
        
        .event-comment-input {
            display: flex;
            gap: 12px;
            margin-top: 16px;
            padding-top: 16px;
            border-top: 1px solid #e5e7eb;
        }
        
        .event-comment-input textarea {
            flex: 1;
            padding: 12px;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            resize: none;
            font-size: 14px;
            font-family: inherit;
        }
        
        .event-comment-input textarea:focus {
            outline: none;
            border-color: #1890ff;
        }
        
        .event-comment-input button {
            background: #1890ff;
            color: white;
            border: none;
            padding: 12px 24px;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .event-comment-input button:hover {
            background: #40a9ff;
        }
        
        .event-type {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            margin-bottom: 8px;
        }
        
        .event-type-18 {
            background: #1890ff;
            color: white;
        }
        
        .event-type-19 {
            background: #52c41a;
            color: white;
        }
        
        .event-type-17, .event-type-28 {
            background: #722ed1;
            color: white;
        }
        
        .event-type-22 {
            background: #fa8c16;
            color: white;
        }
        
        .event-type-39, .event-type-21 {
            background: #13c2c2;
            color: white;
        }
        
        .event-type-24 {
            background: #faad14;
            color: white;
        }
        
        .event-type-41 {
            background: #a0d911;
            color: white;
        }
        
        .event-content {
            font-size: 14px;
            color: #333;
            margin-bottom: 8px;
        }
        
        .event-description {
            font-size: 14px;
            color: #333;
            margin-bottom: 12px;
            line-height: 1.5;
        }
        
        .event-meta {
            font-size: 12px;
            color: #999;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        
        .loading {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="user-detail-page">
            <!-- 用户信息区域 -->
            <div class="user-info-section">
                <div class="user-avatar-large">
                    <img id="userAvatar" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square" alt="用户头像">
                </div>
                <div class="user-info-content">
                    <div class="user-name-large" id="userName">加载中...</div>
                    <div class="user-level-badge" id="userLevelBadge">Lv.0</div>
                    <div class="user-signature" id="userSignature"></div>
                    <div class="user-details">
                        <div class="user-detail-item">
                            <span class="user-detail-label">性别:</span>
                            <span class="user-detail-value" id="userGender">-</span>
                        </div>
                        <div class="user-detail-item">
                            <span class="user-detail-label">出生日期:</span>
                            <span class="user-detail-value" id="userBirthday">-</span>
                        </div>
                        <div class="user-detail-item">
                            <span class="user-detail-label">年龄:</span>
                            <span class="user-detail-value" id="userAge">-</span>
                        </div>
                        <div class="user-detail-item">
                            <span class="user-detail-label">地区:</span>
                            <span class="user-detail-value" id="userLocation">-</span>
                        </div>
                        <div class="user-detail-item">
                            <span class="user-detail-label">标签:</span>
                            <span class="user-detail-value" id="userTags">-</span>
                        </div>
                    </div>
                    <div class="user-meta">
                        <div class="user-meta-item">
                            <a class="user-meta-link" onclick="switchTab('events')">
                                动态: <span class="user-meta-link-count" id="eventCount">0</span>
                            </a>
                        </div>
                        <div class="user-meta-item">
                            <a class="user-meta-link" id="songsLink" href="#">
                                歌曲: <span class="user-meta-link-count" id="songCount">0</span>
                            </a>
                        </div>
                        <div class="user-meta-item">
                            <a class="user-meta-link" id="albumsLink" href="#">
                                专辑: <span class="user-meta-link-count" id="albumCount">0</span>
                            </a>
                        </div>
                        <div class="user-meta-item">
                            <a class="user-meta-link" id="mvsLink" href="#">
                                MV: <span class="user-meta-link-count" id="mvCount">0</span>
                            </a>
                        </div>
                        <div class="user-meta-item">
                            <a class="user-meta-link" onclick="switchTab('followers')">
                                粉丝: <span class="user-meta-link-count" id="followerCount">0</span>
                            </a>
                        </div>
                        <div class="user-meta-item">
                            <a class="user-meta-link" onclick="switchTab('follows')">
                                关注: <span class="user-meta-link-count" id="followingCount">0</span>
                            </a>
                        </div>
                    </div>
                    <div class="user-buttons">
                        <button class="follow-btn" id="followBtn">关注</button>
                    </div>
                </div>
            </div>
            
            <!-- 统计数据区域 -->
            <div class="section-title">统计信息</div>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-value" id="statsPlaylistCount">0</div>
                    <div class="stat-label">歌单</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value" id="statsAlbumCount">0</div>
                    <div class="stat-label">专辑</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value" id="statsMvCount">0</div>
                    <div class="stat-label">MV</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value" id="statsDjCount">0</div>
                    <div class="stat-label">电台</div>
                </div>
            </div>
            <div style="text-align: center; margin-top: 16px; display: none;" id="viewArtistSection">
                <a href="#" id="viewArtistBtn" class="follow-btn" style="display: inline-block; text-decoration: none;">
                    查看歌手页
                </a>
            </div>
            
            <!-- 标签页导航 -->
            <div class="tabs">
                <button class="tab active" onclick="switchTab('events')">动态</button>
                <button class="tab" onclick="switchTab('comments')">历史评论</button>
                <button class="tab" onclick="switchTab('follows')">关注</button>
                <button class="tab" onclick="switchTab('followers')">粉丝</button>
            </div>
            
            <!-- 标签页内容 -->
            <div id="tab-events" class="tab-content active">
                <div class="section-title">用户动态</div>
                <div id="eventList">
                    <div class="loading">加载中...</div>
                </div>
            </div>
            
            <div id="tab-comments" class="tab-content">
                <div class="section-title">历史评论</div>
                <div id="commentList">
                    <div class="loading">加载中...</div>
                </div>
            </div>
            
            <div id="tab-follows" class="tab-content">
                <div class="section-title">关注列表</div>
                <div id="followList" class="user-list">
                    <div class="loading">加载中...</div>
                </div>
            </div>
            
            <div id="tab-followers" class="tab-content">
                <div class="section-title">粉丝列表</div>
                <div id="followerList" class="user-list">
                    <div class="loading">加载中...</div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let currentTab = 'events';
        let lastCommentTime = 0;
        let lastEventTime = -1;
        let userAvatar = '';
        let userName = '';
        let isFollowing = false;
        
        // 获取用户ID
        const urlParams = new URLSearchParams(window.location.search);
        const userId = urlParams.get('id');
        
        console.log('用户ID:', userId);
        
        // 切换标签页
        function switchTab(tabName) {
            console.log('切换标签页:', tabName);
            
            // 更新标签按钮状态
            document.querySelectorAll('.tab').forEach(function(tab) {
                tab.classList.remove('active');
            });
            event.target.classList.add('active');
            
            // 更新标签内容显示
            document.querySelectorAll('.tab-content').forEach(function(content) {
                content.classList.remove('active');
            });
            document.getElementById('tab-' + tabName).classList.add('active');
            
            currentTab = tabName;
            
            // 加载对应数据
            switch (tabName) {
                case 'comments':
                    if (document.getElementById('commentList').innerHTML.includes('加载中')) {
                        loadUserComments();
                    }
                    break;
                case 'follows':
                    if (document.getElementById('followList').innerHTML.includes('加载中')) {
                        loadUserFollows();
                    }
                    break;
                case 'followers':
                    if (document.getElementById('followerList').innerHTML.includes('加载中')) {
                        loadUserFollowers();
                    }
                    break;
                case 'events':
                    if (document.getElementById('eventList').innerHTML.includes('加载中')) {
                        loadUserEvents();
                    }
                    break;
            }
        }
        
        // 加载用户详情
        async function loadUserDetail() {
            if (!userId) {
                document.getElementById('radioList').innerHTML = '<div class="empty-state">用户ID不存在</div>';
                return;
            }
            
            try {
                // 并行获取所有数据
                const [userDetail, userSubcount, userLevel] = await Promise.all([
                    fetch('http://localhost:3000/user/detail?uid=' + userId).then(r => r.json()),
                    fetch('http://localhost:3000/user/subcount').then(r => r.json()),
                    fetch('http://localhost:3000/user/level').then(r => r.json())
                ]);
                
                // console.log('用户详情:', userDetail);
                console.log('用户统计:', userSubcount);
                console.log('用户等级完整数据:', userLevel);
                
                // 处理用户详情
                if (userDetail.code === 200 && userDetail.profile) {
                    const profile = userDetail.profile;
                    
                    console.log('用户profile完整数据:', JSON.stringify(profile, null, 2));
                    
                    // 更新用户信息
                    userName = profile.nickname || profile.name || '未知用户';
                    userAvatar = profile.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                    
                    document.getElementById('userName').textContent = userName;
                    document.getElementById('userAvatar').src = userAvatar;
                    
                    // 更新用户签名
                    if (profile.signature) {
                        document.getElementById('userSignature').textContent = profile.signature;
                    }
                    
                    // 更新性别
                    if (profile.gender !== undefined) {
                        const genderText = profile.gender === 1 ? '男' : (profile.gender === 2 ? '女' : '未知');
                        document.getElementById('userGender').textContent = genderText;
                    }
                    
                    // 更新出生日期
                    if (profile.birthday) {
                        const birthdayDate = new Date(profile.birthday);
                        const birthdayText = birthdayDate.toLocaleDateString('zh-CN', { year: 'numeric', month: '2-digit', day: '2-digit' });
                        document.getElementById('userBirthday').textContent = birthdayText;
                        
                        // 计算年龄
                        const today = new Date();
                        let age = today.getFullYear() - birthdayDate.getFullYear();
                        const monthDiff = today.getMonth() - birthdayDate.getMonth();
                        if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthdayDate.getDate())) {
                            age--;
                        }
                        document.getElementById('userAge').textContent = age + '岁';
                    }
                    
                    // 更新地区（省份和城市）
                    if (profile.province || profile.city) {
                        const provinceMap = {
                            '110000': '北京市', '120000': '天津市', '130000': '河北省', '140000': '山西省',
                            '150000': '内蒙古自治区', '210000': '辽宁省', '220000': '吉林省', '230000': '黑龙江省',
                            '310000': '上海市', '320000': '江苏省', '330000': '浙江省', '340000': '安徽省',
                            '350000': '福建省', '360000': '江西省', '370000': '山东省', '410000': '河南省',
                            '420000': '湖北省', '430000': '湖南省', '440000': '广东省', '450000': '广西壮族自治区',
                            '460000': '海南省', '500000': '重庆市', '510000': '四川省', '520000': '贵州省',
                            '530000': '云南省', '540000': '西藏自治区', '610000': '陕西省', '620000': '甘肃省',
                            '630000': '青海省', '640000': '宁夏回族自治区', '650000': '新疆维吾尔自治区',
                            '710000': '台湾省', '810000': '香港特别行政区', '820000': '澳门特别行政区'
                        };
                        
                        const cityMap = {
                            '420100': '武汉市', '110100': '北京市', '310100': '上海市', '440100': '广州市',
                            '440300': '深圳市', '330100': '杭州市', '320100': '南京市', '510100': '成都市',
                            '500100': '重庆市', '420100': '武汉市', '370100': '济南市', '370200': '青岛市'
                        };
                        
                        let locationText = '';
                        if (profile.province && provinceMap[profile.province]) {
                            locationText += provinceMap[profile.province];
                        }
                        if (profile.city && cityMap[profile.city]) {
                            if (locationText) locationText += ' ';
                            locationText += cityMap[profile.city];
                        }
                        document.getElementById('userLocation').textContent = locationText || '-';
                    }
                    
                    // 更新标签
                    if (profile.allAuthTypes && profile.allAuthTypes.length > 0) {
                        const tags = profile.allAuthTypes.map(auth => {
                            let tagText = auth.desc;
                            if (auth.tags && auth.tags.length > 0) {
                                tagText += ' ' + auth.tags.join(' ');
                            }
                            return tagText;
                        });
                        document.getElementById('userTags').textContent = tags.join(' ');
                    }
                    
                    // 更新用户等级
                    if (userDetail.level !== undefined) {
                            const level = userDetail.level;
                            const levelBadge = document.getElementById('userLevelBadge');
                            levelBadge.textContent = 'Lv.' + level;
                            
                            levelBadge.className = 'user-level-badge';
                            if (level === 0) {
                                levelBadge.classList.add('level-0');
                            } else if (level === 1) {
                                levelBadge.classList.add('level-1');
                            } else if (level === 2) {
                                levelBadge.classList.add('level-2');
                            } else if (level === 3) {
                                levelBadge.classList.add('level-3');
                            } else if (level === 4) {
                                levelBadge.classList.add('level-4');
                            } else if (level === 5) {
                                levelBadge.classList.add('level-5');
                            } else if (level === 6) {
                                levelBadge.classList.add('level-6');
                            } else if (level === 7) {
                                levelBadge.classList.add('level-7');
                            } else if (level === 8) {
                                levelBadge.classList.add('level-8');
                            } else if (level === 9) {
                                levelBadge.classList.add('level-9');
                            } else if (level === 10) {
                                levelBadge.classList.add('level-10');
                            }
                        }
                    
                    if (profile.followeds !== undefined) {
                        document.getElementById('followerCount').textContent = formatNumber(profile.followeds);
                    }
                    
                    if (profile.follows !== undefined) {
                        document.getElementById('followingCount').textContent = formatNumber(profile.follows);
                    }
                    
                    if (profile.eventCount !== undefined) {
                        document.getElementById('eventCount').textContent = formatNumber(profile.eventCount);
                    }
                    
                    // 处理"查看歌手页"按钮
                    const viewArtistSection = document.getElementById('viewArtistSection');
                    const viewArtistBtn = document.getElementById('viewArtistBtn');
                    
                    if (profile.artistId && profile.artistId !== 0) {
                        viewArtistSection.style.display = 'block';
                        viewArtistBtn.href = 'artist-detail.jsp?id=' + profile.artistId;
                        
                        // 设置歌曲、专辑、MV的链接
                        document.getElementById('songsLink').href = 'artist-detail.jsp?id=' + profile.artistId + '&type=songs';
                        document.getElementById('albumsLink').href = 'artist-detail.jsp?id=' + profile.artistId + '&type=albums';
                        document.getElementById('mvsLink').href = 'artist-detail.jsp?id=' + profile.artistId + '&type=mvs';
                        
                        // 获取歌手详情数据来更新统计
                        try {
                            const artistResponse = await fetch('http://localhost:3000/artists?id=' + profile.artistId);
                            const artistData = await artistResponse.json();
                            console.log('歌手详情数据:', artistData);
                            
                            if (artistData.code === 200 && artistData.artist) {
                                const artist = artistData.artist;
                                document.getElementById('songCount').textContent = formatNumber(artist.musicSize || 0);
                                document.getElementById('albumCount').textContent = formatNumber(artist.albumSize || 0);
                                document.getElementById('mvCount').textContent = formatNumber(artist.mvSize || 0);
                            }
                        } catch (error) {
                            console.error('获取歌手详情失败:', error);
                        }
                    } else {
                        viewArtistSection.style.display = 'none';
                        
                        // 如果不是歌手，隐藏歌曲、专辑、MV的链接
                        document.getElementById('songsLink').style.display = 'none';
                        document.getElementById('albumsLink').style.display = 'none';
                        document.getElementById('mvsLink').style.display = 'none';
                    }
                }
                
                // 处理用户统计
                if (userSubcount.code === 200) {
                    document.getElementById('statsPlaylistCount').textContent = formatNumber(userSubcount.playlistCount || 0);
                    document.getElementById('statsAlbumCount').textContent = formatNumber(userSubcount.albumCount || 0);
                    document.getElementById('statsMvCount').textContent = formatNumber(userSubcount.mvCount || 0);
                    document.getElementById('statsDjCount').textContent = formatNumber(userSubcount.djCount || 0);
                    
                    // 更新头部链接的统计
                    document.getElementById('songCount').textContent = formatNumber(userSubcount.sCount || 0);
                    document.getElementById('albumCount').textContent = formatNumber(userSubcount.albumCount || 0);
                    document.getElementById('mvCount').textContent = formatNumber(userSubcount.mvCount || 0);
                    
                    // 检查用户关注状态
                    await checkUserFollowStatus();
                }
                
                // 加载默认标签页数据（动态列表）
                await loadUserEvents();
                
            } catch (error) {
                console.error('加载用户详情失败:', error);
                document.getElementById('radioList').innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
            }
        }
        
        // 加载用户历史评论
        async function loadUserComments() {
            try {
                // 从 localStorage 获取 cookie
                const cookie = localStorage.getItem('netease_cookie') || '';
                
                let url = contextPath + '/api/netease/user/comment/history?uid=' + userId + '&limit=20';
                if (lastCommentTime > 0) {
                    url += '&time=' + lastCommentTime;
                }
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url);
                const result = await response.json();
                
                console.log('用户历史评论:', result);
                
                // 处理后端封装的数据结构
                let data = result.data;
                console.log('第一层 data:', data);
                
                if (data && data.data) {
                    data = data.data;
                    console.log('第二层 data:', data);
                }
                
                // 检查 data 的键
                if (data) {
                    console.log('data 的键:', Object.keys(data));
                }
                
                if (result.code === 200 && data) {
                    // 尝试多种可能的数据路径
                    let comments = null;
                    if (data.comments && Array.isArray(data.comments)) {
                        comments = data.comments;
                        console.log('从 data.comments 获取，数量:', comments.length);
                    } else if (Array.isArray(data)) {
                        comments = data;
                        console.log('data 直接是数组，数量:', data.length);
                    } else {
                        console.log('未找到评论数组，commentCount:', data.commentCount);
                    }
                    
                    if (Array.isArray(comments) && comments.length > 0) {
                        lastCommentTime = comments[comments.length - 1].time;
                        
                        // 渲染评论列表
                        const commentListHtml = comments.map(function(comment) {
                            const content = comment.content || '无内容';
                            const resourceTitle = comment.resourceTitle || '未知资源';
                            const time = comment.time ? new Date(comment.time).toLocaleString() : '未知时间';
                            
                            return `
                                <div class="comment-item">
                                    <div class="comment-content">` + content + `</div>
                                    <div class="comment-meta">` + resourceTitle + ` - ` + time + `</div>
                                </div>
                            `;
                        }).join('');
                        
                        document.getElementById('commentList').innerHTML = commentListHtml;
                    } else {
                        // 没有评论数据
                        document.getElementById('commentList').innerHTML = '<div class="empty-state">该用户暂无历史评论</div>';
                    }
                } else {
                    document.getElementById('commentList').innerHTML = '<div class="empty-state">暂无评论</div>';
                }
                
            } catch (error) {
                console.error('加载评论列表失败:', error);
                document.getElementById('commentList').innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
            }
        }
        
        // 加载用户关注列表
        async function loadUserFollows() {
            try {
                const response = await fetch('http://localhost:3000/user/follows?uid=' + userId + '&limit=50');
                const data = await response.json();
                
                // console.log('用户关注列表:', data);
                
                if (data.code === 200 && data.follow) {
                    const follows = data.follow;
                    
                    // 更新用户信息区域的关注数量
                    document.getElementById('followingCount').textContent = formatNumber(follows.length);
                    
                    if (follows.length === 0) {
                        document.getElementById('followList').innerHTML = '<div class="empty-state">暂无关注</div>';
                        return;
                    }
                    
                    // 渲染关注列表
                    const followListHtml = follows.map(function(user) {
                        const avatarUrl = user.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                        const name = user.nickname || user.name || '未知用户';
                        const followeds = user.followeds || 0;
                        
                        return `
                            <div class="user-list-card" onclick="openUserDetail(` + user.userId + `)">
                                <div class="user-list-avatar">
                                    <img src="` + avatarUrl + `" alt="` + name + `">
                                </div>
                                <div class="user-list-name">` + name + `</div>
                                <div class="user-list-meta">` + formatNumber(followeds) + ` 粉丝</div>
                            </div>
                        `;
                    }).join('');
                    
                    document.getElementById('followList').innerHTML = followListHtml;
                    
                } else {
                    document.getElementById('followList').innerHTML = '<div class="empty-state">暂无关注</div>';
                }
                
            } catch (error) {
                console.error('加载关注列表失败:', error);
                document.getElementById('followList').innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
            }
        }
        
        // 加载用户粉丝列表
        async function loadUserFollowers() {
            try {
                const response = await fetch('http://localhost:3000/user/followeds?uid=' + userId + '&limit=50');
                const data = await response.json();
                
                // console.log('用户粉丝列表:', data);
                
                if (data.code === 200 && data.followeds) {
                    const followers = data.followeds;
                    
                    if (followers.length === 0) {
                        document.getElementById('followerList').innerHTML = '<div class="empty-state">暂无粉丝</div>';
                        return;
                    }
                    
                    // 渲染粉丝列表
                    const followerListHtml = followers.map(function(user) {
                        const avatarUrl = user.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                        const name = user.nickname || user.name || '未知用户';
                        const followeds = user.followeds || 0;
                        
                        return `
                            <div class="user-list-card" onclick="openUserDetail(` + user.userId + `)">
                                <div class="user-list-avatar">
                                    <img src="` + avatarUrl + `" alt="` + name + `">
                                </div>
                                <div class="user-list-name">` + name + `</div>
                                <div class="user-list-meta">` + formatNumber(followeds) + ` 粉丝</div>
                            </div>
                        `;
                    }).join('');
                    
                    document.getElementById('followerList').innerHTML = followerListHtml;
                    
                } else {
                    document.getElementById('followerList').innerHTML = '<div class="empty-state">暂无粉丝</div>';
                }
                
            } catch (error) {
                console.error('加载粉丝列表失败:', error);
                document.getElementById('followerList').innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
            }
        }
        
        // 加载用户动态
        async function loadUserEvents() {
            try {
                let url = 'http://localhost:3000/user/event?uid=' + userId + '&limit=30';
                if (lastEventTime > -1) {
                    url += '&lasttime=' + lastEventTime;
                }
                
                const response = await fetch(url);
                const data = await response.json();
                
                // console.log('用户动态:', data);
                // console.log('用户动态完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.events && data.events.length > 0) {
                    const events = data.events;
                    
                    lastEventTime = data.lasttime || -1;
                    
                    // 更新用户信息区域的动态数量
                    document.getElementById('eventCount').textContent = formatNumber(events.length);
                    
                    console.log('动态数量:', events.length);
                    console.log('第一个动态数据:', JSON.stringify(events[0], null, 2));
                    
                    // 渲染动态列表
                    const eventListHtml = await Promise.all(events.map(async function(event) {
                        console.log('处理动态类型:', event.type, '数据:', JSON.stringify(event, null, 2));
                        
                        // 打印所有可能的图片字段
                        // console.log('event.pics:', JSON.stringify(event.pics, null, 2));
                        // console.log('event.picUrls:', JSON.stringify(event.picUrls, null, 2));
                        // console.log('event.imgs:', JSON.stringify(event.imgs, null, 2));
                        // console.log('event.json:', JSON.stringify(event.json, null, 2));
                        
                        // event.json 可能是字符串，需要先解析
                        let eventJson = event.json;
                        if (typeof eventJson === 'string') {
                            try {
                                eventJson = JSON.parse(eventJson);
                                console.log('解析后的event.json:', JSON.stringify(eventJson, null, 2));
                            } catch (e) {
                                console.error('解析event.json失败:', e);
                                eventJson = {};
                            }
                        }
                        
                        let typeLabel = '';
                        let typeClass = '';
                        let title = '';
                        let coverUrl = '';
                        let threadId = event.threadId || '';
                        
                        // 从 info.commentThread.resourceInfo 获取类型和内容
                        const resourceInfo = event.info?.commentThread?.resourceInfo;
                        const eventType = resourceInfo?.eventType || event.type;
                        
                        console.log('resourceInfo完整数据:', JSON.stringify(resourceInfo, null, 2));
                        console.log('resourceInfo.name:', resourceInfo?.name);
                        console.log('resourceInfo.imgUrl:', resourceInfo?.imgUrl);
                        console.log('resourceInfo.picUrl:', resourceInfo?.picUrl);
                        console.log('resourceInfo.coverUrl:', resourceInfo?.coverUrl);
                        
                        // 优先使用 event.pics 中的图片
                        if (event.pics && event.pics.length > 0) {
                            coverUrl = event.pics[0].originUrl || 
                                       event.pics[0].pcSquareUrl || 
                                       event.pics[0].squareUrl || 
                                       event.pics[0].pcRectangleUrl || 
                                       event.pics[0].rectangleUrl;
                            console.log('使用event.pics中的图片:', coverUrl);
                        }
                        
                        switch (eventType) {
                            case 18:
                                typeLabel = '分享单曲';
                                typeClass = 'event-type-18';
                                title = resourceInfo?.name || eventJson?.song?.name || eventJson?.msg || '分享了一首单曲';
                                // 如果还没有coverUrl，尝试从其他字段获取
                                if (!coverUrl) {
                                    coverUrl = resourceInfo?.imgUrl || resourceInfo?.picUrl || resourceInfo?.coverUrl ||
                                               eventJson?.song?.album?.picUrl || 
                                               eventJson?.song?.al?.picUrl || 
                                               eventJson?.song?.album?.blurPicUrl || 
                                               eventJson?.song?.al?.blurPicUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                // 检查coverUrl是否存在且有效
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                console.log('单曲封面URL:', coverUrl);
                                break;
                            case 19:
                                typeLabel = '分享专辑';
                                typeClass = 'event-type-19';
                                title = resourceInfo?.name || eventJson?.album?.name || eventJson?.msg || '分享了一张专辑';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.album?.picUrl || 
                                               eventJson?.album?.blurPicUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 17:
                            case 28:
                                typeLabel = '分享电台节目';
                                typeClass = 'event-type-17';
                                title = resourceInfo?.name || eventJson?.program?.name || eventJson?.msg || '分享了一个电台节目';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.program?.coverUrl || 
                                               eventJson?.program?.blurCoverUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 22:
                                typeLabel = '转发';
                                typeClass = 'event-type-22';
                                title = resourceInfo?.name || eventJson?.msg || event.info?.comment?.content || eventJson?.event?.json?.msg || '转发了一条动态';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.event?.json?.song?.album?.picUrl || 
                                               eventJson?.event?.json?.album?.picUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 39:
                                typeLabel = '发布视频';
                                typeClass = 'event-type-39';
                                title = resourceInfo?.name || eventJson?.msg || eventJson?.video?.title || '发布了一个视频';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.video?.coverUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 35:
                            case 13:
                                typeLabel = '分享歌单';
                                typeClass = 'event-type-35';
                                title = resourceInfo?.name || eventJson?.playlist?.name || eventJson?.msg || '分享了一个歌单';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.playlist?.coverImgUrl || 
                                               eventJson?.playlist?.coverUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=playlist%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=playlist%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 24:
                                typeLabel = '分享专栏文章';
                                typeClass = 'event-type-24';
                                title = resourceInfo?.name || eventJson?.topic?.title || eventJson?.msg || '分享了一篇专栏文章';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.topic?.coverUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=article%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=article%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            case 41:
                            case 21:
                                typeLabel = '分享视频';
                                typeClass = 'event-type-41';
                                title = resourceInfo?.name || eventJson?.msg || eventJson?.video?.title || '分享了一个视频';
                                if (!coverUrl) {
                                    coverUrl = eventJson?.video?.coverUrl || 
                                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                if (!coverUrl || coverUrl === '' || coverUrl === 'null' || coverUrl === 'undefined') {
                                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&amp;image_size=square';
                                }
                                break;
                            default:
                                typeLabel = '未知类型';
                                typeClass = '';
                                title = resourceInfo?.name || eventJson?.msg || event.info?.comment?.content || '无内容';
                                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20high%20quality&image_size=square';
                        }
                        
                        const time = new Date(event.eventTime).toLocaleString();
                        
                        // 提取动态描述
                        let description = '';
                        console.log('检查eventJson.msg:', eventJson?.msg);
                        if (eventJson?.msg) {
                            const msg = eventJson.msg;
                            // console.log('原始消息:', msg);
                            // 移除话题标签后的纯文本描述
                            const pureMsg = msg.replace(/#[^#\s]+#/g, '').trim();
                            // console.log('纯文本描述:', pureMsg);
                            if (pureMsg) {
                                description = '<div class="event-description">' + pureMsg + '</div>';
                            }
                        }
                        // console.log('最终描述:', description);
                        
                        // 提取歌曲信息
                        let songInfo = '';
                        // console.log('检查歌曲信息 - eventType:', eventType, 'eventJson?.song:', eventJson?.song);
                        if (eventType === 18 && eventJson?.song) {
                            const song = eventJson.song;
                            const songName = song.name || '未知歌曲';
                            const artists = song.artists || song.ar || [];
                            const artistName = artists.length > 0 ? artists.map(a => a.name || a.artistName).join('/') : '未知歌手';
                            
                            // console.log('歌曲信息:', songName, '-', artistName);
                            
                            songInfo = '<div class="song-info">' +
                                '<div class="song-item">' +
                                    '<div class="song-cover-small">' +
                                        '<img src="' + coverUrl + '" alt="' + songName + '">' +
                                        '<button class="song-play-btn" onclick="playSong(' + (song.id || 0) + ')">' +
                                            '<i class="fas fa-play"></i>' +
                                        '</button>' +
                                    '</div>' +
                                    '<div class="song-details">' +
                                        '<div class="song-name">' + songName + '</div>' +
                                        '<div class="song-artist">' + artistName + '</div>' +
                                    '</div>' +
                                '</div>' +
                            '</div>';
                        }
                        // console.log('最终歌曲信息:', songInfo);
                        
                        // 提取话题标签
                        let topics = '';
                        if (eventJson?.msg) {
                            const msg = eventJson.msg;
                            const topicMatches = msg.match(/#[^#\s]+#/g) || [];
                            if (topicMatches.length > 0) {
                                topics = '<div class="event-topics">' + topicMatches.map(topic => '<a href="#" class="topic-tag">' + topic + '</a>').join(' ') + '</div>';
                            }
                        }
                        
                        // 加载评论
                        let commentsHtml = '';
                        if (threadId) {
                            commentsHtml = await loadEventComments(threadId);
                        }
                        
                        // console.log('准备渲染动态HTML:');
                        // console.log('- 描述:', description);
                        // console.log('- 话题:', topics);
                        // console.log('- 歌曲信息:', songInfo);
                        // console.log('- 图片URL:', coverUrl);
                        // console.log('- 标题:', title);
                        // console.log('- 类型标签:', typeLabel);
                        
                        // 判断是否需要显示图片区域（有实际图片且不是默认占位图）
                        const shouldShowImage = coverUrl && !coverUrl.includes('trae-api-cn.mchost.guru');
                        
                        return '<div class="event-item">' +
                            '<div class="event-header">' +
                                '<div class="event-user-info">' +
                                    '<div class="event-user-avatar">' +
                                        '<img src="' + userAvatar + '" alt="' + userName + '">' +
                                    '</div>' +
                                    '<div class="event-user-details">' +
                                        '<div class="event-user-name">' + userName + '</div>' +
                                        '<div class="event-action">' + typeLabel + '</div>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="event-time">' + time + '</div>' +
                            '</div>' +
                            '<div class="event-content">' +
                                description +
                                topics +
                                songInfo +
                                (shouldShowImage ? '<div class="event-cover-large">' +
                                    '<img src="' + coverUrl + '" alt="' + title + '">' +
                                '</div>' : '') +
                                '<div class="event-interactions">' +
                                    '<button class="interaction-btn like-btn">' +
                                        '<i class="fas fa-heart"></i> <span>' + (event.info?.commentThread?.likedCount || 0) + '</span>' +
                                    '</button>' +
                                    '<button class="interaction-btn repost-btn">' +
                                        '<i class="fas fa-retweet"></i> <span>' + (event.info?.commentThread?.shareCount || 0) + '</span>' +
                                    '</button>' +
                                    '<button class="interaction-btn comment-btn" onclick="toggleComments(this, \'' + threadId + '\')">' +
                                        '<i class="fas fa-comment"></i> <span>' + (event.info?.commentThread?.commentCount || 0) + '</span>' +
                                    '</button>' +
                                '</div>' +
                                '<div class="event-comments-container" id="comments-' + threadId + '" style="display: none;">' +
                                    commentsHtml +
                                '</div>' +
                            '</div>' +
                        '</div>';
                    }));
                    
                    document.getElementById('eventList').innerHTML = eventListHtml.join('');
                    
                } else {
                    console.log('没有动态数据或数据格式不正确');
                    document.getElementById('eventList').innerHTML = '<div class="empty-state">暂无动态</div>';
                }
                
            } catch (error) {
                console.error('加载动态列表失败:', error);
                document.getElementById('eventList').innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
            }
        }
        
        // 加载动态评论
        async function loadEventComments(threadId) {
            try {
                const response = await fetch('http://localhost:3000/comment/event?threadId=' + threadId);
                const data = await response.json();
                
                console.log('动态评论:', data);
                
                if (data.code === 200 && data.comments && data.comments.length > 0) {
                    const comments = data.comments;
                    
                    const commentsHtml = comments.map(function(comment) {
                        const avatarUrl = comment.user?.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                        const userName = comment.user?.nickname || comment.user?.name || '未知用户';
                        const content = comment.content || '';
                        const time = new Date(comment.time).toLocaleString();
                        
                        return '<div class="event-comment-item">' +
                            '<div class="event-comment-avatar">' +
                                '<img src="' + avatarUrl + '" alt="' + userName + '">' +
                            '</div>' +
                            '<div class="event-comment-content">' +
                                '<div class="event-comment-user">' + userName + '</div>' +
                                '<div class="event-comment-text">' + content + '</div>' +
                                '<div class="event-comment-time">' + time + '</div>' +
                            '</div>' +
                        '</div>';
                    }).join('');
                    
                    return '<div class="event-comments">' +
                        '<div class="event-comments-title">评论 (' + comments.length + ')</div>' +
                        commentsHtml +
                    '</div>';
                } else {
                    return '';
                }
                
            } catch (error) {
                console.error('加载动态评论失败:', error);
                return '';
            }
        }
        
        // 播放歌曲
        function playSong(songId) {
            console.log('播放歌曲:', songId);
            alert('播放歌曲功能待实现，歌曲ID: ' + songId);
        }
        
        // 打开电台详情
        // 打开用户详情
        function openUserDetail(userId) {
            console.log('打开用户详情:', userId);
            window.location.href = 'user-detail.jsp?id=' + userId;
        }
        
        // 切换评论显示/隐藏
        function toggleComments(btn, threadId) {
            const commentsContainer = document.getElementById('comments-' + threadId);
            if (commentsContainer) {
                if (commentsContainer.style.display === 'none') {
                    commentsContainer.style.display = 'block';
                } else {
                    commentsContainer.style.display = 'none';
                }
            }
        }
        
        // 格式化数字
        function formatNumber(num) {
            if (!num) return '0';
            if (num >= 10000) {
                return (num / 10000).toFixed(1) + '万';
            } else if (num >= 1000) {
                return (num / 1000).toFixed(1) + 'k';
            }
            return num.toString();
        }
        
        // 检查用户关注状态
        async function checkUserFollowStatus() {
            try {
                const response = await fetch('http://localhost:3000/user/follows?limit=1000');
                const data = await response.json();
                
                if (data.code === 200 && data.follow) {
                    const followedUsers = data.follow;
                    isFollowing = followedUsers.some(user => user.userId === parseInt(userId));
                    
                    const followBtn = document.getElementById('followBtn');
                    if (followBtn) {
                        followBtn.textContent = isFollowing ? '已关注' : '关注';
                        followBtn.classList.toggle('following', isFollowing);
                    }
                }
            } catch (error) {
                console.error('检查用户关注状态失败:', error);
            }
        }
        
        // 关注/取消关注用户
        async function toggleUserFollow() {
            const followBtn = document.getElementById('followBtn');
            
            try {
                const t = isFollowing ? 0 : 1;
                const response = await fetch('http://localhost:3000/follow?id=' + userId + '&t=' + t);
                const data = await response.json();
                
                if (data.code === 200) {
                    isFollowing = !isFollowing;
                    followBtn.textContent = isFollowing ? '已关注' : '关注';
                    followBtn.classList.toggle('following', isFollowing);
                    
                    // 更新关注数量
                    const followingCountElement = document.getElementById('followingCount');
                    if (followingCountElement) {
                        let count = parseInt(followingCountElement.textContent.replace(/[^0-9]/g, '')) || 0;
                        count += isFollowing ? 1 : -1;
                        followingCountElement.textContent = formatNumber(count);
                    }
                } else {
                    alert('操作失败，请稍后重试');
                }
            } catch (error) {
                console.error('关注用户失败:', error);
                alert('网络错误，请稍后重试');
            }
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            loadUserDetail();
            
            // 绑定关注按钮点击事件
            const followBtn = document.getElementById('followBtn');
            if (followBtn) {
                followBtn.addEventListener('click', toggleUserFollow);
            }
        });
    </script>
</body>
</html>
