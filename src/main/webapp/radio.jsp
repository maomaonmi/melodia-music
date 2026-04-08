<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>电台 - 网易云音乐</title>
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
        
        .page-title {
            font-size: 28px;
            font-weight: 700;
            color: #333;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .page-title i {
            color: #1e3c72;
        }
        
        /* Banner区域 */
        .banner-section {
            margin-bottom: 32px;
            position: relative;
        }
        
        .banner-container {
            position: relative;
            width: 100%;
            max-width: 1000px;
            margin: 0 auto;
            height: 400px;
            perspective: 1000px;
            overflow: hidden;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
        }
        
        .banner-wrapper {
            display: flex;
            justify-content: center;
            align-items: center;
            width: 100%;
            height: 100%;
            position: relative;
        }
        
        .banner-slide {
            position: absolute;
            width: 70%;
            height: 100%;
            transition: all 0.6s cubic-bezier(0.4, 0, 0.2, 1);
            transform-style: preserve-3d;
        }
        
        .banner-slide.active {
            transform: translateX(0) scale(1) translateZ(0);
            opacity: 1;
            z-index: 3;
        }
        
        .banner-slide.prev {
            transform: translateX(-85%) scale(0.75) translateZ(-100px);
            opacity: 0.5;
            z-index: 2;
        }
        
        .banner-slide.next {
            transform: translateX(85%) scale(0.75) translateZ(-100px);
            opacity: 0.5;
            z-index: 2;
        }
        
        .banner-slide.hidden-left {
            transform: translateX(-170%) scale(0.6) translateZ(-200px);
            opacity: 0;
            z-index: 1;
        }
        
        .banner-slide.hidden-right {
            transform: translateX(170%) scale(0.6) translateZ(-200px);
            opacity: 0;
            z-index: 1;
        }
        
        .banner-item {
            position: relative;
            width: 100%;
            height: 100%;
            cursor: pointer;
            overflow: hidden;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
        }
        
        .banner-item img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.6s ease;
        }
        
        .banner-item:hover img {
            transform: scale(1.05);
        }
        
        .banner-overlay {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: linear-gradient(transparent, rgba(0, 0, 0, 0.7));
            padding: 40px 32px 32px;
            color: white;
            transform: translateY(0);
            transition: all 0.4s ease;
        }
        
        .banner-title {
            font-size: 24px;
            font-weight: 700;
            margin-bottom: 8px;
            text-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
        }
        
        .banner-desc {
            font-size: 14px;
            opacity: 0.95;
            text-shadow: 0 1px 4px rgba(0, 0, 0, 0.3);
        }
        
        /* 轮播控制按钮 */
        .banner-controls {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            width: 100%;
            display: flex;
            justify-content: space-between;
            padding: 0 16px;
            pointer-events: none;
            z-index: 10;
        }
        
        .banner-control-btn {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.9);
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            color: #333;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
            transition: all 0.3s ease;
            pointer-events: auto;
        }
        
        .banner-control-btn:hover {
            background: white;
            transform: scale(1.1);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.2);
        }
        
        .banner-control-btn:active {
            transform: scale(0.95);
        }
        
        /* 轮播指示器 */
        .banner-indicators {
            position: absolute;
            bottom: 20px;
            left: 50%;
            transform: translateX(-50%);
            display: flex;
            gap: 8px;
            z-index: 10;
        }
        
        .banner-indicator {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.5);
            border: 2px solid rgba(255, 255, 255, 0.8);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .banner-indicator:hover {
            background: rgba(255, 255, 255, 0.8);
        }
        
        .banner-indicator.active {
            background: white;
            border-color: white;
            transform: scale(1.2);
        }
        
        /* 分类标签 */
        .category-section {
            margin-bottom: 32px;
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
        
        .category-tabs {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        
        .category-tab {
            padding: 8px 16px;
            border-radius: 20px;
            background: #f0f0f0;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 14px;
            border: none;
        }
        
        .category-tab:hover {
            background: #e0e0e0;
        }
        
        .category-tab.active {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
        }
        
        /* 电台排行榜标签 */
        .radio-type-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 2px solid #f0f0f0;
            flex-wrap: wrap;
        }
        
        .radio-tab {
            padding: 8px 16px;
            border: none;
            background: none;
            color: #666;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border-radius: 20px;
        }
        
        .radio-tab:hover {
            background: #f0f0f0;
        }
        
        .radio-tab.active {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
        }
        
        /* 电台排行榜容器 */
        .radio-toplist-container {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        /* 前三名特殊布局容器 */
        .radio-top3-container {
            display: flex;
            justify-content: center;
            align-items: flex-end;
            gap: 30px;
            margin-bottom: 40px;
            padding: 40px 20px 20px;
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            border-radius: 12px;
        }
        
        .radio-top3-item {
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .radio-top3-item:hover {
            transform: translateY(-8px);
        }
        
        .radio-top3-item.rank-1 {
            order: 2;
            transform: scale(1.15);
            z-index: 3;
        }
        
        .radio-top3-item.rank-2 {
            order: 1;
            transform: scale(1.08);
            z-index: 2;
        }
        
        .radio-top3-item.rank-3 {
            order: 3;
            transform: scale(1.02);
            z-index: 1;
        }
        
        .radio-top3-cover {
            width: 140px;
            height: 140px;
            border-radius: 12px;
            overflow: hidden;
            margin: 0 auto 16px;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
            position: relative;
        }
        
        .radio-top3-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-top3-rank {
            position: absolute;
            top: -10px;
            left: 50%;
            transform: translateX(-50%);
            width: 50px;
            height: 50px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 700;
            color: white;
            border-radius: 50%;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
        }
        
        .radio-top3-rank.rank-1 {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
        }
        
        .radio-top3-rank.rank-2 {
            background: linear-gradient(135deg, #c0c0c0 0%, #a0a0a0 100%);
        }
        
        .radio-top3-rank.rank-3 {
            background: linear-gradient(135deg, #cd7f32 0%, #b87333 100%);
        }
        
        .radio-top3-name {
            font-size: 18px;
            font-weight: 700;
            color: #333;
            margin-bottom: 8px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 200px;
        }
        
        .radio-top3-dj-name {
            font-size: 14px;
            color: #666;
            margin-bottom: 12px;
        }
        
        .radio-top3-stats {
            display: flex;
            justify-content: center;
            gap: 16px;
            font-size: 13px;
            color: #999;
        }
        
        .radio-top3-stat {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 其他电台列表 */
        .radio-other-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 16px;
        }
        
        .radio-other-item {
            background: white;
            border-radius: 8px;
            padding: 16px;
            transition: all 0.3s;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 16px;
            border: 1px solid #f0f0f0;
        }
        
        .radio-other-item:hover {
            transform: translateX(4px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .radio-other-rank {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            font-weight: 700;
            color: #1e3c72;
            flex-shrink: 0;
        }
        
        .radio-other-cover {
            width: 60px;
            height: 60px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .radio-other-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-other-info {
            flex: 1;
            min-width: 0;
        }
        
        .radio-other-name {
            font-size: 15px;
            font-weight: 600;
            color: #333;
            margin-bottom: 6px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .radio-other-dj-name {
            font-size: 13px;
            color: #999;
            margin-bottom: 6px;
        }
        
        .radio-other-stats {
            display: flex;
            gap: 12px;
            font-size: 12px;
            color: #999;
        }
        
        .radio-other-stat {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 电台节目网格 */
        .program-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .program-item {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            border: 1px solid #f0f0f0;
        }
        
        .program-item:hover {
            transform: translateY(-6px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
        }
        
        .program-cover {
            position: relative;
            width: 100%;
            aspect-ratio: 16/9;
            overflow: hidden;
        }
        
        .program-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        
        .program-item:hover .program-cover img {
            transform: scale(1.05);
        }
        
        .program-play-icon {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 60px;
            height: 60px;
            background: rgba(0, 0, 0, 0.6);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 24px;
            opacity: 0;
            transition: all 0.3s ease;
        }
        
        .program-item:hover .program-play-icon {
            opacity: 1;
        }
        
        .program-info {
            padding: 16px;
        }
        
        .program-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .program-desc {
            font-size: 14px;
            color: #666;
            margin-bottom: 12px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .program-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 13px;
            color: #999;
        }
        
        .program-dj {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .program-dj-avatar {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            object-fit: cover;
        }
        
        .program-stats {
            display: flex;
            gap: 12px;
        }
        
        .program-stat {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 返回按钮 */
        .back-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 12px 20px;
            background: #f8f9fa;
            color: #1e3c72;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
            border-radius: 8px;
            margin-bottom: 20px;
            width: fit-content;
        }
        
        .back-btn:hover {
            background: #e9ecef;
            color: #2a5298;
        }
        
        /* 电台卡片 */
        .radio-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .radio-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .radio-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
        }
        
        .radio-cover {
            position: relative;
            aspect-ratio: 1;
            overflow: hidden;
        }
        
        .radio-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-play-btn {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) scale(0.8);
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.9);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s;
        }
        
        .radio-card:hover .radio-play-btn {
            opacity: 1;
            transform: translate(-50%, -50%) scale(1);
        }
        
        .radio-play-btn i {
            font-size: 20px;
            color: #1e3c72;
        }
        
        .radio-info {
            padding: 16px;
        }
        
        .radio-name {
            font-size: 15px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .radio-dj {
            font-size: 13px;
            color: #999;
            margin-bottom: 8px;
        }
        
        .radio-stats {
            display: flex;
            justify-content: space-between;
            font-size: 12px;
            color: #999;
        }
        
        .radio-stat {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 分类组 */
        .category-group {
            margin-bottom: 30px;
            background: #fff;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .category-group-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px 20px;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: #fff;
        }
        
        .category-group-title {
            font-size: 18px;
            font-weight: 600;
        }
        
        .category-group-count {
            font-size: 14px;
            opacity: 0.9;
        }
        
        .category-group .radio-grid {
            padding: 20px;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .view-more-btn {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 12px 20px;
            background: #f8f9fa;
            color: #1e3c72;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
            width: 100%;
        }
        
        .view-more-btn:hover {
            background: #e9ecef;
            color: #2a5298;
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
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .container {
                padding: 12px;
            }
            
            .page-title {
                font-size: 24px;
            }
            
            /* Banner响应式 */
            .banner-container {
                max-width: 100%;
                border-radius: 12px;
                height: 300px;
            }
            
            .banner-slide {
                width: 85%;
            }
            
            .banner-slide.active {
                transform: translateX(0) scale(1) translateZ(0);
            }
            
            .banner-slide.prev {
                transform: translateX(-90%) scale(0.7) translateZ(-100px);
                opacity: 0.4;
            }
            
            .banner-slide.next {
                transform: translateX(90%) scale(0.7) translateZ(-100px);
                opacity: 0.4;
            }
            
            .banner-title {
                font-size: 18px;
            }
            
            .banner-desc {
                font-size: 12px;
            }
            
            .banner-overlay {
                padding: 20px 16px 16px;
            }
            
            .banner-control-btn {
                width: 36px;
                height: 36px;
                font-size: 14px;
            }
            
            .banner-indicator {
                width: 8px;
                height: 8px;
            }
            
            .radio-grid {
                grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
                gap: 12px;
            }
            
            .category-tabs {
                gap: 6px;
            }
            
            .category-tab {
                padding: 6px 12px;
                font-size: 13px;
            }
            
            /* 电台排行榜响应式 */
            .radio-type-tabs {
                gap: 6px;
                padding-bottom: 12px;
            }
            
            .radio-tab {
                padding: 6px 12px;
                font-size: 13px;
            }
            
            .radio-top3-container {
                gap: 16px;
                padding: 24px 12px 16px;
            }
            
            .radio-top3-cover {
                width: 100px;
                height: 100px;
            }
            
            .radio-top3-rank {
                width: 36px;
                height: 36px;
                font-size: 18px;
                top: -8px;
            }
            
            .radio-top3-name {
                font-size: 14px;
                max-width: 120px;
            }
            
            .radio-top3-dj-name {
                font-size: 12px;
            }
            
            .radio-top3-stats {
                gap: 8px;
                font-size: 11px;
            }
            
            .radio-other-list {
                grid-template-columns: 1fr;
                gap: 12px;
            }
            
            .radio-other-item {
                padding: 12px;
                gap: 12px;
            }
            
            .radio-other-rank {
                width: 32px;
                height: 32px;
                font-size: 14px;
            }
            
            .radio-other-cover {
                width: 50px;
                height: 50px;
            }
            
            .radio-other-name {
                font-size: 14px;
            }
            
            .radio-other-dj-name {
                font-size: 12px;
            }
            
            .radio-other-stats {
                gap: 8px;
                font-size: 11px;
            }
        }
        
        /* 平板设备响应式 */
        @media (min-width: 769px) and (max-width: 1024px) {
            /* Banner响应式 */
            .banner-container {
                max-width: 100%;
                height: 350px;
            }
            
            .banner-slide {
                width: 75%;
            }
            
            .banner-slide.active {
                transform: translateX(0) scale(1) translateZ(0);
            }
            
            .banner-slide.prev {
                transform: translateX(-87%) scale(0.72) translateZ(-100px);
                opacity: 0.45;
            }
            
            .banner-slide.next {
                transform: translateX(87%) scale(0.72) translateZ(-100px);
                opacity: 0.45;
            }
            
            .banner-title {
                font-size: 22px;
            }
            
            .banner-desc {
                font-size: 13px;
            }
            
            .banner-overlay {
                padding: 28px 20px 20px;
            }
            
            .banner-control-btn {
                width: 42px;
                height: 42px;
                font-size: 18px;
            }
            
            .banner-indicator {
                width: 10px;
                height: 10px;
            }
            
            .radio-top3-container {
                gap: 24px;
                padding: 32px 16px 16px;
            }
            
            .radio-top3-cover {
                width: 120px;
                height: 120px;
            }
            
            .radio-other-list {
                grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
            }
        }
        
        /* 大屏幕优化 */
        @media (min-width: 1400px) {
            .radio-other-list {
                grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="page-title">
            <i class="fas fa-broadcast-tower"></i>
            电台
        </div>
        
        <!-- Banner区域 -->
        <div class="banner-section">
            <div class="section-header">
                <div class="section-title">精选推荐</div>
            </div>
            <div class="banner-container" id="bannerContainer">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>

        <!-- 个性推荐 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">个性推荐</div>
            </div>
            <div class="radio-grid" id="personalizeContainer">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        <!-- 热门电台 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">热门电台</div>
            </div>
            <div class="radio-grid" id="hotContainer">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>

        <!-- 电台排行榜 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">电台排行榜</div>
            </div>
            <div class="radio-type-tabs" id="radioToplistTabs">
                <button class="radio-tab active" data-type="program" onclick="switchRadioToplistType('program')">节目榜</button>
                <button class="radio-tab" data-type="hours" onclick="switchRadioToplistType('hours')">24小时节目榜</button>
                <button class="radio-tab" data-type="dj" onclick="switchRadioToplistType('dj')">24小时主播榜</button>
                <button class="radio-tab" data-type="newcomer" onclick="switchRadioToplistType('newcomer')">主播新人榜</button>
                <button class="radio-tab" data-type="popular" onclick="switchRadioToplistType('popular')">最热主播榜</button>
                <button class="radio-tab" data-type="hot" onclick="switchRadioToplistType('hot')">热门电台榜</button>
                <button class="radio-tab" data-type="new" onclick="switchRadioToplistType('new')">新晋电台榜</button>
            </div>
            <div class="radio-toplist-container" id="radioToplistContainer" style="margin-top: 20px;">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        <!-- 分类推荐 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">分类推荐</div>
            </div>
            <div class="category-tabs" id="categoryTabs">
                <button class="category-tab active" data-type="">全部</button>
            </div>
            <div class="radio-grid" id="categoryContainer" style="margin-top: 20px;">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        <!-- 付费精选 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">付费精选</div>
            </div>
            <div class="radio-grid" id="paygiftContainer">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        <!-- 更多类型 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">更多类型</div>
            </div>
            <div class="category-tabs" id="moreTypeTabs">
                <button class="category-tab active" data-type="recommend" onclick="switchMoreType('recommend')">推荐类型</button>
                <button class="category-tab" data-type="excludehot" onclick="switchMoreType('excludehot')">非热门类型</button>
            </div>
            <div class="radio-grid" id="moreTypeContainer" style="margin-top: 20px;">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        <!-- 电台节目 -->
        <div class="category-section">
            <div class="section-header">
                <div class="section-title">电台节目</div>
            </div>
            <div class="program-grid" id="programContainer" style="margin-top: 20px;">
                <div class="loading">
                    <div class="loading-spinner"></div>
                    加载中...
                </div>
            </div>
        </div>
        
        
    </div>
    
    <script>
        let categories = [];
        let currentCategoryType = '';
        let currentRadioToplistType = 'program';
        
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
        
        // 加载电台Banner
        async function loadBanner() {
            try {
                const url = 'http://localhost:3000/dj/banner';
                console.log('请求电台Banner URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('电台Banner响应:', data);
                console.log('电台Banner完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    renderBanner(data.data);
                } else if (data.code === 200 && data.banners && Array.isArray(data.banners) && data.banners.length > 0) {
                    renderBanner(data.banners);
                } else if (data.code === 200 && data.list && Array.isArray(data.list) && data.list.length > 0) {
                    renderBanner(data.list);
                } else if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length === 0) {
                    console.log('电台Banner返回空数组');
                    document.getElementById('bannerContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                } else {
                    console.log('电台Banner数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('bannerContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载电台Banner失败:', error);
                document.getElementById('bannerContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染Banner
        function renderBanner(banners) {
            const container = document.getElementById('bannerContainer');
            
            if (!banners || banners.length === 0) {
                container.innerHTML = '<div class="empty-state">暂无Banner数据</div>';
                return;
            }
            
            // 创建轮播HTML结构
            const bannerSlides = banners.map(function(banner, index) {
                const picUrl = banner.picUrl || banner.pic || banner.imageUrl || banner.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20banner%2C%20high%20quality&image_size=wide';
                const targetTypeName = banner.targetTypeName || banner.title || banner.name || '电台';
                const typeTitle = banner.typeTitle || banner.desc || banner.description || '';
                const targetType = banner.targetType || banner.type || banner.targetTypeCode || 0;
                const targetId = banner.targetId || 0;
                const url = banner.url || '';
                
                console.log('Banner完整信息:', {
                    targetId: targetId,
                    targetType: targetType,
                    url: url,
                    targetTypeName: targetTypeName
                });
                
                // 使用数据属性存储Banner信息
                return `
                    <div class="banner-slide" data-index="` + index + `">
                        <div class="banner-item" 
                             data-target-type="` + targetType + `" 
                             data-target-id="` + targetId + `" 
                             data-url="` + (url || '') + `"
                             onclick="handleBannerClick(this)">
                            <img src="` + picUrl + `" alt="` + targetTypeName + `" loading="lazy">
                            <div class="banner-overlay">
                                <div class="banner-title">` + targetTypeName + `</div>
                                <div class="banner-desc">` + typeTitle + `</div>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');
            
            // 创建指示器
            const indicators = banners.map(function(banner, index) {
                return `<div class="banner-indicator` + (index === 0 ? ' active' : '') + `" data-index="` + index + `" onclick="goToSlide(` + index + `)"></div>`;
            }).join('');
            
            // 组合完整的轮播HTML
            const bannerHtml = `
                <div class="banner-wrapper" id="bannerWrapper">
                    ` + bannerSlides + `
                </div>
                <div class="banner-controls">
                    <button class="banner-control-btn" onclick="prevSlide()">
                        <i class="fas fa-chevron-left"></i>
                    </button>
                    <button class="banner-control-btn" onclick="nextSlide()">
                        <i class="fas fa-chevron-right"></i>
                    </button>
                </div>
                <div class="banner-indicators">
                    ` + indicators + `
                </div>
            `;
            
            container.innerHTML = bannerHtml;
            
            // 初始化轮播
            initBannerCarousel(banners.length);
        }
        
        // 轮播相关变量
        let currentSlide = 0;
        let totalSlides = 0;
        let bannerInterval = null;
        let isTransitioning = false;
        
        // 初始化轮播
        function initBannerCarousel(total) {
            totalSlides = total;
            currentSlide = 0;
            isTransitioning = false;
            
            // 初始化显示三张
            updateBannerSlides();
            
            // 开始自动轮播
            startBannerAutoplay();
            
            // 鼠标悬停时暂停轮播
            const container = document.getElementById('bannerContainer');
            if (container) {
                container.addEventListener('mouseenter', stopBannerAutoplay);
                container.addEventListener('mouseleave', startBannerAutoplay);
            }
        }
        
        // 更新幻灯片位置
        function updateBannerSlides() {
            const slides = document.querySelectorAll('.banner-slide');
            if (!slides || slides.length === 0) return;
            
            slides.forEach(function(slide, index) {
                // 清除所有状态类
                slide.classList.remove('active', 'prev', 'next', 'hidden-left', 'hidden-right');
                
                // 计算相对位置
                const diff = (index - currentSlide + totalSlides) % totalSlides;
                
                if (diff === 0) {
                    // 当前幻灯片（中间）
                    slide.classList.add('active');
                } else if (diff === 1 || diff === 1 - totalSlides) {
                    // 右边幻灯片
                    slide.classList.add('next');
                } else if (diff === totalSlides - 1 || diff === -1) {
                    // 左边幻灯片
                    slide.classList.add('prev');
                } else if (diff === 2 || diff === 2 - totalSlides) {
                    // 右边隐藏幻灯片
                    slide.classList.add('hidden-right');
                } else if (diff === totalSlides - 2 || diff === -2) {
                    // 左边隐藏幻灯片
                    slide.classList.add('hidden-left');
                } else {
                    // 其他幻灯片隐藏
                    slide.style.opacity = '0';
                    slide.style.transform = 'translateX(0) scale(0.5) translateZ(-300px)';
                }
            });
            
            // 更新指示器
            document.querySelectorAll('.banner-indicator').forEach(function(indicator, index) {
                if (index === currentSlide) {
                    indicator.classList.add('active');
                } else {
                    indicator.classList.remove('active');
                }
            });
        }
        
        // 下一张
        function nextSlide() {
            if (isTransitioning) return;
            isTransitioning = true;
            
            currentSlide = (currentSlide + 1) % totalSlides;
            updateBannerSlides();
            
            setTimeout(function() {
                isTransitioning = false;
            }, 600);
        }
        
        // 上一张
        function prevSlide() {
            if (isTransitioning) return;
            isTransitioning = true;
            
            currentSlide = (currentSlide - 1 + totalSlides) % totalSlides;
            updateBannerSlides();
            
            setTimeout(function() {
                isTransitioning = false;
            }, 600);
        }
        
        // 跳转到指定幻灯片
        function goToSlide(index) {
            if (isTransitioning || index === currentSlide) return;
            isTransitioning = true;
            
            currentSlide = index;
            updateBannerSlides();
            
            setTimeout(function() {
                isTransitioning = false;
            }, 600);
        }
        
        // 开始自动轮播
        function startBannerAutoplay() {
            stopBannerAutoplay();
            bannerInterval = setInterval(function() {
                nextSlide();
            }, 5000); // 5秒切换一次
        }
        
        // 停止自动轮播
        function stopBannerAutoplay() {
            if (bannerInterval) {
                clearInterval(bannerInterval);
                bannerInterval = null;
            }
        }
        
        // 处理Banner点击
        function handleBannerClick(element) {
            const type = parseInt(element.getAttribute('data-target-type'));
            const id = element.getAttribute('data-target-id');
            let url = element.getAttribute('data-url');
            
            console.log('点击了Banner，类型:', type, 'ID:', id, 'URL:', url);
            
            // 处理 orpheus:// 协议
            if (url && url.startsWith('orpheus://')) {
                console.log('检测到 orpheus:// 协议，尝试转换:', url);
                
                // 提取 orpheus:// 协议中的路径和ID
                const match = url.match(/orpheus:\/\/(\w+)\/(\d+)/);
                if (match) {
                    const resourceType = match[1]; // program, song, album, dj 等
                    const resourceId = match[2];
                    console.log('提取资源类型:', resourceType, '资源ID:', resourceId);
                    
                    // 根据资源类型跳转到对应的网页版页面
                    switch (resourceType) {
                        case 'program': // 电台节目
                            window.location.href = 'program-detail.jsp?id=' + resourceId;
                            return;
                        case 'song': // 歌曲
                            window.location.href = 'song-detail.jsp?id=' + resourceId;
                            return;
                        case 'album': // 专辑
                            window.location.href = 'album-detail.jsp?id=' + resourceId;
                            return;
                        case 'playlist': // 歌单
                            window.location.href = 'playlist-detail.jsp?id=' + resourceId;
                            return;
                        case 'dj': // 电台
                            window.location.href = 'radio-detail.jsp?id=' + resourceId;
                            return;
                        case 'mv': // MV
                            window.location.href = 'mv-detail.jsp?id=' + resourceId;
                            return;
                        default:
                            console.warn('未知的 orpheus:// 资源类型:', resourceType);
                            alert('该内容需要在网易云音乐客户端中查看');
                            return;
                    }
                } else {
                    console.warn('无法解析 orpheus:// URL:', url);
                    alert('该内容需要在网易云音乐客户端中查看');
                    return;
                }
            }
            
            // 处理普通URL
            switch (type) {
                case 1: // 单曲
                    window.location.href = 'song-detail.jsp?id=' + id;
                    break;
                case 10: // 专辑
                    window.location.href = 'album-detail.jsp?id=' + id;
                    break;
                case 1000: // 歌单
                    window.location.href = 'playlist-detail.jsp?id=' + id;
                    break;
                case 1004: // MV
                    window.location.href = 'mv-detail.jsp?id=' + id;
                    break;
                case 1009: // 电台节目
                    window.location.href = 'radio-detail.jsp?id=' + id;
                    break;
                case 3000: // 外部链接
                case 60001: // 数字专辑/专题
                    if (url) {
                        window.location.href = url;
                    } else if (id && type === 60001) {
                        // 如果是数字专辑但没给URL，尝试跳到普通专辑页
                        window.location.href = 'album-detail.jsp?id=' + id;
                    } else {
                        alert('该内容暂不支持查看详情');
                    }
                    break;
                default:
                    alert('该内容暂不支持查看详情');
                    console.warn('未处理的Banner类型:', type);
            }
        }
        
        // 加载个性推荐
        async function loadPersonalize() {
            try {
                const url = 'http://localhost:3000/dj/personalize/recommend?limit=6';
                console.log('请求个性推荐URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('个性推荐响应:', data);
                
                if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    renderRadioList(data.data, 'personalizeContainer');
                } else {
                    document.getElementById('personalizeContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载个性推荐失败:', error);
                document.getElementById('personalizeContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 加载热门电台
        async function loadHot() {
            try {
                const url = 'http://localhost:3000/dj/hot?limit=12';
                console.log('请求热门电台URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('热门电台响应:', data);
                
                if (data.code === 200 && data.djRadios && Array.isArray(data.djRadios)) {
                    renderRadioList(data.djRadios, 'hotContainer');
                } else if (data.code === 200 && data.data && Array.isArray(data.data)) {
                    renderRadioList(data.data, 'hotContainer');
                } else {
                    document.getElementById('hotContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载热门电台失败:', error);
                document.getElementById('hotContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 加载电台分类
        async function loadCategories() {
            try {
                const url = 'http://localhost:3000/dj/catelist';
                console.log('请求电台分类URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('电台分类响应:', data);
                
                if (data.code === 200 && data.categories && Array.isArray(data.categories)) {
                    categories = data.categories;
                    loadCategoryRecommend('');
                } else {
                    document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载电台分类失败:', error);
                document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        async function loadCategoryRecommend(type) {
            try {
                const url = 'http://localhost:3000/dj/category/recommend';
                console.log('请求分类推荐URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('分类推荐响应:', data);
                console.log('分类推荐完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    renderCategoryTabs(data.data);
                    if (data.data[0].radios && Array.isArray(data.data[0].radios) && data.data[0].radios.length > 0) {
                        renderRadioList(data.data[0].radios, 'categoryContainer');
                    } else {
                        document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                    }
                } else if (data.code === 200 && data.categories && Array.isArray(data.categories) && data.categories.length > 0) {
                    renderCategoryTabs(data.categories);
                    if (data.categories[0].radios && Array.isArray(data.categories[0].radios) && data.categories[0].radios.length > 0) {
                        renderRadioList(data.categories[0].radios, 'categoryContainer');
                    } else {
                        document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                    }
                } else {
                    console.log('分类推荐数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据（需要登录）</div>';
                }
            } catch (error) {
                console.error('加载分类推荐失败:', error);
                document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染分类标签
        function renderCategoryTabs(categories) {
            const container = document.getElementById('categoryTabs');
            
            const tabs = categories.map(function(category) {
                return `
                    <button class="category-tab" data-category="` + category.categoryId + `" onclick="switchCategory(` + category.categoryId + `)">` + category.categoryName + `</button>
                `;
            }).join('');
            
            container.innerHTML = '<button class="category-tab active" data-category="" onclick="switchCategory(\'\')">全部</button>' + tabs;
        }
        
        // 切换分类
        function switchCategory(categoryId) {
            document.querySelectorAll('#categoryTabs .category-tab').forEach(tab => {
                tab.classList.remove('active');
                if (tab.dataset.category == categoryId) {
                    tab.classList.add('active');
                }
            });
            
            loadCategoryRadios(categoryId);
        }
        
        // 加载分类电台
        async function loadCategoryRadios(categoryId) {
            try {
                const url = 'http://localhost:3000/dj/category/recommend';
                console.log('请求分类电台URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('分类电台响应:', data);
                
                if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    const category = data.data.find(function(cat) {
                        return cat.categoryId == categoryId;
                    });
                    
                    if (category && category.radios && Array.isArray(category.radios) && category.radios.length > 0) {
                        renderRadioList(category.radios, 'categoryContainer');
                    } else if (!categoryId) {
                        renderRadioList(data.data[0].radios, 'categoryContainer');
                    } else {
                        document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                    }
                } else {
                    console.log('分类电台数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载分类电台失败:', error);
                document.getElementById('categoryContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 加载付费精选
        async function loadPaygift() {
            try {
                const url = 'http://localhost:3000/dj/paygift?limit=12';
                console.log('请求付费精选URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('付费精选响应:', data);
                console.log('付费精选完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data && data.data.list && Array.isArray(data.data.list) && data.data.list.length > 0) {
                    renderRadioList(data.data.list, 'paygiftContainer');
                } else if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    renderRadioList(data.data, 'paygiftContainer');
                } else if (data.code === 200 && data.djRadios && Array.isArray(data.djRadios) && data.djRadios.length > 0) {
                    renderRadioList(data.djRadios, 'paygiftContainer');
                } else if (data.code === 200 && data.list && Array.isArray(data.list) && data.list.length > 0) {
                    renderRadioList(data.list, 'paygiftContainer');
                } else if (data.code === 200 && data.data && data.data.list && Array.isArray(data.data.list) && data.data.list.length === 0) {
                    console.log('付费精选返回空数组，可能需要登录');
                    document.getElementById('paygiftContainer').innerHTML = '<div class="empty-state">暂无数据（需要登录）</div>';
                } else {
                    console.log('付费精选数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('paygiftContainer').innerHTML = '<div class="empty-state">暂无数据（需要登录）</div>';
                }
            } catch (error) {
                console.error('加载付费精选失败:', error);
                document.getElementById('paygiftContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 加载更多类型
        async function loadMoreType(type) {
            try {
                let url = '';
                if (type === 'recommend') {
                    url = 'http://localhost:3000/dj/category/recommend';
                } else if (type === 'excludehot') {
                    url = 'http://localhost:3000/dj/category/excludehot';
                }
                console.log('请求更多类型URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('更多类型响应:', data);
                console.log('更多类型完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    if (type === 'recommend') {
                        renderRecommendCategories(data.data);
                    } else if (type === 'excludehot') {
                        renderExcludeHotCategories(data.data);
                    }
                } else if (data.code === 200 && data.categories && Array.isArray(data.categories) && data.categories.length > 0) {
                    renderExcludeHotCategories(data.categories);
                } else {
                    console.log('更多类型数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('moreTypeContainer').innerHTML = '<div class="empty-state">暂无数据（需要登录）</div>';
                }
            } catch (error) {
                console.error('加载更多类型失败:', error);
                document.getElementById('moreTypeContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 加载电台节目
        async function loadPrograms() {
            try {
                const url = 'http://localhost:3000/dj/program?rid=336355127&limit=30';
                console.log('请求电台节目URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('电台节目响应:', data);
                console.log('电台节目完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.programs && Array.isArray(data.programs) && data.programs.length > 0) {
                    renderPrograms(data.programs);
                } else if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    renderPrograms(data.data);
                } else if (data.code === 200 && data.list && Array.isArray(data.list) && data.list.length > 0) {
                    renderPrograms(data.list);
                } else {
                    console.log('电台节目数据为空或结构不匹配，所有字段:', Object.keys(data));
                    document.getElementById('programContainer').innerHTML = '<div class="empty-state">暂无数据</div>';
                }
            } catch (error) {
                console.error('加载电台节目失败:', error);
                document.getElementById('programContainer').innerHTML = '<div class="empty-state">加载失败</div>';
            }
        }
        
        // 渲染电台节目
        function renderPrograms(programs) {
            const container = document.getElementById('programContainer');
            
            const programElements = programs.map(function(program) {
                const coverUrl = program.coverUrl || program.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&image_size=wide';
                const name = program.name || program.mainTitle || '未知节目';
                const description = program.description || program.desc || '';
                const dj = program.dj || {};
                const djName = dj.nickname || dj.name || '未知主播';
                const djAvatar = dj.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                
                // 尝试从多个字段提取统计数据
                const playCount = program.listenerCount || program.played || program.playCount || program.mainSong?.playedNum || 0;
                const likeCount = program.likedCount || program.likeCount || 0;
                const commentCount = program.commentCount || 0;
                
                const programId = program.id || program.programId || 0;
                const mainTrackId = program.mainTrackId || program.mainSong?.id || 0;
                
                return `
                    <div class="program-item" onclick="openProgramDetail(` + programId + `, ` + mainTrackId + `)">
                        <div class="program-cover">
                            <img src="` + coverUrl + `" alt="` + name + `" loading="lazy">
                            <div class="program-play-icon">
                                <i class="fas fa-play"></i>
                            </div>
                        </div>
                        <div class="program-info">
                            <div class="program-title">` + name + `</div>
                            <div class="program-desc">` + description + `</div>
                            <div class="program-meta">
                                <div class="program-dj">
                                    <img class="program-dj-avatar" src="` + djAvatar + `" alt="` + djName + `">
                                    <span>` + djName + `</span>
                                </div>
                                <div class="program-stats">
                                    <div class="program-stat">
                                        <i class="fas fa-headphones"></i>
                                        <span>` + formatNumber(playCount) + `</span>
                                    </div>
                                    <div class="program-stat">
                                        <i class="fas fa-heart"></i>
                                        <span>` + formatNumber(likeCount) + `</span>
                                    </div>
                                    <div class="program-stat">
                                        <i class="fas fa-comment"></i>
                                        <span>` + formatNumber(commentCount) + `</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = programElements;
        }
        
        // 打开节目详情
        function openProgramDetail(programId, mainTrackId) {
            console.log('打开节目详情:', programId, '主音轨ID:', mainTrackId);
            window.location.href = 'program-detail.jsp?id=' + programId + '&trackId=' + mainTrackId;
        }
        
        // 渲染推荐类型分类
        function renderRecommendCategories(categories) {
            const container = document.getElementById('moreTypeContainer');
            
            const categoryElements = categories.map(function(category) {
                const categoryName = category.categoryName || '未知分类';
                const categoryId = category.categoryId;
                const radios = category.radios || [];
                const radioCount = radios.length;
                
                let radiosHtml = '';
                if (radios.length > 0) {
                    radiosHtml = radios.slice(0, 3).map(function(radio) {
                        const picUrl = radio.picUrl || radio.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20cover%2C%20high%20quality&image_size=square';
                        const name = radio.name || '未知电台';
                        const playCount = radio.playCount || 0;
                        const subCount = radio.subCount || 0;
                        
                        return `
                            <div class="radio-card" onclick="openRadioDetail(` + radio.id + `, 'radio')">
                                <div class="radio-cover">
                                    <img src="` + picUrl + `" alt="` + name + `">
                                    <div class="radio-play-btn">
                                        <i class="fas fa-play"></i>
                                    </div>
                                </div>
                                <div class="radio-info">
                                    <div class="radio-name">` + name + `</div>
                                    <div class="radio-dj">` + formatNumber(playCount) + ` 播放</div>
                                </div>
                            </div>
                        `;
                    }).join('');
                }
                
                return `
                    <div class="category-group">
                        <div class="category-group-header">
                            <div class="category-group-title">` + categoryName + `</div>
                            <div class="category-group-count">` + radioCount + ` 个电台</div>
                        </div>
                        <div class="radio-grid">
                            ` + radiosHtml + `
                        </div>
                        <div class="view-more-btn" onclick="openCategoryDetail(` + categoryId + `, '` + categoryName + `')">
                            查看更多 <i class="fas fa-arrow-right"></i>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = categoryElements;
        }
        
        // 渲染非热门类型分类
        function renderExcludeHotCategories(categories) {
            const container = document.getElementById('moreTypeContainer');
            
            const categoryElements = categories.map(function(category) {
                const picUrl = category.pic56x56Url || category.pic96x96Url || category.picWebUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20category%20icon%2C%20high%20quality&image_size=square';
                const name = category.name || '未知分类';
                const categoryId = category.id;
                
                return `
                    <div class="radio-card" onclick="openCategoryDetail(` + categoryId + `, '` + name + `')">
                        <div class="radio-cover">
                            <img src="` + picUrl + `" alt="` + name + `">
                            <div class="radio-play-btn">
                                <i class="fas fa-arrow-right"></i>
                            </div>
                        </div>
                        <div class="radio-info">
                            <div class="radio-name">` + name + `</div>
                            <div class="radio-dj">点击查看</div>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = categoryElements;
        }
        
        // 打开分类详情
        function openCategoryDetail(categoryId, categoryName) {
            console.log('打开分类详情:', categoryId, categoryName);
            window.location.href = 'radio.jsp?categoryId=' + categoryId + '&categoryName=' + encodeURIComponent(categoryName);
        }
        
        // 切换更多类型
        function switchMoreType(type) {
            document.querySelectorAll('#moreTypeTabs .category-tab').forEach(tab => {
                tab.classList.remove('active');
                if (tab.dataset.type === type) {
                    tab.classList.add('active');
                }
            });
            
            loadMoreType(type);
        }
        
        // 渲染电台列表
        function renderRadioList(radios, containerId) {
            const container = document.getElementById(containerId);
            
            if (!radios || radios.length === 0) {
                container.innerHTML = '<div class="empty-state">暂无数据</div>';
                return;
            }
            
            const radioElements = radios.map(function(radio) {
                const picUrl = radio.picUrl || radio.coverUrl || radio.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20cover%2C%20high%20quality&image_size=square';
                const name = radio.name || radio.nickName || '未知电台';
                const djName = radio.dj?.nickname || radio.creatorName || radio.nickName || '未知主播';
                const playCount = radio.playCount || 0;
                const subCount = radio.subCount || 0;
                const programCount = radio.programCount || 0;
                
                return `
                    <div class="radio-card" onclick="openRadioDetail(` + radio.id + `, 'radio')">
                        <div class="radio-cover">
                            <img src="` + picUrl + `" alt="` + name + `">
                            <div class="radio-play-btn">
                                <i class="fas fa-play"></i>
                            </div>
                        </div>
                        <div class="radio-info">
                            <div class="radio-name">` + name + `</div>
                            <div class="radio-dj">` + djName + `</div>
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
                                    ` + programCount + `
                                </div>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = radioElements;
        }
        
        // 打开电台/节目/主播详情
        function openRadioDetail(id, type) {
            console.log('打开详情:', id, '类型:', type);
            
            if (type === 'program' || type === 'hours') {
                // 节目详情
                window.location.href = 'program-detail.jsp?id=' + id;
            } else if (type === 'dj' || type === 'newcomer' || type === 'popular') {
                // 主播详情
                window.location.href = 'user-detail.jsp?id=' + id;
            } else {
                // 电台详情
                window.location.href = 'radio-detail.jsp?id=' + id;
            }
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            const categoryId = urlParams.get('categoryId');
            const categoryName = urlParams.get('categoryName');
            
            if (categoryId && categoryName) {
                console.log('加载分类电台:', categoryId, categoryName);
                loadCategoryRadiosByCategory(categoryId, categoryName);
            } else {
                loadBanner();
                loadPersonalize();
                loadHot();
                loadCategories();
                loadPaygift();
                loadMoreType('recommend');
                loadRadioToplist('program');
                loadPrograms();
            }
        });
        
        // 切换电台排行榜类型
        function switchRadioToplistType(type) {
            currentRadioToplistType = type;
            
            // 更新按钮状态
            document.querySelectorAll('#radioToplistTabs .radio-tab').forEach(tab => {
                tab.classList.remove('active');
                if (tab.dataset.type === type) {
                    tab.classList.add('active');
                }
            });
            
            // 加载对应类型的电台榜单
            loadRadioToplist(type);
        }
        
        // 加载电台排行榜
        async function loadRadioToplist(type) {
            try {
                let url = '';
                
                // 根据类型选择不同的API接口
                switch(type) {
                    case 'program':
                        url = 'http://localhost:3000/dj/program/toplist?limit=30';
                        break;
                    case 'hours':
                        url = 'http://localhost:3000/dj/program/toplist/hours?limit=30';
                        break;
                    case 'dj':
                        url = 'http://localhost:3000/dj/toplist/hours?limit=30';
                        break;
                    case 'newcomer':
                        url = 'http://localhost:3000/dj/toplist/newcomer?limit=30';
                        break;
                    case 'popular':
                        url = 'http://localhost:3000/dj/toplist/popular?limit=30';
                        break;
                    case 'hot':
                        url = 'http://localhost:3000/dj/toplist?type=hot&limit=30';
                        break;
                    case 'new':
                        url = 'http://localhost:3000/dj/toplist?type=new&limit=30';
                        break;
                    default:
                        url = 'http://localhost:3000/dj/program/toplist?limit=30';
                }
                
                console.log('请求电台榜单URL:', url);
                
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const data = await response.json();
                console.log('电台榜单API响应:', data);
                
                if (data.code === 200) {
                    console.log('电台榜单完整数据:', JSON.stringify(data, null, 2));
                    console.log('当前榜单类型:', type);
                    
                    let items = [];
                    
                    // 根据不同类型提取数据
                    if (type === 'program') {
                        // 节目榜数据在toplist字段中
                        items = data.toplist || [];
                        console.log('节目榜数据:', items);
                    } else if (type === 'hot' || type === 'new') {
                        // 热门电台榜、新晋电台榜
                        // 数据可能在toplist、data.toplist或其他字段中
                        if (data.toplist && Array.isArray(data.toplist)) {
                            items = data.toplist;
                        } else if (data.data && data.data.toplist && Array.isArray(data.data.toplist)) {
                            items = data.data.toplist;
                        } else if (data.data && Array.isArray(data.data)) {
                            items = data.data;
                        } else if (Array.isArray(data)) {
                            items = data;
                        } else {
                            items = [];
                        }
                        console.log('电台榜数据 (type=' + type + '):', items);
                        console.log('第一个项目数据:', items[0] ? JSON.stringify(items[0], null, 2) : '无');
                    } else if (type === 'dj' || type === 'newcomer' || type === 'popular') {
                        // 主播榜
                        console.log('处理主播榜，type=' + type);
                        console.log('所有顶级字段:', Object.keys(data));
                        console.log('data字段内容:', JSON.stringify(data.data, null, 2));
                        console.log('data字段类型:', typeof data.data);
                        
                        // 主播榜数据在data.list中
                        if (data.data && data.data.list && Array.isArray(data.data.list)) {
                            items = data.data.list;
                            console.log('使用 data.data.list');
                        } else if (data.data && Array.isArray(data.data)) {
                            items = data.data;
                            console.log('使用 data.data (数组)');
                        } else if (data.list && Array.isArray(data.list)) {
                            items = data.list;
                            console.log('使用 data.list');
                        } else if (Array.isArray(data)) {
                            items = data;
                            console.log('使用 data 本身');
                        } else {
                            items = [];
                            console.log('没有找到有效的数组数据');
                        }
                        console.log('主播榜数据 (type=' + type + '):', items);
                        console.log('主播数量:', items.length);
                        if (items.length > 0) {
                            console.log('第一个主播数据:', JSON.stringify(items[0], null, 2));
                            console.log('第一个主播的所有字段:', Object.keys(items[0]));
                        }
                    } else if (data.data && data.data.list) {
                        // 其他榜单数据在data.list中
                        items = data.data.list;
                    } else if (data.list) {
                        items = data.list;
                    } else if (data.data) {
                        items = data.data;
                    } else {
                        items = [];
                    }
                    
                    console.log('提取的电台榜单数据:', items);
                    console.log('电台数量:', items.length);
                    
                    renderRadioToplist(items, type);
                } else {
                    console.error('获取电台榜单失败:', data);
                    document.getElementById('radioToplistContainer').innerHTML = '<div class="empty-state">获取电台榜单失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('获取电台榜单失败:', error);
                document.getElementById('radioToplistContainer').innerHTML = '<div class="empty-state">获取电台榜单失败，请稍后重试</div>';
            }
        }
        
        // 渲染电台排行榜
        function renderRadioToplist(items, type) {
            const container = document.getElementById('radioToplistContainer');
            
            // 检查items是否有效
            if (!items || !Array.isArray(items) || items.length === 0) {
                console.log('电台榜单数据为空或无效');
                container.innerHTML = '<div class="empty-state">暂无数据</div>';
                return;
            }
            
            console.log('开始渲染电台榜单，类型:', type, '数量:', items.length);
            
            // 前三名特殊布局
            let top3Html = '';
            if (items.length >= 3) {
                top3Html = '<div class="radio-top3-container">';
                for (let i = 0; i < 3; i++) {
                    const item = items[i];
                    const rank = i + 1;
                    
                    console.log('处理前' + rank + '名:', item);
                    
                    // 提取数据
                    let coverUrl = '';
                    let name = '';
                    let djName = '';
                    let playCount = 0;
                    let likeCount = 0;
                    let commentCount = 0;
                    let itemId = '';
                    let itemType = 'radio';
                    
                    if (type === 'program' || type === 'hours') {
                        const program = item.program || {};
                        const dj = program.dj || {};
                        coverUrl = program.coverUrl || program.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&image_size=square';
                        name = program.name || program.mainTitle || '未知节目';
                        djName = dj.nickname || dj.name || '未知主播';
                        
                        // 尝试从多个字段提取统计数据
                        playCount = program.mainSong?.playedNum || program.playCount || program.listenerCount || 0;
                        likeCount = program.likedCount || program.likeCount || 0;
                        commentCount = program.commentCount || 0;
                        
                        itemId = program.id || item.id;
                        itemType = 'program';
                    } else if (type === 'hot' || type === 'new') {
                        console.log('处理电台榜项目 (前' + rank + '名):', JSON.stringify(item, null, 2));
                        console.log('item的所有字段:', Object.keys(item));
                        
                        coverUrl = item.picUrl || item.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20station%20cover%2C%20high%20quality&image_size=square';
                        name = item.name || '未知电台';
                        djName = item.creatorName || item.dj?.nickname || '未知主播';
                        
                        // 尝试从多个字段提取统计数据
                        playCount = item.playCount || item.playedNum || item.listenerCount || item.subCount || 0;
                        likeCount = item.subCount || item.likeCount || item.likedCount || 0;
                        commentCount = item.programCount || item.commentCount || 0;
                        
                        // 尝试从多个字段提取电台ID
                        itemId = item.id || item.rid || item.radioId || item.radio?.id || '';
                        console.log('提取的电台ID:', itemId, '来源:', itemId === item.id ? 'id' : itemId === item.rid ? 'rid' : itemId === item.radioId ? 'radioId' : 'radio.id');
                        
                        itemType = 'radio';
                    } else if (type === 'dj' || type === 'newcomer' || type === 'popular') {
                        // 主播榜
                        console.log('处理主播榜项目 (前' + rank + '名):', JSON.stringify(item, null, 2));
                        console.log('item的所有字段:', Object.keys(item));
                        
                        coverUrl = item.avatarUrl || item.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                        name = item.nickName || item.nickname || item.name || '未知主播';
                        djName = '粉丝: ' + formatNumber(item.userFollowedCount || item.followeds || item.followerCount || 0);
                        
                        // 尝试从多个字段提取统计数据
                        playCount = item.score || item.playCount || 0;
                        likeCount = item.userFollowedCount || item.followeds || item.followerCount || 0;
                        commentCount = 0;
                        
                        // 主播ID就是userId
                        itemId = item.id;
                        itemType = 'dj';
                    } else {
                        coverUrl = item.avatarUrl || item.picUrl || item.coverUrl || item.avatar || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20dj%20avatar%2C%20high%20quality&image_size=square';
                        name = item.nickName || item.name || item.programName || item.mainTitle || '未知电台';
                        djName = item.nickname || item.nickName || '未知主播';
                        playCount = item.score || item.playCount || 0;
                        likeCount = item.likeCount || 0;
                        commentCount = item.commentCount || 0;
                        itemId = item.id;
                        itemType = 'radio';
                    }
                    
                    top3Html += `
                        <div class="radio-top3-item rank-` + rank + `" onclick="openRadioDetail(` + itemId + `, '` + itemType + `')">
                            <div class="radio-top3-cover">
                                <div class="radio-top3-rank rank-` + rank + `">` + rank + `</div>
                                <img src="` + coverUrl + `" alt="` + name + `">
                            </div>
                            <div class="radio-top3-name">` + name + `</div>
                            <div class="radio-top3-dj-name">` + djName + `</div>
                            <div class="radio-top3-stats">
                                <div class="radio-top3-stat">▶ ` + formatNumber(playCount) + `</div>
                                <div class="radio-top3-stat">❤️ ` + formatNumber(likeCount) + `</div>
                                <div class="radio-top3-stat">💬 ` + formatNumber(commentCount) + `</div>
                            </div>
                        </div>
                    `;
                }
                top3Html += '</div>';
            }
            
            // 其他电台列表
            const otherItems = items.slice(3);
            const otherHtml = otherItems.map(function(item, index) {
                const rank = index + 4;
                
                console.log('处理第' + rank + '名:', item);
                
                // 提取数据
                let coverUrl = '';
                let name = '';
                let djName = '';
                let playCount = 0;
                let likeCount = 0;
                let commentCount = 0;
                let itemId = '';
                let itemType = 'radio';
                
                if (type === 'program' || type === 'hours') {
                    const program = item.program || {};
                    const dj = program.dj || {};
                    coverUrl = program.coverUrl || program.blurCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&image_size=square';
                    name = program.name || program.mainTitle || '未知节目';
                    djName = dj.nickname || dj.name || '未知主播';
                    
                    // 尝试从多个字段提取统计数据
                    playCount = program.mainSong?.playedNum || program.playCount || program.listenerCount || 0;
                    likeCount = program.likedCount || program.likeCount || 0;
                    commentCount = program.commentCount || 0;
                    
                    itemId = program.id || item.id;
                    itemType = 'program';
                } else if (type === 'hot' || type === 'new') {
                    console.log('处理电台榜项目 (第' + rank + '名):', JSON.stringify(item, null, 2));
                    console.log('item的所有字段:', Object.keys(item));
                    
                    coverUrl = item.picUrl || item.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20station%20cover%2C%20high%20quality&image_size=square';
                    name = item.name || '未知电台';
                    djName = item.creatorName || item.dj?.nickname || '未知主播';
                    
                    // 尝试从多个字段提取统计数据
                    playCount = item.playCount || item.playedNum || item.listenerCount || item.subCount || 0;
                    likeCount = item.subCount || item.likeCount || item.likedCount || 0;
                    commentCount = item.programCount || item.commentCount || 0;
                    
                    // 尝试从多个字段提取电台ID
                    itemId = item.id || item.rid || item.radioId || item.radio?.id || '';
                    console.log('提取的电台ID:', itemId, '来源:', itemId === item.id ? 'id' : itemId === item.rid ? 'rid' : itemId === item.radioId ? 'radioId' : 'radio.id');
                    
                    itemType = 'radio';
                } else if (type === 'dj' || type === 'newcomer' || type === 'popular') {
                    // 主播榜
                    console.log('处理主播榜项目 (第' + rank + '名):', JSON.stringify(item, null, 2));
                    console.log('item的所有字段:', Object.keys(item));
                    
                    coverUrl = item.avatarUrl || item.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                    name = item.nickName || item.nickname || item.name || '未知主播';
                    djName = '粉丝: ' + formatNumber(item.userFollowedCount || item.followeds || item.followerCount || 0);
                    
                    // 尝试从多个字段提取统计数据
                    playCount = item.score || item.playCount || 0;
                    likeCount = item.userFollowedCount || item.followeds || item.followerCount || 0;
                    commentCount = 0;
                    
                    // 主播ID就是userId
                    itemId = item.id;
                    itemType = 'dj';
                } else {
                    coverUrl = item.avatarUrl || item.picUrl || item.coverUrl || item.avatar || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20dj%20avatar%2C%20high%20quality&image_size=square';
                    name = item.nickName || item.name || item.programName || item.mainTitle || '未知电台';
                    djName = item.nickname || item.nickName || '未知主播';
                    playCount = item.score || item.playCount || 0;
                    likeCount = item.likeCount || 0;
                    commentCount = item.commentCount || 0;
                    itemId = item.id;
                    itemType = 'radio';
                }
                
                return `
                    <div class="radio-other-item" onclick="openRadioDetail(` + itemId + `, '` + itemType + `')">
                        <div class="radio-other-rank">` + rank + `</div>
                        <div class="radio-other-cover">
                            <img src="` + coverUrl + `" alt="` + name + `">
                        </div>
                        <div class="radio-other-info">
                            <div class="radio-other-name">` + name + `</div>
                            <div class="radio-other-dj-name">` + djName + `</div>
                            <div class="radio-other-stats">
                                <div class="radio-other-stat">▶ ` + formatNumber(playCount) + `</div>
                                <div class="radio-other-stat">❤️ ` + formatNumber(likeCount) + `</div>
                                <div class="radio-other-stat">💬 ` + formatNumber(commentCount) + `</div>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');
            
            // 组合HTML
            let html = '';
            if (top3Html) {
                html = html + top3Html;
            }
            if (otherHtml) {
                html = html + '<div class="radio-other-list">' + otherHtml + '</div>';
            }
            
            container.innerHTML = html;
            console.log('电台榜单渲染完成');
        }
        
        // 根据分类加载电台
        async function loadCategoryRadiosByCategory(categoryId, categoryName) {
            try {
                const url = 'http://localhost:3000/dj/radio/hot?cateId=' + categoryId + '&limit=30';
                console.log('请求分类电台URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('分类电台响应:', data);
                console.log('分类电台完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.djRadios && Array.isArray(data.djRadios) && data.djRadios.length > 0) {
                    document.querySelector('.page-title').innerHTML = '<i class="fas fa-broadcast-tower"></i> ' + categoryName;
                    document.querySelector('.container').innerHTML = `
                        <div class="back-btn" onclick="goBack()">
                            <i class="fas fa-arrow-left"></i>
                            返回
                        </div>
                        <div class="radio-grid" id="categoryRadiosContainer" style="margin-top: 20px;">
                        </div>
                    `;
                    renderRadioList(data.djRadios, 'categoryRadiosContainer');
                } else if (data.code === 200 && data.data && Array.isArray(data.data) && data.data.length > 0) {
                    document.querySelector('.page-title').innerHTML = '<i class="fas fa-broadcast-tower"></i> ' + categoryName;
                    document.querySelector('.container').innerHTML = `
                        <div class="back-btn" onclick="goBack()">
                            <i class="fas fa-arrow-left"></i>
                            返回
                        </div>
                        <div class="radio-grid" id="categoryRadiosContainer" style="margin-top: 20px;">
                        </div>
                    `;
                    renderRadioList(data.data, 'categoryRadiosContainer');
                } else {
                    document.querySelector('.page-title').innerHTML = '<i class="fas fa-broadcast-tower"></i> ' + categoryName;
                    document.querySelector('.container').innerHTML = `
                        <div class="back-btn" onclick="goBack()">
                            <i class="fas fa-arrow-left"></i>
                            返回
                        </div>
                        <div class="empty-state">暂无数据</div>
                    `;
                }
            } catch (error) {
                console.error('加载分类电台失败:', error);
                document.querySelector('.page-title').innerHTML = '<i class="fas fa-broadcast-tower"></i> ' + categoryName;
                document.querySelector('.container').innerHTML = `
                    <div class="back-btn" onclick="goBack()">
                        <i class="fas fa-arrow-left"></i>
                        返回
                    </div>
                    <div class="empty-state">加载失败</div>
                `;
            }
        }
        
        // 返回上一页
        function goBack() {
            window.location.href = 'radio.jsp';
        }
    </script>
</body>
</html>