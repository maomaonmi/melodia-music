<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MV - Vibe Music</title>
    
    <%@ include file="common.jsp" %>
    
    <style>
        .mv-page {
            background: linear-gradient(135deg, #000000 0%, #ffffff 100%);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            animation: fadeIn 0.5s ease;
        }

        .mv-rank-section {
            margin-bottom: 32px;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
            border-radius: 12px;
            padding: 20px;
            border: 1px solid rgba(102, 126, 234, 0.2);
        }

        .mv-rank-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }

        .mv-rank-title {
            font-size: 20px;
            font-weight: 600;
            color: #fff;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .mv-rank-title::before {
            content: '🏆';
            font-size: 24px;
        }

        .mv-rank-tabs {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .mv-rank-tab {
            padding: 6px 16px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            background: rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            font-size: 13px;
            color: rgba(255, 255, 255, 0.8);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .mv-rank-tab:hover {
            background: rgba(255, 255, 255, 0.2);
            color: #fff;
        }

        .mv-rank-tab.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-color: transparent;
            color: #fff;
            font-weight: 600;
        }

        .mv-rank-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }

        .mv-rank-item {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .mv-rank-item:hover {
            transform: translateY(-4px);
            background: rgba(255, 255, 255, 0.1);
            border-color: rgba(102, 126, 234, 0.5);
            box-shadow: 0 8px 20px rgba(102, 126, 234, 0.3);
        }

        .mv-rank-number {
            position: absolute;
            top: 8px;
            left: 8px;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            font-weight: 700;
            color: #fff;
            z-index: 2;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.5);
        }

        .mv-rank-item:nth-child(1) .mv-rank-number {
            background: linear-gradient(135deg, #ffd700 0%, #ffed4e 100%);
        }

        .mv-rank-item:nth-child(2) .mv-rank-number {
            background: linear-gradient(135deg, #c0c0c0 0%, #e8e8e8 100%);
        }

        .mv-rank-item:nth-child(3) .mv-rank-number {
            background: linear-gradient(135deg, #cd7f32 0%, #daa06d 100%);
        }

        .mv-rank-item:nth-child(n+4) .mv-rank-number {
            background: rgba(0, 0, 0, 0.6);
            font-size: 12px;
        }

        .mv-rank-cover {
            width: 100%;
            height: 0;
            padding-bottom: 56.25%;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }

        .mv-rank-cover img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .mv-rank-item:hover .mv-rank-cover img {
            transform: scale(1.1);
        }

        .mv-rank-info {
            padding: 12px;
        }

        .mv-rank-title {
            font-size: 14px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 4px;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .mv-rank-artist {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.7);
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .mv-rank-play-count {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 11px;
            color: rgba(255, 255, 255, 0.6);
        }

        .mv-rank-play-count span {
            display: flex;
            align-items: center;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .mv-header {
            margin-bottom: 24px;
        }
        
        .mv-header h2 {
            font-size: 24px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 16px;
            text-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
        }
        
        .mv-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 20px;
            border-bottom: 1px solid #f0f0f0;
            padding-bottom: 12px;
        }
        
        .mv-tab {
            padding: 10px 20px;
            border: none;
            background: none;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s ease;
            border-radius: 4px;
            position: relative;
        }
        
        .mv-tab:hover {
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .mv-tab.active {
            color: #1890ff;
            background-color: #e6f7ff;
            font-weight: 500;
        }
        
        .mv-tab.active::after {
            content: '';
            position: absolute;
            bottom: -13px;
            left: 0;
            right: 0;
            height: 2px;
            background-color: #1890ff;
        }
        
        .filter-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
            padding: 16px;
            background: rgba(255, 255, 255, 0.95);
            border-radius: 12px;
            backdrop-filter: blur(10px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
        }
        
        .filter-group {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .filter-label {
            font-size: 14px;
            color: #666;
            font-weight: 500;
        }
        
        .filter-select {
            padding: 6px 12px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            font-size: 14px;
            color: #333;
            background-color: #fff;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .filter-select:hover {
            border-color: #1890ff;
        }
        
        .filter-select:focus {
            outline: none;
            border-color: #1890ff;
            box-shadow: 0 0 0 2px rgba(24, 144, 255, 0.2);
        }
        
        .mv-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        
        .mv-card {
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
            cursor: pointer;
            position: relative;
        }
        
        .mv-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
        }
        
        .mv-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            border-radius: 8px;
            padding: 2px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            -webkit-mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
            -webkit-mask-composite: xor;
            mask-composite: exclude;
            opacity: 0;
            transition: opacity 0.3s ease;
            pointer-events: none;
        }
        
        .mv-card:hover::before {
            opacity: 1;
        }
        
        .mv-cover {
            width: 100%;
            height: 0;
            padding-bottom: 56.25%;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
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
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background: rgba(24, 144, 255, 0.9);
            color: white;
            border: none;
            font-size: 24px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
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
            font-size: 12px;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .mv-info {
            padding: 12px;
        }
        
        .mv-title {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .mv-artist {
            font-size: 12px;
            color: #999;
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .mv-meta {
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 11px;
            color: #999;
        }
        
        .mv-tags {
            display: flex;
            gap: 4px;
        }
        
        .mv-tag {
            padding: 2px 6px;
            background-color: #f0f9ff;
            color: #1890ff;
            border-radius: 2px;
            font-size: 10px;
        }
        
        .loading {
            text-align: center;
            padding: 48px 0;
            color: #999;
            font-size: 14px;
        }
        
        .no-results {
            text-align: center;
            padding: 48px 0;
            color: #999;
        }
        
        .no-results h3 {
            font-size: 16px;
            margin-bottom: 8px;
            color: #666;
        }
        
        .no-results p {
            font-size: 14px;
        }
        
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 32px;
        }
        
        .pagination-btn {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            background: white;
            color: #666;
            border-radius: 4px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 14px;
        }
        
        .pagination-btn:hover:not(:disabled) {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination-btn.active {
            background-color: #1890ff;
            color: white;
            border-color: #1890ff;
        }
        
        .pagination-info {
            font-size: 14px;
            color: #666;
            margin: 0 16px;
        }
        
        @media (max-width: 768px) {
            .mv-page {
                padding: 16px;
            }
            
            .mv-header h2 {
                font-size: 20px;
            }
            
            .mv-tabs {
                overflow-x: auto;
                white-space: nowrap;
                padding-bottom: 8px;
            }
            
            .mv-tab {
                padding: 8px 16px;
                font-size: 13px;
            }
            
            .filter-bar {
                flex-direction: column;
                gap: 12px;
            }
            
            .filter-group {
                width: 100%;
            }
            
            .filter-select {
                flex: 1;
            }
            
            .mv-grid {
                grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
                gap: 12px;
            }
            
            .pagination {
                flex-wrap: wrap;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <main class="main-content">
            <div class="content-area">
                <div class="mv-page">
                    <div class="mv-header">
                        <h2>MV精选</h2>
                    </div>

                    <div class="mv-rank-section">
                        <div class="mv-rank-header">
                            <h3 class="mv-rank-title">MV排行榜</h3>
                            <div class="mv-rank-tabs">
                                <div class="mv-rank-tab active" data-area="">全部</div>
                                <div class="mv-rank-tab" data-area="内地">内地</div>
                                <div class="mv-rank-tab" data-area="港台">港台</div>
                                <div class="mv-rank-tab" data-area="欧美">欧美</div>
                                <div class="mv-rank-tab" data-area="日本">日本</div>
                                <div class="mv-rank-tab" data-area="韩国">韩国</div>
                            </div>
                        </div>
                        <div class="mv-rank-grid" id="mv-rank-grid">
                            <div class="loading">加载中...</div>
                        </div>
                    </div>

                    <div class="mv-tabs">
                        <button class="mv-tab active" data-tab="all">全部MV</button>
                        <button class="mv-tab" data-tab="first">最新MV</button>
                        <button class="mv-tab" data-tab="exclusive">网易出品</button>
                        <button class="mv-tab" data-tab="personalized">推荐MV</button>
                    </div>
                    
                    <div class="filter-bar" id="filter-bar">
                        <div class="filter-group">
                            <span class="filter-label">地区:</span>
                            <select class="filter-select" id="area-select">
                                <option value="全部">全部</option>
                                <option value="内地">内地</option>
                                <option value="港台">港台</option>
                                <option value="欧美">欧美</option>
                                <option value="日本">日本</option>
                                <option value="韩国">韩国</option>
                            </select>
                        </div>
                        
                        <div class="filter-group" id="type-group">
                            <span class="filter-label">类型:</span>
                            <select class="filter-select" id="type-select">
                                <option value="全部">全部</option>
                                <option value="官方版">官方版</option>
                                <option value="原生">原生</option>
                                <option value="现场版">现场版</option>
                                <option value="网易出品">网易出品</option>
                            </select>
                        </div>
                        
                        <div class="filter-group" id="order-group">
                            <span class="filter-label">排序:</span>
                            <select class="filter-select" id="order-select">
                                <option value="上升最快">上升最快</option>
                                <option value="最热">最热</option>
                                <option value="最新">最新</option>
                            </select>
                        </div>
                        
                        <div class="filter-group">
                            <span class="filter-label">数量:</span>
                            <select class="filter-select" id="limit-select">
                                <option value="20">20</option>
                                <option value="30" selected>30</option>
                                <option value="50">50</option>
                            </select>
                        </div>
                    </div>
                    
                    <div class="mv-grid" id="mv-grid">
                        <div class="loading">加载中...</div>
                    </div>
                    
                    <div class="pagination" id="pagination">
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
    //]]>
    </script>
    
    <script src="static/js/mv.js"></script>
</body>
</html>
