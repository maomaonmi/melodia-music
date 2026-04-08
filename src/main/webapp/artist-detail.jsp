<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌手详情 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <style>
        /* 歌手详情页面样式 */
        .artist-detail-page {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            display: flex;
            gap: 24px;
        }
        
        .artist-main-content {
            flex: 1;
            min-width: 0;
        }
        
        .artist-sidebar {
            width: 280px;
            flex-shrink: 0;
        }
        
        /* 歌手信息区域 */
        .artist-info-section {
            display: flex;
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
        }
        
        /* 歌手简介区域 */
        .artist-bio-section {
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            color: #333;
            margin-bottom: 20px;
        }
        
        /* 相似歌手区域 */
        .similar-artists-section {
            position: sticky;
            top: 20px;
            background-color: #f9f9f9;
            border-radius: 8px;
            padding: 20px;
        }
        
        .similar-artists-list {
            max-height: 600px;
            overflow-y: auto;
        }
        
        .similar-artist-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 10px 0;
            border-bottom: 1px solid #e5e7eb;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .similar-artist-item:last-child {
            border-bottom: none;
        }
        
        .similar-artist-item:hover {
            background-color: #f0f0f0;
            padding-left: 8px;
        }
        
        .similar-artist-cover {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }
        
        .similar-artist-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .similar-artist-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            flex: 1;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .artist-description {
            width: 100%;
            margin-top: 24px;
            padding: 20px;
            background-color: #f9f9f9;
            border-radius: 8px;
        }
        
        .artist-description h3 {
            font-size: 18px;
            font-weight: bold;
            color: #333;
            margin-bottom: 12px;
        }
        
        .artist-description h4 {
            font-size: 15px;
            font-weight: bold;
            color: #555;
            margin-top: 16px;
            margin-bottom: 8px;
        }
        
        .artist-description p {
            font-size: 14px;
            color: #666;
            line-height: 1.8;
            margin: 0;
            padding-bottom: 16px;
        }
        
        .artist-description-toggle {
            margin-top: 16px;
            padding-top: 16px;
            border-top: 1px solid #e5e7eb;
            text-align: center;
        }
        
        .artist-description-toggle button {
            background: none;
            border: none;
            color: #1890ff;
            font-size: 14px;
            cursor: pointer;
            padding: 8px 16px;
            transition: all 0.3s ease;
        }
        
        .artist-description-toggle button:hover {
            color: #40a9ff;
            text-decoration: underline;
        }
        
        .artist-avatar-large {
            width: 200px;
            height: 200px;
            border-radius: 50%;
            overflow: hidden;
            margin-right: 32px;
            flex-shrink: 0;
        }
        
        .artist-avatar-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-info-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            padding: 20px 0;
        }
        
        .artist-name-large {
            font-size: 32px;
            font-weight: bold;
            margin-bottom: 16px;
            color: #333;
        }
        
        .artist-meta {
            display: flex;
            align-items: center;
            margin-bottom: 24px;
            color: #666;
        }
        
        .artist-meta-item {
            margin-right: 24px;
            font-size: 14px;
        }
        
        .artist-buttons {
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
        
        .play-all-btn {
            background-color: #1890ff;
            color: white;
            border: none;
            padding: 10px 24px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            display: flex;
            align-items: center;
            transition: all 0.3s ease;
        }
        
        .play-all-btn:hover {
            background-color: #40a9ff;
        }
        
        .play-all-btn span:first-child {
            margin-right: 8px;
        }
        
        /* 歌曲标签页 */
        .song-tabs {
            margin-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .tab-btn {
            background: none;
            border: none;
            padding: 12px 24px;
            font-size: 16px;
            cursor: pointer;
            margin-right: 24px;
            color: #666;
            transition: all 0.3s ease;
            border-bottom: 2px solid transparent;
        }
        
        .tab-btn:hover {
            color: #1890ff;
        }
        
        .tab-btn.active {
            color: #1890ff;
            border-bottom-color: #1890ff;
        }
        
        /* 歌曲列表 */
        .song-list {
            margin-bottom: 24px;
        }
        
        .song-header {
            display: flex;
            padding: 12px 24px;
            background-color: #f9f9f9;
            border-radius: 4px;
            margin-bottom: 12px;
            font-size: 14px;
            color: #666;
        }
        
        .song-header-index {
            width: 60px;
            text-align: center;
        }
        
        .song-header-title {
            flex: 1;
        }
        
        .song-header-album {
            width: 200px;
        }
        
        .song-header-duration {
            width: 80px;
            text-align: center;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 24px;
            border-radius: 4px;
            margin-bottom: 8px;
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .song-item:hover {
            background-color: #f5f5f5;
        }
        
        .song-index {
            width: 60px;
            text-align: center;
            font-size: 14px;
            color: #999;
        }
        
        .song-title {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .song-cover {
            width: 40px;
            height: 40px;
            border-radius: 4px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-info {
            flex: 1;
        }
        
        .song-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .song-artist {
            font-size: 12px;
            color: #999;
        }
        
        .song-play-btn {
            background: none;
            border: none;
            cursor: pointer;
            color: #999;
            font-size: 16px;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 50%;
        }
        
        .song-play-btn:hover {
            color: #1890ff;
            background-color: rgba(24, 144, 255, 0.1);
        }
        
        /* VIP标识 */
        .song-vip-badge {
            display: inline-flex;
            align-items: center;
            padding: 2px 6px;
            background: linear-gradient(135deg, #ff6b6b, #ee5a5a);
            color: #fff;
            font-size: 10px;
            font-weight: 600;
            border-radius: 3px;
        }
        
        .song-vip-badge::before {
            content: '👑';
            margin-right: 2px;
        }
        
        /* 音质标识 */
        .song-quality-badge {
            display: inline-flex;
            align-items: center;
            padding: 2px 6px;
            font-size: 10px;
            font-weight: 600;
            border-radius: 3px;
            margin-left: 6px;
        }
        
        .song-quality-badge.hq {
            background-color: #ff9800;
            color: #fff;
        }
        
        .song-quality-badge.sq {
            background-color: #2196f3;
            color: #fff;
        }
        
        .song-quality-badge.hires {
            background: linear-gradient(135deg, #9c27b0, #7b1fa2);
            color: #fff;
        }
        
        /* MV按钮 */
        .song-mv-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            background-color: #ff5722;
            color: #fff;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-left: 6px;
        }
        
        .song-mv-btn:hover {
            background-color: #f4511e;
            transform: scale(1.1);
        }
        
        .song-album {
            width: 200px;
            font-size: 14px;
            color: #999;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .song-album:hover {
            color: #1890ff;
        }
        
        .song-duration {
            width: 80px;
            text-align: center;
            font-size: 14px;
            color: #999;
        }
        
        /* 加载状态 */
        .loading {
            text-align: center;
            padding: 48px 0;
            color: #999;
            font-size: 14px;
        }
        
        /* 无结果状态 */
        .no-results {
            text-align: center;
            padding: 48px 0;
            color: #999;
        }
        
        .no-results h3 {
            font-size: 16px;
            margin-bottom: 8px;
            color: #666;
        }
        
        .no-results p {
            font-size: 14px;
        }
        
        /* 专辑列表样式 */
        .album-list {
            margin-bottom: 24px;
        }
        
        .album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 24px;
            padding: 12px 0;
        }
        
        .album-item {
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .album-item:hover {
            transform: translateY(-4px);
        }
        
        .album-cover {
            width: 100%;
            aspect-ratio: 1;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 12px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .album-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .album-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .album-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .album-paging {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 16px;
            margin-top: 24px;
            padding: 16px 0;
        }
        
        .album-paging button {
            background-color: #1890ff;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .album-paging button:hover {
            background-color: #40a9ff;
        }
        
        .album-paging button:disabled {
            background-color: #d9d9d9;
            cursor: not-allowed;
        }
        
        .album-paging span {
            font-size: 14px;
            color: #666;
        }
        
        /* MV列表样式 */
        .mv-list {
            margin-bottom: 24px;
        }
        
        .mv-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 24px;
            padding: 12px 0;
        }
        
        .mv-item {
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .mv-item:hover {
            transform: translateY(-4px);
        }
        
        .mv-cover {
            width: 100%;
            aspect-ratio: 16/9;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 12px;
            position: relative;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .mv-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .mv-play-icon {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 48px;
            height: 48px;
            background-color: rgba(0, 0, 0, 0.6);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 24px;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .mv-item:hover .mv-play-icon {
            opacity: 1;
        }
        
        .mv-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .mv-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .mv-play-count {
            font-size: 12px;
            color: #999;
            margin-top: 4px;
        }
        
        .mv-paging {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 16px;
            margin-top: 24px;
            padding: 16px 0;
        }
        
        .mv-paging button {
            background-color: #1890ff;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .mv-paging button:hover {
            background-color: #40a9ff;
        }
        
        .mv-paging button:disabled {
            background-color: #d9d9d9;
            cursor: not-allowed;
        }
        
        .mv-paging span {
            font-size: 14px;
            color: #666;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .artist-detail-page {
                flex-direction: column;
            }
            
            .artist-sidebar {
                width: 100%;
                order: -1;
            }
            
            .similar-artists-section {
                position: static;
                max-height: none;
            }
            
            .similar-artists-list {
                max-height: 300px;
            }
            
            .artist-info-section {
                flex-direction: column;
                align-items: center;
                text-align: center;
            }
            
            .artist-avatar-large {
                margin-right: 0;
                margin-bottom: 24px;
            }
            
            .artist-buttons {
                justify-content: center;
            }
            
            .song-header-album {
                display: none;
            }
            
            .song-album {
                display: none;
            }
            
            .song-item {
                padding: 12px 16px;
            }
            
            .song-index {
                width: 40px;
            }
            
            .song-cover {
                width: 36px;
                height: 36px;
            }
            
            .song-name {
                font-size: 13px;
            }
            
            .song-artist {
                font-size: 11px;
            }
            
            .song-play-btn {
                width: 28px;
                height: 28px;
                font-size: 14px;
            }
            
            .song-duration {
                width: 60px;
                font-size: 12px;
            }
            
            .album-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
                gap: 16px;
            }
            
            .mv-grid {
                grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
                gap: 16px;
            }
        }
        
        /* 播放控制栏样式 */
        .player-bar {
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            background: white;
            border-top: 1px solid #f0f0f0;
            padding: 12px 20px;
            display: flex;
            align-items: center;
            gap: 20px;
            z-index: 1000;
            box-shadow: 0 -2px 10px rgba(0,0,0,0.05);
        }
        
        .player-info {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 200px;
        }
        
        .player-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            overflow: hidden;
            background: #f0f0f0;
        }
        
        .player-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .player-song {
            flex: 1;
        }
        
        .player-song-title {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
        }
        
        .player-song-artist {
            font-size: 12px;
            color: #999;
        }
        
        .player-controls {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
        }
        
        .player-main-controls {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .player-btn {
            background: none;
            border: none;
            font-size: 16px;
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .player-btn:hover {
            color: #1890ff;
        }
        
        .player-btn.play {
            font-size: 20px;
        }
        
        .player-progress {
            flex: 2;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .player-progress-bar {
            flex: 1;
            height: 4px;
            background: #f0f0f0;
            border-radius: 2px;
            position: relative;
            cursor: pointer;
        }
        
        .player-progress-fill {
            height: 100%;
            background: #1890ff;
            border-radius: 2px;
        }
        
        .player-time {
            font-size: 12px;
            color: #999;
            min-width: 45px;
        }
        
        .player-volume {
            display: flex;
            align-items: center;
            gap: 8px;
            min-width: 100px;
        }
        
        .volume-bar {
            width: 80px;
            height: 4px;
            background: #f0f0f0;
            border-radius: 2px;
            position: relative;
            cursor: pointer;
        }
        
        .volume-fill {
            height: 100%;
            background: #1890ff;
            border-radius: 2px;
        }
        
        /* 响应式播放控制栏 */
        @media (max-width: 768px) {
            .player-bar {
                padding: 8px 12px;
                gap: 12px;
            }
            
            .player-info {
                min-width: 120px;
                gap: 8px;
            }
            
            .player-cover {
                width: 36px;
                height: 36px;
            }
            
            .player-song-title {
                font-size: 12px;
            }
            
            .player-song-artist {
                font-size: 11px;
            }
            
            .player-controls {
                gap: 12px;
            }
            
            .player-main-controls {
                gap: 12px;
            }
            
            .player-progress {
                display: none;
            }
            
            .player-volume {
                min-width: 60px;
            }
            
            .volume-bar {
                width: 60px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- 主内容区域 -->
        <div class="main-content">
            <!-- 顶部栏 -->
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
            
            <!-- 内容区域 -->
            <div class="content-area">
                <!-- 歌手详情页面 -->
                <div class="artist-detail-page">
                    <!-- 左侧主内容 -->
                    <div class="artist-main-content">
                        <!-- 歌手信息区域 -->
                        <div class="artist-info-section" id="artist-info">
                            <div class="loading">加载中...</div>
                        </div>
                        
                        <!-- 歌手简介区域 -->
                        <div class="artist-bio-section" id="artist-bio-section">
                            <h3 class="section-title">歌手简介</h3>
                            <div class="artist-description" id="artist-description" style="max-height: 400px; overflow-y: auto;">
                                <div class="loading">加载中...</div>
                            </div>
                            <div class="artist-description-toggle">
                                <button onclick="toggleDescription()" id="desc-toggle-btn">展开全部</button>
                            </div>
                        </div>
                        
                        <!-- 歌曲标签页 -->
                        <div class="song-tabs">
                            <button class="tab-btn active" data-tab="hot">热门50首</button>
                            <button class="tab-btn" data-tab="all">全部歌曲</button>
                            <button class="tab-btn" data-tab="album">专辑</button>
                            <button class="tab-btn" data-tab="mv">MV</button>
                        </div>
                        
                        <!-- 歌曲列表 -->
                        <div class="song-list" id="song-list">
                            <div class="loading">加载中...</div>
                        </div>
                        
                        <!-- 专辑列表 -->
                        <div class="album-list" id="album-list" style="display: none;">
                            <div class="loading">加载中...</div>
                        </div>
                        
                        <!-- MV列表 -->
                        <div class="mv-list" id="mv-list" style="display: none;">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                    
                    <!-- 右侧相似歌手 -->
                    <div class="artist-sidebar">
                        <div class="similar-artists-section" id="similar-artists-section">
                            <h3 class="section-title">相似歌手</h3>
                            <div class="similar-artists-list" id="similar-artists-list">
                                <div class="loading">加载中...</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    
    <script>
    //<![CDATA[
        // 全局变量
        let artistId = null;
        let currentTab = 'hot';
        let isFollowing = false;
        let currentPage = 1;
        let albumPage = 1;
        let mvPage = 1;
        let limit = 200;
        let albumLimit = 20;
        let mvLimit = 12;
        let songs = [];
        let albums = [];
        let mvs = [];
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            // 获取歌手ID
            const urlParams = new URLSearchParams(window.location.search);
            artistId = urlParams.get('id');
            
            if (artistId) {
                // 加载歌手信息
                loadArtistInfo();
                
                // 加载歌曲列表
                loadSongs();
                
                // 加载相似歌手
                loadSimilarArtists();
                
                // 检查歌手关注状态
                checkArtistFollowStatus();
            } else {
                window.location.href = 'artist.jsp';
            }
            
            // 绑定标签页切换事件
            bindTabEvents();
            
            // 绑定搜索事件
            bindSearchEvents();
            
            // 初始化播放器
            initPlayer();
        });
        
        // 为歌曲补充详情信息（主要是图片URL）
        async function enrichSongsWithDetails(songsData) {
            const songIds = songsData.map(song => song.id);
            const batchSize = 50;
            
            for (let i = 0; i < songIds.length; i += batchSize) {
                const batchIds = songIds.slice(i, i + batchSize);
                try {
                    const response = await fetch('http://localhost:3000/song/detail?ids=' + batchIds.join(','));
                    const data = await response.json();
                    
                    if (data.songs && data.songs.length > 0) {
                        data.songs.forEach(detail => {
                            const song = songsData.find(s => s.id === detail.id);
                            if (song && detail.al && detail.al.picUrl) {
                                if (!song.al) {
                                    song.al = {};
                                }
                                song.al.picUrl = detail.al.picUrl;
                            }
                        });
                    }
                } catch (error) {
                    console.error('获取歌曲详情失败:', error);
                }
            }
        }
        
        // 加载歌手信息
        async function loadArtistInfo() {
            const artistInfo = document.getElementById('artist-info');
            artistInfo.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                // 同时获取歌手详情、基本信息、描述和热门歌曲（用于获取播放量）
                const [detailResponse, basicResponse, descResponse, hotSongsResponse] = await Promise.all([
                    fetch('http://localhost:3000/artist/detail?id=' + artistId),
                    fetch('http://localhost:3000/artists?id=' + artistId),
                    fetch('http://localhost:3000/artist/desc?id=' + artistId),
                    fetch('http://localhost:3000/artist/top/song?id=' + artistId)
                ]);
                
                const detailData = await detailResponse.json();
                const basicData = await basicResponse.json();
                const descData = await descResponse.json();
                const hotSongsData = await hotSongsResponse.json();
                
                console.log('歌手详情接口返回:', detailData);
                console.log('歌手基本信息接口返回:', basicData);
                console.log('歌手描述接口返回:', descData);
                console.log('热门歌曲接口返回:', hotSongsData);
                
                let artist = null;
                let playCount = 0;
                
                // 从热门歌曲接口获取歌单ID，然后获取歌单播放量
                if (hotSongsData.code === 200 && hotSongsData.playlist) {
                    const playlistId = hotSongsData.playlist.id;
                    console.log('热门歌单ID:', playlistId);
                    
                    try {
                        const playlistResponse = await fetch('http://localhost:3000/playlist/detail?id=' + playlistId);
                        const playlistData = await playlistResponse.json();
                        console.log('歌单详情接口返回:', playlistData);
                        
                        if (playlistData.code === 200 && playlistData.playlist) {
                            playCount = playlistData.playlist.playCount || 0;
                        }
                    } catch (error) {
                        console.error('获取歌单播放量失败:', error);
                    }
                }
                
                // 优先使用 basicData 的 artist 数据
                if (basicData.code === 200 && basicData.artist) {
                    artist = { ...basicData.artist };
                    console.log('使用 basicData 的 artist 数据');
                } else if (detailData.code === 200 && detailData.artist) {
                    artist = { ...detailData.artist };
                    console.log('使用 detailData 的 artist 数据');
                }
                
                if (artist) {
                    // 如果 basicData 也有数据，补充字段
                    if (basicData.code === 200 && basicData.artist) {
                        artist.picUrl = basicData.artist.picUrl || artist.picUrl;
                        artist.albumSize = basicData.artist.albumSize || artist.albumSize || 0;
                        artist.musicSize = basicData.artist.musicSize || artist.musicSize || 0;
                        artist.playCount = playCount;
                        artist.alias = basicData.artist.alias || artist.alias || [];
                        artist.trans = basicData.artist.trans || artist.trans || '';
                        artist.briefDesc = basicData.artist.briefDesc || artist.briefDesc || '';
                    }
                    
                    // 添加歌手描述
                    if (descData.code === 200 && descData.introduction) {
                        artist.description = descData.introduction;
                    }
                    
                    console.log('最终 artist 数据:', artist);
                    renderArtistInfo(artist);
                } else {
                    console.error('无法获取歌手数据 - detailData:', detailData, 'basicData:', basicData);
                    artistInfo.innerHTML = '<div class="no-results">无法加载歌手信息</div>';
                }
            } catch (error) {
                console.error('加载歌手信息失败:', error);
                artistInfo.innerHTML = '<div class="no-results">网络错误，请稍后重试</div>';
            }
        }
        
        // 渲染歌手信息
        function renderArtistInfo(artist) {
            artistData = artist;
            const artistInfo = document.getElementById('artist-info');
            
            console.log('歌手完整数据:', JSON.stringify(artist, null, 2));
            
            // 处理歌手头像
            let avatarUrl = artist.picUrl || artist.coverImgUrl;
            if (avatarUrl && avatarUrl.startsWith('http://')) {
                avatarUrl = avatarUrl.replace('http://', 'https://');
            }
            if (!avatarUrl) {
                avatarUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20avatar%2C%20high%20quality&image_size=square';
            }
            
            artistInfo.innerHTML = '<div class="artist-avatar-large">' +
                                  '<img src="' + avatarUrl + '" alt="' + artist.name + '">' +
                                  '</div>' +
                                  '<div class="artist-info-content">' +
                                  '<h1 class="artist-name-large">' + artist.name + '</h1>' +
                                  '<div class="artist-meta">' +
                                  '<div class="artist-meta-item">' + artist.musicSize + '首歌曲</div>' +
                                  '<div class="artist-meta-item">' + artist.albumSize + '张专辑</div>' +
                                  '<div class="artist-meta-item">' + formatPlayCount(artist.playCount) + '次播放</div>' +
                                  '</div>' +
                                  '<div class="artist-buttons">' +
                                  '<button class="follow-btn" onclick="toggleFollow()">关注</button>' +
                                  '<button class="play-all-btn" onclick="playAllSongs()">' +
                                  '<span>▶</span>' +
                                  '<span>播放全部</span>' +
                                  '</button>' +
                                  '</div>' +
                                  '</div>';
            
            // 渲染歌手描述
            const artistDescription = document.getElementById('artist-description');
            if (artist.description && artist.description.length > 0) {
                let descContent = '';
                artist.description.forEach(function(desc) {
                    if (desc.ti) {
                        descContent += '<h4>' + desc.ti + '</h4>';
                    }
                    if (desc.txt) {
                        descContent += '<p>' + desc.txt + '</p>';
                    }
                });
                artistDescription.innerHTML = descContent;
            } else {
                artistDescription.innerHTML = '<div class="no-results">暂无简介</div>';
            }
        }
        
        // 切换歌手简介展开/收起
        function toggleDescription() {
            const descElement = document.getElementById('artist-description');
            const toggleBtn = document.getElementById('desc-toggle-btn');
            
            if (descElement.style.maxHeight === 'none') {
                descElement.style.maxHeight = '400px';
                descElement.style.overflowY = 'auto';
                toggleBtn.textContent = '展开全部';
            } else {
                descElement.style.maxHeight = 'none';
                descElement.style.overflowY = 'visible';
                toggleBtn.textContent = '收起';
            }
        }
        
        // 加载歌曲列表
        async function loadSongs() {
            const songList = document.getElementById('song-list');
            songList.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                let url;
                
                if (currentTab === 'hot') {
                    // 加载热门50首歌曲
                    url = 'http://localhost:3000/artist/top/song?id=' + artistId;
                } else {
                    // 加载全部歌曲
                    const offset = (currentPage - 1) * limit;
                    url = 'http://localhost:3000/artist/songs?id=' + artistId + '&limit=' + limit + '&offset=' + offset;
                }
                
                const response = await fetch(url);
                const data = await response.json();
                
                console.log('歌曲列表接口返回:', currentTab === 'hot' ? '热门50首' : '全部歌曲', JSON.stringify(data, null, 2));
                
                if (data.code === 200) {
                    let songsData;
                    
                    if (currentTab === 'hot') {
                        songsData = data.songs || [];
                    } else {
                        songsData = data.songs || [];
                    }
                    
                    console.log('歌曲数据:', JSON.stringify(songsData[0], null, 2));
                    
                    // 如果是全部歌曲，需要为每首歌曲获取详情来获取图片URL
                    if (currentTab !== 'hot') {
                        await enrichSongsWithDetails(songsData);
                    }
                    
                    songs = songsData;
                    renderSongs(songsData);
                } else {
                    songList.innerHTML = '<div class="no-results">无法加载歌曲列表</div>';
                }
            } catch (error) {
                console.error('加载歌曲列表失败:', error);
                songList.innerHTML = '<div class="no-results">网络错误，请稍后重试</div>';
            }
        }
        
        // 渲染歌曲列表
        function renderSongs(songsData) {
            const songList = document.getElementById('song-list');
            
            if (songsData.length === 0) {
                songList.innerHTML = '<div class="no-results">没有找到相关歌曲</div>';
                return;
            }
            
            const songElements = songsData.map(function(song, index) {
                // 处理歌曲封面
                let coverUrl = '';
                
                if (song.al) {
                    // 优先使用 picUrl（热门50首有这个字段）
                    if (song.al.picUrl) {
                        coverUrl = song.al.picUrl;
                    } 
                    // 全部歌曲没有 picUrl，需要使用默认封面或从其他地方获取
                    // 由于 pic_str 和 pic 需要加密字符串才能构建完整URL
                    // 这里使用默认封面
                    else {
                        coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=' + encodeURIComponent(song.name + ' album cover') + '&image_size=square';
                    }
                }
                
                // 清理URL中的反引号和多余空格
                if (coverUrl) {
                    coverUrl = coverUrl.replace(/`/g, '').trim();
                    console.log('歌曲 ' + song.name + ' 的封面URL:', coverUrl);
                }
                
                if (coverUrl && coverUrl.startsWith('http://')) {
                    coverUrl = coverUrl.replace('http://', 'https://');
                }
                
                if (!coverUrl) {
                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20song%20cover%2C%20high%20quality&image_size=square';
                }
                
                // 处理歌手名称
                const artists = song.ar ? song.ar.map(function(ar) { return ar.name; }).join('/') : '未知歌手';
                
                // 处理VIP标识
                let vipBadge = '';
                if (song.fee === 1 || song.fee === 4) {
                    vipBadge = '<span class="song-vip-badge">VIP</span>';
                }
                
                // 处理音质标识
                let qualityBadge = '';
                if (song.hr) {
                    qualityBadge = '<span class="song-quality-badge hires">Hi-Res</span>';
                } else if (song.sq) {
                    qualityBadge = '<span class="song-quality-badge sq">SQ</span>';
                } else if (song.h) {
                    qualityBadge = '<span class="song-quality-badge hq">HQ</span>';
                }
                
                // 处理MV按钮
                let mvBtn = '';
                if (song.mv) {
                    mvBtn = '<button class="song-mv-btn" onclick="event.stopPropagation(); openMVDetail(' + song.mv + ')" title="观看MV">MV</button>';
                }
                
                // 处理专辑点击
                let albumHtml = '<div class="song-album" onclick="event.stopPropagation(); openAlbumDetail(' + (song.al ? song.al.id : 0) + ')">' + (song.al ? song.al.name : '未知专辑') + '</div>';
                
                return '<div class="song-item" onclick="openSongDetail(' + song.id + ')">' +
                       '<div class="song-index">' + (index + 1) + '</div>' +
                       '<div class="song-title">' +
                       '<button class="song-play-btn" onclick="event.stopPropagation(); playSong(' + song.id + ', \'' + escapeHtml(song.name) + '\', \'' + escapeHtml(artists) + '\', \'' + coverUrl + '\')">▶</button>' +
                       '<div class="song-cover">' +
                       '<img src="' + coverUrl + '" alt="' + escapeHtml(song.name) + '">' +
                       '</div>' +
                       '<div class="song-info">' +
                       '<div class="song-name">' + song.name + vipBadge + qualityBadge + mvBtn + '</div>' +
                       '<div class="song-artist">' + artists + '</div>' +
                       '</div>' +
                       '</div>' +
                       albumHtml +
                       '<div class="song-duration">' + formatDuration(song.dt || song.duration) + '</div>' +
                       '</div>';
            });
            
            songList.innerHTML = '<div class="song-header">' +
                                '<div class="song-header-index">#</div>' +
                                '<div class="song-header-title">歌曲</div>' +
                                '<div class="song-header-album">专辑</div>' +
                                '<div class="song-header-duration">时长</div>' +
                                '</div>' +
                                songElements.join('');
        }
        
        // 打开歌曲详情
        function openSongDetail(songId) {
            window.location.href = 'song-detail.jsp?id=' + songId;
        }
        
        // 加载专辑列表
        async function loadAlbums() {
            const albumList = document.getElementById('album-list');
            albumList.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                const offset = (albumPage - 1) * albumLimit;
                const response = await fetch('http://localhost:3000/artist/album?id=' + artistId + '&limit=' + albumLimit + '&offset=' + offset);
                const data = await response.json();
                
                console.log('专辑列表接口返回:', data);
                
                if (data.code === 200) {
                    const albumsData = data.hotAlbums || data.albums || [];
                    const total = data.total || 0;
                    albums = albumsData;
                    renderAlbums(albumsData, total);
                } else {
                    albumList.innerHTML = '<div class="no-results">无法加载专辑列表</div>';
                }
            } catch (error) {
                console.error('加载专辑列表失败:', error);
                albumList.innerHTML = '<div class="no-results">网络错误，请稍后重试</div>';
            }
        }
        
        // 渲染专辑列表
        function renderAlbums(albumsData, total) {
            const albumList = document.getElementById('album-list');
            
            if (albumsData.length === 0) {
                albumList.innerHTML = '<div class="no-results">没有找到相关专辑</div>';
                return;
            }
            
            const albumElements = albumsData.map(function(album) {
                // 处理专辑封面
                let coverUrl = album.picUrl || album.blurPicUrl;
                if (coverUrl && coverUrl.startsWith('http://')) {
                    coverUrl = coverUrl.replace('http://', 'https://');
                }
                if (!coverUrl) {
                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                }
                
                // 处理发布时间
                let publishTime = '';
                if (album.publishTime) {
                    const date = new Date(album.publishTime);
                    publishTime = date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0') + '-' + String(date.getDate()).padStart(2, '0');
                }
                
                return '<div class="album-item" onclick="openAlbumDetail(' + album.id + ')">' +
                       '<div class="album-cover">' +
                       '<img src="' + coverUrl + '" alt="' + escapeHtml(album.name) + '">' +
                       '</div>' +
                       '<div class="album-name">' + album.name + '</div>' +
                       '<div class="album-artist">' + publishTime + ' · ' + (album.size || 0) + '首</div>' +
                       '</div>';
            });
            
            // 计算总页数
            const totalPages = Math.ceil(total / albumLimit);
            
            // 生成分页按钮
            let pagingHtml = '';
            if (totalPages > 1) {
                pagingHtml = '<div class="album-paging">' +
                            '<button onclick="changeAlbumPage(' + (albumPage - 1) + ')" ' + (albumPage === 1 ? 'disabled' : '') + '>上一页</button>' +
                            '<span>第 ' + albumPage + ' / ' + totalPages + ' 页</span>' +
                            '<button onclick="changeAlbumPage(' + (albumPage + 1) + ')" ' + (albumPage === totalPages ? 'disabled' : '') + '>下一页</button>' +
                            '</div>';
            }
            
            albumList.innerHTML = '<div class="album-grid">' + albumElements.join('') + '</div>' + pagingHtml;
        }
        
        // 切换专辑页码
        function changeAlbumPage(page) {
            if (page < 1) return;
            albumPage = page;
            loadAlbums();
        }
        
        // 打开专辑详情
        function openAlbumDetail(albumId) {
            window.location.href = 'album-detail.jsp?id=' + albumId;
        }
        
        // 加载MV列表
        async function loadMVs() {
            const mvList = document.getElementById('mv-list');
            mvList.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                const offset = (mvPage - 1) * mvLimit;
                const response = await fetch('http://localhost:3000/artist/mv?id=' + artistId + '&limit=' + mvLimit + '&offset=' + offset);
                const data = await response.json();
                
                console.log('MV列表接口返回:', data);
                
                if (data.code === 200) {
                    const mvsData = data.mvs || [];
                    const total = data.total || 0;
                    mvs = mvsData;
                    renderMVs(mvsData, total);
                } else {
                    mvList.innerHTML = '<div class="no-results">无法加载MV列表</div>';
                }
            } catch (error) {
                console.error('加载MV列表失败:', error);
                mvList.innerHTML = '<div class="no-results">网络错误，请稍后重试</div>';
            }
        }
        
        // 渲染MV列表
        function renderMVs(mvsData, total) {
            const mvList = document.getElementById('mv-list');
            
            if (mvsData.length === 0) {
                mvList.innerHTML = '<div class="no-results">没有找到相关MV</div>';
                return;
            }
            
            const mvElements = mvsData.map(function(mv) {
                // 处理MV封面
                let coverUrl = mv.cover || mv.imgurl || mv.picUrl;
                if (coverUrl && coverUrl.startsWith('http://')) {
                    coverUrl = coverUrl.replace('http://', 'https://');
                }
                if (!coverUrl) {
                    coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=square';
                }
                
                // 处理播放时间
                let duration = '';
                if (mv.duration) {
                    const minutes = Math.floor(mv.duration / 60000);
                    const seconds = Math.floor((mv.duration % 60000) / 1000);
                    duration = String(minutes).padStart(2, '0') + ':' + String(seconds).padStart(2, '0');
                }
                
                return '<div class="mv-item" onclick="openMVDetail(' + mv.id + ')">' +
                       '<div class="mv-cover">' +
                       '<img src="' + coverUrl + '" alt="' + escapeHtml(mv.name) + '">' +
                       '<div class="mv-play-icon">▶</div>' +
                       '</div>' +
                       '<div class="mv-name">' + mv.name + '</div>' +
                       '<div class="mv-artist">' + mv.artistName + '</div>' +
                       '<div class="mv-play-count">' + formatPlayCount(mv.playCount) + '次播放 · ' + duration + '</div>' +
                       '</div>';
            });
            
            // 计算总页数
            const totalPages = Math.ceil(total / mvLimit);
            
            // 生成分页按钮
            let pagingHtml = '';
            if (totalPages > 1) {
                pagingHtml = '<div class="mv-paging">' +
                            '<button onclick="changeMVPage(' + (mvPage - 1) + ')" ' + (mvPage === 1 ? 'disabled' : '') + '>上一页</button>' +
                            '<span>第 ' + mvPage + ' / ' + totalPages + ' 页</span>' +
                            '<button onclick="changeMVPage(' + (mvPage + 1) + ')" ' + (mvPage === totalPages ? 'disabled' : '') + '>下一页</button>' +
                            '</div>';
            }
            
            mvList.innerHTML = '<div class="mv-grid">' + mvElements.join('') + '</div>' + pagingHtml;
        }
        
        // 切换MV页码
        function changeMVPage(page) {
            if (page < 1) return;
            mvPage = page;
            loadMVs();
        }
        
        // 打开MV详情
        function openMVDetail(mvId) {
            window.location.href = 'mv-detail.jsp?id=' + mvId;
        }
        
        // 加载相似歌手
        async function loadSimilarArtists() {
            const similarArtistsList = document.getElementById('similar-artists-list');
            similarArtistsList.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                const response = await fetch('http://localhost:3000/simi/artist?id=' + artistId);
                const data = await response.json();
                
                console.log('相似歌手接口返回:', data);
                
                if (data.code === 200) {
                    const artistsData = data.artists || [];
                    renderSimilarArtists(artistsData);
                } else {
                    similarArtistsList.innerHTML = '<div class="no-results">无法加载相似歌手</div>';
                }
            } catch (error) {
                console.error('加载相似歌手失败:', error);
                similarArtistsList.innerHTML = '<div class="no-results">网络错误，请稍后重试</div>';
            }
        }
        
        // 渲染相似歌手
        function renderSimilarArtists(artistsData) {
            const similarArtistsList = document.getElementById('similar-artists-list');
            
            if (artistsData.length === 0) {
                similarArtistsList.innerHTML = '<div class="no-results">暂无相似歌手</div>';
                return;
            }
            
            const artistElements = artistsData.map(function(artist) {
                // 处理歌手头像
                let avatarUrl = artist.picUrl || artist.img1v1Url;
                if (avatarUrl && avatarUrl.startsWith('http://')) {
                    avatarUrl = avatarUrl.replace('http://', 'https://');
                }
                if (!avatarUrl) {
                    avatarUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20avatar%2C%20high%20quality&image_size=square';
                }
                
                return '<div class="similar-artist-item" onclick="openArtistDetail(' + artist.id + ')">' +
                       '<div class="similar-artist-cover">' +
                       '<img src="' + avatarUrl + '" alt="' + escapeHtml(artist.name) + '">' +
                       '</div>' +
                       '<div class="similar-artist-name">' + artist.name + '</div>' +
                       '</div>';
            });
            
            similarArtistsList.innerHTML = artistElements.join('');
        }
        
        // 打开歌手详情
        function openArtistDetail(artistId) {
            window.location.href = 'artist-detail.jsp?id=' + artistId;
        }
        
        // 绑定标签页切换事件
        function bindTabEvents() {
            const tabBtns = document.querySelectorAll('.tab-btn');
            
            tabBtns.forEach(function(btn) {
                btn.addEventListener('click', function() {
                    // 移除其他标签页的active类
                    tabBtns.forEach(function(b) {
                        b.classList.remove('active');
                    });
                    // 添加当前标签页的active类
                    this.classList.add('active');
                    // 更新当前标签页
                    currentTab = this.dataset.tab;
                    
                    // 根据标签页显示/隐藏对应内容
                    const songList = document.getElementById('song-list');
                    const albumList = document.getElementById('album-list');
                    const mvList = document.getElementById('mv-list');
                    
                    if (currentTab === 'album') {
                        songList.style.display = 'none';
                        albumList.style.display = 'block';
                        mvList.style.display = 'none';
                        albumPage = 1;
                        loadAlbums();
                    } else if (currentTab === 'mv') {
                        songList.style.display = 'none';
                        albumList.style.display = 'none';
                        mvList.style.display = 'block';
                        mvPage = 1;
                        loadMVs();
                    } else {
                        songList.style.display = 'block';
                        albumList.style.display = 'none';
                        mvList.style.display = 'none';
                        // 重置页码
                        currentPage = 1;
                        // 重新加载歌曲列表
                        loadSongs();
                    }
                });
            });
        }
        
        // 绑定搜索事件
        function bindSearchEvents() {
            const searchInput = document.querySelector('.search-input');
            const searchBtn = document.querySelector('.search-btn');
            
            // 检查搜索元素是否存在（歌手详情页面可能没有搜索框）
            if (!searchInput || !searchBtn) {
                console.log('搜索元素不存在，跳过搜索事件绑定');
                return;
            }
            
            function handleSearch() {
                const keyword = searchInput.value.trim();
                if (keyword) {
                    window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent(keyword) + '&type=1';
                }
            }
            
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    handleSearch();
                }
            });
            
            searchBtn.addEventListener('click', handleSearch);
        }
        
        // 检查歌手关注状态
        async function checkArtistFollowStatus() {
            try {
                const userData = localStorage.getItem('netease_user_info');
                if (!userData) {
                    return;
                }
                
                const user = JSON.parse(userData);
                const userId = user.userId || user.id || user.uid;
                
                if (!userId) {
                    return;
                }
                
                const response = await fetch('/api/artist/check-collected?userId=' + userId + '&artistId=' + artistId);
                const result = await response.json();
                
                if (result.code === 200 && result.data) {
                    isFollowing = result.data.isCollected;
                    
                    const followBtn = document.querySelector('.follow-btn');
                    if (followBtn) {
                        followBtn.textContent = isFollowing ? '已关注' : '关注';
                        followBtn.classList.toggle('following', isFollowing);
                    }
                }
            } catch (error) {
                console.error('检查歌手关注状态失败:', error);
            }
        }

        let artistData = null;

        async function toggleFollow() {
            const followBtn = document.querySelector('.follow-btn');
            
            const userData = localStorage.getItem('netease_user_info');
            if (!userData) {
                alert('请先登录');
                window.location.href = 'login.jsp';
                return;
            }
            
            const user = JSON.parse(userData);
            const userId = user.userId || user.id || user.uid;
            
            if (!userId) {
                alert('请先登录');
                window.location.href = 'login.jsp';
                return;
            }
            
            try {
                if (isFollowing) {
                    const response = await fetch('/api/artist/uncollect', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            userId: userId,
                            artistId: parseInt(artistId)
                        })
                    });
                    
                    const result = await response.json();
                    
                    if (result.code === 200) {
                        isFollowing = false;
                        followBtn.textContent = '关注';
                        followBtn.classList.remove('following');
                        alert('取消关注成功');
                    } else {
                        alert(result.message || '操作失败');
                    }
                } else {
                    let artistName = '';
                    let avatarUrl = '';
                    let albumSize = 0;
                    let musicSize = 0;
                    let mvSize = 0;
                    
                    if (artistData) {
                        artistName = artistData.name || '';
                        avatarUrl = artistData.picUrl || artistData.avatarUrl || artistData.cover || '';
                        albumSize = artistData.albumSize || 0;
                        musicSize = artistData.musicSize || 0;
                        mvSize = artistData.mvSize || 0;
                    }
                    
                    const response = await fetch('/api/artist/collect', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            userId: userId,
                            artistId: parseInt(artistId),
                            artistName: artistName,
                            avatarUrl: avatarUrl,
                            albumSize: albumSize,
                            musicSize: musicSize,
                            mvSize: mvSize
                        })
                    });
                    
                    const result = await response.json();
                    
                    if (result.code === 200) {
                        isFollowing = true;
                        followBtn.textContent = '已关注';
                        followBtn.classList.add('following');
                        alert('关注成功');
                    } else {
                        alert(result.message || '操作失败');
                    }
                }
            } catch (error) {
                console.error('关注歌手失败:', error);
                alert('网络错误，请稍后重试');
            }
        }
        
        // 播放全部歌曲
        function playAllSongs() {
            if (songs.length > 0) {
                const song = songs[0];
                const songObj = {
                    id: song.id,
                    name: song.name,
                    ar: song.ar,
                    al: song.al,
                    picUrl: song.al ? song.al.picUrl : ''
                };
                playSongInPlayer(songObj);
            }
        }
        
        // 播放歌曲
        async function playSong(songId, songName, artistName, coverUrl) {
            const songObj = {
                id: songId,
                name: songName,
                artists: artistName,
                picUrl: coverUrl
            };
            playSongInPlayer(songObj);
        }
        
        // 格式化播放次数
        function formatPlayCount(count) {
            if (!count || count === 0) {
                return '0';
            }
            if (count >= 100000000) {
                return (count / 100000000).toFixed(1) + '亿';
            } else if (count >= 10000) {
                return (count / 10000).toFixed(1) + '万';
            }
            return count;
        }
        
        // 格式化时间
        function formatTime(seconds) {
            if (isNaN(seconds)) return '00:00';
            const mins = Math.floor(seconds / 60);
            const secs = Math.floor(seconds % 60);
            return mins + ':' + secs.toString().padStart(2, '0');
        }
        
        // 格式化歌曲时长
        function formatDuration(ms) {
            if (!ms) return '00:00';
            const seconds = Math.floor(ms / 1000);
            return formatTime(seconds);
        }
        
        // 转义HTML
        function escapeHtml(text) {
            return text.replace(/["&'<>]/g, function (match) {
                const map = {"":"&quot;", "&":"&amp;", "'":"&#39;", "<":"&lt;", ">":"&gt;"};
                return map[match];
            });
        }
    //]]>
    </script>
            </div>
        </div>
    </div>
</body>
</html>