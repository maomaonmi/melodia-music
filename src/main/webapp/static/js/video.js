// 视频页面JavaScript逻辑

const API_BASE_URL = 'http://localhost:3000';
const JAVA_API_URL = window.contextPath || '';

let currentTab = 'recommend';
let currentOffset = 0;
let currentGroupId = '';
let currentSource = 'netease';
const limit = 30;

document.addEventListener('DOMContentLoaded', function() {
    loadCategories();
    loadVideos();
});

function switchTab(tab, element) {
    document.querySelectorAll('.video-tab').forEach(t => t.classList.remove('active'));
    element.classList.add('active');
    
    currentTab = tab;
    currentOffset = 0;
    currentGroupId = '';
    
    document.querySelectorAll('.category-item').forEach(item => item.classList.remove('active'));
    document.querySelector('.category-item[data-id=""]').classList.add('active');
    
    loadVideos();
}

function switchSource(source, element) {
    document.querySelectorAll('.source-tab').forEach(t => t.classList.remove('active'));
    element.classList.add('active');
    
    currentSource = source;
    currentOffset = 0;
    currentGroupId = '';
    
    const videoTabs = document.querySelector('.video-tabs');
    if (source === 'bilibili') {
        videoTabs.style.display = 'none';
    } else {
        videoTabs.style.display = 'flex';
    }
    
    loadCategories();
    loadVideos();
}

async function loadCategories() {
    try {
        const categoryList = document.getElementById('categoryList');
        
        if (currentSource === 'bilibili') {
            // 【缓存】检查分类缓存
            const cacheKey = 'bilibili_categories';
            const cachedData = localStorage.getItem(cacheKey);
            
            if (cachedData) {
                console.log('[Bilibili] 使用缓存的分类数据');
                const parsed = JSON.parse(cachedData);
                renderCategories(parsed.data, 'bilibili');
                
                // 缓存超过1小时才刷新
                if (Date.now() - parsed.timestamp < 60 * 60 * 1000) {
                    return;
                }
            }
            
            const response = await fetch(`${API_BASE_URL}/bilibili/region`);
            const data = await response.json();
            
            console.log('B站分区数据:', data);
            
            if (data.code === 200 && data.data) {
                // 【缓存】保存分类数据
                localStorage.setItem(cacheKey, JSON.stringify({
                    data: data.data,
                    timestamp: Date.now()
                }));
                console.log('[Bilibili] 分类数据已缓存');
                
                renderCategories(data.data, 'bilibili');
            } else if (cachedData) {
                // 请求失败但有缓存
                console.log('[Bilibili] 使用缓存的分类数据（请求失败）');
            }
        } else {
            const categoryResponse = await fetch(`${JAVA_API_URL}/api/netease/video/category/list`);
            const categoryData = await categoryResponse.json();
            
            const groupResponse = await fetch(`${JAVA_API_URL}/api/netease/video/group/list`);
            const groupData = await groupResponse.json();
            
            console.log('视频分类数据:', categoryData);
            console.log('视频分组数据:', groupData);
            
            let categories = [];
            
            if (categoryData.code === 200 && categoryData.data && categoryData.data.data && categoryData.data.data.length > 0) {
                categories = categoryData.data.data;
            } else if (groupData.code === 200 && groupData.data && groupData.data.data && groupData.data.data.length > 0) {
                categories = groupData.data.data;
            }
            
            if (categories.length > 0) {
                renderCategories(categories, 'netease');
            }
        }
    } catch (error) {
        console.error('加载视频分类失败:', error);
    }
}

function renderCategories(groups, source) {
    const categoryList = document.getElementById('categoryList');
    
    categoryList.innerHTML = '<div class="category-item active" data-id="" data-source="' + source + '" onclick="selectCategory(\'\', this)"><span class="cat-icon">🔥</span>全部</div>';
    
    groups.forEach(group => {
        const item = document.createElement('div');
        item.className = 'category-item';
        item.dataset.id = group.id;
        item.dataset.source = source;
        const icon = group.icon || '🎵';
        item.innerHTML = `<span class="cat-icon">${icon}</span>${group.name}`;
        item.onclick = () => selectCategory(group.id, item);
        categoryList.appendChild(item);
    });
}

function selectCategory(groupId, element) {
    document.querySelectorAll('.category-item').forEach(item => item.classList.remove('active'));
    element.classList.add('active');
    
    currentGroupId = groupId;
    currentOffset = 0;
    
    loadVideos();
}

async function loadVideos() {
    const videoGrid = document.getElementById('videoGrid');
    videoGrid.innerHTML = '<div class="loading"><div class="loading-spinner"></div><p>加载中...</p></div>';
    
    if (currentSource === 'bilibili') {
        await loadBilibiliVideos();
    } else {
        await loadNeteaseVideos();
    }
}

async function loadBilibiliVideos() {
    const videoGrid = document.getElementById('videoGrid');
    
    try {
        // 【缓存】生成分类缓存key
        const cacheKey = `bilibili_videos_${currentGroupId || 'default'}_${currentOffset}`;
        console.log('[Bilibili] 缓存key:', cacheKey);
        
        const cachedData = localStorage.getItem(cacheKey);
        console.log('[Bilibili] 缓存数据:', cachedData ? '存在' : '不存在');
        
        // 如果有缓存，先显示缓存数据
        if (cachedData) {
            console.log('[Bilibili] 使用缓存数据');
            try {
                const parsed = JSON.parse(cachedData);
                console.log('[Bilibili] 缓存解析成功:', parsed.data.length, '条视频');
                renderBilibiliVideos(parsed.data);
                renderPagination(parsed.data.length, parsed.total);
                
                // 缓存超过5分钟，后台刷新
                const cacheTime = parsed.timestamp || 0;
                const age = Date.now() - cacheTime;
                console.log('[Bilibili] 缓存年龄:', Math.round(age / 1000), '秒');
                
                if (age < 5 * 60 * 1000) {
                    console.log('[Bilibili] 缓存有效，跳过网络请求');
                    return;
                }
                console.log('[Bilibili] 缓存过期，后台刷新数据');
            } catch (e) {
                console.error('[Bilibili] 缓存解析失败:', e);
                localStorage.removeItem(cacheKey);
            }
        }
        
        let url = `${API_BASE_URL}/bilibili/ranking?ps=${limit}&pn=${Math.floor(currentOffset / limit) + 1}&type=all`;
        
        if (currentGroupId) {
            url += `&rid=${currentGroupId}`;
        } else {
            url += '&rid=3';
        }
        
        console.log('B站视频请求URL:', url);
        
        const response = await fetch(url);
        const data = await response.json();
        
        console.log('B站视频API返回数据:', data);
        
        if (data.code === 200 && data.data && data.data.length > 0) {
            // 【缓存】保存到localStorage
            const cacheData = {
                data: data.data,
                total: data.total,
                timestamp: Date.now()
            };
            try {
                localStorage.setItem(cacheKey, JSON.stringify(cacheData));
                console.log('[Bilibili] 数据已缓存:', cacheKey, data.data.length, '条视频');
            } catch (e) {
                console.error('[Bilibili] 缓存保存失败:', e);
            }
            
            renderBilibiliVideos(data.data);
            renderPagination(data.data.length, data.total);
        } else if (!cachedData) {
            // 没有缓存且请求失败
            videoGrid.innerHTML = `
                <div class="no-results">
                    <h3>暂无视频</h3>
                    <p>B站数据加载失败，请稍后重试</p>
                </div>
            `;
        }
    } catch (error) {
        console.error('加载B站视频失败:', error);
        
        // 【缓存】网络错误时尝试使用缓存
        const cacheKey = `bilibili_videos_${currentGroupId || 'default'}_${currentOffset}`;
        const cachedData = localStorage.getItem(cacheKey);
        
        if (cachedData) {
            console.log('[Bilibili] 网络错误，使用缓存数据');
            const parsed = JSON.parse(cachedData);
            renderBilibiliVideos(parsed.data);
            renderPagination(parsed.data.length, parsed.total);
            
            // 显示离线提示
            const notice = document.createElement('div');
            notice.className = 'offline-notice';
            notice.innerHTML = '<p style="text-align: center; color: #ff9800; padding: 10px; background: rgba(255,152,0,0.1); border-radius: 8px; margin-bottom: 15px;"><i class="fa fa-wifi"></i> 当前处于离线模式，显示缓存数据</p>';
            videoGrid.insertBefore(notice, videoGrid.firstChild);
        } else {
            videoGrid.innerHTML = `
                <div class="no-results">
                    <h3>网络错误</h3>
                    <p>请检查网络连接</p>
                </div>
            `;
        }
    }
}

async function loadNeteaseVideos() {
    const videoGrid = document.getElementById('videoGrid');
    
    const cookie = localStorage.getItem('netease_cookie') || '';
    console.log('当前cookie:', cookie ? '已存在' : '未登录');
    
    try {
        let url = '';
        
        if (currentGroupId) {
            url = `${JAVA_API_URL}/api/netease/video/group?id=${currentGroupId}&offset=${currentOffset}`;
            console.log('分类视频请求，groupId:', currentGroupId);
        } else if (currentTab === 'recommend') {
            url = `${JAVA_API_URL}/api/netease/video/timeline/recommend?offset=${currentOffset}`;
        } else {
            url = `${JAVA_API_URL}/api/netease/video/timeline/all?offset=${currentOffset}`;
        }
        
        console.log('请求URL:', url);
        
        let response = await fetch(url);
        let data = await response.json();
        
        console.log('视频API返回数据:', data);
        
        if (currentGroupId && data.code === 200 && data.data && (!data.data.datas || data.data.datas === null)) {
            console.log('分类视频返回空数据，尝试加载推荐视频...');
            const recommendUrl = `${JAVA_API_URL}/api/netease/video/timeline/recommend?offset=0`;
            const recommendResponse = await fetch(recommendUrl);
            const recommendData = await recommendResponse.json();
            console.log('推荐视频结果:', recommendData);
            
            if (recommendData.code === 200 && recommendData.data && recommendData.data.datas && recommendData.data.datas.length > 0) {
                data = recommendData;
                setTimeout(() => {
                    const notice = document.createElement('div');
                    notice.className = 'category-notice';
                    notice.innerHTML = `<p style="text-align: center; color: #999; padding: 10px; background: rgba(255,255,255,0.1); border-radius: 8px; margin-bottom: 15px;">该分类暂无内容，已为您显示推荐视频</p>`;
                    videoGrid.insertBefore(notice, videoGrid.firstChild);
                }, 100);
            }
        }
        
        if (data.code === 200) {
            let videos = data.data?.datas || data.data?.data || [];
            
            if (!videos || videos.length === 0) {
                videos = data.data?.videos || data.data?.items || [];
            }
            
            console.log('视频数量:', videos ? videos.length : 0);
            
            if (!videos || videos.length === 0) {
                videoGrid.innerHTML = `
                    <div class="no-results">
                        <h3>暂无视频</h3>
                        <p>该分类下暂无视频内容</p>
                    </div>
                `;
                document.getElementById('pagination').innerHTML = '';
                return;
            }
            
            renderNeteaseVideos(videos);
            renderPagination(videos.length);
        } else if (data.code === 301) {
            videoGrid.innerHTML = `
                <div class="no-results">
                    <h3>需要登录</h3>
                    <p>请先登录后查看分类视频</p>
                    <a href="login.jsp" style="color: #667eea;">去登录</a>
                </div>
            `;
        } else {
            videoGrid.innerHTML = `
                <div class="no-results">
                    <h3>加载失败</h3>
                    <p>错误代码: ${data.code}</p>
                    <p style="font-size: 12px; color: #999;">${data.message || '请尝试刷新页面或登录后重试'}</p>
                </div>
            `;
        }
    } catch (error) {
        console.error('加载视频失败:', error);
        videoGrid.innerHTML = `
            <div class="no-results">
                <h3>网络错误</h3>
                <p>请检查网络连接</p>
            </div>
        `;
    }
}

function renderBilibiliVideos(videos) {
    const videoGrid = document.getElementById('videoGrid');
    videoGrid.innerHTML = '';
    
    videos.forEach(video => {
        const card = document.createElement('div');
        card.className = 'video-card';
        card.onclick = () => openBilibiliPlayer(video.bvid, video.title);
        
        const coverUrl = video.cover || video.coverUrl || '';
        const playCount = video.playCount || 0;
        const danmakuCount = video.danmakuCount || 0;
        const duration = video.durationText || formatDuration(video.duration);
        
        card.innerHTML = `
            <div class="video-cover">
                <img src="${coverUrl}@320w_180h.webp" 
                     alt="${video.title}" 
                     loading="lazy"
                     referrerpolicy="no-referrer"
                     onerror="this.src='https://via.placeholder.com/320x180?text=Video'">
                <div class="video-duration">${duration}</div>
                <div class="video-stats">
                    <span><i class="fa fa-play"></i> ${formatCount(playCount)}</span>
                    <span><i class="fa fa-comment"></i> ${formatCount(danmakuCount)}</span>
                </div>
                <div class="play-overlay">
                    <i class="fa fa-play-circle"></i>
                </div>
            </div>
            <div class="video-info">
                <h3 class="video-title">${video.title}</h3>
                <p class="video-author">
                    <i class="fa fa-user"></i> ${video.author}
                </p>
            </div>
            <div class="video-source-badge bili-badge">
                <i class="fa fa-television"></i> B站
            </div>
        `;
        
        videoGrid.appendChild(card);
    });
}

function renderNeteaseVideos(videos) {
    const videoGrid = document.getElementById('videoGrid');
    videoGrid.innerHTML = '';
    
    videos.forEach(video => {
        const videoData = video.data || video;
        const card = document.createElement('div');
        card.className = 'video-card';
        
        const videoId = videoData.vid || videoData.id || videoData.videoId;
        card.onclick = () => openNeteaseVideo(videoId, videoData);
        
        const coverUrl = videoData.coverUrl || videoData.cover || videoData.picUrl || '';
        const playCount = videoData.playTime || videoData.playCount || 0;
        const duration = videoData.duration || videoData.length || 0;
        const title = videoData.title || videoData.name || '未知视频';
        const creator = videoData.creator || {};
        const creatorName = creator.nickname || videoData.artistName || '未知作者';
        
        card.innerHTML = `
            <div class="video-cover">
                <img src="${coverUrl}" 
                     alt="${title}" 
                     loading="lazy"
                     onerror="this.src='https://via.placeholder.com/320x180?text=Video'">
                <div class="video-duration">${formatDuration(duration / 1000)}</div>
                <div class="video-stats">
                    <span><i class="fa fa-play"></i> ${formatCount(playCount)}</span>
                </div>
                <div class="play-overlay">
                    <i class="fa fa-play-circle"></i>
                </div>
            </div>
            <div class="video-info">
                <h3 class="video-title">${title}</h3>
                <p class="video-author">
                    <i class="fa fa-user"></i> ${creatorName}
                </p>
            </div>
            <div class="video-source-badge netease-badge">
                <i class="fa fa-music"></i> 网易
            </div>
        `;
        
        videoGrid.appendChild(card);
    });
}

function openBilibiliPlayer(bvid, title) {
    const overlay = document.getElementById('playerOverlay');
    const container = document.getElementById('playerContent');
    
    container.innerHTML = `
        <button class="player-close-btn" onclick="closePlayer()">&times;</button>
        <div class="player-header">
            <h3>${title}</h3>
            <span class="player-source">B站视频</span>
        </div>
        <div class="player-frame-container">
            <iframe src="//player.bilibili.com/player.html?bvid=${bvid}&page=1&high_quality=1&danmaku=1" 
                    scrolling="no" 
                    border="0" 
                    frameborder="no" 
                    framespacing="0" 
                    allowfullscreen="true" 
                    class="bili-player-frame">
            </iframe>
        </div>
    `;
    
    overlay.style.display = 'flex';
    document.body.style.overflow = 'hidden';
}

function openNeteaseVideo(videoId, videoData) {
    window.location.href = `video-detail.jsp?id=${videoId}`;
}

function closePlayer() {
    const overlay = document.getElementById('playerOverlay');
    const container = document.getElementById('playerContent');
    
    container.innerHTML = '';
    overlay.style.display = 'none';
    document.body.style.overflow = '';
}

function formatDuration(seconds) {
    if (!seconds || isNaN(seconds)) return '00:00';
    
    if (typeof seconds === 'string') {
        if (seconds.includes(':')) {
            return seconds;
        }
        seconds = parseInt(seconds);
        if (isNaN(seconds)) return '00:00';
    }
    
    if (seconds > 10000) {
        seconds = Math.floor(seconds / 1000);
    }
    
    const mins = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    
    return mins.toString().padStart(2, '0') + ':' + secs.toString().padStart(2, '0');
}

function formatCount(count) {
    if (!count) return '0';
    
    if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

function renderPagination(count, total) {
    const pagination = document.getElementById('pagination');
    
    if (currentSource === 'bilibili' && total) {
        const loadedCount = currentOffset + count;
        if (loadedCount < total) {
            pagination.innerHTML = `
                <span class="pagination-info">已加载 ${loadedCount} / ${total} 个视频</span>
                <button class="load-more-btn" onclick="loadMore()">
                    加载更多
                </button>
            `;
        } else {
            pagination.innerHTML = '<span class="pagination-info">已全部加载完成</span>';
        }
    } else if (count >= limit) {
        pagination.innerHTML = `
            <button class="load-more-btn" onclick="loadMore()">
                加载更多
            </button>
        `;
    } else {
        pagination.innerHTML = '<span class="pagination-info">没有更多视频了</span>';
    }
}

async function loadMore() {
    currentOffset += limit;
    
    if (currentSource === 'bilibili') {
        await loadMoreBilibiliVideos();
    } else {
        await loadMoreNeteaseVideos();
    }
}

async function loadMoreBilibiliVideos() {
    const videoGrid = document.getElementById('videoGrid');
    
    try {
        // 【缓存】检查是否有缓存
        const cacheKey = `bilibili_videos_${currentGroupId || 'default'}_${currentOffset}`;
        const cachedData = localStorage.getItem(cacheKey);
        
        if (cachedData) {
            console.log('[Bilibili] 使用缓存的更多视频数据');
            const parsed = JSON.parse(cachedData);
            appendBilibiliVideos(parsed.data);
            renderPagination(parsed.data.length, parsed.total);
            
            // 缓存有效，直接返回
            const cacheTime = parsed.timestamp || 0;
            if (Date.now() - cacheTime < 5 * 60 * 1000) {
                return;
            }
        }
        
        let url = `${API_BASE_URL}/bilibili/ranking?ps=${limit}&pn=${Math.floor(currentOffset / limit) + 1}&type=all`;
        
        if (currentGroupId) {
            url += `&rid=${currentGroupId}`;
        } else {
            url += '&rid=3';
        }
        
        const response = await fetch(url);
        const data = await response.json();
        
        if (data.code === 200 && data.data && data.data.length > 0) {
            // 【缓存】保存数据
            localStorage.setItem(cacheKey, JSON.stringify({
                data: data.data,
                total: data.total,
                timestamp: Date.now()
            }));
            console.log('[Bilibili] 更多视频数据已缓存');
            
            appendBilibiliVideos(data.data);
            renderPagination(data.data.length, data.total);
        } else {
            document.getElementById('pagination').innerHTML = '<span class="pagination-info">没有更多视频了</span>';
        }
    } catch (error) {
        console.error('加载更多失败:', error);
        
        // 【缓存】网络错误时尝试使用缓存
        const cacheKey = `bilibili_videos_${currentGroupId || 'default'}_${currentOffset}`;
        const cachedData = localStorage.getItem(cacheKey);
        
        if (cachedData) {
            console.log('[Bilibili] 网络错误，使用缓存的更多视频数据');
            const parsed = JSON.parse(cachedData);
            appendBilibiliVideos(parsed.data);
            renderPagination(parsed.data.length, parsed.total);
        }
    }
}

async function loadMoreNeteaseVideos() {
    const cookie = localStorage.getItem('netease_cookie') || '';
    
    try {
        let url = '';
        
        if (currentGroupId) {
            url = `${JAVA_API_URL}/api/netease/video/group?id=${currentGroupId}&offset=${currentOffset}`;
        } else if (currentTab === 'recommend') {
            url = `${JAVA_API_URL}/api/netease/video/timeline/recommend?offset=${currentOffset}`;
        } else {
            url = `${JAVA_API_URL}/api/netease/video/timeline/all?offset=${currentOffset}`;
        }
        
        const response = await fetch(url);
        const data = await response.json();
        
        if (data.code === 200) {
            let videos = data.data?.datas || data.data?.data || [];
            
            if (videos.length === 0) {
                document.getElementById('pagination').innerHTML = '<span class="pagination-info">没有更多视频了</span>';
                return;
            }
            
            appendNeteaseVideos(videos);
            renderPagination(videos.length);
        }
    } catch (error) {
        console.error('加载更多失败:', error);
    }
}

function appendBilibiliVideos(videos) {
    const videoGrid = document.getElementById('videoGrid');
    
    videos.forEach(video => {
        const card = document.createElement('div');
        card.className = 'video-card';
        card.onclick = () => openBilibiliPlayer(video.bvid, video.title);
        
        const coverUrl = video.cover || video.coverUrl || '';
        const playCount = video.playCount || 0;
        const danmakuCount = video.danmakuCount || 0;
        const duration = video.durationText || formatDuration(video.duration);
        
        card.innerHTML = `
            <div class="video-cover">
                <img src="${coverUrl}@320w_180h.webp" 
                     alt="${video.title}" 
                     loading="lazy"
                     referrerpolicy="no-referrer"
                     onerror="this.src='https://via.placeholder.com/320x180?text=Video'">
                <div class="video-duration">${duration}</div>
                <div class="video-stats">
                    <span><i class="fa fa-play"></i> ${formatCount(playCount)}</span>
                    <span><i class="fa fa-comment"></i> ${formatCount(danmakuCount)}</span>
                </div>
                <div class="play-overlay">
                    <i class="fa fa-play-circle"></i>
                </div>
            </div>
            <div class="video-info">
                <h3 class="video-title">${video.title}</h3>
                <p class="video-author">
                    <i class="fa fa-user"></i> ${video.author}
                </p>
            </div>
            <div class="video-source-badge bili-badge">
                <i class="fa fa-television"></i> B站
            </div>
        `;
        
        videoGrid.appendChild(card);
    });
}

function appendNeteaseVideos(videos) {
    const videoGrid = document.getElementById('videoGrid');
    
    videos.forEach(video => {
        const videoData = video.data || video;
        const card = document.createElement('div');
        card.className = 'video-card';
        
        const videoId = videoData.vid || videoData.id || videoData.videoId;
        card.onclick = () => openNeteaseVideo(videoId, videoData);
        
        const coverUrl = videoData.coverUrl || videoData.cover || videoData.picUrl || '';
        const playCount = videoData.playTime || videoData.playCount || 0;
        const duration = videoData.duration || videoData.length || 0;
        const title = videoData.title || videoData.name || '未知视频';
        const creator = videoData.creator || {};
        const creatorName = creator.nickname || videoData.artistName || '未知作者';
        
        card.innerHTML = `
            <div class="video-cover">
                <img src="${coverUrl}" 
                     alt="${title}" 
                     loading="lazy"
                     onerror="this.src='https://via.placeholder.com/320x180?text=Video'">
                <div class="video-duration">${formatDuration(duration / 1000)}</div>
                <div class="video-stats">
                    <span><i class="fa fa-play"></i> ${formatCount(playCount)}</span>
                </div>
                <div class="play-overlay">
                    <i class="fa fa-play-circle"></i>
                </div>
            </div>
            <div class="video-info">
                <h3 class="video-title">${title}</h3>
                <p class="video-author">
                    <i class="fa fa-user"></i> ${creatorName}
                </p>
            </div>
            <div class="video-source-badge netease-badge">
                <i class="fa fa-music"></i> 网易
            </div>
        `;
        
        videoGrid.appendChild(card);
    });
}
