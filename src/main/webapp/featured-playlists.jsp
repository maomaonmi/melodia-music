<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>网友精选碟 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 页面特定样式 -->
    <style type="text/css">
        /* 主布局 */
        .main-container {
            display: flex;
            gap: 30px;
            width: 100%;
            padding: 0;
        }
        
        /* 左侧分类栏 */
        .category-sidebar {
            width: 220px;
            background-color: #fff;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            position: sticky;
            top: 20px;
            align-self: flex-start;
            max-height: calc(100vh - 140px);
            overflow-y: auto;
        }
        
        /* 隐藏侧边栏滚动条 */
        .category-sidebar::-webkit-scrollbar {
            width: 6px;
        }
        
        .category-sidebar::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 3px;
        }
        
        .category-sidebar::-webkit-scrollbar-thumb {
            background: #c1c1c1;
            border-radius: 3px;
        }
        
        .category-sidebar::-webkit-scrollbar-thumb:hover {
            background: #a8a8a8;
        }
        
        /* 边栏标题 */
        .category-sidebar h3 {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin: 0 0 16px 0;
            padding-bottom: 8px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        /* 右侧主内容 */
        .playlist-content {
            flex: 1;
        }
        
        /* 分类标签 */
        .category-tags {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .category-tag-item {
            padding: 10px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            text-align: left;
            background: #fff;
        }
        
        .category-tag-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .category-tag-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 页面头部 */
        .page-header {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .page-title {
            font-size: 24px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }
        
        .page-desc {
            font-size: 14px;
            color: #666;
        }
        
        /* 排序和筛选区域 */
        .filter-section {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
            padding: 16px;
            background: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        /* 排序切换 */
        .sort-tabs {
            display: flex;
            gap: 8px;
        }
        
        .sort-tab {
            padding: 8px 20px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .sort-tab:hover {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .sort-tab.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 分类筛选标签 */
        .filter-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .filter-tag {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .filter-tag:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .filter-tag.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 歌单网格 */
        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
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
            align-items: center;
            font-size: 12px;
            color: #999;
            gap: 12px;
        }
        
        .playlist-count {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        /* 加载状态 */
        .loading {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        /* 无结果状态 */
        .no-results {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        
        .no-results h3 {
            font-size: 18px;
            color: #333;
            margin-bottom: 8px;
        }
        
        /* 分页 */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 30px;
            padding: 20px;
        }
        
        .page-btn {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            background: #fff;
            border-radius: 4px;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 14px;
            color: #666;
        }
        
        .page-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .page-btn.active {
            background: #1890ff;
            border-color: #1890ff;
            color: #fff;
        }
        
        .page-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        /* 返回按钮 */
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            color: #666;
            text-decoration: none;
            font-size: 14px;
            transition: color 0.3s;
            margin-bottom: 16px;
        }
        
        .back-btn:hover {
            color: #1890ff;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .main-container {
                flex-direction: column;
            }
            
            .category-sidebar {
                width: 100%;
                position: static;
                margin-bottom: 20px;
                max-height: none;
            }
            
            .category-tags {
                display: flex;
                flex-wrap: wrap;
                flex-direction: row;
                gap: 8px;
            }
            
            .category-tag-item {
                margin-bottom: 0;
            }
            
            .filter-section {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .playlist-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
                gap: 12px;
            }
            
            .page-title {
                font-size: 20px;
            }
        }
    </style>
</head>
<body>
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
            
            <!-- 页面特定内容 -->
            <div class="content-area">
                <!-- 返回按钮 -->
                <a href="playlist.jsp" class="back-btn">
                    <span>←</span> 返回歌单页
                </a>
                
                <div class="main-container">
                    <!-- 左侧分类栏 -->
                    <div class="category-sidebar">
                        <h3>歌单分类</h3>
                        <div class="category-tags" id="category-tags">
                            <!-- 分类标签将通过JavaScript动态生成 -->
                        </div>
                    </div>
                    
                    <!-- 右侧主内容 -->
                    <div class="playlist-content">
                        <!-- 页面头部 -->
                        <div class="page-header">
                            <h1 class="page-title">网友精选碟</h1>
                            <p class="page-desc">发现网友精选的优质歌单，探索无限音乐世界</p>
                        </div>
                        
                        <!-- 排序和筛选 -->
                        <div class="filter-section">
                            <!-- 排序切换 -->
                            <div class="sort-tabs" id="sort-tabs">
                                <div class="sort-tab active" data-order="hot">最热</div>
                                <div class="sort-tab" data-order="new">最新</div>
                            </div>
                            
                            <!-- 分类筛选 -->
                            <div class="filter-tags" id="filter-tags">
                                <!-- 筛选标签将通过JavaScript动态生成 -->
                            </div>
                        </div>
                        
                        <!-- 歌单列表 -->
                        <div class="playlist-grid" id="playlist-grid">
                            <!-- 歌单将通过JavaScript动态生成 -->
                        </div>
                        
                        <!-- 分页 -->
                        <div class="pagination" id="pagination">
                            <!-- 分页按钮将通过JavaScript动态生成 -->
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <script type="text/javascript">
        // 全局变量
        let currentCategory = '全部';
        let currentOrder = 'hot';
        let currentPage = 1;
        const limit = 50;
        let totalPlaylists = 0;
        let categories = [];
        
        // 页面加载完成后执行
        window.onload = function() {
            // 加载分类
            loadCategories();
            // 加载歌单
            loadPlaylists();
            // 初始化排序切换
            initSortTabs();
        };
        
        // 初始化排序切换
        function initSortTabs() {
            const sortTabs = document.querySelectorAll('.sort-tab');
            sortTabs.forEach(tab => {
                tab.addEventListener('click', function() {
                    // 更新UI
                    sortTabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    
                    // 更新排序方式
                    currentOrder = this.dataset.order;
                    currentPage = 1;
                    
                    // 重新加载歌单
                    loadPlaylists();
                });
            });
        }
        
        // 加载分类
        async function loadCategories() {
            const container = document.getElementById('category-tags');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                // 调用歌单分类接口
                const response = await fetch('http://localhost:3000/playlist/catlist');
                const data = await response.json();
                
                console.log('歌单分类接口返回数据:', data);
                
                if (data.code === 200 && data.sub) {
                    categories = data.sub;
                    renderCategories(categories);
                    renderFilterTags(categories);
                } else {
                    // 使用默认分类
                    useDefaultCategories();
                }
            } catch (error) {
                console.error('加载分类失败:', error);
                useDefaultCategories();
            }
        }
        
        // 使用默认分类
        function useDefaultCategories() {
            const defaultCategories = [
                { name: '华语' },
                { name: '流行' },
                { name: '摇滚' },
                { name: '民谣' },
                { name: '电子' },
                { name: '说唱' },
                { name: '古风' },
                { name: '欧美' },
                { name: '日韩' },
                { name: '粤语' },
                { name: '轻音乐' },
                { name: '爵士' },
                { name: '古典' },
                { name: '乡村' },
                { name: '蓝调' }
            ];
            categories = defaultCategories;
            renderCategories(defaultCategories);
            renderFilterTags(defaultCategories);
        }
        
        // 渲染侧边栏分类
        function renderCategories(categories) {
            const container = document.getElementById('category-tags');
            container.innerHTML = '';
            
            // 添加"全部"选项
            const allTag = document.createElement('div');
            allTag.className = 'category-tag-item active';
            allTag.textContent = '全部';
            allTag.onclick = function() {
                selectCategory('全部', this);
            };
            container.appendChild(allTag);
            
            // 渲染分类
            categories.forEach((cat) => {
                if (cat && cat.name) {
                    const tagItem = document.createElement('div');
                    tagItem.className = 'category-tag-item';
                    tagItem.textContent = cat.name;
                    tagItem.onclick = function() {
                        selectCategory(cat.name, this);
                    };
                    container.appendChild(tagItem);
                }
            });
        }
        
        // 渲染顶部筛选标签
        function renderFilterTags(categories) {
            const container = document.getElementById('filter-tags');
            container.innerHTML = '';
            
            // 添加"全部"选项
            const allTag = document.createElement('div');
            allTag.className = 'filter-tag active';
            allTag.textContent = '全部';
            allTag.onclick = function() {
                selectCategory('全部', null, this);
            };
            container.appendChild(allTag);
            
            // 渲染前10个分类
            const displayCategories = categories.slice(0, 10);
            displayCategories.forEach((cat) => {
                if (cat && cat.name) {
                    const tagItem = document.createElement('div');
                    tagItem.className = 'filter-tag';
                    tagItem.textContent = cat.name;
                    tagItem.onclick = function() {
                        selectCategory(cat.name, null, this);
                    };
                    container.appendChild(tagItem);
                }
            });
        }
        
        // 选择分类
        function selectCategory(category, sidebarElement, filterElement) {
            currentCategory = category;
            currentPage = 1;
            
            // 更新侧边栏UI
            if (sidebarElement) {
                const sidebarTags = document.querySelectorAll('.category-tag-item');
                sidebarTags.forEach(tag => tag.classList.remove('active'));
                sidebarElement.classList.add('active');
            } else {
                // 同步侧边栏状态
                const sidebarTags = document.querySelectorAll('.category-tag-item');
                sidebarTags.forEach(tag => {
                    tag.classList.remove('active');
                    if (tag.textContent === category) {
                        tag.classList.add('active');
                    }
                });
            }
            
            // 更新筛选标签UI
            if (filterElement) {
                const filterTags = document.querySelectorAll('.filter-tag');
                filterTags.forEach(tag => tag.classList.remove('active'));
                filterElement.classList.add('active');
            } else {
                // 同步筛选标签状态
                const filterTags = document.querySelectorAll('.filter-tag');
                filterTags.forEach(tag => {
                    tag.classList.remove('active');
                    if (tag.textContent === category) {
                        tag.classList.add('active');
                    }
                });
            }
            
            // 重新加载歌单
            loadPlaylists();
        }
        
        // 加载歌单
        async function loadPlaylists() {
            const container = document.getElementById('playlist-grid');
            container.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                // 构建请求参数
                let params = new URLSearchParams();
                params.append('limit', limit);
                params.append('order', currentOrder);
                params.append('offset', (currentPage - 1) * limit);
                
                // 添加分类参数 - 全部时传入"全部"或不传
                if (currentCategory && currentCategory !== '全部') {
                    params.append('cat', currentCategory);
                }
                
                const apiUrl = 'http://localhost:3000/top/playlist?' + params.toString();
                console.log('请求歌单URL:', apiUrl);
                console.log('当前分类:', currentCategory, '当前排序:', currentOrder);
                
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('歌单接口返回数据:', data);
                
                if (data.code === 200) {
                    const playlists = data.playlists;
                    totalPlaylists = data.total || 0;
                    
                    console.log('获取到歌单数量:', playlists ? playlists.length : 0, '总数:', totalPlaylists);
                    
                    if (playlists && playlists.length > 0) {
                        console.log('歌单加载成功，歌单数量:', playlists.length);
                        renderPlaylists(playlists);
                        renderPagination();
                    } else {
                        // 如果没有数据，尝试使用备用接口
                        console.log('主接口无数据，尝试备用接口');
                        await loadPlaylistsBackup();
                    }
                } else {
                    console.log('接口返回错误，code:', data.code);
                    // 尝试备用接口
                    await loadPlaylistsBackup();
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                // 尝试备用接口
                await loadPlaylistsBackup();
            }
        }
        
        // 备用加载歌单方法
        async function loadPlaylistsBackup() {
            const container = document.getElementById('playlist-grid');
            
            try {
                // 尝试不同的备用接口
                const backupUrls = [
                    'http://localhost:3000/top/playlist?limit=' + limit + '&order=' + currentOrder,
                    'http://localhost:3000/personalized?limit=' + limit,
                    'http://localhost:3000/top/playlist/highquality?limit=' + limit
                ];
                
                for (let apiUrl of backupUrls) {
                    console.log('尝试备用接口:', apiUrl);
                    try {
                        const response = await fetch(apiUrl);
                        const data = await response.json();
                        
                        if (data.code === 200) {
                            const playlists = data.playlists || data.result;
                            if (playlists && playlists.length > 0) {
                                console.log('备用接口成功，歌单数量:', playlists.length);
                                totalPlaylists = playlists.length;
                                renderPlaylists(playlists);
                                renderPagination();
                                return;
                            }
                        }
                    } catch (e) {
                        console.log('备用接口失败:', e);
                    }
                }
                
                // 所有接口都失败
                container.innerHTML = '<div class="no-results"><h3>暂无歌单</h3><p>该分类下暂时没有歌单，请尝试其他分类</p></div>';
                document.getElementById('pagination').innerHTML = '';
            } catch (error) {
                console.error('备用加载也失败:', error);
                container.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请检查网络连接后重试</p></div>';
                document.getElementById('pagination').innerHTML = '';
            }
        }
        
        // 渲染歌单
        function renderPlaylists(playlists) {
            const container = document.getElementById('playlist-grid');
            container.innerHTML = '';
            
            playlists.forEach(playlist => {
                const card = document.createElement('div');
                card.className = 'playlist-card';
                card.onclick = function() {
                    window.location.href = 'playlist-detail.jsp?id=' + playlist.id;
                };
                
                // 尝试多个可能的封面字段
                let coverUrl = playlist.coverImgUrl || playlist.picUrl || playlist.cover || playlist.imgUrl || playlist.imageUrl;
                
                // 如果没有封面，使用默认图片
                if (!coverUrl) {
                    coverUrl = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgZmlsbD0iI2YwZjBmMCIvPjx0ZXh0IHg9IjUwJSIgeT0iNTAlIiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iNDAiIGZpbGw9IiM5OTkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGR5PSIuM2VtIj7wn5OlPC90ZXh0Pjwvc3ZnPg==';
                }
                
                // 处理封面URL，添加尺寸参数
                if (coverUrl && coverUrl.includes('music.126.net')) {
                    coverUrl = coverUrl.replace(/\?param=\d+y\d+/, '') + '?param=300y300';
                }
                
                const playCount = formatCount(playlist.playCount || playlist.playcount || 0);
                
                card.innerHTML = 
                    '<div class="playlist-cover">' +
                    '<img src="' + coverUrl + '" alt="' + (playlist.name || '歌单') + '" onerror="this.src=\'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgZmlsbD0iI2YwZjBmMCIvPjx0ZXh0IHg9IjUwJSIgeT0iNTAlIiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iNDAiIGZpbGw9IiM5OTkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGR5PSIuM2VtIj7wn5OlPC90ZXh0Pjwvc3ZnPg==\'">' +
                    '</div>' +
                    '<div class="playlist-info">' +
                    '<div class="playlist-title">' + (playlist.name || '未知歌单') + '</div>' +
                    '<div class="playlist-desc">' + (playlist.description || '暂无描述') + '</div>' +
                    '<div class="playlist-stats">' +
                    '<span class="playlist-count">▶ ' + playCount + '</span>' +
                    '</div>' +
                    '</div>';
                
                container.appendChild(card);
            });
        }
        
        // 渲染分页
        function renderPagination() {
            const container = document.getElementById('pagination');
            container.innerHTML = '';
            
            const totalPages = Math.ceil(totalPlaylists / limit);
            
            // 上一页按钮
            const prevBtn = document.createElement('button');
            prevBtn.className = 'page-btn';
            prevBtn.textContent = '上一页';
            prevBtn.disabled = currentPage === 1;
            prevBtn.onclick = function() {
                if (currentPage > 1) {
                    currentPage--;
                    loadPlaylists();
                    window.scrollTo({ top: 0, behavior: 'smooth' });
                }
            };
            container.appendChild(prevBtn);
            
            // 页码信息
            const pageInfo = document.createElement('span');
            pageInfo.style.color = '#666';
            pageInfo.style.fontSize = '14px';
            pageInfo.textContent = '第 ' + currentPage + ' 页 / 共 ' + totalPages + ' 页';
            container.appendChild(pageInfo);
            
            // 下一页按钮
            const nextBtn = document.createElement('button');
            nextBtn.className = 'page-btn';
            nextBtn.textContent = '下一页';
            nextBtn.disabled = currentPage >= totalPages;
            nextBtn.onclick = function() {
                if (currentPage < totalPages) {
                    currentPage++;
                    loadPlaylists();
                    window.scrollTo({ top: 0, behavior: 'smooth' });
                }
            };
            container.appendChild(nextBtn);
        }
        
        // 格式化数字
        function formatCount(count) {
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
