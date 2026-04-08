<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>播客 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .podcast-page {
            padding: 20px;
        }
        
        .podcast-header {
            margin-bottom: 24px;
        }
        
        .podcast-header h1 {
            font-size: 28px;
            color: #333;
            margin-bottom: 8px;
        }
        
        .podcast-header p {
            color: #666;
            font-size: 14px;
        }
        
        .podcast-search {
            background: white;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .podcast-search-input {
            flex: 1;
            padding: 10px 16px;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            font-size: 14px;
            outline: none;
            transition: all 0.2s ease;
        }
        
        .podcast-search-input:focus {
            border-color: #ec4141;
            box-shadow: 0 0 0 2px rgba(236, 65, 65, 0.1);
        }
        
        .podcast-search-btn {
            padding: 10px 24px;
            background: #ec4141;
            color: white;
            border: none;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: background 0.2s ease;
        }
        
        .podcast-search-btn:hover {
            background: #d63636;
        }
        
        .podcast-tabs {
            display: flex;
            gap: 4px;
            margin-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .podcast-tab {
            padding: 12px 24px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            border-bottom: 2px solid transparent;
            transition: all 0.2s ease;
            background: none;
            border-top: none;
            border-left: none;
            border-right: none;
        }
        
        .podcast-tab:hover {
            color: #333;
        }
        
        .podcast-tab.active {
            color: #ec4141;
            border-bottom-color: #ec4141;
            font-weight: 500;
        }
        
        .podcast-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .podcast-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            transition: all 0.3s ease;
            cursor: pointer;
            text-decoration: none;
        }
        
        .podcast-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
        }
        
        .podcast-cover {
            width: 100%;
            aspect-ratio: 1;
            overflow: hidden;
            position: relative;
        }
        
        .podcast-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .podcast-cover-placeholder {
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 64px;
        }
        
        .podcast-play-count {
            position: absolute;
            bottom: 8px;
            right: 8px;
            background: rgba(0, 0, 0, 0.6);
            color: white;
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 12px;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .podcast-info {
            padding: 16px;
        }
        
        .podcast-name {
            font-size: 15px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .podcast-card:hover .podcast-name {
            color: #ec4141;
        }
        
        .podcast-desc {
            font-size: 13px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            line-height: 1.5;
            margin-bottom: 8px;
        }
        
        .podcast-meta {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 12px;
            color: #999;
        }
        
        .podcast-meta-item {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .loading-state, .error-state, .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .loading-state i, .error-state i, .empty-state i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .load-more-btn {
            display: block;
            width: 100%;
            padding: 14px;
            background: #f5f5f5;
            border: none;
            color: #666;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.2s ease;
            border-radius: 8px;
            margin-top: 20px;
        }
        
        .load-more-btn:hover {
            background: #eee;
            color: #333;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="podcast-page">
                    <div class="podcast-header">
                        <h1>🎙️ 播客</h1>
                        <p>发现优质播客内容，聆听精彩声音</p>
                    </div>
                    
                    <div class="podcast-search">
                        <input type="text" class="podcast-search-input" id="searchInput" placeholder="搜索播客..." onkeypress="handleSearchKeypress(event)">
                        <button class="podcast-search-btn" onclick="searchPodcasts()">搜索</button>
                    </div>
                    
                    <div class="podcast-tabs">
                        <button class="podcast-tab active" data-tab="all">全部播客</button>
                        <button class="podcast-tab" data-tab="recommend">推荐</button>
                        <a href="voice-upload.jsp" class="podcast-tab" style="background: #ec4141; color: white; border-radius: 20px; padding: 10px 20px; text-decoration: none; margin-left: auto;">📤 上传声音</a>
                    </div>
                    
                    <div id="podcast-container">
                        <div class="loading-state">
                            <i>⏳</i>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let currentOffset = 0;
        let currentKeyword = '';
        let hasMore = true;
        
        document.addEventListener('DOMContentLoaded', function() {
            loadPodcasts();
            
            document.querySelectorAll('.podcast-tab').forEach(tab => {
                tab.addEventListener('click', function() {
                    document.querySelectorAll('.podcast-tab').forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    
                    currentOffset = 0;
                    currentKeyword = '';
                    document.getElementById('searchInput').value = '';
                    loadPodcasts();
                });
            });
        });
        
        function handleSearchKeypress(event) {
            if (event.key === 'Enter') {
                searchPodcasts();
            }
        }
        
        function searchPodcasts() {
            currentKeyword = document.getElementById('searchInput').value.trim();
            currentOffset = 0;
            loadPodcasts();
        }
        
        async function loadPodcasts(append = false) {
            const container = document.getElementById('podcast-container');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                let url;
                const activeTab = document.querySelector('.podcast-tab.active').dataset.tab;
                
                if (activeTab === 'recommend') {
                    url = 'http://localhost:3000/dj/recommend';
                } else {
                    url = `http://localhost:3000/dj/hot?limit=20&offset=${currentOffset}`;
                    if (currentKeyword) {
                        url = `http://localhost:3000/search?keywords=${encodeURIComponent(currentKeyword)}&type=1009&limit=20&offset=${currentOffset}`;
                    }
                }
                
                const response = await fetch(url);
                const data = await response.json();
                
                console.log('播客列表响应:', data);
                
                let podcasts = [];
                
                if (data.code === 200) {
                    if (data.djRadios) {
                        podcasts = data.djRadios;
                    } else if (data.data && Array.isArray(data.data)) {
                        podcasts = data.data;
                    } else if (data.result && data.result.djRadios) {
                        podcasts = data.result.djRadios;
                    } else if (Array.isArray(data.data)) {
                        podcasts = data.data;
                    }
                    
                    console.log('解析出的播客数组:', podcasts);
                    
                    hasMore = podcasts.length >= 20;
                    
                    if (podcasts.length > 0) {
                        renderPodcasts(podcasts, append);
                    } else if (!append) {
                        container.innerHTML = `
                            <div class="empty-state">
                                <i>🎙️</i>
                                <p>${currentKeyword ? '未找到相关播客' : '暂无播客数据'}</p>
                            </div>
                        `;
                    }
                } else {
                    container.innerHTML = `
                        <div class="error-state">
                            <i>😔</i>
                            <p>加载失败: ${data.msg || data.message || '未知错误'}</p>
                        </div>
                    `;
                }
            } catch (error) {
                console.error('加载播客列表失败:', error);
                container.innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>网络错误，请检查连接</p>
                    </div>
                `;
            }
        }
        
        function renderPodcasts(podcasts, append) {
            const container = document.getElementById('podcast-container');
            
            const podcastsHtml = podcasts.map(podcast => {
                const id = podcast.id || podcast.radioId || podcast.rid;
                const name = podcast.name || podcast.radioName || podcast.djbrand || '未知播客';
                const desc = podcast.desc || podcast.description || podcast.rcmdtext || '暂无简介';
                const cover = podcast.picUrl || podcast.coverUrl || podcast.interventionPicUrl || podcast.picUrl || null;
                const playCount = podcast.playCount || podcast.playcnt || 0;
                const programCount = podcast.programCount || podcast.voiceCount || 0;
                const category = podcast.category || podcast.categoryName || '';
                
                return `
                    <a href="podcast-detail.jsp?id=${id}" class="podcast-card">
                        <div class="podcast-cover">
                            ${cover ? 
                                `<img src="${cover}" alt="${name}" onerror="this.parentElement.innerHTML='<div class=\\'podcast-cover-placeholder\\'>🎙️</div>'">` : 
                                `<div class="podcast-cover-placeholder">🎙️</div>`
                            }
                            <div class="podcast-play-count">
                                <span>▶</span>
                                <span>${formatPlayCount(playCount)}</span>
                            </div>
                        </div>
                        <div class="podcast-info">
                            <div class="podcast-name">${name}</div>
                            <div class="podcast-desc">${desc}</div>
                            <div class="podcast-meta">
                                ${category ? `<span class="podcast-meta-item">${category}</span>` : ''}
                                <span class="podcast-meta-item">📻 ${programCount}期</span>
                            </div>
                        </div>
                    </a>
                `;
            }).join('');
            
            if (append) {
                const existingGrid = container.querySelector('.podcast-grid');
                if (existingGrid) {
                    existingGrid.insertAdjacentHTML('beforeend', podcastsHtml);
                }
            } else {
                container.innerHTML = `
                    <div class="podcast-grid">${podcastsHtml}</div>
                    ${hasMore ? `<button class="load-more-btn" onclick="loadMore()">加载更多</button>` : ''}
                `;
            }
        }
        
        function loadMore() {
            currentOffset += 20;
            loadPodcasts(true);
        }
        
        function formatPlayCount(count) {
            if (!count) return '0';
            if (count >= 100000000) {
                return (count / 100000000).toFixed(1) + '亿';
            } else if (count >= 10000) {
                return (count / 10000).toFixed(1) + '万';
            }
            return count.toString();
        }
    </script>
</body>
</html>
