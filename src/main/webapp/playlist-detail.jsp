<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌单详情 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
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
        
        /* 左侧导航栏 */
        .sidebar {
            width: 240px;
            background-color: #fff;
            border-right: 1px solid #e5e7eb;
            padding: 20px 0;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 100;
        }
        
        .logo {
            padding: 0 24px 20px;
            font-size: 24px;
            font-weight: bold;
            color: #1890ff;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .logo::before {
            content: "🎵";
            font-size: 28px;
        }
        
        .nav-menu {
            list-style: none;
        }
        
        .nav-item {
            margin-bottom: 8px;
        }
        
        .nav-link {
            display: flex;
            align-items: center;
            padding: 12px 24px;
            color: #666;
            text-decoration: none;
            transition: all 0.3s;
            border-left: 3px solid transparent;
        }
        
        .nav-link:hover {
            background-color: #f0f9ff;
            color: #1890ff;
            border-left-color: #1890ff;
        }
        
        .nav-link.active {
            background-color: #e6f7ff;
            color: #1890ff;
            border-left-color: #1890ff;
        }
        
        .nav-icon {
            margin-right: 12px;
            font-size: 18px;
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
        
        /* 顶部栏 */
        .top-bar {
            background-color: #fff;
            border-bottom: 1px solid #e5e7eb;
            padding: 16px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            top: 0;
            z-index: 50;
        }
        
        .logo-mobile {
            font-size: 20px;
            font-weight: bold;
            color: #1890ff;
            display: none;
        }
        
        .search-container {
            flex: 1;
            max-width: 600px;
            margin: 0 40px;
        }
        
        .search-input {
            width: 100%;
            padding: 10px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 20px;
            font-size: 14px;
            outline: none;
            transition: all 0.3s;
        }
        
        .search-input:focus {
            border-color: #1890ff;
            box-shadow: 0 0 0 2px rgba(24, 144, 255, 0.2);
        }
        
        .user-actions {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .login-btn {
            padding: 8px 16px;
            border: 1px solid #1890ff;
            border-radius: 16px;
            background-color: #fff;
            color: #1890ff;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .login-btn:hover {
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 内容区域 */
        .content-area {
            flex: 1;
            padding: 24px;
            margin-left: 240px;
            overflow-y: auto;
        }
        
        /* 歌单详情头部 */
        .playlist-header-container {
            display: flex;
            gap: 24px;
            margin: 30px 0;
        }
        
        .playlist-header {
            background: linear-gradient(135deg, #cfd4e8 0%, #e54444 100%);
            border-radius: 12px;
            padding: 40px;
            flex: 1;
            display: flex;
            align-items: flex-start;
            gap: 32px;
            color: #fff;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            min-width: 0;
        }
        
        .playlist-cover-large {
            width: 200px;
            height: 200px;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.3);
            flex-shrink: 0;
        }
        
        .playlist-cover-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .playlist-info-detail {
            flex: 1;
        }
        
        .playlist-title-detail {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 16px;
            line-height: 1.2;
        }
        
        .playlist-meta {
            display: flex;
            align-items: center;
            gap: 20px;
            margin-bottom: 24px;
            font-size: 14px;
            opacity: 0.9;
        }
        
        .playlist-creator {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .creator-avatar {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            overflow: hidden;
        }
        
        .creator-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .playlist-stats-detail {
            display: flex;
            align-items: center;
            gap: 20px;
            font-size: 14px;
            opacity: 0.9;
        }
        
        .playlist-description {
            background-color: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 8px;
            padding: 16px;
            margin-top: 20px;
            font-size: 14px;
            line-height: 1.5;
        }
        
        .playlist-actions {
            margin-top: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .action-btn {
            padding: 10px 24px;
            border: none;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .action-btn.primary {
            background-color: #1890ff;
            color: #fff;
        }
        
        .action-btn.primary:hover {
            background-color: #40a9ff;
            transform: translateY(-2px);
        }
        
        .action-btn.secondary {
            background-color: rgba(255, 255, 255, 0.2);
            color: #fff;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .action-btn.secondary:hover {
            background-color: rgba(255, 255, 255, 0.3);
            transform: translateY(-2px);
        }
        
        /* 歌曲列表 */
        .song-list-container {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .list-header {
            display: flex;
            align-items: center;
            padding-bottom: 16px;
            border-bottom: 1px solid #f0f0f0;
            margin-bottom: 16px;
            font-size: 14px;
            color: #999;
        }
        
        .list-header .col-1 {
            width: 60px;
            text-align: center;
        }
        
        .list-header .col-2 {
            flex: 1;
        }
        
        .list-header .col-3 {
            width: 120px;
            text-align: center;
        }
        
        .list-header .col-4 {
            width: 100px;
            text-align: center;
        }
        
        .song-item-detail {
            display: flex;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid #f8f9fa;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .song-item-detail:hover {
            background-color: #f8f9fa;
        }
        
        .song-item-detail .col-1 {
            width: 60px;
            text-align: center;
            font-size: 14px;
            color: #999;
        }
        
        .song-item-detail .col-2 {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .song-item-cover {
            width: 40px;
            height: 40px;
            border-radius: 4px;
            overflow: hidden;
            flex-shrink: 0;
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
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
        }
        
        .song-item-artist {
            font-size: 12px;
            color: #999;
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
        
        .song-item-detail .col-3 {
            width: 120px;
            text-align: center;
            font-size: 12px;
            color: #999;
        }
        
        .song-item-detail .col-4 {
            width: 100px;
            text-align: center;
            font-size: 12px;
            color: #999;
        }
        
        .song-item-detail .col-5 {
            width: 120px;
            text-align: center;
            font-size: 12px;
        }
        
        .add-to-playlist-btn {
            background: none;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            padding: 4px 12px;
            font-size: 12px;
            cursor: pointer;
            color: #666;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        
        .add-to-playlist-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .play-icon {
            display: none;
            width: 20px;
            height: 20px;
            background-color: #1890ff;
            border-radius: 50%;
            align-items: center;
            justify-content: center;
            color: #fff;
            font-size: 10px;
            margin: 0 auto;
            cursor: pointer;
            transition: background-color 0.3s;
        }
        
        .song-item-detail:hover .play-icon {
            display: flex;
        }
        
        .play-icon:hover {
            background-color: #40a9ff;
        }
        
        .song-info-area {
            cursor: pointer;
        }
        
        .song-item-detail:hover .col-1 {
            color: transparent;
        }
        
        /* 相关推荐 */
        .related-playlists {
            background-color: #fff;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            flex: 1 0 250px;
            display: flex;
            flex-direction: column;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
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
        
        .more-btn:hover {
            text-decoration: underline;
        }
        
        /* 歌单评论 */
        .playlist-comments {
            background-color: #fff;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            margin-top: 24px;
        }
        
        .hot-comments-section,
        .new-comments-section {
            margin-bottom: 32px;
        }
        
        .hot-comments-section:last-child,
        .new-comments-section:last-child {
            margin-bottom: 0;
        }
        
        .hot-comments-title,
        .new-comments-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 2px solid #f0f0f0;
        }
        
        .comments-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .comment-item {
            display: flex;
            gap: 12px;
            padding: 16px;
            border-radius: 8px;
            background-color: #f8f9fa;
            transition: background-color 0.3s ease;
        }
        
        .comment-item:hover {
            background-color: #f0f2f5;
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
        
        .comment-content {
            flex: 1;
        }
        
        .comment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 8px;
        }
        
        .comment-user {
            font-size: 14px;
            font-weight: 600;
            color: #333;
        }
        
        .comment-time {
            font-size: 12px;
            color: #999;
        }
        
        .comment-text {
            font-size: 14px;
            color: #666;
            line-height: 1.6;
            margin-bottom: 8px;
        }
        
        .comment-actions {
            display: flex;
            gap: 16px;
        }
        
        .comment-likes,
        .comment-reply {
            font-size: 12px;
            color: #999;
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .comment-likes:hover,
        .comment-reply:hover {
            color: #1890ff;
        }
        
        /* 评论输入框 */
        .comment-input-section {
            margin-bottom: 24px;
            padding: 16px;
            background-color: #fff;
            border-radius: 8px;
        }
        
        .comment-textarea {
            width: 100%;
            min-height: 80px;
            padding: 12px;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            font-size: 14px;
            font-family: inherit;
            resize: vertical;
            outline: none;
            transition: border-color 0.3s ease;
        }
        
        .comment-textarea:focus {
            border-color: #1890ff;
        }
        
        .comment-input-actions {
            display: flex;
            justify-content: flex-end;
            margin-top: 12px;
        }
        
        .comment-submit-btn {
            padding: 8px 24px;
            background-color: #1890ff;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .comment-submit-btn:hover {
            background-color: #40a9ff;
        }
        
        /* 评论操作按钮 */
        .comment-action-btn {
            padding: 4px 12px;
            background-color: transparent;
            color: #999;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .comment-action-btn:hover {
            color: #1890ff;
            background-color: #e6f7ff;
        }
        
        .comment-action-btn.like-btn.liked {
            color: #ff4d4f;
        }
        
        .comment-action-btn.like-btn.liked:hover {
            background-color: #fff1f0;
        }
        
        /* 回复输入框 */
        .reply-input-container {
            margin-top: 12px;
            padding: 12px;
            background-color: #fafafa;
            border-radius: 8px;
        }
        
        .reply-textarea {
            width: 100%;
            min-height: 60px;
            padding: 8px;
            border: 1px solid #e5e7eb;
            border-radius: 4px;
            font-size: 13px;
            font-family: inherit;
            resize: vertical;
            outline: none;
            transition: border-color 0.3s ease;
        }
        
        .reply-textarea:focus {
            border-color: #1890ff;
        }
        
        .reply-buttons {
            display: flex;
            gap: 8px;
            margin-top: 8px;
            justify-content: flex-end;
        }
        
        .reply-submit-btn {
            padding: 6px 16px;
            background-color: #1890ff;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-submit-btn:hover {
            background-color: #40a9ff;
        }
        
        .reply-cancel-btn {
            padding: 6px 16px;
            background-color: #f5f5f5;
            color: #666;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-cancel-btn:hover {
            background-color: #e8e8e8;
        }
        
        /* 楼层评论 */
        .floor-comments {
            margin-top: 12px;
            padding-left: 52px;
            background-color: #fafafa;
            border-radius: 8px;
            padding: 12px;
        }
        
        .floor-comments-loading {
            text-align: center;
            padding: 12px;
            color: #999;
            font-size: 14px;
        }
        
        .floor-comment-item {
            display: flex;
            gap: 10px;
            padding: 10px 0;
            border-bottom: 1px solid #e8e8e8;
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
        }
        
        .floor-comment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 6px;
        }
        
        .floor-comment-user {
            font-size: 13px;
            font-weight: 600;
            color: #333;
        }
        
        .floor-comment-time {
            font-size: 11px;
            color: #999;
        }
        
        .floor-comment-text {
            font-size: 13px;
            color: #666;
            line-height: 1.5;
            margin-bottom: 6px;
        }
        
        .floor-comment-actions {
            display: flex;
            gap: 12px;
        }
        
        .floor-comment-likes {
            font-size: 11px;
            color: #999;
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .floor-comment-likes:hover {
            color: #1890ff;
        }
        
        /* 分页控件 */
        .pagination-container {
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #e8e8e8;
        }
        
        .pagination {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 16px;
        }
        
        .pagination-btn {
            padding: 8px 20px;
            background-color: #fff;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            color: #333;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .pagination-btn:hover:not(:disabled) {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .pagination-btn:disabled {
            background-color: #f5f5f5;
            color: #d9d9d9;
            cursor: not-allowed;
        }
        
        .pagination-info {
            font-size: 14px;
            color: #666;
        }
        
        .pagination-info span {
            font-weight: 600;
            color: #333;
        }
        
        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
            gap: 16px;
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
        
        /* 播放控制栏 */
        .player-bar {
            background-color: #fff;
            border-top: 1px solid #e5e7eb;
            padding: 12px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: fixed;
            /* bottom: 0; */
            /* left: 240px; */
            right: 0;
            z-index: 1000;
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
            min-width: 150px;
        }
        
        .player-song-title {
            font-size: 14px;
            font-weight: 600;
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
            width: 32px;
            height: 32px;
            border: none;
            background: none;
            font-size: 16px;
            cursor: pointer;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s;
        }
        
        .player-btn:hover {
            background-color: #f0f0f0;
        }
        
        .player-btn.play {
            width: 40px;
            height: 40px;
            font-size: 18px;
            background-color: #1890ff;
            color: #fff;
        }
        
        .player-btn.play:hover {
            background-color: #40a9ff;
        }
        
        .player-btn.play.playing {
            background-color: #1890ff;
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
            min-width: 45px;
            text-align: center;
        }
        
        .progress-bar {
            flex: 1;
            height: 4px;
            background-color: #f0f0f0;
            border-radius: 2px;
            cursor: pointer;
            position: relative;
        }
        
        .progress-fill {
            height: 100%;
            background-color: #1890ff;
            border-radius: 2px;
            transition: width 0.1s linear;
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
            background-color: #f0f0f0;
            border-radius: 2px;
            cursor: pointer;
        }
        
        .volume-fill {
            height: 100%;
            background-color: #1890ff;
            border-radius: 2px;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .sidebar {
                width: 64px;
            }
            
            .nav-text {
                display: none;
            }
            
            .main-content {
                margin-left: 64px;
            }
            
            .player-bar {
                left: 64px;
                padding: 8px 16px;
            }
            
            .search-container {
                margin: 0 20px;
            }
            
            .logo {
                justify-content: center;
                padding: 0 12px 20px;
            }
            
            .logo::after {
                display: none;
            }
            
            .playlist-header {
                flex-direction: column;
                align-items: center;
                text-align: center;
                padding: 32px 24px;
            }
            
            .playlist-cover-large {
                width: 160px;
                height: 160px;
            }
            
            .playlist-title-detail {
                font-size: 24px;
            }
            
            .list-header .col-3,
            .list-header .col-4,
            .list-header .col-5,
            .song-item-detail .col-3,
            .song-item-detail .col-4,
            .song-item-detail .col-5 {
                display: none;
            }
        }
        
        @media (max-width: 480px) {
            .sidebar {
                transform: translateX(-100%);
                transition: transform 0.3s;
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .player-bar {
                left: 0;
            }
            
            .logo-mobile {
                display: block;
            }
            
            .search-container {
                margin: 0 12px;
            }
            
            .playlist-header {
                padding: 24px 16px;
            }
            
            .playlist-title-detail {
                font-size: 20px;
            }
            
            .playlist-meta,
            .playlist-stats-detail {
                flex-direction: column;
                align-items: flex-start;
                gap: 8px;
            }
        }
    </style>
</head>
<body>
    <audio id="audio-player" preload="auto"></audio>
    <div class="container">
        
        <!-- 主内容区 -->
        <main class="main-content">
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
            <section class="content-area">
                <!-- 歌单详情头部区域 -->
                <div class="playlist-header-container">
                    <!-- 歌单详情头部 -->
                    <div class="playlist-header" id="playlist-header">
                        <!-- 歌单详情将通过JavaScript动态生成 -->
                        <div style="text-align: center; padding: 40px; color: #fff;">
                            <div class="playlist-cover-large">
                                <img src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20loading%20animation%2C%20high%20quality&image_size=square" alt="加载中">
                            </div>
                            <h1 style="margin-top: 20px;">加载中...</h1>
                        </div>
                    </div>
                    
                    <!-- 相关推荐 -->
                    <div class="related-playlists">
                        <div class="section-header">
                            <h2 class="section-title">相关推荐</h2>
                            <a href="playlist.jsp" class="more-btn">
                                更多
                                <span>→</span>
                            </a>
                        </div>
                        <div class="playlist-grid" id="related-playlists">
                            <!-- 相关推荐将通过JavaScript动态生成 -->
                            <div style="text-align: center; padding: 40px; color: #999; grid-column: 1 / -1;">
                                加载中...
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 歌曲列表 -->
                <div class="song-list-container">
                    <div class="list-header">
                        <div class="col-1">序号</div>
                        <div class="col-2">歌曲</div>
                        <div class="col-3">歌手</div>
                        <div class="col-4">时长</div>
                        <div class="col-5">操作</div>
                    </div>
                    <div id="song-list">
                        <!-- 歌曲列表将通过JavaScript动态生成 -->
                        <div style="text-align: center; padding: 40px; color: #999;">
                            加载中...
                        </div>
                    </div>
                    
                    <!-- 歌曲分页控件 -->
                    <div class="pagination-container" id="song-pagination-container" style="display: none;">
                        <div class="pagination">
                            <button class="pagination-btn" id="song-prev-page" onclick="changeSongPage(-1)">上一页</button>
                            <div class="pagination-info">
                                <span id="song-current-page">1</span> / <span id="song-total-pages">1</span>
                            </div>
                            <button class="pagination-btn" id="song-next-page" onclick="changeSongPage(1)">下一页</button>
                        </div>
                    </div>
                </div>
                
                <!-- 歌单评论 -->
                <div class="playlist-comments" id="playlist-comments">
                    <div class="section-header">
                        <h2 class="section-title">歌单评论</h2>
                    </div>
                    
                    <!-- 热门评论 -->
                    <div class="hot-comments-section">
                        <h3 class="hot-comments-title">热门评论</h3>
                        <div id="hot-comments-list">
                            <!-- 热门评论将通过JavaScript动态生成 -->
                            <div style="text-align: center; padding: 20px; color: #999;">
                                加载中...
                            </div>
                        </div>
                    </div>
                    
                    <!-- 最新评论 -->
                    <div class="new-comments-section">
                        <h3 class="new-comments-title">最新评论 <span id="comment-total-count" style="font-size: 14px; color: #999; font-weight: normal;"></span></h3>
                        
                        <!-- 发送评论 -->
                        <div class="comment-input-section">
                            <textarea class="comment-textarea" id="comment-textarea" placeholder="写下你的评论..."></textarea>
                            <div class="comment-input-actions">
                                <button class="comment-submit-btn" onclick="submitComment()">发送评论</button>
                            </div>
                        </div>
                        
                        <div id="comments-list">
                            <!-- 评论列表将通过JavaScript动态生成 -->
                            <div style="text-align: center; padding: 40px; color: #999;">
                                加载中...
                            </div>
                        </div>
                        
                        <!-- 分页控件 -->
                        <div class="pagination-container" id="pagination-container" style="display: none;">
                            <div class="pagination">
                                <button class="pagination-btn" id="prev-page" onclick="changePage(-1)">上一页</button>
                                <div class="pagination-info">
                                    <span id="current-page">1</span> / <span id="total-pages">1</span>
                                </div>
                                <button class="pagination-btn" id="next-page" onclick="changePage(1)">下一页</button>
                            </div>
                        </div>
                    </div>
                </div>
            </section>
        </main>
    </div>
    
    <script type="text/javascript">
        // 获取URL参数
        function getUrlParam(name) {
            const urlParams = new URLSearchParams(window.location.search);
            return urlParams.get(name);
        }
        

        
        // 获取歌单ID
        const playlistId = getUrlParam('id') || '3778678'; // 默认使用云音乐热歌榜
        
        // 全局歌曲列表
        let globalPlaylistSongs = [];
        
        // 分页状态
        let commentPagination = {
            currentPage: 1,
            pageSize: 20,
            totalComments: 0,
            totalPages: 0
        };
        
        // 歌曲列表分页状态
        let songPagination = {
            currentPage: 1,
            pageSize: 50,
            totalSongs: 0,
            totalPages: 0
        };
        
        // 获取歌单详情
        async function getPlaylistDetail() {
            try {
                const response = await fetch('http://localhost:3000/playlist/detail?id=' + playlistId);
                const data = await response.json();
                
                if (data.code === 200 && data.playlist) {
                    return data.playlist;
                } else {
                    console.error('获取歌单详情失败:', data);
                    return null;
                }
            } catch (error) {
                console.error('网络错误:', error);
                return null;
            }
        }
        
        // 获取歌单所有歌曲
        async function getPlaylistSongs(limit = 50, offset = 0) {
            try {
                const response = await fetch('http://localhost:3000/playlist/track/all?id=' + playlistId + '&limit=' + limit + '&offset=' + offset);
                const data = await response.json();
                
                console.log('歌曲API响应:', data);
                console.log('歌曲总数:', data.total);
                console.log('返回的歌曲数:', data.songs ? data.songs.length : 0);
                
                if (data.code === 200 && data.songs) {
                    // 如果API没有返回total，从歌单详情获取
                    let total = data.total;
                    if (!total) {
                        const playlist = await getPlaylistDetail();
                        if (playlist && playlist.trackIds) {
                            total = playlist.trackIds.length;
                        }
                    }
                    return { songs: data.songs, total: total || data.songs.length };
                } else {
                    console.error('获取歌单歌曲失败:', data);
                    return { songs: [], total: 0 };
                }
            } catch (error) {
                console.error('网络错误:', error);
                return { songs: [], total: 0 };
            }
        }
        
        // 获取相关歌单
        async function getRelatedPlaylists() {
            try {
                const response = await fetch('http://localhost:8083/api/netease/playlist/detail/rcmd/get?id=' + playlistId);
                const data = await response.json();
                console.log('相关歌单API响应:', data);
                console.log('相关歌单完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data && data.data.data && data.data.data.recPlaylist) {
                    console.log('recPlaylist数组:', data.data.data.recPlaylist);
                    console.log('第一个歌单:', JSON.stringify(data.data.data.recPlaylist[0], null, 2));
                    return data.data.data.recPlaylist;
                } else {
                    console.error('获取相关歌单失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取歌单评论
        async function getPlaylistComments(limit = 20, offset = 0) {
            try {
                const response = await fetch('http://localhost:8083/api/netease/comment/playlist?id=' + playlistId + '&limit=' + limit + '&offset=' + offset);
                const data = await response.json();
                console.log('歌单评论API响应:', data);
                console.log('歌单评论data.data:', data.data);
                
                if (data.code === 200 && data.data) {
                    const comments = data.data.comments || [];
                    const total = data.data.total || 0;
                    console.log('歌单评论数组:', comments);
                    console.log('歌单评论总数:', total);
                    return { comments, total };
                } else {
                    console.error('获取歌单评论失败:', data);
                    return { comments: [], total: 0 };
                }
            } catch (error) {
                console.error('网络错误:', error);
                return { comments: [], total: 0 };
            }
        }
        
        // 获取热门评论
        async function getHotComments(limit = 10) {
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment/hot?id=' + playlistId + '&type=2&limit=' + limit;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('热门评论API响应:', data);
                console.log('热门评论data.data:', data.data);
                
                if (data.code === 200 && data.data) {
                    const hotComments = data.data.hotComments || [];
                    console.log('热门评论数组:', hotComments);
                    return hotComments;
                } else {
                    console.error('获取热门评论失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取楼层评论
        async function getFloorComments(parentCommentId, limit = 20) {
            try {
                const response = await fetch('http://localhost:8083/api/netease/comment/floor?parentCommentId=' + parentCommentId + '&id=' + playlistId + '&type=2&limit=' + limit);
                const data = await response.json();
                console.log('楼层评论API响应:', data);
                console.log('楼层评论data.data:', data.data);
                
                if (data.code === 200 && data.data) {
                    const comments = data.data.comments || data.data.data?.comments || [];
                    console.log('楼层评论数组:', comments);
                    return comments;
                } else {
                    console.error('获取楼层评论失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 渲染歌单详情
        async function renderPlaylistDetail() {
            const container = document.getElementById('playlist-header');
            
            try {
                const playlist = await getPlaylistDetail();
                if (playlist) {
                    const creatorAvatar = playlist.creator && playlist.creator.avatarUrl ? playlist.creator.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                    const creatorName = playlist.creator && playlist.creator.nickname ? playlist.creator.nickname : '未知用户';
                    const playCount = formatPlayCount(playlist.playCount || 0);
                    const trackCount = playlist.trackCount || 0;
                    const createTime = new Date(playlist.createTime).toLocaleDateString();
                    
                    const userData = localStorage.getItem('netease_user_info');
                    const user = userData ? JSON.parse(userData) : null;
                    const userId = user ? (user.userId || user.id || user.uid) : null;
                    const isMyPlaylist = userId && playlist.creator && playlist.creator.userId == userId;
                    
                    container.innerHTML = '<div class="playlist-cover-large">' +
                               '<img src="' + (playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square') + '" alt="' + playlist.name + '">' +
                               '</div>' +
                               '<div class="playlist-info-detail">' +
                               '<h1 class="playlist-title-detail">' + playlist.name + '</h1>' +
                               '<div class="playlist-meta">' +
                               '<div class="playlist-creator">' +
                               '<div class="creator-avatar">' +
                               '<img src="' + creatorAvatar + '" alt="' + creatorName + '">' +
                               '</div>' +
                               '<span>' + creatorName + '</span>' +
                               '</div>' +
                               '<span>创建于 ' + createTime + '</span>' +
                               '</div>' +
                               '<div class="playlist-stats-detail">' +
                               '<span>' + playCount + ' 次播放</span>' +
                               '<span>' + trackCount + ' 首歌曲</span>' +
                               '<span>' + (playlist.subscribedCount || 0) + ' 人收藏</span>' +
                               '</div>' +
                               (playlist.description ? ('<div class="playlist-description">' + playlist.description + '</div>') : '') +
                               '<div class="playlist-actions">' +
                               '<button class="action-btn primary" onclick="playAllSongs()">' +
                               '<span>▶</span>' +
                               '<span>播放全部</span>' +
                               '</button>' +
                               (isMyPlaylist ? '<button class="action-btn secondary" onclick="showAddTrackModal()"><span>➕</span><span>添加歌曲</span></button>' : '') +
                               '<button class="action-btn secondary" onclick="toggleSubscribe()">' +
                               '<span>❤️</span>' +
                               '<span>收藏</span>' +
                               '</button>' +
                               '<button class="action-btn secondary" onclick="scrollToComments()">' +
                               '<span>💬</span>' +
                               '<span>评论</span>' +
                               '</button>' +
                               '<button class="action-btn secondary">' +
                               '<span>🔗</span>' +
                               '<span>分享</span>' +
                               '</button>' +
                               '</div>' +
                               '</div>';
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #fff;">' +
                               '<h1>歌单不存在</h1>' +
                               '<p style="margin-top: 16px;">该歌单可能已被删除或不存在</p>' +
                               '<button class="action-btn primary" style="margin-top: 24px;" onclick="window.location.href=\'playlist.jsp\'">' +
                               '返回歌单列表' +
                               '</button>' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染歌单详情失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #fff;">' +
                               '<h1>加载失败</h1>' +
                               '<p style="margin-top: 16px;">请检查网络连接后重试</p>' +
                               '<button class="action-btn primary" style="margin-top: 24px;" onclick="window.location.reload()">' +
                               '重新加载' +
                               '</button>' +
                               '</div>';
            }
        }
        
        // 播放单曲
        async function playSong(songId, songName = '', artistName = '', coverUrl = '') {
            try {
                // 从全局歌曲列表中查找歌曲
                let song = globalPlaylistSongs.find(s => s.id === songId);
                
                if (!song) {
                    // 如果找不到，创建一个简单的歌曲对象
                    song = {
                        id: songId,
                        name: songName || '未知歌曲',
                        artists: artistName || '未知歌手',
                        ar: artistName ? [{ name: artistName }] : [],
                        al: { picUrl: coverUrl }
                    };
                }
                
                // 使用common.jsp中的播放器
                if (typeof playSongInPlayer === 'function') {
                    await playSongInPlayer(song);
                } else {
                    // 如果common.jsp的播放器不可用，使用原来的方法
                    const response = await fetch('http://localhost:3000/song/url/v1?id=' + songId + '&level=exhigh&randomCNIP=true');
                    const data = await response.json();
                    
                    if (data.code === 200 && data.data && data.data.length > 0 && data.data[0].url) {
                        const songUrl = data.data[0].url;
                        
                        // 更新播放器信息
                        const audio = document.getElementById('audio-player');
                        const playBtn = document.querySelector('.player-btn.play');
                        const songTitle = document.querySelector('.player-song-title');
                        const songArtist = document.querySelector('.player-song-artist');
                        const playerCover = document.querySelector('.player-cover img');
                        
                        // 重置时间显示
                        const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
                        const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
                        currentTimeEl.textContent = '00:00';
                        totalTimeEl.textContent = '00:00';
                        
                        // 先暂停当前播放
                        if (!audio.paused) {
                            try {
                                audio.pause();
                            } catch (e) {
                            }
                        }
                        
                        // 加载新歌曲
                        audio.src = songUrl;
                        songTitle.textContent = songName || '未知歌曲';
                        songArtist.textContent = artistName || '未知歌手';
                        
                        // 更新封面图片
                        if (coverUrl) {
                            playerCover.src = coverUrl;
                        }
                        
                        // 等待音频元数据加载
                        await new Promise((resolve) => {
                            audio.addEventListener('loadedmetadata', resolve, { once: true });
                            setTimeout(resolve, 2000);
                        });
                        
                        // 开始播放
                        await audio.play();
                        playBtn.classList.add('playing');
                        playBtn.textContent = '⏸';
                    } else {
                        alert('无法获取歌曲播放链接');
                    }
                }
            } catch (error) {
                if (error.name !== 'AbortError') {
                    console.error('播放歌曲失败:', error);
                    alert('播放失败，请检查网络连接');
                }
            }
        }
        
        // 播放歌曲并跳转到歌曲详情页
        async function playAndNavigateToSongDetail(songId, songName = '', artistName = '', coverUrl = '') {
            try {
                // 先播放歌曲
                await playSong(songId, songName, artistName, coverUrl);
                // 然后跳转到歌曲详情页
                window.location.href = 'song-detail.jsp?id=' + songId;
            } catch (error) {
                // 即使播放失败，也跳转到详情页
                console.error('播放并跳转到详情页失败:', error);
                window.location.href = 'song-detail.jsp?id=' + songId;
            }
        }
        
        // 跳转到歌曲详情页（不播放）
        function navigateToSongDetail(songId) {
            window.location.href = 'song-detail.jsp?id=' + songId;
        }
        
        // 渲染歌曲列表
        async function renderSongList() {
            const container = document.getElementById('song-list');
            
            try {
                const offset = (songPagination.currentPage - 1) * songPagination.pageSize;
                const result = await getPlaylistSongs(songPagination.pageSize, offset);
                const songs = result.songs;
                const total = result.total;
                
                console.log('歌曲列表:', songs);
                console.log('歌曲总数:', total);
                
                // 更新分页状态
                songPagination.totalSongs = total;
                songPagination.totalPages = Math.ceil(total / songPagination.pageSize) || 1;
                
                // 保存到全局变量
                globalPlaylistSongs = songs;
                
                // 设置播放列表
                if (typeof setPlaylist === 'function') {
                    setPlaylist(songs, 0);
                }
                
                if (songs.length > 0) {
                    const startIndex = offset + 1;
                    const songElements = songs.map((song, index) => {
                        const songName = song.name || '未知歌曲';
                        const artists = song.ar && song.ar.length > 0 ? song.ar.map(ar => ar.name).join('/') : '未知歌手';
                        const duration = formatDuration(song.dt || 0);
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square');
                        
                        // VIP标识
                        const vipBadge = (song.fee === 1 || song.fee === 4) ? '<span class="song-vip-badge">VIP</span>' : '';
                        
                        // 音质标识
                        const qualityMap = {
                            'hr': 'Hi-Res',
                            'sq': 'SQ',
                            'h': '高清',
                            'm': '标准',
                            'l': '低音质'
                        };
                        
                        let quality = 'm';
                        if (song.hr) {
                            quality = 'hr';
                        } else if (song.sq) {
                            quality = 'sq';
                        } else if (song.h) {
                            quality = 'h';
                        } else if (song.m) {
                            quality = 'm';
                        } else if (song.l) {
                            quality = 'l';
                        }
                        
                        const qualityBadge = '<span class="song-quality-badge song-quality-' + quality + '">' + qualityMap[quality] + '</span>';
                        
                        return '<div class="song-item-detail" data-song-id="' + song.id + '" data-song-name="' + songName + '" data-artists="' + artists + '" data-cover-url="' + coverUrl + '">' +
                               '<div class="col-1">' +
                               (startIndex + index) +
                               '<div class="play-icon" onclick="event.stopPropagation(); playSong(' + song.id + ', \'' + songName + '\', \'' + artists + '\', \'' + coverUrl + '\')">▶</div>' +
                               '</div>' +
                               '<div class="col-2 song-info-area" onclick="navigateToSongDetail(' + song.id + ')">' +
                               '<div class="song-item-cover">' +
                               '<img src="' + coverUrl + '" alt="' + songName + '">' +
                               '</div>' +
                               '<div class="song-item-info">' +
                               '<div class="song-item-title">' + songName + vipBadge + qualityBadge + '</div>' +
                               '<div class="song-item-artist">' + artists + '</div>' +
                               '</div>' +
                               '</div>' +
                               '<div class="col-3 song-info-area" onclick="navigateToSongDetail(' + song.id + ')">' + artists + '</div>' +
                               '<div class="col-4 song-info-area" onclick="navigateToSongDetail(' + song.id + ')">' + duration + '</div>' +
                               '<div class="col-5">' +
                               '<button class="add-to-playlist-btn" onclick="event.stopPropagation(); addSongToPlaylist(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')" title="添加到播放列表">📋</button>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = songElements.join('');
                    
                    // 更新歌曲分页控件
                    updateSongPaginationControls();
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '暂无歌曲' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染歌曲列表失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }
        
        // 渲染相关推荐
        async function renderRelatedPlaylists() {
            const container = document.getElementById('related-playlists');
            
            try {
                const playlists = await getRelatedPlaylists();
                console.log('歌单列表:', playlists);
                if (playlists.length > 0) {
                    const playlistElements = playlists.map(item => {
                        const playlist = item.playlist || item;
                        const trackCount = playlist.trackIds ? playlist.trackIds.length : 0;
                        return '<div class="playlist-card" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                               '<div class="playlist-cover">' +
                               '<img src="' + (playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square') + '" alt="' + playlist.name + '">' +
                               '</div>' +
                               '<div class="playlist-info">' +
                               '<div class="playlist-title">' + playlist.name + '</div>' +
                               '<div class="playlist-desc">' + (playlist.description || '歌单') + '</div>' +
                               '<div class="playlist-stats">' +
                               '<span>' + trackCount + '首</span>' +
                               '<span>' + formatPlayCount(playlist.playCount || 0) + '播放</span>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = playlistElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999; grid-column: 1 / -1;">' +
                               '暂无相关推荐' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染相关推荐失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999; grid-column: 1 / -1;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }
        
        // 渲染歌单评论
        async function renderPlaylistComments() {
            renderHotComments();
            renderNewComments();
        }
        
        // 渲染热门评论
        async function renderHotComments() {
            const container = document.getElementById('hot-comments-list');
            
            try {
                const comments = await getHotComments();
                console.log('热门评论列表:', comments);
                if (comments.length > 0) {
                    const commentElements = comments.map(comment => {
                        console.log('热门评论对象:', comment);
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.replyCount || comment.replyCount || 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        
                        return '<div class="comment-item" data-comment-id="' + commentId + '" data-user-id="' + userId + '">' +
                               '<div class="comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="comment-content">' +
                               '<div class="comment-header">' +
                               '<span class="comment-user">' + userName + '</span>' +
                               '<span class="comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="comment-text">' + content + '</div>' +
                               '<div class="comment-actions">' +
                               '<button class="comment-action-btn like-btn ' + (isLiked ? 'liked' : '') + '" onclick="likeComment(\'' + commentId + '\', ' + isLiked + ')">' +
                               '👍 <span class="like-count">' + likedCount + '</span>' +
                               '</button>' +
                               '<button class="comment-action-btn hug-btn" onclick="hugComment(\'' + commentId + '\', \'' + userId + '\')">' +
                               '🤗' +
                               '</button>' +
                               '<button class="comment-action-btn reply-btn" onclick="showReplyInput(\'' + commentId + '\')">' +
                               '💬 回复' +
                               '</button>' +
                               '<button class="comment-action-btn floor-btn" onclick="toggleFloorComments(\'' + commentId + '\')">' +
                               '📋 ' + replyCount + '楼层' +
                               '</button>' +
                               '</div>' +
                               '<div class="reply-input-container" id="reply-input-' + commentId + '" style="display: none;">' +
                               '<textarea class="reply-textarea" id="reply-textarea-' + commentId + '" placeholder="写下你的回复..."></textarea>' +
                               '<div class="reply-buttons">' +
                               '<button class="reply-submit-btn" onclick="submitReply(\'' + commentId + '\')">发送</button>' +
                               '<button class="reply-cancel-btn" onclick="hideReplyInput(\'' + commentId + '\')">取消</button>' +
                               '</div>' +
                               '</div>' +
                               '<div class="floor-comments" id="floor-comments-' + commentId + '" style="display: none;">' +
                               '<div class="floor-comments-loading">加载中...</div>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = commentElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">' +
                               '暂无热门评论' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染热门评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }
        
        // 渲染最新评论
        async function renderNewComments() {
            const container = document.getElementById('comments-list');
            
            try {
                const offset = (commentPagination.currentPage - 1) * commentPagination.pageSize;
                const result = await getPlaylistComments(commentPagination.pageSize, offset);
                const comments = result.comments;
                const total = result.total;
                
                console.log('最新评论列表:', comments);
                console.log('评论总数:', total);
                
                // 更新分页状态
                commentPagination.totalComments = total;
                commentPagination.totalPages = Math.ceil(total / commentPagination.pageSize) || 1;
                
                // 更新评论总数显示
                const totalCountEl = document.getElementById('comment-total-count');
                if (totalCountEl) {
                    totalCountEl.textContent = `(共 ${total} 条)`;
                }
                
                // 更新分页控件
                updatePaginationControls();
                
                if (comments.length > 0) {
                    const commentElements = comments.map(comment => {
                        console.log('最新评论对象:', comment);
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.replyCount || comment.replyCount || 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        
                        return '<div class="comment-item" data-comment-id="' + commentId + '" data-user-id="' + userId + '">' +
                               '<div class="comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="comment-content">' +
                               '<div class="comment-header">' +
                               '<span class="comment-user">' + userName + '</span>' +
                               '<span class="comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="comment-text">' + content + '</div>' +
                               '<div class="comment-actions">' +
                               '<button class="comment-action-btn like-btn ' + (isLiked ? 'liked' : '') + '" onclick="likeComment(\'' + commentId + '\', ' + isLiked + ')">' +
                               '👍 <span class="like-count">' + likedCount + '</span>' +
                               '</button>' +
                               '<button class="comment-action-btn hug-btn" onclick="hugComment(\'' + commentId + '\', \'' + userId + '\')">' +
                               '🤗' +
                               '</button>' +
                               '<button class="comment-action-btn reply-btn" onclick="showReplyInput(\'' + commentId + '\')">' +
                               '💬 回复' +
                               '</button>' +
                               '<button class="comment-action-btn floor-btn" onclick="toggleFloorComments(\'' + commentId + '\')">' +
                               '📋 ' + replyCount + '楼层' +
                               '</button>' +
                               '</div>' +
                               '<div class="reply-input-container" id="reply-input-' + commentId + '" style="display: none;">' +
                               '<textarea class="reply-textarea" id="reply-textarea-' + commentId + '" placeholder="写下你的回复..."></textarea>' +
                               '<div class="reply-buttons">' +
                               '<button class="reply-submit-btn" onclick="submitReply(\'' + commentId + '\')">发送</button>' +
                               '<button class="reply-cancel-btn" onclick="hideReplyInput(\'' + commentId + '\')">取消</button>' +
                               '</div>' +
                               '</div>' +
                               '<div class="floor-comments" id="floor-comments-' + commentId + '" style="display: none;">' +
                               '<div class="floor-comments-loading">加载中...</div>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = commentElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '暂无评论' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染最新评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }
        
        // 发送评论
        async function submitComment() {
            const textarea = document.getElementById('comment-textarea');
            if (!textarea || !textarea.value.trim()) {
                alert('请输入评论内容');
                return;
            }
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment?t=1&type=2&id=' + playlistId + '&content=' + encodeURIComponent(textarea.value);
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('评论成功！');
                    textarea.value = '';
                    await renderNewComments();
                } else {
                    alert('评论失败，请重试');
                }
            } catch (error) {
                console.error('评论失败:', error);
                alert('评论失败，请重试');
            }
        }
        
        // 点赞评论
        async function likeComment(commentId, isLiked) {
            try {
                const t = isLiked ? 0 : 1;
                const cookie = localStorage.getItem('netease_cookie');
                console.log('从localStorage获取的cookie:', cookie ? cookie.substring(0, 100) + '...' : 'null');
                console.log('cookie长度:', cookie ? cookie.length : 0);
                
                let url = 'http://localhost:8083/api/netease/comment/like?id=' + playlistId + '&cid=' + commentId + '&t=' + t + '&type=2';
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                
                console.log('点赞API响应状态:', response.status);
                const text = await response.text();
                console.log('点赞API响应内容:', text);
                
                let data;
                try {
                    data = JSON.parse(text);
                } catch (e) {
                    console.error('解析JSON失败:', e);
                    alert('点赞失败，服务器返回错误');
                    return;
                }
                
                console.log('点赞API解析后数据:', data);
                
                if (data.code === 200) {
                    const commentItem = document.querySelector('[data-comment-id="' + commentId + '"]');
                    if (commentItem) {
                        const likeBtn = commentItem.querySelector('.like-btn');
                        const likeCount = likeBtn.querySelector('.like-count');
                        const currentCount = parseInt(likeCount.textContent);
                        
                        if (isLiked) {
                            likeBtn.classList.remove('liked');
                            likeCount.textContent = currentCount - 1;
                        } else {
                            likeBtn.classList.add('liked');
                            likeCount.textContent = currentCount + 1;
                        }
                        
                        likeBtn.onclick = function() {
                            likeComment(commentId, !isLiked);
                        };
                    }
                } else {
                    alert('点赞失败: ' + (data.message || '未知错误') + '\n请先登录网易云音乐账号');
                }
            } catch (error) {
                console.error('点赞失败:', error);
                alert('点赞失败，请重试');
            }
        }
        
        // 抱一抱评论
        async function hugComment(commentId, userId) {
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/hug/comment?uid=' + userId + '&cid=' + commentId + '&sid=' + playlistId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('抱一抱成功！');
                } else {
                    alert('抱一抱失败，请重试');
                }
            } catch (error) {
                console.error('抱一抱失败:', error);
                alert('抱一抱失败，请重试');
            }
        }
        
        // 显示回复输入框
        function showReplyInput(commentId) {
            const replyInput = document.getElementById('reply-input-' + commentId);
            if (replyInput) {
                replyInput.style.display = 'block';
                const textarea = document.getElementById('reply-textarea-' + commentId);
                if (textarea) {
                    textarea.focus();
                }
            }
        }
        
        // 隐藏回复输入框
        function hideReplyInput(commentId) {
            const replyInput = document.getElementById('reply-input-' + commentId);
            if (replyInput) {
                replyInput.style.display = 'none';
                const textarea = document.getElementById('reply-textarea-' + commentId);
                if (textarea) {
                    textarea.value = '';
                }
            }
        }
        
        // 提交回复
        async function submitReply(commentId) {
            const textarea = document.getElementById('reply-textarea-' + commentId);
            if (!textarea || !textarea.value.trim()) {
                alert('请输入回复内容');
                return;
            }
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment?t=2&type=2&id=' + playlistId + '&content=' + encodeURIComponent(textarea.value) + '&commentId=' + commentId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('回复成功！');
                    hideReplyInput(commentId);
                    await renderNewComments();
                } else {
                    alert('回复失败，请重试');
                }
            } catch (error) {
                console.error('回复失败:', error);
                alert('回复失败，请重试');
            }
        }
        
        // 展开/收起楼层评论
        async function toggleFloorComments(commentId) {
            const floorContainer = document.getElementById('floor-comments-' + commentId);
            if (!floorContainer) return;
            
            const isVisible = floorContainer.style.display !== 'none';
            
            if (isVisible) {
                floorContainer.style.display = 'none';
            } else {
                floorContainer.style.display = 'block';
                const floorComments = await getFloorComments(commentId);
                if (floorComments.length > 0) {
                    const floorElements = floorComments.map(floorComment => {
                        const userAvatar = floorComment.user && floorComment.user.avatarUrl ? floorComment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = floorComment.user && floorComment.user.nickname ? floorComment.user.nickname : '未知用户';
                        const content = floorComment.content || '暂无内容';
                        const time = formatCommentTime(floorComment.time || Date.now());
                        const likedCount = floorComment.likedCount || 0;
                        
                        return '<div class="floor-comment-item">' +
                               '<div class="floor-comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="floor-comment-content">' +
                               '<div class="floor-comment-header">' +
                               '<span class="floor-comment-user">' + userName + '</span>' +
                               '<span class="floor-comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="floor-comment-text">' + content + '</div>' +
                               '<div class="floor-comment-actions">' +
                               '<span class="floor-comment-likes">👍 ' + likedCount + '</span>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    floorContainer.innerHTML = floorElements.join('');
                } else {
                    floorContainer.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无回复</div>';
                }
            }
        }
        
        // 滚动到评论区域
        function scrollToComments() {
            const commentsSection = document.getElementById('playlist-comments');
            if (commentsSection) {
                commentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }
        
        // 更新分页控件状态
        function updatePaginationControls() {
            const paginationContainer = document.getElementById('pagination-container');
            const currentPageEl = document.getElementById('current-page');
            const totalPagesEl = document.getElementById('total-pages');
            const prevBtn = document.getElementById('prev-page');
            const nextBtn = document.getElementById('next-page');
            
            if (!paginationContainer || !currentPageEl || !totalPagesEl || !prevBtn || !nextBtn) {
                return;
            }
            
            // 如果有评论，显示分页控件
            if (commentPagination.totalComments > 0) {
                paginationContainer.style.display = 'block';
                
                // 更新页码显示
                currentPageEl.textContent = commentPagination.currentPage;
                totalPagesEl.textContent = commentPagination.totalPages;
                
                // 更新按钮状态
                prevBtn.disabled = commentPagination.currentPage <= 1;
                nextBtn.disabled = commentPagination.currentPage >= commentPagination.totalPages;
            } else {
                paginationContainer.style.display = 'none';
            }
        }
        
        // 切换页面
        async function changePage(delta) {
            const newPage = commentPagination.currentPage + delta;
            
            if (newPage < 1 || newPage > commentPagination.totalPages) {
                return;
            }
            
            commentPagination.currentPage = newPage;
            
            // 重新加载评论
            await renderNewComments();
            
            // 滚动到评论区域顶部
            const commentsSection = document.getElementById('playlist-comments');
            if (commentsSection) {
                commentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }
        
        // 更新歌曲分页控件状态
        function updateSongPaginationControls() {
            const paginationContainer = document.getElementById('song-pagination-container');
            const currentPageEl = document.getElementById('song-current-page');
            const totalPagesEl = document.getElementById('song-total-pages');
            const prevBtn = document.getElementById('song-prev-page');
            const nextBtn = document.getElementById('song-next-page');
            
            if (!paginationContainer || !currentPageEl || !totalPagesEl || !prevBtn || !nextBtn) {
                return;
            }
            
            // 如果有歌曲，显示分页控件
            if (songPagination.totalSongs > 0) {
                paginationContainer.style.display = 'block';
                
                // 更新页码显示
                currentPageEl.textContent = songPagination.currentPage;
                totalPagesEl.textContent = songPagination.totalPages;
                
                // 更新按钮状态
                prevBtn.disabled = songPagination.currentPage <= 1;
                nextBtn.disabled = songPagination.currentPage >= songPagination.totalPages;
            } else {
                paginationContainer.style.display = 'none';
            }
        }
        
        // 切换歌曲页面
        async function changeSongPage(delta) {
            const newPage = songPagination.currentPage + delta;
            
            console.log('切换歌曲页面，当前页:', songPagination.currentPage, 'delta:', delta, '新页码:', newPage);
            console.log('总页数:', songPagination.totalPages);
            
            if (newPage < 1 || newPage > songPagination.totalPages) {
                console.log('页码超出范围，不切换');
                return;
            }
            
            songPagination.currentPage = newPage;
            
            // 重新加载歌曲列表
            await renderSongList();
            
            // 滚动到歌曲列表顶部
            const songListContainer = document.querySelector('.song-list-container');
            if (songListContainer) {
                songListContainer.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }
        
        // 播放全部歌曲
        async function playAllSongs() {
            const offset = (songPagination.currentPage - 1) * songPagination.pageSize;
            const result = await getPlaylistSongs(songPagination.pageSize, offset);
            const songs = result.songs;
            
            if (songs.length > 0) {
                const firstSong = songs[0];
                const songName = firstSong.name || '未知歌曲';
                const artists = firstSong.ar && firstSong.ar.length > 0 ? firstSong.ar.map(ar => ar.name).join('/') : '未知歌手';
                const coverUrl = firstSong.al && firstSong.al.picUrl ? firstSong.al.picUrl : (firstSong.coverImgUrl || firstSong.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square');
                await playSong(firstSong.id, songName, artists, coverUrl);
            }
        }
        
        // 添加歌曲到播放列表
        function addSongToPlaylist(songId, songName, artistName, coverUrl) {
            try {
                const song = {
                    id: songId,
                    name: songName,
                    artists: artistName,
                    album: '',
                    coverUrl: coverUrl,
                    duration: 0
                };
                
                if (typeof addToPlaylist === 'function') {
                    const added = addToPlaylist(song);
                    if (added) {
                        alert('已添加到播放列表');
                    } else {
                        alert('歌曲已在播放列表中');
                    }
                } else {
                    console.error('addToPlaylist 函数未定义');
                    alert('添加失败，请刷新页面后重试');
                }
            } catch (error) {
                console.error('添加到播放列表失败:', error);
                alert('添加失败，请稍后重试');
            }
        }
        
        let isSubscribed = false;
        
        async function checkSubscribeStatus() {
            try {
                console.log('=== checkSubscribeStatus 开始 ===');
                console.log('playlistId 当前值:', playlistId);
                
                const userData = localStorage.getItem('netease_user_info');
                console.log('localStorage中的用户数据:', userData);
                
                if (!userData) {
                    console.log('用户数据不存在');
                    return false;
                }
                
                const user = JSON.parse(userData);
                console.log('解析后的用户对象:', user);
                
                const userId = user.userId || user.id || user.uid;
                console.log('提取的用户ID:', userId);
                
                if (!userId) {
                    console.log('无法获取用户ID');
                    return false;
                }
                
                console.log('调用本地数据库API检查收藏状态');
                console.log('userId:', userId);
                console.log('playlistId:', playlistId);
                
                // 使用更可靠的URL构建方式
                const url = new URL('/api/playlist/check-subscribed', window.location.origin);
                url.searchParams.set('userId', userId);
                url.searchParams.set('playlistId', playlistId);
                
                console.log('请求URL:', url.toString());
                
                const response = await fetch(url.toString());
                const data = await response.json();
                
                console.log('收藏状态响应:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data) {
                    isSubscribed = data.data.isSubscribed;
                    console.log('是否已收藏:', isSubscribed);
                    updateSubscribeButton();
                } else {
                    console.error('获取收藏状态失败:', data);
                }
            } catch (error) {
                console.error('检查收藏状态失败:', error);
            }
        }
        
        async function toggleSubscribe() {
            try {
                console.log('=== toggleSubscribe 开始 ===');
                console.log('isSubscribed 当前值:', isSubscribed);
                console.log('playlistId 当前值:', playlistId);
                
                const userData = localStorage.getItem('netease_user_info');
                if (!userData) {
                    alert('请先登录');
                    return;
                }
                
                const user = JSON.parse(userData);
                const userId = user.userId || user.id || user.uid;
                if (!userId) {
                    alert('请先登录');
                    return;
                }
                
                console.log('准备调用本地数据库API');
                console.log('userId 值:', userId);
                console.log('playlistId 值:', playlistId);
                
                const url = isSubscribed ? '/api/playlist/unsubscribe' : '/api/playlist/subscribe';
                
                const response = await fetch(url, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        userId: userId,
                        playlistId: playlistId
                    })
                });
                
                const data = await response.json();
                
                console.log('收藏操作响应:', JSON.stringify(data, null, 2));
                
                if (data.code === 200) {
                    isSubscribed = !isSubscribed;
                    updateSubscribeButton();
                    
                    const message = isSubscribed ? '收藏成功' : '已取消收藏';
                    alert(message);
                    
                    if (isSubscribed) {
                        const subscribeCountEl = document.querySelector('.playlist-stats-detail span:nth-child(3)');
                        if (subscribeCountEl) {
                            const currentCount = parseInt(subscribeCountEl.textContent) || 0;
                            subscribeCountEl.textContent = (currentCount + 1) + ' 人收藏';
                        }
                    } else {
                        const subscribeCountEl = document.querySelector('.playlist-stats-detail span:nth-child(3)');
                        if (subscribeCountEl) {
                            const currentCount = parseInt(subscribeCountEl.textContent) || 0;
                            subscribeCountEl.textContent = Math.max(0, currentCount - 1) + ' 人收藏';
                        }
                    }
                    
                    await checkSubscribeStatus();
                } else {
                    alert(data.message || (isSubscribed ? '取消收藏失败' : '收藏失败'));
                }
            } catch (error) {
                console.error('收藏操作失败:', error);
                alert('操作失败，请检查网络连接');
            }
        }
        
        function updateSubscribeButton() {
            const subscribeBtn = document.querySelector('.playlist-actions .action-btn.secondary:nth-child(2)');
            if (subscribeBtn) {
                if (isSubscribed) {
                    subscribeBtn.innerHTML = '<span>💔</span><span>已收藏</span>';
                    subscribeBtn.style.backgroundColor = 'rgba(255, 77, 79, 0.3)';
                    subscribeBtn.style.borderColor = 'rgba(255, 77, 79, 0.5)';
                } else {
                    subscribeBtn.innerHTML = '<span>❤️</span><span>收藏</span>';
                    subscribeBtn.style.backgroundColor = 'rgba(255, 255, 255, 0.2)';
                    subscribeBtn.style.borderColor = 'rgba(255, 255, 255, 0.3)';
                }
            }
        }
        
        // 格式化播放次数
        function formatPlayCount(count) {
            if (count >= 100000000) {
                return (count / 100000000).toFixed(1) + '亿';
            } else if (count >= 10000) {
                return (count / 10000).toFixed(1) + '万';
            }
            return count;
        }
        
        // 格式化时长
        function formatDuration(milliseconds) {
            const seconds = Math.floor(milliseconds / 1000);
            const minutes = Math.floor(seconds / 60);
            const remainingSeconds = seconds % 60;
            return minutes + ':' + remainingSeconds.toString().padStart(2, '0');
        }
        
        // 格式化评论时间
        function formatCommentTime(timestamp) {
            const now = Date.now();
            const diff = now - timestamp;
            const seconds = Math.floor(diff / 1000);
            const minutes = Math.floor(seconds / 60);
            const hours = Math.floor(minutes / 60);
            const days = Math.floor(hours / 24);
            const months = Math.floor(days / 30);
            
            if (seconds < 60) {
                return '刚刚';
            } else if (minutes < 60) {
                return minutes + '分钟前';
            } else if (hours < 24) {
                return hours + '小时前';
            } else if (days < 30) {
                return days + '天前';
            } else if (months < 12) {
                return months + '个月前';
            } else {
                const years = Math.floor(months / 12);
                return years + '年前';
            }
        }
        
        // 初始化播放器
        function initPlayer() {
            const playBtn = document.querySelector('.player-btn.play');
            const prevBtn = document.querySelector('.player-btn:nth-child(1)');
            const nextBtn = document.querySelector('.player-btn:nth-child(3)');
            const progressBar = document.querySelector('.progress-bar');
            const progressFill = document.querySelector('.progress-fill');
            const volumeBar = document.querySelector('.volume-bar');
            const volumeFill = document.querySelector('.volume-fill');
            const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
            const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
            const volumeBtn = document.querySelector('.player-volume .player-btn');
            
            // 使用页面中的音频元素
            const audio = document.getElementById('audio-player');
            
            // 初始化播放器状态
            window.playerState = {
                isPlaying: false,
                currentVolume: 0.6,
                currentSongId: '33894312'
            };
            
            // 初始化音频对象
            audio.volume = window.playerState.currentVolume;
            
            // 初始化时间显示
            currentTimeEl.textContent = '00:00';
            totalTimeEl.textContent = '00:00';
            
            // 播放/暂停切换
            playBtn.addEventListener('click', async function() {
                if (window.playerState.isPlaying) {
                    // 暂停播放
                    audio.pause();
                    this.classList.remove('playing');
                    this.textContent = '▶';
                    window.playerState.isPlaying = false;
                } else {
                    // 开始播放
                    try {
                        await audio.play();
                        this.classList.add('playing');
                        this.textContent = '⏸';
                        window.playerState.isPlaying = true;
                    } catch (error) {
                        console.error('播放失败:', error);
                    }
                }
            });
            
            // 音频时间更新
            audio.addEventListener('timeupdate', function() {
                const currentTime = audio.currentTime;
                const duration = audio.duration || 0;
                
                // 更新进度条
                const progressPercent = (currentTime / duration) * 100;
                progressFill.style.width = progressPercent + '%';
                
                // 更新时间显示
                currentTimeEl.textContent = formatDuration(currentTime * 1000);
                totalTimeEl.textContent = formatDuration(duration * 1000);
            });
            
            // 音频播放结束
            audio.addEventListener('ended', function() {
                playBtn.classList.remove('playing');
                playBtn.textContent = '▶';
                window.playerState.isPlaying = false;
                audio.currentTime = 0;
                
                // 重置时间显示
                currentTimeEl.textContent = '00:00';
                totalTimeEl.textContent = '00:00';
                progressFill.style.width = '0%';
            });
            
            // 进度条点击
            progressBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const percent = (e.clientX - rect.left) / rect.width;
                const duration = audio.duration || 0;
                
                if (duration > 0) {
                    audio.currentTime = percent * duration;
                    progressFill.style.width = percent * 100 + '%';
                }
            });
            
            // 音量条点击
            volumeBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const percent = (e.clientX - rect.left) / rect.width;
                
                audio.volume = Math.max(0, Math.min(1, percent));
                volumeFill.style.width = percent * 100 + '%';
                window.playerState.currentVolume = audio.volume;
                
                // 更新音量图标
                updateVolumeIcon();
            });
            
            // 音量按钮点击
            volumeBtn.addEventListener('click', function() {
                if (audio.volume > 0) {
                    audio.volume = 0;
                    volumeFill.style.width = '0%';
                } else {
                    audio.volume = window.playerState.currentVolume;
                    volumeFill.style.width = window.playerState.currentVolume * 100 + '%';
                }
                updateVolumeIcon();
            });
            
            // 上一首按钮
            prevBtn.addEventListener('click', function() {
                // 这里可以添加切换上一首的逻辑
                console.log('切换到上一首');
            });
            
            // 下一首按钮
            nextBtn.addEventListener('click', function() {
                // 这里可以添加切换下一首的逻辑
                console.log('切换到下一首');
            });
            
            // 更新音量图标
            function updateVolumeIcon() {
                if (audio.volume === 0) {
                    volumeBtn.textContent = '🔇';
                } else if (audio.volume < 0.3) {
                    volumeBtn.textContent = '🔈';
                } else if (audio.volume < 0.7) {
                    volumeBtn.textContent = '🔉';
                } else {
                    volumeBtn.textContent = '🔊';
                }
            }
            
            // 初始化音量图标
            updateVolumeIcon();
        }
        
        // 添加歌曲模态框
        function showAddTrackModal() {
            const modal = document.createElement('div');
            modal.className = 'modal';
            modal.id = 'add-track-modal';
            modal.innerHTML = `
                <div class="modal-content">
                    <div class="modal-header">添加歌曲</div>
                    <div class="form-group">
                        <label class="form-label">歌曲ID</label>
                        <input type="text" class="form-input" id="add-track-ids" placeholder="多个ID用逗号分隔">
                    </div>
                    <div class="modal-actions">
                        <button class="btn btn-success" onclick="addTracksToPlaylist()">添加</button>
                        <button class="btn btn-secondary" onclick="closeAddTrackModal()">取消</button>
                    </div>
                </div>
            `;
            document.body.appendChild(modal);
            modal.classList.add('active');
        }
        
        function closeAddTrackModal() {
            const modal = document.getElementById('add-track-modal');
            if (modal) {
                modal.remove();
            }
        }
        
        async function addTracksToPlaylist() {
            const trackIds = document.getElementById('add-track-ids').value.trim();
            if (!trackIds) {
                alert('请输入歌曲ID');
                return;
            }
            
            const urlParams = new URLSearchParams(window.location.search);
            const playlistId = urlParams.get('id');
            
            console.log('=== 添加歌曲到歌单 ===');
            console.log('歌单ID:', playlistId);
            console.log('歌曲ID:', trackIds);
            
            try {
                const params = new URLSearchParams();
                params.append('op', 'add');
                params.append('pid', playlistId);
                params.append('tracks', trackIds);
                
                console.log('发送添加歌曲请求...');
                const response = await fetch('/api/netease/playlist/tracks', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: params
                });
                
                const result = await response.json();
                console.log('添加歌曲响应:', JSON.stringify(result, null, 2));
                
                if (result.code === 200) {
                    console.log('✓ 添加歌曲成功');
                    alert('添加歌曲成功！');
                    closeAddTrackModal();
                    renderSongList();
                    renderPlaylistDetail();
                } else {
                    console.error('✗ 添加歌曲失败:', result.message);
                    alert(result.message || '添加失败');
                }
            } catch (error) {
                console.error('✗ 添加歌曲异常:', error);
                alert('添加失败，请检查网络连接');
            }
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            renderPlaylistDetail();
            renderSongList();
            renderRelatedPlaylists();
            renderPlaylistComments();
            initPlayer();
            checkSubscribeStatus();
        });
    </script>
            </section>
        </main>
    </div>
</body>
</html>