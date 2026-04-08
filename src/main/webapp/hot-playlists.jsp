<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>热门歌单 - Vibe Music</title>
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
        
        /* 分类筛选标签 */
        .filter-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 20px;
            padding: 16px;
            background: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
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
                            <h1 class="page-title">热门歌单</h1>
                            <p class="page-desc">发现最受欢迎的音乐歌单，探索无限音乐世界</p>
                        </div>
                        
                        <!-- 分类筛选 -->
                        <div class="filter-tags" id="filter-tags">
                            <!-- 筛选标签将通过JavaScript动态生成 -->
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
        let currentPage = 1;
        const limit = 30;
        let totalPlaylists = 0;
        let categories = [];
        
        // 页面加载完成后执行
        window.onload = function() {
            // 加载分类
            loadCategories();
            // 加载歌单
            loadPlaylists();
        };
        
        // 加载分类
        async function loadCategories() {
            const container = document.getElementById('category-tags');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                // 调用热门歌单分类接口
                const response = await fetch('http://localhost:3000/playlist/hot');
                const data = await response.json();
                
                console.log('热门歌单分类接口返回数据:', data);
                
                if (data.code === 200 && data.tags) {
                    categories = data.tags;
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
                { name: '流行' },
                { name: '摇滚' },
                { name: '民谣' },
                { name: '电子' },
                { name: '轻音乐' },
                { name: 'ACG' },
                { name: '怀旧' },
                { name: '治愈' },
                { name: '励志' },
                { name: '旅行' }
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
            
            // 渲染分类
            categories.forEach((cat) => {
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
                let apiUrl;
                if (currentCategory === '全部') {
                    // 全部分类使用个性化推荐，获取更多数据
                    apiUrl = 'http://localhost:3000/personalized?limit=' + limit;
                } else {
                    // 特定分类使用top/playlist接口
                    apiUrl = 'http://localhost:3000/top/playlist?limit=' + limit + '&order=hot&cat=' + encodeURIComponent(currentCategory);
                }
                
                console.log('请求歌单URL:', apiUrl);
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('歌单接口返回数据:', data);
                
                if (data.code === 200) {
                    const playlists = data.result || data.playlists;
                    if (playlists && playlists.length > 0) {
                        console.log('歌单加载成功，歌单数量:', playlists.length);
                        renderPlaylists(playlists);
                        renderPagination(playlists.length);
                    } else {
                        container.innerHTML = '<div class="no-results"><h3>暂无歌单</h3><p>该分类下暂时没有歌单</p></div>';
                        document.getElementById('pagination').innerHTML = '';
                    }
                } else {
                    container.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
                    document.getElementById('pagination').innerHTML = '';
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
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
                
                const coverUrl = playlist.picUrl || playlist.coverImgUrl || 'https://via.placeholder.com/200x200?text=🎵';
                const playCount = formatCount(playlist.playCount);
                
                card.innerHTML = 
                    '<div class="playlist-cover">' +
                    '<img src="' + coverUrl + '" alt="' + playlist.name + '">' +
                    '</div>' +
                    '<div class="playlist-info">' +
                    '<div class="playlist-title">' + playlist.name + '</div>' +
                    '<div class="playlist-desc">' + (playlist.description || '暂无描述') + '</div>' +
                    '<div class="playlist-stats">' +
                    '<span class="playlist-count">▶ ' + playCount + '</span>' +
                    '</div>' +
                    '</div>';
                
                container.appendChild(card);
            });
        }
        
        // 渲染分页
        function renderPagination(total) {
            const container = document.getElementById('pagination');
            container.innerHTML = '';
            
            // 简单分页，显示上一页和下一页
            const prevBtn = document.createElement('button');
            prevBtn.className = 'page-btn';
            prevBtn.textContent = '上一页';
            prevBtn.disabled = currentPage === 1;
            prevBtn.onclick = function() {
                if (currentPage > 1) {
                    currentPage--;
                    loadPlaylists();
                }
            };
            container.appendChild(prevBtn);
            
            const pageInfo = document.createElement('span');
            pageInfo.style.color = '#666';
            pageInfo.style.fontSize = '14px';
            pageInfo.textContent = '第 ' + currentPage + ' 页';
            container.appendChild(pageInfo);
            
            const nextBtn = document.createElement('button');
            nextBtn.className = 'page-btn';
            nextBtn.textContent = '下一页';
            nextBtn.onclick = function() {
                currentPage++;
                loadPlaylists();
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
