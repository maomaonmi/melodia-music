<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌手分类 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <style>
        
        /* 歌手分类页面样式 */
        .artist-page {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .artist-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        
        .artist-header h2 {
            font-size: 24px;
            font-weight: 600;
            color: #333;
        }
        
        .reset-btn {
            background: none;
            border: 1px solid #d9d9d9;
            padding: 8px 16px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            color: #666;
            transition: all 0.3s ease;
        }
        
        .reset-btn:hover {
            border-color: #1890ff;
            color: #1890ff;
        }
        
        .artist-content {
            display: flex;
            width: 100%;
        }
        
        /* 筛选栏 */
        .filter-sidebar {
            width: 200px;
            margin-right: 32px;
            flex-shrink: 0;
        }
        
        /* 筛选栏 */
        .filter-section {
            margin-bottom: 24px;
        }
        
        .filter-section h3 {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 12px;
            color: #666;
        }
        
        .filter-input {
            width: 100%;
            padding: 8px 12px;
            border: 1px solid #d9d9d9;
            border-radius: 4px;
            font-size: 14px;
            margin-bottom: 16px;
        }
        
        .filter-input:focus {
            outline: none;
            border-color: #1890ff;
            box-shadow: 0 0 0 2px rgba(24, 144, 255, 0.2);
        }
        
        .filter-option {
            padding: 8px 12px;
            cursor: pointer;
            transition: all 0.3s ease;
            border-radius: 4px;
            margin-bottom: 8px;
        }
        
        .filter-option:hover {
            background-color: #f0f0f0;
        }
        
        .filter-option.active {
            background-color: #e6f7ff;
            color: #1890ff;
        }
        
        /* 歌手列表 */
        .artist-list {
            flex: 1;
            min-width: 0;
        }
        
        .artist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
            gap: 32px;
            justify-items: center;
        }
        
        .artist-card {
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            width: 100%;
        }
        
        .artist-card:hover {
            transform: translateY(-4px);
        }
        
        .artist-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            overflow: hidden;
            margin: 0 auto 8px;
            position: relative;
        }
        
        .artist-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-name {
            font-size: 14px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            color: #333;
        }
        
        .artist-info {
            font-size: 12px;
            color: #999;
            margin-top: 4px;
        }
        
        /* 加载状态 */
        .loading {
            text-align: center;
            padding: 48px 0;
            color: #999;
            font-size: 14px;
        }
        
        /* 无结果状态 */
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
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .artist-content {
                flex-direction: column;
            }
            
            .filter-sidebar {
                width: 100%;
                margin-right: 0;
                margin-bottom: 24px;
            }
            
            .filter-section {
                display: flex;
                flex-wrap: wrap;
                align-items: center;
            }
            
            .filter-section h3 {
                margin-right: 12px;
                margin-bottom: 0;
            }
            
            .filter-options {
                display: flex;
                flex-wrap: wrap;
            }
            
            .filter-option {
                margin-right: 12px;
                margin-bottom: 8px;
            }
        }

        .main-content {
            flex: 1;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- 主内容区域 -->
        <div class="main-content">
            <!-- 内容区域 -->
            <div class="content-area">
                <!-- 歌手分类页面 -->
                <div class="artist-page">
                    <div class="artist-header">
                        <h2>歌手分类</h2>
                        <button class="reset-btn">重置</button>
                    </div>
                    
                    <div class="artist-content">
                        <!-- 筛选栏 -->
                        <div class="filter-sidebar">
                            <div class="filter-section">
                                <input type="text" class="filter-input" placeholder="搜索歌手" id="artist-search">
                            </div>
                            
                            <div class="filter-section">
                                <h3>歌手类型</h3>
                                <div class="filter-options">
                                    <div class="filter-option active" data-type="-1">全部</div>
                                    <div class="filter-option" data-type="1">男歌手</div>
                                    <div class="filter-option" data-type="2">女歌手</div>
                                    <div class="filter-option" data-type="3">组合/乐队</div>
                                </div>
                            </div>
                            
                            <div class="filter-section">
                                <h3>地区类型</h3>
                                <div class="filter-options">
                                    <div class="filter-option active" data-area="-1">全部</div>
                                    <div class="filter-option" data-area="7">中国</div>
                                    <div class="filter-option" data-area="96">美国</div>
                                    <div class="filter-option" data-area="16">韩国</div>
                                    <div class="filter-option" data-area="8">日本</div>
                                    <div class="filter-option" data-area="0">其他</div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 歌手列表 -->
                        <div class="artist-list">
                            <div class="artist-grid" id="artist-grid">
                                <!-- 歌手列表将通过JavaScript动态生成 -->
                                <div class="loading">加载中...</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
    //<![CDATA[
        // 全局变量
        let currentType = -1; // 歌手类型
        let currentArea = -1; // 地区类型
        let currentInitial = -1; // 首字母索引
        let currentPage = 1;
        let limit = 30;
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            // 初始化歌手列表
            loadArtists();
            
            // 绑定筛选事件
            bindFilterEvents();
            
            // 绑定搜索事件
            bindSearchEvents();
            
            // 初始化播放器
            initPlayer();
        });
        
        // 加载歌手列表
        async function loadArtists() {
            const artistGrid = document.getElementById('artist-grid');
            artistGrid.innerHTML = '<div class="loading">加载中...</div>';
            
            try {
                // 计算偏移量
                const offset = (currentPage - 1) * limit;
                
                // 构建API请求URL
                let url = 'http://localhost:3000/artist/list?type=' + currentType + '&area=' + currentArea + '&limit=' + limit + '&offset=' + offset;
                
                // 如果有首字母索引，添加到URL
                if (currentInitial !== -1) {
                    url += '&initial=' + currentInitial;
                }
                
                // 发送请求
                const response = await fetch(url);
                const data = await response.json();
                
                if (data.code === 200 && data.artists) {
                    renderArtists(data.artists);
                } else {
                    artistGrid.innerHTML = '<div class="no-results">加载失败，请稍后重试</div>';
                }
            } catch (error) {
                console.error('加载歌手失败:', error);
                artistGrid.innerHTML = '<div class="no-results">网络错误，请检查网络连接</div>';
            }
        }
        
        // 渲染歌手列表
        function renderArtists(artists) {
            const artistGrid = document.getElementById('artist-grid');
            
            if (artists.length === 0) {
                artistGrid.innerHTML = '<div class="no-results">没有找到相关歌手</div>';
                return;
            }
            
            const artistElements = artists.map(artist => {
                // 处理歌手头像
                let avatarUrl = artist.picUrl || artist.coverImgUrl;
                if (avatarUrl && avatarUrl.startsWith('http://')) {
                    avatarUrl = avatarUrl.replace('http://', 'https://');
                }
                if (!avatarUrl) {
                    avatarUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20avatar%2C%20high%20quality&image_size=square';
                }
                
                return '<div class="artist-card" onclick="goToArtistDetail(' + artist.id + ')">' +
                       '<div class="artist-avatar">' +
                       '<img src="' + avatarUrl + '" alt="' + artist.name + '">' +
                       '</div>' +
                       '<div class="artist-name">' + artist.name + '</div>' +
                       '<div class="artist-info">' + artist.musicSize + '首歌曲</div>' +
                       '</div>';
            });
            
            artistGrid.innerHTML = artistElements.join('');
        }
        
        // 绑定筛选事件
        function bindFilterEvents() {
            // 歌手类型筛选
            document.querySelectorAll('.filter-option[data-type]').forEach(function(option) {
                option.addEventListener('click', function() {
                    // 移除所有同类选项的active类
                    document.querySelectorAll('.filter-option[data-type]').forEach(opt => opt.classList.remove('active'));
                    // 添加当前选项的active类
                    this.classList.add('active');
                    // 更新当前类型
                    currentType = parseInt(this.dataset.type);
                    // 重置页码
                    currentPage = 1;
                    // 重新加载歌手列表
                    loadArtists();
                });
            });
            
            // 地区类型筛选
            document.querySelectorAll('.filter-option[data-area]').forEach(function(option) {
                option.addEventListener('click', function() {
                    // 移除所有同类选项的active类
                    document.querySelectorAll('.filter-option[data-area]').forEach(opt => opt.classList.remove('active'));
                    // 添加当前选项的active类
                    this.classList.add('active');
                    // 更新当前地区
                    currentArea = parseInt(this.dataset.area);
                    // 重置页码
                    currentPage = 1;
                    // 重新加载歌手列表
                    loadArtists();
                });
            });
            
            // 重置按钮
            document.querySelector('.reset-btn').addEventListener('click', function() {
                // 重置筛选选项
                document.querySelectorAll('.filter-option[data-type]').forEach(opt => opt.classList.remove('active'));
                document.querySelectorAll('.filter-option[data-area]').forEach(opt => opt.classList.remove('active'));
                document.querySelector('.filter-option[data-type="-1"]').classList.add('active');
                document.querySelector('.filter-option[data-area="-1"]').classList.add('active');
                document.getElementById('artist-search').value = '';
                
                // 重置参数
                currentType = -1;
                currentArea = -1;
                currentInitial = -1;
                currentPage = 1;
                
                // 重新加载歌手列表
                loadArtists();
            });
        }
        
        // 绑定搜索事件
        function bindSearchEvents() {
            const searchInput = document.getElementById('artist-search');
            
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    const keyword = this.value.trim();
                    if (keyword) {
                        // 跳转到搜索结果页面
                        window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent(keyword) + '&type=100';
                    }
                }
            });
        }
        
        // 跳转到歌手详情页
        function goToArtistDetail(artistId) {
            window.location.href = 'artist-detail.jsp?id=' + artistId;
        }
        
        // 初始化播放器
        function initPlayer() {
            const audio = document.getElementById('audio-player');
            const playBtn = document.querySelector('.player-btn.play');
            const progressBar = document.querySelector('.player-progress-bar');
            const progressFill = document.querySelector('.player-progress-fill');
            const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
            const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
            
            // 播放/暂停切换
            playBtn.addEventListener('click', function() {
                if (audio.paused) {
                    audio.play().catch(error => {
                        console.error('播放失败:', error);
                    });
                    this.classList.add('playing');
                    this.textContent = '⏸';
                } else {
                    audio.pause();
                    this.classList.remove('playing');
                    this.textContent = '▶';
                }
            });
            
            // 音频时间更新
            audio.addEventListener('timeupdate', function() {
                const currentTime = audio.currentTime;
                const duration = audio.duration || 0;
                
                // 更新进度条
                const progressPercent = (currentTime / duration) * 100;
                progressFill.style.width = progressPercent + '%';
                
                // 更新时间显示
                currentTimeEl.textContent = formatTime(currentTime);
                totalTimeEl.textContent = formatTime(duration);
            });
            
            // 音频播放结束
            audio.addEventListener('ended', function() {
                playBtn.classList.remove('playing');
                playBtn.textContent = '▶';
            });
            
            // 进度条点击
            progressBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const percent = (e.clientX - rect.left) / rect.width;
                const duration = audio.duration || 0;
                
                if (duration > 0) {
                    audio.currentTime = percent * duration;
                }
            });
        }
        
        // 格式化时间
        function formatTime(seconds) {
            if (isNaN(seconds)) return '00:00';
            const mins = Math.floor(seconds / 60);
            const secs = Math.floor(seconds % 60);
            return mins + ':' + secs.toString().padStart(2, '0');
        }
        
        // 播放歌曲
        async function playSong(songId, songName, artistName, coverUrl) {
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
                    
                    // 处理封面图片URL
                    if (coverUrl && coverUrl.startsWith('http://')) {
                        coverUrl = coverUrl.replace('http://', 'https://');
                    }
                    
                    playerCover.src = coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                    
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
                console.error('播放歌曲失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
    //]]>
    </script>
            </div>
        </div>
    </div>
</body>
</html>