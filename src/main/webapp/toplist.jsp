<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>排行榜 - 音乐网站</title>
     <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    <style>
        /* 基础样式重置 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        /* 容器 */
        .container {
            display: flex;
            min-height: 100vh;
            margin: 0 auto;
            background-color: white;
        }
        

        
        /* 主内容区 */
        .main-content {
            flex: 1;
            margin-left: 240px;
            min-height: 100vh;
        }
        
        .content-wrapper {
            padding: 30px 40px;
        }
        
        /* 页面标题 */
        .page-title {
            font-size: 32px;
            font-weight: 600;
            color: #333;
            margin-bottom: 30px;
            text-align: center;
        }
        
        /* 页面标题和切换按钮 */
        .page-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 24px;
        }
        
        .toplist-toggle {
            display: flex;
            gap: 8px;
        }
        
        .toggle-btn {
            padding: 8px 20px;
            border: 2px solid #e9ecef;
            background: white;
            color: #666;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .toggle-btn:hover {
            border-color: #667eea;
            color: #667eea;
        }
        
        .toggle-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        /* 歌手榜单容器 */
        .artist-toplist-container {
            background: white;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .artist-type-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 2px solid #f0f0f0;
        }
        
        .artist-tab {
            padding: 8px 20px;
            border: none;
            background: none;
            color: #666;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border-radius: 20px;
        }
        
        .artist-tab:hover {
            background: #f0f0f0;
        }
        
        .artist-tab.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .artist-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        /* 前三名特殊布局 */
        .artist-top3 {
            display: flex;
            justify-content: center;
            align-items: flex-end;
            gap: 30px;
            margin-bottom: 40px;
            padding: 40px 20px 20px;
            background: linear-gradient(135deg, #ff9d00c2 0%, #e9ecef 100%);
            border-radius: 12px;
        }
        
        .artist-top3-item {
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .artist-top3-item:hover {
            transform: translateY(-8px);
        }
        
        .artist-top3-item.rank-1 {
            order: 2;
            transform: scale(1.6);
            z-index: 3;
        }
        
        .artist-top3-item.rank-2 {
            order: 1;
            transform: scale(1.1);
            z-index: 2;
        }
        
        .artist-top3-item.rank-3 {
            order: 3;
            transform: scale(1.05);
            z-index: 1;
        }
        
        .artist-top3-cover {
            width: 140px;
            height: 140px;
            /* border-radius: 50%; */
            overflow: hidden;
            margin: 0 auto 12px;
            /* border: 6px solid white; */
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
            position: relative;
        }
        
        .artist-top3-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-top3-rank {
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
        
        .artist-top3-rank.rank-1 {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
        }
        
        .artist-top3-rank.rank-2 {
            background: linear-gradient(135deg, #c0c0c0 0%, #a0a0a0 100%);
        }
        
        .artist-top3-rank.rank-3 {
            background: linear-gradient(135deg, #cd7f32 0%, #b87333 100%);
        }
        
        .artist-top3-name {
            font-size: 18px;
            font-weight: 600;
            color: #ffffff;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 160px;
        }
        
        .artist-top3-score {
            font-size: 14px;
            color: #767676;
            font-weight: 500;
        }
        
        /* 其他歌手列表 */
        .artist-other-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .artist-item {
            background: #f8f9fa;
            border-radius: 8px;
            padding: 16px;
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
            position: relative;
            overflow: hidden;
        }
        
        .artist-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .artist-rank {
            position: absolute;
            top: 0;
            left: 0;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            font-weight: 700;
            color: white;
            border-bottom-right-radius: 8px;
        }
        
        .artist-rank.rank-1 {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
        }
        
        .artist-rank.rank-2 {
            background: linear-gradient(135deg, #c0c0c0 0%, #a0a0a0 100%);
        }
        
        .artist-rank.rank-3 {
            background: linear-gradient(135deg, #cd7f32 0%, #b87333 100%);
        }
        
        .artist-rank.rank-other {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .artist-cover {
            width: 185px;
            height: 200px;
            /* border-radius: 50%; */
            overflow: hidden;
            margin: 0 auto 12px;
            border: 4px solid white;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .artist-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-name {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .artist-score {
            font-size: 14px;
            color: #999;
        }
        
        /* 电台排行榜容器 */
        .radio-toplist-container {
            background: white;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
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
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .radio-list {
            /* display: grid; */
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .radio-item {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            border-radius: 12px;
            padding: 20px;
            transition: all 0.3s;
            cursor: pointer;
            position: relative;
            overflow: hidden;
        }
        
        .radio-item:hover {
            transform: translateY(-6px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
        }
        
        /* 前三名特殊布局容器 */
        .radio-top3-container {
            display: flex;
            justify-content: center;
            align-items: flex-end;
            gap: 30px;
            margin-bottom: 40px;
            padding: 40px 20px 20px;
            /* background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%); */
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
            color: #667eea;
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
        
        .radio-rank {
            position: absolute;
            top: 0;
            left: 0;
            width: 50px;
            height: 50px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            font-weight: 700;
            color: white;
            border-bottom-right-radius: 12px;
        }
        
        .radio-rank.rank-1 {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
        }
        
        .radio-rank.rank-2 {
            background: linear-gradient(135deg, #c0c0c0 0%, #a0a0a0 100%);
        }
        
        .radio-rank.rank-3 {
            background: linear-gradient(135deg, #cd7f32 0%, #b87333 100%);
        }
        
        .radio-rank.rank-other {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .radio-cover {
            width: 80px;
            height: 80px;
            border-radius: 8px;
            overflow: hidden;
            margin: 0 auto 16px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .radio-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-info {
            text-align: center;
        }
        
        .radio-name {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .radio-dj-name {
            font-size: 14px;
            color: #666;
            margin-bottom: 4px;
        }
        
        .radio-stats {
            display: flex;
            justify-content: center;
            gap: 16px;
            margin-top: 8px;
        }
        
        .radio-stat {
            font-size: 13px;
            color: #999;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 导航标签 */
        .top-nav {
            display: flex;
            justify-content: center;
            gap: 24px;
            margin-bottom: 30px;
            padding: 16px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
        }
        
        .top-nav-item {
            padding: 10px 24px;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 500;
            color: rgba(255, 255, 255, 0.8);
            cursor: pointer;
            transition: all 0.3s;
            background: rgba(255, 255, 255, 0.1);
        }
        
        .top-nav-item:hover {
            color: white;
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }
        
        .top-nav-item.active {
            color: #667eea;
            background: white;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        /* 榜单分类 */
        .rank-tabs {
            display: flex;
            gap: 12px;
            margin-bottom: 24px;
            flex-wrap: wrap;
            padding: 16px;
            background: #f8f9fa;
            border-radius: 8px;
        }
        
        .rank-tab {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 14px;
            color: #666;
            background: white;
            border: 1px solid #e9ecef;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .rank-tab:hover {
            border-color: #667eea;
            color: #667eea;
        }
        
        .rank-tab.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        /* 榜单容器 */
        .ranks-container {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 24px;
            margin-bottom: 30px;
        }
        
        /* 榜单卡片 */
        .rank-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s;
            cursor: pointer;
        }
        
        .rank-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.15);
        }
        
        .rank-header {
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .rank-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .rank-update {  
            font-size: 12px;
            opacity: 0.9;
        }
        
        .rank-list {
            padding: 16px;
        }
        
        .rank-item {
            display: flex;
            align-items: center;
            padding: 8px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .rank-item:last-child {
            border-bottom: none;
        }
        
        .rank-number {
            width: 24px;
            font-size: 16px;
            font-weight: 600;
            color: #666;
            margin-right: 12px;
        }
        
        .rank-number.top3 {
            color: #ff4d4f;
        }
        
        .rank-song {
            flex: 1;
            min-width: 0;
        }
        
        .rank-song-name {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .rank-song-artist {
            font-size: 12px;
            color: #999;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .rank-play {
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            color: #667eea;
            background: #f0f2ff;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .rank-play:hover {
            background: #667eea;
            color: white;
        }
        
        /* 歌手榜容器 */
        .artist-rank-container {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }
        
        .artist-rank-header {
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
        }
        
        .artist-rank-title {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .artist-rank-tabs {
            display: flex;
            justify-content: center;
            gap: 12px;
            margin-top: 16px;
        }
        
        .artist-rank-tab {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
            background: rgba(255, 255, 255, 0.1);
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .artist-rank-tab:hover {
            color: white;
            background: rgba(255, 255, 255, 0.2);
        }
        
        .artist-rank-tab.active {
            color: #667eea;
            background: white;
        }
        
        .artist-rank-list {
            padding: 20px;
        }
        
        .artist-rank-item {
            display: flex;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .artist-rank-item:last-child {
            border-bottom: none;
        }
        
        .artist-rank-number {
            width: 32px;
            font-size: 18px;
            font-weight: 600;
            color: #666;
            margin-right: 16px;
        }
        
        .artist-rank-number.top3 {
            color: #ff4d4f;
        }
        
        .artist-rank-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            overflow: hidden;
            margin-right: 16px;
        }
        
        .artist-rank-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-rank-info {
            flex: 1;
        }
        
        .artist-rank-name {
            font-size: 16px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
        }
        
        .artist-rank-desc {
            font-size: 12px;
            color: #999;
        }
        
        /* 排行榜详情 */
        .rank-detail-container {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }
        
        .rank-detail-header {
            padding: 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
        }
        
        .rank-detail-title {
            font-size: 28px;
            font-weight: 600;
            margin-bottom: 12px;
        }
        
        .rank-detail-desc {
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 20px;
        }
        
        .rank-detail-actions {
            display: flex;
            justify-content: center;
            gap: 16px;
        }
        
        .rank-detail-action {
            padding: 12px 28px;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .rank-detail-action.primary {
            background: white;
            color: #667eea;
        }
        
        .rank-detail-action.primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }
        
        .rank-detail-action.secondary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
        }
        
        .rank-detail-action.secondary:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-2px);
        }
        
        .rank-detail-list {
            padding: 20px;
        }
        
        .rank-detail-item {
            display: flex;
            align-items: center;
            padding: 16px 0;
            border-bottom: 1px solid #f0f0f0;
            transition: all 0.3s;
        }
        
        .rank-detail-item:hover {
            background: #f8f9fa;
        }
        
        .rank-detail-number {
            width: 32px;
            font-size: 18px;
            font-weight: 600;
            color: #666;
            margin-right: 16px;
        }
        
        .rank-detail-number.top3 {
            color: #ff4d4f;
        }
        
        .rank-detail-song {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .rank-detail-cover {
            width: 56px;
            height: 56px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .rank-detail-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .rank-detail-song-info {
            flex: 1;
            min-width: 0;
        }
        
        .rank-detail-song-name {
            font-size: 16px;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .rank-detail-song-artist {
            font-size: 14px;
            color: #999;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .rank-detail-duration {
            font-size: 14px;
            color: #999;
            margin-right: 16px;
        }
        
        .rank-detail-play {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .rank-detail-play:hover {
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
            border-top: 4px solid #667eea;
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
        
        /* 榜单页面布局 */
        .toplist-layout {
            display: flex;
            gap: 24px;
            margin-top: 24px;
        }
        
        /* 左侧榜单列表 */
        .toplist-sidebar {
            width: 280px;
            background: #f8f9fa;
            border-radius: 8px;
            padding: 20px;
            max-height: calc(100vh - 200px);
            overflow-y: auto;
        }
        
        .toplist-sidebar-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 2px solid #e9ecef;
        }
        
        .toplist-list {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .toplist-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            border-radius: 6px;
            cursor: pointer;
            transition: all 0.3s;
            background: white;
            border: 1px solid #e9ecef;
        }
        
        .toplist-item:hover {
            border-color: #667eea;
            transform: translateX(4px);
        }
        
        .toplist-item.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        .toplist-item-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .toplist-item-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .toplist-item-info {
            flex: 1;
            min-width: 0;
        }
        
        .toplist-item-name {
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .toplist-item-update {
            font-size: 12px;
            opacity: 0.8;
        }
        
        /* 右侧榜单详情 */
        .toplist-content {
            flex: 1;
        }
        
        .toplist-detail {
            background: white;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .toplist-header {
            display: flex;
            gap: 20px;
            margin-bottom: 24px;
            padding-bottom: 20px;
            border-bottom: 2px solid #f0f0f0;
        }
        
        .toplist-cover {
            width: 200px;
            height: 200px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .toplist-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .toplist-info {
            flex: 1;
        }
        
        .toplist-title {
            font-size: 24px;
            font-weight: 600;
            color: #333;
            margin-bottom: 12px;
        }
        
        .toplist-desc {
            font-size: 14px;
            color: #666;
            margin-bottom: 16px;
            line-height: 1.6;
        }
        
        .toplist-stats {
            display: flex;
            gap: 24px;
            margin-bottom: 16px;
        }
        
        .toplist-stat {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 14px;
            color: #666;
        }
        
        .toplist-actions {
            display: flex;
            gap: 12px;
        }
        
        .toplist-action {
            padding: 10px 24px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
        }
        
        .toplist-action.primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .toplist-action.primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .toplist-action.secondary {
            background: #f0f0f0;
            color: #333;
        }
        
        .toplist-action.secondary:hover {
            background: #e9ecef;
        }
        
        .toplist-songs {
            margin-top: 24px;
        }
        
        .toplist-songs-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid #f0f0f0;
            transition: all 0.3s;
        }
        
        .song-item:hover {
            background: #f8f9fa;
        }
        
        .song-item:last-child {
            border-bottom: none;
        }
        
        .song-number {
            width: 40px;
            font-size: 16px;
            font-weight: 600;
            color: #666;
            text-align: center;
        }
        
        .song-number.top3 {
            color: #ff4d4f;
        }
        
        .song-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            overflow: hidden;
            margin-right: 12px;
            flex-shrink: 0;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-info {
            flex: 1;
            min-width: 0;
        }
        
        .song-name {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        /* VIP和音质标识 */
        .badge {
            display: inline-block;
            padding: 2px 6px;
            border-radius: 3px;
            font-size: 11px;
            font-weight: 600;
            line-height: 1;
            flex-shrink: 0;
        }
        
        .badge.vip {
            background: linear-gradient(135deg, #ffd700 0%, #ff8c00 100%);
            color: white;
        }
        
        .badge.quality {
            background: #f0f0f0;
            color: #666;
        }
        
        .badge.quality.sq {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a5a 100%);
            color: white;
        }
        
        .badge.quality.hr {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .badge.quality.h {
            background: linear-gradient(135deg, #4ecdc4 0%, #44a08d 100%);
            color: white;
        }
        
        .song-artist {
            font-size: 12px;
            color: #999;
        }
        
        .song-duration {
            width: 60px;
            text-align: right;
            font-size: 12px;
            color: #999;
        }
        
        .song-actions {
            display: flex;
            gap: 8px;
            align-items: center;
        }
        
        .song-play {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 12px;
        }
        
        .song-play:hover {
            transform: scale(1.1);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .song-add {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: #f0f0f0;
            color: #666;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 18px;
            font-weight: 300;
        }
        
        .song-add:hover {
            background: #e9ecef;
            transform: scale(1.1);
        }
        
        /* 响应式设计 */
        @media (max-width: 1200px) {
            .ranks-container {
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            }
        }
        
        @media (max-width: 768px) {
            
            .main-content {
                margin-left: 200px;
            }
            
            .content-wrapper {
                padding: 20px 16px;
            }
            
            .page-title {
                font-size: 24px;
            }
            
            .top-nav {
                gap: 12px;
                padding: 12px;
            }
            
            .top-nav-item {
                padding: 8px 16px;
                font-size: 13px;
            }
            
            /* 侧边栏响应式 */
            .ranks-wrapper {
                flex-direction: column;
                gap: 16px;
            }
            
            .ranks-sidebar {
                width: 100%;
                position: static;
                max-height: none;
            }
            
            .rank-category-list {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
            }
            
            .rank-category-item {
                margin-bottom: 0;
            }
            
            .rank-category-link {
                padding: 8px 12px;
                font-size: 12px;
                white-space: nowrap;
            }
            
            .ranks-container {
                grid-template-columns: 1fr;
            }
            
            .rank-card {
                margin-bottom: 16px;
            }
            
            .rank-item {
                padding: 6px 0;
            }
            
            .artist-rank-item {
                padding: 10px 0;
            }
            
            .rank-detail-item {
                padding: 12px 0;
            }
        }
        
        @media (max-width: 480px) {
            
            .main-content {
                margin-left: 0;
            }
            

            
            .rank-detail-song {
                gap: 12px;
            }
            
            .rank-detail-cover {
                width: 48px;
                height: 48px;
            }
        }
    </style>
</head>
<body>
    <div class="container">

        <!-- 主内容区 -->
        <div class="main-content">
            <div class="content-area">
                <div class="page-header">
                    <h1 class="page-title">排行榜</h1>
                    <div class="toplist-toggle">
                        <button class="toggle-btn active" data-type="song" onclick="switchToplistType('song')">歌曲榜单</button>
                        <button class="toggle-btn" data-type="artist" onclick="switchToplistType('artist')">歌手榜单</button>
                        <button class="toggle-btn" data-type="radio" onclick="switchToplistType('radio')">电台排行榜</button>
                    </div>
                </div>
                
                <!-- 榜单页面布局 -->
                <div class="toplist-layout" id="toplistLayout">
                    <!-- 左侧榜单列表 -->
                    <div class="toplist-sidebar" id="toplistSidebar">
                        <h3 class="toplist-sidebar-title" id="sidebarTitle">榜单列表</h3>
                        <div class="toplist-list" id="toplistList">
                            <div class="loading">
                                <div class="loading-spinner"></div>
                                加载中...
                            </div>
                        </div>
                    </div>
                    
                    <!-- 右侧榜单详情 -->
                    <div class="toplist-content" id="toplistContent">
                        <div class="toplist-detail" id="toplistDetail">
                            <div class="empty-state">
                                <div class="empty-icon">📋</div>
                                <div class="empty-text">请选择左侧榜单查看详情</div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- 歌手榜单容器 -->
                <div class="artist-toplist-container" id="artistToplistContainer" style="display: none;">
                    <div class="artist-type-tabs">
                        <button class="artist-tab active" data-type="1" onclick="switchArtistType(1)">华语</button>
                        <button class="artist-tab" data-type="2" onclick="switchArtistType(2)">欧美</button>
                        <button class="artist-tab" data-type="3" onclick="switchArtistType(3)">韩国</button>
                        <button class="artist-tab" data-type="4" onclick="switchArtistType(4)">日本</button>
                    </div>
                    <div class="artist-list" id="artistList">
                        <div class="loading">
                            <div class="loading-spinner"></div>
                            加载中...
                        </div>
                    </div>
                </div>
                
                <!-- 电台排行榜容器 -->
                <div class="radio-toplist-container" id="radioToplistContainer" style="display: none;">
                    <div class="radio-type-tabs">
                        <button class="radio-tab active" data-type="program" onclick="switchRadioType('program')">节目榜</button>
                        <button class="radio-tab" data-type="hours" onclick="switchRadioType('hours')">24小时节目榜</button>
                        <button class="radio-tab" data-type="dj" onclick="switchRadioType('dj')">24小时主播榜</button>
                        <button class="radio-tab" data-type="newcomer" onclick="switchRadioType('newcomer')">主播新人榜</button>
                        <button class="radio-tab" data-type="popular" onclick="switchRadioType('popular')">最热主播榜</button>
                        <button class="radio-tab" data-type="hot" onclick="switchRadioType('hot')">热门电台榜</button>
                        <button class="radio-tab" data-type="new" onclick="switchRadioType('new')">新晋电台榜</button>
                    </div>
                    <div class="radio-list" id="radioList">
                        <div class="loading">
                            <div class="loading-spinner"></div>
                            加载中...
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script type="text/javascript">
        // 全局变量
        let allRanksData = [];
        let currentRankId = null;
        let currentToplistType = 'song';
        let currentArtistType = 1;
        let currentRadioType = 'program';
        
        // 页面加载完成后初始化
        window.addEventListener('load', function() {
            loadAllRanks();
        });
        
        // 切换榜单类型
        function switchToplistType(type) {
            currentToplistType = type;
            
            // 更新按钮状态
            document.querySelectorAll('.toggle-btn').forEach(btn => {
                btn.classList.remove('active');
                if (btn.dataset.type === type) {
                    btn.classList.add('active');
                }
            });
            
            // 切换显示内容
            const toplistLayout = document.getElementById('toplistLayout');
            const artistToplistContainer = document.getElementById('artistToplistContainer');
            const radioToplistContainer = document.getElementById('radioToplistContainer');
            
            if (type === 'song') {
                toplistLayout.style.display = 'flex';
                artistToplistContainer.style.display = 'none';
                radioToplistContainer.style.display = 'none';
            } else if (type === 'artist') {
                toplistLayout.style.display = 'none';
                artistToplistContainer.style.display = 'block';
                radioToplistContainer.style.display = 'none';
                loadArtistToplist(currentArtistType);
            } else if (type === 'radio') {
                toplistLayout.style.display = 'none';
                artistToplistContainer.style.display = 'none';
                radioToplistContainer.style.display = 'block';
                loadRadioToplist(currentRadioType);
            }
        }
        
        // 切换歌手地区类型
        function switchArtistType(type) {
            currentArtistType = type;
            
            // 更新按钮状态
            document.querySelectorAll('.artist-tab').forEach(tab => {
                tab.classList.remove('active');
                if (parseInt(tab.dataset.type) === type) {
                    tab.classList.add('active');
                }
            });
            
            // 加载对应地区的歌手榜单
            loadArtistToplist(type);
        }
        
        // 加载歌手榜单
        async function loadArtistToplist(type) {
            try {
                const url = 'http://localhost:3000/toplist/artist?type=' + type;
                console.log('请求歌手榜单URL:', url);
                
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const data = await response.json();
                console.log('歌手榜单API响应:', data);
                
                if (data.code === 200 && data.list && data.list.artists && Array.isArray(data.list.artists)) {
                    const artists = data.list.artists;
                    console.log('歌手榜单数据:', artists);
                    console.log('歌手数量:', artists.length);
                    
                    renderArtistList(artists);
                } else {
                    console.error('获取歌手榜单失败:', data);
                    document.getElementById('artistList').innerHTML = '<div class="empty-state">获取歌手榜单失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('获取歌手榜单失败:', error);
                document.getElementById('artistList').innerHTML = '<div class="empty-state">获取歌手榜单失败，请稍后重试</div>';
            }
        }
        
        // 渲染歌手榜单
        function renderArtistList(artists) {
            const container = document.getElementById('artistList');
            
            // 分离前三名和其他歌手
            const top3Artists = artists.slice(0, 3);
            const otherArtists = artists.slice(3);
            
            // 渲染前三名（高低错落布局）
            const top3Elements = top3Artists.map(function(artist, index) {
                const rank = index + 1;
                let rankClass = 'rank-other';
                if (rank === 1) {
                    rankClass = 'rank-1';
                } else if (rank === 2) {
                    rankClass = 'rank-2';
                } else if (rank === 3) {
                    rankClass = 'rank-3';
                }
                
                const coverUrl = artist.picUrl || artist.img1v1Url || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20portrait%2C%20high%20quality&image_size=square';
                const score = artist.score || 0;
                
                return `
                    <div class="artist-top3-item ` + rankClass + `" onclick="openArtistDetail(` + artist.id + `)">
                        <div class="artist-top3-cover">
                            <img src="` + coverUrl + `" alt="` + artist.name + `">
                            <div class="artist-top3-rank ` + rankClass + `">` + rank + `</div>
                        </div>
                        <div class="artist-top3-name">` + artist.name + `</div>
                        <div class="artist-top3-score">热度: ` + score + `</div>
                    </div>
                `;
            }).join('');
            
            // 渲染其他歌手（网格布局）
            const otherElements = otherArtists.map(function(artist, index) {
                const rank = index + 4;
                
                const coverUrl = artist.picUrl || artist.img1v1Url || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20portrait%2C%20high%20quality&image_size=square';
                const score = artist.score || 0;
                
                return `
                    <div class="artist-item" onclick="openArtistDetail(` + artist.id + `)">
                        <div class="artist-rank rank-other">` + rank + `</div>
                        <div class="artist-cover">
                            <img src="` + coverUrl + `" alt="` + artist.name + `">
                        </div>
                        <div class="artist-name">` + artist.name + `</div>
                        <div class="artist-score">热度: ` + score + `</div>
                    </div>
                `;
            }).join('');
            
            // 组合HTML
            let html = '';
            if (top3Artists.length > 0) {
                html = html + '<div class="artist-top3">' + top3Elements + '</div>';
            }
            if (otherArtists.length > 0) {
                html = html + '<div class="artist-other-list">' + otherElements + '</div>';
            }
            
            container.innerHTML = html;
        }
        
        // 打开歌手详情
        function openArtistDetail(artistId) {
            console.log('打开歌手详情:', artistId);
            window.location.href = 'artist-detail.jsp?id=' + artistId;
        }
        
        // 切换电台榜单类型
        function switchRadioType(type) {
            currentRadioType = type;
            
            // 更新按钮状态
            document.querySelectorAll('.radio-tab').forEach(tab => {
                tab.classList.remove('active');
                if (tab.dataset.type === type) {
                    tab.classList.add('active');
                }
            });
            
            // 加载对应类型的电台榜单
            loadRadioToplist(type);
        }
        
        // 加载电台榜单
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
                        console.log('所有顶级字段:', Object.keys(data));
                        
                        let items = [];
                        
                        // 根据不同类型提取数据
                        if (type === 'program') {
                            // 节目榜数据在toplist字段中
                            items = data.toplist || [];
                            console.log('节目榜数据:', items);
                        } else if (type === 'hot' || type === 'new') {
                            // 热门电台榜、新晋电台榜
                            // 数据可能在toplist、data.toplist或其他字段中
                            console.log('处理电台榜，type=' + type);
                            console.log('data.toplist存在吗?', !!data.toplist, '是数组吗?', Array.isArray(data.toplist));
                            console.log('data.data存在吗?', !!data.data);
                            console.log('data.data.toplist存在吗?', !!(data.data && data.data.toplist), '是数组吗?', Array.isArray(data.data?.toplist));
                            console.log('data.data是数组吗?', Array.isArray(data.data));
                            
                            if (data.toplist && Array.isArray(data.toplist)) {
                                items = data.toplist;
                                console.log('使用 data.toplist');
                            } else if (data.data && data.data.toplist && Array.isArray(data.data.toplist)) {
                                items = data.data.toplist;
                                console.log('使用 data.data.toplist');
                            } else if (data.data && Array.isArray(data.data)) {
                                items = data.data;
                                console.log('使用 data.data');
                            } else if (Array.isArray(data)) {
                                items = data;
                                console.log('使用 data 本身');
                            } else {
                                items = [];
                                console.log('没有找到有效的数组数据');
                            }
                            console.log('电台榜数据 (type=' + type + '):', items);
                            console.log('电台数量:', items.length);
                            if (items.length > 0) {
                                console.log('第一个项目数据:', JSON.stringify(items[0], null, 2));
                                console.log('第一个项目的所有字段:', Object.keys(items[0]));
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
                        
                        console.log('最终提取的电台榜单数据:', items);
                        console.log('电台数量:', items.length);
                    
                    // 如果items是空数组，尝试打印所有可能的字段
                    if (items.length === 0) {
                        console.log('所有字段:', Object.keys(data));
                        console.log('数据类型:', typeof data);
                        console.log('是否为数组:', Array.isArray(data));
                    }
                    
                    renderRadioList(items, type);
                } else {
                    console.error('获取电台榜单失败:', data);
                    document.getElementById('radioList').innerHTML = '<div class="empty-state">获取电台榜单失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('获取电台榜单失败:', error);
                document.getElementById('radioList').innerHTML = '<div class="empty-state">获取电台榜单失败，请稍后重试</div>';
            }
        }
        
        // 渲染电台榜单
        function renderRadioList(items, type) {
            const container = document.getElementById('radioList');
            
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
                        
                        console.log('提取的节目统计数据 (前' + rank + '名) - 播放量:', playCount, '点赞数:', likeCount, '评论数:', commentCount);
                        
                        itemId = program.id || item.id;
                        itemType = 'program';
                    } else if (type === 'hot' || type === 'new') {
                        console.log('处理电台榜项目:', JSON.stringify(item, null, 2));
                        console.log('item的所有字段:', Object.keys(item));
                        
                        coverUrl = item.picUrl || item.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20station%20cover%2C%20high%20quality&image_size=square';
                        name = item.name || '未知电台';
                        djName = item.creatorName || item.dj?.nickname || '未知主播';
                        
                        // 尝试从多个字段提取统计数据
                        playCount = item.playCount || item.playedNum || item.listenerCount || item.subCount || 0;
                        likeCount = item.subCount || item.likeCount || item.likedCount || 0;
                        commentCount = item.programCount || item.commentCount || 0;
                        
                        console.log('提取的统计数据 - 播放量:', playCount, '点赞数:', likeCount, '评论数:', commentCount);
                        
                        // 尝试从多个字段提取电台ID
                        itemId = item.id || item.rid || item.radioId || item.radio?.id || '';
                        console.log('提取的电台ID:', itemId, '来源:', itemId === item.id ? 'id' : itemId === item.rid ? 'rid' : itemId === item.radioId ? 'radioId' : 'radio.id');
                        
                        itemType = 'radio';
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
                    
                    console.log('提取的节目统计数据 (第' + rank + '名) - 播放量:', playCount, '点赞数:', likeCount, '评论数:', commentCount);
                    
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
                    
                    console.log('提取的统计数据 (第' + rank + '名) - 播放量:', playCount, '点赞数:', likeCount, '评论数:', commentCount);
                    
                    // 尝试从多个字段提取电台ID
                    itemId = item.id || item.rid || item.radioId || item.radio?.id || '';
                    console.log('提取的电台ID:', itemId, '来源:', itemId === item.id ? 'id' : itemId === item.rid ? 'rid' : itemId === item.radioId ? 'radioId' : 'radio.id');
                    
                    itemType = 'radio';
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
        
        // 打开电台详情
        function openRadioDetail(id, type) {
            console.log('========== 打开详情 ==========');
            console.log('ID:', id);
            console.log('ID类型:', typeof id);
            console.log('ID值:', id);
            console.log('类型:', type);
            
            if (!id || id === '' || id === 0 || id === '0' || id === 'undefined' || id === undefined) {
                console.error('无效的ID:', id);
                alert('ID无效');
                return;
            }
            
            console.log('准备跳转到详情页...');
            if (type === 'program') {
                // 节目详情
                console.log('跳转到节目详情页，ID:', id);
                window.location.href = 'program-detail.jsp?id=' + id;
            } else {
                // 电台详情
                console.log('跳转到电台详情页，ID:', id);
                window.location.href = 'radio-detail.jsp?id=' + id;
            }
            console.log('========== 跳转完成 ==========');
        }
        
        // 加载所有榜单
        async function loadAllRanks() {
            try {
                const url = 'http://localhost:3000/toplist';
                console.log('请求所有榜单URL:', url);
                
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const data = await response.json();
                console.log('所有榜单API响应:', data);
                console.log('API响应完整数据:', JSON.stringify(data, null, 2));
                
                if (data.code === 200 && data.list && Array.isArray(data.list)) {
                    allRanksData = data.list;
                    console.log('所有榜单数据:', allRanksData);
                    console.log('榜单数量:', allRanksData.length);
                    
                    // 打印第一个榜单的完整数据结构
                    if (allRanksData.length > 0) {
                        console.log('第一个榜单完整数据:', JSON.stringify(allRanksData[0], null, 2));
                        console.log('第一个榜单的所有字段:', Object.keys(allRanksData[0]));
                        console.log('第一个榜单的id:', allRanksData[0].id);
                        console.log('第一个榜单的name:', allRanksData[0].name);
                    }
                    
                    // 渲染榜单列表
                    renderToplistList();
                    
                    // 默认选中第一个榜单
                    if (allRanksData.length > 0) {
                        const firstRankId = allRanksData[0].id;
                        console.log('准备加载的榜单ID:', firstRankId);
                        loadRankDetail(firstRankId);
                    }
                } else {
                    console.error('获取所有榜单失败:', data);
                    document.getElementById('toplistList').innerHTML = '<div class="empty-state">获取榜单失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('获取所有榜单失败:', error);
                document.getElementById('toplistList').innerHTML = '<div class="empty-state">获取榜单失败，请稍后重试</div>';
            }
        }
        
        // 渲染榜单列表
        function renderToplistList() {
            const container = document.getElementById('toplistList');
            
            const listElements = allRanksData.map(function(rank, index) {
                // 打印每个榜单的详细信息
                console.log('榜单[' + index + '] - name:', rank.name, ', id:', rank.id, ', 所有字段:', Object.keys(rank));
                
                // 获取封面图片
                const coverUrl = rank.coverImgUrl || rank.cover || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square';
                
                // 处理更新频率
                let updateText = '每日更新';
                if (rank.updateFrequency && typeof rank.updateFrequency === 'string' && rank.updateFrequency.trim() !== '') {
                    updateText = rank.updateFrequency;
                }
                
                // 计算active类名
                const activeClass = index === 0 ? 'active' : '';
                
                // 检查id是否存在
                if (!rank.id) {
                    console.warn('榜单[' + index + '] ' + rank.name + ' 没有id字段！');
                }
                
                return `
                    <div class="toplist-item ` + activeClass + `" data-id="` + (rank.id || '') + `" onclick="loadRankDetail(` + (rank.id || '') + `)">
                        <div class="toplist-item-cover">
                            <img src="` + coverUrl + `" alt="` + rank.name + `">
                        </div>
                        <div class="toplist-item-info">
                            <div class="toplist-item-name">` + rank.name + `</div>
                            <div class="toplist-item-update">` + updateText + `</div>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = listElements;
        }
        
        // 加载榜单详情
        async function loadRankDetail(rankId) {
            try {
                console.log('loadRankDetail接收到的rankId:', rankId);
                console.log('rankId类型:', typeof rankId);
                
                // 检查rankId是否有效
                if (!rankId || rankId === undefined || rankId === null || isNaN(rankId)) {
                    console.error('无效的rankId:', rankId);
                    document.getElementById('toplistDetail').innerHTML = '<div class="empty-state">无效的榜单ID</div>';
                    return;
                }
                
                // 更新选中状态
                document.querySelectorAll('.toplist-item').forEach(item => {
                    item.classList.remove('active');
                    if (parseInt(item.dataset.id) === rankId) {
                        item.classList.add('active');
                    }
                });
                
                currentRankId = rankId;
                
                // ✅ 正确做法：使用歌单详情接口获取排行榜内的歌曲
                // 排行榜本质上是一个"官方歌单"，所以应该使用 /playlist/detail 接口
                const url = 'http://localhost:3000/playlist/detail?id=' + rankId;
                console.log('请求榜单详情URL:', url);
                
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                
                const data = await response.json();
                console.log('榜单详情API响应:', data);
                console.log('榜单详情完整数据:', JSON.stringify(data, null, 2));
                
                const container = document.getElementById('toplistDetail');
                
                if (data.code === 200 && data.playlist) {
                    const playlist = data.playlist;
                    const tracks = playlist.tracks || [];
                    
                    console.log('榜单名称:', playlist.name);
                    console.log('歌曲数量:', tracks.length);
                    
                    if (tracks.length === 0) {
                        container.innerHTML = '<div class="empty-state">该榜单暂无歌曲</div>';
                        return;
                    }
                    
                    // 保存当前榜单的歌曲列表，用于播放全部和添加全部功能
                    currentPlaylistTracks = tracks;
                    
                    // 渲染榜单详情
                    renderRankDetail(playlist, tracks);
                } else {
                    console.error('获取榜单详情失败:', data);
                    container.innerHTML = '<div class="empty-state">获取榜单详情失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('获取榜单详情失败:', error);
                document.getElementById('toplistDetail').innerHTML = '<div class="empty-state">获取榜单详情失败，请稍后重试</div>';
            }
        }
        
        // 渲染榜单详情
        function renderRankDetail(playlist, tracks) {
            const container = document.getElementById('toplistDetail');
            
            // 获取封面图
            const coverUrl = playlist.coverImgUrl || playlist.cover || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square';
            
            // 渲染歌曲列表
            const songElements = tracks.map(function(track, index) {
                const duration = formatDuration(track.dt || track.duration);
                const topClass = index < 3 ? 'top3' : '';
                const songCoverUrl = track.al && track.al.picUrl ? track.al.picUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                const artistName = track.ar && track.ar.length > 0 ? track.ar.map(ar => ar.name).join(' / ') : '未知歌手';
                const safeSongName = track.name.replace(/'/g, "\\'");
                
                // VIP标识
                const vipBadge = track.fee === 1 || track.fee === 4 ? '<span class="badge vip">VIP</span>' : '';
                
                // 音质标识
                let qualityBadge = '';
                if (track.sq) {
                    qualityBadge = '<span class="badge quality sq">SQ</span>';
                } else if (track.hr) {
                    qualityBadge = '<span class="badge quality hr">Hi-Res</span>';
                } else if (track.h) {
                    qualityBadge = '<span class="badge quality h">HQ</span>';
                }
                
                return `
                    <div class="song-item" onclick="openSongDetail(` + track.id + `)">
                        <div class="song-number ` + topClass + `">` + (index + 1) + `</div>
                        <div class="song-cover">
                            <img src="` + songCoverUrl + `" alt="` + track.name + `">
                        </div>
                        <div class="song-info">
                            <div class="song-name">
                                ` + track.name + `
                                ` + vipBadge + qualityBadge + `
                            </div>
                            <div class="song-artist">` + artistName + `</div>
                        </div>
                        <div class="song-duration">` + duration + `</div>
                        <div class="song-actions">
                            <div class="song-play" onclick="event.stopPropagation(); playSong(` + track.id + `, '` + safeSongName + `')">▶</div>
                            <div class="song-add" onclick="event.stopPropagation(); addToPlayList(` + track.id + `, '` + safeSongName + `)">+</div>
                        </div>
                    </div>
                `;
            }).join('');
            
            container.innerHTML = `
                <div class="toplist-header">
                    <div class="toplist-cover">
                        <img src="` + coverUrl + `" alt="` + playlist.name + `">
                    </div>
                    <div class="toplist-info">
                        <h2 class="toplist-title">` + playlist.name + `</h2>
                        <div class="toplist-desc">` + (playlist.description || '暂无描述') + `</div>
                        <div class="toplist-stats">
                            <div class="toplist-stat">🎵 ` + tracks.length + ` 首歌曲</div>
                            <div class="toplist-stat">❤️ ` + (playlist.subscribedCount || 0) + ` 人收藏</div>
                            <div class="toplist-stat">💬 ` + (playlist.commentCount || 0) + ` 条评论</div>
                        </div>
                        <div class="toplist-actions">
                            <div class="toplist-action primary" onclick="playAllSongs()">播放全部</div>
                            <div class="toplist-action secondary" onclick="addAllToPlayList()">添加到播放列表</div>
                        </div>
                    </div>
                </div>
                <div class="toplist-songs">
                    <h3 class="toplist-songs-title">歌曲列表</h3>
                    <div class="song-list">
                        ` + songElements + `
                    </div>
                </div>
            `;
        }
        
        // 播放列表
        let currentPlaylistTracks = [];
        
        // 播放歌曲
        function playSong(songId, songName) {
            console.log('播放歌曲:', songId, songName);
            
            // 从当前榜单中找到对应的歌曲
            const song = currentPlaylistTracks.find(track => track.id === songId);
            if (song) {
                // 调用common.jsp中的播放函数
                if (typeof playSongInPlayer === 'function') {
                    playSongInPlayer(song);
                } else {
                    console.error('playSongInPlayer函数未找到，请确保common.jsp已正确引入');
                }
            } else {
                console.error('未找到歌曲:', songId);
            }
        }
        
        // 添加到播放列表
        function addToPlayList(songId, songName) {
            console.log('添加到播放列表:', songId, songName);
            
            // 从当前榜单中找到对应的歌曲
            const song = currentPlaylistTracks.find(track => track.id === songId);
            if (song) {
                // 调用common.jsp中的添加函数
                if (typeof addToPlaylist === 'function') {
                    addToPlaylist(song);
                } else {
                    console.error('addToPlaylist函数未找到，请确保common.jsp已正确引入');
                }
            } else {
                console.error('未找到歌曲:', songId);
            }
        }
        
        // 播放全部歌曲
        function playAllSongs() {
            console.log('播放全部歌曲');
            if (currentPlaylistTracks.length === 0) {
                alert('当前没有歌曲可播放');
                return;
            }
            
            // 调用common.jsp中的设置播放列表函数
            if (typeof setPlaylist === 'function') {
                setPlaylist(currentPlaylistTracks, 0);
                // 播放第一首歌曲
                const firstSong = currentPlaylistTracks[0];
                if (typeof playSongInPlayer === 'function') {
                    playSongInPlayer(firstSong);
                }
            } else {
                console.error('setPlaylist函数未找到，请确保common.jsp已正确引入');
            }
        }
        
        // 添加全部歌曲到播放列表
        function addAllToPlayList() {
            console.log('添加全部歌曲到播放列表');
            if (currentPlaylistTracks.length === 0) {
                alert('当前没有歌曲可添加');
                return;
            }
            
            // 调用common.jsp中的批量添加函数
            if (typeof addMultipleToPlaylist === 'function') {
                addMultipleToPlaylist(currentPlaylistTracks);
                alert(`已添加 ${currentPlaylistTracks.length} 首歌曲到播放列表`);
            } else {
                console.error('addMultipleToPlaylist函数未找到，请确保common.jsp已正确引入');
            }
        }
        
        // 打开歌曲详情
        function openSongDetail(songId) {
            console.log('打开歌曲详情:', songId);
            // 跳转到歌曲详情页面
            window.location.href = 'song-detail.jsp?id=' + songId;
        }
        
        // 格式化时长
        function formatDuration(ms) {
            if (!ms) return '0:00';
            const totalSeconds = Math.floor(ms / 1000);
            const minutes = Math.floor(totalSeconds / 60);
            const seconds = totalSeconds % 60;
            return `${minutes}:${seconds.toString().padStart(2, '0')}`;
        }
    </script>
            </div>
        </div>
</body>
</html>