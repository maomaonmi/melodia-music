<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>新碟上架 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 页面特定样式 -->
    <style type="text/css">
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'PingFang SC', 'Microsoft YaHei', sans-serif;
            background-color: #f8f9fa;
            color: #333;
            overflow-x: hidden;
        }
        
        .container {
            display: flex;
            min-height: 100vh;
        }
        
        /* 主内容区 */
        .main-content {
            flex: 1;
            margin-left: 0 !important;
            padding-top: 30px !important;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
        
        .content-wrapper {
            max-width: 2020px;
            margin: 45px auto;
            padding: 20px 40px;
            width: 100%;
        }
        
        /* 页面标题 */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .page-title {
            font-size: 24px;
            font-weight: 600;
            color: #333;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        .view-more-link {
            font-size: 14px;
            color: #667eea;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.3s;
            padding: 6px 16px;
            border: 1px solid #667eea;
            border-radius: 20px;
            background: white;
        }
        
        .view-more-link:hover {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        /* 数字专辑榜单 */
        .ranking-section {
            background: linear-gradient(135deg, #000000 20%, rgb(120 120 120 / 50%) 70%);border-radius: 16px;
            padding: 24px;
            margin-bottom: 30px;
            color: white;
        }
        
        /* 榜单和新碟上架容器 */
        .ranking-container {
            display: flex;
            gap: 24px;
            margin-bottom: 30px;
        }
        
        .ranking-section {
            flex: 1;
            /* background: linear-gradient(135deg, #d2d2d2 0%, rgba(0, 0, 0, 0.318) 70%); */
            border-radius: 16px;
            padding: 24px;
            color: white;
        }
        
        /* 新碟上架区域 */
        .newest-section {
            /* flex: 1; */
            background: white;
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }
        
        .newest-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .newest-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        .newest-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }
        
        .newest-card {
            display: flex;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .newest-card:hover {
            background: #f5f5f5;
            transform: translateY(-2px);
        }
        
        .newest-cover {
            width: 60px;
            height: 60px;
            border-radius: 6px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .newest-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .newest-info {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .newest-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .newest-artist {
            font-size: 12px;
            color: #666;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .newest-date {
            font-size: 11px;
            color: #999;
            margin-top: 4px;
        }
        
        /* 曲风-专辑区域 */
        .style-album-section {
            flex: 1;
            background: white;
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .style-album-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .style-album-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        .style-select {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 8px;
            font-size: 14px;
            color: #666;
            background: white;
            cursor: pointer;
            transition: all 0.3s;
            outline: none;
        }
        
        .style-select:hover {
            border-color: #667eea;
        }
        
        .style-select:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.1);
        }
        
        .style-album-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }
        
        .style-album-card {
            display: flex;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .style-album-card:hover {
            background: #f5f5f5;
            transform: translateY(-2px);
        }
        
        .style-album-cover {
            width: 60px;
            height: 60px;
            border-radius: 6px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .style-album-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .style-album-info {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .style-album-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .style-album-artist {
            font-size: 12px;
            color: #666;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .ranking-tabs {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        
        .ranking-tab {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s;
            background: rgba(255, 255, 255, 0.2);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .ranking-tab:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        .ranking-tab.active {
            background: white;
            color: #667eea;
            font-weight: 600;
        }
        
        .ranking-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .ranking-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 12px;
            padding: 16px;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .ranking-card:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-4px);
        }
        
        .ranking-number {
            font-size: 32px;
            font-weight: bold;
            color: rgba(255, 255, 255, 0.3);
            margin-bottom: 8px;
        }
        
        .ranking-card:nth-child(1) .ranking-number {
            color: #ffd700;
        }
        
        .ranking-card:nth-child(2) .ranking-number {
            color: #c0c0c0;
        }
        
        .ranking-card:nth-child(3) .ranking-number {
            color: #cd7f32;
        }
        
        .ranking-cover {
            width: 100%;
            aspect-ratio: 1;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 12px;
            background: rgba(255, 255, 255, 0.1);
        }
        
        .ranking-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .ranking-name {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .ranking-artist {
            font-size: 12px;
            opacity: 0.8;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .ranking-sales {
            font-size: 12px;
            margin-top: 8px;
            padding-top: 8px;
            border-top: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        /* 语种风格馆 */
        .style-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .style-tabs {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        
        .style-tab {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s;
            background: #f5f5f5;
            color: #666;
        }
        
        .style-tab:hover {
            background: #e8e8e8;
        }
        
        .style-tab.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .style-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
            gap: 16px;
        }
        
        /* 新碟上架 - 缩小版本 */
        .new-album-section {
            background: white;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .new-album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
            gap: 16px;
        }
        
        .new-album-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .new-album-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
        }
        
        .new-album-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .new-album-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .new-album-play-btn {
            position: absolute;
            bottom: 8px;
            right: 8px;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.95);
            color: #667eea;
            border: none;
            font-size: 14px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
        }
        
        .new-album-cover:hover .new-album-play-btn {
            opacity: 1;
        }
        
        .new-album-info {
            padding: 10px;
        }
        
        .new-album-name {
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 4px;
            color: #333;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .new-album-artist {
            font-size: 11px;
            color: #999;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .newest-container {
            display: flex;
            flex-direction: column;
            flex: 1;
        }   

        .new-album-sales {
            font-size: 11px;
            color: #667eea;
            margin-top: 4px;
            font-weight: 500;
        }
        
        /* 我的数字专辑 */
        .my-album-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .my-album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 20px;
        }
        
        .my-album-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
            cursor: pointer;
            border: 2px solid transparent;
        }
        
        .my-album-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
            border-color: #667eea;
        }
        
        .my-album-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .my-album-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .my-album-badge {
            position: absolute;
            top: 8px;
            left: 8px;
            background: linear-gradient(135deg, #ff6b6b, #ee5a5a);
            color: white;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 10px;
            font-weight: 600;
        }
        
        .my-album-info {
            padding: 12px;
        }
        
        .my-album-name {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 4px;
            color: #333;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .my-album-artist {
            font-size: 12px;
            color: #999;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .my-album-purchase-time {
            font-size: 11px;
            color: #ccc;
            margin-top: 4px;
        }
        
        /* 筛选区域 */
        .filter-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .filter-row {
            display: flex;
            gap: 20px;
            margin-bottom: 16px;
            flex-wrap: wrap;
        }
        
        .filter-row:last-child {
            margin-bottom: 0;
        }
        
        .filter-label {
            font-size: 14px;
            font-weight: 600;
            color: #666;
            min-width: 80px;
            padding-top: 8px;
        }
        
        .filter-options {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            flex: 1;
        }
        
        .filter-option {
            padding: 8px 20px;
            border: 1px solid #d9d9d9;
            border-radius: 20px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: white;
        }
        
        .filter-option:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .filter-option.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        /* 专辑类型切换按钮 */
        .album-type-switch {
            display: flex;
            gap: 8px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 8px;
            padding: 4px;
        }
        
        .album-type-btn {
            padding: 6px 16px;
            border: none;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 500;
            color: rgba(255, 255, 255, 0.7);
            background: transparent;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .album-type-btn:hover {
            color: white;
            background: rgba(255, 255, 255, 0.1);
        }
        
        .album-type-btn.active {
            background: white;
            color: #667eea;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        /* 专辑网格 */
        .album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 24px;
            margin-top: 20px;
        }
        
        /* 专辑卡片 */
        .album-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .album-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
        }
        
        .album-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .album-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            opacity: 0.9;
            transition: opacity 0.3s;
        }
        
        .album-card:hover .album-cover img {
            opacity: 1;
        }
        
        .album-play-btn {
            position: absolute;
            bottom: 12px;
            right: 12px;
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.95);
            color: #667eea;
            border: none;
            font-size: 18px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
        }
        
        .album-cover:hover .album-play-btn {
            opacity: 1;
            transform: scale(1.1);
        }
        
        .album-play-btn:hover {
            background: white;
            transform: scale(1.2);
        }
        
        .album-info {
            padding: 16px;
        }
        
        .album-name {
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 8px;
            color: #333;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .album-artist {
            font-size: 13px;
            color: #999;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        /* 加载状态 */
        .loading {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-size: 16px;
        }
        
        .loading-spinner {
            width: 40px;
            height: 40px;
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .error {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-size: 16px;
        }
        
        .error-icon {
            font-size: 48px;
            margin-bottom: 16px;
        }
        
        .error-message {
            margin-bottom: 16px;
        }
        
        .retry-btn {
            padding: 12px 32px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .retry-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .content-wrapper {
                padding: 20px 16px;
            }
            
            .album-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
                gap: 16px;
            }
            
            .page-title {
                font-size: 24px;
            }
            
            .filter-row {
                flex-direction: column;
                gap: 12px;
            }
            
            .filter-label {
                min-width: auto;
                padding-top: 0;
            }
            
            .filter-options {
                width: 100%;
            }
            
            .ranking-container {
                flex-direction: column;
                gap: 16px;
            }
            
            .newest-grid {
                grid-template-columns: 1fr;
            }
            
            .style-album-grid {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 480px) {
            .album-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 12px;
            }
            
            .filter-option {
                padding: 6px 16px;
                font-size: 13px;
            }
        }
    </style>
</head>
<body>
    <div class="container">

        <!-- 主内容区 -->
        <div class="main-content">
            <div class="content-wrapper">
                <!-- 榜单和新碟上架容器 -->
                <div class="ranking-container">
                    <!-- 数字专辑榜单 -->
                    <div class="ranking-section">
                        <div class="section-header">
                            <h2 class="section-title" style="color: white;" id="rankingTitle">数字专辑榜单</h2>
                            <div class="album-type-switch">
                                <button class="album-type-btn active" data-type="0" title="数字专辑">专辑</button>
                                <button class="album-type-btn" data-type="1" title="数字单曲">单曲</button>
                            </div>
                        </div>
                        <div class="ranking-tabs" id="rankingTabs">
                            <div class="ranking-tab active" data-type="daily">日榜</div>
                            <div class="ranking-tab" data-type="week">周榜</div>
                            <div class="ranking-tab" data-type="year">年榜</div>
                            <div class="ranking-tab" data-type="total">总榜</div>
                        </div>
                        <div class="ranking-grid" id="rankingGrid">
                            <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: rgba(255,255,255,0.7);">加载中...</div>
                        </div>
                    </div>
                    <div class="newest-container">
                        <!-- 新碟上架 -->
                        <div class="newest-section">
                            <div class="newest-header">
                                <h2 class="newest-title">数字专辑-新碟上架</h2>
                                <a href="album-all.jsp" class="view-more-link">查看更多 →</a>
                            </div>
                            <div class="newest-grid" id="newestGrid">
                                <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>
                            </div>
                        </div>
                    
                        <!-- 曲风-专辑 -->
                        <div class="style-album-section">
                            <div class="style-album-header">
                                <h2 class="style-album-title">曲风-专辑</h2>
                                <select class="style-select" id="styleSelect">
                                    <option value="1000">流行</option>
                                    <option value="1001">摇滚</option>
                                    <option value="1002">民谣</option>
                                    <option value="1003">电子</option>
                                    <option value="1004">说唱</option>
                                    <option value="1005">爵士</option>
                                    <option value="1006">古典</option>
                                    <option value="1007">轻音乐</option>
                                </select>
                            </div>
                                <div class="style-album-grid" id="styleAlbumGrid">
                                <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 语种风格馆 -->
                <div class="style-section">
                    <div class="section-header">
                        <h2 class="section-title">语种风格馆</h2>
                    </div>
                    <div class="style-tabs" id="styleTabs">
                        <div class="style-tab active" data-area="Z_H">华语</div>
                        <div class="style-tab" data-area="E_A">欧美</div>
                        <div class="style-tab" data-area="KR">韩国</div>
                        <div class="style-tab" data-area="JP">日本</div>
                    </div>
                    <div class="style-grid" id="styleGrid">
                        <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>
                    </div>
                </div>
                
                <!-- 新碟上架 -->
                <div class="new-album-section">
                    <div class="section-header">
                        <h2 class="section-title">新碟上架</h2>
                        <a href="album-all.jsp" class="view-more-link">查看更多 →</a>
                    </div>
                    <div class="new-album-grid" id="newAlbumGrid">
                        <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>
                    </div>
                </div>
                
                <!-- 我的数字专辑 -->
                <div class="my-album-section">
                    <div class="section-header">
                        <h2 class="section-title">我的数字专辑</h2>
                    </div>
                    <div class="my-album-grid" id="myAlbumGrid">
                        <div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script type="text/javascript">
        let currentRankingType = 'daily';
        let currentStyleArea = 'Z_H';
        let currentAlbumType = 0;
        
        // 获取数字专辑榜单
        async function getAlbumSaleboard(type = 'daily', limit = 10, albumType = 0) {
            try {
                let url = 'http://localhost:3000/album/songsaleboard?type=' + type + '&limit=' + limit + '&albumType=' + albumType;
                console.log('请求榜单URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('榜单API响应:', data);
                
                if (data.code === 200 && data.products && Array.isArray(data.products)) {
                    return data.products;
                } else if (data.code === 200 && data.data && data.data.albumSales && Array.isArray(data.data.albumSales)) {
                    return data.data.albumSales;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else {
                    console.error('获取数字专辑榜单失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取数字专辑榜单失败:', error);
                throw error;
            }
        }
        
        // 获取新碟上架
        async function getNewestAlbums(limit = 10, offset = 0) {
            try {
                let url = 'http://localhost:3000/album/list?limit=' + limit + '&offset=' + offset;
                console.log('请求新碟上架URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('新碟上架API响应:', data);
                
                if (data.code === 200 && data.products && Array.isArray(data.products)) {
                    return data.products;
                } else if (data.code === 200 && data.albums && Array.isArray(data.albums)) {
                    return data.albums;
                } else if (data.code === 200 && data.weekData && Array.isArray(data.weekData)) {
                    return data.weekData;
                } else if (data.code === 200 && data.monthData && Array.isArray(data.monthData)) {
                    return data.monthData;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else {
                    console.error('获取新碟上架失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取新碟上架失败:', error);
                throw error;
            }
        }
        
        // 渲染数字专辑榜单
        async function renderRanking() {
            const container = document.getElementById('rankingGrid');
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: rgba(255,255,255,0.7);">加载中...</div>';
            
            try {
                const albums = await getAlbumSaleboard(currentRankingType, 10, currentAlbumType);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album, index) {
                        console.log('数字专辑榜单专辑数据:', album);
                        console.log('专辑的所有字段:', Object.keys(album));
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过专辑:', album);
                            console.warn('专辑的所有字段:', Object.keys(album));
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        
                        // 兼容性获取歌手名称
                        let artistName;
                        if (album.artistName) {
                            artistName = album.artistName;
                        } else if (album.artistNames && Array.isArray(album.artistNames)) {
                            artistName = album.artistNames.join(' / ');
                        } else if (album.artists && album.artists.length > 0) {
                            artistName = album.artists.map(ar => ar.name).join(' / ');
                        } else {
                            artistName = '未知歌手';
                        }
                        
                        // 尝试多种可能的销量字段
                        let sales = album.saleNum || album.saleCount || album.sales || album.sale || 
                                   album.albumSaleCount || album.albumSales || 
                                   album.totalSale || album.totalSales || 0;
                        
                        console.log('专辑销量信息:', {
                            saleNum: album.saleNum,
                            saleCount: album.saleCount,
                            sales: album.sales,
                            sale: album.sale,
                            albumSaleCount: album.albumSaleCount,
                            albumSales: album.albumSales,
                            totalSale: album.totalSale,
                            totalSales: album.totalSales,
                            最终销量: sales
                        });
                        
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="ranking-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="ranking-number">' + (index + 1) + '</div>' +
                               '<div class="ranking-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '</div>' +
                               '<div class="ranking-name">' + albumName + '</div>' +
                               '<div class="ranking-artist">' + artistName + '</div>' +
                               '<div class="ranking-sales">销量: ' + formatSales(sales) + '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: rgba(255,255,255,0.7);">暂无数据</div>';
                }
            } catch (error) {
                console.error('渲染榜单失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: rgba(255,255,255,0.7);">加载失败，请稍后重试</div>';
            }
        }
        
        // 格式化销量
        function formatSales(sales) {
            if (sales >= 100000000) {
                return (sales / 100000000).toFixed(2) + '亿';
            } else if (sales >= 10000) {
                return (sales / 10000).toFixed(2) + '万';
            }
            return sales.toString();
        }
        
        // 渲染新碟上架
        async function renderNewest() {
            const container = document.getElementById('newestGrid');
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const albums = await getNewestAlbums(20, 0);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album) {
                        console.log('新碟上架专辑数据:', album);
                        console.log('专辑的所有字段:', Object.keys(album));
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                        album.album_id || album.product_id || album.resource_id ||
                                        album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                        album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过专辑:', album);
                            console.warn('专辑的所有字段:', Object.keys(album));
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        
                        // 兼容性获取歌手名称
                        let artistName;
                        if (album.artistName) {
                            artistName = album.artistName;
                        } else if (album.artistNames && Array.isArray(album.artistNames)) {
                            artistName = album.artistNames.join(' / ');
                        } else if (album.artists && album.artists.length > 0) {
                            artistName = album.artists.map(ar => ar.name).join(' / ');
                        } else {
                            artistName = '未知歌手';
                        }
                        
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        // 格式化发布日期
                        const publishTime = album.publishTime ? new Date(album.publishTime).toLocaleDateString('zh-CN') : '';
                        
                        return '<div class="newest-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="newest-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '</div>' +
                               '<div class="newest-info">' +
                               '<div class="newest-name">' + albumName + '</div>' +
                               '<div class="newest-artist">' + artistName + '</div>' +
                               '<div class="newest-date">' + publishTime + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">暂无数据</div>';
                }
            } catch (error) {
                console.error('渲染新碟上架失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 获取曲风-专辑
        async function getStyleAlbums(tagId, size = 20, cursor = 0, sort = 0) {
            try {
                let url = 'http://localhost:3000/style/album?tagId=' + tagId + '&size=' + size + '&cursor=' + cursor + '&sort=' + sort;
                console.log('请求曲风-专辑URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('曲风-专辑API响应:', data);
                
                if (data.code === 200 && data.data && data.data.albums && Array.isArray(data.data.albums)) {
                    return data.data.albums;
                } else if (data.code === 200 && data.albums && Array.isArray(data.albums)) {
                    return data.albums;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else if (data.code === 200 && data.products && Array.isArray(data.products)) {
                    return data.products;
                } else {
                    console.error('获取曲风-专辑失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取曲风-专辑失败:', error);
                throw error;
            }
        }
        
        // 渲染曲风-专辑
        async function renderStyleAlbums() {
            const container = document.getElementById('styleAlbumGrid');
            const tagId = document.getElementById('styleSelect').value;
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const albums = await getStyleAlbums(tagId, 20, 0, 0);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album) {
                        console.log('曲风-专辑数据:', album);
                        console.log('专辑的所有字段:', Object.keys(album));
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                        album.album_id || album.product_id || album.resource_id ||
                                        album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                        album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过专辑:', album);
                            console.warn('专辑的所有字段:', Object.keys(album));
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        
                        // 兼容性获取歌手名称
                        let artistName;
                        if (album.artistName) {
                            artistName = album.artistName;
                        } else if (album.artistNames && Array.isArray(album.artistNames)) {
                            artistName = album.artistNames.join(' / ');
                        } else if (album.artists && album.artists.length > 0) {
                            artistName = album.artists.map(ar => ar.name).join(' / ');
                        } else {
                            artistName = '未知歌手';
                        }
                        
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="style-album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="style-album-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '</div>' +
                               '<div class="style-album-info">' +
                               '<div class="style-album-name">' + albumName + '</div>' +
                               '<div class="style-album-artist">' + artistName + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">暂无数据</div>';
                }
            } catch (error) {
                console.error('渲染曲风-专辑失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 获取语种风格馆
        async function getAlbumStyle(area = 'Z_H', limit = 10) {
            try {
                let url = 'http://localhost:3000/album/list/style?area=' + area + '&limit=' + limit;
                console.log('请求语种风格URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('语种风格API响应:', data);
                
                if (data.code === 200 && data.albumProducts && Array.isArray(data.albumProducts)) {
                    return data.albumProducts;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else if (data.code === 200 && Array.isArray(data.products)) {
                    return data.products;
                } else if (data.code === 200 && Array.isArray(data)) {
                    return data;
                } else {
                    console.error('获取语种风格馆失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取语种风格馆失败:', error);
                throw error;
            }
        }
        
        // 渲染语种风格馆
        async function renderStyle() {
            const container = document.getElementById('styleGrid');
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const albums = await getAlbumStyle(currentStyleArea, 10);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album, index) {
                        console.log('语种风格馆专辑数据:', album);
                        console.log('专辑的所有字段:', Object.keys(album));
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过专辑:', album);
                            console.warn('专辑的所有字段:', Object.keys(album));
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        
                        // 兼容性获取歌手名称
                        let artistName;
                        if (album.artistName) {
                            artistName = album.artistName;
                        } else if (album.artistNames && Array.isArray(album.artistNames)) {
                            artistName = album.artistNames.join(' / ');
                        } else if (album.artists && album.artists.length > 0) {
                            artistName = album.artists.map(ar => ar.name).join(' / ');
                        } else {
                            artistName = '未知歌手';
                        }
                        
                        // 尝试多种可能的销量字段
                        let sales = album.saleCount || album.sales || album.sale || 
                                   album.albumSaleCount || album.albumSales || 
                                   album.totalSale || album.totalSales || 0;
                        
                        console.log('专辑销量信息:', {
                            saleCount: album.saleCount,
                            sales: album.sales,
                            sale: album.sale,
                            albumSaleCount: album.albumSaleCount,
                            albumSales: album.albumSales,
                            totalSale: album.totalSale,
                            totalSales: album.totalSales,
                            最终销量: sales
                        });
                        
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="new-album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="new-album-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '<button class="new-album-play-btn" onclick="event.stopPropagation(); playAlbum(' + albumId + ', \'' + albumName.replace(/'/g, "\\'") + '\')" title="播放专辑">▶</button>' +
                               '</div>' +
                               '<div class="new-album-info">' +
                               '<div class="new-album-name">' + albumName + '</div>' +
                               '<div class="new-album-artist">' + artistName + '</div>' +
                               '<div class="new-album-sales">销量: ' + formatSales(sales) + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">暂无数据</div>';
                }
            } catch (error) {
                console.error('渲染语种风格馆失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 获取新碟上架（普通专辑）
        async function getTopAlbums(limit = 10) {
            try {
                const url = 'http://localhost:3000/album/newest?limit=' + limit;
                console.log('请求新碟上架URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('新碟上架API响应:', data);
                
                if (data.code === 200 && data.albums && Array.isArray(data.albums)) {
                    return data.albums;
                } else if (data.code === 200 && data.weekData && Array.isArray(data.weekData)) {
                    return data.weekData;
                } else if (data.code === 200 && data.monthData && Array.isArray(data.monthData)) {
                    return data.monthData;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else {
                    console.error('获取新碟上架失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取新碟上架失败:', error);
                throw error;
            }
        }
        
        // 渲染新碟上架（普通专辑）
        async function renderNewAlbums() {
            const container = document.getElementById('newAlbumGrid');
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const albums = await getTopAlbums(10);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album) {
                        console.log('新碟上架专辑数据:', album);
                        console.log('专辑的所有字段:', Object.keys(album));
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过专辑:', album);
                            console.warn('专辑的所有字段:', Object.keys(album));
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        
                        // 兼容性获取歌手名称
                        let artistName;
                        if (album.artistName) {
                            artistName = album.artistName;
                        } else if (album.artistNames && Array.isArray(album.artistNames)) {
                            artistName = album.artistNames.join(' / ');
                        } else if (album.artists && album.artists.length > 0) {
                            artistName = album.artists.map(ar => ar.name).join(' / ');
                        } else {
                            artistName = '未知歌手';
                        }
                        
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="new-album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="new-album-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '<button class="new-album-play-btn" onclick="event.stopPropagation(); playAlbum(' + albumId + ', \'' + albumName.replace(/'/g, "\\'") + '\')" title="播放专辑">▶</button>' +
                               '</div>' +
                               '<div class="new-album-info">' +
                               '<div class="new-album-name">' + albumName + '</div>' +
                               '<div class="new-album-artist">' + artistName + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">暂无数据</div>';
                }
            } catch (error) {
                console.error('渲染新碟上架失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 获取我的数字专辑
        async function getMyAlbums(limit = 10) {
            try {
                const url = 'http://localhost:3000/digitalAlbum/purchased?limit=' + limit;
                console.log('请求我的数字专辑URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('我的数字专辑API响应:', data);
                
                if (data.code === 200 && data.paidAlbums && Array.isArray(data.paidAlbums)) {
                    return data.paidAlbums;
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    return data.data;
                } else if (data.code === 200 && Array.isArray(data)) {
                    return data;
                } else {
                    console.error('获取我的数字专辑失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('获取我的数字专辑失败:', error);
                throw error;
            }
        }
        
        // 渲染我的数字专辑
        async function renderMyAlbums() {
            const container = document.getElementById('myAlbumGrid');
            container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const albums = await getMyAlbums(10);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album) {
                        console.log('我的数字专辑数据:', album);
                        
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('我的数字专辑ID不存在，跳过:', album);
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        const artistName = album.artists && album.artists.length > 0 ? album.artists.map(ar => ar.name).join(' / ') : '未知歌手';
                        const purchaseTime = album.purchaseTime || album.time || '';
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="my-album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="my-album-cover">' +
                               '<div class="my-album-badge">已购</div>' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '</div>' +
                               '<div class="my-album-info">' +
                               '<div class="my-album-name">' + albumName + '</div>' +
                               '<div class="my-album-artist">' + artistName + '</div>' +
                               '<div class="my-album-time">' + (purchaseTime ? '购买时间: ' + purchaseTime : '') + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">暂无购买记录</div>';
                }
            } catch (error) {
                console.error('渲染我的数字专辑失败:', error);
                container.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 播放专辑
        async function playAlbum(albumId, albumName) {
            try {
                const response = await fetch('http://localhost:3000/album?id=' + albumId);
                console.log('播放专辑响应状态:', response.status);
                
                const responseText = await response.text();
                console.log('播放专辑响应文本:', responseText);
                
                let data;
                try {
                    data = JSON.parse(responseText);
                } catch (parseError) {
                    console.error('JSON解析失败:', parseError);
                    console.error('响应内容:', responseText);
                    alert('获取专辑信息失败，请稍后重试');
                    return;
                }
                
                if (data.code === 200 && data.songs && data.songs.length > 0) {
                    const songs = data.songs.map(function(song) {
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || '');
                        return {
                            id: song.id,
                            name: song.name,
                            artists: song.ar.map(ar => ar.name).join(' / '),
                            ar: song.ar,
                            album: song.al ? song.al.name : '',
                            coverUrl: coverUrl,
                            duration: song.dt || 0
                        };
                    });
                    
                    if (typeof addMultipleToPlaylist === 'function') {
                        addMultipleToPlaylist(songs);
                    } else {
                        console.error('addMultipleToPlaylist 函数未定义');
                    }
                    
                    if (typeof playSongInPlayer === 'function') {
                        playSongInPlayer(songs[0]);
                    }
                    
                    alert('开始播放专辑 "' + albumName + '"，共 ' + songs.length + ' 首歌曲');
                } else {
                    alert('该专辑暂无歌曲');
                }
            } catch (error) {
                console.error('播放专辑失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 初始化榜单标签
        function initRankingTabs() {
            const tabs = document.querySelectorAll('#rankingTabs .ranking-tab');
            tabs.forEach(function(tab) {
                tab.addEventListener('click', function() {
                    tabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    currentRankingType = this.dataset.type;
                    renderRanking();
                });
            });
        }
        
        // 初始化专辑类型切换按钮
        function initAlbumTypeTabs() {
            const buttons = document.querySelectorAll('.album-type-btn');
            const title = document.getElementById('rankingTitle');
            
            buttons.forEach(function(btn) {
                btn.addEventListener('click', function() {
                    buttons.forEach(b => b.classList.remove('active'));
                    this.classList.add('active');
                    currentAlbumType = parseInt(this.dataset.type);
                    
                    if (currentAlbumType === 0) {
                        title.textContent = '数字专辑榜单';
                    } else {
                        title.textContent = '数字单曲榜单';
                    }
                    
                    renderRanking();
                });
            });
        }
        
        // 初始化语种风格标签
        function initStyleTabs() {
            const tabs = document.querySelectorAll('#styleTabs .style-tab');
            tabs.forEach(function(tab) {
                tab.addEventListener('click', function() {
                    tabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    currentStyleArea = this.dataset.area;
                    renderStyle();
                });
            });
        }
        
        // 初始化曲风选择下拉框
        function initStyleSelect() {
            const select = document.getElementById('styleSelect');
            select.addEventListener('change', function() {
                renderStyleAlbums();
            });
        }
        
        // 页面加载完成后初始化
        window.addEventListener('load', function() {
            initRankingTabs();
            initAlbumTypeTabs();
            initStyleTabs();
            initStyleSelect();
            renderRanking();
            renderNewest();
            renderStyleAlbums();
            renderStyle();
            renderNewAlbums();
            renderMyAlbums();
        });
    </script>
</body>
</html>
