<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>节目详情 - 网易云音乐</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: #f5f5f5;
            color: #333;
        }
        
        .container {
            max-width: 160vh !important;
            margin: 0 auto;
            padding: 20px;
        }
        
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: white;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.3s;
            margin-bottom: 20px;
            border: 1px solid #e0e0e0;
        }
        
        .back-btn:hover {
            background: #f0f0f0;
            transform: translateX(-4px);
        }
        
        /* 节目头部信息 */
        .program-header {
            background: linear-gradient(135deg, #0644b5 0%, #ffffff 100%);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 32px;
            color: white;
            display: flex;
            gap: 24px;
        }
        
        .program-cover {
            width: 200px;
            height: 200px;
            border-radius: 12px;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
        }
        
        .program-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .program-info {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .program-name {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 12px;
        }
        
        .program-dj {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .program-dj img {
            width: 24px;
            height: 24px;
            border-radius: 50%;
        }
        
        .program-radio {
            font-size: 14px;
            opacity: 0.85;
            margin-bottom: 16px;
        }
        
        .program-desc {
            font-size: 14px;
            opacity: 0.85;
            line-height: 1.6;
            margin-bottom: 20px;
            max-height: 80px;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 4;
            -webkit-box-orient: vertical;
        }
        
        .program-stats {
            display: flex;
            gap: 24px;
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 20px;
        }
        
        .program-stat {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .program-actions {
            display: flex;
            gap: 12px;
        }
        
        .action-btn {
            padding: 12px 28px;
            border-radius: 20px;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .action-btn.primary {
            background: white;
            color: #1e3c72;
        }
        
        .action-btn.primary:hover {
            background: #f0f0f0;
            transform: scale(1.05);
        }
        
        .action-btn.secondary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .action-btn.secondary:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        /* 歌曲信息 */
        .song-info-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 24px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
            margin-bottom: 20px;
            padding-bottom: 12px;
            border-bottom: 2px solid #e9ecef;
        }
        
        .song-detail {
            display: flex;
            gap: 20px;
            align-items: center;
        }
        
        .song-cover {
            width: 120px;
            height: 120px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-meta {
            flex: 1;
        }
        
        .song-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }
        
        .song-artist {
            font-size: 14px;
            color: #666;
            margin-bottom: 8px;
        }
        
        .song-album {
            font-size: 14px;
            color: #999;
            margin-bottom: 12px;
        }
        
        .song-tags {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        
        .song-tag {
            padding: 4px 12px;
            background: #f0f0f0;
            border-radius: 12px;
            font-size: 12px;
            color: #666;
        }
        
        .song-tag.vip {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
            color: white;
        }
        
        .song-tag.hq {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
        }
        
        .song-tag.sq {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
        }
        
        /* 播放控制 */
        .play-controls {
            display: flex;
            gap: 12px;
            margin-top: 20px;
        }
        
        .play-btn {
            flex: 1;
            padding: 14px;
            border-radius: 12px;
            border: none;
            cursor: pointer;
            font-size: 16px;
            font-weight: 600;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .play-btn.primary {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
        }
        
        .play-btn.primary:hover {
            transform: scale(1.02);
            box-shadow: 0 4px 12px rgba(30, 60, 114, 0.4);
        }
        
        .play-btn.secondary {
            background: #f0f0f0;
            color: #333;
        }
        
        .play-btn.secondary:hover {
            background: #e0e0e0;
        }
        
        .play-btn .fa-heart {
            transition: all 0.3s;
        }
        
        .play-btn .fa-heart.liked {
            color: #ff4757;
            animation: heartBeat 0.3s ease-in-out;
        }
        
        @keyframes heartBeat {
            0% { transform: scale(1); }
            50% { transform: scale(1.3); }
            100% { transform: scale(1); }
        }
        
        /* 评论区域 */
        .comments-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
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
            border-top: 4px solid #1e3c72;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-size: 16px;
        }
        
        /* 评论区域 */
        .comments-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .comment-item {
            display: flex;
            gap: 16px;
            padding: 20px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .comment-item:last-child {
            border-bottom: none;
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
            min-width: 0;
        }
        
        .comment-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }
        
        .comment-user {
            font-size: 14px;
            font-weight: 500;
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
        
        .comment-action {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 12px;
            color: #999;
            cursor: pointer;
            transition: color 0.3s;
        }
        
        .comment-action:hover {
            color: #1e3c72;
        }
        
        .comment-action.liked {
            color: #1e3c72;
        }
        
        .comment-input-wrapper {
            margin-bottom: 24px;
        }
        
        .comment-input-box {
            display: flex;
            gap: 12px;
            align-items: flex-start;
        }
        
        .comment-input-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .comment-input-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .comment-input-main {
            flex: 1;
            min-width: 0;
        }
        
        .comment-textarea {
            width: 100%;
            min-height: 80px;
            padding: 12px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            line-height: 1.6;
            resize: vertical;
            outline: none;
            transition: border-color 0.3s;
            font-family: inherit;
        }
        
        .comment-textarea:focus {
            border-color: #1e3c72;
        }
        
        .comment-textarea::placeholder {
            color: #999;
        }
        
        .comment-input-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 8px;
        }
        
        .comment-char-count {
            font-size: 12px;
            color: #999;
        }
        
        .comment-char-count.warning {
            color: #ff9800;
        }
        
        .comment-char-count.error {
            color: #f44336;
        }
        
        .comment-submit-btn {
            padding: 8px 24px;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .comment-submit-btn:hover {
            transform: scale(1.02);
            box-shadow: 0 4px 12px rgba(30, 60, 114, 0.4);
        }
        
        .comment-submit-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .comment-delete-btn {
            display: flex;
            align-items: center;
            gap: 6px;
            color: #999;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.3s;
            margin-left: auto;
        }
        
        .comment-delete-btn:hover {
            color: #f44336;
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
            color: #0644b5;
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
        
        /* 热门评论区域 */
        .hot-comments-section {
            margin-bottom: 32px;
        }
        
        .hot-comments-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 2px solid #0644b5;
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
            border-color: #0644b5;
        }
        
        .reply-buttons {
            display: flex;
            gap: 8px;
            margin-top: 8px;
            justify-content: flex-end;
        }
        
        .reply-submit-btn {
            padding: 6px 16px;
            background-color: #0644b5;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-submit-btn:hover {
            background-color: #1e3c72;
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
            color: #0644b5;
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
            background-color: #0644b5;
            color: #fff;
            border-color: #0644b5;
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
        
        /* 最新评论区域 */
        .new-comments-section {
            margin-top: 32px;
        }
        
        .new-comments-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 2px solid #0644b5;
        }
        
        .comments-list {
            display: flex;
            flex-direction: column;
            gap: 0;
        }
        
        /* 更多节目区域 */
        .more-programs-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .more-programs-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
        }
        
        .more-programs-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .more-program-item {
            display: flex;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .more-program-item:hover {
            background: #f8f9fa;
        }
        
        .more-program-cover {
            width: 60px;
            height: 60px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .more-program-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .more-program-info {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .more-program-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .more-program-desc {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .more-program-time {
            font-size: 12px;
            color: #999;
            margin-top: 4px;
        }
        
        /* 分页控制 */
        .pagination {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #f0f0f0;
        }
        
        .pagination-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            background: white;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .pagination-btn:hover:not(:disabled) {
            background: #f8f9fa;
            border-color: #1e3c72;
            color: #1e3c72;
        }
        
        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination-info {
            font-size: 14px;
            color: #666;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .container {
                padding: 12px;
            }
            
            .program-header {
                flex-direction: column;
                text-align: center;
                padding: 20px;
            }
            
            .program-cover {
                width: 150px;
                height: 150px;
                margin: 0 auto;
            }
            
            .program-name {
                font-size: 22px;
            }
            
            .program-stats {
                justify-content: center;
                flex-wrap: wrap;
            }
            
            .program-actions {
                justify-content: center;
                flex-wrap: wrap;
            }
            
            .song-detail {
                flex-direction: column;
                text-align: center;
            }
            
            .song-cover {
                width: 100px;
                height: 100px;
                margin: 0 auto;
            }
            
            .play-controls {
                flex-direction: column;
            }
            
            .comments-section {
                padding: 16px;
            }
            
            .comment-item {
                padding: 16px 0;
            }
            
            .pagination {
                flex-wrap: wrap;
                gap: 12px;
            }
            
            .pagination-btn {
                padding: 6px 12px;
                font-size: 13px;
            }
        }
        
        @media (min-width: 769px) and (max-width: 1024px) {
            .program-header {
                padding: 24px;
            }
            
            .program-cover {
                width: 180px;
                height: 180px;
            }
            
            .program-name {
                font-size: 26px;
            }
        }
        
        /* 分享对话框 */
        .share-modal {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 1000;
        }
        
        .share-modal-content {
            background: white;
            border-radius: 12px;
            width: 90%;
            max-width: 500px;
            max-height: 90vh;
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }
        
        .share-modal-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 16px 20px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .share-modal-header h3 {
            margin: 0;
            font-size: 18px;
            font-weight: 600;
            color: #333;
        }
        
        .share-modal-close {
            background: none;
            border: none;
            font-size: 20px;
            color: #999;
            cursor: pointer;
            transition: color 0.3s;
            padding: 4px;
        }
        
        .share-modal-close:hover {
            color: #333;
        }
        
        .share-modal-body {
            padding: 20px;
        }
        
        .share-textarea {
            width: 100%;
            min-height: 120px;
            padding: 12px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            line-height: 1.6;
            resize: vertical;
            outline: none;
            transition: border-color 0.3s;
        }
        
        .share-textarea:focus {
            border-color: #1e3c72;
        }
        
        .share-textarea-footer {
            display: flex;
            justify-content: flex-end;
            margin-top: 8px;
        }
        
        .share-char-count {
            font-size: 12px;
            color: #999;
        }
        
        .share-char-count.warning {
            color: #ff9800;
        }
        
        .share-char-count.error {
            color: #f44336;
        }
        
        .share-modal-footer {
            display: flex;
            gap: 12px;
            padding: 16px 20px;
            border-top: 1px solid #f0f0f0;
        }
        
        .share-btn {
            flex: 1;
            padding: 10px 24px;
            border-radius: 8px;
            border: none;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .share-btn.cancel {
            background: #f0f0f0;
            color: #666;
        }
        
        .share-btn.cancel:hover {
            background: #e0e0e0;
        }
        
        .share-btn.confirm {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
        }
        
        .share-btn.confirm:hover {
            transform: scale(1.02);
            box-shadow: 0 4px 12px rgba(30, 60, 114, 0.4);
        }
        
        .share-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="back-btn" onclick="goBack()">
            <i class="fas fa-arrow-left"></i>
            返回
        </div>
        
        <!-- 节目头部信息 -->
        <div class="program-header" id="programHeader">
            <div class="loading">
                <div class="loading-spinner"></div>
                加载中...
            </div>
        </div>
        
        <!-- 歌曲信息 -->
        <div class="song-info-section" id="songInfo" style="display: none;">
            <div class="section-title">歌曲信息</div>
            <div class="song-detail" id="songDetail">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
            <div class="play-controls">
                <button class="play-btn primary" onclick="playProgram()">
                    <i class="fas fa-play"></i>
                    播放
                </button>
                <button class="play-btn secondary" onclick="likeProgram()">
                    <i class="fas fa-heart" id="likeProgramIcon"></i>
                    <span id="likeProgramText">点赞</span>
                </button>
                <button class="play-btn secondary" onclick="shareProgram()">
                    <i class="fas fa-share-alt"></i>
                    分享
                </button>
                <button class="play-btn secondary" onclick="addToPlaylist()">
                    <i class="fas fa-plus"></i>
                    添加到歌单
                </button>
            </div>
        </div>
        <!-- 更多节目区域 -->
        <div class="more-programs-section" id="moreProgramsSection" style="display: none;">
            <div class="more-programs-title">更多节目</div>
            <div class="more-programs-list" id="moreProgramsList">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        <!-- 评论区 -->
        <div class="comments-section">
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
                <div class="comment-input-wrapper">
                    <div class="comment-input-box">
                        <div class="comment-input-avatar">
                            <img src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square" alt="用户头像">
                        </div>
                        <div class="comment-input-main">
                            <textarea class="comment-textarea" id="comment-textarea" placeholder="写下你的评论..." maxlength="140"></textarea>
                            <div class="comment-input-footer">
                                <span class="comment-char-count" id="commentCharCount">0/140</span>
                                <button class="comment-submit-btn" onclick="submitComment()">发送</button>
                            </div>
                        </div>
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
    
    <script>
        let programId = '';
        let trackId = '';
        let programData = null;
        let songData = null;
        let isProgramLiked = false;
        let currentShareType = '';
        let currentShareId = '';
        
        // 更多节目相关变量
        let radioId = '';
        let morePrograms = [];
        
        // 评论相关变量
        const commentPagination = {
            currentPage: 1,
            pageSize: 20,
            totalComments: 0,
            totalPages: 1
        };
        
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
        
        // 格式化时长
        function formatDuration(ms) {
            if (!ms) return '0:00';
            const seconds = Math.floor(ms / 1000);
            const minutes = Math.floor(seconds / 60);
            const remainingSeconds = seconds % 60;
            return minutes + ':' + (remainingSeconds < 10 ? '0' : '') + remainingSeconds;
        }
        
        // 格式化日期
        function formatDate(timestamp) {
            if (!timestamp) return '';
            const date = new Date(timestamp);
            const now = new Date();
            const diff = now - date;
            
            const minutes = Math.floor(diff / 60000);
            const hours = Math.floor(diff / 3600000);
            const days = Math.floor(diff / 86400000);
            
            if (minutes < 60) {
                return minutes + '分钟前';
            } else if (hours < 24) {
                return hours + '小时前';
            } else if (days < 7) {
                return days + '天前';
            } else {
                return date.toLocaleDateString('zh-CN');
            }
        }
        
        // 格式化评论时间
        function formatCommentTime(timestamp) {
            if (!timestamp) return '';
            const date = new Date(timestamp);
            const now = new Date();
            const diff = now - date;
            
            const minute = 60 * 1000;
            const hour = 60 * minute;
            const day = 24 * hour;
            const month = 30 * day;
            const year = 12 * month;
            
            if (diff < minute) {
                return '刚刚';
            } else if (diff < hour) {
                return Math.floor(diff / minute) + '分钟前';
            } else if (diff < day) {
                return Math.floor(diff / hour) + '小时前';
            } else if (diff < month) {
                return Math.floor(diff / day) + '天前';
            } else if (diff < year) {
                return Math.floor(diff / month) + '个月前';
            } else {
                return Math.floor(diff / year) + '年前';
            }
        }
        
        // 返回
        function goBack() {
            window.history.back();
        }
        
        // 加载节目详情
        async function loadProgramDetail() {
            try {
                const urlParams = new URLSearchParams(window.location.search);
                programId = urlParams.get('id');
                trackId = urlParams.get('trackId');
                
                if (!programId) {
                    alert('节目ID不存在');
                    return;
                }
                
                const url = 'http://localhost:3000/dj/program/detail?id=' + programId;
                console.log('请求节目详情URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('节目详情响应:', data);
                
                if (data.code === 200 && data.program) {
                    programData = data.program;
                    
                    // 如果URL中没有trackId，尝试从节目数据中获取
                    if (!trackId && programData.mainTrackId) {
                        trackId = programData.mainTrackId;
                    }
                    
                    renderProgramHeader();
                    renderSongInfo();
                    
                    // 加载评论
                    renderNewComments();
                } else {
                    document.getElementById('programHeader').innerHTML = '<div class="empty-state">加载失败</div>';
                }
            } catch (error) {
                console.error('加载节目详情失败:', error);
                document.getElementById('programHeader').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染节目头部
        function renderProgramHeader() {
            const container = document.getElementById('programHeader');
            
            const coverUrl = programData.coverUrl || programData.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=program%20cover%2C%20high%20quality&image_size=square';
            const name = programData.name || '未知节目';
            const djName = programData.dj?.nickname || programData.creatorName || '未知主播';
            const djAvatar = programData.dj?.avatarUrl || '';
            const radioName = programData.radio?.name || '未知电台';
            const desc = programData.description || programData.desc || '';
            const createTime = programData.createTime || 0;
            const playCount = programData.listenerCount || programData.playCount || 0;
            const likedCount = programData.likedCount || 0;
            const commentCount = programData.commentCount || 0;
            const duration = programData.duration || programData.mainSong?.duration || 0;
            
            // 获取电台ID
            radioId = programData.radio?.id || programData.radioId || '';
            
            // 加载更多节目
            if (radioId) {
                loadMorePrograms();
            }
            
            container.innerHTML = `
                <div class="program-cover">
                    <img src="` + coverUrl + `" alt="` + name + `">
                </div>
                <div class="program-info">
                    <div class="program-name">` + name + `</div>
                    <div class="program-dj">
                        <img src="` + djAvatar + `" alt="` + djName + `">
                        <span>` + djName + `</span>
                    </div>
                    <div class="program-radio">
                        <i class="fas fa-broadcast-tower"></i>
                        ` + radioName + `
                    </div>
                    <div class="program-desc">` + desc + `</div>
                    <div class="program-stats">
                        <div class="program-stat">
                            <i class="fas fa-clock"></i>
                            ` + formatDuration(duration) + `
                        </div>
                        <div class="program-stat">
                            <i class="fas fa-calendar"></i>
                            ` + formatDate(createTime) + `
                        </div>
                        <div class="program-stat">
                            <i class="fas fa-headphones"></i>
                            ` + formatNumber(playCount) + `
                        </div>
                        <div class="program-stat">
                            <i class="fas fa-heart"></i>
                            ` + formatNumber(likedCount) + `
                        </div>
                        <div class="program-stat">
                            <i class="fas fa-comment"></i>
                            ` + formatNumber(commentCount) + `
                        </div>
                    </div>
                    <div class="program-actions">
                        <button class="action-btn primary" onclick="playProgram()">
                            <i class="fas fa-play"></i>
                            播放
                        </button>
                        <button class="action-btn secondary" onclick="likeProgram()">
                            <i class="fas fa-heart"></i>
                            喜欢
                        </button>
                        <button class="action-btn secondary" onclick="shareProgram()">
                            <i class="fas fa-share"></i>
                            分享
                        </button>
                    </div>
                </div>
            `;
        }
        
        // 渲染歌曲信息
        function renderSongInfo() {
            const container = document.getElementById('songDetail');
            const mainSong = programData.mainSong;
            
            if (!mainSong) {
                document.getElementById('songInfo').style.display = 'none';
                return;
            }
            
            document.getElementById('songInfo').style.display = 'block';
            
            songData = {
                id: mainSong.id,
                name: mainSong.name,
                ar: mainSong.artists || [],
                al: mainSong.album,
                dt: mainSong.duration
            };
            
            const coverUrl = mainSong.album?.picUrl || mainSong.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=song%20cover%2C%20high%20quality&image_size=square';
            const songName = mainSong.name || '未知歌曲';
            const artistNames = mainSong.artists?.map(a => a.name).join(' / ') || '未知歌手';
            const albumName = mainSong.album?.name || '未知专辑';
            const fee = mainSong.fee || 0;
            const privilege = programData.privilege || {};
            
            let tags = [];
            if (fee > 0) {
                tags.push('<span class="song-tag vip">VIP</span>');
            }
            if (privilege.maxbr >= 999000) {
                tags.push('<span class="song-tag sq">SQ</span>');
            } else if (privilege.maxbr >= 320000) {
                tags.push('<span class="song-tag hq">HQ</span>');
            }
            
            container.innerHTML = `
                <div class="song-cover">
                    <img src="` + coverUrl + `" alt="` + songName + `">
                </div>
                <div class="song-meta">
                    <div class="song-title">` + songName + `</div>
                    <div class="song-artist">` + artistNames + `</div>
                    <div class="song-album">专辑：` + albumName + `</div>
                    <div class="song-tags">` + tags.join('') + `</div>
                </div>
            `;
        }
        
        // 获取节目评论
        async function getProgramComments(limit = 20, offset = 0) {
            try {
                const url = 'http://localhost:3000/comment/dj?id=' + programId + '&limit=' + limit + '&offset=' + offset;
                console.log('获取节目评论URL:', url);
                const response = await fetch(url);
                const data = await response.json();
                console.log('获取节目评论响应:', data);
                
                if (data.code === 200) {
                    const comments = data.comments || [];
                    const total = data.total || 0;
                    console.log('节目评论数量:', comments.length, '总数:', total);
                    return { comments, total };
                } else {
                    console.error('获取节目评论失败，code:', data.code, 'message:', data.message);
                    return { comments: [], total: 0 };
                }
            } catch (error) {
                console.error('获取节目评论失败:', error);
                return { comments: [], total: 0 };
            }
        }
        
        // 获取热门评论
        async function getHotComments(limit = 10) {
            try {
                const url = 'http://localhost:3000/comment/hot?id=' + programId + '&type=4&limit=' + limit;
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
                const url = 'http://localhost:3000/comment/floor?parentCommentId=' + parentCommentId + '&id=' + programId + '&type=4&limit=' + limit;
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
                const result = await getProgramComments(commentPagination.pageSize, offset);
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
        
        // 更新分页控件
        function updatePaginationControls() {
            const paginationContainer = document.getElementById('pagination-container');
            const prevBtn = document.getElementById('prev-page');
            const nextBtn = document.getElementById('next-page');
            const currentPageEl = document.getElementById('current-page');
            const totalPagesEl = document.getElementById('total-pages');
            
            if (commentPagination.totalPages > 1) {
                paginationContainer.style.display = 'flex';
                prevBtn.disabled = commentPagination.currentPage <= 1;
                nextBtn.disabled = commentPagination.currentPage >= commentPagination.totalPages;
                currentPageEl.textContent = commentPagination.currentPage;
                totalPagesEl.textContent = commentPagination.totalPages;
            } else {
                paginationContainer.style.display = 'none';
            }
        }
        
        // 切换页面
        async function changePage(delta) {
            const newPage = commentPagination.currentPage + delta;
            if (newPage >= 1 && newPage <= commentPagination.totalPages) {
                commentPagination.currentPage = newPage;
                await renderNewComments();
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
                let url = 'http://localhost:3000/comment?t=1&type=4&id=' + programId + '&content=' + encodeURIComponent(textarea.value);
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
                let url = 'http://localhost:3000/comment/like?id=' + programId + '&cid=' + commentId + '&t=' + t + '&type=4';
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
                let url = 'http://localhost:3000/hug/comment?uid=' + userId + '&cid=' + commentId + '&sid=' + programId;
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
                let url = 'http://localhost:3000/comment?t=0&type=4&id=' + programId + '&commentId=' + commentId;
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
                let url = 'http://localhost:3000/comment?t=2&type=4&id=' + programId + '&content=' + encodeURIComponent(textarea.value) + '&commentId=' + commentId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('提交回复响应:', data);
                
                if (data.code === 200) {
                    alert('回复成功！');
                    textarea.value = '';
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
        
        // 切换楼层评论显示
        async function toggleFloorComments(commentId) {
            const floorContainer = document.getElementById('floor-comments-' + commentId);
            const floorBtn = document.querySelector('[data-comment-id="' + commentId + '"] .floor-btn');
            
            if (floorContainer.style.display === 'none') {
                floorContainer.style.display = 'block';
                floorContainer.innerHTML = '<div class="floor-comments-loading">加载中...</div>';
                
                const comments = await getFloorComments(commentId);
                if (comments.length > 0) {
                    const floorElements = comments.map(comment => {
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const floorCommentId = comment.commentId || comment.id;
                        const isLiked = comment.liked || false;
                        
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
                               '<span class="floor-comment-likes ' + (isLiked ? 'liked' : '') + '" onclick="likeFloorComment(\'' + floorCommentId + '\', ' + isLiked + ')">' +
                               '👍 ' + likedCount +
                               '</span>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    floorContainer.innerHTML = floorElements.join('');
                } else {
                    floorContainer.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无楼层评论</div>';
                }
            } else {
                floorContainer.style.display = 'none';
            }
        }
        
        // 点赞楼层评论
        async function likeFloorComment(commentId, isLiked) {
            try {
                const t = isLiked ? 0 : 1;
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:3000/comment/like?id=' + programId + '&cid=' + commentId + '&t=' + t + '&type=4';
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                console.log('点赞楼层评论响应:', data);
                
                if (data.code === 200) {
                    const floorItem = document.querySelector('.floor-comment-item');
                    if (floorItem) {
                        const likeSpan = floorItem.querySelector('.floor-comment-likes');
                        const currentCount = parseInt(likeSpan.textContent.replace('👍 ', '').trim()) || 0;
                        
                        if (isLiked) {
                            likeSpan.classList.remove('liked');
                            likeSpan.textContent = '👍 ' + (currentCount - 1);
                        } else {
                            likeSpan.classList.add('liked');
                            likeSpan.textContent = '👍 ' + (currentCount + 1);
                        }
                        
                        likeSpan.onclick = function() {
                            likeFloorComment(commentId, !isLiked);
                        };
                    }
                } else {
                    alert('点赞失败: ' + (data.message || '请先登录网易云音乐账号'));
                }
            } catch (error) {
                console.error('点赞楼层评论失败:', error);
                alert('点赞失败，请重试');
            }
        }
        
        // 格式化评论时间
        function formatCommentTime(timestamp) {
            if (!timestamp) return '';
            
            const now = Date.now();
            const diff = now - timestamp;
            
            const minute = 60 * 1000;
            const hour = 60 * minute;
            const day = 24 * hour;
            const month = 30 * day;
            const year = 12 * month;
            
            if (diff < minute) {
                return '刚刚';
            } else if (diff < hour) {
                return Math.floor(diff / minute) + '分钟前';
            } else if (diff < day) {
                return Math.floor(diff / hour) + '小时前';
            } else if (diff < month) {
                return Math.floor(diff / day) + '天前';
            } else if (diff < year) {
                return Math.floor(diff / month) + '个月前';
            } else {
                return Math.floor(diff / year) + '年前';
            }
        }
        
        // 更新分页
        function updatePagination() {
            const pagination = document.getElementById('pagination');
            const prevBtn = document.getElementById('prevPageBtn');
            const nextBtn = document.getElementById('nextPageBtn');
            const paginationInfo = document.getElementById('paginationInfo');
            
            if (totalComments === 0) {
                pagination.style.display = 'none';
                return;
            }
            
            pagination.style.display = 'flex';
            paginationInfo.textContent = '第 ' + currentPage + ' 页';
            
            prevBtn.disabled = currentPage === 1;
            nextBtn.disabled = !hasMoreComments;
        }
        
        // 加载上一页
        function loadPrevPage() {
            if (currentPage > 1) {
                currentPage--;
                renderNewComments();
            }
        }
        
        // 加载下一页
        function loadNextPage() {
            if (hasMoreComments) {
                currentPage++;
                renderNewComments();
            }
        }
        
        // 播放节目
        async function playProgram() {
            console.log('播放节目:', programId, '主音轨ID:', trackId);
            
            if (!trackId) {
                alert('无法获取音频ID');
                return;
            }
            
            try {
                const url = 'http://localhost:3000/song/url?id=' + trackId;
                console.log('请求节目播放URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('节目播放响应:', data);
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const playUrl = data.data[0].url;
                    if (playUrl) {
                        // 构建歌曲数据对象
                        songData = {
                            id: trackId,
                            name: programData.name || '未知节目',
                            artists: programData.dj ? [{name: programData.dj.nickname}] : [],
                            album: programData.radio?.name || '未知电台',
                            cover: programData.coverUrl || '',
                            duration: programData.duration || 0,
                            url: playUrl
                        };
                        
                        // 调用播放器
                        if (typeof playSongInPlayer === 'function') {
                            playSongInPlayer(songData);
                        } else {
                            // 尝试使用全局播放器
                            if (typeof window.playSong === 'function') {
                                window.playSong(songData);
                            } else {
                                alert('播放器未初始化');
                            }
                        }
                    } else {
                        alert('无法获取播放地址');
                    }
                } else {
                    alert('获取播放地址失败');
                }
            } catch (error) {
                console.error('播放节目失败:', error);
                alert('播放失败');
            }
        }
        
        // 添加到歌单
        function addToPlaylist() {
            alert('添加到歌单功能需要登录');
        }
        
        // 点赞节目
        async function likeProgram() {
            try {
                const t = isProgramLiked ? 0 : 1;
                let url = 'http://localhost:3000/resource/like?t=' + t + '&type=4&id=' + programId;
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('点赞节目URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('点赞节目响应:', data);
                
                if (data.code === 200) {
                    isProgramLiked = !isProgramLiked;
                    updateLikeProgramUI();
                } else {
                    alert('点赞失败，可能需要登录');
                }
            } catch (error) {
                console.error('点赞节目失败:', error);
                alert('点赞失败');
            }
        }
        
        // 更新节目点赞UI
        function updateLikeProgramUI() {
            const icon = document.getElementById('likeProgramIcon');
            const text = document.getElementById('likeProgramText');
            
            if (isProgramLiked) {
                icon.classList.add('liked');
                text.textContent = '已点赞';
            } else {
                icon.classList.remove('liked');
                text.textContent = '点赞';
            }
        }
        
        // 分享节目
        function shareProgram() {
            currentShareType = 'djprogram';
            currentShareId = programId;
            openShareModal();
        }
        
        // 打开分享对话框
        function openShareModal() {
            const modal = document.getElementById('shareModal');
            const textarea = document.getElementById('shareTextarea');
            const charCount = document.getElementById('shareCharCount');
            
            textarea.value = '';
            charCount.textContent = '0/140';
            charCount.classList.remove('warning', 'error');
            
            modal.style.display = 'flex';
            
            textarea.addEventListener('input', handleShareTextareaInput);
        }
        
        // 关闭分享对话框
        function closeShareModal() {
            const modal = document.getElementById('shareModal');
            const textarea = document.getElementById('shareTextarea');
            
            modal.style.display = 'none';
            textarea.removeEventListener('input', handleShareTextareaInput);
        }
        
        // 处理分享文本框输入
        function handleShareTextareaInput(e) {
            const textarea = e.target;
            const charCount = document.getElementById('shareCharCount');
            const length = textarea.value.length;
            
            charCount.textContent = length + '/140';
            
            charCount.classList.remove('warning', 'error');
            if (length >= 130) {
                charCount.classList.add('warning');
            }
            if (length >= 140) {
                charCount.classList.add('error');
            }
        }
        
        // 确认分享
        async function confirmShare() {
            const textarea = document.getElementById('shareTextarea');
            const msg = textarea.value.trim();
            
            if (msg.length > 140) {
                alert('分享内容不能超过140字');
                return;
            }
            
            try {
                let url = 'http://localhost:3000/share/resource?type=' + currentShareType + '&id=' + currentShareId;
                if (msg) {
                    url += '&msg=' + encodeURIComponent(msg);
                }
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('分享URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('分享响应:', data);
                
                if (data.code === 200) {
                    alert('分享成功！');
                    closeShareModal();
                } else {
                    alert('分享失败，可能需要登录');
                }
            } catch (error) {
                console.error('分享失败:', error);
                alert('分享失败');
            }
        }
        
        // 点赞评论
        async function likeComment(commentId, element) {
            try {
                const isLiked = likedComments.has(commentId);
                const t = isLiked ? 0 : 1;
                let url = 'http://localhost:3000/comment/like?id=' + programId + '&cid=' + commentId + '&t=' + t + '&type=4';
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('点赞评论URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('点赞评论响应:', data);
                
                if (data.code === 200) {
                    if (isLiked) {
                        likedComments.delete(commentId);
                        element.classList.remove('liked');
                    } else {
                        likedComments.add(commentId);
                        element.classList.add('liked');
                    }
                    
                    const countSpan = element.querySelector('.fa-thumbs-up').nextSibling;
                    const currentCount = parseInt(countSpan.textContent.trim()) || 0;
                    countSpan.textContent = isLiked ? (currentCount - 1) : (currentCount + 1);
                } else {
                    alert('点赞失败，可能需要登录');
                }
            } catch (error) {
                console.error('点赞评论失败:', error);
                alert('点赞失败');
            }
        }
        
        // 发送评论
        async function submitComment() {
            const textarea = document.getElementById('commentTextarea');
            const content = textarea.value.trim();
            
            if (!content) {
                alert('请输入评论内容');
                return;
            }
            
            if (content.length > 140) {
                alert('评论内容不能超过140字');
                return;
            }
            
            try {
                let url = 'http://localhost:3000/comment?t=1&type=4&id=' + programId + '&content=' + encodeURIComponent(content);
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('发送评论URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('发送评论响应:', data);
                
                if (data.code === 200) {
                    alert('评论成功！');
                    textarea.value = '';
                    document.getElementById('commentCharCount').textContent = '0/140';
                    renderNewComments();
                } else {
                    alert('评论失败，可能需要登录');
                }
            } catch (error) {
                console.error('发送评论失败:', error);
                alert('评论失败');
            }
        }
        
        // 删除评论
        async function deleteComment(commentId) {
            if (!confirm('确定要删除这条评论吗？')) {
                return;
            }
            
            try {
                let url = 'http://localhost:3000/comment?t=0&type=4&id=' + programId + '&commentId=' + commentId;
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('删除评论URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('删除评论响应:', data);
                
                if (data.code === 200) {
                    alert('删除成功！');
                    renderNewComments();
                } else {
                    alert('删除失败，可能需要登录');
                }
            } catch (error) {
                console.error('删除评论失败:', error);
                alert('删除失败');
            }
        }
        
        // 加载更多节目
        async function loadMorePrograms() {
            try {
                const url = 'http://localhost:3000/dj/program?rid=' + radioId + '&limit=50';
                console.log('请求更多节目URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('更多节目响应:', data);
                
                if (data.code === 200 && data.programs && Array.isArray(data.programs)) {
                    const allPrograms = data.programs;
                    
                    // 找到当前节目的索引
                    const currentIndex = allPrograms.findIndex(p => p.id == programId);
                    
                    if (currentIndex !== -1) {
                        // 获取前5个或后5个节目，确保总数为5个
                        let selectedPrograms = [];
                        
                        // 尝试获取前5个
                        const prevPrograms = allPrograms.slice(Math.max(0, currentIndex - 5), currentIndex);
                        
                        // 尝试获取后5个
                        const nextPrograms = allPrograms.slice(currentIndex + 1, currentIndex + 6);
                        
                        // 组合并过滤掉当前节目
                        selectedPrograms = [...prevPrograms, ...nextPrograms].filter(p => p.id != programId);
                        
                        // 如果不足5个，从另一侧补充
                        if (selectedPrograms.length < 5) {
                            const remaining = 5 - selectedPrograms.length;
                            
                            // 如果前5个不足，从更前面补充
                            if (prevPrograms.length < 5) {
                                const morePrev = allPrograms.slice(Math.max(0, currentIndex - 10), Math.max(0, currentIndex - 5));
                                selectedPrograms = [...morePrev, ...selectedPrograms];
                            }
                            
                            // 如果后5个不足，从更后面补充
                            if (nextPrograms.length < 5) {
                                const moreNext = allPrograms.slice(currentIndex + 6, currentIndex + 6 + remaining);
                                selectedPrograms = [...selectedPrograms, ...moreNext];
                            }
                        }
                        
                        // 截取前5个
                        morePrograms = selectedPrograms.slice(0, 5);
                        
                        renderMorePrograms();
                    }
                }
            } catch (error) {
                console.error('加载更多节目失败:', error);
                document.getElementById('moreProgramsList').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染更多节目
        function renderMorePrograms() {
            const container = document.getElementById('moreProgramsList');
            
            if (!morePrograms || morePrograms.length === 0) {
                document.getElementById('moreProgramsSection').style.display = 'none';
                return;
            }
            
            document.getElementById('moreProgramsSection').style.display = 'block';
            
            let html = '';
            morePrograms.forEach(program => {
                const coverUrl = program.coverUrl || program.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=program%20cover%2C%20high%20quality&image_size=square';
                const name = program.name || '未知节目';
                const desc = program.description || program.desc || '';
                const createTime = program.createTime || 0;
                const duration = program.duration || program.mainSong?.duration || 0;
                const timeStr = formatDate(createTime);
                const durationStr = formatDuration(duration);
                const programId = program.id || program.mainSong?.id;
                
                html += `
                    <div class="more-program-item" onclick="openProgram(` + programId + `)">
                        <div class="more-program-cover">
                            <img src="` + coverUrl + `" alt="` + name + `" loading="lazy">
                        </div>
                        <div class="more-program-info">
                            <div class="more-program-name">` + name + `</div>
                            <div class="more-program-desc">` + desc + `</div>
                            <div class="more-program-time">
                                <i class="fas fa-clock"></i> ` + durationStr + ` · ` + timeStr + `
                            </div>
                        </div>
                    </div>
                `;
            });
            
            container.innerHTML = html;
        }
        
        // 打开节目
        function openProgram(programId) {
            console.log('打开节目:', programId);
            window.location.href = 'program-detail.jsp?id=' + programId;
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            loadProgramDetail();
            
            const textarea = document.getElementById('comment-textarea');
            if (textarea) {
                textarea.addEventListener('input', function(e) {
                    const length = e.target.value.length;
                    const charCount = document.getElementById('commentCharCount');
                    charCount.textContent = length + '/140';
                    
                    charCount.classList.remove('warning', 'error');
                    if (length >= 130) {
                        charCount.classList.add('warning');
                    }
                    if (length >= 140) {
                        charCount.classList.add('error');
                    }
                });
            }
            
            renderHotComments();
            renderNewComments();
        });
    </script>
    
    <!-- 分享对话框 -->
    <div class="share-modal" id="shareModal" style="display: none;">
        <div class="share-modal-content">
            <div class="share-modal-header">
                <h3>分享到动态</h3>
                <button class="share-modal-close" onclick="closeShareModal()">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="share-modal-body">
                <textarea class="share-textarea" id="shareTextarea" placeholder="说点什么..." maxlength="140"></textarea>
                <div class="share-textarea-footer">
                    <span class="share-char-count" id="shareCharCount">0/140</span>
                </div>
            </div>
            <div class="share-modal-footer">
                <button class="share-btn cancel" onclick="closeShareModal()">取消</button>
                <button class="share-btn confirm" onclick="confirmShare()">分享</button>
            </div>
        </div>
    </div>
</body>
</html>