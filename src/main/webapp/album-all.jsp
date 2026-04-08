<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>全部新碟 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 页面特定样式 -->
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
            padding: 60px;
            width: 100%;
        }
        
        /* 页面标题 */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        
        .page-title {
            font-size: 28px;
            font-weight: 600;
            color: #333;
        }
        
        /* 筛选区域 */
        .filter-section {
            background: white;
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .filter-row {
            display: flex;
            gap: 20px;
            margin-bottom: 16px;
            flex-wrap: wrap;
        }
        
        .filter-row:last-child {
            margin-bottom: 0;
        }
        
        .filter-label {
            font-size: 14px;
            font-weight: 600;
            color: #666;
            min-width: 80px;
            padding-top: 8px;
        }
        
        .filter-options {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            flex: 1;
        }
        
        .filter-option {
            padding: 8px 20px;
            border: 1px solid #d9d9d9;
            border-radius: 20px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: white;
        }
        
        .filter-option:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .filter-option.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        /* 专辑网格 */
        .album-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 24px;
            margin-top: 20px;
        }
        
        /* 专辑卡片 */
        .album-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .album-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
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
            bottom: 12px;
            right: 12px;
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.95);
            color: #667eea;
            border: none;
            font-size: 18px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
        }
        
        .album-cover:hover .album-play-btn {
            opacity: 1;
            transform: scale(1.1);
        }
        
        .album-play-btn:hover {
            background: white;
            transform: scale(1.2);
        }
        
        .album-info {
            padding: 16px;
        }
        
        .album-name {
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 8px;
            color: #333;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .album-artist {
            font-size: 13px;
            color: #999;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        /* 分页 */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            margin-top: 40px;
            gap: 8px;
        }
        
        .page-btn {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 6px;
            background: white;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 14px;
        }
        
        .page-btn:hover:not(:disabled) {
            border-color: #667eea;
            color: #667eea;
            background-color: #f0f9ff;
        }
        
        .page-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }
        
        .page-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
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
        
        .error {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-size: 16px;
        }
        
        .error-icon {
            font-size: 48px;
            margin-bottom: 16px;
        }
        
        .error-message {
            margin-bottom: 16px;
        }
        
        .retry-btn {
            padding: 12px 32px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .retry-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .content-wrapper {
                padding: 20px 16px;
            }
            
            .album-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
                gap: 16px;
            }
            
            .page-title {
                font-size: 24px;
            }
            
            .filter-row {
                flex-direction: column;
                gap: 12px;
            }
            
            .filter-label {
                min-width: auto;
                padding-top: 0;
            }
            
            .filter-options {
                width: 100%;
            }
            
            .pagination {
                flex-wrap: wrap;
            }
        }
        
        @media (max-width: 480px) {
            .album-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 12px;
            }
            
            .filter-option {
                padding: 6px 16px;
                font-size: 13px;
            }
            
            .page-btn {
                padding: 6px 12px;
                font-size: 13px;
            }
        }
    </style>
</head>
<body>
    <div class="container">

        <!-- 主内容区 -->
        <div class="main-content">
            <div class="content-wrapper">
                <!-- 页面标题 -->
                <div class="page-header">
                    <h1 class="page-title">全部新碟</h1>
                </div>
                
                <!-- 筛选区域 -->
                <div class="filter-section">
                    <!-- 地区筛选 -->
                    <div class="filter-row">
                        <div class="filter-label">地区</div>
                        <div class="filter-options" id="areaFilter">
                            <div class="filter-option active" data-value="ALL">全部</div>
                            <div class="filter-option" data-value="ZH">华语</div>
                            <div class="filter-option" data-value="EA">欧美</div>
                            <div class="filter-option" data-value="KR">韩国</div>
                            <div class="filter-option" data-value="JP">日本</div>
                        </div>
                    </div>
                </div>
                
                <!-- 专辑列表 -->
                <div class="album-grid" id="albumGrid">
                    <div class="loading">
                        <div class="loading-spinner"></div>
                        <div>加载中...</div>
                    </div>
                </div>
                
                <!-- 分页 -->
                <div class="pagination" id="pagination" style="display: none;">
                    <button class="page-btn" id="prevBtn" onclick="changePage(-1)">上一页</button>
                    <span id="pageInfo" style="padding: 8px 16px; color: #666; font-size: 14px;">第 1 页</span>
                    <button class="page-btn" id="nextBtn" onclick="changePage(1)">下一页</button>
                </div>
            </div>
        </div>
    </div>
    
    <script type="text/javascript">
        let currentFilter = {
            area: 'ALL'
        };
        
        let currentPage = 0;
        const pageSize = 30;
        let isLoading = false;
        let hasMore = true;
        
        // 获取全部新碟
        async function getAllAlbums(offset = 0, limit = pageSize) {
            try {
                let url = 'http://localhost:3000/album/new?offset=' + offset + '&limit=' + limit;
                
                if (currentFilter.area !== 'ALL') {
                    url += '&area=' + currentFilter.area;
                }
                
                console.log('请求URL:', url);
                
                const response = await fetch(url);
                
                if (!response.ok) {
                    throw new Error('HTTP error! status: ' + response.status);
                }
                
                const data = await response.json();
                console.log('API响应:', data);
                
                // API返回的数据结构可能不同，尝试多种方式获取专辑列表
                let albums = [];
                if (data.code === 200) {
                    if (data.albums && Array.isArray(data.albums)) {
                        albums = data.albums;
                    } else if (data.weekData && Array.isArray(data.weekData)) {
                        albums = data.weekData;
                    } else if (data.monthData && Array.isArray(data.monthData)) {
                        albums = data.monthData;
                    } else if (Array.isArray(data)) {
                        albums = data;
                    }
                }
                
                if (albums.length > 0) {
                    return albums;
                } else {
                    console.error('获取全部新碟失败: 未找到专辑数据');
                    return [];
                }
            } catch (error) {
                console.error('获取全部新碟失败:', error);
                throw error;
            }
        }
        
        // 渲染专辑列表
        async function renderAlbums() {
            const container = document.getElementById('albumGrid');
            const pagination = document.getElementById('pagination');
            const prevBtn = document.getElementById('prevBtn');
            const nextBtn = document.getElementById('nextBtn');
            const pageInfo = document.getElementById('pageInfo');
            
            if (isLoading) return;
            isLoading = true;
            
            container.innerHTML = '<div class="loading"><div class="loading-spinner"></div><div>加载中...</div></div>';
            pagination.style.display = 'none';
            
            try {
                const albums = await getAllAlbums(currentPage * pageSize, pageSize);
                
                if (albums.length > 0) {
                    const albumElements = albums.map(function(album) {
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('专辑ID不存在，跳过:', album);
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        const artistName = album.artists && album.artists.length > 0 ? album.artists.map(ar => ar.name).join(' / ') : '未知歌手';
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="album-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '<button class="album-play-btn" onclick="event.stopPropagation(); playAlbum(' + albumId + ', \'' + albumName.replace(/'/g, "\\'") + '\')" title="播放专辑">▶</button>' +
                               '</div>' +
                               '<div class="album-info">' +
                               '<div class="album-name">' + albumName + '</div>' +
                               '<div class="album-artist">' + artistName + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                    
                    // 更新分页
                    hasMore = albums.length === pageSize;
                    pagination.style.display = 'flex';
                    prevBtn.disabled = currentPage === 0;
                    nextBtn.disabled = !hasMore;
                    pageInfo.textContent = '第 ' + (currentPage + 1) + ' 页';
                } else {
                    container.innerHTML = '<div class="error">' +
                                   '<div class="error-icon">📀</div>' +
                                   '<div class="error-message">暂无专辑</div>' +
                                   '</div>';
                    hasMore = false;
                }
            } catch (error) {
                console.error('渲染专辑列表失败:', error);
                container.innerHTML = '<div class="error">' +
                               '<div class="error-icon">⚠️</div>' +
                               '<div class="error-message">加载失败，请检查网络连接或稍后重试</div>' +
                               '<button class="retry-btn" onclick="renderAlbums()">重试</button>' +
                               '</div>';
                hasMore = false;
            } finally {
                isLoading = false;
            }
        }
        
        // 播放专辑
        async function playAlbum(albumId, albumName) {
            try {
                const response = await fetch('http://localhost:3000/album?id=' + albumId);
                const data = await response.json();
                
                if (data.code === 200 && data.songs && data.songs.length > 0) {
                    const songs = data.songs.map(function(song) {
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || '');
                        return {
                            id: song.id,
                            name: song.name,
                            artists: song.ar.map(ar => ar.name).join(' / '),
                            ar: song.ar,
                            album: song.al ? song.al.name : '',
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
                    
                    alert('开始播放专辑 "' + albumName + '"，共 ' + songs.length + ' 首歌曲');
                } else {
                    alert('该专辑暂无歌曲');
                }
            } catch (error) {
                console.error('播放专辑失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 初始化筛选器
        function initFilters() {
            // 地区筛选
            const areaOptions = document.querySelectorAll('#areaFilter .filter-option');
            areaOptions.forEach(function(option) {
                option.addEventListener('click', function() {
                    areaOptions.forEach(opt => opt.classList.remove('active'));
                    this.classList.add('active');
                    currentFilter.area = this.dataset.value;
                    currentPage = 0;
                    hasMore = true;
                    renderAlbums();
                });
            });
        }
        
        // 翻页
        function changePage(delta) {
            const newPage = currentPage + delta;
            if (newPage >= 0 && (delta > 0 ? hasMore : true)) {
                currentPage = newPage;
                renderAlbums();
                window.scrollTo({ top: 0, behavior: 'smooth' });
            }
        }
        
        // 页面加载完成后初始化
        window.addEventListener('load', function() {
            initFilters();
            renderAlbums();
        });
    </script>
</body>
</html>
