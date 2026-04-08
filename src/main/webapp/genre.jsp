<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>曲风 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .genre-page {
            padding: 20px;
        }
        
        .genre-header {
            margin-bottom: 20px;
        }
        
        .genre-header h1 {
            font-size: 28px;
            color: #333;
            margin-bottom: 8px;
        }
        
        .genre-header p {
            color: #666;
            font-size: 14px;
        }
        
        .genre-preference {
            background: linear-gradient(135deg, #ec4141 0%, #ff6b6b 100%);
            border-radius: 12px;
            padding: 20px 24px;
            margin-bottom: 24px;
            color: white;
        }
        
        .genre-preference-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 16px;
        }
        
        .genre-preference-title {
            font-size: 18px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .genre-preference-title::before {
            content: '❤️';
        }
        
        .genre-preference-refresh {
            background: rgba(255, 255, 255, 0.2);
            border: none;
            color: white;
            padding: 6px 12px;
            border-radius: 16px;
            font-size: 12px;
            cursor: pointer;
            transition: background 0.2s ease;
        }
        
        .genre-preference-refresh:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        .genre-preference-items {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .genre-preference-item {
            background: rgba(255, 255, 255, 0.2);
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.2s ease;
            text-decoration: none;
            color: white;
        }
        
        .genre-preference-item:hover {
            background: rgba(255, 255, 255, 0.35);
            transform: translateY(-2px);
        }
        
        .genre-preference-empty {
            text-align: center;
            padding: 20px;
            opacity: 0.9;
        }
        
        .genre-quick-nav {
            background: white;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            position: fixed;
            top: 136px;
            left: 264px;
            right: 32px;
            z-index: 100;
        }
        
        .genre-quick-nav-title {
            font-size: 13px;
            color: #999;
            margin-bottom: 12px;
        }
        
        .genre-quick-nav-items {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .genre-quick-nav-item {
            padding: 6px 16px;
            background: #f5f5f5;
            border-radius: 20px;
            font-size: 13px;
            color: #666;
            cursor: pointer;
            transition: all 0.2s ease;
            text-decoration: none;
            border: none;
        }
        
        .genre-quick-nav-item:hover {
            background: #ec4141;
            color: white;
        }
        
        .genre-quick-nav-item.active {
            background: #ec4141;
            color: white;
        }
        
        .genre-section {
            margin-bottom: 30px;
            scroll-margin-top: 200px;
        }
        
        .genre-section-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 10px;
            border-bottom: 2px solid #ec4141;
            display: inline-block;
        }
        
        .genre-content-wrapper {
            margin-top: 80px;
        }
        
        .genre-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
            gap: 16px;
        }
        
        .genre-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            transition: all 0.3s ease;
            cursor: pointer;
            text-decoration: none;
        }
        
        .genre-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
        }
        
        .genre-cover {
            width: 100%;
            aspect-ratio: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 48px;
            position: relative;
            overflow: hidden;
        }
        
        .genre-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .genre-cover-placeholder {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .genre-info {
            padding: 12px;
            text-align: center;
        }
        
        .genre-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .genre-card:hover .genre-name {
            color: #ec4141;
        }
        
        .genre-count {
            font-size: 12px;
            color: #999;
        }
        
        .loading-state {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .loading-state i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .error-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        
        .error-state i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .genre-colors {
            --color-1: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            --color-2: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            --color-3: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            --color-4: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
            --color-5: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
            --color-6: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
            --color-7: linear-gradient(135deg, #d299c2 0%, #fef9d7 100%);
            --color-8: linear-gradient(135deg, #89f7fe 0%, #66a6ff 100%);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="genre-page">
                    <div class="genre-header">
                        <h1>🎸 曲风分类</h1>
                        <p>探索不同风格的音乐世界，发现属于你的声音</p>
                    </div>
                    
                    <div class="genre-preference" id="genrePreference" style="display: none;">
                        <div class="genre-preference-header">
                            <div class="genre-preference-title">我的曲风偏好</div>
                            <button class="genre-preference-refresh" onclick="loadGenrePreference()">刷新</button>
                        </div>
                        <div class="genre-preference-items" id="preferenceItems">
                            <span style="opacity: 0.8;">加载中...</span>
                        </div>
                    </div>
                    
                    <div class="genre-quick-nav" id="genreQuickNav">
                        <div class="genre-quick-nav-title">快捷分类</div>
                        <div class="genre-quick-nav-items" id="quickNavItems">
                            <span style="color: #999; font-size: 13px;">加载中...</span>
                        </div>
                    </div>
                    
                    <div class="genre-content-wrapper">
                        <div id="genre-container">
                            <div class="loading-state">
                                <i>⏳</i>
                                <p>加载中...</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        const genreColors = [
            'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
            'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)',
            'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)',
            'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)',
            'linear-gradient(135deg, #fa709a 0%, #fee140 100%)',
            'linear-gradient(135deg, #a18cd1 0%, #fbc2eb 100%)',
            'linear-gradient(135deg, #ff9a9e 0%, #fecfef 100%)',
            'linear-gradient(135deg, #ffecd2 0%, #fcb69f 100%)'
        ];
        
        const genreIcons = {
            '流行': '🎤',
            '摇滚': '🎸',
            '民谣': '🎻',
            '电子': '🎹',
            '说唱': '🎧',
            'R&B': '🎷',
            '爵士': '🎺',
            '古典': '🎼',
            '轻音乐': '🎵',
            '乡村': '🤠',
            '金属': '⚡',
            '蓝调': ' Blues',
            '世界音乐': '🌍',
            '拉丁': '💃',
            'New Age': '🌙',
            '古风': '🏮',
            '后摇': '🌅',
            'Bossa Nova': '🌴'
        };
        
        function checkLogin() {
            const userData = localStorage.getItem('netease_user_info');
            if (userData) {
                const user = JSON.parse(userData);
                return user.userId || user.id || user.uid;
            }
            return null;
        }
        
        async function loadGenrePreference() {
            const container = document.getElementById('preferenceItems');
            const preferenceSection = document.getElementById('genrePreference');
            
            const userId = checkLogin();
            if (!userId) {
                preferenceSection.style.display = 'none';
                return;
            }
            
            preferenceSection.style.display = 'block';
            container.innerHTML = '<span style="opacity: 0.8;">加载中...</span>';
            
            try {
                const response = await fetch('http://localhost:3000/style/preference');
                const data = await response.json();
                
                console.log('曲风偏好响应:', data);
                
                if (data.code === 200 && data.data) {
                    const preferences = data.data || [];
                    if (preferences.length > 0) {
                        container.innerHTML = preferences.map(pref => {
                            const tagId = pref.tagId || pref.id;
                            const name = pref.tagName || pref.name || '未知曲风';
                            return `
                                <a href="genre-detail.jsp?id=${tagId}&name=${encodeURIComponent(name)}" class="genre-preference-item">
                                    ${name}
                                </a>
                            `;
                        }).join('');
                    } else {
                        container.innerHTML = '<div class="genre-preference-empty">暂无曲风偏好数据，快去听歌吧！</div>';
                    }
                } else {
                    container.innerHTML = '<div class="genre-preference-empty">加载失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('加载曲风偏好失败:', error);
                container.innerHTML = '<div class="genre-preference-empty">网络错误，请检查连接</div>';
            }
        }
        
        async function loadGenreList() {
            const container = document.getElementById('genre-container');
            
            try {
                const response = await fetch('http://localhost:3000/style/list');
                const data = await response.json();
                
                console.log('曲风列表完整响应:', JSON.stringify(data, null, 2));
                
                if (data.code === 200) {
                    let genreData = data.data;
                    
                    if (Array.isArray(genreData)) {
                        console.log('data.data 是数组，长度:', genreData.length);
                        renderGenreList(genreData);
                    } else if (genreData && typeof genreData === 'object') {
                        console.log('data.data 是对象，键:', Object.keys(genreData));
                        const dataArray = Object.entries(genreData).map(([key, value]) => ({
                            name: key,
                            data: Array.isArray(value) ? value : [value]
                        }));
                        renderGenreList(dataArray);
                    } else {
                        console.log('未知的 data.data 结构:', typeof genreData, genreData);
                        container.innerHTML = `
                            <div class="error-state">
                                <i>📭</i>
                                <p>暂无曲风数据</p>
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
                console.error('加载曲风列表失败:', error);
                container.innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>网络错误，请检查连接</p>
                    </div>
                `;
            }
        }
        
        function renderGenreList(data) {
            const container = document.getElementById('genre-container');
            
            console.log('renderGenreList 接收数据:', data);
            
            if (!data || data.length === 0) {
                container.innerHTML = `
                    <div class="error-state">
                        <i>📭</i>
                        <p>暂无曲风数据</p>
                    </div>
                `;
                return;
            }
            
            let html = '';
            let quickNavHtml = '';
            let sectionIndex = 0;
            
            data.forEach((category, categoryIndex) => {
                const categoryName = category.tagName || category.name || '曲风分类';
                const genres = category.childrenTags || category.data || category.tags || [];
                
                console.log('分类:', categoryName, '曲风数量:', genres.length);
                
                if (genres.length > 0) {
                    const sectionId = 'genre-section-' + sectionIndex;
                    
                    quickNavHtml += `
                        <button class="genre-quick-nav-item" data-target="${sectionId}">${categoryName}</button>
                    `;
                    
                    html += `
                        <div class="genre-section" id="${sectionId}">
                            <div class="genre-section-title">${categoryName}</div>
                            <div class="genre-grid">
                                ${genres.map((genre, index) => {
                                    const tagId = genre.tagId || genre.id || genre.tag;
                                    const name = genre.tagName || genre.name || '未知曲风';
                                    const icon = genreIcons[name] || '🎵';
                                    const colorIndex = (categoryIndex * 5 + index) % genreColors.length;
                                    const color = genreColors[colorIndex];
                                    let cover = genre.picUrl || genre.cover || genre.avatar || null;
                                    if (cover && !cover.startsWith('http')) {
                                        cover = 'https://p1.music.126.net/' + cover;
                                    }
                                    
                                    return `
                                        <a href="genre-detail.jsp?id=${tagId}&name=${encodeURIComponent(name)}" class="genre-card">
                                            <div class="genre-cover">
                                                ${cover ? 
                                                    `<img src="${cover}" alt="${name}" onerror="this.parentElement.innerHTML='<div class=\\'genre-cover-placeholder\\' style=\\'background: ${color}\\'>${icon}</div>'">` : 
                                                    `<div class="genre-cover-placeholder" style="background: ${color}">${icon}</div>`
                                                }
                                            </div>
                                            <div class="genre-info">
                                                <div class="genre-name">${name}</div>
                                            </div>
                                        </a>
                                    `;
                                }).join('')}
                            </div>
                        </div>
                    `;
                    sectionIndex++;
                }
            });
            
            container.innerHTML = html || `
                <div class="error-state">
                    <i>📭</i>
                    <p>暂无曲风数据</p>
                </div>
            `;
            
            if (quickNavHtml) {
                document.getElementById('quickNavItems').innerHTML = quickNavHtml;
                initQuickNav();
            }
        }
        
        function initQuickNav() {
            const navItems = document.querySelectorAll('.genre-quick-nav-item');
            
            navItems.forEach(item => {
                item.addEventListener('click', function() {
                    const targetId = this.dataset.target;
                    const targetElement = document.getElementById(targetId);
                    
                    if (targetElement) {
                        targetElement.scrollIntoView({ behavior: 'smooth' });
                    }
                    
                    navItems.forEach(n => n.classList.remove('active'));
                    this.classList.add('active');
                });
            });
            
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        const id = entry.target.id;
                        navItems.forEach(item => {
                            if (item.dataset.target === id) {
                                navItems.forEach(n => n.classList.remove('active'));
                                item.classList.add('active');
                            }
                        });
                    }
                });
            }, {
                rootMargin: '-200px 0px -70% 0px'
            });
            
            document.querySelectorAll('.genre-section').forEach(section => {
                observer.observe(section);
            });
        }
        
        document.addEventListener('DOMContentLoaded', function() {
            loadGenrePreference();
            loadGenreList();
        });
    </script>
</body>
</html>
