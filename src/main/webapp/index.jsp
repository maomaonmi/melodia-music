<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN" data-theme="default">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Melodia - 让旋律悦动心弦，让音乐界无边界</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 页面特定样式 -->
    <style type="text/css">
        /* 轮播图 - 3D缩放效果 */
        .carousel {
            margin-bottom: 32px;
            position: relative;
            height: 360px;
            perspective: 1000px;
            overflow: visible;
        }
        
        .carousel-wrapper {
            position: relative;
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .carousel-track {
            position: relative;
            width: 70%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .carousel-item {
            position: absolute;
            width: 100%;
            height: 300px;
            border-radius: 16px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.5s cubic-bezier(0.25, 0.46, 0.45, 0.94);
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
        }
        
        .carousel-item img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }
        
        .carousel-item:hover img {
            transform: scale(1.05);
        }
        
        .carousel-item.active {
            z-index: 10;
            transform: translateX(0) scale(1);
            opacity: 1;
        }
        
        .carousel-item.prev {
            z-index: 5;
            transform: translateX(-85%) scale(0.75);
            opacity: 0.5;
            filter: brightness(0.6);
        }
        
        .carousel-item.next {
            z-index: 5;
            transform: translateX(85%) scale(0.75);
            opacity: 0.5;
            filter: brightness(0.6);
        }
        
        .carousel-item.hidden-left {
            z-index: 1;
            transform: translateX(-150%) scale(0.5);
            opacity: 0;
            pointer-events: none;
        }
        
        .carousel-item.hidden-right {
            z-index: 1;
            transform: translateX(150%) scale(0.5);
            opacity: 0;
            pointer-events: none;
        }
        
        .carousel-content {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            padding: 24px;
            background: linear-gradient(transparent, rgba(0,0,0,0.8));
            color: white;
        }
        
        .carousel-content h3 {
            font-size: 18px;
            font-weight: bold;
            margin-bottom: 4px;
            text-shadow: 0 2px 4px rgba(0,0,0,0.5);
        }
        
        .carousel-content p {
            font-size: 14px;
            opacity: 0.9;
            text-shadow: 0 1px 2px rgba(0,0,0,0.5);
        }
        
        .carousel-type-tag {
            position: absolute;
            top: 12px;
            right: 12px;
            padding: 4px 10px;
            background: rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
            border-radius: 12px;
            font-size: 12px;
            color: white;
            font-weight: 500;
        }
        
        /* 轮播图导航按钮 */
        .carousel-nav {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            width: 44px;
            height: 44px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(10px);
            border: none;
            color: white;
            font-size: 20px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
            z-index: 20;
        }
        
        .carousel-nav:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-50%) scale(1.1);
        }
        
        .carousel-nav.prev-btn {
            left: 20px;
        }
        
        .carousel-nav.next-btn {
            right: 20px;
        }
        
        /* 轮播图指示器 */
        .carousel-indicators {
            position: absolute;
            bottom: -30px;
            left: 50%;
            transform: translateX(-50%);
            display: flex;
            gap: 8px;
            z-index: 20;
        }
        
        .carousel-indicator {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: rgba(0, 0, 0, 0.2);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .carousel-indicator.active {
            width: 24px;
            border-radius: 4px;
            background: #1890ff;
        }
        
        .carousel-indicator:hover {
            background: rgba(24, 144, 255, 0.5);
        }
        
        /* 推荐区域 */
        .recommendation-section {
            margin-bottom: 32px;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            position: relative;
            z-index: 5;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            color: #333;
        }
        
        .more-btn {
            color: #1890ff;
            text-decoration: none;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .new-song-tabs {
            display: flex;
            gap: 8px;
            flex: 1;
            margin-left: 24px;
            position: relative;
            z-index: 10;
        }
        
        .tab-btn {
            padding: 6px 16px;
            border: 1px solid #e5e7eb;
            background: white;
            color: #666;
            border-radius: 20px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.2s ease;
            text-decoration: none;
            display: inline-block;
            pointer-events: auto;
            position: relative;
            z-index: 11;
        }
        
        .tab-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
            text-decoration: none;
        }
        
        .tab-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        
        .playlist-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            cursor: pointer;
        }
        
        .playlist-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
        }
        
        .playlist-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
        }
        
        .playlist-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .playlist-play-btn {
            position: absolute;
            bottom: 8px;
            right: 8px;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: rgba(24, 144, 255, 0.9);
            color: white;
            border: none;
            font-size: 16px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        .playlist-cover:hover .playlist-play-btn {
            opacity: 1;
        }
        
        .playlist-play-btn:hover {
            background: rgba(24, 144, 255, 1);
            transform: scale(1.1);
        }
        
        .playlist-info {
            padding: 12px;
        }
        
        .playlist-title {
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
        
        .playlist-desc {
            font-size: 12px;
            color: #666;
            margin-bottom: 8px;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .playlist-stats {
            display: flex;
            justify-content: space-between;
            font-size: 11px;
            color: #999;
        }
        
        .playlist-add-playlist-btn {
            margin-top: 8px;
            width: 100%;
            background: none;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            padding: 6px 12px;
            font-size: 12px;
            cursor: pointer;
            color: #666;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 4px;
        }
        
        .playlist-add-playlist-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        /* 歌曲列表样式 */
        .song-list {
            margin-top: 20px;
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.1);
            transition: all 0.2s ease;
            cursor: pointer;
            position: relative;
        }
        
        .song-item:hover {
            background-color: #f8f9fa;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }
        
        .song-item:hover .song-play-btn {
            opacity: 1;
        }
        
        .song-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            margin-right: 12px;
            overflow: hidden;
            position: relative;
            flex-shrink: 0;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-play-btn {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 28px;
            height: 28px;
            background: rgba(24, 144, 255, 0.9);
            border: none;
            border-radius: 50%;
            color: white;
            font-size: 12px;
            cursor: pointer;
            opacity: 0;
            transition: opacity 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .song-play-btn:hover {
            background: #1890ff;
            transform: translate(-50%, -50%) scale(1.1);
        }
        
        .song-info {
            flex: 1;
            min-width: 0;
        }
        
        .song-title {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 2px;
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
        
        .song-duration {
            font-size: 12px;
            color: #999;
            margin-left: 12px;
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
            margin-left: 6px;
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
            margin-left: 4px;
        }
        
        .song-quality-hr {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff;
        }
        
        .song-quality-sq {
            background: linear-gradient(135deg, #f093fb, #f5576c);
            color: #fff;
        }
        
        .song-quality-h {
            background: linear-gradient(135deg, #4facfe, #00f2fe);
            color: #fff;
        }
        
        .song-quality-m {
            background: linear-gradient(135deg, #43e97b, #38f9d7);
            color: #fff;
        }
        
        .song-quality-l {
            background: linear-gradient(135deg, #fa709a, #fee140);
            color: #fff;
        }
        
        /* 歌曲播放按钮 */
        .song-play-btn {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: rgba(24, 144, 255, 0.9);
            color: white;
            border: none;
            font-size: 16px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
            z-index: 10;
        }
        
        .song-cover:hover .song-play-btn {
            opacity: 1;
        }
        
        .song-play-btn:hover {
            background: rgba(24, 144, 255, 1);
            transform: translate(-50%, -50%) scale(1.1);
        }
        
        /* 添加到播放列表按钮 */
        .song-add-playlist-btn {
            background: none;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            padding: 4px 10px;
            font-size: 12px;
            cursor: pointer;
            color: #666;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .song-add-playlist-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        /* 播放控制栏 */
        .player-bar {
            background-color: #fff;
            border-top: 1px solid #e5e7eb;
            padding: 12px 32px;
            display: flex;
            align-items: center;
            gap: 24px;
            position: sticky;
            /* bottom: 0; */
            z-index: 99;
            position: fixed;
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
            font-weight: 500;
            color: #333;
            margin-bottom: 2px;
        }
        
        .player-song-artist {
            font-size: 12px;
            color: #999;
        }
        
        .player-controls {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
        }
        
        .player-main-controls {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .player-btn {
            background: none;
            border: none;
            color: #666;
            font-size: 16px;
            cursor: pointer;
            transition: all 0.3s;
            padding: 8px;
            border-radius: 50%;
        }
        
        .player-btn:hover {
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .player-btn.play {
            font-size: 24px;
            color: #1890ff;
        }
        
        .player-progress {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            max-width: 600px;
        }
        
        .player-time {
            font-size: 12px;
            color: #999;
            min-width: 40px;
            text-align: center;
        }
        
        .progress-bar {
            flex: 1;
            height: 4px;
            background-color: #e5e7eb;
            border-radius: 2px;
            cursor: pointer;
            position: relative;
        }
        
        .progress-fill {
            height: 100%;
            background-color: #1890ff;
            border-radius: 2px;
            width: 30%;
        }
        
        .player-volume {
            display: flex;
            align-items: center;
            gap: 8px;
            min-width: 120px;
        }
        
        .volume-bar {
            width: 80px;
            height: 4px;
            background-color: #e5e7eb;
            border-radius: 2px;
            cursor: pointer;
        }
        
        .volume-fill {
            height: 100%;
            background-color: #1890ff;
            border-radius: 2px;
            width: 60%;
        }
        
        /* 响应式设计 */
        @media (max-width: 1200px) {
            .playlist-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
            }
        }
        
        @media (max-width: 992px) {
            .sidebar {
                width: 64px;
            }
            
            .main-content {
                margin-left: 64px;
            }
            
            .nav-text {
                display: none;
            }
            
            .nav-link {
                justify-content: center;
                padding: 12px;
            }
            
            .nav-icon {
                margin-right: 0;
            }
            
            .logo {
                justify-content: center;
                font-size: 0;
            }
        }
        
        @media (max-width: 768px) {
            .content-area {
                padding: 20px;
            }
            
            .top-bar {
                padding: 12px 20px;
            }
            
            .search-container {
                margin: 0 16px;
            }
            
            .carousel {
                height: 280px;
            }
            
            .carousel-item {
                height: 220px;
            }
            
            .carousel-track {
                width: 85%;
            }
            
            .carousel-item.prev {
                transform: translateX(-80%) scale(0.7);
            }
            
            .carousel-item.next {
                transform: translateX(80%) scale(0.7);
            }
            
            .carousel-nav {
                width: 36px;
                height: 36px;
                font-size: 16px;
            }
            
            .playlist-grid {
                grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
                gap: 12px;
            }
            
            .playlist-cover {
                height: 120px;
            }
            
            .player-bar {
                padding: 12px 20px;
                gap: 12px;
            }
        }
        
        @media (max-width: 480px) {
            .sidebar {
                transform: translateX(-100%);
                position: fixed;
                top: 0;
                left: 0;
                z-index: 101;
                transition: transform 0.3s;
            }
            
            .sidebar.open {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .top-bar {
                padding: 12px 16px;
            }
            
            .search-container {
                margin: 0 8px;
            }
            
            .carousel {
                height: 200px;
            }
            
            .carousel-item {
                height: 150px;
            }
            
            .carousel-track {
                width: 90%;
            }
            
            .carousel-item.prev,
            .carousel-item.next {
                opacity: 0.3;
                transform: translateX(-70%) scale(0.6);
            }
            
            .carousel-item.next {
                transform: translateX(70%) scale(0.6);
            }
            
            .carousel-nav {
                display: none;
            }
            
            .carousel-content {
                padding: 12px;
            }
            
            .carousel-content h3 {
                font-size: 14px;
            }
            
            .carousel-content p {
                font-size: 12px;
            }
            
            .player-info {
                min-width: 120px;
            }
            
            .player-song {
                display: none;
            }
        }
        
        /* 专辑卡片样式 */
        .album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        
        .album-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            cursor: pointer;
        }
        
        .album-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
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
            bottom: 8px;
            right: 8px;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: rgba(24, 144, 255, 0.9);
            color: white;
            border: none;
            font-size: 16px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        .album-cover:hover .album-play-btn {
            opacity: 1;
        }
        
        .album-play-btn:hover {
            background: rgba(24, 144, 255, 1);
            transform: scale(1.1);
        }
        
        .album-info {
            padding: 12px;
        }
        
        .album-name {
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
        
        .album-artist {
            font-size: 12px;
            color: #666;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        /* 圆形图标入口样式 */
        .dragon-ball-section {
            margin-bottom: 32px;
        }
        
        .dragon-ball-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
            gap: 16px;
        }
        
        .dragon-ball-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            cursor: pointer;
            transition: transform 0.3s ease;
        }
        
        .dragon-ball-item:hover {
            transform: translateY(-4px);
        }
        
        .dragon-ball-icon {
            width: 64px;
            height: 64px;
            border-radius: 50%;
            overflow: hidden;
            margin-bottom: 8px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .dragon-ball-icon img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .dragon-ball-icon .icon-placeholder {
            font-size: 28px;
            color: white;
        }
        
        .dragon-ball-name {
            font-size: 12px;
            color: #666;
            text-align: center;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        /* 首页信息模块样式 */
        .homepage-block-section {
            margin-bottom: 32px;
        }
        
        .homepage-block-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .homepage-block-item {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            cursor: pointer;
        }
        
        .homepage-block-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
        }
        
        .homepage-block-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
        }
        
        .homepage-block-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .homepage-block-info {
            padding: 12px;
        }
        
        .homepage-block-title {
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
        
        .homepage-block-desc {
            font-size: 12px;
            color: #666;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        /* 云村星评馆样式 */
        .star-pick-section {
            margin-bottom: 32px;
        }
        
        .star-pick-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 16px;
        }
        
        .star-pick-item {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            cursor: pointer;
        }
        
        .star-pick-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
        }
        
        .star-pick-cover {
            width: 100%;
            height: 0;
            padding-bottom: 100%;
            position: relative;
            overflow: hidden;
        }
        
        .star-pick-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .star-pick-info {
            padding: 12px;
        }
        
        .star-pick-title {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
            color: #333;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .star-pick-content {
            font-size: 12px;
            color: #666;
            line-height: 1.6;
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .star-pick-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 8px;
            font-size: 11px;
            color: #999;
        }
        
        .star-pick-author {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .star-pick-author img {
            width: 20px;
            height: 20px;
            border-radius: 50%;
        }
        
        .star-pick-likes {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 播放列表快捷按钮 */
        .playlist-shortcut-btn {
            position: fixed;
            right: 24px;
            top: 50%;
            transform: translateY(-50%);
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 4px 20px rgba(102, 126, 234, 0.4);
            z-index: 9999;
            transition: all 0.3s ease;
        }
        
        .playlist-shortcut-btn:hover {
            transform: translateY(-50%) scale(1.1);
            box-shadow: 0 6px 30px rgba(102, 126, 234, 0.6);
        }
        
        .playlist-shortcut-btn:active {
            transform: translateY(-50%) scale(0.95);
        }
        
        .playlist-shortcut-btn svg {
            width: 28px;
            height: 28px;
            fill: white;
        }
        
        .playlist-shortcut-badge {
            position: absolute;
            top: -4px;
            right: -4px;
            min-width: 20px;
            height: 20px;
            border-radius: 10px;
            background: #ff4d4f;
            color: white;
            font-size: 12px;
            font-weight: bold;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0 6px;
            box-shadow: 0 2px 8px rgba(255, 77, 79, 0.4);
        }
        
        .playlist-shortcut-btn .tooltip {
            position: absolute;
            right: 70px;
            background: rgba(0, 0, 0, 0.8);
            color: white;
            padding: 8px 12px;
            border-radius: 6px;
            font-size: 13px;
            white-space: nowrap;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s ease;
            pointer-events: none;
        }
        
        .playlist-shortcut-btn:hover .tooltip {
            opacity: 1;
            visibility: visible;
        }
    </style>
</head>
<body>
    <!-- 播放列表快捷按钮 -->
    <button class="playlist-shortcut-btn" id="playlistShortcutBtn" title="播放列表">
        <svg viewBox="0 0 24 24">
            <path d="M15 6H3v2h12V6zm0 4H3v2h12v-2zM3 16h8v-2H3v2zM17 6v8.18c-.31-.11-.65-.18-1-.18-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3V8h3V6h-5z"/>
        </svg>
        <span class="playlist-shortcut-badge" id="playlistShortcutBadge" style="display: none;">0</span>
        <span class="tooltip">播放列表</span>
    </button>
    
    <div class="container">
        <!-- 主内容区 -->
    <main class="main-content">
        <!-- 页面特定内容 -->
        <div class="content-area">
            <!-- 轮播图 -->
            <div class="carousel" id="bannerCarousel">
                <div class="carousel-wrapper">
                    <div class="carousel-track" id="carouselTrack">
                        <!-- 轮播项将通过JavaScript动态生成 -->
                    </div>
                </div>
                <button class="carousel-nav prev-btn" id="carouselPrev">‹</button>
                <button class="carousel-nav next-btn" id="carouselNext">›</button>
                <div class="carousel-indicators" id="carouselIndicators">
                    <!-- 指示器将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 圆形图标入口 -->
            <div class="dragon-ball-section">
                <div class="section-header">
                    <h2 class="section-title">发现</h2>
                </div>
                <div class="dragon-ball-grid" id="dragon-balls">
                    <!-- 圆形图标入口将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 今日为你推荐 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">今日为你推荐</h2>
                    <a href="#" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="playlist-grid" id="recommended-playlists">
                    <!-- 推荐歌单将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 新歌速递 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">新歌速递</h2>
                    <div class="new-song-tabs" id="newSongTabs">
                        <button class="tab-btn active" data-type="0" onclick="switchNewSongTab(this, 0)">全部</button>
                        <button class="tab-btn" data-type="7" onclick="switchNewSongTab(this, 7)">华语</button>
                        <button class="tab-btn" data-type="96" onclick="switchNewSongTab(this, 96)">欧美</button>
                        <button class="tab-btn" data-type="8" onclick="switchNewSongTab(this, 8)">日本</button>
                        <button class="tab-btn" data-type="16" onclick="switchNewSongTab(this, 16)">韩国</button>
                    </div>
                    <a href="new-songs.jsp" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="song-list" id="top-songs">
                    <!-- 新歌速递将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 推荐新音乐 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">推荐新音乐</h2>
                    <a href="new-songs.jsp" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="song-list" id="new-songs">
                    <!-- 推荐新音乐将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 最新专辑 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">最新专辑</h2>
                    <a href="album.jsp" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="album-grid" id="newest-albums">
                    <!-- 最新专辑将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 推荐电台 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">推荐电台</h2>
                    <a href="#" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="playlist-grid" id="radio-stations">
                    <!-- 推荐电台将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 相似推荐 -->
            <div class="recommendation-section">
                <div class="section-header">
                    <h2 class="section-title">相似推荐</h2>
                    <a href="#" class="more-btn">
                        更多
                        <span>→</span>
                    </a>
                </div>
                <div class="playlist-grid" id="similar-playlists">
                    <!-- 相似推荐将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 首页信息模块 -->
            <div class="homepage-block-section">
                <div class="section-header">
                    <h2 class="section-title">精选推荐</h2>
                </div>
                <div class="homepage-block-grid" id="homepage-blocks">
                    <!-- 首页信息模块将通过JavaScript动态生成 -->
                </div>
            </div>
        
            <!-- 云村星评馆 -->
            <div class="star-pick-section">
                <div class="section-header">
                    <h2 class="section-title">云村星评馆</h2>
                </div>
                <div class="star-pick-grid" id="star-picks">
                    <!-- 云村星评馆将通过JavaScript动态生成 -->
                </div>
            </div>
        </div>
    
            <script src="static/js/index.js"></script>
            
            <!-- 播放列表快捷按钮脚本 -->
            <script>
                // 播放列表快捷按钮功能
                    const shortcutBtn = document.getElementById('playlistShortcutBtn');
                    const badge = document.getElementById('playlistShortcutBadge');
                    
                    // 更新播放列表数量徽章
                    function updatePlaylistBadge() {
                        const playlist = window.userPlaylist || [];
                        if (playlist.length > 0) {
                            badge.textContent = playlist.length > 99 ? '99+' : playlist.length;
                            badge.style.display = 'flex';
                        } else {
                            badge.style.display = 'none';
                        }
                    }
                    
                    // 点击按钮打开播放列表面板
                    if (shortcutBtn) {
                        shortcutBtn.addEventListener('click', function() {
                            // 调用 common.js 中的 togglePlaylistPanel 函数
                            if (typeof togglePlaylistPanel === 'function') {
                                togglePlaylistPanel();
                            } else if (typeof window.togglePlaylistPanel === 'function') {
                                window.togglePlaylistPanel();
                            } else {
                                // 备用方案：直接操作面板
                                const playlistPanel = document.getElementById('playlistPanel');
                                if (playlistPanel) {
                                    playlistPanel.classList.toggle('show');
                                }
                            }
                        });
                    }
                    
                    // 初始化徽章
                    updatePlaylistBadge();
                    
                    // 监听播放列表变化
                    const originalSavePlaylist = window.savePlaylistToStorage;
                    if (typeof originalSavePlaylist === 'function') {
                        window.savePlaylistToStorage = function() {
                            originalSavePlaylist.apply(this, arguments);
                            updatePlaylistBadge();
                        };
                    }
                    
                    // 定期更新徽章（兼容性处理）
                    setInterval(updatePlaylistBadge, 2000);
                    
                    // 监听 storage 事件（跨标签页同步）
                    window.addEventListener('storage', function(e) {
                        if (e.key === 'userPlaylist') {
                            updatePlaylistBadge();
                        }
                    });
                    
                    // 【新增】监听 BroadcastChannel 通知（从 Redis 同步）
                    if (typeof BroadcastChannel !== 'undefined') {
                        const playlistChannel = new BroadcastChannel('music-playlist-sync');
                        playlistChannel.onmessage = function(e) {
                            if (e.data && e.data.type === 'playlistUpdated') {
                                console.log('>>> [Index] 收到播放列表更新通知，准备从 Redis 同步');
                                // 立即从 Redis 获取最新播放列表
                                if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.syncFromRedis === 'function') {
                                    window.PlaylistSyncRedis.syncFromRedis();
                                }
                                updatePlaylistBadge();
                            }
                        };
                    }
                })();
            </script>
            
            <!-- AI 控制指令处理脚本 -->
            <script>
                // 检查是否在 Electron 环境中
                if (window.require) {
                    const { ipcRenderer } = require('electron');
                    
                    // 获取歌曲信息并播放
                    async function fetchSongAndPlay(songId) {
                        try {
                            console.log('>>> [Index] 正在获取歌曲信息:', songId);
                            console.log('>>> [Index] 请求 URL:', `/api/music/detail?musicId=${songId}`);
                            const response = await fetch(`/api/music/detail?musicId=${songId}`);
                            console.log('>>> [Index] 响应状态:', response.status);
                            if (response.ok) {
                                const song = await response.json();
                                console.log('>>> [Index] 获取到歌曲信息:', song);
                                if (typeof playSongInPlayer === 'function') {
                                    playSongInPlayer(song);
                                } else if (typeof window.playSongInPlayer === 'function') {
                                    window.playSongInPlayer(song);
                                }
                            } else {
                                console.error('>>> [Index] 获取歌曲信息失败:', response.status);
                                const errorText = await response.text();
                                console.error('>>> [Index] 错误详情:', errorText);
                            }
                        } catch (error) {
                            console.error('>>> [Index] 获取歌曲信息出错:', error);
                        }
                    }
                    
                    // 搜索歌曲并播放第一首结果
                    async function searchAndPlayFirst(keyword) {
                        try {
                            console.log('>>> [Index] 正在搜索歌曲:', keyword);
                            const encodedKeyword = window.encodeURIComponent(keyword);
                            const apiUrl = '/api/music/search?keyword=' + encodedKeyword + '&limit=1';
                            console.log('>>> [Index] 搜索 API:', apiUrl);
                            
                            const response = await fetch(apiUrl);
                            console.log('>>> [Index] 搜索响应状态:', response.status);
                            
                            if (response.ok) {
                                const result = await response.json();
                                console.log('>>> [Index] 搜索结果:', result);
                                console.log('>>> [Index] 搜索结果 data:', result.data);
                                console.log('>>> [Index] 搜索结果 songs:', result.data ? result.data.songs : 'null');
                                
                                // 打印第一首歌曲的完整 JSON
                                if (result.data && result.data.songs && result.data.songs.length > 0) {
                                    console.log('>>> [Index] 第一首歌曲完整 JSON:', JSON.stringify(result.data.songs[0], null, 2));
                                }
                                
                                // 检查响应格式：{code, message, data: {songs: []}}
                                let songs = null;
                                if (result.data && Array.isArray(result.data.songs)) {
                                    songs = result.data.songs;
                                } else if (result.data && Array.isArray(result.data)) {
                                    songs = result.data;
                                } else if (Array.isArray(result)) {
                                    songs = result;
                                }
                                
                                if (songs && songs.length > 0) {
                                    const firstSong = songs[0];
                                    const songId = firstSong.id || firstSong.musicId;
                                    console.log('>>> [Index] 找到歌曲 ID:', songId);
                                    
                                    // 通过详情接口获取完整的歌曲信息
                                    console.log('>>> [Index] 正在获取歌曲详情:', songId);
                                    const detailResponse = await fetch('/api/music/detail?musicId=' + songId);
                                    if (detailResponse.ok) {
                                        const detailResult = await detailResponse.json();
                                        console.log('>>> [Index] 歌曲详情:', detailResult);
                                        
                                        // 详情接口返回格式：{code, message, data: Music}
                                        // 需要提取 data 字段
                                        const songForPlayer = detailResult.data || detailResult;
                                        
                                        // 播放第一首歌曲
                                        if (typeof playSongInPlayer === 'function') {
                                            playSongInPlayer(songForPlayer);
                                        } else if (typeof window.playSongInPlayer === 'function') {
                                            window.playSongInPlayer(songForPlayer);
                                        } else {
                                            console.error('>>> [Index] playSongInPlayer 函数未找到');
                                        }
                                    } else {
                                        console.error('>>> [Index] 获取歌曲详情失败:', detailResponse.status);
                                    }
                                } else {
                                    console.warn('>>> [Index] 未找到歌曲:', keyword);
                                    alert('未找到歌曲: ' + keyword);
                                }
                            } else {
                                console.error('>>> [Index] 搜索失败:', response.status);
                                const errorText = await response.text();
                                console.error('>>> [Index] 错误详情:', errorText);
                            }
                        } catch (error) {
                            console.error('>>> [Index] 搜索出错:', error);
                        }
                    }
                    
                    // 监听 AI 控制指令
                    ipcRenderer.on('ai-control-command', (event, command) => {
                        console.log('>>> [Index] 收到 AI 控制指令:', command);
                        
                        switch (command.action) {
                            case 'PLAY':
                                if (command.songId) {
                                    console.log('>>> [Index] AI 播放歌曲 ID:', command.songId);
                                    // 调用现有的播放函数（优先使用 playSongInPlayer）
                                    if (typeof playSongInPlayer === 'function') {
                                        // 需要先获取歌曲信息
                                        fetchSongAndPlay(command.songId);
                                    } else if (typeof window.playSongInPlayer === 'function') {
                                        fetchSongAndPlay(command.songId);
                                    } else {
                                        console.warn('>>> [Index] playSongInPlayer 函数未找到');
                                    }
                                }
                                break;
                                
                            case 'PAUSE':
                                console.log('>>> [Index] AI 暂停播放');
                                if (typeof pauseMusic === 'function') {
                                    pauseMusic();
                                } else {
                                    // 尝试暂停音频
                                    const audio = document.querySelector('audio');
                                    if (audio) audio.pause();
                                }
                                break;
                                
                            case 'NEXT':
                                console.log('>>> [Index] AI 下一首');
                                if (typeof playNext === 'function') {
                                    playNext();
                                } else if (typeof window.playNext === 'function') {
                                    window.playNext();
                                } else {
                                    // 触发下一首按钮
                                    const nextBtn = document.querySelector('.next-btn, .control-btn.next');
                                    if (nextBtn) nextBtn.click();
                                }
                                break;
                                
                            case 'PREV':
                                console.log('>>> [Index] AI 上一首');
                                if (typeof playPrev === 'function') {
                                    playPrev();
                                } else if (typeof window.playPrev === 'function') {
                                    window.playPrev();
                                } else {
                                    // 触发上一首按钮
                                    const prevBtn = document.querySelector('.prev-btn, .control-btn.prev');
                                    if (prevBtn) prevBtn.click();
                                }
                                break;
                                
                            case 'SEARCH':
                                if (command.keyword) {
                                    console.log('>>> [Index] AI 搜索并播放:', command.keyword);
                                    // 搜索并自动播放第一首结果
                                    searchAndPlayFirst(command.keyword);
                                }
                                break;
                                
                            default:
                                console.warn('>>> [Index] 未知的 AI 指令:', command.action);
                        }
                    });
                    
                    console.log('>>> [Index] AI 控制指令监听器已注册');
                    
                    // 监听 AI 播放器控制指令（从聊天窗口）
                    ipcRenderer.on('ai-player-control', (event, control) => {
                        console.log('>>> [Index] 收到 AI 播放器控制:', control);
                        
                        switch (control.action) {
                            case 'TOGGLE_PLAY':
                                // 切换播放/暂停
                                if (typeof togglePlayPause === 'function') {
                                    togglePlayPause();
                                } else if (typeof window.togglePlayPause === 'function') {
                                    window.togglePlayPause();
                                } else {
                                    // 尝试点击播放按钮
                                    const playBtn = document.querySelector('.play-btn, .control-btn.play, .play-pause-btn');
                                    if (playBtn) playBtn.click();
                                }
                                break;
                            case 'PREV':
                                if (typeof playPrev === 'function') {
                                    playPrev();
                                } else if (typeof window.playPrev === 'function') {
                                    window.playPrev();
                                } else {
                                    const prevBtn = document.querySelector('.prev-btn, .control-btn.prev');
                                    if (prevBtn) prevBtn.click();
                                }
                                break;
                            case 'NEXT':
                                if (typeof playNext === 'function') {
                                    playNext();
                                } else if (typeof window.playNext === 'function') {
                                    window.playNext();
                                } else {
                                    const nextBtn = document.querySelector('.next-btn, .control-btn.next');
                                    if (nextBtn) nextBtn.click();
                                }
                                break;
                        }
                    });
                    
                    // 监听播放状态请求（从 AI 聊天窗口）
                    ipcRenderer.on('request-player-status', () => {
                        console.log('>>> [Index] 收到播放状态请求');
                        // 发送当前播放状态
                        sendPlayerStatusToAI();
                    });
                    
                    // 发送播放状态更新到 AI 聊天窗口
                    function sendPlayerStatusToAI() {
                        // 从播放器状态获取当前播放信息
                        let currentSong = window.currentSong || null;
                        let isPlaying = window.isPlaying || false;
                        
                        // 如果 window 变量未设置，尝试从 window.playerState 获取
                        if (window.playerState && window.playerState.currentSong) {
                            currentSong = window.playerState.currentSong;
                            isPlaying = window.playerState.isPlaying;
                            console.log('>>> [Index] 从 playerState 获取播放状态:', currentSong.name, isPlaying);
                        }
                        
                        const status = {
                            song: currentSong,
                            isPlaying: isPlaying
                        };
                        console.log('>>> [Index] 发送播放状态到 AI:', status);
                        ipcRenderer.send('player-status-update', status);
                    }
                    
                    // 监听播放状态变化（需要在播放器代码中调用）
                    window.updateAIPlayerStatus = function(song, isPlaying) {
                        console.log('>>> [Index] updateAIPlayerStatus 被调用:', song ? song.name : 'null', isPlaying);
                        window.currentSong = song;
                        window.isPlaying = isPlaying;
                        // 同时更新 playerState（如果存在）
                        if (window.playerState) {
                            window.playerState.currentSong = song;
                            window.playerState.isPlaying = isPlaying;
                        }
                        sendPlayerStatusToAI();
                    };
                    
                } else {
                    console.log('>>> [Index] 非 Electron 环境，跳过 AI 指令注册');
                }
            </script>
            </div>
        </main>
    </div>
</body>
</html>