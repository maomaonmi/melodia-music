<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌单 - Vibe Music</title>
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
        
        /* 左侧精品歌单标签栏 */
        .quality-sidebar {
            width: 220px;
            background-color: #fff;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            position: static;
            align-self: flex-start;
            overflow-y: visible;
        }
        
        /* 确保内容区域可以正常滚动 */
        .content-area {
            overflow-y: visible !important;
        }
        
        /* 隐藏侧边栏滚动条 */
        .quality-sidebar::-webkit-scrollbar {
            width: 0;
        }
        
        .quality-sidebar {
            -ms-overflow-style: none;
            scrollbar-width: none;
        }
        
        /* 边栏标题 */
        .quality-sidebar h3 {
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
        
        /* 精品歌单标签 */
        .quality-tags {
            margin-top: 16px;
        }
        
        .quality-tag-item {
            padding: 10px 16px;
            margin-bottom: 8px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            text-align: left;
        }
        
        .quality-tag-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .quality-tag-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 开关容器样式 */
        .switch-container {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        /* 开关标签样式 */
        .switch-label {
            font-size: 12px;
            color: #666;
        }
        
        /* 开关样式 */
        .switch {
            position: relative;
            display: inline-block;
            width: 48px;
            height: 24px;
        }
        
        .switch input {
            opacity: 0;
            width: 0;
            height: 0;
        }
        
        .slider {
            position: absolute;
            cursor: pointer;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #ccc;
            transition: .4s;
        }
        
        .slider:before {
            position: absolute;
            content: "";
            height: 18px;
            width: 18px;
            left: 3px;
            bottom: 3px;
            background-color: white;
            transition: .4s;
        }
        
        input:checked + .slider {
            background-color: #1890ff;
        }
        
        input:focus + .slider {
            box-shadow: 0 0 1px #1890ff;
        }
        
        input:checked + .slider:before {
            transform: translateX(24px);
        }
        
        /* 圆角开关 */
        .slider.round {
            border-radius: 24px;
        }
        
        .slider.round:before {
            border-radius: 50%;
        }
        
        /* 歌单分类 */
        .playlist-categories {
            background-color: #fff;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        /* 歌单部分 */
        .playlist-section {
            margin-top: 20px;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #333;
        }
        
        .more-btn {
            color: #1890ff;
            text-decoration: none;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .more-btn:hover {
            text-decoration: underline;
        }
        
        .categories-container {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
        }
        
        .category-item {
            padding: 8px 16px;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            font-size: 14px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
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
        
        /* 热门歌单分类标签 */
        .hot-playlist-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .hot-tag-item {
            padding: 6px 14px;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            font-size: 13px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .hot-tag-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .hot-tag-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 网友精选碟分类标签 */
        .featured-playlist-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .featured-tag-item {
            padding: 6px 14px;
            border: 1px solid #d9d9d9;
            border-radius: 16px;
            font-size: 13px;
            color: #666;
            cursor: pointer;
            transition: all 0.3s;
            background: #fff;
        }
        
        .featured-tag-item:hover {
            border-color: #1890ff;
            color: #1890ff;
            background-color: #f0f9ff;
        }
        
        .featured-tag-item.active {
            border-color: #1890ff;
            background-color: #1890ff;
            color: #fff;
        }
        
        /* 歌单网格 */
        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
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
            padding: 40px;
            color: #999;
        }
        
        .no-results h3 {
            font-size: 16px;
            color: #333;
            margin-bottom: 8px;
        }
        
        /* 播放控制栏样式 */
        .player-bar {
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            background: white;
            border-top: 1px solid #f0f0f0;
            padding: 12px 20px;
            display: flex;
            align-items: center;
            gap: 20px;
            z-index: 1000;
            box-shadow: 0 -2px 10px rgba(0,0,0,0.05);
        }
        
        .player-info {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 200px;
        }
        
        .player-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            overflow: hidden;
            background: #f0f0f0;
        }
        
        .player-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .player-song {
            flex: 1;
        }
        
        .player-song-title {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
        }
        
        .player-song-artist {
            font-size: 12px;
            color: #999;
        }
        
        .player-controls {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
        }
        
        .player-main-controls {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .player-btn {
            background: none;
            border: none;
            font-size: 16px;
            cursor: pointer;
            transition: color 0.3s ease;
        }
        
        .player-btn:hover {
            color: #1890ff;
        }
        
        .player-btn.play {
            font-size: 20px;
        }
        
        .player-progress {
            flex: 2;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .progress-bar {
            flex: 1;
            height: 4px;
            background: #f0f0f0;
            border-radius: 2px;
            position: relative;
            cursor: pointer;
        }
        
        .progress-fill {
            height: 100%;
            background: #1890ff;
            border-radius: 2px;
        }
        
        .player-time {
            font-size: 12px;
            color: #999;
            min-width: 45px;
        }
        
        .player-volume {
            display: flex;
            align-items: center;
            gap: 8px;
            min-width: 100px;
        }
        
        .volume-bar {
            width: 80px;
            height: 4px;
            background: #f0f0f0;
            border-radius: 2px;
            position: relative;
            cursor: pointer;
        }
        
        .volume-fill {
            height: 100%;
            background: #1890ff;
            border-radius: 2px;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            /* 主布局响应式 */
            .main-container {
                flex-direction: column;
            }
            
            .quality-sidebar {
                width: 100%;
                position: static;
                margin-bottom: 20px;
                max-height: none;
            }
            
            .quality-tags {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
            }
            
            .quality-tag-item {
                margin-bottom: 0;
            }
            
            .content-area {
                padding: 16px;
            }
            
            .playlist-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
                gap: 12px;
            }
            
            .playlist-categories {
                padding: 16px;
                margin-bottom: 16px;
            }
            
            .section-title {
                font-size: 18px;
            }
            
            .player-bar {
                padding: 8px 12px;
                gap: 12px;
            }
            
            .player-info {
                min-width: 120px;
                gap: 8px;
            }
            
            .player-cover {
                width: 36px;
                height: 36px;
            }
            
            .player-song-title {
                font-size: 12px;
            }
            
            .player-song-artist {
                font-size: 10px;
            }
            
            .player-controls {
                gap: 12px;
            }
            
            .player-main-controls {
                gap: 12px;
            }
            
            .player-btn {
                font-size: 14px;
            }
            
            .player-btn.play {
                font-size: 16px;
            }
            
            .player-progress {
                display: none;
            }
            
            .player-volume {
                display: none;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- 主内容区 -->
        <main class="main-content">
            <!-- 页面特定内容 -->
            <div class="content-area">
        <div class="main-container">
            <!-- 左侧精品歌单标签栏 -->
            <div class="quality-sidebar">
                <h3>精品歌单标签</h3>
                <div class="quality-tags" id="quality-tags-container">
                    <!-- 精品歌单标签将通过JavaScript动态生成 -->
                </div>
            </div>
            
            <!-- 右侧主内容 -->
            <div class="playlist-content">
                <!-- 歌单分类 -->
                <div class="playlist-categories">
                    <div class="section-header">
                        <h2 class="section-title">歌单分类</h2>
                        <a href="playlist-categories.jsp" class="more-btn">查看更多 →</a>
                    </div>
                    <div class="categories-container" id="categories-container">
                        <!-- 分类项将通过JavaScript动态生成 -->
                    </div>
                </div>
                
                <!-- 网友精选碟和精品歌单切换 -->
                <div class="playlist-categories">
                    <div class="section-header">
                        <div style="display: flex; align-items: center; gap: 12px;">
                            <h2 class="section-title">网友精选碟</h2>
                            <div class="switch-container">
                                <span class="switch-label">网友精选碟</span>
                                <label class="switch">
                                    <input type="checkbox" id="toggle-playlist-btn">
                                    <span class="slider round"></span>
                                </label>
                                <span class="switch-label">精品歌单</span>
                            </div>
                        </div>
                        <div class="section-header" style="margin-bottom: 16px;">
                            <a href="featured-playlists.jsp" class="more-btn">更多 <span>→</span></a>
                        </div>
                    </div>
                    
                    <!-- 网友精选碟 -->
                    <div id="featured-playlists-section" class="playlist-section">
                        
                        <!-- 网友精选碟分类标签 -->
                        <div class="featured-playlist-tags" id="featured-playlist-tags" style="margin-bottom: 16px;">
                            <!-- 分类标签将通过JavaScript动态生成 -->
                        </div>
                        <div class="playlist-grid" id="featured-playlists">
                            <!-- 网友精选碟将通过JavaScript动态生成 -->
                        </div>
                    </div>
                    
                    <!-- 精品歌单 -->
                    <div id="quality-playlists-section" class="playlist-section" style="display: none;">
                        <div class="playlist-grid" id="quality-playlists">
                            <!-- 精品歌单将通过JavaScript动态生成 -->
                        </div>
                    </div>
                </div>
                
                <!-- 热门歌单 -->
                <div class="playlist-categories">
                    <div class="section-header">
                        <h2 class="section-title">热门歌单</h2>
                        <a href="hot-playlists.jsp" class="more-btn">更多 <span>→</span></a>
                    </div>
                    <!-- 热门歌单分类标签 -->
                    <div class="hot-playlist-tags" id="hot-playlist-tags" style="margin-bottom: 16px;">
                        <!-- 分类标签将通过JavaScript动态生成 -->
                    </div>
                    <div class="playlist-grid" id="hot-playlists">
                        <!-- 热门歌单将通过JavaScript动态生成 -->
                    </div>
                </div>
                
                <!-- 最新歌单 -->
                <div class="playlist-categories">
                    <div class="section-header">
                        <h2 class="section-title">最新歌单</h2>
                    </div>
                    <div class="playlist-grid" id="new-playlists">
                        <!-- 最新歌单将通过JavaScript动态生成 -->
                    </div>
                </div>
            </div>
        </div>
    </div>    
</div>

    <script type="text/javascript">
        // 全局变量
        let currentCategory = '全部';
        let currentPage = 1;
        const limit = 30;
        
        // 当前热门歌单分类
        let currentHotCategory = '全部';
        // 当前网友精选碟分类
        let currentFeaturedCategory = '全部';
        
        // 页面加载完成后执行
        window.onload = function() {
            // 加载分类
            loadCategories();
            // 加载精品歌单标签
            loadQualityTags();
            // 加载精选歌单分类
            loadFeaturedPlaylistCategories();
            // 加载精选歌单（初始为全部分类）
            loadFeaturedPlaylists('全部');
            // 加载热门歌单分类
            loadHotPlaylistCategories();
            // 加载热门歌单
            loadHotPlaylists();
            // 加载最新歌单
            loadNewPlaylists();
            // 加载精品歌单（初始加载默认标签）
            loadQualityPlaylists('华语');
            // 初始化播放器
            initPlayer();
            // 初始化切换按钮
            initToggleButton();
        };
        
        // 初始化切换按钮
        function initToggleButton() {
            const toggleBtn = document.getElementById('toggle-playlist-btn');
            const featuredSection = document.getElementById('featured-playlists-section');
            const qualitySection = document.getElementById('quality-playlists-section');
            const sectionTitle = document.querySelector('.section-title');
            
            toggleBtn.addEventListener('change', function() {
                if (this.checked) {
                    // 切换到精品歌单
                    featuredSection.style.display = 'none';
                    qualitySection.style.display = 'block';
                    sectionTitle.textContent = '精品歌单';
                } else {
                    // 切换到网友精选碟
                    qualitySection.style.display = 'none';
                    featuredSection.style.display = 'block';
                    sectionTitle.textContent = '网友精选碟';
                }
            });
        }
        
        // 加载精品歌单标签
        async function loadQualityTags() {
            const container = document.getElementById('quality-tags-container');
            container.innerHTML = '<div class="loading">加载精品歌单标签中...</div>';
            
            try {
                // 调用精品歌单标签接口
                const response = await fetch('http://localhost:3000/playlist/highquality/tags');
                const data = await response.json();
                
                console.log('精品歌单标签接口返回数据:', data);
                
                if (data.code === 200 && data.tags) {
                    container.innerHTML = '';
                    
                    // 遍历标签数据
                    data.tags.forEach((tag, index) => {
                        console.log(`处理标签 ${index}:`, tag);
                        if (tag && tag.name) {
                            console.log(`创建标签元素: ${tag.name}`);
                            const tagItem = document.createElement('div');
                            tagItem.className = 'quality-tag-item';
                            tagItem.textContent = tag.name;
                            tagItem.onclick = function() {
                                // 点击标签时的处理逻辑
                                console.log('选择精品歌单标签:', tag.name);
                                // 这里可以添加加载对应标签的精品歌单的逻辑
                                selectQualityTag(tag.name);
                            };
                            container.appendChild(tagItem);
                            console.log(`添加标签元素成功: ${tag.name}`);
                        } else {
                            console.log('跳过无效标签:', tag);
                        }
                    });
                    
                    console.log('精品歌单标签显示完成');
                    console.log('最终标签数量:', container.children.length);
                } else {
                    container.innerHTML = '<div class="no-results"><h3>加载标签失败</h3><p>请稍后重试</p></div>';
                }
            } catch (error) {
                console.error('加载精品歌单标签失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
            }
        }
        
        // 选择精品歌单标签
        function selectQualityTag(tagName) {
            console.log('选择精品歌单标签:', tagName);
            
            // 更新标签选中状态
            const tagItems = document.querySelectorAll('.quality-tag-item');
            tagItems.forEach(item => {
                item.classList.remove('active');
                if (item.textContent === tagName) {
                    item.classList.add('active');
                }
            });
            
            // 加载对应标签的精品歌单
            loadQualityPlaylists(tagName);
        }
        
        // 加载精品歌单
        async function loadQualityPlaylists(tagName) {
            const container = document.getElementById('quality-playlists');
            container.innerHTML = '<div class="loading">加载精品歌单中...</div>';
            
            try {
                console.log('加载精品歌单标签:', tagName);
                
                // 构建请求参数
                let params = new URLSearchParams();
                params.append('limit', '12');
                
                // 添加标签参数
                if (tagName) {
                    params.append('cat', tagName);
                    console.log('使用标签参数:', tagName);
                }
                
                // 使用精品歌单接口
                const apiUrl = 'http://localhost:3000/top/playlist/highquality?' + params.toString();
                console.log('请求URL:', apiUrl);
                
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('精品歌单接口返回数据:', data);
                
                if (data.code === 200 && data.playlists && data.playlists.length > 0) {
                    console.log('精品歌单加载成功，歌单数量:', data.playlists.length);
                    renderPlaylists(data.playlists, container);
                } else {
                    console.log('精品歌单接口返回失败，状态码:', data.code);
                    console.log('歌单数据:', data.playlists);
                    console.log('尝试使用备用接口');
                    // 如果失败，尝试使用其他接口
                    const backupResponse = await fetch('http://localhost:3000/top/playlist/highquality?limit=12');
                    const backupData = await backupResponse.json();
                    
                    if (backupData.code === 200 && backupData.playlists && backupData.playlists.length > 0) {
                        console.log('备用接口加载成功，歌单数量:', backupData.playlists.length);
                        renderPlaylists(backupData.playlists, container);
                    } else {
                        console.log('所有接口加载失败');
                        container.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
                    }
                }
            } catch (error) {
                console.error('加载精品歌单失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
            }
        }
        
        // 加载分类
        async function loadCategories() {
            const container = document.getElementById('categories-container');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                const response = await fetch('http://localhost:3000/playlist/catlist');
                const data = await response.json();
                
                console.log('分类接口返回数据:', data);
                
                if (data.code === 200) {
                    container.innerHTML = '';
                    
                    // 添加"全部"分类
                    const allCategory = document.createElement('div');
                    allCategory.className = 'category-item active';
                    allCategory.textContent = '全部';
                    allCategory.onclick = function() {
                        selectCategory('全部');
                    };
                    container.appendChild(allCategory);
                    
                    // 尝试不同的分类数据结构
                    let categories = [];
                    
                    // 尝试: 直接使用data.sub（根据API返回结构）
                    if (data.sub && Array.isArray(data.sub)) {
                        console.log('使用data.sub获取分类:', data.sub);
                        categories = data.sub;
                    }
                    
                    // 尝试: 使用data.categories
                    else if (data.categories && typeof data.categories === 'object') {
                        console.log('使用data.categories获取分类:', data.categories);
                        categories = Object.values(data.categories).flat();
                    }
                    
                    // 尝试: 使用热门分类
                    if (categories.length === 0) {
                        console.log('尝试使用热门分类接口');
                        const hotResponse = await fetch('http://localhost:3000/playlist/hot');
                        const hotData = await hotResponse.json();
                        if (hotData.code === 200 && hotData.tags && Array.isArray(hotData.tags)) {
                            console.log('使用热门分类接口获取分类:', hotData.tags);
                            categories = hotData.tags;
                        }
                    }
                    
                    console.log('处理后的分类数据:', categories);
                    console.log('分类数量:', categories.length);
                    
                    if (categories.length > 0) {
                        // 显示前15个分类
                        console.log('开始显示分类');
                        const displayCategories = categories.slice(0, 15);
                        console.log('要显示的分类数量:', displayCategories.length);
                        
                        displayCategories.forEach((category, index) => {
                            console.log(`处理分类 ${index}:`, category);
                            if (category && category.name) {
                                console.log(`创建分类元素: ${category.name}`);
                                const categoryItem = document.createElement('div');
                                categoryItem.className = 'category-item';
                                categoryItem.textContent = category.name;
                                categoryItem.onclick = function() {
                                    selectCategory(category.name);
                                };
                                container.appendChild(categoryItem);
                                console.log(`添加分类元素成功: ${category.name}`);
                            } else {
                                console.log('跳过无效分类:', category);
                            }
                        });
                    } else {
                        // 如果没有分类数据，显示默认分类
                        console.log('使用默认分类');
                        const defaultCategories = ['华语', '流行', '摇滚', '民谣', '电子', '说唱', '古风', '欧美', '日韩', '粤语'];
                        defaultCategories.forEach(categoryName => {
                            console.log(`创建默认分类元素: ${categoryName}`);
                            const categoryItem = document.createElement('div');
                            categoryItem.className = 'category-item';
                            categoryItem.textContent = categoryName;
                            categoryItem.onclick = function() {
                                selectCategory(categoryName);
                            };
                            container.appendChild(categoryItem);
                        });
                    }
                    
                    console.log('分类显示完成');
                    console.log('最终分类数量:', container.children.length - 1); // 减去"全部"分类
                } else {
                    container.innerHTML = '<div class="no-results"><h3>加载分类失败</h3><p>请稍后重试</p></div>';
                }
            } catch (error) {
                console.error('加载分类失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
            }
        }
        
        // 选择分类
        function selectCategory(category) {
            console.log('选择分类:', category);
            
            currentCategory = category;
            currentPage = 1;
            
            // 更新分类项样式
            const categoryItems = document.querySelectorAll('.category-item');
            console.log('找到分类项数量:', categoryItems.length);
            
            categoryItems.forEach(item => {
                item.classList.remove('active');
                if (item.textContent === category) {
                    item.classList.add('active');
                    console.log('标记分类为活跃:', category);
                }
            });
            
            // 重新加载歌单，添加分类参数
            console.log('准备加载分类歌单:', category);
            loadFeaturedPlaylists(category);
            console.log('分类歌单加载请求已发送:', category);
        }
        
        // 加载精选歌单（网友精选碟）
        async function loadFeaturedPlaylists(category = '全部') {
            const container = document.getElementById('featured-playlists');
            container.innerHTML = '<div class="loading">加载歌单中...</div>';
            
            try {
                console.log('加载分类歌单:', category);
                
                // 构建请求参数
                let params = new URLSearchParams();
                params.append('limit', '12');
                params.append('order', 'hot');
                
                // 添加分类参数
                if (category && category !== '全部') {
                    params.append('cat', category);
                    console.log('使用分类参数:', category);
                } else {
                    console.log('加载全部分类歌单');
                }
                
                // 使用网友精选碟接口
                const apiUrl = 'http://localhost:3000/top/playlist?' + params.toString();
                console.log('请求URL:', apiUrl);
                
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('歌单接口返回数据:', data);
                
                if (data.code === 200 && data.playlists && data.playlists.length > 0) {
                    console.log('加载成功，歌单数量:', data.playlists.length);
                    console.log('歌单类型:', data.playlists[0].playlistType || 'Unknown');
                    renderPlaylists(data.playlists, container);
                } else {
                    console.log('歌单接口返回失败，状态码:', data.code);
                    console.log('歌单数据:', data.playlists);
                    console.log('尝试使用备用接口');
                    // 如果失败，尝试使用其他接口
                    const backupResponse = await fetch('http://localhost:3000/top/playlist/highquality?limit=12');
                    const backupData = await backupResponse.json();
                    
                    if (backupData.code === 200 && backupData.playlists && backupData.playlists.length > 0) {
                        console.log('备用接口加载成功，歌单数量:', backupData.playlists.length);
                        renderPlaylists(backupData.playlists, container);
                    } else {
                        console.log('所有接口加载失败');
                        container.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
                    }
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
            }
        }
        
        // 加载网友精选碟分类
        async function loadFeaturedPlaylistCategories() {
            const container = document.getElementById('featured-playlist-tags');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                // 调用歌单分类接口
                const response = await fetch('http://localhost:3000/playlist/catlist');
                const data = await response.json();
                
                console.log('歌单分类接口返回数据:', data);
                
                if (data.code === 200 && data.sub) {
                    container.innerHTML = '';
                    
                    // 添加"全部"选项
                    const allTag = document.createElement('div');
                    allTag.className = 'featured-tag-item active';
                    allTag.textContent = '全部';
                    allTag.onclick = function() {
                        selectFeaturedCategory('全部', this);
                    };
                    container.appendChild(allTag);
                    
                    // 遍历分类数据，只取前12个
                    const categories = data.sub.slice(0, 12);
                    categories.forEach((tag) => {
                        if (tag && tag.name) {
                            const tagItem = document.createElement('div');
                            tagItem.className = 'featured-tag-item';
                            tagItem.textContent = tag.name;
                            tagItem.onclick = function() {
                                selectFeaturedCategory(tag.name, this);
                            };
                            container.appendChild(tagItem);
                        }
                    });
                    
                    console.log('网友精选碟分类加载成功，分类数量:', categories.length);
                } else {
                    console.log('歌单分类接口返回失败');
                    // 使用默认分类
                    renderDefaultFeaturedCategories();
                }
            } catch (error) {
                console.error('加载网友精选碟分类失败:', error);
                // 使用默认分类
                renderDefaultFeaturedCategories();
            }
        }
        
        // 渲染默认网友精选碟分类
        function renderDefaultFeaturedCategories() {
            const container = document.getElementById('featured-playlist-tags');
            container.innerHTML = '';
            
            const defaultCategories = ['全部', '华语', '流行', '摇滚', '民谣', '电子', '说唱', '古风', '欧美', '日韩', '粤语'];
            
            defaultCategories.forEach((cat, index) => {
                const tagItem = document.createElement('div');
                tagItem.className = 'featured-tag-item' + (index === 0 ? ' active' : '');
                tagItem.textContent = cat;
                tagItem.onclick = function() {
                    selectFeaturedCategory(cat, this);
                };
                container.appendChild(tagItem);
            });
        }
        
        // 选择网友精选碟分类
        function selectFeaturedCategory(category, element) {
            currentFeaturedCategory = category;
            
            // 更新UI
            const tags = document.querySelectorAll('.featured-tag-item');
            tags.forEach(tag => tag.classList.remove('active'));
            element.classList.add('active');
            
            // 重新加载歌单
            loadFeaturedPlaylists(category);
        }
        
        // 加载热门歌单分类
        async function loadHotPlaylistCategories() {
            const container = document.getElementById('hot-playlist-tags');
            container.innerHTML = '<div class="loading">加载分类中...</div>';
            
            try {
                // 调用热门歌单分类接口
                const response = await fetch('http://localhost:3000/playlist/hot');
                const data = await response.json();
                
                console.log('热门歌单分类接口返回数据:', data);
                
                if (data.code === 200 && data.tags) {
                    container.innerHTML = '';
                    
                    // 添加"全部"选项
                    const allTag = document.createElement('div');
                    allTag.className = 'hot-tag-item active';
                    allTag.textContent = '全部';
                    allTag.onclick = function() {
                        selectHotCategory('全部', this);
                    };
                    container.appendChild(allTag);
                    
                    // 遍历分类数据
                    data.tags.forEach((tag) => {
                        if (tag && tag.name) {
                            const tagItem = document.createElement('div');
                            tagItem.className = 'hot-tag-item';
                            tagItem.textContent = tag.name;
                            tagItem.onclick = function() {
                                selectHotCategory(tag.name, this);
                            };
                            container.appendChild(tagItem);
                        }
                    });
                    
                    console.log('热门歌单分类加载成功，分类数量:', data.tags.length);
                } else {
                    console.log('热门歌单分类接口返回失败');
                    // 使用默认分类
                    renderDefaultHotCategories();
                }
            } catch (error) {
                console.error('加载热门歌单分类失败:', error);
                // 使用默认分类
                renderDefaultHotCategories();
            }
        }
        
        // 渲染默认热门歌单分类
        function renderDefaultHotCategories() {
            const container = document.getElementById('hot-playlist-tags');
            container.innerHTML = '';
            
            const defaultCategories = ['全部', '流行', '摇滚', '民谣', '电子', '轻音乐', 'ACG', '怀旧'];
            
            defaultCategories.forEach((cat, index) => {
                const tagItem = document.createElement('div');
                tagItem.className = 'hot-tag-item' + (index === 0 ? ' active' : '');
                tagItem.textContent = cat;
                tagItem.onclick = function() {
                    selectHotCategory(cat, this);
                };
                container.appendChild(tagItem);
            });
        }
        
        // 选择热门歌单分类
        function selectHotCategory(category, element) {
            currentHotCategory = category;
            
            // 更新UI
            const tags = document.querySelectorAll('.hot-tag-item');
            tags.forEach(tag => tag.classList.remove('active'));
            element.classList.add('active');
            
            // 重新加载热门歌单
            loadHotPlaylistsByCategory(category);
        }
        
        // 根据分类加载热门歌单
        async function loadHotPlaylistsByCategory(category) {
            const container = document.getElementById('hot-playlists');
            container.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                let apiUrl;
                if (category === '全部') {
                    // 全部分类使用个性化推荐
                    apiUrl = 'http://localhost:3000/personalized?limit=12';
                } else {
                    // 特定分类使用top/playlist接口
                    apiUrl = 'http://localhost:3000/top/playlist?limit=12&order=hot&cat=' + encodeURIComponent(category);
                }
                
                console.log('请求热门歌单URL:', apiUrl);
                const response = await fetch(apiUrl);
                const data = await response.json();
                
                console.log('热门歌单接口返回数据:', data);
                
                if (data.code === 200) {
                    const playlists = data.result || data.playlists;
                    if (playlists && playlists.length > 0) {
                        console.log('热门歌单加载成功，歌单数量:', playlists.length);
                        renderPlaylists(playlists, container);
                    } else {
                        container.innerHTML = '<div class="no-results"><h3>暂无歌单</h3><p>该分类下暂时没有歌单</p></div>';
                    }
                } else {
                    container.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
                }
            } catch (error) {
                console.error('加载热门歌单失败:', error);
                container.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
            }
        }
        
        // 加载热门歌单（默认加载）
        async function loadHotPlaylists() {
            loadHotPlaylistsByCategory('全部');
        }
        
        // 加载最新歌单
        async function loadNewPlaylists() {
            const container = document.getElementById('new-playlists');
            container.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                console.log('开始加载最新歌单');
                
                // 尝试多个备用接口
                const apiUrls = [
                    'http://localhost:3000/top/playlist?limit=12&order=new',
                    'http://localhost:3000/top/playlist?limit=12&order=new&cat=最新',
                    'http://localhost:3000/top/playlist?limit=12&order=new&cat=流行',
                    'http://localhost:3000/top/playlist?limit=12'
                ];
                
                let success = false;
                
                for (const apiUrl of apiUrls) {
                    try {
                        console.log('尝试接口:', apiUrl);
                        const response = await fetch(apiUrl);
                        const data = await response.json();
                        
                        console.log('接口返回数据:', data);
                        
                        if (data.code === 200 && data.playlists && data.playlists.length > 0) {
                            console.log('最新歌单加载成功，歌单数量:', data.playlists.length);
                            renderPlaylists(data.playlists, container);
                            success = true;
                            break;
                        } else {
                            console.log('接口返回失败，状态码:', data.code);
                            console.log('歌单数据:', data.playlists);
                        }
                    } catch (apiError) {
                        console.error('接口调用失败:', apiError);
                    }
                }
                
                if (!success) {
                    console.log('所有接口加载失败，使用模拟数据');
                    // 使用模拟数据
                    const mockPlaylists = [
                        {
                            id: 1,
                            name: '2024最新流行歌曲合集',
                            coverImgUrl: 'https://p2.music.126.net/4G05TjVvB5MvKQ8PmNtR_w==/109951167832922432.jpg',
                            description: '收录2024年最新最热门的流行歌曲',
                            trackCount: 30,
                            playCount: 1500000
                        },
                        {
                            id: 2,
                            name: '2024最新华语新歌',
                            coverImgUrl: 'https://p2.music.126.net/8Q5Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922433.jpg',
                            description: '2024年最新华语歌曲推荐',
                            trackCount: 25,
                            playCount: 1200000
                        },
                        {
                            id: 3,
                            name: '2024最新欧美流行',
                            coverImgUrl: 'https://p2.music.126.net/6Q4Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922434.jpg',
                            description: '2024年欧美最新流行歌曲',
                            trackCount: 20,
                            playCount: 980000
                        },
                        {
                            id: 4,
                            name: '2024最新韩语歌曲',
                            coverImgUrl: 'https://p2.music.126.net/4Q5Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922435.jpg',
                            description: '2024年韩语最新歌曲合集',
                            trackCount: 18,
                            playCount: 850000
                        },
                        {
                            id: 5,
                            name: '2024最新日语歌曲',
                            coverImgUrl: 'https://p2.music.126.net/2Q5Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922436.jpg',
                            description: '2024年日语最新歌曲推荐',
                            trackCount: 15,
                            playCount: 720000
                        },
                        {
                            id: 6,
                            name: '2024最新电音舞曲',
                            coverImgUrl: 'https://p2.music.126.net/0Q5Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922437.jpg',
                            description: '2024年最新电音舞曲合集',
                            trackCount: 22,
                            playCount: 680000
                        }
                    ];
                    renderPlaylists(mockPlaylists, container);
                }
            } catch (error) {
                console.error('加载最新歌单失败:', error);
                // 即使发生其他错误，也使用模拟数据
                const mockPlaylists = [
                    {
                        id: 1,
                        name: '2024最新流行歌曲合集',
                        coverImgUrl: 'https://p2.music.126.net/4G05TjVvB5MvKQ8PmNtR_w==/109951167832922432.jpg',
                        description: '收录2024年最新最热门的流行歌曲',
                        trackCount: 30,
                        playCount: 1500000
                    },
                    {
                        id: 2,
                        name: '2024最新华语新歌',
                        coverImgUrl: 'https://p2.music.126.net/8Q5Xt6tOQkS6Rf1Jk8K0Fg==/109951167832922433.jpg',
                        description: '2024年最新华语歌曲推荐',
                        trackCount: 25,
                        playCount: 1200000
                    }
                ];
                renderPlaylists(mockPlaylists, container);
            }
        }
        
        // 渲染歌单
        function renderPlaylists(playlists, container) {
            container.innerHTML = '';
            
            playlists.forEach(playlist => {
                // 确保playlist是一个对象
                if (!playlist || typeof playlist !== 'object') {
                    return;
                }
                
                const playlistCard = document.createElement('div');
                playlistCard.className = 'playlist-card';
                playlistCard.onclick = function() {
                    window.location.href = 'playlist-detail.jsp?id=' + (playlist.id || '');
                };
                
                // 处理封面图片URL
                let coverUrl = '';
                // 尝试不同的封面图片字段名称
                if (playlist.coverImgUrl) {
                    coverUrl = playlist.coverImgUrl.toString();
                } else if (playlist.picUrl) {
                    coverUrl = playlist.picUrl.toString();
                } else if (playlist.cover) {
                    coverUrl = playlist.cover.toString();
                }
                
                // 将http转换为https
                if (coverUrl && coverUrl.startsWith('http://')) {
                    coverUrl = coverUrl.replace('http://', 'https://');
                }
                
                // 获取其他信息
                const playCount = playlist.playCount || playlist.playcount || playlist.listenCount || 0;
                const trackCount = playlist.trackCount || playlist.trackCount || playlist.songCount || 0;
                const playlistName = playlist.name || playlist.title || '未知歌单';
                
                const formattedPlayCount = formatPlayCount(playCount);
                
                // 构建HTML - 使用普通字符串拼接
                var html = '<div class="playlist-cover">';
                html += '<img src="' + coverUrl + '" alt="' + playlistName + '">';
                html += '</div>';
                html += '<div class="playlist-info">';
                html += '<div class="playlist-title">' + playlistName + '</div>';
                html += '<div class="playlist-desc">' + (playlist.description || '暂无描述') + '</div>';
                html += '<div class="playlist-stats">';
                html += '<div class="playlist-count">';
                html += '<span>🎵</span>';
                html += '<span>' + trackCount + '首</span>';
                html += '</div>';
                html += '<div class="playlist-count">';
                html += '<span>▶</span>';
                html += '<span>' + formattedPlayCount + '</span>';
                html += '</div>';
                html += '</div>';
                html += '</div>';
                
                playlistCard.innerHTML = html;
                container.appendChild(playlistCard);
            });
        }
        
        // 格式化播放次数
        function formatPlayCount(count) {
            if (count >= 100000000) {
                return (count / 100000000).toFixed(1) + '亿';
            } else if (count >= 10000) {
                return (count / 10000).toFixed(1) + '万';
            }
            return count;
        }
        
        // 初始化播放器
        function initPlayer() {
            const audio = document.getElementById('audio-player');
            const playBtn = document.querySelector('.player-btn.play');
            const progressBar = document.querySelector('.progress-bar');
            const progressFill = document.querySelector('.progress-fill');
            const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
            const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
            
            // 播放/暂停切换
            playBtn.addEventListener('click', function() {
                if (audio.paused) {
                    audio.play().catch(error => {
                        console.error('播放失败:', error);
                    });
                    this.textContent = '⏸';
                } else {
                    audio.pause();
                    this.textContent = '▶';
                }
            });
            
            // 音频事件
            audio.addEventListener('play', function() {
                playBtn.textContent = '⏸';
            });
            
            audio.addEventListener('pause', function() {
                playBtn.textContent = '▶';
            });
            
            audio.addEventListener('timeupdate', function() {
                const progress = (this.currentTime / this.duration) * 100;
                progressFill.style.width = progress + '%';
                
                currentTimeEl.textContent = formatTime(this.currentTime);
                totalTimeEl.textContent = formatTime(this.duration);
            });
            
            audio.addEventListener('loadedmetadata', function() {
                totalTimeEl.textContent = formatTime(this.duration);
            });
            
            // 进度条点击
            progressBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const clickX = e.clientX - rect.left;
                const duration = audio.duration;
                const seekTime = (clickX / rect.width) * duration;
                audio.currentTime = seekTime;
            });
        }
        
        // 格式化时间
        function formatTime(seconds) {
            if (isNaN(seconds)) return '00:00';
            const mins = Math.floor(seconds / 60);
            const secs = Math.floor(seconds % 60);
            return mins + ':' + secs.toString().padStart(2, '0');
        }
        
        // 播放歌单
        async function playPlaylist(playlistId) {
            try {
                const response = await fetch('http://localhost:3000/playlist/detail?id=' + playlistId);
                const data = await response.json();
                
                if (data.code === 200 && data.playlist && data.playlist.tracks && data.playlist.tracks.length > 0) {
                    const firstSong = data.playlist.tracks[0];
                    const songName = firstSong.name || '未知歌曲';
                    const artists = firstSong.ar && firstSong.ar.length > 0 ? firstSong.ar.map(ar => ar.name).join('/') : '未知歌手';
                    
                    // 获取歌单封面，如果没有则使用歌曲封面作为备用
                    let coverUrl = '';
                    
                    // 首先尝试获取歌单本身的封面
                    if (data.playlist.coverImgUrl) {
                        coverUrl = data.playlist.coverImgUrl.toString();
                    } else if (data.playlist.picUrl) {
                        coverUrl = data.playlist.picUrl.toString();
                    } else if (data.playlist.coverImgId_str) {
                        coverUrl = 'https://p3.music.126.net/' + data.playlist.coverImgId_str + '/' + data.playlist.coverImgId + '.jpg';
                    } else if (data.playlist.cover) {
                        coverUrl = data.playlist.cover.toString();
                    }
                    
                    // 如果歌单封面不可用，则尝试获取歌曲封面
                    if (!coverUrl && firstSong.al && firstSong.al.picUrl) {
                        coverUrl = firstSong.al.picUrl.toString();
                    } else if (!coverUrl && firstSong.coverImgUrl) {
                        coverUrl = firstSong.coverImgUrl.toString();
                    } else if (!coverUrl && firstSong.picUrl) {
                        coverUrl = firstSong.picUrl.toString();
                    }
                    
                    // 将http转换为https
                    if (coverUrl && coverUrl.startsWith('http://')) {
                        coverUrl = coverUrl.replace('http://', 'https://');
                    }
                    
                    // 最终确保有有效的封面URL
                    if (!coverUrl || coverUrl.trim() === '') {
                        coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square';
                    }
                    
                    await playSong(firstSong.id, songName, artists, coverUrl);
                } else {
                    alert('该歌单暂无歌曲');
                }
            } catch (error) {
                console.error('播放歌单失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 播放单曲
        async function playSong(songId, songName = '', artistName = '', coverUrl = '') {
            try {
                const response = await fetch('http://localhost:3000/song/url/v1?id=' + songId + '&level=exhigh&randomCNIP=true');
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0 && data.data[0].url) {
                    const songUrl = data.data[0].url;
                    
                    // 更新播放器信息
                    const audio = document.getElementById('audio-player');
                    const playBtn = document.querySelector('.player-btn.play');
                    const songTitle = document.querySelector('.player-song-title');
                    const songArtist = document.querySelector('.player-song-artist');
                    const playerCover = document.querySelector('.player-cover img');
                    
                    // 重置时间显示
                    const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
                    const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
                    currentTimeEl.textContent = '00:00';
                    totalTimeEl.textContent = '00:00';
                    
                    // 先暂停当前播放
                    if (!audio.paused) {
                        try {
                            audio.pause();
                        } catch (e) {
                            // 忽略暂停错误
                        }
                    }
                    
                    // 加载新歌曲
                    audio.src = songUrl;
                    songTitle.textContent = songName || '未知歌曲';
                    songArtist.textContent = artistName || '未知歌手';
                    
                    // 更新封面图片
                    let safeCoverUrl = coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                    // 将http转换为https
                    if (safeCoverUrl && safeCoverUrl.startsWith('http://')) {
                        safeCoverUrl = safeCoverUrl.replace('http://', 'https://');
                    }
                    playerCover.src = safeCoverUrl;
                    
                    // 等待音频元数据加载
                    await new Promise((resolve) => {
                        audio.addEventListener('loadedmetadata', resolve, { once: true });
                        // 超时处理
                        setTimeout(resolve, 2000);
                    });
                    
                    // 开始播放
                    await audio.play();
                    playBtn.classList.add('playing');
                    playBtn.textContent = '⏸';
                } else {
                    alert('无法获取歌曲播放链接');
                }
            } catch (error) {
                // 忽略播放中断错误
                if (error.name !== 'AbortError') {
                    console.error('播放歌曲失败:', error);
                    alert('播放失败，请检查网络连接');
                }
            }
        }
    </script>
            </div>
        </main>
    </div>
</body>
</html>