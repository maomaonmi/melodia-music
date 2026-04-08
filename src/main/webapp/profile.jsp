<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人中心 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 个人中心特定样式 -->
    <style type="text/css">
        .profile-container {
            padding: 32px;
            min-height: 100vh;
            background:
                linear-gradient(135deg, rgba(102, 126, 234, 0.15) 0%, rgba(118, 75, 162, 0.15) 100%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%);
            background-size: 100% 100%, 30px 30px, 30px 30px;
            background-position: 0 0, 0 0, 15px 15px;
            backdrop-filter: blur(10px);
        }

        .profile-content {
            max-width: 1200px;
            margin: 0 auto;
        }

        .profile-header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 32px;
            margin-bottom: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .profile-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 12px;
            padding: 4px;
            backdrop-filter: blur(10px);
        }

        .tab-button {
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

        .tab-button.active {
            background: #1890ff;
            color: white;
            box-shadow: 0 4px 12px rgba(24, 144, 255, 0.3);
        }

        .tab-button:hover:not(.active) {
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

        /* 个人资料卡片 */
        .profile-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 32px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .profile-avatar-section {
            display: flex;
            align-items: center;
            gap: 24px;
            margin-bottom: 32px;
        }

        .profile-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid rgba(24, 144, 255, 0.2);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
        }

        .edit-profile-btn {
            position: absolute;
            bottom: -10px;
            left: 50%;
            transform: translateX(-50%);
            background: linear-gradient(45deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 20px;
            padding: 8px 20px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 6px;
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
            transition: all 0.3s ease;
        }

        .edit-profile-btn:hover {
            transform: translateX(-50%) translateY(-2px);
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.4);
        }

        .edit-icon {
            font-size: 16px;
        }

        .profile-info h2 {
            font-size: 28px;
            font-weight: bold;
            color: #333;
            margin-bottom: 8px;
        }

        .profile-level {
            background: linear-gradient(45deg, #ff6b6b, #ffa726);
            color: white;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
            display: inline-block;
        }

        .profile-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-bottom: 32px;
        }

        .stat-item {
            background: rgba(24, 144, 255, 0.05);
            border-radius: 12px;
            padding: 20px;
            text-align: center;
            border: 1px solid rgba(24, 144, 255, 0.1);
        }

        .stat-number {
            font-size: 24px;
            font-weight: bold;
            color: #1890ff;
            margin-bottom: 4px;
        }

        .stat-label {
            font-size: 14px;
            color: #666;
        }

        /* 消息界面 */
        .messages-container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 32px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .message-item {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 16px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.05);
            transition: background-color 0.2s ease;
        }

        .message-item:hover {
            background: rgba(24, 144, 255, 0.05);
            border-radius: 8px;
        }

        .message-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            object-fit: cover;
        }

        .message-content {
            flex: 1;
        }

        .message-title {
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
        }

        .message-preview {
            font-size: 14px;
            color: #666;
            line-height: 1.4;
        }

        .message-time {
            font-size: 12px;
            color: #999;
        }

        .no-messages {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }

        /* 事件样式 */
        .event-item {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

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

        .event-type-35 {
            background: #eb2f96;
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

        /* 评论样式 */
        .comment-item {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 12px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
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

        /* 用户列表样式 */
        .user-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
            margin-top: 20px;
        }

        .user-list-card {
            background: rgba(255, 255, 255, 0.95);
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
            overflow: hidden;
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

        /* 播放记录样式 */
        .play-record-section {
            margin: 32px 0;
            padding: 24px;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 16px;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .record-tabs {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }

        .record-tab-btn {
            padding: 8px 20px;
            background: rgba(24, 144, 255, 0.1);
            border: 1px solid rgba(24, 144, 255, 0.3);
            border-radius: 20px;
            color: #1890ff;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 14px;
        }

        .record-tab-btn:hover {
            background: rgba(24, 144, 255, 0.2);
            border-color: rgba(24, 144, 255, 0.5);
        }

        .record-tab-btn.active {
            background: #1890ff;
            color: white;
            border-color: #1890ff;
        }

        .record-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .record-item {
            display: flex;
            align-items: center;
            padding: 12px;
            background: rgba(255, 255, 255, 0.5);
            border-radius: 12px;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .record-item:hover {
            background: rgba(255, 255, 255, 0.8);
            transform: translateX(4px);
        }

        .record-cover {
            width: 48px;
            height: 48px;
            border-radius: 8px;
            object-fit: cover;
            margin-right: 12px;
            flex-shrink: 0;
        }

        .record-info {
            flex: 1;
            min-width: 0;
        }

        .record-name {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .record-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .record-time {
            font-size: 12px;
            color: #999;
            margin-left: 12px;
            flex-shrink: 0;
        }

        /* 听歌足迹样式 */
        .listening-stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-bottom: 32px;
        }

        .listening-stat-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 16px;
            padding: 24px;
            text-align: center;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: all 0.3s ease;
        }

        .listening-stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
        }

        .stat-icon {
            font-size: 32px;
            margin-bottom: 12px;
        }

        .stat-title {
            font-size: 14px;
            color: #666;
            margin-bottom: 8px;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: #1890ff;
            margin-bottom: 4px;
        }

        .stat-desc {
            font-size: 12px;
            color: #999;
        }

        .listening-reports {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .report-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            background: rgba(24, 144, 255, 0.05);
            border-radius: 8px;
            padding: 4px;
        }

        .report-tab-btn {
            flex: 1;
            padding: 10px 20px;
            border: none;
            background: transparent;
            border-radius: 6px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 500;
            color: #666;
        }

        .report-tab-btn.active {
            background: #1890ff;
            color: white;
            box-shadow: 0 2px 8px rgba(24, 144, 255, 0.3);
        }

        .report-tab-btn:hover:not(.active) {
            background: rgba(24, 144, 255, 0.1);
            color: #1890ff;
        }

        .report-content {
            min-height: 200px;
        }

        .report-item {
            padding: 16px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.05);
            transition: background-color 0.2s ease;
        }

        .report-item:hover {
            background: rgba(24, 144, 255, 0.05);
            border-radius: 8px;
        }

        .report-item:last-child {
            border-bottom: none;
        }

        .report-date {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }

        .report-songs {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
        }

        .report-song {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 12px;
            background: rgba(24, 144, 255, 0.05);
            border-radius: 8px;
            font-size: 13px;
            color: #666;
        }

        .report-song-cover {
            width: 32px;
            height: 32px;
            border-radius: 4px;
            object-fit: cover;
        }

        .report-song-info {
            flex: 1;
            min-width: 0;
        }

        .report-song-title {
            font-weight: 500;
            color: #333;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .report-song-artist {
            font-size: 12px;
            color: #999;
        }

        /* 响应式设计 */
        @media (max-width: 768px) {
            .profile-container {
                margin-left: 0;
                padding: 16px;
            }
            
            .profile-avatar-section {
                flex-direction: column;
                text-align: center;
            }
            
            .profile-stats {
                grid-template-columns: 1fr;
            }

            .user-list {
                grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            }

            .listening-stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- 主内容区域 -->
        <div class="main-content">
            
            <!-- 内容区域 -->
            <div class="content-area">
            <div class="profile-content">
                <!-- 标签页导航 -->
                <div class="profile-tabs">
                    <button class="tab-button active" onclick="switchTab('profile')">个人资料</button>
                    <button class="tab-button" onclick="switchTab('events')">动态</button>
                    <button class="tab-button" onclick="switchTab('comments')">历史评论</button>
                    <button class="tab-button" onclick="switchTab('follows')">关注</button>
                    <button class="tab-button" onclick="switchTab('followers')">粉丝</button>
                    <button class="tab-button" onclick="switchTab('artists')">收藏歌手</button>
                    <button class="tab-button" onclick="switchTab('messages')">消息中心</button>
                </div>

                <!-- 个人资料标签页 -->
                <div id="profile-tab" class="tab-content active">
                    <div class="profile-card">
                        <div class="profile-avatar-section">
                            <img id="user-avatar" class="profile-avatar" src="https://picsum.photos/120/120?random=1" alt="用户头像">
                            <div class="profile-info">
                                <h2 id="user-nickname">加载中...</h2>
                                <span class="profile-level" id="user-level">Lv.0</span>
                            </div>
                            <button class="edit-profile-btn" onclick="window.location.href='edit-profile.jsp'">
                                <span class="edit-icon">✏️</span>
                                <span>编辑资料</span>
                            </button>
                        </div>

                        <div class="profile-stats">
                            <div class="stat-item">
                                <div class="stat-number" id="play-count">0</div>
                                <div class="stat-label">累计播放</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="follow-count">0</div>
                                <div class="stat-label">关注</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="fans-count">0</div>
                                <div class="stat-label">粉丝</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="event-count">0</div>
                                <div class="stat-label">动态</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="playlist-count">0</div>
                                <div class="stat-label">歌单</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="album-count">0</div>
                                <div class="stat-label">收藏专辑</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="mv-count">0</div>
                                <div class="stat-label">收藏MV</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number" id="dj-count">0</div>
                                <div class="stat-label">收藏DJ</div>
                            </div>
                        </div>

                        <!-- 用户信息详情 -->
                        <div id="user-details" class="user-details">
                            <!-- 用户详情信息将通过JavaScript动态加载 -->
                        </div>

                        <!-- 播放记录 -->
                        <div class="play-record-section">
                            <h3 style="margin: 32px 0 24px; color: #333;">播放记录</h3>
                            <div class="record-tabs">
                                <button class="record-tab-btn active" onclick="switchRecordTab('all')">全部</button>
                                <button class="record-tab-btn" onclick="switchRecordTab('week')">最近一周</button>
                            </div>
                            <div id="record-list" class="record-list">
                                <div class="loading">加载中...</div>
                            </div>
                        </div>

                        <!-- 听歌足迹 -->
                        <div class="listening-section">
                            <h3 style="margin: 32px 0 24px; color: #333;">听歌足迹</h3>
                            
                            <!-- 听歌足迹统计卡片 -->
                            <div class="listening-stats-grid">
                                <div class="listening-stat-card">
                                    <div class="stat-icon">📅</div>
                                    <div class="stat-title">年度听歌足迹</div>
                                    <div class="stat-value" id="yearly-count">--</div>
                                    <div class="stat-desc">首歌曲</div>
                                </div>
                                <div class="listening-stat-card">
                                    <div class="stat-icon">🎵</div>
                                    <div class="stat-title">今日收听</div>
                                    <div class="stat-value" id="today-count">--</div>
                                    <div class="stat-desc">首歌曲</div>
                                </div>
                                <div class="listening-stat-card">
                                    <div class="stat-icon">⏱️</div>
                                    <div class="stat-title">总收听时长</div>
                                    <div class="stat-value" id="total-duration">--</div>
                                    <div class="stat-desc">分钟</div>
                                </div>
                                <div class="listening-stat-card">
                                    <div class="stat-icon">📊</div>
                                    <div class="stat-title">本周收听</div>
                                    <div class="stat-value" id="week-duration">--</div>
                                    <div class="stat-desc">分钟</div>
                                </div>
                                <div class="listening-stat-card">
                                    <div class="stat-icon">📈</div>
                                    <div class="stat-title">本月收听</div>
                                    <div class="stat-value" id="month-duration">--</div>
                                    <div class="stat-desc">分钟</div>
                                </div>
                            </div>

                            <!-- 听歌足迹报告 -->
                            <div class="listening-reports">
                                <h4 style="margin-bottom: 16px; color: #333;">听歌报告</h4>
                                <div class="report-tabs">
                                    <button class="report-tab-btn active" onclick="switchReportTab('week')">本周</button>
                                    <button class="report-tab-btn" onclick="switchReportTab('month')">本月</button>
                                    <button class="report-tab-btn" onclick="switchReportTab('year')">年度</button>
                                </div>
                                <div id="report-content" class="report-content">
                                    <div class="loading">加载中...</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 消息中心标签页 -->
                <div id="messages-tab" class="tab-content">
                    <div class="messages-container">
                        <h3 style="margin-bottom: 24px; color: #333;">我的消息</h3>
                        <div id="messages-list">
                            <!-- 消息列表将通过JavaScript动态加载 -->
                        </div>
                    </div>
                </div>

                <!-- 动态标签页 -->
                <div id="events-tab" class="tab-content">
                    <div class="events-container">
                        <h3 style="margin-bottom: 24px; color: #333;">我的动态</h3>
                        <div id="event-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>

                <!-- 历史评论标签页 -->
                <div id="comments-tab" class="tab-content">
                    <div class="comments-container">
                        <h3 style="margin-bottom: 24px; color: #333;">历史评论</h3>
                        <div id="comment-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>

                <!-- 关注标签页 -->
                <div id="follows-tab" class="tab-content">
                    <div class="follows-container">
                        <h3 style="margin-bottom: 24px; color: #333;">我的关注</h3>
                        <div id="follow-list" class="user-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>

                <!-- 粉丝标签页 -->
                <div id="followers-tab" class="tab-content">
                    <div class="followers-container">
                        <h3 style="margin-bottom: 24px; color: #333;">我的粉丝</h3>
                        <div id="follower-list" class="user-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>

                <!-- 收藏歌手标签页 -->
                <div id="artists-tab" class="tab-content">
                    <div class="artists-container">
                        <h3 style="margin-bottom: 24px; color: #333;">收藏的歌手</h3>
                        <div id="artist-list" class="user-list">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 引入JavaScript -->
    <script src="static/js/profile.js"></script>
            </div>
        </div>
    </div>
</body>
</html>