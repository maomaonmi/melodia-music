<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>电台详情 - 网易云音乐</title>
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
        
        /* 电台头部信息 */
        .radio-header {
            background: linear-gradient(135deg, #0047a5 0%, #ffffff 100%);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 32px;
            color: white;
            display: flex;
            gap: 24px;
        }
        
        .radio-cover {
            width: 200px;
            height: 200px;
            border-radius: 12px;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
        }
        
        .radio-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-info {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .radio-name {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 12px;
        }
        
        .radio-dj {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .radio-dj img {
            width: 24px;
            height: 24px;
            border-radius: 50%;
        }
        
        .radio-desc {
            font-size: 14px;
            opacity: 0.85;
            line-height: 1.6;
            margin-bottom: 16px;
            max-height: 60px;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
        }
        
        .radio-stats {
            display: flex;
            gap: 24px;
            font-size: 14px;
            opacity: 0.9;
        }
        
        .radio-stat {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .radio-actions {
            display: flex;
            gap: 12px;
            margin-top: 16px;
        }
        
        .action-btn {
            padding: 10px 24px;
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
        
        .action-btn .fa-heart {
            transition: all 0.3s;
        }
        
        .action-btn .fa-heart.liked {
            color: #ff4757;
            animation: heartBeat 0.3s ease-in-out;
        }
        
        @keyframes heartBeat {
            0% { transform: scale(1); }
            50% { transform: scale(1.3); }
            100% { transform: scale(1); }
        }
        
        /* 节目列表 */
        .programs-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 16px;
            border-bottom: 1px solid #e0e0e0;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        /* 主内容包装器 */
        .main-content-wrapper {
            display: flex;
            gap: 24px;
            margin-top: 32px;
        }
        
        .programs-section {
            flex: 1;
            min-width: 0;
        }
        
        .recommend-section {
            width: 320px;
            flex-shrink: 0;
        }
        
        .program-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .program-item {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 16px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
            background: #f8f9fa;
        }
        
        .program-item:hover {
            background: #e9ecef;
            transform: translateX(4px);
        }
        
        .program-cover {
            width: 80px;
            height: 80px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .program-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .program-info {
            flex: 1;
            min-width: 0;
        }
        
        .program-name {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .program-desc {
            font-size: 13px;
            color: #999;
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .program-meta {
            display: flex;
            gap: 16px;
            font-size: 12px;
            color: #999;
        }
        
        .program-meta-item {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .program-play-btn {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
            flex-shrink: 0;
        }
        
        .program-play-btn:hover {
            transform: scale(1.1);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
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
        
        /* 推荐电台列表 */
        .recommend-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .recommend-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
            background: #f8f9fa;
        }
        
        .recommend-item:hover {
            background: #e9ecef;
            transform: translateX(4px);
        }
        
        .recommend-cover {
            width: 60px;
            height: 60px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .recommend-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .recommend-info {
            flex: 1;
            min-width: 0;
        }
        
        .recommend-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .recommend-dj {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .recommend-play-btn {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
            flex-shrink: 0;
        }
        
        .recommend-play-btn:hover {
            transform: scale(1.1);
            box-shadow: 0 4px 12px rgba(30, 60, 114, 0.4);
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .container {
                padding: 12px;
            }
            
            .radio-header {
                flex-direction: column;
                text-align: center;
                padding: 20px;
            }
            
            .radio-cover {
                width: 150px;
                height: 150px;
                margin: 0 auto;
            }
            
            .radio-name {
                font-size: 22px;
            }
            
            .radio-stats {
                justify-content: center;
                flex-wrap: wrap;
            }
            
            .radio-actions {
                justify-content: center;
            }
            
            .program-item {
                padding: 12px;
            }
            
            .program-cover {
                width: 60px;
                height: 60px;
            }
            
            .main-content-wrapper {
                flex-direction: column;
            }
            
            .recommend-section {
                width: 100%;
            }
            
            .recommend-item {
                padding: 10px;
            }
            
            .recommend-cover {
                width: 50px;
                height: 50px;
            }
            
            .recommend-name {
                font-size: 13px;
            }
            
            .recommend-dj {
                font-size: 11px;
            }
            
            .recommend-play-btn {
                width: 28px;
                height: 28px;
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
            width: 48px;
            height: 48px;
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
            font-weight: 600;
            color: #333;
            font-size: 14px;
        }
        
        .comment-time {
            font-size: 12px;
            color: #999;
        }
        
        .comment-text {
            color: #666;
            font-size: 14px;
            line-height: 1.6;
            margin-bottom: 12px;
            word-wrap: break-word;
        }
        
        .comment-actions {
            display: flex;
            gap: 20px;
        }
        
        .comment-action {
            display: flex;
            align-items: center;
            gap: 6px;
            color: #999;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .comment-action:hover {
            color: #1e3c72;
        }
        
        .comment-action.liked {
            color: #ff4757;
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
            color: #1e3c72;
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
            border-bottom: 2px solid #1e3c72;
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
            border-color: #1e3c72;
        }
        
        .reply-buttons {
            display: flex;
            gap: 8px;
            margin-top: 8px;
            justify-content: flex-end;
        }
        
        .reply-submit-btn {
            padding: 6px 16px;
            background-color: #1e3c72;
            color: #fff;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .reply-submit-btn:hover {
            background-color: #2a5298;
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
            color: #1e3c72;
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
            background-color: #1e3c72;
            color: #fff;
            border-color: #1e3c72;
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
            border-bottom: 2px solid #1e3c72;
        }
        
        .comments-list {
            display: flex;
            flex-direction: column;
            gap: 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="back-btn" onclick="goBack()">
            <i class="fas fa-arrow-left"></i>
            返回
        </div>
        
        <!-- 电台头部信息 -->
        <div class="radio-header" id="radioHeader">
            <div class="loading">
                <div class="loading-spinner"></div>
                加载中...
            </div>
        </div>
        
        <!-- 主内容区域 -->
        <div class="main-content-wrapper">
            <!-- 节目列表 -->
            <div class="programs-section">
                <div class="section-header">
                    <div class="section-title">节目列表</div>
                </div>
                <div class="program-list" id="programList">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        加载中...
                    </div>
                </div>
            </div>
            
            <!-- 你可能喜欢 -->
            <div class="recommend-section">
                <div class="section-header">
                    <div class="section-title">你可能喜欢</div>
                </div>
                <div class="recommend-list" id="recommendList">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        加载中...
                    </div>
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
        let radioId = '';
        let radioData = null;
        let programs = [];
        let isRadioLiked = false;
        let currentShareType = '';
        let currentShareId = '';
        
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
        
        // 加载电台详情
        async function loadRadioDetail() {
            try {
                const urlParams = new URLSearchParams(window.location.search);
                radioId = urlParams.get('id');
                
                if (!radioId) {
                    alert('电台ID不存在');
                    return;
                }
                
                const url = 'http://localhost:3000/dj/detail?rid=' + radioId;
                console.log('请求电台详情URL:', url);
                console.log('电台ID:', radioId);
                console.log('电台ID类型:', typeof radioId);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('电台详情响应:', data);
                console.log('电台详情完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data) {
                    radioData = data.data;
                    renderRadioHeader();
                    loadPrograms();
                } else if (data.code === 404) {
                    console.log('电台不存在:', radioId);
                    console.log('尝试使用备用API接口...');
                    
                    // 尝试使用备用API接口
                    try {
                        const backupUrl = 'http://localhost:3000/dj/detail?id=' + radioId;
                        console.log('备用API URL:', backupUrl);
                        
                        const backupResponse = await fetch(backupUrl);
                        const backupData = await backupResponse.json();
                        console.log('备用API响应:', backupData);
                        
                        if (backupData.code === 200 && backupData.data) {
                            radioData = backupData.data;
                            renderRadioHeader();
                            loadPrograms();
                        } else {
                            document.getElementById('radioHeader').innerHTML = '<div class="empty-state">电台不存在</div>';
                        }
                    } catch (backupError) {
                        console.error('备用API也失败:', backupError);
                        document.getElementById('radioHeader').innerHTML = '<div class="empty-state">电台不存在</div>';
                    }
                } else if (data.code === 401) {
                    console.log('需要登录才能查看电台详情');
                    document.getElementById('radioHeader').innerHTML = '<div class="empty-state">需要登录才能查看电台详情</div>';
                } else {
                    console.log('加载电台详情失败，错误码:', data.code, '错误信息:', data.msg);
                    document.getElementById('radioHeader').innerHTML = '<div class="empty-state">加载失败</div>';
                }
            } catch (error) {
                console.error('加载电台详情失败:', error);
                document.getElementById('radioHeader').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染电台头部
        function renderRadioHeader() {
            const container = document.getElementById('radioHeader');
            
            const picUrl = radioData.picUrl || radioData.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20cover%2C%20high%20quality&image_size=square';
            const name = radioData.name || '未知电台';
            const djName = radioData.dj?.nickname || radioData.creatorName || '未知主播';
            const djAvatar = radioData.dj?.avatarUrl || '';
            const desc = radioData.desc || radioData.description || radioData.rcmdtext || '';
            const playCount = radioData.playCount || 0;
            const subCount = radioData.subCount || 0;
            const programCount = radioData.programCount || 0;
            
            container.innerHTML = `
                <div class="radio-cover">
                    <img src="` + picUrl + `" alt="` + name + `">
                </div>
                <div class="radio-info">
                    <div class="radio-name">` + name + `</div>
                    <div class="radio-dj">
                        <img src="` + djAvatar + `" alt="` + djName + `">
                        <span>` + djName + `</span>
                    </div>
                    <div class="radio-desc">` + desc + `</div>
                    <div class="radio-stats">
                        <div class="radio-stat">
                            <i class="fas fa-headphones"></i>
                            ` + formatNumber(playCount) + `
                        </div>
                        <div class="radio-stat">
                            <i class="fas fa-heart"></i>
                            ` + formatNumber(subCount) + `
                        </div>
                        <div class="radio-stat">
                            <i class="fas fa-list"></i>
                            ` + programCount + `期
                        </div>
                    </div>
                    <div class="radio-actions">
                        <button class="action-btn primary" onclick="playFirstProgram()">
                            <i class="fas fa-play"></i>
                            播放最新
                        </button>
                        <button class="action-btn secondary" onclick="likeRadio()">
                            <i class="fas fa-heart" id="likeRadioIcon"></i>
                            <span id="likeRadioText">点赞</span>
                        </button>
                        <button class="action-btn secondary" onclick="shareRadio()">
                            <i class="fas fa-share-alt"></i>
                            分享
                        </button>
                        <button class="action-btn secondary" onclick="subscribeRadio()">
                            <i class="fas fa-plus"></i>
                            订阅
                        </button>
                    </div>
                </div>
            `;
        }
        
        // 加载节目列表
        async function loadPrograms() {
            try {
                const url = 'http://localhost:3000/dj/program?rid=' + radioId + '&limit=50';
                console.log('请求节目列表URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('节目列表响应:', data);
                
                if (data.code === 200 && data.programs && Array.isArray(data.programs)) {
                    programs = data.programs;
                    renderProgramList();
                    loadRecommendRadios();
                    renderNewComments();
                } else if (data.code === 200 && data.count > 0) {
                    programs = data.programs || [];
                    renderProgramList();
                    loadRecommendRadios();
                    renderNewComments();
                } else {
                    document.getElementById('programList').innerHTML = '<div class="empty-state">暂无节目</div>';
                }
            } catch (error) {
                console.error('加载节目列表失败:', error);
                document.getElementById('programList').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染节目列表
        function renderProgramList() {
            const container = document.getElementById('programList');
            
            if (!programs || programs.length === 0) {
                container.innerHTML = '<div class="empty-state">暂无节目</div>';
                return;
            }
            
            const programElements = programs.map(function(program) {
                const coverUrl = program.coverUrl || program.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=program%20cover%2C%20high%20quality&image_size=square';
                const name = program.name || program.mainSong?.name || '未知节目';
                const desc = program.description || program.desc || '';
                const duration = program.duration || program.mainSong?.duration || 0;
                const createTime = program.createTime || 0;
                const playCount = program.listenerCount || program.playCount || 0;
                const programId = program.id || program.mainSong?.id;
                
                return `
                    <div class="program-item" onclick="openProgramDetail(` + programId + `)">
                        <div class="program-cover">
                            <img src="` + coverUrl + `" alt="` + name + `">
                        </div>
                        <div class="program-info">
                            <div class="program-name">` + name + `</div>
                            <div class="program-desc">` + desc + `</div>
                            <div class="program-meta">
                                <div class="program-meta-item">
                                    <i class="fas fa-clock"></i>
                                    ` + formatDuration(duration) + `
                                </div>
                                <div class="program-meta-item">
                                    <i class="fas fa-calendar"></i>
                                    ` + formatDate(createTime) + `
                                </div>
                                <div class="program-meta-item">
                                    <i class="fas fa-headphones"></i>
                                    ` + formatNumber(playCount) + `
                                </div>
                            </div>
                        </div>
                        <div class="program-play-btn" onclick="event.stopPropagation(); playProgram(` + programId + `)">
                            <i class="fas fa-play"></i>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = programElements;
        }
        
        // 播放第一个节目
        function playFirstProgram() {
            if (programs && programs.length > 0) {
                const program = programs[0];
                const programId = program.id || program.mainSong?.id;
                if (programId) {
                    playProgram(programId);
                }
            }
        }
        
        // 播放节目
        async function playProgram(programId) {
            console.log('播放节目:', programId);
            
            try {
                const program = programs.find(p => (p.id || p.mainSong?.id) === programId);
                if (!program) {
                    alert('节目信息未找到');
                    return;
                }
                
                const trackId = program.mainTrackId || program.mainSong?.id || programId;
                console.log('节目主音轨ID:', trackId);
                
                const url = 'http://localhost:3000/song/url?id=' + trackId;
                console.log('请求节目播放URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('节目播放响应:', data);
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const playUrl = data.data[0].url;
                    if (playUrl) {
                        if (typeof playSongInPlayer === 'function') {
                            const songData = {
                                id: trackId,
                                name: program.name || program.mainSong?.name || '未知节目',
                                artists: program.dj ? [{name: program.dj.nickname}] : [],
                                album: radioData?.name || '未知电台',
                                cover: program.coverUrl || radioData?.picUrl || '',
                                duration: program.duration || program.mainSong?.duration || 0,
                                url: playUrl
                            };
                            playSongInPlayer(songData);
                        } else {
                            alert('播放器未初始化');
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
        
        // 订阅电台
        function subscribeRadio() {
            alert('订阅功能需要登录');
        }
        
        // 点赞电台
        async function likeRadio() {
            try {
                const t = isRadioLiked ? 0 : 1;
                let url = 'http://localhost:3000/resource/like?t=' + t + '&type=7&id=' + radioId;
                
                const cookie = localStorage.getItem('netease_cookie');
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                console.log('点赞电台URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('点赞电台响应:', data);
                
                if (data.code === 200) {
                    isRadioLiked = !isRadioLiked;
                    updateLikeRadioUI();
                } else {
                    alert('点赞失败，可能需要登录');
                }
            } catch (error) {
                console.error('点赞电台失败:', error);
                alert('点赞失败');
            }
        }
        
        // 更新电台点赞UI
        function updateLikeRadioUI() {
            const icon = document.getElementById('likeRadioIcon');
            const text = document.getElementById('likeRadioText');
            
            if (isRadioLiked) {
                icon.classList.add('liked');
                text.textContent = '已点赞';
            } else {
                icon.classList.remove('liked');
                text.textContent = '点赞';
            }
        }
        
        // 分享电台
        function shareRadio() {
            currentShareType = 'djradio';
            currentShareId = radioId;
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
        
        // 加载推荐电台
        async function loadRecommendRadios() {
            try {
                const url = 'http://localhost:3000/dj/hot?limit=5';
                console.log('请求推荐电台URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('推荐电台响应:', data);
                
                if (data.code === 200 && data.djRadios && Array.isArray(data.djRadios)) {
                    const recommendRadios = data.djRadios.slice(0, 5);
                    renderRecommendRadios(recommendRadios);
                } else {
                    document.getElementById('recommendList').innerHTML = '<div class="empty-state">暂无推荐</div>';
                }
            } catch (error) {
                console.error('加载推荐电台失败:', error);
                document.getElementById('recommendList').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染推荐电台
        function renderRecommendRadios(radios) {
            const container = document.getElementById('recommendList');
            
            if (!radios || radios.length === 0) {
                container.innerHTML = '<div class="empty-state">暂无推荐</div>';
                return;
            }
            
            let html = '';
            radios.forEach(function(radio) {
                const picUrl = radio.picUrl || radio.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20cover%2C%20high%20quality&image_size=square';
                const name = radio.name || '未知电台';
                const djName = radio.dj?.nickname || radio.creatorName || '未知主播';
                const radioId = radio.id;
                
                html += `
                    <div class="recommend-item" onclick="openRadioDetail(` + radioId + `)">
                        <div class="recommend-cover">
                            <img src="` + picUrl + `" alt="` + name + `" loading="lazy">
                        </div>
                        <div class="recommend-info">
                            <div class="recommend-name">` + name + `</div>
                            <div class="recommend-dj">` + djName + `</div>
                        </div>
                        <div class="recommend-play-btn" onclick="event.stopPropagation(); playRadio(` + radioId + `)">
                            <i class="fas fa-play"></i>
                        </div>
                    </div>
                `;
            });
            
            container.innerHTML = html;
        }
        
        // 打开电台详情
        function openRadioDetail(radioId) {
            console.log('打开电台详情:', radioId);
            window.location.href = 'radio-detail.jsp?id=' + radioId;
        }
        
        // 播放电台
        async function playRadio(radioId) {
            console.log('播放电台:', radioId);
            try {
                const url = 'http://localhost:3000/dj/detail?rid=' + radioId;
                const response = await fetch(url);
                const data = await response.json();
                
                if (data.code === 200 && data.data) {
                    const radioData = data.data;
                    const programs = radioData.programs || [];
                    if (programs.length > 0) {
                        const firstProgram = programs[0];
                        const programId = firstProgram.id || firstProgram.mainSong?.id;
                        if (programId) {
                            window.location.href = 'program-detail.jsp?id=' + programId;
                        } else {
                            alert('无法播放该电台');
                        }
                    } else {
                        alert('该电台暂无节目');
                    }
                } else {
                    alert('获取电台信息失败');
                }
            } catch (error) {
                console.error('播放电台失败:', error);
                alert('播放失败');
            }
        }
        
        // 打开节目详情
        function openProgramDetail(programId) {
            console.log('打开节目详情:', programId);
            window.location.href = 'program-detail.jsp?id=' + programId;
        }
        
        // 获取电台评论
        async function getRadioComments(limit = 20, offset = 0) {
            try {
                const url = 'http://localhost:3000/comment/dj?id=' + radioId + '&limit=' + limit + '&offset=' + offset;
                console.log('获取电台评论URL:', url);
                const response = await fetch(url);
                const data = await response.json();
                console.log('获取电台评论响应:', data);
                
                if (data.code === 200) {
                    const comments = data.comments || [];
                    const total = data.total || 0;
                    console.log('电台评论数量:', comments.length, '总数:', total);
                    return { comments, total };
                } else {
                    console.error('获取电台评论失败，code:', data.code, 'message:', data.message);
                    return { comments: [], total: 0 };
                }
            } catch (error) {
                console.error('获取电台评论失败:', error);
                return { comments: [], total: 0 };
            }
        }
        
        // 获取热门评论
        async function getHotComments(limit = 10) {
            try {
                const url = 'http://localhost:3000/comment/hot?id=' + radioId + '&type=7&limit=' + limit;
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
                const url = 'http://localhost:3000/comment/floor?parentCommentId=' + parentCommentId + '&id=' + radioId + '&type=7&limit=' + limit;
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
                const result = await getRadioComments(commentPagination.pageSize, offset);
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
                let url = 'http://localhost:3000/comment?t=1&type=7&id=' + radioId + '&content=' + encodeURIComponent(textarea.value);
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
                let url = 'http://localhost:3000/comment/like?id=' + radioId + '&cid=' + commentId + '&t=' + t + '&type=7';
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
                let url = 'http://localhost:3000/hug/comment?uid=' + userId + '&cid=' + commentId + '&sid=' + radioId;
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
                let url = 'http://localhost:3000/comment?t=0&type=7&id=' + radioId + '&commentId=' + commentId;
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
                let url = 'http://localhost:3000/comment?t=2&type=7&id=' + radioId + '&content=' + encodeURIComponent(textarea.value) + '&commentId=' + commentId;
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
                let url = 'http://localhost:3000/comment/like?id=' + radioId + '&cid=' + commentId + '&t=' + t + '&type=7';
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
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            loadRadioDetail();
            renderHotComments();
            renderNewComments();
            
            const textarea = document.getElementById('comment-textarea');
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