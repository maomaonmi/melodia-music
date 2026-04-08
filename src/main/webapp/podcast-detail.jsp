<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>播客详情 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .podcast-detail-page {
            padding: 20px;
        }
        
        .podcast-info-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 24px;
            display: flex;
            gap: 24px;
            color: white;
        }
        
        .podcast-info-cover {
            width: 180px;
            height: 180px;
            border-radius: 12px;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
        }
        
        .podcast-info-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .podcast-info-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .podcast-info-name {
            font-size: 28px;
            font-weight: 600;
            margin-bottom: 12px;
        }
        
        .podcast-info-desc {
            font-size: 14px;
            opacity: 0.9;
            line-height: 1.6;
            margin-bottom: 16px;
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .podcast-info-meta {
            display: flex;
            gap: 20px;
            font-size: 13px;
            opacity: 0.85;
        }
        
        .podcast-info-meta-item {
            display: flex;
            align-items: center;
            gap: 6px;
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
        
        .voice-list {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .voice-item {
            display: flex;
            align-items: center;
            padding: 16px 20px;
            border-bottom: 1px solid #f5f5f5;
            transition: background-color 0.2s ease;
            cursor: pointer;
        }
        
        .voice-item:hover {
            background-color: #f9f9f9;
        }
        
        .voice-item:last-child {
            border-bottom: none;
        }
        
        .voice-index {
            width: 40px;
            color: #999;
            font-size: 14px;
            text-align: center;
        }
        
        .voice-cover {
            width: 56px;
            height: 56px;
            border-radius: 8px;
            overflow: hidden;
            margin-right: 16px;
            flex-shrink: 0;
        }
        
        .voice-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .voice-info {
            flex: 1;
            min-width: 0;
        }
        
        .voice-name {
            font-size: 15px;
            color: #333;
            margin-bottom: 6px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .voice-item:hover .voice-name {
            color: #ec4141;
        }
        
        .voice-meta {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 12px;
            color: #999;
        }
        
        .voice-duration {
            width: 60px;
            text-align: right;
            font-size: 13px;
            color: #999;
        }
        
        .voice-play-btn {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: #f5f5f5;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            color: #666;
            transition: all 0.2s ease;
            border: none;
            cursor: pointer;
            margin-left: 12px;
        }
        
        .voice-play-btn:hover {
            background: #ec4141;
            color: white;
        }
        
        .voice-status {
            padding: 2px 8px;
            border-radius: 10px;
            font-size: 11px;
            background: #f0f0f0;
            color: #666;
        }
        
        .voice-status.online {
            background: #e6f7e6;
            color: #52c41a;
        }
        
        .voice-status.auditing {
            background: #fff7e6;
            color: #fa8c16;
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
        }
        
        .load-more-btn:hover {
            background: #eee;
            color: #333;
        }
        
        .search-voice {
            background: white;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .search-voice-input {
            flex: 1;
            padding: 10px 16px;
            border: 1px solid #e5e7eb;
            border-radius: 20px;
            font-size: 14px;
            outline: none;
        }
        
        .search-voice-input:focus {
            border-color: #ec4141;
        }
        
        .search-voice-btn {
            padding: 10px 20px;
            background: #ec4141;
            color: white;
            border: none;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
        }
        
        .search-voice-btn:hover {
            background: #d63636;
        }
        
        .podcast-actions {
            display: flex;
            gap: 12px;
            margin-top: 16px;
        }
        
        .podcast-action-btn {
            padding: 8px 20px;
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: none;
            border-radius: 20px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.2s ease;
            text-decoration: none;
        }
        
        .podcast-action-btn:hover {
            background: rgba(255, 255, 255, 0.35);
        }
        
        .voice-delete-btn {
            padding: 4px 10px;
            background: #f5f5f5;
            color: #999;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            margin-left: 8px;
        }
        
        .voice-delete-btn:hover {
            background: #fee;
            color: #ec4141;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="podcast-detail-page">
                    <div class="podcast-info-header" id="podcastHeader">
                        <div class="podcast-info-cover" id="podcastCover">
                            <div style="width: 100%; height: 100%; background: rgba(255,255,255,0.2); display: flex; align-items: center; justify-content: center; font-size: 64px;">🎙️</div>
                        </div>
                        <div class="podcast-info-content">
                            <div class="podcast-info-name" id="podcastName">加载中...</div>
                            <div class="podcast-info-desc" id="podcastDesc">正在获取播客信息</div>
                            <div class="podcast-info-meta" id="podcastMeta"></div>
                            <div class="podcast-actions" id="podcastActions" style="display: none;">
                                <a href="voice-upload.jsp" class="podcast-action-btn">📤 上传声音</a>
                                <button class="podcast-action-btn" onclick="deletePodcast()">🗑️ 删除播客</button>
                            </div>
                        </div>
                    </div>
                    
                    <div class="podcast-tabs">
                        <button class="podcast-tab active" data-tab="voices">声音列表</button>
                        <button class="podcast-tab" data-tab="search">搜索声音</button>
                    </div>
                    
                    <div id="voices-section">
                        <div class="search-voice" id="searchBox" style="display: none;">
                            <input type="text" class="search-voice-input" id="voiceSearchInput" placeholder="搜索声音...">
                            <button class="search-voice-btn" onclick="searchVoices()">搜索</button>
                        </div>
                        <div id="voice-container">
                            <div class="loading-state"><i>⏳</i><p>加载中...</p></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let podcastId = null;
        let currentOffset = 0;
        let hasMore = true;
        let currentTab = 'voices';
        let searchKeyword = '';
        let isMyPodcast = false;
        
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            podcastId = urlParams.get('id');
            
            if (podcastId) {
                loadPodcastDetail();
                loadVoices();
            } else {
                document.getElementById('voice-container').innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>未找到播客信息</p>
                    </div>
                `;
            }
            
            document.querySelectorAll('.podcast-tab').forEach(tab => {
                tab.addEventListener('click', function() {
                    document.querySelectorAll('.podcast-tab').forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    
                    currentTab = this.dataset.tab;
                    currentOffset = 0;
                    searchKeyword = '';
                    document.getElementById('voiceSearchInput').value = '';
                    
                    if (currentTab === 'search') {
                        document.getElementById('searchBox').style.display = 'flex';
                    } else {
                        document.getElementById('searchBox').style.display = 'none';
                        loadVoices();
                    }
                });
            });
            
            document.getElementById('voiceSearchInput').addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    searchVoices();
                }
            });
        });
        
        function checkIsMyPodcast(podcast) {
            const userData = localStorage.getItem('netease_user_info');
            if (userData && podcast) {
                const user = JSON.parse(userData);
                const userId = user.userId || user.id || user.uid;
                const djId = podcast.dj?.userId || podcast.dj?.id || podcast.userId;
                if (userId && djId && userId == djId) {
                    isMyPodcast = true;
                    document.getElementById('podcastActions').style.display = 'flex';
                }
            }
        }
        
        async function deletePodcast() {
            if (!isMyPodcast) {
                alert('只能删除自己的播客');
                return;
            }
            
            if (!confirm('确定要删除这个播客吗？删除后无法恢复。')) {
                return;
            }
            
            try {
                const response = await fetch(`http://localhost:3000/voice/delete?ids=${podcastId}`);
                const data = await response.json();
                
                console.log('删除播客响应:', data);
                
                if (data.code === 200) {
                    alert('删除成功');
                    window.location.href = 'podcast.jsp';
                } else {
                    alert('删除失败: ' + (data.msg || data.message || '未知错误'));
                }
            } catch (error) {
                console.error('删除播客失败:', error);
                alert('网络错误，请重试');
            }
        }
        
        async function deleteVoice(voiceId) {
            if (!confirm('确定要删除这个声音吗？')) {
                return;
            }
            
            try {
                const response = await fetch(`http://localhost:3000/voice/delete?ids=${voiceId}`);
                const data = await response.json();
                
                console.log('删除声音响应:', data);
                
                if (data.code === 200) {
                    alert('删除成功');
                    loadVoices();
                } else {
                    alert('删除失败: ' + (data.msg || data.message || '未知错误'));
                }
            } catch (error) {
                console.error('删除声音失败:', error);
                alert('网络错误，请重试');
            }
        }
        
        async function loadPodcastDetail() {
            try {
                const response = await fetch(`http://localhost:3000/dj/detail?rid=${podcastId}`);
                const data = await response.json();
                
                console.log('播客详情响应:', data);
                
                if (data.code === 200) {
                    const podcast = data.data || {};
                    const name = podcast.name || podcast.radioName || '未知播客';
                    const desc = podcast.desc || podcast.description || '暂无简介';
                    const cover = podcast.picUrl || podcast.coverUrl || podcast.interventionPicUrl || null;
                    const playCount = podcast.playCount || 0;
                    const programCount = podcast.programCount || podcast.voiceCount || 0;
                    const category = podcast.category || podcast.categoryName || '';
                    
                    document.getElementById('podcastName').textContent = name;
                    document.getElementById('podcastDesc').textContent = desc;
                    document.title = name + ' - Vibe Music';
                    
                    if (cover) {
                        document.getElementById('podcastCover').innerHTML = `<img src="${cover}" alt="${name}">`;
                    }
                    
                    document.getElementById('podcastMeta').innerHTML = `
                        ${category ? `<span class="podcast-info-meta-item">📁 ${category}</span>` : ''}
                        <span class="podcast-info-meta-item">▶ ${formatPlayCount(playCount)}次播放</span>
                        <span class="podcast-info-meta-item">📻 ${programCount}期节目</span>
                    `;
                    
                    checkIsMyPodcast(podcast);
                }
            } catch (error) {
                console.error('加载播客详情失败:', error);
            }
        }
        
        async function loadVoices(append = false) {
            const container = document.getElementById('voice-container');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                const url = `http://localhost:3000/dj/program?rid=${podcastId}&limit=20&offset=${currentOffset}`;
                
                const response = await fetch(url);
                const data = await response.json();
                
                console.log('声音列表响应:', data);
                
                if (data.code === 200) {
                    const voices = data.programs || [];
                    hasMore = voices.length >= 20;
                    
                    if (voices.length > 0) {
                        renderVoices(voices, append);
                    } else if (!append) {
                        container.innerHTML = `
                            <div class="empty-state">
                                <i>🎙️</i>
                                <p>${searchKeyword ? '未找到相关声音' : '暂无声音'}</p>
                            </div>
                        `;
                    }
                } else {
                    container.innerHTML = `
                        <div class="error-state">
                            <i>😔</i>
                            <p>加载失败</p>
                        </div>
                    `;
                }
            } catch (error) {
                console.error('加载声音列表失败:', error);
                container.innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>网络错误</p>
                    </div>
                `;
            }
        }
        
        function searchVoices() {
            searchKeyword = document.getElementById('voiceSearchInput').value.trim();
            currentOffset = 0;
            loadVoices();
        }
        
        function renderVoices(voices, append) {
            const container = document.getElementById('voice-container');
            
            const voicesHtml = voices.map((voice, index) => {
                const id = voice.id || voice.mainSong?.id;
                const name = voice.name || voice.mainSong?.name || '未知声音';
                const cover = voice.coverUrl || voice.picUrl || voice.mainSong?.al?.picUrl || voice.radio?.picUrl || null;
                const duration = voice.duration || voice.mainSong?.dt || 0;
                const playCount = voice.listenerCount || voice.playCount || 0;
                const createTime = voice.createTime || voice.scheduledPublishTime || voice.createTime || null;
                
                return `
                    <div class="voice-item" onclick="window.location.href='voice-detail.jsp?id=${id}'">
                        <div class="voice-index">${currentOffset + index + 1}</div>
                        <div class="voice-cover">
                            ${cover ? 
                                `<img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/56x56?text=🎙️'">` : 
                                `<img src="https://via.placeholder.com/56x56?text=🎙️" alt="${name}">`
                            }
                        </div>
                        <div class="voice-info">
                            <div class="voice-name">${name}</div>
                            <div class="voice-meta">
                                <span>▶ ${formatPlayCount(playCount)}</span>
                                ${createTime ? `<span>${formatDate(createTime)}</span>` : ''}
                            </div>
                        </div>
                        <div class="voice-duration">${formatDuration(duration)}</div>
                        <button class="voice-play-btn" onclick="event.stopPropagation(); playVoice('${id}', '${name.replace(/'/g, "\\'")}', '${cover || ''}', ${duration})">▶</button>
                        ${isMyPodcast ? `<button class="voice-delete-btn" onclick="event.stopPropagation(); deleteVoice('${id}')">删除</button>` : ''}
                    </div>
                `;
            }).join('');
            
            if (append) {
                const existingList = container.querySelector('.voice-list');
                if (existingList) {
                    existingList.insertAdjacentHTML('beforeend', voicesHtml);
                }
            } else {
                container.innerHTML = `
                    <div class="voice-list">${voicesHtml}</div>
                    ${hasMore ? `<button class="load-more-btn" onclick="loadMore()">加载更多</button>` : ''}
                `;
            }
        }
        
        function loadMore() {
            currentOffset += 20;
            loadVoices(true);
        }
        
        async function playVoice(voiceId, name, cover, duration) {
            console.log('播放声音:', voiceId, name);
            
            // 先获取声音详情，获取mainSong.id
            try {
                console.log('获取声音详情:', voiceId);
                const detailResponse = await fetch(`http://localhost:3000/dj/program/detail?id=${voiceId}`);
                const detailData = await detailResponse.json();
                console.log('声音详情响应:', detailData);
                
                if (detailData.code !== 200 || !detailData.program) {
                    alert('获取声音信息失败');
                    return;
                }
                
                const program = detailData.program;
                const songId = program.mainSong?.id || voiceId;
                const actualName = program.name || program.mainSong?.name || name;
                const actualCover = program.coverUrl || program.picUrl || program.mainSong?.al?.picUrl || cover;
                const actualDuration = program.duration || program.mainSong?.dt || duration;
                const radioName = program.radio?.name || '播客';

                // 获取音频URL
                console.log('[VIP] 获取音频URL:', songId);
                // 【VIP修复】使用 /song/url/v1 接口并传递Cookie
                // 【关键修复】Cookie通过URL参数传递，因为浏览器禁止在fetch中设置Cookie请求头
                const neteaseCookie = localStorage.getItem('netease_cookie') || '';
                let apiUrl = (typeof contextPath !== 'undefined' ? contextPath : '') + '/api/netease/song/url/v1?id=' + songId + '&level=exhigh';
                if (neteaseCookie) {
                    apiUrl += '&cookie=' + encodeURIComponent(neteaseCookie);
                }
                console.log('[VIP] Cookie长度:', neteaseCookie.length);

                const urlResponse = await fetch(apiUrl);
                const urlData = await urlResponse.json();
                console.log('[VIP] 音频URL响应:', urlData);
                
                if (urlData.code !== 200 || !urlData.data || !urlData.data.data || urlData.data.data.length === 0) {
                    alert('获取音频失败');
                    return;
                }
                
                const audioUrl = urlData.data.data[0].url;
                if (!audioUrl) {
                    alert('该声音暂无音频资源');
                    return;
                }
                
                const song = {
                    id: songId,
                    name: actualName,
                    ar: [{ name: radioName }],
                    al: { picUrl: actualCover },
                    dt: actualDuration,
                    url: audioUrl
                };
                
                console.log('播放歌曲:', song);
                
                if (typeof playerState !== 'undefined' && typeof playSongInPlayer === 'function') {
                    playerState.playlist = [song];
                    playerState.currentIndex = 0;
                    playSongInPlayer(song);
                } else {
                    alert('播放器未加载，请刷新页面重试');
                }
            } catch (error) {
                console.error('播放声音失败:', error);
                alert('播放失败，请检查网络连接');
            }
        }
        
        function formatDuration(ms) {
            if (!ms) return '00:00';
            const totalSeconds = Math.floor(ms / 1000);
            const hours = Math.floor(totalSeconds / 3600);
            const mins = Math.floor((totalSeconds % 3600) / 60);
            const secs = totalSeconds % 60;
            
            if (hours > 0) {
                return `${hours}:${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
            }
            return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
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
        
        function formatDate(timestamp) {
            if (!timestamp) return '';
            const date = new Date(timestamp);
            return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
        }
    </script>
</body>
</html>
