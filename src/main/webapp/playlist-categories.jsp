<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌单分类 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 页面特定样式 -->
    <style type="text/css">
        /* 主布局 */
        .main-wrapper {
            display: flex;
            gap: 24px;
            width: 100%;
            align-items: flex-start;
            margin-top: 0;
            padding-top: 0;
        }
        
        /* 左侧边栏 - 固定定位 */
        .category-sidebar {
            width: 240px;
            margin-top: 30px;
            flex-shrink: 0;
            position: fixed;
            left: 280px;
            top: 100px;
            max-height: calc(100vh - 120px);
            z-index: 100;
        }
        
        .category-sidebar-inner {
            background: #fff;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            max-height: calc(100vh - 140px);
            overflow-y: auto;
        }
        
        /* 主内容区需要为固定侧边栏留出空间 */
        .main-content-area {
            margin-left: 264px;
        }
        
        /* 侧边栏滚动条 */
        .category-sidebar-inner::-webkit-scrollbar {
            width: 6px;
        }
        
        .category-sidebar-inner::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 3px;
        }
        
        .category-sidebar-inner::-webkit-scrollbar-thumb {
            background: #c1c1c1;
            border-radius: 3px;
        }
        
        .category-sidebar-inner::-webkit-scrollbar-thumb:hover {
            background: #a8a8a8;
        }
        
        .sidebar-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        /* 侧边栏分类组 */
        .sidebar-group {
            margin-bottom: 20px;
        }
        
        .sidebar-group:last-child {
            margin-bottom: 0;
        }
        
        .sidebar-group-header {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 12px;
            font-size: 14px;
            font-weight: 600;
            color: #333;
        }
        
        .sidebar-group-icon {
            font-size: 16px;
        }
        
        .sidebar-group-items {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            padding-left: 24px;
        }
        
        .sidebar-item {
            padding: 6px 12px;
            border: 1px solid #e8e8e8;
            border-radius: 4px;
            font-size: 13px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .sidebar-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .sidebar-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        .sidebar-all-btn {
            display: block;
            width: 100%;
            padding: 10px;
            margin-bottom: 16px;
            border: 1px solid #1890ff;
            border-radius: 4px;
            background: #fff;
            color: #1890ff;
            cursor: pointer;
            font-size: 14px;
            text-align: center;
            transition: all 0.3s;
        }
        
        .sidebar-all-btn:hover,
        .sidebar-all-btn.active {
            background: #1890ff;
            color: #fff;
        }
        
        /* 主内容区 */
        .main-content-area {
            flex: 1;
            min-width: 0;
        }
        
        .main-container {
            width: 100%;
            padding: 0;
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
        
        /* 当前分类显示 */
        .current-category-bar {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
            padding: 16px 20px;
            background: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .current-category-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        .category-dropdown {
            position: relative;
        }
        
        .category-dropdown-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            background: #fff;
            cursor: pointer;
            font-size: 14px;
            color: #666;
            transition: all 0.3s;
        }
        
        .category-dropdown-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .category-dropdown-menu {
            position: absolute;
            top: 100%;
            left: 0;
            margin-top: 8px;
            background: #fff;
            border: 1px solid #e8e8e8;
            border-radius: 8px;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
            min-width: 600px;
            max-height: 500px;
            overflow-y: auto;
            z-index: 1000;
            display: none;
            padding: 16px;
        }
        
        .category-dropdown-menu.show {
            display: block;
        }
        
        /* 分类面板 */
        .category-panel {
            background: #fff;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .category-panel-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 20px;
            padding-bottom: 16px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .category-panel-icon {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f0f9ff;
            border-radius: 8px;
            font-size: 20px;
        }
        
        .category-panel-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
        }
        
        /* 分类组 */
        .category-group {
            margin-bottom: 24px;
        }
        
        .category-group:last-child {
            margin-bottom: 0;
        }
        
        .category-group-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
            padding: 12px 0;
            border-bottom: 1px solid #f5f5f5;
        }
        
        .category-group-icon {
            width: 32px;
            height: 32px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f6ffed;
            border-radius: 6px;
            font-size: 16px;
        }
        
        .category-group-name {
            font-size: 15px;
            font-weight: 600;
            color: #333;
            min-width: 60px;
        }
        
        .category-group-items {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            padding-left: 44px;
        }
        
        .category-item {
            padding: 8px 16px;
            border: 1px solid #e8e8e8;
            border-radius: 4px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .category-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .category-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 全部风格按钮 */
        .all-styles-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            border: 1px solid #1890ff;
            border-radius: 4px;
            background: #fff;
            color: #1890ff;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s;
            margin-bottom: 16px;
        }
        
        .all-styles-btn:hover {
            background: #1890ff;
            color: #fff;
        }
        
        .all-styles-btn.active {
            background: #1890ff;
            color: #fff;
        }
        
        /* 筛选和排序区域 */
        .filter-section {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
            padding: 16px 20px;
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
        @media (max-width: 1024px) {
            .category-sidebar {
                display: none;
            }
            
            .main-content-area {
                margin-left: 0;
            }
        }
        
        @media (max-width: 768px) {
            .category-dropdown-menu {
                min-width: 100%;
                left: 0;
                right: 0;
            }
            
            .category-group-items {
                padding-left: 0;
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
                
                <div class="main-wrapper">
                    <!-- 左侧边栏 -->
                    <aside class="category-sidebar">
                        <div class="category-sidebar-inner">
                            <div class="sidebar-title">歌单分类</div>
                            <button class="sidebar-all-btn active" id="sidebar-all-btn">全部风格</button>
                            <div id="sidebar-categories">
                                <!-- 侧边栏分类将通过JavaScript动态生成 -->
                            </div>
                        </div>
                    </aside>
                    
                    <!-- 主内容区 -->
                    <div class="main-content-area">
                        <div class="main-container">
                            <!-- 页面头部 -->
                            <div class="page-header">
                                <h1 class="page-title">歌单分类</h1>
                                <p class="page-desc">探索各种风格的音乐歌单，发现属于你的音乐世界</p>
                            </div>
                            
                            <!-- 当前分类和选择器 -->
                            <div class="current-category-bar">
                                <span class="current-category-title" id="current-category-title">全部</span>
                                <div class="category-dropdown">
                                    <button class="category-dropdown-btn" id="category-dropdown-btn">
                                        选择分类 <span>▼</span>
                                    </button>
                                    <div class="category-dropdown-menu" id="category-dropdown-menu">
                                        <!-- 分类面板将通过JavaScript动态生成 -->
                                    </div>
                                </div>
                            </div>
                            
                            <!-- 筛选和排序 -->
                            <div class="filter-section">
                                <!-- 排序切换 -->
                                <div class="sort-tabs" id="sort-tabs">
                                    <div class="sort-tab active" data-order="hot">最热</div>
                                    <div class="sort-tab" data-order="new">最新</div>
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
        let categoryData = null;
        
        // 分类图标映射
        const categoryIcons = {
            '语种': '🌐',
            '风格': '🎵',
            '场景': '☕',
            '情感': '😊',
            '主题': '🎬'
        };
        
        // 页面加载完成后执行
        window.onload = function() {
            // 加载分类数据
            loadCategoryData();
            // 加载歌单
            loadPlaylists();
            // 初始化排序切换
            initSortTabs();
            // 初始化下拉菜单
            initDropdown();
        };
        
        // 初始化排序切换
        function initSortTabs() {
            const sortTabs = document.querySelectorAll('.sort-tab');
            sortTabs.forEach(tab => {
                tab.addEventListener('click', function() {
                    sortTabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    currentOrder = this.dataset.order;
                    currentPage = 1;
                    loadPlaylists();
                });
            });
        }
        
        // 初始化下拉菜单
        function initDropdown() {
            const dropdownBtn = document.getElementById('category-dropdown-btn');
            const dropdownMenu = document.getElementById('category-dropdown-menu');
            
            dropdownBtn.addEventListener('click', function(e) {
                e.stopPropagation();
                dropdownMenu.classList.toggle('show');
            });
            
            document.addEventListener('click', function() {
                dropdownMenu.classList.remove('show');
            });
            
            dropdownMenu.addEventListener('click', function(e) {
                e.stopPropagation();
            });
        }
        
        // 加载分类数据
        async function loadCategoryData() {
            const container = document.getElementById('category-dropdown-menu');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                // 调用歌单分类接口
                const response = await fetch('http://localhost:3000/playlist/catlist');
                const data = await response.json();
                
                console.log('歌单分类接口返回数据:', data);
                
                if (data.code === 200 && data.sub && Array.isArray(data.sub)) {
                    // 构建分类数据结构
                    // 从 sub 中提取所有唯一的 category 值
                    const categoryMap = {};
                    data.sub.forEach(sub => {
                        if (sub.category !== undefined) {
                            categoryMap[sub.category] = {
                                id: sub.category,
                                name: getCategoryNameById(sub.category)
                            };
                        }
                    });
                    
                    categoryData = {
                        categories: Object.values(categoryMap),
                        sub: data.sub
                    };
                    
                    console.log('处理后的分类数据:', categoryData);
                    renderCategoryPanel(categoryData);
                } else {
                    console.log('API 返回数据格式不正确，使用默认分类');
                    useDefaultCategories();
                }
            } catch (error) {
                console.error('加载分类失败:', error);
                useDefaultCategories();
            }
        }
        
        // 根据分类ID获取分类名称
        function getCategoryNameById(id) {
            const names = {
                0: '语种',
                1: '风格',
                2: '场景',
                3: '情感',
                4: '主题'
            };
            return names[id] || '其他';
        }
        
        // 使用默认分类
        function useDefaultCategories() {
            const defaultData = {
                categories: [
                    { name: '语种', id: 0 },
                    { name: '风格', id: 1 },
                    { name: '场景', id: 2 },
                    { name: '情感', id: 3 },
                    { name: '主题', id: 4 }
                ],
                sub: [
                    { name: '华语', category: 0 },
                    { name: '欧美', category: 0 },
                    { name: '日语', category: 0 },
                    { name: '韩语', category: 0 },
                    { name: '粤语', category: 0 },
                    { name: '流行', category: 1 },
                    { name: '摇滚', category: 1 },
                    { name: '民谣', category: 1 },
                    { name: '电子', category: 1 },
                    { name: '舞曲', category: 1 },
                    { name: '说唱', category: 1 },
                    { name: '轻音乐', category: 1 },
                    { name: '爵士', category: 1 },
                    { name: '乡村', category: 1 },
                    { name: 'R&B/Soul', category: 1 },
                    { name: '古典', category: 1 },
                    { name: '民族', category: 1 },
                    { name: '英伦', category: 1 },
                    { name: '金属', category: 1 },
                    { name: '朋克', category: 1 },
                    { name: '蓝调', category: 1 },
                    { name: '雷鬼', category: 1 },
                    { name: '世界音乐', category: 1 },
                    { name: '拉丁', category: 1 },
                    { name: 'New Age', category: 1 },
                    { name: '古风', category: 1 },
                    { name: '后摇', category: 1 },
                    { name: 'Bossa Nova', category: 1 },
                    { name: '清晨', category: 2 },
                    { name: '夜晚', category: 2 },
                    { name: '学习', category: 2 },
                    { name: '工作', category: 2 },
                    { name: '午休', category: 2 },
                    { name: '下午茶', category: 2 },
                    { name: '地铁', category: 2 },
                    { name: '驾车', category: 2 },
                    { name: '运动', category: 2 },
                    { name: '旅行', category: 2 },
                    { name: '散步', category: 2 },
                    { name: '酒吧', category: 2 },
                    { name: '怀旧', category: 3 },
                    { name: '清新', category: 3 },
                    { name: '浪漫', category: 3 },
                    { name: '伤感', category: 3 },
                    { name: '治愈', category: 3 },
                    { name: '放松', category: 3 },
                    { name: '孤独', category: 3 },
                    { name: '感动', category: 3 },
                    { name: '兴奋', category: 3 },
                    { name: '快乐', category: 3 },
                    { name: '安静', category: 3 },
                    { name: '思念', category: 3 },
                    { name: '综艺', category: 4 },
                    { name: '影视原声', category: 4 },
                    { name: 'ACG', category: 4 },
                    { name: '儿童', category: 4 },
                    { name: '校园', category: 4 },
                    { name: '游戏', category: 4 },
                    { name: '70后', category: 4 },
                    { name: '80后', category: 4 },
                    { name: '90后', category: 4 },
                    { name: '网络歌曲', category: 4 },
                    { name: 'KTV', category: 4 },
                    { name: '经典', category: 4 },
                    { name: '翻唱', category: 4 },
                    { name: '吉他', category: 4 },
                    { name: '钢琴', category: 4 },
                    { name: '器乐', category: 4 },
                    { name: '榜单', category: 4 },
                    { name: '00后', category: 4 }
                ]
            };
            categoryData = defaultData;
            renderCategoryPanel(defaultData);
        }
        
        // 渲染分类面板
        function renderCategoryPanel(data) {
            const container = document.getElementById('category-dropdown-menu');
            container.innerHTML = '';
            
            // 添加全部风格按钮
            const allStylesBtn = document.createElement('div');
            allStylesBtn.className = 'all-styles-btn' + (currentCategory === '全部' ? ' active' : '');
            allStylesBtn.textContent = '全部风格';
            allStylesBtn.onclick = function() {
                selectCategory('全部');
                updateAllStylesBtn(this);
            };
            container.appendChild(allStylesBtn);
            
            // 按大类分组渲染
            if (data.categories && Array.isArray(data.categories) && data.sub && Array.isArray(data.sub)) {
                data.categories.forEach(cat => {
                    const groupDiv = document.createElement('div');
                    groupDiv.className = 'category-group';
                    
                    const groupHeader = document.createElement('div');
                    groupHeader.className = 'category-group-header';
                    
                    const icon = document.createElement('div');
                    icon.className = 'category-group-icon';
                    icon.textContent = categoryIcons[cat.name] || '📁';
                    
                    const name = document.createElement('div');
                    name.className = 'category-group-name';
                    name.textContent = cat.name;
                    
                    groupHeader.appendChild(icon);
                    groupHeader.appendChild(name);
                    groupDiv.appendChild(groupHeader);
                    
                    // 获取该分类下的子分类
                    const subCategories = data.sub.filter(sub => sub.category === cat.id);
                    
                    const itemsDiv = document.createElement('div');
                    itemsDiv.className = 'category-group-items';
                    
                    subCategories.forEach(sub => {
                        const item = document.createElement('div');
                        item.className = 'category-item' + (currentCategory === sub.name ? ' active' : '');
                        item.textContent = sub.name;
                        item.onclick = function() {
                            selectCategory(sub.name);
                            updateAllStylesBtn(allStylesBtn);
                        };
                        itemsDiv.appendChild(item);
                    });
                    
                    groupDiv.appendChild(itemsDiv);
                    container.appendChild(groupDiv);
                });
            } else {
                console.error('渲染分类面板失败：数据格式不正确', data);
            }
            
            // 同时渲染侧边栏
            renderSidebarCategories(data);
        }
        
        // 渲染侧边栏分类
        function renderSidebarCategories(data) {
            const container = document.getElementById('sidebar-categories');
            container.innerHTML = '';
            
            if (data.categories && Array.isArray(data.categories) && data.sub && Array.isArray(data.sub)) {
                data.categories.forEach(cat => {
                    const groupDiv = document.createElement('div');
                    groupDiv.className = 'sidebar-group';
                    
                    const groupHeader = document.createElement('div');
                    groupHeader.className = 'sidebar-group-header';
                    
                    const icon = document.createElement('span');
                    icon.className = 'sidebar-group-icon';
                    icon.textContent = categoryIcons[cat.name] || '📁';
                    
                    const name = document.createElement('span');
                    name.textContent = cat.name;
                    
                    groupHeader.appendChild(icon);
                    groupHeader.appendChild(name);
                    groupDiv.appendChild(groupHeader);
                    
                    // 获取该分类下的子分类
                    const subCategories = data.sub.filter(sub => sub.category === cat.id);
                    
                    const itemsDiv = document.createElement('div');
                    itemsDiv.className = 'sidebar-group-items';
                    
                    subCategories.forEach(sub => {
                        const item = document.createElement('div');
                        item.className = 'sidebar-item' + (currentCategory === sub.name ? ' active' : '');
                        item.textContent = sub.name;
                        item.dataset.category = sub.name;
                        item.onclick = function() {
                            selectCategory(sub.name);
                        };
                        itemsDiv.appendChild(item);
                    });
                    
                    groupDiv.appendChild(itemsDiv);
                    container.appendChild(groupDiv);
                });
            } else {
                console.error('渲染侧边栏失败：数据格式不正确', data);
            }
            
            // 绑定全部风格按钮事件
            const sidebarAllBtn = document.getElementById('sidebar-all-btn');
            sidebarAllBtn.onclick = function() {
                selectCategory('全部');
            };
        }
        
        // 更新全部风格按钮状态
        function updateAllStylesBtn(btn) {
            document.querySelectorAll('.category-item').forEach(item => {
                item.classList.remove('active');
            });
            document.querySelectorAll('.all-styles-btn').forEach(b => {
                b.classList.remove('active');
            });
            
            if (currentCategory === '全部') {
                btn.classList.add('active');
            } else {
                // 高亮当前选中的分类
                document.querySelectorAll('.category-item').forEach(item => {
                    if (item.textContent === currentCategory) {
                        item.classList.add('active');
                    }
                });
            }
        }
        
        // 选择分类
        function selectCategory(category) {
            currentCategory = category;
            currentPage = 1;
            
            // 更新当前分类标题
            document.getElementById('current-category-title').textContent = category;
            
            // 关闭下拉菜单
            document.getElementById('category-dropdown-menu').classList.remove('show');
            
            // 同步更新侧边栏状态
            updateSidebarActiveState();
            
            // 同步更新下拉面板状态
            updateDropdownActiveState();
            
            // 重新加载歌单
            loadPlaylists();
        }
        
        // 更新侧边栏激活状态
        function updateSidebarActiveState() {
            // 更新全部风格按钮
            const sidebarAllBtn = document.getElementById('sidebar-all-btn');
            if (currentCategory === '全部') {
                sidebarAllBtn.classList.add('active');
            } else {
                sidebarAllBtn.classList.remove('active');
            }
            
            // 更新分类项
            document.querySelectorAll('.sidebar-item').forEach(item => {
                item.classList.remove('active');
                if (item.dataset.category === currentCategory) {
                    item.classList.add('active');
                }
            });
        }
        
        // 更新下拉面板激活状态
        function updateDropdownActiveState() {
            // 更新全部风格按钮
            document.querySelectorAll('.all-styles-btn').forEach(btn => {
                btn.classList.remove('active');
                if (currentCategory === '全部') {
                    btn.classList.add('active');
                }
            });
            
            // 更新分类项
            document.querySelectorAll('.category-item').forEach(item => {
                item.classList.remove('active');
                if (item.textContent === currentCategory) {
                    item.classList.add('active');
                }
            });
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
                
                // 添加分类参数
                if (currentCategory && currentCategory !== '全部') {
                    params.append('cat', currentCategory);
                }
                
                const apiUrl = 'http://localhost:3000/top/playlist?' + params.toString();
                console.log('请求歌单URL:', apiUrl);
                
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('歌单接口返回数据:', data);
                
                if (data.code === 200) {
                    const playlists = data.playlists;
                    totalPlaylists = data.total || 0;
                    
                    if (playlists && playlists.length > 0) {
                        renderPlaylists(playlists);
                        renderPagination();
                    } else {
                        await loadPlaylistsBackup();
                    }
                } else {
                    await loadPlaylistsBackup();
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                await loadPlaylistsBackup();
            }
        }
        
        // 备用加载歌单方法
        async function loadPlaylistsBackup() {
            const container = document.getElementById('playlist-grid');
            
            try {
                const backupUrls = [
                    'http://localhost:3000/top/playlist?limit=' + limit + '&order=' + currentOrder,
                    'http://localhost:3000/personalized?limit=' + limit,
                    'http://localhost:3000/top/playlist/highquality?limit=' + limit
                ];
                
                for (let apiUrl of backupUrls) {
                    try {
                        const response = await fetch(apiUrl);
                        const data = await response.json();
                        
                        if (data.code === 200) {
                            const playlists = data.playlists || data.result;
                            if (playlists && playlists.length > 0) {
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
                
                container.innerHTML = '<div class="no-results"><h3>暂无歌单</h3><p>该分类下暂时没有歌单，请尝试其他分类</p></div>';
                document.getElementById('pagination').innerHTML = '';
            } catch (error) {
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
                
                let coverUrl = playlist.coverImgUrl || playlist.picUrl || playlist.cover;
                if (!coverUrl) {
                    coverUrl = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgZmlsbD0iI2YwZjBmMCIvPjx0ZXh0IHg9IjUwJSIgeT0iNTAlIiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iNDAiIGZpbGw9IiM5OTkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGR5PSIuM2VtIj7wn5OlPC90ZXh0Pjwvc3ZnPg==';
                }
                
                if (coverUrl && coverUrl.includes('music.126.net')) {
                    coverUrl = coverUrl.replace(/\?param=\d+y\d+/, '') + '?param=300y300';
                }
                
                const playCount = formatCount(playlist.playCount || 0);
                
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
            
            const pageInfo = document.createElement('span');
            pageInfo.style.color = '#666';
            pageInfo.style.fontSize = '14px';
            pageInfo.textContent = '第 ' + currentPage + ' 页 / 共 ' + totalPages + ' 页';
            container.appendChild(pageInfo);
            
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
