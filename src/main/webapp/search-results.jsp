<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>搜索结果 - 音乐网站</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="referrer" content="no-referrer">
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <link rel="stylesheet" type="text/css" href="static/css/main.css">
    <style type="text/css">
        /* 搜索结果页面样式 */
        .search-page {
            padding: 20px;
            max-width: 1200px;
            margin: 0 auto;
            min-height: 600px;
        }
        
        .search-header {
            margin-top: 30px;
            background-color:radial-gradient(circle, #333 0%, #000 70%, #333 100%);
        }
        
        .search-form {
            display: flex;
            align-items: center;
            margin-bottom: 20px;
            position: relative;
        }
        
        .search-input-large {
            flex: 1;
            height: 48px;
            padding: 0 100px 0 20px;
            font-size: 16px;
            border: 1px solid #d9d9d9;
            border-radius: 24px;
            outline: none;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }
        
        .search-input-large:focus {
            border-color: #1890ff;
            box-shadow: 0 0 0 2px rgba(24, 144, 255, 0.2);
        }
        
        .search-btn {
            position: absolute;
            right: 4px;
            top: 50%;
            transform: translateY(-50%);
            background: #1890ff;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .search-btn:hover {
            background: #40a9ff;
        }
        
        .search-info {
            margin-bottom: 20px;
            font-size: 14px;
            color: #666;
        }
        
        .search-info strong {
            color: #1890ff;
        }
        
        .hot-searches {
            background: radial-gradient(circle, #fff6f6 0%, #ff5c5c 70%, #ff4c4c 100%);
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 20px;
        }
        
        .hot-searches h3 {
            margin-bottom: 12px;
            font-size: 14px;
            color: #333;
            font-weight: 600;
        }
        
        .hot-search-list {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        
        .hot-search-item {
            background: white;
            padding: 6px 14px;
            border-radius: 16px;
            font-size: 12px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 1px solid #d9d9d9;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .hot-search-item:hover {
            background: #1890ff;
            color: white;
            border-color: #1890ff;
            transform: translateY(-2px);
            box-shadow: 0 2px 8px rgba(24, 144, 255, 0.3);
        }
        
        .hot-search-rank {
            width: 18px;
            height: 18px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 10px;
            font-weight: 600;
            color: white;
            flex-shrink: 0;
        }
        
        .hot-search-rank.rank-1 {
            background: linear-gradient(135deg, #ff6b6b 0%, #ff8e8e 100%);
        }
        
        .hot-search-rank.rank-2 {
            background: linear-gradient(135deg, #ffa502 0%, #ffb142 100%);
        }
        
        .hot-search-rank.rank-3 {
            background: linear-gradient(135deg, #ff9f43 0%, #ffc048 100%);
        }
        
        .hot-search-rank.rank-other {
            background: linear-gradient(135deg, #a5b1c2 0%, #c8d6e5 100%);
        }
        
        .hot-search-score {
            font-size: 10px;
            color: #ff6b6b;
            font-weight: 500;
        }
        
        .hot-search-item:hover .hot-search-score {
            color: white;
        }
        
        .search-tabs {
            display: flex;
            margin-bottom: 20px;
            border-bottom: 1px solid #f0f0f0;
            padding-bottom: 8px;
        }
        
        .search-tab {
            padding: 8px 20px;
            cursor: pointer;
            font-size: 14px;
            color: #666;
            border-bottom: 2px solid transparent;
            transition: all 0.3s ease;
            margin-right: 8px;
        }
        
        .search-tab.active {
            color: #1890ff;
            border-bottom-color: #1890ff;
        }
        
        .search-results {
            margin-bottom: 30px;
        }
        
        .no-results {
            text-align: center;
            padding: 40px 0;
            color: #999;
        }
        
        .no-results h3 {
            margin-bottom: 8px;
            font-size: 16px;
            color: #333;
        }
        
        .no-results p {
            margin-bottom: 16px;
            font-size: 14px;
        }
        
        /* 搜索建议样式 */
        .search-suggestions {
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            background: white;
            border: 1px solid #d9d9d9;
            border-radius: 0 0 8px 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            z-index: 1000;
            max-height: 250px;
            overflow-y: auto;
            margin-top: 2px;
        }
        
        .suggestion-item {
            padding: 10px 16px;
            cursor: pointer;
            transition: background-color 0.2s ease;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .suggestion-item:hover {
            background-color: #f5f5f5;
        }
        
        .suggestion-type {
            font-size: 14px;
            width: 16px;
        }
        
        .suggestion-name {
            flex: 1;
            font-size: 14px;
            color: #333;
        }
        
        .suggestion-artists {
            font-size: 12px;
            color: #999;
        }
        
        /* 歌单网格样式 */
        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 16px;
        }
        
        /* 歌单卡片样式 */
        .playlist-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .playlist-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .playlist-cover {
            width: 100%;
            padding-top: 100%;
            position: relative;
            background: #f5f5f5;
            overflow: hidden;
        }
        
        .playlist-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .playlist-card:hover .playlist-cover img {
            transform: scale(1.05);
        }
        
        .playlist-info {
            padding: 12px;
        }
        
        .playlist-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: color 0.3s ease;
        }
        
        .playlist-card:hover .playlist-title {
            color: #667eea;
        }
        
        .playlist-desc {
            font-size: 12px;
            color: #999;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .playlist-stats {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12px;
            color: #666;
        }
        
        .playlist-stats span {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 专辑网格样式 */
        .album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 16px;
        }
        
        /* 专辑卡片样式 */
        .album-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .album-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .album-cover {
            width: 100%;
            padding-top: 100%;
            position: relative;
            background: #f5f5f5;
            overflow: hidden;
        }
        
        .album-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .album-card:hover .album-cover img {
            transform: scale(1.05);
        }
        
        .album-info {
            padding: 12px;
        }
        
        .album-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: color 0.3s ease;
        }
        
        .album-card:hover .album-title {
            color: #667eea;
        }
        
        .album-artist {
            font-size: 12px;
            color: #999;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .album-stats {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12px;
            color: #666;
        }
        
        .album-stats span {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 歌手网格样式 */
        .artist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
            gap: 20px;
        }
        
        /* 歌手卡片样式 */
        .artist-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            text-align: center;
        }
        
        .artist-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .artist-cover {
            width: 100%;
            padding-top: 100%;
            position: relative;
            background: #f5f5f5;
            overflow: hidden;
        }
        
        .artist-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .artist-card:hover .artist-cover img {
            transform: scale(1.05);
        }
        
        .artist-info {
            padding: 12px;
        }
        
        .artist-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: color 0.3s ease;
        }
        
        .artist-card:hover .artist-name {
            color: #667eea;
        }
        
        .album-count {
            font-size: 12px;
            color: #999;
            margin-bottom: 4px;
        }
        
        .mv-count {
            font-size: 12px;
            color: #999;
        }
        
        /* 用户网格样式 */
        .user-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        /* 用户卡片样式 */
        .user-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            text-align: center;
        }
        
        .user-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .user-avatar {
            width: 80px;
            height: 80px;
            margin: 20px auto 12px;
            border-radius: 50%;
            overflow: hidden;
            background: #f5f5f5;
        }
        
        .user-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .user-card:hover .user-avatar img {
            transform: scale(1.1);
        }
        
        .user-info {
            padding: 0 16px 16px;
        }
        
        .user-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: color 0.3s ease;
        }
        
        .user-card:hover .user-name {
            color: #667eea;
        }
        
        .user-signature {
            font-size: 12px;
            color: #999;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            min-height: 18px;
        }
        
        .user-stats {
            display: flex;
            justify-content: center;
            gap: 16px;
            font-size: 12px;
            color: #666;
        }
        
        .user-stats span {
            display: flex;
            align-items: center;
            gap: 4px;
        }

        /* MV网格样式 */
        .mv-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }

        /* MV卡片样式 */
        .mv-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }

        .mv-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }

        .mv-cover {
            width: 100%;
            padding-top: 56.25%;
            position: relative;
            background: #f5f5f5;
            overflow: hidden;
        }

        .mv-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .mv-card:hover .mv-cover img {
            transform: scale(1.05);
        }

        .mv-play-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.3);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .mv-card:hover .mv-play-overlay {
            opacity: 1;
        }

        .mv-play-btn {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: rgba(24, 144, 255, 0.9);
            color: white;
            border: none;
            font-size: 20px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .mv-play-btn:hover {
            background: rgba(24, 144, 255, 1);
            transform: scale(1.1);
        }

        .mv-play-count {
            position: absolute;
            top: 8px;
            right: 8px;
            background: rgba(0, 0, 0, 0.6);
            color: white;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 11px;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .mv-info {
            padding: 12px;
        }

        .mv-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: color 0.3s ease;
        }

        .mv-card:hover .mv-title {
            color: #667eea;
        }

        .mv-artist {
            font-size: 12px;
            color: #999;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .mv-duration {
            font-size: 11px;
            color: #999;
        }
        
        /* B站视频网格样式 */
        .bili-video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .bili-video-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            position: relative;
        }
        
        .bili-video-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.12);
        }
        
        .bili-video-cover {
            position: relative;
            width: 100%;
            padding-top: 56.25%;
            overflow: hidden;
        }
        
        .bili-video-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .bili-video-card:hover .bili-video-cover img {
            transform: scale(1.05);
        }
        
        .bili-video-duration {
            position: absolute;
            bottom: 8px;
            right: 8px;
            background: rgba(0,0,0,0.7);
            color: white;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 12px;
        }
        
        .bili-video-stats {
            position: absolute;
            bottom: 8px;
            left: 8px;
            display: flex;
            gap: 12px;
            font-size: 12px;
            color: white;
            text-shadow: 0 1px 2px rgba(0,0,0,0.5);
        }
        
        .bili-play-overlay {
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
        
        .bili-video-card:hover .bili-play-overlay {
            opacity: 1;
        }
        
        .bili-play-overlay i {
            font-size: 48px;
            color: white;
            text-shadow: 0 2px 10px rgba(0,0,0,0.3);
        }
        
        .bili-video-info {
            padding: 12px;
        }
        
        .bili-video-title {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin: 0 0 6px 0;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            line-height: 1.4;
        }
        
        .bili-video-author {
            font-size: 12px;
            color: #999;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .bili-source-badge {
            position: absolute;
            top: 8px;
            left: 8px;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 500;
            z-index: 2;
            background: linear-gradient(135deg, #fb7299 0%, #ff9eb5 100%);
            color: white;
        }
        
        .bili-pagination {
            text-align: center;
            padding: 20px;
        }
        
        .bili-result-info {
            color: #666;
            font-size: 14px;
        }
        
        /* B站播放器覆盖层 */
        .bili-player-overlay {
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
        
        .bili-player-content {
            width: 100%;
            max-width: 1000px;
            position: relative;
        }
        
        .bili-player-close {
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
        
        .bili-player-close:hover {
            background: rgba(255,255,255,0.1);
        }
        
        .bili-player-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 16px;
            padding: 0 10px;
        }
        
        .bili-player-header h3 {
            color: white;
            font-size: 18px;
            margin: 0;
            flex: 1;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .bili-player-source {
            color: #fb7299;
            font-size: 12px;
            padding: 4px 12px;
            background: rgba(251,114,153,0.2);
            border-radius: 12px;
            margin-left: 12px;
        }
        
        .bili-player-frame-wrap {
            position: relative;
            width: 100%;
            padding-top: 56.25%;
            background: #000;
            border-radius: 12px;
            overflow: hidden;
        }
        
        .bili-player-iframe {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            border: none;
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
        
        /* 歌曲列表样式 */
        .song-item-detail {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            border-bottom: 1px solid #f0f0f0;
            cursor: pointer;
            transition: all 0.3s ease;
            background: white;
            border-radius: 8px;
            margin-bottom: 8px;
        }
        
        .song-item-detail:hover {
            background: linear-gradient(135deg, #f5f7fa 0%, #e8ecf3 100%);
            transform: translateX(4px);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
        }
        
        .song-item-detail .col-1 {
            width: 60px;
            text-align: center;
            font-size: 14px;
            color: #999;
            position: relative;
            font-weight: 500;
        }
        
        .song-item-detail .play-icon {
            display: none;
            position: absolute;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            color: #667eea;
            font-size: 16px;
            animation: pulse 1.5s infinite;
        }
        
        @keyframes pulse {
            0%, 100% {
                transform: translate(-50%, -50%) scale(1);
            }
            50% {
                transform: translate(-50%, -50%) scale(1.1);
            }
        }
        
        .song-item-detail:hover .play-icon {
            display: block;
        }
        
        .song-item-detail .col-2 {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .song-item-cover {
            width: 48px;
            height: 48px;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 6px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease;
        }
        
        .song-item-detail:hover .song-item-cover {
            transform: scale(1.1);
        }
        
        .song-item-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-item-info {
            flex: 1;
        }
        
        .song-item-title {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            font-weight: 500;
            transition: color 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .song-item-detail:hover .song-item-title {
            color: #667eea;
        }
        
        /* VIP标识样式 */
        .song-vip-badge {
            display: inline-block;
            padding: 2px 8px;
            font-size: 10px;
            font-weight: 600;
            color: white;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            border-radius: 4px;
            animation: vipPulse 2s ease-in-out infinite;
        }
        
        @keyframes vipPulse {
            0%, 100% {
                box-shadow: 0 0 0 0 rgba(240, 147, 251, 0.3);
            }
            50% {
                box-shadow: 0 0 8px rgba(240, 147, 251, 0.6);
            }
        }
        
        /* 音质标识样式 */
        .song-quality-badge {
            display: inline-block;
            padding: 2px 8px;
            font-size: 10px;
            font-weight: 600;
            color: white;
            border-radius: 4px;
            margin-left: 4px;
        }
        
        .song-quality-badge.quality-hr {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .song-quality-badge.quality-sq {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        
        .song-quality-badge.quality-h {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        
        .song-quality-badge.quality-m {
            background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
        }
        
        .song-quality-badge.quality-l {
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
        }
        
        .song-item-artist {
            font-size: 12px;
            color: #999;
        }
        
        /* 歌词搜索结果样式 */
        .lyric-section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 2px solid #1890ff;
            display: inline-block;
        }
        
        /* 歌词搜索 - 列表布局 */
        .lyric-song-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .lyric-song-item {
            display: flex;
            align-items: flex-start;
            gap: 16px;
            background: white;
            border-radius: 8px;
            padding: 16px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }

        .lyric-song-item:hover {
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }

        .lyric-song-cover {
            width: 80px;
            height: 80px;
            flex-shrink: 0;
            border-radius: 4px;
            overflow: hidden;
            background: #f5f5f5;
        }
        
        .lyric-song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .lyric-song-info {
            flex: 1;
            min-width: 0;
        }

        .lyric-song-name {
            font-size: 16px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .lyric-song-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .lyric-preview {
            margin-top: 8px;
            padding: 8px 12px;
            background: #f0f7ff;
            border-left: 3px solid #1890ff;
            border-radius: 4px;
            font-size: 13px;
            color: #555;
            font-style: italic;
            line-height: 1.5;
        }

        /* 【新样式】歌词搜索结果显示 - 网易云官方风格 */
        .lyric-search-section {
            background: #fff;
            border-radius: 8px;
        }

        .lyric-search-list {
            display: flex;
            flex-direction: column;
        }

        .lyric-search-item {
            border-bottom: 1px solid #f0f0f0;
            padding: 16px 0;
        }

        .lyric-search-item:last-child {
            border-bottom: none;
        }

        /* 歌曲信息行 */
        .lyric-song-header {
            display: flex;
            align-items: center;
            gap: 12px;
            cursor: pointer;
            padding: 0 16px;
            margin-bottom: 12px;
        }

        .lyric-song-header:hover .lyric-song-title {
            color: #1890ff;
        }

        .lyric-song-icon {
            width: 24px;
            height: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #999;
            font-size: 12px;
        }

        .lyric-song-title {
            font-size: 14px;
            color: #333;
            font-weight: 500;
            flex-shrink: 0;
        }

        .lyric-song-meta {
            font-size: 13px;
            color: #999;
            flex: 1;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .lyric-song-duration {
            font-size: 13px;
            color: #999;
            flex-shrink: 0;
        }

        /* 歌词内容区域 */
        .lyric-text-container {
            padding: 0 16px 0 52px;
        }

        .lyric-text-lines {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .lyric-text-line {
            font-size: 14px;
            color: #666;
            line-height: 1.8;
        }

        .lyric-text-more {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-top: 6px;
        }

        .lyric-text-toggle {
            margin-top: 8px;
            padding: 4px 0;
            background: transparent;
            border: none;
            color: #666;
            font-size: 13px;
            cursor: pointer;
            text-align: left;
            transition: color 0.2s;
        }

        .lyric-text-toggle:hover {
            color: #1890ff;
        }

        .lyric-text-toggle:disabled {
            color: #999;
            cursor: not-allowed;
        }

        /* 完整歌词显示 */
        .lyric-full-content {
            margin-top: 8px;
        }

        .lyric-full-lines {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .lyric-loading {
            color: #999;
            font-size: 13px;
            padding: 10px 0;
        }

        .lyric-no-content {
            color: #999;
            font-size: 13px;
            padding: 10px 0;
            font-style: italic;
        }

        .lyric-fragment-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .lyric-fragment-item {
            background: white;
            border-radius: 8px;
            padding: 16px 20px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            border-left: 4px solid #1890ff;
        }
        
        .lyric-fragment-item:hover {
            transform: translateX(4px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .lyric-fragment-text {
            font-size: 15px;
            color: #333;
            line-height: 1.6;
            margin-bottom: 8px;
            font-style: italic;
        }
        
        .lyric-fragment-song {
            font-size: 13px;
            color: #666;
        }
        
        .lyric-artist-list {
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
        }
        
        .lyric-artist-item {
            display: flex;
            align-items: center;
            gap: 12px;
            background: white;
            border-radius: 8px;
            padding: 12px 16px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .lyric-artist-item:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
        }
        
        .lyric-artist-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .lyric-artist-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .lyric-artist-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
        }

        /* 综合搜索结果样式 */
        .composite-section {
            margin-bottom: 30px;
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06);
        }

        .best-match-artist {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
            color: white;
        }

        .best-match-artist:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(102, 126, 234, 0.4);
        }

        .best-match-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            overflow: hidden;
            border: 3px solid rgba(255, 255, 255, 0.3);
        }

        .best-match-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .best-match-info {
            flex: 1;
        }

        .best-match-name {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 4px;
        }

        .best-match-type {
            font-size: 13px;
            opacity: 0.9;
        }

        .view-more {
            text-align: center;
            padding: 12px;
            color: #1890ff;
            cursor: pointer;
            font-size: 14px;
            border-top: 1px solid #f0f0f0;
            margin-top: 12px;
            transition: all 0.3s ease;
        }

        .view-more:hover {
            background: #f0f7ff;
        }

        .song-item-detail .col-3 {
            width: 140px;
            font-size: 13px;
            color: #666;
            font-weight: 400;
        }
        
        .song-item-detail .col-4 {
            width: 80px;
            font-size: 13px;
            color: #999;
            text-align: right;
            font-weight: 400;
        }

        .song-item-detail .col-5 {
            width: 50px;
            text-align: center;
        }

        .song-actions {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .song-action-btn {
            background: none;
            border: none;
            font-size: 18px;
            cursor: pointer;
            padding: 6px;
            border-radius: 50%;
            transition: all 0.3s ease;
            opacity: 0.6;
        }

        .song-item-detail:hover .song-action-btn {
            opacity: 1;
        }

        .song-action-btn:hover {
            background: rgba(102, 126, 234, 0.1);
            transform: scale(1.1);
        }

        .song-action-btn.play-btn {
            color: #667eea;
            font-size: 16px;
        }

        .song-action-btn.play-btn:hover {
            background: rgba(102, 126, 234, 0.15);
            color: #5a67d8;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .search-page {
                padding: 12px;
            }
            
            .search-input-large {
                height: 44px;
                font-size: 14px;
                padding: 0 80px 0 16px;
            }
            
            .search-btn {
                padding: 6px 16px;
                font-size: 12px;
            }
            
            .search-tabs {
                overflow-x: auto;
                white-space: nowrap;
                padding-bottom: 4px;
            }
            
            .search-tab {
                padding: 8px 12px;
                font-size: 13px;
            }
            
            .playlist-grid {
                grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
                gap: 12px;
            }
            
            .album-grid {
                grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
                gap: 12px;
            }
            
            .artist-grid {
                grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));
                gap: 12px;
            }
            
            .user-grid {
                grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
                gap: 12px;
            }
            
            .song-item-detail {
                flex-wrap: wrap;
                gap: 8px;
            }
            
            .song-item-detail .col-1 {
                width: 40px;
            }
            
            .song-item-detail .col-3,
            .song-item-detail .col-4 {
                display: none;
            }
        }
    </style>
  <!-- 引入外部 JS 文件 -->
    <script src="${pageContext.request.contextPath}/static/js/search-result.js"></script>
</head>
<body>
    <div class="container">
        
    <!-- 主内容区 -->
    <main class="main-content">
            
    <!-- 页面特定内容 -->
    <div class="content-area">
        <div class="search-header">
            <!-- 搜索表单 -->
            <div class="search-form">
                <input type="text" id="search-input" class="search-input-large" placeholder="搜索歌曲、歌手、专辑、歌单..." value="${param.keywords}">
                <button class="search-btn" onclick="performSearch()">搜索</button>
                <div id="search-suggestions" class="search-suggestions" style="display: none;"></div>
            </div>
            
            <!-- 热门搜索 -->
            <div class="hot-searches" id="hot-searches">
                <h3>热门搜索</h3>
                <div class="hot-search-list" id="hot-search-list">
                    <!-- 热门搜索项将通过JavaScript动态生成 -->
                </div>
            </div>
        </div>
        
        <!-- 搜索信息 -->
        <div class="search-info" id="search-info">
            <!-- 搜索信息将通过JavaScript动态生成 -->
        </div>
        
        <!-- 搜索标签 -->
        <div class="search-tabs">
            <div class="search-tab active" data-type="1018" onclick="switchTab(1018)">综合</div>
            <div class="search-tab" data-type="1" onclick="switchTab(1)">单曲</div>
            <div class="search-tab" data-type="10" onclick="switchTab(10)">专辑</div>
            <div class="search-tab" data-type="100" onclick="switchTab(100)">歌手</div>
            <div class="search-tab" data-type="1000" onclick="switchTab(1000)">歌单</div>
            <div class="search-tab" data-type="1004" onclick="switchTab(1004)">MV</div>
            <div class="search-tab" data-type="1014" onclick="switchTab(1014)">视频</div>
            <div class="search-tab" data-type="1002" onclick="switchTab(1002)">用户</div>
            <div class="search-tab" data-type="lyric" onclick="switchTab('lyric')">歌词</div>
        </div>
        
        <!-- 搜索结果 -->
        <div class="search-results" id="search-results">
            <!-- 搜索结果将通过JavaScript动态生成 -->
            <div class="no-results">
                <h3>请输入关键词进行搜索</h3>
                <p>您可以搜索歌曲、歌手、专辑、歌单等内容</p>
            </div>
        </div>
    </div>
    
    <!-- B站视频播放器覆盖层 -->
    <div id="bili-player-overlay" class="bili-player-overlay">
        <div id="bili-player-content" class="bili-player-content"></div>
    </div>

            </div>
        </main>
    </div>
</body>
</html>