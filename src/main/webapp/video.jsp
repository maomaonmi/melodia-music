<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="referrer" content="no-referrer">
    <title>视频 - Vibe Music</title>
    
    <!-- 定义全局变量 -->
    <script>
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <style type="text/css">
        .video-page-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
            padding-bottom: 120px;
        }
        
        .video-header {
            margin-bottom: 24px;
        }
        
        .video-header h1 {
            font-size: 28px;
            font-weight: 600;
            color: #333;
            margin: 0 0 8px 0;
        }
        
        .video-header p {
            color: #666;
            font-size: 14px;
            margin: 0;
        }
        
        .video-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid #eee;
            overflow-x: auto;
        }
        
        .video-tab {
            padding: 8px 20px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
            background: #f5f5f5;
            color: #666;
            border: none;
            white-space: nowrap;
        }
        
        .video-tab:hover {
            background: #eee;
        }
        
        .video-tab.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .source-tabs {
            display: flex;
            gap: 4px;
            margin-bottom: 16px;
            background: #f0f0f0;
            padding: 4px;
            border-radius: 24px;
            width: fit-content;
        }
        
        .source-tab {
            padding: 8px 20px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
            background: transparent;
            color: #666;
            border: none;
            white-space: nowrap;
        }
        
        .source-tab:hover {
            background: rgba(255,255,255,0.5);
        }
        
        .source-tab.active {
            background: white;
            color: #667eea;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        
        .video-source-badge {
            position: absolute;
            top: 8px;
            left: 8px;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 500;
            z-index: 2;
        }
        
        .bili-badge {
            background: linear-gradient(135deg, #fb7299 0%, #ff9eb5 100%);
            color: white;
        }
        
        .netease-badge {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .video-stats {
            position: absolute;
            bottom: 8px;
            left: 8px;
            display: flex;
            gap: 12px;
            font-size: 12px;
            color: white;
            text-shadow: 0 1px 2px rgba(0,0,0,0.5);
        }
        
        .play-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.3);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .video-card:hover .play-overlay {
            opacity: 1;
        }
        
        .play-overlay i {
            font-size: 48px;
            color: white;
            text-shadow: 0 2px 10px rgba(0,0,0,0.3);
        }
        
        .video-author {
            font-size: 12px;
            color: #999;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        #playerOverlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.9);
            z-index: 10000;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        
        #playerContent {
            width: 100%;
            max-width: 1000px;
            position: relative;
        }
        
        .player-close-btn {
            position: absolute;
            top: -40px;
            right: 0;
            background: none;
            border: none;
            color: white;
            font-size: 32px;
            cursor: pointer;
            z-index: 10001;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            transition: background 0.3s;
        }
        
        .player-close-btn:hover {
            background: rgba(255,255,255,0.1);
        }
        
        .player-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 16px;
            padding: 0 10px;
        }
        
        .player-header h3 {
            color: white;
            font-size: 18px;
            margin: 0;
            flex: 1;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .player-source {
            color: #fb7299;
            font-size: 12px;
            padding: 4px 12px;
            background: rgba(251,114,153,0.2);
            border-radius: 12px;
            margin-left: 12px;
        }
        
        .player-frame-container {
            position: relative;
            width: 100%;
            padding-top: 56.25%;
            background: #000;
            border-radius: 12px;
            overflow: hidden;
        }
        
        .bili-player-frame {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            border: none;
        }
        
        .load-more-btn {
            padding: 12px 32px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 24px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .load-more-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102,126,234,0.4);
        }
        
        .category-section {
            margin-bottom: 24px;
        }
        
        .category-title {
            font-size: 16px;
            font-weight: 500;
            color: #333;
            margin-bottom: 12px;
        }
        
        .category-list {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            max-height: 120px;
            overflow-y: auto;
            padding-right: 8px;
        }
        
        .category-list::-webkit-scrollbar {
            width: 4px;
        }
        
        .category-list::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 4px;
        }
        
        .category-list::-webkit-scrollbar-thumb {
            background: #ccc;
            border-radius: 4px;
        }
        
        .category-list::-webkit-scrollbar-thumb:hover {
            background: #aaa;
        }
        
        .category-item {
            padding: 6px 16px;
            border-radius: 16px;
            cursor: pointer;
            font-size: 13px;
            transition: all 0.3s ease;
            background: #fff;
            color: #666;
            border: 1px solid #e0e0e0;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .category-item .cat-icon {
            font-size: 14px;
        }
        
        .category-item:hover {
            border-color: #667eea;
            color: #667eea;
        }
        
        .category-item.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .video-card {
            background: #fff;
            border-radius: 12px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        
        .video-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.12);
        }
        
        .video-cover {
            position: relative;
            width: 100%;
            aspect-ratio: 16 / 9;
            overflow: hidden;
        }
        
        .video-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .video-card:hover .video-cover img {
            transform: scale(1.05);
        }
        
        .video-play-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.3);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .video-card:hover .video-play-overlay {
            opacity: 1;
        }
        
        .video-play-btn {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: rgba(255,255,255,0.9);
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            color: #667eea;
            transition: transform 0.3s ease;
        }
        
        .video-play-btn:hover {
            transform: scale(1.1);
        }
        
        .video-duration {
            position: absolute;
            bottom: 8px;
            right: 8px;
            background: rgba(0,0,0,0.7);
            color: white;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 12px;
        }
        
        .video-play-count {
            position: absolute;
            top: 8px;
            right: 8px;
            background: rgba(0,0,0,0.6);
            color: white;
            padding: 2px 8px;
            border-radius: 10px;
            font-size: 12px;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .video-info {
            padding: 12px;
        }
        
        .video-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            line-height: 1.4;
        }
        
        .video-creator {
            font-size: 12px;
            color: #999;
        }
        
        .loading {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .loading-spinner {
            width: 40px;
            height: 40px;
            border: 3px solid #f3f3f3;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 16px;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .no-results {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .no-results h3 {
            font-size: 18px;
            margin-bottom: 8px;
            color: #333;
        }
        
        .no-results p {
            font-size: 14px;
            margin-bottom: 16px;
        }
        
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 32px;
            flex-wrap: wrap;
        }
        
        .pagination-btn {
            padding: 8px 16px;
            border: 1px solid #e0e0e0;
            background: #fff;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .pagination-btn:hover:not(:disabled) {
            border-color: #667eea;
            color: #667eea;
        }
        
        .pagination-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination-info {
            color: #666;
            font-size: 14px;
        }
        
        @media (max-width: 768px) {
            .video-page-container {
                padding: 16px;
            }
            
            .video-grid {
                grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
                gap: 12px;
            }
            
            .video-tabs {
                gap: 6px;
            }
            
            .video-tab {
                padding: 6px 14px;
                font-size: 13px;
            }
        }
    </style>
</head>
<body>
    <div class="video-page-container main-content">
        <div class="video-header">
            <h1>视频</h1>
            <p>发现精彩音乐视频内容</p>
        </div>
        
        <div class="source-tabs">
            <button class="source-tab active" onclick="switchSource('netease', this)">网易云</button>
            <button class="source-tab" onclick="switchSource('bilibili', this)">B站</button>
        </div>
        
        <div class="video-tabs">
            <button class="video-tab active" data-tab="recommend" onclick="switchTab('recommend', this)">推荐视频</button>
            <button class="video-tab" data-tab="all" onclick="switchTab('all', this)">全部视频</button>
        </div>
        
        <div class="category-section">
            <div class="category-title">视频分类</div>
            <div class="category-list" id="categoryList">
                <div class="category-item active" data-id="" onclick="selectCategory('', this)">全部</div>
            </div>
        </div>
        
        <div class="video-grid" id="videoGrid">
            <div class="loading">
                <div class="loading-spinner"></div>
                <p>加载中...</p>
            </div>
        </div>
        
        <div class="pagination" id="pagination"></div>
    </div>
    
    <div id="playerOverlay">
        <div id="playerContent"></div>
    </div>
    
    <script src="static/js/video.js"></script>
</body>
</html>
