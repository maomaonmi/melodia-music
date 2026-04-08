<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>专辑详情 - Vibe Music</title>
    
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
            max-width: 1200px;
            margin: 0 auto;
            margin-top: 50px;
            padding: 20px 40px;
            width: 100%;
            display: flex;
            gap: 30px;
        }
        
        .content-left {
            flex: 1;
            min-width: 0;
        }
        
        .content-right {
            width: 320px;
            flex-shrink: 0;
        }
        
        /* 喜欢专辑的人区 */
        .album-likers-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .album-likers-header {
            margin-bottom: 20px;
        }
        
        .album-likers-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin: 0;
        }
        
        .album-likers-list {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 12px;
        }
        
        .album-liker-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            cursor: pointer;
            transition: transform 0.3s ease;
        }
        
        .album-liker-item:hover {
            transform: translateY(-4px);
        }
        
        .album-liker-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            overflow: hidden;
            margin-bottom: 6px;
            border: 2px solid #f0f0f0;
            transition: border-color 0.3s ease;
        }
        
        .album-liker-item:hover .album-liker-avatar {
            border-color: #1890ff;
        }
        
        .album-liker-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .album-liker-name {
            font-size: 12px;
            color: #666;
            text-align: center;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            width: 100%;
        }
        
        .album-likers-empty {
            text-align: center;
            color: #999;
            padding: 20px;
            font-size: 14px;
        }
        
        /* 歌手专辑区 */
        .artist-albums-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            position: sticky;
            top: 20px;
        }
        
        .artist-albums-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .artist-albums-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin: 0;
        }
        
        .view-all-link {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 14px;
            color: #1890ff;
            text-decoration: none;
            transition: all 0.3s ease;
        }
        
        .view-all-link:hover {
            color: #40a9ff;
        }
        
        .arrow-icon {
            transition: transform 0.3s ease;
        }
        
        .view-all-link:hover .arrow-icon {
            transform: translateX(4px);
        }
        
        .artist-albums-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .artist-album-item {
            display: flex;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .artist-album-item:hover {
            background: #f5f5f5;
        }
        
        .artist-album-cover {
            width: 60px;
            height: 60px;
            border-radius: 6px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .artist-album-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-album-info {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .artist-album-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .artist-album-meta {
            font-size: 12px;
            color: #999;
        }
        
        .artist-album-empty {
            text-align: center;
            color: #999;
            padding: 20px;
            font-size: 14px;
        }
        
        @media (max-width: 1024px) {
            .content-wrapper {
                flex-direction: column;
            }
            
            .content-right {
                width: 100%;
            }
            
            .artist-albums-section {
                position: static;
            }
        }
        
        /* 专辑头部 */
        .album-header {
            background: linear-gradient(135deg, #ffffff 0%, #000000 100%);
            border-radius: 12px;
            padding: 40px;
            margin-bottom: 30px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            display: flex;
            gap: 30px;
        }
        
        .album-cover-large {
            width: 240px;
            height: 240px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.2);
        }
        
        .album-cover-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .album-info-large {
            flex: 1;
            color: white;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .album-type {
            font-size: 12px;
            margin-bottom: 12px;
            opacity: 0.9;
        }
        
        .album-title-large {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 16px;
            line-height: 1.3;
        }
        
        .album-artist-large {
            font-size: 16px;
            margin-bottom: 12px;
            opacity: 0.95;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .album-artist-large a {
            color: white;
            text-decoration: none;
            transition: opacity 0.3s;
        }
        
        .album-artist-large a:hover {
            opacity: 0.8;
        }
        
        .album-meta {
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 20px;
        }
        
        .album-actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }
        
        .album-btn {
            padding: 10px 24px;
            border: none;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .album-btn-primary {
            background: white;
            color: #667eea;
        }
        
        .album-btn-primary:hover {
            background: #f0f0f0;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
        }
        
        .album-btn-secondary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .album-btn-secondary:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        .album-btn.active {
            background: #ff4d4f;
            border-color: #ff4d4f;
        }
        
        /* 专辑百科 */
        .album-encyclopedia {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .encyclopedia-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }
        
        .encyclopedia-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin: 0;
        }
        
        .encyclopedia-toggle-btn {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            background: #f5f5f5;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            color: #666;
            transition: all 0.3s ease;
        }
        
        .encyclopedia-toggle-btn:hover {
            background: #e8e8e8;
            color: #333;
        }
        
        .toggle-icon {
            transition: transform 0.3s ease;
            font-size: 12px;
        }
        
        .toggle-icon.expanded {
            transform: rotate(180deg);
        }
        
        .encyclopedia-content {
            color: #666;
            font-size: 14px;
            line-height: 1.8;
            max-height: 120px;
            overflow: hidden;
            position: relative;
            transition: max-height 0.3s ease;
        }
        
        .encyclopedia-content.expanded {
            max-height: none;
        }
        
        .encyclopedia-content.collapsed::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            height: 60px;
            background: linear-gradient(transparent, white);
        }
        
        .encyclopedia-loading {
            text-align: center;
            color: #999;
            padding: 20px;
        }
        
        .encyclopedia-empty {
            text-align: center;
            color: #999;
            padding: 20px;
        }
        
        /* 动态信息 */
        .album-dynamic {
            display: flex;
            gap: 30px;
            margin-bottom: 20px;
            font-size: 14px;
            color: #666;
        }
        
        .dynamic-item {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .dynamic-item span {
            font-weight: 600;
            color: #333;
        }
        
        /* 歌曲列表 */
        .song-list-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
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
        
        .list-header {
            display: flex;
            padding: 12px 16px;
            background: #fafafa;
            border-radius: 8px;
            margin-bottom: 12px;
            font-size: 13px;
            color: #666;
        }
        
        .list-header .col-1 {
            width: 60px;
            text-align: center;
        }
        
        .list-header .col-2 {
            flex: 1;
        }
        
        .list-header .col-3 {
            width: 200px;
        }
        
        .list-header .col-4 {
            width: 100px;
            text-align: center;
        }
        
        .list-header .col-5 {
            width: 120px;
            text-align: center;
        }
        
        .song-item-detail {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            cursor: pointer;
            transition: background-color 0.2s ease;
            border-bottom: 1px solid #f5f5f5;
        }
        
        .song-item-detail:hover {
            background-color: #f5f5f5;
        }
        
        .song-item-detail .col-1 {
            width: 60px;
            text-align: center;
            color: #999;
            font-size: 14px;
        }
        
        .song-item-detail .col-2 {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .song-item-detail .col-3 {
            width: 200px;
            font-size: 14px;
            color: #666;
        }
        
        .song-item-detail .col-4 {
            width: 100px;
            text-align: center;
            font-size: 14px;
            color: #999;
        }
        
        .song-item-detail .col-5 {
            width: 120px;
            text-align: center;
            font-size: 14px;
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
            min-width: 0;
        }
        
        .song-item-title {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .song-title-link {
            color: #333;
            text-decoration: none;
            transition: color 0.3s ease;
        }
        
        .song-title-link:hover {
            color: #667eea;
        }
        
        .song-item-artist {
            font-size: 12px;
            color: #666;
        }
        
        .play-song-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 50%;
            width: 32px;
            height: 32px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
            margin-right: 8px;
        }
        
        .play-song-btn:hover {
            transform: scale(1.1);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .add-to-playlist-btn {
            background: white;
            border: 1px solid #e0e0e0;
            border-radius: 50%;
            width: 32px;
            height: 32px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .add-to-playlist-btn:hover {
            background: #f5f5f5;
            border-color: #667eea;
        }
        
        .song-vip-badge {
            display: inline-block;
            background: linear-gradient(135deg, #ff6b6b, #ff8e53);
            color: white;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 3px;
            margin-left: 6px;
            font-weight: 600;
        }
        
        .song-quality-badge {
            display: inline-block;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 3px;
            margin-left: 6px;
            font-weight: 600;
        }
        
        .song-quality-hr {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
        }
        
        .song-quality-sq {
            background: #ff4d4f;
            color: white;
        }
        
        .song-quality-h {
            background: #1890ff;
            color: white;
        }
        
        .song-quality-m {
            background: #52c41a;
            color: white;
        }
        
        .song-quality-l {
            background: #999;
            color: white;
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
        
        .loading {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .error {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        /* 评论区 */
        .comment-section {
            margin-top: 30px;
            background-color: #fff;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            padding: 24px;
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
        
        .comment-action-btn.delete-btn:hover {
            color: #ff4d4f;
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
        }
        
        .floor-comment-actions {
            margin-top: 6px;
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
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 16px;
            margin-top: 24px;
            padding: 16px;
            background-color: #f8f9fa;
            border-radius: 8px;
        }
        
        .pagination-btn {
            padding: 8px 16px;
            background-color: #fff;
            color: #333;
            border: 1px solid #e5e7eb;
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .pagination-btn:hover:not(:disabled) {
            background-color: #1890ff;
            color: #fff;
            border-color: #1890ff;
        }
        
        .pagination-btn:disabled {
            background-color: #f5f5f5;
            color: #ccc;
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
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .content-wrapper {
                padding: 20px 16px;
            }
            
            .album-header {
                flex-direction: column;
                padding: 24px;
            }
            
            .album-cover-large {
                width: 180px;
                height: 180px;
                margin: 0 auto;
            }
            
            .album-title-large {
                font-size: 24px;
                text-align: center;
            }
            
            .album-artist-large {
                justify-content: center;
            }
            
            .album-actions {
                justify-content: center;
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
    </style>
</head>
<body>
    <div class="container">

        <!-- 主内容区 -->
        <div class="main-content">
            <div class="content-wrapper">
                <div class="content-left">
                    <!-- 专辑头部 -->
                    <div class="album-header" id="albumHeader">
                        <div class="loading">加载中...</div>
                    </div>
                    
                    <!-- 简要百科 -->
                    <div class="album-encyclopedia" id="albumEncyclopedia" style="display: none;">
                        <div class="encyclopedia-header">
                            <h3 class="encyclopedia-title">📚 专辑百科</h3>
                            <button class="encyclopedia-toggle-btn" id="encyclopediaToggleBtn" onclick="toggleEncyclopedia()">
                                <span id="encyclopediaToggleText">展开</span>
                                <span class="toggle-icon" id="encyclopediaToggleIcon">▼</span>
                            </button>
                        </div>
                        <div class="encyclopedia-content" id="encyclopediaContent">
                            <div class="encyclopedia-loading">加载中...</div>
                        </div>
                    </div>
                    
                    <!-- 动态信息 -->
                    <div class="album-dynamic" id="albumDynamic" style="display: none;">
                        <div class="dynamic-item">
                            <span>🎵</span>
                            <span id="dynamicSongs">0</span> 首歌曲
                        </div>
                        <div class="dynamic-item">
                            <span>⏱</span>
                            <span id="dynamicTime">0</span>
                        </div>
                        <div class="dynamic-item">
                            <span>❤️</span>
                            <span id="dynamicSubscribed">0</span> 人收藏
                        </div>
                        <div class="dynamic-item">
                            <span>💬</span>
                            <span id="dynamicComment">0</span> 条评论
                        </div>
                        <div class="dynamic-item">
                            <span>📤</span>
                            <span id="dynamicShare">0</span> 次分享
                        </div>
                    </div>
                    
                    <!-- 歌曲列表 -->
                    <div class="song-list-section">
                        <div class="section-header">
                            <h2 class="section-title">歌曲列表</h2>
                        </div>
                        <div class="list-header">
                            <div class="col-1">序号</div>
                            <div class="col-2">歌曲</div>
                            <div class="col-3">歌手</div>
                            <div class="col-4">时长</div>
                            <div class="col-5">操作</div>
                        </div>
                        <div id="songList">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                    
                    <!-- 评论区 -->
                    <div class="comment-section">
                        <!-- 热门评论 -->
                        <div class="hot-comments-section">
                            <h3 class="hot-comments-title">热门评论</h3>
                            <div class="comments-list" id="hot-comments-list">
                                <!-- 热门评论将通过JavaScript动态生成 -->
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
                
                <div class="content-right">
                    <!-- 收藏这张专辑的人 -->
                    <div class="album-likers-section" id="albumLikersSection" style="display: none;">
                        <div class="album-likers-header">
                            <h3 class="album-likers-title">收藏这张专辑的人</h3>
                        </div>
                        <div class="album-likers-list" id="albumLikersList">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                    
                    <!-- Ta的其他热门专辑 -->
                    <div class="artist-albums-section" id="artistAlbumsSection" style="display: none;">
                        <div class="artist-albums-header">
                            <h3 class="artist-albums-title">Ta的其他热门专辑</h3>
                            <a class="view-all-link" id="viewAllAlbumsLink" href="#">
                                全部 <span class="arrow-icon">→</span>
                            </a>
                        </div>
                        <div class="artist-albums-list" id="artistAlbumsList">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script type="text/javascript">
        let albumId = null;
        let albumData = null;
        let isSubscribed = false;
        
        // 获取URL参数
        function getQueryParam(name) {
            const urlParams = new URLSearchParams(window.location.search);
            return urlParams.get(name);
        }
        
        // 获取专辑详情
        async function getAlbumDetail(id) {
            try {
                console.log('获取专辑详情，ID:', id);
                
                // 防御逻辑：如果 ID 是无效的，直接报错不发请求
                if (!id || id === 'undefined') {
                    console.error("错误：页面未收到有效的专辑 ID");
                    return null;
                }
                
                const cookie = localStorage.getItem('netease_cookie');
                console.log('当前cookie状态:', cookie ? '已登录' : '未登录');
                
                let url = 'http://localhost:3000/album?id=' + id;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('请求URL:', url);
                const response = await fetch(url);
                console.log('获取专辑详情响应状态:', response.status);
                
                const responseText = await response.text();
                console.log('获取专辑详情响应文本:', responseText);
                
                let data;
                try {
                    // 如果后端返回了重复 JSON，前端临时补救逻辑
                    let textToParse = responseText;
                    if (textToParse.includes('}{')) {
                        console.warn('检测到重复JSON，只取第一个');
                        textToParse = textToParse.split('}{')[0] + '}';
                    }
                    data = JSON.parse(textToParse);
                } catch (parseError) {
                    console.error('JSON解析失败:', parseError);
                    console.error('响应内容:', responseText);
                    return null;
                }
                
                if (data.code === 200) {
                    return data;
                } else {
                    console.error('获取专辑详情失败:', data);
                    return null;
                }
            } catch (error) {
                console.error('获取专辑详情失败:', error);
                return null;
            }
        }
        
        // 获取专辑动态信息
        async function getAlbumDynamic(id) {
            try {
                const response = await fetch('http://localhost:3000/album/detail/dynamic?id=' + id);
                const data = await response.json();
                
                if (data.code === 200) {
                    return data;
                } else {
                    console.error('获取专辑动态失败:', data);
                    return null;
                }
            } catch (error) {
                console.error('获取专辑动态失败:', error);
                return null;
            }
        }
        
        // 渲染专辑头部
        async function renderAlbumHeader() {
            const container = document.getElementById('albumHeader');
            
            try {
                const data = await getAlbumDetail(albumId);
                
                if (data && data.album) {
                    albumData = data.album;
                    albumData.songs = data.songs || [];
                    const album = data.album;
                    
                    // 调试：打印专辑数据结构
                    console.log('专辑数据:', album);
                    console.log('歌曲数量:', albumData.songs.length);
                    console.log('歌曲列表:', albumData.songs);
                    console.log('专辑封面字段检查 - picUrl:', album.picUrl, 'blurPicUrl:', album.blurPicUrl);
                    
                    // 兼容性获取专辑封面 URL
                    let coverUrl = album.picUrl || album.blurPicUrl || album.pic || album.cover || album.imgUrl || album.image;
                    
                    // 确保 coverUrl 是字符串
                    if (coverUrl && typeof coverUrl !== 'string') {
                        coverUrl = String(coverUrl);
                    }
                    
                    // 如果没有封面 URL，使用默认图片
                    if (!coverUrl) {
                        coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        console.warn('专辑封面 URL 不存在，使用默认图片');
                    } else {
                        console.log('专辑封面 URL:', coverUrl);
                    }
                    
                    const artistName = album.artists && album.artists.length > 0 ? album.artists.map(ar => ar.name).join(' / ') : '未知歌手';
                    const artistId = album.artists && album.artists.length > 0 ? album.artists[0].id : 0;
                    
                    const defaultCoverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                    
                    container.innerHTML = '<div class="album-cover-large">' +
                                   '<img src="' + coverUrl + '" alt="' + album.name + '" onerror="this.src=\'' + defaultCoverUrl + '\'">' +
                                   '</div>' +
                                   '<div class="album-info-large">' +
                                   '<div class="album-type">' + (album.type || '专辑') + '</div>' +
                                   '<h1 class="album-title-large">' + album.name + '</h1>' +
                                   '<div class="album-artist-large">' +
                                   '<a href="artist-detail.jsp?id=' + artistId + '">' + artistName + '</a>' +
                                   '</div>' +
                                   '<div class="album-meta">' +
                                   '发行时间：' + (album.publishTime ? new Date(album.publishTime).toLocaleDateString('zh-CN') : '未知') +
                                   '</div>' +
                                   '<div class="album-actions">' +
                                   '<button class="album-btn album-btn-primary" onclick="playAllSongs()">▶ 播放全部</button>' +
                                   '<button class="album-btn album-btn-secondary" id="subscribeBtn" onclick="toggleSubscribe()">❤️ 收藏</button>' +
                                   '</div>' +
                                   '</div>';
                    
                    // 渲染歌曲列表
                    renderSongList(albumData.songs || []);
                    
                    // 获取动态信息
                    renderAlbumDynamic();
                    
                    // 获取简要百科
                    renderAlbumEncyclopedia();
                    
                    // 获取喜欢这张专辑的人
                    renderAlbumLikers();
                    
                    // 获取歌手的其他热门专辑
                    renderArtistAlbums();
                } else {
                    container.innerHTML = '<div class="error">加载失败，请刷新重试</div>';
                }
            } catch (error) {
                console.error('渲染专辑头部失败:', error);
                container.innerHTML = '<div class="error">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染专辑动态信息
        async function renderAlbumDynamic() {
            try {
                console.log('获取专辑动态信息，专辑ID:', albumId);
                const data = await getAlbumDynamic(albumId);
                console.log('专辑动态API响应:', data);
                
                if (data) {
                    const dynamic = data;
                    
                    // 显示歌曲数量
                    const songCount = albumData && albumData.songs ? albumData.songs.length : 0;
                    document.getElementById('dynamicSongs').textContent = songCount;
                    
                    // 显示收藏数
                    const subCount = dynamic.subCount || 0;
                    document.getElementById('dynamicSubscribed').textContent = subCount;
                    
                    // 显示评论数
                    const commentCount = dynamic.commentCount || 0;
                    document.getElementById('dynamicComment').textContent = commentCount;
                    
                    // 显示分享数
                    const shareCount = dynamic.shareCount || 0;
                    document.getElementById('dynamicShare').textContent = shareCount;
                    
                    console.log('动态信息 - 歌曲数:', songCount, '收藏数:', subCount, '评论数:', commentCount, '分享数:', shareCount);
                    
                    // 计算总时长
                    if (albumData && albumData.songs) {
                        const totalMs = albumData.songs.reduce((sum, song) => sum + (song.dt || 0), 0);
                        const totalMinutes = Math.floor(totalMs / 60000);
                        const hours = Math.floor(totalMinutes / 60);
                        const minutes = totalMinutes % 60;
                        let timeText = minutes + '分钟';
                        if (hours > 0) {
                            timeText = hours + '小时' + minutes + '分钟';
                        }
                        document.getElementById('dynamicTime').textContent = timeText;
                    }
                    
                    document.getElementById('albumDynamic').style.display = 'flex';
                } else {
                    console.warn('专辑动态数据为空');
                }
            } catch (error) {
                console.error('渲染专辑动态失败:', error);
            }
        }
        
        // 获取专辑简要百科
        async function getAlbumEncyclopedia(id) {
            try {
                console.log('获取专辑简要百科，专辑ID:', id);
                const url = 'http://localhost:3000/ugc/album/get?id=' + id;
                console.log('请求URL:', url);
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const responseText = await response.text();
                console.log('响应原始文本:', responseText);
                
                let data;
                try {
                    data = JSON.parse(responseText);
                } catch (parseError) {
                    console.error('JSON解析失败:', parseError);
                    return null;
                }
                
                console.log('专辑简要百科响应:', data);
                
                if (data.code === 200) {
                    return data;
                } else {
                    console.warn('获取专辑简要百科失败，code:', data.code);
                    return null;
                }
            } catch (error) {
                console.error('获取专辑简要百科失败:', error);
                return null;
            }
        }
        
        // 渲染专辑简要百科
        async function renderAlbumEncyclopedia() {
            const container = document.getElementById('albumEncyclopedia');
            const contentContainer = document.getElementById('encyclopediaContent');
            
            try {
                const data = await getAlbumEncyclopedia(albumId);
                // console.log('渲染百科，完整数据:', data);
                
                if (data && data.code === 200) {
                    let content = '';
                    
                    const encyclopediaData = data.data || data;
                    // console.log('百科数据对象:', encyclopediaData);
                    
                    if (encyclopediaData.production) {
                        content = encyclopediaData.production;
                        // console.log('使用production字段');
                    } else if (encyclopediaData.description) {
                        content = encyclopediaData.description;
                        // console.log('使用description字段');
                    } else if (encyclopediaData.intro) {
                        content = encyclopediaData.intro;
                        // console.log('使用intro字段');
                    } else if (encyclopediaData.summary) {
                        content = encyclopediaData.summary;
                        // console.log('使用summary字段');
                    } else if (encyclopediaData.briefDesc) {
                        content = encyclopediaData.briefDesc;
                        // console.log('使用briefDesc字段');
                    } else if (encyclopediaData.desc) {
                        content = encyclopediaData.desc;
                        // console.log('使用desc字段');
                    } else if (encyclopediaData.content) {
                        content = encyclopediaData.content;
                        // console.log('使用content字段');
                    }
                    
                    // console.log('最终百科内容:', content);
                    
                    if (content && content.trim()) {
                        contentContainer.innerHTML = content;
                        container.style.display = 'block';
                        
                        setTimeout(() => {
                            const contentHeight = contentContainer.scrollHeight;
                            // console.log('内容高度:', contentHeight);
                            if (contentHeight <= 120) {
                                document.getElementById('encyclopediaToggleBtn').style.display = 'none';
                                contentContainer.classList.remove('collapsed');
                            } else {
                                contentContainer.classList.add('collapsed');
                            }
                        }, 100);
                    } else {
                        console.log('百科内容为空');
                        contentContainer.innerHTML = '<div class="encyclopedia-empty">暂无百科信息</div>';
                        document.getElementById('encyclopediaToggleBtn').style.display = 'none';
                        container.style.display = 'block';
                    }
                } else {
                    console.log('百科数据无效或code不为200');
                    contentContainer.innerHTML = '<div class="encyclopedia-empty">暂无百科信息</div>';
                    document.getElementById('encyclopediaToggleBtn').style.display = 'none';
                    container.style.display = 'block';
                }
            } catch (error) {
                console.error('渲染专辑简要百科失败:', error);
                contentContainer.innerHTML = '<div class="encyclopedia-empty">加载失败</div>';
                document.getElementById('encyclopediaToggleBtn').style.display = 'none';
                container.style.display = 'block';
            }
        }
        
        // 展开/收缩百科内容
        function toggleEncyclopedia() {
            const contentContainer = document.getElementById('encyclopediaContent');
            const toggleText = document.getElementById('encyclopediaToggleText');
            const toggleIcon = document.getElementById('encyclopediaToggleIcon');
            
            if (contentContainer.classList.contains('collapsed')) {
                contentContainer.classList.remove('collapsed');
                contentContainer.classList.add('expanded');
                toggleText.textContent = '收起';
                toggleIcon.classList.add('expanded');
            } else {
                contentContainer.classList.add('collapsed');
                contentContainer.classList.remove('expanded');
                toggleText.textContent = '展开';
                toggleIcon.classList.remove('expanded');
            }
        }
        
        // 获取歌手的热门专辑
        async function getArtistAlbums(artistId, limit = 5) {
            try {
                console.log('获取歌手热门专辑，歌手ID:', artistId);
                const url = 'http://localhost:3000/artist/album?id=' + artistId + '&limit=' + limit;
                console.log('请求URL:', url);
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const responseText = await response.text();
                console.log('响应原始文本:', responseText);
                
                let data;
                try {
                    data = JSON.parse(responseText);
                } catch (parseError) {
                    console.error('JSON解析失败:', parseError);
                    return null;
                }
                
                console.log('歌手专辑响应:', data);
                
                if (data.code === 200 && data.hotAlbums) {
                    return data.hotAlbums;
                } else if (data.code === 200 && data.albums) {
                    return data.albums;
                } else {
                    console.warn('获取歌手专辑失败，code:', data.code);
                    return null;
                }
            } catch (error) {
                console.error('获取歌手专辑失败:', error);
                return null;
            }
        }
        
        // 获取收藏专辑的用户列表
        async function getAlbumLikers(albumId, limit = 8) {
            try {
                console.log('获取收藏专辑的用户，专辑ID:', albumId);
                
                if (albumData && albumData.info) {
                    console.log('albumData.info存在，检查latestLikedUsers字段');
                    const latestLikedUsers = albumData.info.latestLikedUsers;
                    console.log('latestLikedUsers的值:', latestLikedUsers);
                    console.log('latestLikedUsers的类型:', typeof latestLikedUsers);
                    console.log('latestLikedUsers是否为数组:', Array.isArray(latestLikedUsers));
                    
                    if (latestLikedUsers && Array.isArray(latestLikedUsers) && latestLikedUsers.length > 0) {
                        console.log('从专辑详情中找到最近收藏者:', latestLikedUsers);
                        console.log('收藏者数量:', latestLikedUsers.length);
                        return latestLikedUsers;
                    } else {
                        console.log('latestLikedUsers不存在、不是数组或为空数组');
                        return [];
                    }
                } else {
                    console.log('专辑详情中没有找到收藏者信息');
                    if (albumData) {
                        console.log('albumData存在，检查结构...');
                        console.log('albumData的键:', Object.keys(albumData));
                        if (albumData.info) {
                            console.log('albumData.info存在，键:', Object.keys(albumData.info));
                        } else {
                            console.log('albumData.info不存在');
                        }
                    } else {
                        console.log('albumData不存在');
                    }
                    return [];
                }
            } catch (error) {
                console.error('获取收藏专辑用户失败:', error);
                return [];
            }
        }
        
        // 渲染收藏专辑的用户
        async function renderAlbumLikers() {
            const container = document.getElementById('albumLikersSection');
            const listContainer = document.getElementById('albumLikersList');
            
            try {
                const likers = await getAlbumLikers(albumId, 8);
                console.log('收藏专辑用户列表:', likers);
                
                if (likers && likers.length > 0) {
                    const displayLikers = likers.slice(0, 8);
                    
                    const likerElements = displayLikers.map(liker => {
                        const avatarUrl = liker.avatarUrl || liker.avatar || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = liker.nickname || liker.name || '未知用户';
                        const userId = liker.userId || liker.id;
                        
                        return '<div class="album-liker-item" onclick="window.location.href=\'user-detail.jsp?id=' + userId + '\'">' +
                               '<div class="album-liker-avatar">' +
                               '<img src="' + avatarUrl + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="album-liker-name" title="' + userName + '">' + userName + '</div>' +
                               '</div>';
                    });
                    
                    listContainer.innerHTML = likerElements.join('');
                    container.style.display = 'block';
                } else {
                    console.log('没有收藏者数据，可能是需要登录，隐藏收藏者区域');
                    container.style.display = 'none';
                }
            } catch (error) {
                console.error('渲染收藏专辑用户失败:', error);
                console.log('加载失败，可能是需要登录，隐藏收藏者区域');
                container.style.display = 'none';
            }
        }
        
        // 渲染歌手的热门专辑
        async function renderArtistAlbums() {
            const container = document.getElementById('artistAlbumsSection');
            const listContainer = document.getElementById('artistAlbumsList');
            const viewAllLink = document.getElementById('viewAllAlbumsLink');
            
            try {
                if (!albumData || !albumData.artists || albumData.artists.length === 0) {
                    console.log('无法获取歌手信息');
                    return;
                }
                
                const artistId = albumData.artists[0].id;
                const artistName = albumData.artists[0].name;
                console.log('歌手ID:', artistId, '歌手名称:', artistName);
                
                const albums = await getArtistAlbums(artistId, 5);
                console.log('歌手专辑列表:', albums);
                
                if (albums && albums.length > 0) {
                    const filteredAlbums = albums.filter(album => album.id !== albumId).slice(0, 5);
                    
                    if (filteredAlbums.length > 0) {
                        const albumElements = filteredAlbums.map(album => {
                            const coverUrl = album.picUrl || album.blurPicUrl || album.cover || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                            const albumName = album.name || '未知专辑';
                            const publishTime = album.publishTime ? new Date(album.publishTime).getFullYear() : '未知年份';
                            
                            return '<div class="artist-album-item" onclick="window.location.href=\'album-detail.jsp?id=' + album.id + '\'">' +
                                   '<div class="artist-album-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                                   '</div>' +
                                   '<div class="artist-album-info">' +
                                   '<div class="artist-album-name" title="' + albumName + '">' + albumName + '</div>' +
                                   '<div class="artist-album-meta">' + publishTime + '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        
                        listContainer.innerHTML = albumElements.join('');
                        
                        viewAllLink.href = 'artist-detail.jsp?id=' + artistId + '#albums';
                        viewAllLink.title = '查看' + artistName + '的全部专辑';
                        
                        container.style.display = 'block';
                    } else {
                        listContainer.innerHTML = '<div class="artist-album-empty">暂无其他专辑</div>';
                        container.style.display = 'block';
                    }
                } else {
                    listContainer.innerHTML = '<div class="artist-album-empty">暂无专辑信息</div>';
                    container.style.display = 'block';
                }
            } catch (error) {
                console.error('渲染歌手专辑失败:', error);
                listContainer.innerHTML = '<div class="artist-album-empty">加载失败</div>';
                container.style.display = 'block';
            }
        }
        
        // 渲染歌曲列表
        function renderSongList(songs) {
            const container = document.getElementById('songList');
            
            console.log('开始渲染歌曲列表，歌曲数量:', songs.length);
            
            if (songs.length > 0) {
                const songElements = songs.map((song, index) => {
                    const songName = song.name || '未知歌曲';
                    const artists = song.ar && song.ar.length > 0 ? song.ar.map(ar => ar.name).join('/') : '未知歌手';
                    const duration = formatDuration(song.dt || 0);
                    
                    // 兼容性获取歌曲封面 URL - 优先使用专辑封面
                    let coverUrl = (song.al && song.al.picUrl) || 
                                  (song.al && song.al.blurPicUrl) ||
                                  song.coverImgUrl || 
                                  song.picUrl || 
                                  albumData.picUrl || 
                                  albumData.blurPicUrl;
                    
                    // 确保 coverUrl 是字符串
                    if (coverUrl && typeof coverUrl !== 'string') {
                        coverUrl = String(coverUrl);
                    }
                    
                    // 调试日志：检查封面 URL
                    if (index === 0) {
                        console.log('第一首歌曲的封面信息:');
                        console.log('  song.al.picUrl:', song.al && song.al.picUrl);
                        console.log('  song.al.blurPicUrl:', song.al && song.al.blurPicUrl);
                        console.log('  song.coverImgUrl:', song.coverImgUrl);
                        console.log('  song.picUrl:', song.picUrl);
                        console.log('  albumData.picUrl:', albumData.picUrl);
                        console.log('  albumData.blurPicUrl:', albumData.blurPicUrl);
                        console.log('  最终使用的 coverUrl:', coverUrl);
                    }
                    
                    // 如果没有封面 URL，使用默认图片
                    if (!coverUrl) {
                        coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        console.warn('歌曲', songName, '没有封面 URL，使用默认图片');
                    }
                    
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
                    
                    const defaultCoverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                    
                    return '<div class="song-item-detail" data-song-id="' + song.id + '" data-song-name="' + songName + '" data-artists="' + artists + '" data-cover-url="' + coverUrl + '">' +
                           '<div class="col-1">' + (index + 1) + '</div>' +
                           '<div class="col-2">' +
                           '<div class="song-item-cover">' +
                           '<img src="' + coverUrl + '" alt="' + songName + '" onerror="this.src=\'' + defaultCoverUrl + '\'">' +
                           '</div>' +
                           '<div class="song-item-info">' +
                           '<div class="song-item-title"><a href="song-detail.jsp?id=' + song.id + '" class="song-title-link">' + songName + vipBadge + qualityBadge + '</a></div>' +
                           '<div class="song-item-artist">' + artists + '</div>' +
                           '</div>' +
                           '</div>' +
                           '<div class="col-3">' + artists + '</div>' +
                           '<div class="col-4">' + duration + '</div>' +
                           '<div class="col-5">' +
                           '<button class="play-song-btn" onclick="event.stopPropagation(); playSong(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')" title="播放">▶</button>' +
                           '<button class="add-to-playlist-btn" onclick="event.stopPropagation(); addSongToPlaylist(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')" title="添加到播放列表">📋</button>' +
                           '</div>' +
                           '</div>';
                });
                
                container.innerHTML = songElements.join('');
                
                // 为歌曲项添加点击事件
                document.querySelectorAll('.song-item-detail').forEach(function(item) {
                    item.addEventListener('click', function() {
                        const songId = this.dataset.songId;
                        const songName = this.dataset.songName;
                        const artists = this.dataset.artists;
                        const coverUrl = this.dataset.coverUrl;
                        playSong(songId, songName, artists, coverUrl);
                    });
                });
            } else {
                container.innerHTML = '<div class="error">暂无歌曲</div>';
            }
        }
        
        // 格式化时长
        function formatDuration(ms) {
            const seconds = Math.floor(ms / 1000);
            const minutes = Math.floor(seconds / 60);
            const remainingSeconds = seconds % 60;
            return minutes + ':' + remainingSeconds.toString().padStart(2, '0');
        }
        
        // 播放全部歌曲
        function playAllSongs() {
            if (!albumData || !albumData.songs || albumData.songs.length === 0) {
                alert('该专辑暂无歌曲');
                return;
            }
            
            const songs = albumData.songs.map(function(song) {
                // 兼容性获取歌曲封面 URL - 优先使用专辑封面
                let coverUrl = (song.al && song.al.picUrl) || 
                              (song.al && song.al.blurPicUrl) ||
                              song.coverImgUrl || 
                              song.picUrl || 
                              albumData.picUrl || 
                              albumData.blurPicUrl || '';
                
                // 确保 coverUrl 是字符串
                if (coverUrl && typeof coverUrl !== 'string') {
                    coverUrl = String(coverUrl);
                }
                
                return {
                    id: song.id,
                    name: song.name,
                    artists: song.ar.map(ar => ar.name).join(' / '),
                    ar: song.ar,
                    album: albumData.name,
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
            
            alert('开始播放专辑，共 ' + songs.length + ' 首歌曲');
        }
        
        // 收藏/取消收藏专辑
        async function toggleSubscribe() {
            const btn = document.getElementById('subscribeBtn');
            const t = isSubscribed ? 0 : 1;
            
            try {
                const response = await fetch('http://localhost:3000/album/sub?id=' + albumId + '&t=' + t);
                const data = await response.json();
                
                if (data.code === 200) {
                    isSubscribed = !isSubscribed;
                    if (isSubscribed) {
                        btn.textContent = '❤️ 已收藏';
                        btn.classList.add('active');
                        alert('收藏成功');
                    } else {
                        btn.textContent = '❤️ 收藏';
                        btn.classList.remove('active');
                        alert('已取消收藏');
                    }
                } else {
                    alert('操作失败，请稍后重试');
                }
            } catch (error) {
                console.error('收藏专辑失败:', error);
                alert('操作失败，请稍后重试');
            }
        }
        
        // 添加歌曲到播放列表
        function addSongToPlaylist(songId, songName, artistName, coverUrl) {
            try {
                const song = {
                    id: songId,
                    name: songName,
                    artists: artistName,
                    album: albumData ? albumData.name : '',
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
        
        // 播放单首歌曲
        async function playSong(songId, songName, artistName, coverUrl) {
            try {
                console.log('播放歌曲:', songId, songName, artistName);
                
                // 获取歌曲URL
                const response = await fetch('http://localhost:3000/song/url?id=' + songId);
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const audioUrl = data.data[0].url;
                    
                    if (!audioUrl) {
                        alert('该歌曲暂无播放权限');
                        return;
                    }
                    
                    const song = {
                        id: songId,
                        name: songName,
                        artists: artistName,
                        album: albumData ? albumData.name : '',
                        coverUrl: coverUrl,
                        audioUrl: audioUrl,
                        duration: 0
                    };
                    
                    // 添加到播放列表并播放
                    if (typeof addToPlaylist === 'function') {
                        addToPlaylist(song);
                    }
                    
                    if (typeof playSongInPlayer === 'function') {
                        playSongInPlayer(song);
                    }
                } else {
                    alert('获取歌曲播放链接失败');
                }
            } catch (error) {
                console.error('播放歌曲失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 评论分页状态
        const commentPagination = {
            currentPage: 1,
            pageSize: 20,
            totalComments: 0,
            totalPages: 1
        };
        
        // 格式化评论时间
        function formatCommentTime(timestamp) {
            if (!timestamp) return '';
            
            const now = Date.now();
            const diff = now - timestamp;
            const minute = 60 * 1000;
            const hour = 60 * minute;
            const day = 24 * hour;
            const week = 7 * day;
            const month = 30 * day;
            const year = 365 * day;
            
            if (diff < minute) {
                return '刚刚';
            } else if (diff < hour) {
                return Math.floor(diff / minute) + '分钟前';
            } else if (diff < day) {
                return Math.floor(diff / hour) + '小时前';
            } else if (diff < week) {
                return Math.floor(diff / day) + '天前';
            } else if (diff < month) {
                return Math.floor(diff / week) + '周前';
            } else if (diff < year) {
                return Math.floor(diff / month) + '个月前';
            } else {
                return Math.floor(diff / year) + '年前';
            }
        }
        
        // 获取专辑评论
        async function getAlbumComments(limit = 20, offset = 0) {
            try {
                const url = 'http://localhost:3000/comment/album?id=' + albumId + '&limit=' + limit + '&offset=' + offset;
                console.log('获取专辑评论URL:', url);
                const response = await fetch(url);
                const data = await response.json();
                console.log('获取专辑评论响应:', data);
                
                if (data.code === 200) {
                    const comments = data.comments || [];
                    const total = data.total || 0;
                    console.log('专辑评论数量:', comments.length, '总数:', total);
                    return { comments, total };
                } else {
                    console.error('获取专辑评论失败，code:', data.code, 'message:', data.message);
                    return { comments: [], total: 0 };
                }
            } catch (error) {
                console.error('获取专辑评论失败:', error);
                return { comments: [], total: 0 };
            }
        }
        
        // 获取热门评论
        async function getHotComments(limit = 10) {
            try {
                const url = 'http://localhost:3000/comment/hot?id=' + albumId + '&type=3&limit=' + limit;
                console.log('获取热门评论URL:', url);
                const response = await fetch(url);
                const data = await response.json();
                console.log('获取热门评论响应:', data);
                
                if (data.code === 200) {
                    let hotComments = data.hotComments || [];
                    if (hotComments.length === 0 && data.comments && data.comments.length > 0) {
                        hotComments = data.comments;
                    }
                    console.log('热门评论数量:', hotComments.length);
                    console.log('热门评论第一条数据:', hotComments[0]);
                    return hotComments;
                } else {
                    console.error('获取热门评论失败，code:', data.code, 'message:', data.message);
                    return [];
                }
            } catch (error) {
                console.error('获取热门评论失败:', error);
                return [];
            }
        }
        
        // 获取楼层评论
        async function getFloorComments(parentCommentId, limit = 20) {
            try {
                const url = 'http://localhost:3000/comment/floor?parentCommentId=' + parentCommentId + '&id=' + albumId + '&type=3&limit=' + limit;
                console.log('获取楼层评论URL:', url);
                const response = await fetch(url);
                const data = await response.json();
                console.log('获取楼层评论响应:', data);
                
                if (data.code === 200) {
                    const comments = data.comments || data.data?.comments || [];
                    console.log('楼层评论数量:', comments.length);
                    console.log('楼层评论第一条数据:', comments[0]);
                    return comments;
                } else {
                    console.error('获取楼层评论失败，code:', data.code, 'message:', data.message);
                    return [];
                }
            } catch (error) {
                console.error('获取楼层评论失败:', error);
                return [];
            }
        }
        
        // 渲染热门评论
        async function renderHotComments() {
            const container = document.getElementById('hot-comments-list');
            
            try {
                const comments = await getHotComments();
                if (comments.length > 0) {
                    console.log('热门评论第一条完整数据:', comments[0]);
                    const commentElements = comments.map(comment => {
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.beReplied ? comment.beReplied.length : 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        const currentUserId = localStorage.getItem('netease_user_id');
                        const canDelete = currentUserId && currentUserId === String(userId);
                        
                        console.log('评论ID:', commentId, 'beReplied字段:', comment.beReplied, '最终replyCount:', replyCount);
                        
                        let deleteButton = '';
                        if (canDelete) {
                            deleteButton = '<button class="comment-action-btn delete-btn" onclick="deleteComment(\'' + commentId + '\')">' +
                                          '🗑️ 删除' +
                                          '</button>';
                        }
                        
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
                               deleteButton +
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
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无热门评论</div>';
                }
            } catch (error) {
                console.error('渲染热门评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染最新评论
        async function renderNewComments() {
            const container = document.getElementById('comments-list');
            
            try {
                const offset = (commentPagination.currentPage - 1) * commentPagination.pageSize;
                const result = await getAlbumComments(commentPagination.pageSize, offset);
                const comments = result.comments;
                const total = result.total;
                
                commentPagination.totalComments = total;
                commentPagination.totalPages = Math.ceil(total / commentPagination.pageSize) || 1;
                
                const totalCountEl = document.getElementById('comment-total-count');
                if (totalCountEl) {
                    totalCountEl.textContent = `(共 ${total} 条)`;
                }
                
                updatePaginationControls();
                
                if (comments.length > 0) {
                    const commentElements = comments.map(comment => {
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.beReplied ? comment.beReplied.length : 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        const currentUserId = localStorage.getItem('netease_user_id');
                        const canDelete = currentUserId && currentUserId === String(userId);
                        
                        let deleteButton = '';
                        if (canDelete) {
                            deleteButton = '<button class="comment-action-btn delete-btn" onclick="deleteComment(\'' + commentId + '\')">' +
                                          '🗑️ 删除' +
                                          '</button>';
                        }
                        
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
                               deleteButton +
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
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">暂无评论</div>';
                }
            } catch (error) {
                console.error('渲染最新评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">加载失败，请刷新重试</div>';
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
                let url = 'http://localhost:3000/comment?t=1&type=3&id=' + albumId + '&content=' + encodeURIComponent(textarea.value);
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('发送评论响应:', data);
                
                if (data.code === 200) {
                    alert('评论成功！');
                    textarea.value = '';
                    await renderNewComments();
                } else {
                    alert('评论失败: ' + (data.message || '请先登录网易云音乐账号'));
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
                let url = 'http://localhost:3000/comment/like?id=' + albumId + '&cid=' + commentId + '&t=' + t + '&type=3';
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('点赞评论响应:', data);
                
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
                    alert('点赞失败: ' + (data.message || '请先登录网易云音乐账号'));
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
                let url = 'http://localhost:3000/hug/comment?uid=' + userId + '&cid=' + commentId + '&sid=' + albumId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('抱一抱评论响应:', data);
                
                if (data.code === 200) {
                    alert('抱一抱成功！');
                } else {
                    alert('抱一抱失败: ' + (data.message || '请先登录网易云音乐账号'));
                }
            } catch (error) {
                console.error('抱一抱失败:', error);
                alert('抱一抱失败，请重试');
            }
        }
        
        // 删除评论
        async function deleteComment(commentId) {
            if (!confirm('确定要删除这条评论吗？')) {
                return;
            }
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:3000/comment?t=0&type=3&id=' + albumId + '&commentId=' + commentId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('删除评论响应:', data);
                
                if (data.code === 200) {
                    alert('删除成功！');
                    await renderHotComments();
                    await renderNewComments();
                } else {
                    alert('删除失败: ' + (data.message || '请先登录网易云音乐账号'));
                }
            } catch (error) {
                console.error('删除评论失败:', error);
                alert('删除评论失败，请重试');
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
                let url = 'http://localhost:3000/comment?t=2&type=3&id=' + albumId + '&content=' + encodeURIComponent(textarea.value) + '&commentId=' + commentId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('发送回复响应:', data);
                
                if (data.code === 200) {
                    alert('回复成功！');
                    hideReplyInput(commentId);
                    await renderNewComments();
                } else {
                    alert('回复失败: ' + (data.message || '请先登录网易云音乐账号'));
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
            
            if (commentPagination.totalComments > 0) {
                paginationContainer.style.display = 'block';
                
                currentPageEl.textContent = commentPagination.currentPage;
                totalPagesEl.textContent = commentPagination.totalPages;
                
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
            
            await renderNewComments();
            
            const commentsSection = document.querySelector('.comment-section');
            if (commentsSection) {
                commentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }
        
        // 加载评论
        async function loadComments() {
            commentPagination.currentPage = 1;
            commentPagination.totalComments = 0;
            commentPagination.totalPages = 1;
            
            const hotCommentsList = document.getElementById('hot-comments-list');
            const commentsList = document.getElementById('comments-list');
            const totalCountEl = document.getElementById('comment-total-count');
            
            if (hotCommentsList) {
                hotCommentsList.innerHTML = '';
            }
            if (commentsList) {
                commentsList.innerHTML = '';
            }
            if (totalCountEl) {
                totalCountEl.textContent = '';
            }
            
            await renderHotComments();
            await renderNewComments();
        }
        
        // 页面加载完成后初始化
        window.addEventListener('load', function() {
            albumId = getQueryParam('id');
            
            // 防御逻辑：如果 ID 是无效的，直接报错不发请求
            if (!albumId || albumId === 'undefined') {
                console.error("错误：页面未收到有效的专辑 ID");
                document.getElementById('albumHeader').innerHTML = '<div class="error">专辑信息不存在</div>';
                document.getElementById('songList').innerHTML = '<div class="error">专辑信息不存在</div>';
            } else {
                renderAlbumHeader();
                loadComments();
            }
        });
    </script>
</body>
</html>
