// 音乐网站交互功能

// API服务层 - 封装后端API调用
const apiService = {
    // 基础URL
    baseUrl: 'http://localhost:8083',
    
    // 通用请求方法
    async request(url, method = 'GET', data = null) {
        const options = {
            method,
            headers: {
                'Content-Type': 'application/json'
            }
        };
        
        if (data) {
            options.body = JSON.stringify(data);
        }
        
        try {
            // 检查是否是浏览器扩展的请求（非我们的API请求）
            if (url.startsWith('/generate') || url.startsWith('/tone')) {
                console.warn('检测到非网站API请求，可能来自浏览器扩展，跳过处理');
                return null;
            }
            
            const response = await fetch(`${this.baseUrl}${url}`, options);
            
            // 检查响应是否成功
            if (!response.ok) {
                console.error('API网络请求失败，状态码:', response.status);
                throw new Error(`网络请求失败，状态码: ${response.status}`);
            }
            
            // 检查响应内容类型
            const contentType = response.headers.get('content-type');
            if (!contentType || !contentType.includes('application/json')) {
                console.error('API响应不是JSON格式:', contentType);
                throw new Error('API响应格式错误');
            }
            
            const result = await response.json();
            
            if (result.code === 200) {
                return result.data;
            } else {
                console.error('API请求失败:', result.message);
                throw new Error(result.message || 'API请求失败');
            }
        } catch (error) {
            // 过滤掉浏览器扩展的请求错误
            if (error.message && error.message.includes('Failed to fetch')) {
                // 检查错误堆栈是否包含浏览器扩展
                if (error.stack && (error.stack.includes('background.js') || error.stack.includes('extension'))) {
                    console.warn('忽略浏览器扩展的网络请求错误:', error.message);
                    return null;
                }
            }
            
            console.error('API请求错误:', error);
            throw error;
        }
    },
    
    // 获取当前播放状态
    async getCurrentState() {
        return this.request('/api/play/state');
    },
    
    // 播放音乐
    async play(musicId) {
        return this.request(`/api/play/play?musicId=${musicId}`, 'POST');
    },
    
    // 暂停播放
    async pause() {
        return this.request('/api/play/pause', 'POST');
    },
    
    // 继续播放
    async resume() {
        return this.request('/api/play/resume', 'POST');
    },
    
    // 停止播放
    async stop() {
        return this.request('/api/play/stop', 'POST');
    },
    
    // 上一曲
    async previous() {
        return this.request('/api/play/previous', 'POST');
    },
    
    // 下一曲
    async next() {
        return this.request('/api/play/next', 'POST');
    },
    
    // 设置音量
    async setVolume(volume) {
        return this.request(`/api/play/volume?volume=${volume}`, 'POST');
    },
    
    // 设置播放进度
    async setProgress(progress) {
        return this.request(`/api/play/progress?progress=${progress}`, 'POST');
    },
    
    // 设置循环模式
    async setLoopMode(loopMode) {
        return this.request(`/api/play/loop-mode?loopMode=${loopMode}`, 'POST');
    },
    
    // 添加音乐到队列
    async addToQueue(musicId) {
        return this.request(`/api/play/queue/add?musicId=${musicId}`, 'POST');
    },
    
    // 从队列移除音乐
    async removeFromQueue(musicId) {
        return this.request(`/api/play/queue/remove?musicId=${musicId}`, 'POST');
    },
    
    // 清空队列
    async clearQueue() {
        return this.request('/api/play/queue/clear', 'POST');
    },
    
    // 重置状态
    async resetState() {
        return this.request('/api/play/reset', 'POST');
    },
    
    // 获取音乐列表
    async getMusicList() {
        return this.request('/api/music/list');
    },
    
    // 根据ID获取音乐
    async getMusicById(musicId) {
        return this.request(`/api/music/get?musicId=${musicId}`);
    },
    
    // 搜索音乐
    async searchMusic(keyword) {
        return this.request(`/api/music/search?keyword=${encodeURIComponent(keyword)}`);
    },
    
    // 移除重复歌曲
    async removeDuplicateMusic() {
        return this.request('/api/music/remove-duplicates', 'POST');
    }
};

// DOM加载完成后执行
document.addEventListener('DOMContentLoaded', async function() {
    // 初始化所有功能
    initNavigation();
    initBanner();
    initSearch();
    initRecommendCards();
    initSongList();
    initThemeToggle();
    initPlayer();
    initPlaylist();
    await initRemoveDuplicates();
    initNetEaseHotButton();
    // initAIFloatWindow(); // 暂时注释，等待添加相关DOM元素
});

// 初始化网易云热门音乐按钮
function initNetEaseHotButton() {
    const netEaseHotBtn = document.getElementById('netease-hot-btn');
    if (netEaseHotBtn) {
        netEaseHotBtn.addEventListener('click', async function(e) {
            e.preventDefault();
            await fetchNetEaseHotMusic();
        });
    }
}

// 初始化导航功能
function initNavigation() {
    const navItems = document.querySelectorAll('.nav-item');
    
    navItems.forEach(item => {
        item.addEventListener('click', function(e) {
            e.preventDefault();
            // 移除所有active类
            navItems.forEach(nav => nav.classList.remove('active'));
            // 添加当前active类
            this.classList.add('active');
            
            // 平滑滚动到对应区域
            const targetId = this.querySelector('a').getAttribute('href');
            if (targetId !== '#') {
                const targetElement = document.querySelector(targetId);
                if (targetElement) {
                    targetElement.scrollIntoView({ 
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            }
        });
    });
}

// 初始化轮播图功能
function initBanner() {
    const bannerItems = document.querySelectorAll('.banner-item');
    const bannerContainer = document.querySelector('.banner-container');
    let currentIndex = 1; // 中间项为初始激活项
    let autoPlayInterval;
    const bannerCount = bannerItems.length;
    
    // 设置自动播放
    function startAutoPlay() {
        autoPlayInterval = setInterval(() => {
            nextBanner();
        }, 5000);
    }
    
    // 停止自动播放
    function stopAutoPlay() {
        clearInterval(autoPlayInterval);
    }
    
    // 切换到下一张
    function nextBanner() {
        currentIndex = (currentIndex + 1) % bannerCount;
        updateBanner();
    }
    
    // 切换到上一张
    function prevBanner() {
        currentIndex = (currentIndex - 1 + bannerCount) % bannerCount;
        updateBanner();
    }
    
    // 更新轮播图状态
    function updateBanner() {
        // 移除所有状态类
        bannerItems.forEach(item => {
            item.classList.remove('active', 'left', 'right', 'hidden');
        });
        
        // 设置新的状态类
        bannerItems.forEach((item, index) => {
            if (index === currentIndex) {
                item.classList.add('active');
            } else if (index === (currentIndex - 1 + bannerCount) % bannerCount) {
                item.classList.add('left');
            } else if (index === (currentIndex + 1) % bannerCount) {
                item.classList.add('right');
            } else {
                item.classList.add('hidden');
            }
        });
    }
    
    // 轮播项点击事件
    bannerItems.forEach((item, index) => {
        item.addEventListener('click', function() {
            currentIndex = index;
            updateBanner();
        });
    });
    
    // 鼠标悬停时停止自动播放，离开时继续
    bannerContainer.addEventListener('mouseenter', stopAutoPlay);
    bannerContainer.addEventListener('mouseleave', startAutoPlay);
    
    // 初始化轮播状态
    updateBanner();
    
    // 开始自动播放
    startAutoPlay();
}

// 初始化搜索功能
function initSearch() {
    const searchInput = document.querySelector('.search-input');
    const searchBtn = document.querySelector('.search-btn');
    
    // 搜索按钮点击事件
    if (searchBtn) {
        searchBtn.addEventListener('click', function() {
            performSearch();
        });
    }
    
    // 回车键搜索
    if (searchInput) {
        searchInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                performSearch();
            }
        });
        
        // 实时搜索建议（模拟）
        searchInput.addEventListener('input', function() {
            showSearchSuggestions(this.value);
        });
    }
    
    // 执行搜索
    function performSearch() {
        if (searchInput) {
            const keyword = searchInput.value.trim();
            if (keyword) {
                console.log('搜索关键词:', keyword);
                // 这里可以添加搜索请求逻辑
                alert('搜索功能待实现，当前搜索关键词：' + keyword);
            }
        }
    }
    
    // 显示搜索建议
    function showSearchSuggestions(keyword) {
        console.log('显示搜索建议，关键词:', keyword);
        // 模拟搜索建议，实际项目中应从服务器获取
        // 这里可以添加搜索建议的显示逻辑
    }
}

// 初始化推荐卡片功能
function initRecommendCards() {
    const recommendCards = document.querySelectorAll('.recommend-card');
    
    recommendCards.forEach((card, index) => {
        // 添加悬停效果（已有CSS实现，这里添加交互反馈）
        card.addEventListener('mouseenter', function() {
            this.style.transform = 'translateY(-8px) scale(1.02)';
        });
        
        card.addEventListener('mouseleave', function() {
            this.style.transform = 'translateY(0) scale(1)';
        });
        
        // 点击事件
        card.addEventListener('click', function() {
            const cardTitle = this.querySelector('.card-info h3').textContent;
            console.log('点击推荐卡片:', cardTitle);
            
            // 跳转到详情页
            if (cardTitle === '世界级古典钢琴曲') {
                window.location.href = '/classical-detail.jsp';
            } else {
                // 其他卡片跳转到对应分类页
                alert('推荐卡片详情功能待实现，当前卡片：' + cardTitle);
            }
        });
    });
}

// 初始化歌曲列表功能
function initSongList() {
    // 从后端API获取音乐列表并渲染
    renderSongList();
    
    // 监听播放列表变化，重新初始化
    window.addEventListener('playlistUpdated', function() {
        initSongList();
    });
}

// 渲染歌曲列表
function renderSongList() {
    const songListContainer = document.querySelector('.song-list');
    if (!songListContainer) return;
    
    // 清空现有列表
    songListContainer.innerHTML = '';
    
    // 从当前播放列表获取歌曲
    const playlist = window.currentPlaylist || [];
    
    playlist.forEach((song, index) => {
        // 创建歌曲项
        const songItem = document.createElement('div');
        songItem.className = 'song-item';
        
        // 设置歌曲项内容
        songItem.innerHTML = `
            <div class="song-info">
                <img src="${song.coverUrl}" alt="${song.title}" class="song-cover">
                <div class="song-detail">
                    <h3 class="song-title">${song.title}</h3>
                    <p class="song-artist">${song.artist}</p>
                </div>
            </div>
            <div class="song-time">${formatTime(song.duration)}</div>
            <button class="play-btn">▶️</button>
        `;
        
        // 添加播放按钮点击事件
        const playBtn = songItem.querySelector('.play-btn');
        playBtn.addEventListener('click', function(e) {
            e.stopPropagation();
            handlePlayButtonClick(song, index, this);
        });
        
        // 添加歌曲项点击事件
        songItem.addEventListener('click', function() {
            handleSongItemClick(song, index);
        });
        
        // 添加收藏功能
        addLikeButton(songItem, song);
        
        // 添加到歌曲列表
        songListContainer.appendChild(songItem);
    });
}

// 处理播放按钮点击
async function handlePlayButtonClick(song, index, button) {
    console.log('点击播放按钮:', song.title, '索引:', index);
    
    // 更新当前播放索引
    window.currentIndex = index;
    
    // 调用loadSong函数加载歌曲，并在加载完成后播放
    const audioPlayer = document.getElementById('audioPlayer');
    if (audioPlayer.paused) {
        // 如果当前是暂停状态，加载并播放
        loadSong(song, true);
    } else {
        // 如果当前是播放状态，只暂停
        audioPlayer.pause();
        window.isPlaying = false;
        console.log('暂停播放');
        syncAllPlayButtons(true, index);
    }
}

// 处理歌曲项点击
async function handleSongItemClick(song, index) {
    console.log('点击歌曲项:', song.title, '索引:', index);
    
    // 更新当前播放索引
    window.currentIndex = index;
    
    // 调用loadSong函数加载歌曲，并在加载完成后播放
    loadSong(song, true);
}

// 添加收藏按钮
function addLikeButton(songItem, song) {
    const likeBtn = document.createElement('button');
    likeBtn.className = 'like-btn';
    likeBtn.textContent = '🤍';
    likeBtn.style.marginLeft = 'auto';
    likeBtn.style.background = 'none';
    likeBtn.style.border = 'none';
    likeBtn.style.cursor = 'pointer';
    likeBtn.style.fontSize = '16px';
    likeBtn.style.transition = 'all 0.3s ease';
    
    likeBtn.addEventListener('click', function(e) {
        e.stopPropagation();
        
        if (this.textContent === '🤍') {
            this.textContent = '❤️';
            this.style.color = '#ff4444';
            console.log('收藏歌曲:', song.title);
        } else {
            this.textContent = '🤍';
            this.style.color = '#333';
            console.log('取消收藏:', song.title);
        }
    });
    
    // 将收藏按钮添加到歌曲项
    const songInfo = songItem.querySelector('.song-info');
    if (songInfo) {
        songInfo.parentNode.appendChild(likeBtn);
    }
}

// 获取网易云热门音乐
async function fetchNetEaseHotMusic() {
    try {
        const songListContainer = document.querySelector('.song-list');
        if (!songListContainer) return;
        
        // 显示加载状态
        songListContainer.innerHTML = '<div class="loading">加载网易云热门音乐中...</div>';
        
        console.log('开始获取网易云热门音乐...');
        
        // 调用后端API获取网易云热门音乐
        try {
            // 尝试从后端获取
            const netEaseMusicList = await apiService.getMusicList();
            
            // 过滤出网易云热门音乐
            const netEaseHotSongs = netEaseMusicList.filter(song => song.genre === 'netease-hot');
            
            if (netEaseHotSongs.length > 0) {
                window.currentPlaylist = netEaseHotSongs;
                renderSongList();
                console.log('网易云热门音乐加载完成，共', netEaseHotSongs.length, '首歌曲');
                return;
            }
        } catch (error) {
            console.error('从后端获取网易云热门音乐失败，使用模拟数据:', error);
        }
        
        // 模拟网易云热门音乐数据
        const mockNetEaseHotSongs = [
            {id: 'netease_1', title: '起风了', artist: '买辣椒也用券', album: '网易云热门音乐', duration: 253, audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', coverUrl: 'https://picsum.photos/120/120?random=101', genre: 'netease-hot'},
            {id: 'netease_2', title: '嘉宾', artist: '张远', album: '网易云热门音乐', duration: 267, audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3', coverUrl: 'https://picsum.photos/120/120?random=102', genre: 'netease-hot'},
            {id: 'netease_3', title: '孤勇者', artist: '陈奕迅', album: '网易云热门音乐', duration: 206, audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3', coverUrl: 'https://picsum.photos/120/120?random=103', genre: 'netease-hot'},
            {id: 'netease_4', title: '踏山河', artist: '七叔（叶泽浩）', album: '网易云热门音乐', duration: 173, audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3', coverUrl: 'https://picsum.photos/120/120?random=104', genre: 'netease-hot'},
            {id: 'netease_5', title: '可可托海的牧羊人', artist: '王琪', album: '网易云热门音乐', duration: 349, audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3', coverUrl: 'https://picsum.photos/120/120?random=105', genre: 'netease-hot'}
        ];
        
        window.currentPlaylist = mockNetEaseHotSongs;
        renderSongList();
        console.log('网易云热门音乐（模拟数据）加载完成');
        
    } catch (error) {
        console.error('获取网易云热门音乐失败:', error);
        const songListContainer = document.querySelector('.song-list');
        if (songListContainer) {
            songListContainer.innerHTML = '<div class="error-state">加载失败，请刷新重试</div>';
        }
    }
}

// 初始化主题切换功能
function initThemeToggle() {
    const themeToggle = document.querySelector('.theme-toggle');
    if (themeToggle) {
        themeToggle.addEventListener('click', function() {
            const themeIcon = this.querySelector('.theme-icon');
            const body = document.body;
            
            // 切换主题类
            body.classList.toggle('dark-theme');
            
            // 更新主题图标
            if (body.classList.contains('dark-theme')) {
                themeIcon.textContent = '☀️';
                localStorage.setItem('theme', 'dark');
                console.log('切换到暗色主题');
            } else {
                themeIcon.textContent = '🌙';
                localStorage.setItem('theme', 'light');
                console.log('切换到亮色主题');
            }
        });
        
        // 从localStorage恢复主题设置
        const savedTheme = localStorage.getItem('theme');
        const body = document.body;
        const themeIcon = themeToggle.querySelector('.theme-icon');
        
        if (savedTheme === 'dark' || (!savedTheme && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            body.classList.add('dark-theme');
            themeIcon.textContent = '☀️';
        }
    }
}

// 同步所有播放按钮状态
function syncAllPlayButtons(isPaused, activeIndex) {
    console.log('同步播放按钮状态:', isPaused, '激活索引:', activeIndex);
    
    // 更新歌曲列表中的播放按钮
    const songItems = document.querySelectorAll('.song-item');
    songItems.forEach((item, index) => {
        const playBtn = item.querySelector('.play-btn');
        if (playBtn) {
            // 更新播放按钮文本
            playBtn.textContent = (index === activeIndex && !isPaused) ? '⏸️' : '▶️';
            
            // 添加额外的视觉反馈
            if (index === activeIndex) {
                item.style.backgroundColor = '#f0f0f0';
                playBtn.style.color = '#b197fc';
            } else {
                item.style.backgroundColor = '';
                playBtn.style.color = '';
            }
        }
    });
    
    // 更新播放列表中的激活状态
    const playlistItems = document.querySelectorAll('.playlist-item');
    playlistItems.forEach((item, index) => {
        item.classList.toggle('active', index === activeIndex);
    });
    
    // 更新底部播放器的播放按钮
    const bottomPlayBtn = document.querySelector('.bottom-player .control-btn.play-btn');
    if (bottomPlayBtn) {
        bottomPlayBtn.textContent = isPaused ? '▶️' : '⏸️';
    }
}

// 全局变量
window.currentPlaylist = [];
window.currentIndex = 0;
window.isPlaying = false;
window.isShuffle = false;
window.isRepeat = false;
let isDraggingProgress = false;
let isDraggingVolume = false;
// 防止并发加载的标志
let isLoadingAudio = false;
// 防止并发播放请求的标志
let isPlayingRequest = false;

// 初始化播放器功能
function initPlayer() {
    // 播放器元素
    const audioPlayer = document.getElementById('audioPlayer');
    const playBtn = document.querySelector('.control-btn.play-btn');
    const prevBtn = document.querySelector('.control-btn:nth-child(2)');
    const nextBtn = document.querySelector('.control-btn:nth-child(4)');
    const shuffleBtn = document.querySelector('.control-btn:first-child');
    const repeatBtn = document.querySelector('.control-btn:last-child');
    const progressBar = document.querySelector('.progress-bar');
    const progressCurrent = document.querySelector('.progress-current');
    const progressHandle = document.querySelector('.progress-handle');
    const currentTimeEl = document.querySelector('.current-time');
    const totalTimeEl = document.querySelector('.total-time');
    const volumeBtn = document.querySelector('.volume-btn');
    const volumeBar = document.querySelector('.volume-bar');
    const volumeCurrent = document.querySelector('.volume-current');
    const volumeHandle = document.querySelector('.volume-handle');
    
    // 当前播放信息
    const playerTitle = document.querySelector('.player-title');
    const playerArtist = document.querySelector('.player-artist');
    const playerCover = document.querySelector('.player-cover');
    
    // 初始化播放器
    async function init() {
        // 从后端API获取音乐列表
        await fetchMusicList();
        
        // 从后端API获取当前播放状态
        await syncPlayState();
        
        // 启动状态同步轮询
        startStateSync();
        
        // 添加事件监听
        playBtn.addEventListener('click', togglePlay);
        prevBtn.addEventListener('click', prevSong);
        nextBtn.addEventListener('click', nextSong);
        shuffleBtn.addEventListener('click', toggleShuffle);
        repeatBtn.addEventListener('click', toggleRepeat);
        
        // Audio事件监听
        audioPlayer.addEventListener('timeupdate', handleTimeUpdate);
        audioPlayer.addEventListener('ended', handleEnded);
        audioPlayer.addEventListener('loadedmetadata', function() {
            totalTimeEl.textContent = formatTime(audioPlayer.duration);
        });
        audioPlayer.addEventListener('play', function() {
            window.isPlaying = true;
            playBtn.textContent = '⏸️';
            syncAllPlayButtons(false, window.currentIndex);
            // 通知后端播放状态变化
            apiService.play(window.currentPlaylist[window.currentIndex].id.toString());
        });
        audioPlayer.addEventListener('pause', function() {
            window.isPlaying = false;
            playBtn.textContent = '▶️';
            syncAllPlayButtons(true, window.currentIndex);
            // 通知后端暂停状态变化
            apiService.pause();
        });
        
        // 进度条拖动
        progressBar.addEventListener('mousedown', function(e) {
            isDraggingProgress = true;
            seekProgress(e);
        });
        
        document.addEventListener('mousemove', function(e) {
            if (isDraggingProgress) {
                seekProgress(e);
            } else if (isDraggingVolume) {
                updateVolume(e);
            }
        });
        
        document.addEventListener('mouseup', function() {
            if (isDraggingProgress) {
                // 拖动结束，通知后端更新进度
                apiService.setProgress(Math.floor(audioPlayer.currentTime));
            }
            isDraggingProgress = false;
            isDraggingVolume = false;
        });
        
        // 音量控制
        volumeBar.addEventListener('mousedown', function(e) {
            isDraggingVolume = true;
            updateVolume(e);
        });
        
        document.addEventListener('mouseup', function() {
            if (isDraggingVolume) {
                // 音量调整结束，通知后端更新音量
                apiService.setVolume(Math.floor(audioPlayer.volume * 100));
            }
            isDraggingVolume = false;
        });
        
        volumeBtn.addEventListener('click', toggleMute);
        
        // 初始化音量
        audioPlayer.volume = 0.7;
        updateVolume();
        
        // 同步音量到后端
        apiService.setVolume(70);
    }
    
    // 从后端API获取音乐列表
    async function fetchMusicList() {
        try {
            // 从后端获取音乐列表
            const musicList = await apiService.getMusicList();
            
            if (musicList && musicList.length > 0) {
                window.currentPlaylist = musicList;
                console.log('从后端获取的音乐列表:', window.currentPlaylist);
                
                // 更新推荐卡片
                updateRecommendCards();
                
                // 更新播放列表
                updatePlaylist();
                
                // 初始化当前播放索引
                window.currentIndex = 0;
                
                // 触发播放列表更新事件，通知其他组件
                window.dispatchEvent(new Event('playlistUpdated'));
            } else {
                console.error('未从后端获取到音乐数据');
                // 使用默认播放列表作为备选
                useDefaultPlaylist();
            }
        } catch (error) {
            console.error('获取音乐列表失败:', error);
            // 使用默认播放列表作为备选
            useDefaultPlaylist();
        }
    }
    
    // 使用默认播放列表
    function useDefaultPlaylist() {
        window.currentPlaylist = [
            {
                id: "1",
                title: "I Know Places",
                artist: "Taylor Swift",
                coverUrl: "https://picsum.photos/120/120?random=12",
                duration: 215,
                audioUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3"
            },
            {
                id: "2",
                title: "Style",
                artist: "Taylor Swift",
                coverUrl: "https://picsum.photos/120/120?random=7",
                duration: 231,
                audioUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3"
            }
        ];
        
        updateRecommendCards();
        updatePlaylist();
    }
    
    // 从后端同步播放状态
    async function syncPlayState() {
        try {
            const playState = await apiService.getCurrentState();
            console.log('从后端获取的播放状态:', playState);
            
            // 保存当前状态，用于比较
            const previousCurrentMusicId = window.previousCurrentMusicId;
            const previousIsPlaying = window.isPlaying;
            
            // 更新本地播放状态
            window.isPlaying = playState.state === 1; // 1: 播放中
            window.isShuffle = playState.loopMode === 3; // 3: 随机播放
            window.isRepeat = playState.loopMode === 2; // 2: 单曲循环
            window.previousCurrentMusicId = playState.currentMusicId;
            
            // 更新音量
            audioPlayer.volume = playState.volume / 100;
            updateVolume();
            
            // 更新进度
            if (playState.progress > 0 && audioPlayer.duration > 0) {
                audioPlayer.currentTime = playState.progress;
            }
            
            // 更新循环模式按钮
            shuffleBtn.style.color = window.isShuffle ? '#b197fc' : '#333';
            repeatBtn.style.color = window.isRepeat ? '#b197fc' : '#333';
            
            // 只有当歌曲ID变化时才重新加载歌曲
            if (playState.currentMusicId && playState.currentMusicId !== previousCurrentMusicId) {
                console.log('歌曲ID变化，重新加载歌曲');
                const musicId = playState.currentMusicId; // 保持字符串类型
                let currentSong = window.currentPlaylist.find(song => song.id === musicId);
                
                if (currentSong) {
                    // 更新当前索引
                    window.currentIndex = window.currentPlaylist.indexOf(currentSong);
                    // 加载歌曲并根据后端状态决定是否自动播放
                    loadSong(currentSong, window.isPlaying);
                } else {
                    console.warn('未找到当前播放的音乐:', musicId, '，尝试播放第一首歌曲');
                    // 如果没找到，尝试加载第一首歌曲
                    if (window.currentPlaylist.length > 0) {
                        const firstSong = window.currentPlaylist[0];
                        window.currentIndex = 0;
                        loadSong(firstSong, window.isPlaying);
                        
                        // 通知后端播放第一首歌曲
                        await apiService.play(firstSong.id.toString());
                    }
                }
            } 
            // 歌曲ID相同，但播放状态变化时，只需要更新播放状态，不需要重新加载音频
        else if (playState.currentMusicId && previousIsPlaying !== window.isPlaying) {
            console.log('播放状态变化，更新播放状态');
            
            // 注意：不要在这里自动调用play()，浏览器会阻止非用户交互触发的播放
            // 只更新UI状态，让用户手动触发播放
            if (!window.isPlaying) {
                audioPlayer.pause();
                console.log('暂停播放');
            }
            
            // 同步所有播放按钮状态
            syncAllPlayButtons(!window.isPlaying, window.currentIndex);
        }
            // 播放状态和歌曲ID都相同，只更新播放按钮状态
            else if (playState.currentMusicId) {
                syncAllPlayButtons(!window.isPlaying, window.currentIndex);
            }
            // 如果没有当前播放的音乐且播放列表不为空，加载第一首歌曲
            else if (!playState.currentMusicId && window.currentPlaylist.length > 0) {
                console.log('没有当前播放的音乐，加载第一首歌曲');
                const firstSong = window.currentPlaylist[0];
                window.currentIndex = 0;
                loadSong(firstSong, false);
            }
        } catch (error) {
            console.error('同步播放状态失败:', error);
            // 出错时，尝试加载第一首歌曲，但避免无限循环
            if (window.currentPlaylist.length > 0 && !window.errorRetryCount) {
                window.errorRetryCount = 1;
                const firstSong = window.currentPlaylist[0];
                window.currentIndex = 0;
                loadSong(firstSong, false);
            }
        }
    }
    
    // 启动状态同步轮询
    function startStateSync() {
        // 每5秒同步一次状态
        setInterval(syncPlayState, 5000);
    }
    
    // 处理播放进度更新
    function handleTimeUpdate() {
        if (!isDraggingProgress) {
            const percentage = audioPlayer.currentTime / audioPlayer.duration;
            progressCurrent.style.width = percentage * 100 + '%';
            progressHandle.style.right = (1 - percentage) * 100 + '%';
            updateTimeDisplay();
        }
    }
    
    // 更新推荐卡片
    function updateRecommendCards() {
        const recommendCards = document.querySelectorAll('.recommend-card');
        if (recommendCards.length > 0 && window.currentPlaylist.length > 0) {
            recommendCards.forEach((card, index) => {
                if (window.currentPlaylist[index]) {
                    const cardImage = card.querySelector('.card-image img');
                    const cardTitle = card.querySelector('.card-info h3');
                    const cardDesc = card.querySelector('.card-info p');
                    
                    if (cardImage) cardImage.src = window.currentPlaylist[index].coverUrl;
                    if (cardTitle) cardTitle.textContent = window.currentPlaylist[index].title;
                    if (cardDesc) cardDesc.textContent = window.currentPlaylist[index].artist;
                }
            });
        }
    }
    
    // 更新播放列表
    function updatePlaylist() {
        const playlistList = document.querySelector('.playlist-list');
        if (playlistList) {
            // 清空现有列表
            playlistList.innerHTML = '';
            
            // 添加新的播放列表项
            window.currentPlaylist.forEach((song, index) => {
                const listItem = document.createElement('li');
                listItem.className = 'playlist-item';
                if (index === window.currentIndex) listItem.classList.add('active');
                
                listItem.innerHTML = `
                    <img src="${song.coverUrl}" alt="${song.title}" class="playlist-cover">
                    <div class="playlist-info">
                        <h4 class="playlist-title">${song.title}</h4>
                        <p class="playlist-artist">${song.artist}</p>
                    </div>
                    <div class="playlist-time">${formatTime(song.duration)}</div>
                `;
                
                // 添加点击事件
                listItem.addEventListener('click', async () => {
                    console.log('点击播放列表项:', song.title, '索引:', index);
                    window.currentIndex = index;
                    loadSong(song);
                    
                    // 通知后端播放这首歌曲
                    try {
                        await apiService.play(song.id.toString());
                    } catch (error) {
                        console.error('通知后端播放失败:', error);
                    }
                    
                    if (!window.isPlaying) {
                        togglePlay();
                    }
                });
                
                playlistList.appendChild(listItem);
            });
        }
    }
    
    // 初始化去重功能
    async function initRemoveDuplicates() {
        console.log('初始化去重功能');
        
        // 添加去重按钮事件监听（如果存在）
        const removeDuplicatesBtn = document.getElementById('removeDuplicates');
        if (removeDuplicatesBtn) {
            removeDuplicatesBtn.addEventListener('click', async () => {
                console.log('点击去重按钮');
                try {
                    await apiService.removeDuplicateMusic();
                    alert('去重成功！');
                    // 重新加载音乐列表
                    await loadMusicList();
                } catch (error) {
                    console.error('去重失败:', error);
                    alert('去重失败：' + error.message);
                }
            });
        }
    }
    

    
    // 播放/暂停切换
    async function togglePlay() {
        const audioPlayer = document.getElementById('audioPlayer');
        try {
            if (audioPlayer.paused) {
                await audioPlayer.play();
                window.isPlaying = true;
            } else {
                audioPlayer.pause();
                window.isPlaying = false;
            }
            
            // 同步所有播放按钮
            syncAllPlayButtons(audioPlayer.paused, window.currentIndex);
        } catch (error) {
            console.error('播放失败:', error);
            alert('播放失败：' + error.message);
        }
    }
    
    // 上一曲
    async function prevSong() {
        // 通知后端切换上一曲
        await apiService.previous();
        // 从后端同步最新状态
        await syncPlayState();
        
        // 加载新的歌曲
        const playState = await apiService.getCurrentState();
        const musicId = parseInt(playState.currentMusicId);
        const currentSong = window.currentPlaylist.find(song => song.id === musicId);
        if (currentSong) {
            // 只加载歌曲，不自动播放
            loadSong(currentSong, false);
            window.currentIndex = window.currentPlaylist.indexOf(currentSong);
            // 注意：不要自动调用play()，让用户手动触发
        }
    }
    
    // 下一曲
    async function nextSong() {
        // 通知后端切换下一曲
        await apiService.next();
        // 从后端同步最新状态
        await syncPlayState();
        
        // 加载新的歌曲
        const playState = await apiService.getCurrentState();
        const musicId = parseInt(playState.currentMusicId);
        const currentSong = window.currentPlaylist.find(song => song.id === musicId);
        if (currentSong) {
            // 只加载歌曲，不自动播放
            loadSong(currentSong, false);
            window.currentIndex = window.currentPlaylist.indexOf(currentSong);
            // 注意：不要自动调用play()，让用户手动触发
        }
    }
    
    // 播放结束处理
    async function handleEnded() {
        // 通知后端播放结束，让后端处理下一曲
        await apiService.next();
        // 从后端同步最新状态
        await syncPlayState();
        
        // 加载新的歌曲
        const playState = await apiService.getCurrentState();
        const musicId = parseInt(playState.currentMusicId);
        const currentSong = window.currentPlaylist.find(song => song.id === musicId);
        if (currentSong) {
            // 只加载歌曲，不自动播放
            loadSong(currentSong, false);
            window.currentIndex = window.currentPlaylist.indexOf(currentSong);
            // 注意：不要自动调用play()，让用户手动触发
            // 更新UI状态为暂停
            window.isPlaying = false;
            syncAllPlayButtons(true, window.currentIndex);
        }
    }
    
    // 随机播放切换
    async function toggleShuffle() {
        window.isShuffle = !window.isShuffle;
        shuffleBtn.style.color = window.isShuffle ? '#b197fc' : '#333';
        
        // 通知后端更新循环模式
        const loopMode = window.isShuffle ? 3 : (window.isRepeat ? 2 : 1);
        await apiService.setLoopMode(loopMode);
    }
    
    // 循环播放切换
    async function toggleRepeat() {
        window.isRepeat = !window.isRepeat;
        repeatBtn.style.color = window.isRepeat ? '#b197fc' : '#333';
        
        // 通知后端更新循环模式
        const loopMode = window.isShuffle ? 3 : (window.isRepeat ? 2 : 1);
        await apiService.setLoopMode(loopMode);
    }
    
    // 拖动进度条
    function seekProgress(e) {
        const rect = progressBar.getBoundingClientRect();
        const offsetX = e.clientX - rect.left;
        const percentage = Math.max(0, Math.min(1, offsetX / rect.width));
        
        audioPlayer.currentTime = percentage * audioPlayer.duration;
        progressCurrent.style.width = percentage * 100 + '%';
        progressHandle.style.right = (1 - percentage) * 100 + '%';
        updateTimeDisplay();
    }
    
    // 更新音量
    function updateVolume(e) {
        if (e && (isDraggingVolume || e.type === 'mousedown')) {
            const rect = volumeBar.getBoundingClientRect();
            const offsetX = e.clientX - rect.left;
            audioPlayer.volume = Math.max(0, Math.min(1, offsetX / rect.width));
        }
        
        const volume = audioPlayer.volume;
        volumeCurrent.style.width = volume * 100 + '%';
        volumeHandle.style.right = (1 - volume) * 100 + '%';
        volumeBtn.textContent = volume > 0 ? '🔊' : '🔇';
    }
    
    // 静音切换
    async function toggleMute() {
        if (audioPlayer.volume > 0) {
            audioPlayer.volume = 0;
        } else {
            audioPlayer.volume = 0.7;
        }
        updateVolume();
        
        // 通知后端更新音量
        await apiService.setVolume(Math.floor(audioPlayer.volume * 100));
    }
    
    // 更新时间显示
    function updateTimeDisplay() {
        currentTimeEl.textContent = formatTime(audioPlayer.currentTime);
        totalTimeEl.textContent = formatTime(audioPlayer.duration);
    }
    
    // 格式化时间（秒 -> mm:ss）
    function formatTime(seconds) {
        if (isNaN(seconds)) return '0:00';
        const mins = Math.floor(seconds / 60);
        const secs = Math.floor(seconds % 60);
        return `${mins}:${secs.toString().padStart(2, '0')}`;
    }
    
    // 初始化播放器
    init();
}

// 加载歌曲 - 移到全局作用域，方便其他函数调用
function loadSong(song, playAfterLoad = false) {
    console.log('加载歌曲:', song.title, '音频URL:', song.audioUrl, '加载后播放:', playAfterLoad, '当前是否正在加载:', isLoadingAudio);
    
    // 设置音频源
    const audioPlayer = document.getElementById('audioPlayer');
    if (audioPlayer) {
        // 如果已经在加载音频，直接返回，防止并发加载
        if (isLoadingAudio) {
            console.warn('已有音频加载请求，忽略当前请求');
            return;
        }
        
        // 设置加载标志
        isLoadingAudio = true;
        
        // 注意：不要在这里调用pause()，否则可能会中断正在进行的播放请求
        
        // 使用从后端获取的实际音频URL
        const actualAudioSource = song.audioUrl;
        console.log('使用实际音频源:', actualAudioSource);
        
        // 存储是否需要在加载后播放的标志
        const shouldPlayAfterLoad = playAfterLoad;
        
        // 重置所有事件监听器，避免冲突
        audioPlayer.onended = null;
        audioPlayer.onloadedmetadata = null;
        audioPlayer.onerror = null;
        audioPlayer.oncanplay = null;
        audioPlayer.onplay = null;
        audioPlayer.onpause = null;
        
        // 添加播放事件监听
        audioPlayer.onplay = function() {
            console.log('音频开始播放');
            window.isPlaying = true;
            syncAllPlayButtons(false, window.currentIndex);
        };
        
        // 添加暂停事件监听
        audioPlayer.onpause = function() {
            console.log('音频暂停播放');
            window.isPlaying = false;
            syncAllPlayButtons(true, window.currentIndex);
        };
        
        // 添加音频错误处理
        audioPlayer.onerror = function(error) {
            console.error('音频加载失败:', error);
            // 清除加载标志
            isLoadingAudio = false;
            isPlayingRequest = false;
            
            // 显示错误信息
            alert('音频加载失败：' + error.message + '，请尝试其他歌曲');
        };
        
        // 添加音频元数据加载完成事件
        audioPlayer.onloadedmetadata = function() {
            console.log('音频元数据加载完成，时长:', audioPlayer.duration);
            
            // 检查音频时长是否正常（至少5秒）
            if (audioPlayer.duration < 5 && audioPlayer.duration > 0) {
                console.warn('音频时长异常:', audioPlayer.duration);
            }
            
            const totalTimeEl = document.querySelector('.total-time');
            if (totalTimeEl) {
                totalTimeEl.textContent = formatTime(audioPlayer.duration);
            }
        };
        
        // 添加音频可播放事件，确保音频已完全加载
        audioPlayer.oncanplay = function() {
            console.log('音频可播放，准备开始播放');
            
            // 注意：不再自动调用play()，无论shouldPlayAfterLoad如何
            // 这是因为浏览器不允许在没有用户交互的情况下自动播放音频
            console.log('音频可播放，但不自动播放（遵循浏览器自动播放策略）');
            
            // 清除加载标志
            isLoadingAudio = false;
            
            // 如果有播放请求标志，清除它
            if (isPlayingRequest) {
                isPlayingRequest = false;
            }
            
            // 如果期望播放，更新UI状态，但不自动调用play()
            if (shouldPlayAfterLoad) {
                console.log('期望播放，但需要用户手动触发');
                // 更新UI状态为暂停，让用户手动点击播放按钮
                window.isPlaying = false;
                syncAllPlayButtons(true, window.currentIndex);
            }
        };
        
        // 添加播放结束事件
        audioPlayer.onended = function() {
            console.log('音频播放结束');
            // 播放结束后不再自动重新加载，避免循环
            window.isPlaying = false;
            syncAllPlayButtons(true, window.currentIndex);
        };
        
        // 更新播放器显示信息
        const playerTitle = document.querySelector('.player-title');
        const playerArtist = document.querySelector('.player-artist');
        const playerCover = document.querySelector('.player-cover');
        
        if (playerTitle) playerTitle.textContent = song.title;
        if (playerArtist) playerArtist.textContent = song.artist;
        if (playerCover) playerCover.src = song.coverUrl || 'https://picsum.photos/120/120?random=' + Math.floor(Math.random() * 100);
        
        // 同步所有播放按钮
        syncAllPlayButtons(true, window.currentIndex);
        
        // 重置播放状态
        window.isPlaying = false;
        
        // 保存当前音量，防止切换歌曲时浏览器重置音量
        const currentVolume = audioPlayer.volume;
        
        // 设置音频源并开始加载
        audioPlayer.src = actualAudioSource;
        
        // 恢复保存的音量
        audioPlayer.volume = currentVolume;
        
        audioPlayer.load();
    }
}

// 初始化播放列表功能
function initPlaylist() {
    console.log('初始化播放列表功能');
    
    // 获取播放列表元素
    const playlistOverlay = document.getElementById('playlistOverlay');
    const closePlaylistBtn = document.getElementById('closePlaylist');
    
    if (!playlistOverlay) {
        console.error('未找到播放列表元素');
        return;
    }
    
    if (!closePlaylistBtn) {
        console.error('未找到关闭按钮');
        return;
    }
    
    console.log('找到播放列表元素:', playlistOverlay);
    console.log('找到关闭按钮:', closePlaylistBtn);
    
    // 切换播放列表显示/隐藏
    function togglePlaylist() {
        console.log('切换播放列表显示状态');
        if (playlistOverlay.classList.contains('show')) {
            hidePlaylist();
        } else {
            showPlaylist();
        }
    }
    
    // 显示播放列表
    function showPlaylist() {
        console.log('显示播放列表');
        // 更新播放列表内容
        updatePlaylist();
        // 显示播放列表
        playlistOverlay.style.display = 'flex';
        playlistOverlay.classList.add('show');
    }
    
    // 隐藏播放列表
    function hidePlaylist() {
        console.log('隐藏播放列表');
        playlistOverlay.classList.remove('show');
        setTimeout(() => {
            playlistOverlay.style.display = 'none';
        }, 300);
    }
    
    // 关闭按钮点击事件
    closePlaylistBtn.addEventListener('click', hidePlaylist);
    console.log('添加关闭按钮点击事件');
    
    // 遮罩层点击事件 - 隐藏播放列表
    playlistOverlay.addEventListener('click', function(e) {
        if (e.target === this) {
            hidePlaylist();
        }
    });
    console.log('添加遮罩层点击事件');
    
    // 播放列表切换按钮点击事件
    const playlistToggleBtn = document.getElementById('playlistToggleBtn');
    if (playlistToggleBtn) {
        playlistToggleBtn.addEventListener('click', togglePlaylist);
        console.log('添加播放列表切换按钮点击事件');
    }
    
    // 添加一个测试按钮，方便调试
    console.log('播放列表功能初始化完成');
}

// 初始化AI悬浮窗口功能
function initAIFloatWindow() {
    const aiWindow = document.getElementById('aiWindow');
    if (!aiWindow) return; // 如果元素不存在，直接返回
    
    const aiHeader = document.getElementById('aiHeader');
    const aiMinimize = document.getElementById('aiMinimize');
    const aiClose = document.getElementById('aiClose');
    const aiSend = document.querySelector('.ai-send');
    const aiInput = document.querySelector('.ai-input');
    const aiChat = document.querySelector('.ai-chat');
    
    if (!aiHeader || !aiMinimize || !aiClose || !aiSend || !aiInput || !aiChat) return;
    
    let isDragging = false;
    let startX, startY, offsetX, offsetY;
    let isMinimized = false;
    
    // 拖动功能
    aiHeader.addEventListener('mousedown', function(e) {
        isDragging = true;
        
        // 记录初始位置
        const rect = aiWindow.getBoundingClientRect();
        startX = e.clientX;
        startY = e.clientY;
        offsetX = startX - rect.left;
        offsetY = startY - rect.top;
        
        // 添加临时样式
        aiWindow.style.cursor = 'grabbing';
        aiWindow.style.userSelect = 'none';
    });
    
    document.addEventListener('mousemove', function(e) {
        if (isDragging) {
            // 计算新位置
            const newX = e.clientX - offsetX;
            const newY = e.clientY - offsetY;
            
            // 设置窗口位置
            aiWindow.style.left = newX + 'px';
            aiWindow.style.right = 'auto';
            aiWindow.style.top = newY + 'px';
            aiWindow.style.bottom = 'auto';
        }
    });
    
    document.addEventListener('mouseup', function() {
        if (isDragging) {
            isDragging = false;
            // 恢复样式
            aiWindow.style.cursor = 'default';
            aiWindow.style.userSelect = 'auto';
        }
    });
    
    // 最小化功能
    aiMinimize.addEventListener('click', function(e) {
        e.stopPropagation();
        isMinimized = !isMinimized;
        const aiContent = document.getElementById('aiContent');
        if (!aiContent) return;
        
        if (isMinimized) {
            aiContent.style.display = 'none';
            aiWindow.style.height = '50px';
        } else {
            aiContent.style.display = 'flex';
            aiWindow.style.height = 'auto';
        }
    });
    
    // 关闭功能
    aiClose.addEventListener('click', function(e) {
        e.stopPropagation();
        aiWindow.style.display = 'none';
    });
    
    // 发送消息
    aiSend.addEventListener('click', function() {
        sendMessage();
    });
    
    // 回车键发送
    aiInput.addEventListener('keypress', function(e) {
        if (e.key === 'Enter') {
            sendMessage();
        }
    });
    
    // 发送消息函数
    function sendMessage() {
        const message = aiInput.value.trim();
        if (message) {
            // 添加用户消息
            addMessage(message, 'user');
            
            // 清空输入框
            aiInput.value = '';
            
            // 模拟AI回复
            setTimeout(() => {
                const aiResponses = [
                    '这是一首非常好听的歌曲，我推荐你也听听类似风格的音乐。',
                    '这首歌的歌手最近发布了新专辑，你可以去看看。',
                    '根据你的喜好，我为你推荐了几首相似的歌曲。',
                    '这首歌的旋律很动人，我已经添加到你的推荐列表中。',
                    '你喜欢这种风格的音乐吗？我可以为你推荐更多。'
                ];
                const randomResponse = aiResponses[Math.floor(Math.random() * aiResponses.length)];
                addMessage(randomResponse, 'ai');
            }, 1000);
        }
    }
    
    // 添加消息到聊天窗口
    function addMessage(text, sender) {
        const messageDiv = document.createElement('div');
        messageDiv.className = `${sender}-message message`;
        messageDiv.innerHTML = `
            <div class="message-content">
                ${text}
            </div>
        `;
        
        aiChat.appendChild(messageDiv);
        
        // 滚动到底部
        aiChat.scrollTop = aiChat.scrollHeight;
    }
}



// 工具函数：格式化时间
function formatTime(seconds) {
    const mins = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    return `${mins}:${secs.toString().padStart(2, '0')}`;
}

// 工具函数：随机数生成
function getRandomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
}

// 工具函数：防抖
function debounce(func, delay) {
    let timeoutId;
    return function(...args) {
        clearTimeout(timeoutId);
        timeoutId = setTimeout(() => func.apply(this, args), delay);
    };
}

// 工具函数：节流
function throttle(func, limit) {
    let inThrottle;
    return function(...args) {
        if (!inThrottle) {
            func.apply(this, args);
            inThrottle = true;
            setTimeout(() => inThrottle = false, limit);
        }
    };
}

// 响应式处理
window.addEventListener('resize', debounce(function() {
    console.log('窗口大小变化');
    // 这里可以添加响应式调整逻辑
}, 250));

// 页面滚动处理
window.addEventListener('scroll', throttle(function() {
    console.log('页面滚动');
    // 这里可以添加滚动相关逻辑
}, 100));

// 键盘快捷键
document.addEventListener('keydown', function(e) {
    // 空格播放/暂停
    if (e.code === 'Space' && e.target.tagName !== 'INPUT' && e.target.tagName !== 'TEXTAREA') {
        e.preventDefault();
        const playBtn = document.querySelector('.control-btn.play-btn');
        playBtn.click();
    }
    
    // 左右箭头切换歌曲
    if (e.code === 'ArrowLeft') {
        const prevBtn = document.querySelector('.control-btn:nth-child(2)');
        prevBtn.click();
    }
    
    if (e.code === 'ArrowRight') {
        const nextBtn = document.querySelector('.control-btn:nth-child(4)');
        nextBtn.click();
    }
    
    // M键静音
    if (e.code === 'KeyM') {
        const volumeBtn = document.querySelector('.volume-btn');
        volumeBtn.click();
    }
    
    // S键随机播放
    if (e.code === 'KeyS') {
        const shuffleBtn = document.querySelector('.control-btn:first-child');
        shuffleBtn.click();
    }
    
    // R键循环播放
    if (e.code === 'KeyR') {
        const repeatBtn = document.querySelector('.control-btn:last-child');
        repeatBtn.click();
    }
});