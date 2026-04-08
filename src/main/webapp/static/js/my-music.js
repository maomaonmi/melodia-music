class MyMusicManager {
    constructor() {
        this.playlists = [];
        this.videos = [];
        this.init();
    }

    init() {
        console.log('初始化我的音乐管理器');
        
        this.currentRecentType = 'song';
        this.bindTabButtons();
        this.bindRecentSubTabs();
        this.loadUserPlaylists();
        this.loadRecentVideos();
    }

    bindRecentSubTabs() {
        const subTabs = document.querySelectorAll('.recent-sub-tab');
        subTabs.forEach(tab => {
            tab.addEventListener('click', () => {
                const type = tab.dataset.type;
                this.switchRecentSubTab(type);
            });
        });
    }

    switchRecentSubTab(type) {
        const subTabs = document.querySelectorAll('.recent-sub-tab');
        subTabs.forEach(tab => {
            if (tab.dataset.type === type) {
                tab.classList.add('active');
            } else {
                tab.classList.remove('active');
            }
        });
        
        this.currentRecentType = type;
        this.loadRecentData();
    }

    bindTabButtons() {
        const tabButtons = document.querySelectorAll('.tab-button');
        tabButtons.forEach(button => {
            button.addEventListener('click', (e) => {
                const tabName = button.dataset.tab;
                const container = button.closest('.my-music-content');
                this.switchTab(tabName, container);
            });
        });
    }

    switchTab(tabName, container) {
        if (!container) {
            container = document;
        }
        
        const tabButtons = container.querySelectorAll('.tab-button');
        const tabContents = container.querySelectorAll('.tab-content');

        tabButtons.forEach(button => {
            if (button.dataset.tab === tabName) {
                button.classList.add('active');
            } else {
                button.classList.remove('active');
            }
        });

        tabContents.forEach(content => {
            if (content.id === tabName + '-tab') {
                content.classList.add('active');
            } else {
                content.classList.remove('active');
            }
        });

        if (tabName === 'sub-artist') {
            this.loadSubscribedArtists();
        } else if (tabName === 'sub-mv') {
            this.loadSubscribedMVs();
        }
    }

    async loadUserPlaylists() {
        console.log('加载用户歌单');
        
        try {
            const userData = localStorage.getItem('netease_user_info');
            const user = userData ? JSON.parse(userData) : null;
            const uid = user ? (user.userId || user.id || user.uid) : null;
            
            console.log('用户ID:', uid);
            
            let allPlaylists = [];
            
            console.log('加载所有本地歌单');
            const allResponse = await fetch('/api/playlist/all');
            const allResult = await allResponse.json();
            
            console.log('所有本地歌单响应:', JSON.stringify(allResult, null, 2));
            
            const localPlaylists = (allResult.code === 200 && allResult.data) ? (allResult.data.playlists || []) : [];
            allPlaylists = localPlaylists.map(p => ({...p, source: p.source || 'local'}));
            
            if (uid) {
                console.log('已登录，加载网易云歌单');
                const neteaseResponse = await fetch(`/api/netease/user/playlist?uid=${uid}`);
                const neteaseResult = await neteaseResponse.json();
                
                console.log('网易云歌单响应:', JSON.stringify(neteaseResult, null, 2));
                
                let neteasePlaylists = [];
                if (neteaseResult.code === 200) {
                    if (neteaseResult.data && neteaseResult.data.playlist && neteaseResult.data.playlist.length > 0) {
                        neteasePlaylists = neteaseResult.data.playlist;
                    } else if (neteaseResult.playlist && neteaseResult.playlist.length > 0) {
                        neteasePlaylists = neteaseResult.playlist;
                    }
                    neteasePlaylists = neteasePlaylists.map(p => ({...p, source: 'netease'}));
                }
                
                allPlaylists = [...allPlaylists, ...neteasePlaylists];
            }
            
            this.playlists = allPlaylists;
            this.renderPlaylists(allPlaylists);
        } catch (error) {
            console.error('加载用户歌单异常:', error);
            this.showError('playlists-container', '加载歌单失败，请检查网络连接');
        }
    }

    renderPlaylists(playlists) {
        const container = document.getElementById('playlists-container');
        
        if (!playlists || playlists.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎵</div>
                    <p>暂无歌单</p>
                    <button class="btn btn-primary" onclick="showCreatePlaylistModal()" style="margin-top: 16px;">
                        + 新建歌单
                    </button>
                </div>
            `;
            return;
        }

        const userData = localStorage.getItem('netease_user_info');
        const user = userData ? JSON.parse(userData) : null;
        const userId = user ? (user.userId || user.id || user.uid) : null;

        container.innerHTML = playlists.map(playlist => {
            const playlistId = playlist.playlistId || playlist.id;
            const coverUrl = playlist.coverUrl || playlist.coverImgUrl || playlist.cover || 'https://via.placeholder.com/200';
            const trackCount = playlist.trackCount || 0;
            const isSubscribed = playlist.subscribed || false;
            const isLocalPlaylist = playlist.source === 'local';
            
            const playlistName = (playlist.name || '').replace(/'/g, "\\'");
            const playlistDesc = (playlist.description || '').replace(/'/g, "\\'");
            const playlistTags = String(playlist.tags || '').replace(/'/g, "\\'");
            
            const detailUrl = isLocalPlaylist ? `my-playlist-detail.jsp?id=${playlistId}` : `playlist-detail.jsp?id=${playlistId}`;

            return `
                <div class="playlist-item" data-id="${playlistId}">
                    <img src="${coverUrl}" alt="${playlist.name}" class="playlist-cover" onclick="window.location.href='${detailUrl}'" style="cursor: pointer;">
                    <div class="playlist-info">
                        <div class="playlist-name" title="${playlist.name}" onclick="window.location.href='${detailUrl}'" style="cursor: pointer;">${playlist.name}</div>
                        <div class="playlist-count">${trackCount} 首歌曲</div>
                        ${isSubscribed ? '<div style="font-size: 12px; color: #1890ff; margin-top: 4px;">已收藏</div>' : ''}
                        ${!isLocalPlaylist ? '<div style="font-size: 12px; color: #999; margin-top: 4px;">网易云歌单</div>' : ''}
                        <div class="playlist-actions">
                            ${isLocalPlaylist ? `
                                <button class="btn btn-primary" onclick="showEditPlaylistModal('${playlistId}', '${playlistName}', '${playlistDesc}', '${playlistTags}')">编辑</button>
                                <button class="btn btn-secondary" onclick="showManagePlaylistModal('${playlistId}', '${playlistName}')">管理</button>
                                <button class="btn btn-danger" onclick="deletePlaylist('${playlistId}')">删除</button>
                            ` : `
                                <button class="btn btn-success" onclick="subscribePlaylist('${playlistId}', '1')">收藏</button>
                                <button class="btn btn-secondary" onclick="showPlaylistSubscribers('${playlistId}')">收藏者</button>
                            `}
                        </div>
                    </div>
                </div>
            `;
        }).join('');
    }

    async loadRecentVideos() {
        console.log('加载最近播放的视频');
        
        try {
            const response = await fetch('/api/netease/playlist/video/recent');
            const result = await response.json();
            
            console.log('最近播放视频响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200 && result.data) {
                const videos = Array.isArray(result.data) ? result.data : result.data.list || [];
                this.videos = videos;
                this.renderVideos(videos);
            } else {
                console.error('获取最近播放视频失败');
                this.showError('videos-container', '获取视频失败');
            }
        } catch (error) {
            console.error('加载最近播放视频异常:', error);
            this.showError('videos-container', '加载视频失败，请检查网络连接');
        }
    }

    renderVideos(videos) {
        const container = document.getElementById('videos-container');
        
        if (!videos || videos.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎬</div>
                    <p>暂无最近播放的视频</p>
                </div>
            `;
            return;
        }

        container.innerHTML = videos.map(video => {
            const coverUrl = video.coverUrl || video.cover || 'https://via.placeholder.com/280x157';
            const title = video.title || video.name || '未知标题';
            const artist = video.creator?.nickname || video.artistName || '未知艺术家';

            return `
                <div class="video-item" data-id="${video.id}">
                    <img src="${coverUrl}" alt="${title}" class="video-cover">
                    <div class="video-info">
                        <div class="video-title" title="${title}">${title}</div>
                        <div class="video-artist">${artist}</div>
                    </div>
                </div>
            `;
        }).join('');
    }

    cleanCookie(rawCookie) {
        if (!rawCookie) return '';
        const whiteList = ['MUSIC_U', '__csrf', 'NMTID', 'MUSIC_A_T', 'MUSIC_R_T'];
        const map = new Map();
        rawCookie.split(/[;]\s*/).forEach(part => {
            if (part.includes('=')) {
                const [k, ...v] = part.split('=');
                if (whiteList.includes(k.trim())) {
                    map.set(k.trim(), v.join('=').trim());
                }
            }
        });
        return Array.from(map).map(([k, v]) => `${k}=${v}`).join('; ');
    }

    async loadRecentData() {
        const type = this.currentRecentType || 'song';
        const limit = document.getElementById('recent-limit').value || 50;
        
        console.log('加载最近播放:', type, 'limit:', limit);
        
        const container = document.getElementById('recent-container');
        if (!container) {
            console.error('找不到recent-container元素');
            return;
        }
        container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
        
        try {
            const rawCookie = localStorage.getItem('netease_cookie');
            const cleanedCookie = this.cleanCookie(rawCookie);
            
            const url = `/api/netease/record/recent/${type}?limit=${limit}&cookie=${encodeURIComponent(cleanedCookie)}`;
            console.log('请求URL:', url);
            console.log('清洗后的cookie:', cleanedCookie);
            
            const response = await fetch(url);
            console.log('响应状态:', response.status, response.statusText);
            
            if (!response.ok) {
                console.error('HTTP错误:', response.status);
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">❌</div>
                        <p>HTTP错误: ${response.status} - 请检查服务器是否已重启</p>
                    </div>
                `;
                return;
            }
            
            const result = await response.json();
            
            console.log(`最近播放${type}响应:`, JSON.stringify(result, null, 2));
            
            if (result.code === 200 && result.data) {
                let data = [];
                if (Array.isArray(result.data)) {
                    data = result.data;
                } else if (result.data.data && Array.isArray(result.data.data.list)) {
                    data = result.data.data.list;
                } else if (result.data.list && Array.isArray(result.data.list)) {
                    data = result.data.list;
                }
                console.log(`解析后的数据:`, data);
                this.renderRecentData(data, type);
            } else {
                console.error(`获取最近播放${type}失败:`, result);
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">🎵</div>
                        <p>暂无最近播放的${this.getTypeName(type)}</p>
                    </div>
                `;
            }
        } catch (error) {
            console.error(`加载最近播放${type}异常:`, error);
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">❌</div>
                    <p>加载失败，请检查网络连接</p>
                </div>
            `;
        }
    }

    renderRecentData(data, type) {
        const container = document.getElementById('recent-container');
        
        if (!data || data.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎵</div>
                    <p>暂无最近播放的${this.getTypeName(type)}</p>
                </div>
            `;
            return;
        }

        switch (type) {
            case 'song':
                this.renderRecentSongs(data);
                break;
            case 'video':
                this.renderRecentVideos(data);
                break;
            case 'voice':
                this.renderRecentVoices(data);
                break;
            case 'playlist':
                this.renderRecentPlaylists(data);
                break;
            case 'album':
                this.renderRecentAlbums(data);
                break;
            case 'dj':
                this.renderRecentDjs(data);
                break;
            default:
                this.renderRecentSongs(data);
        }
    }

    renderRecentSongs(songs) {
        const container = document.getElementById('recent-container');

        container.innerHTML = songs.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...歌曲信息 } }
            const songData = item.data || item;
            const songId = item.resourceId || songData.id || songData.songId;
            const title = songData.name || songData.title || '未知歌曲';
            const artist = songData.ar?.map(a => a.name).join(', ') ||
                          songData.artists?.map(a => a.name).join(', ') ||
                          songData.artist || songData.artistName || '未知艺术家';
            const album = songData.al?.name || songData.album?.name || songData.albumName || '未知专辑';
            const coverUrl = songData.al?.picUrl || songData.album?.picUrl || songData.coverUrl || 'https://via.placeholder.com/48';
            const duration = songData.dt || songData.duration ? this.formatDuration(songData.dt || songData.duration) : '';
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${songId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-album">${album}</div>
                    <div class="song-duration">${duration}</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="playSong(${songId})">播放</button>
                        <button class="btn btn-secondary" onclick="addToPlaylist(${songId})">添加</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    // 【新增】格式化播放时间
    formatPlayTime(timestamp) {
        if (!timestamp) return '';
        const date = new Date(timestamp);
        const now = new Date();
        const diff = now - date;

        // 小于1小时显示"X分钟前"
        if (diff < 60 * 60 * 1000) {
            const minutes = Math.floor(diff / (60 * 1000));
            return minutes < 1 ? '刚刚' : `${minutes}分钟前`;
        }
        // 小于24小时显示"X小时前"
        if (diff < 24 * 60 * 60 * 1000) {
            const hours = Math.floor(diff / (60 * 60 * 1000));
            return `${hours}小时前`;
        }
        // 小于7天显示"X天前"
        if (diff < 7 * 24 * 60 * 60 * 1000) {
            const days = Math.floor(diff / (24 * 60 * 60 * 1000));
            return `${days}天前`;
        }
        // 否则显示具体日期
        return `${date.getMonth() + 1}月${date.getDate()}日`;
    }

    renderRecentVideos(videos) {
        const container = document.getElementById('recent-container');

        container.innerHTML = videos.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...视频信息 } }
            const videoData = item.data || item;
            const videoId = item.resourceId || videoData.id || videoData.vid;
            // MV数据使用 name 字段，不是 title
            const title = videoData.name || videoData.title || '未知视频';
            // MV数据使用 artists 数组
            const artist = videoData.artists?.map(a => a.name).join(', ') || 
                          videoData.creator?.nickname || 
                          videoData.creatorName || 
                          videoData.artistName || 
                          '未知创作者';
            const coverUrl = videoData.coverUrl || videoData.coverImgUrl || videoData.cover || 'https://via.placeholder.com/48';
            const duration = videoData.durationms || videoData.duration ? this.formatDuration(videoData.durationms || videoData.duration) : '';
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${videoId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-duration">${duration}</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="playVideo(${videoId})">播放</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    renderRecentVoices(voices) {
        const container = document.getElementById('recent-container');

        container.innerHTML = voices.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...声音信息 } }
            const voiceData = item.data || item;
            const voiceId = item.resourceId || voiceData.id || voiceData.voiceId;
            
            // 【修复】声音数据在 pubDJProgramData.mainSong 中
            const mainSong = voiceData.pubDJProgramData?.mainSong || voiceData;
            const title = mainSong.name || voiceData.name || '未知声音';
            const artist = mainSong.artists?.map(a => a.name).join(', ') || 
                          mainSong.album?.artist?.name || 
                          voiceData.creator?.nickname || 
                          '未知创作者';
            const coverUrl = mainSong.album?.picUrl || 
                            mainSong.album?.blurPicUrl || 
                            voiceData.coverUrl || 
                            voiceData.coverImgUrl || 
                            voiceData.cover || 
                            'https://via.placeholder.com/48';
            const duration = mainSong.duration || voiceData.durationms || voiceData.duration ? 
                            this.formatDuration(mainSong.duration || voiceData.durationms || voiceData.duration) : '';
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${voiceId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-duration">${duration}</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="playVoice(${voiceId})">播放</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    renderRecentPlaylists(playlists) {
        const container = document.getElementById('recent-container');

        container.innerHTML = playlists.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...歌单信息 } }
            const playlistData = item.data || item;
            const playlistId = item.resourceId || playlistData.id || playlistData.playlistId;
            const title = playlistData.name || playlistData.title || '未知歌单';
            const artist = playlistData.creator?.nickname || playlistData.creatorName || '未知创建者';
            const coverUrl = playlistData.coverImgUrl || playlistData.coverUrl || playlistData.cover || 'https://via.placeholder.com/48';
            const trackCount = playlistData.trackCount || 0;
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${playlistId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-duration">${trackCount}首</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="window.location.href='playlist-detail.jsp?id=${playlistId}'">查看</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    async loadSubscribedMVs() {
        console.log('加载收藏的MV');
        const container = document.getElementById('sub-mv-container');
        container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
        
        try {
            const response = await fetch('/api/mv/all-collections');
            const result = await response.json();
            
            console.log('全部收藏MV响应:', result);
            
            if (result.code === 200 && result.data && result.data.collections) {
                const collections = result.data.collections || [];
                this.renderLocalMvCollections(collections);
            } else {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">🎬</div>
                        <p>暂无收藏的MV</p>
                    </div>
                `;
            }
        } catch (error) {
            console.error('加载收藏MV失败:', error);
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">❌</div>
                    <p>加载失败，请检查网络连接</p>
                </div>
            `;
        }
    }

    renderLocalMvCollections(collections) {
        const container = document.getElementById('sub-mv-container');
        
        if (!collections || collections.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎬</div>
                    <p>暂无收藏的MV</p>
                </div>
            `;
            return;
        }

        const userData = localStorage.getItem('netease_user_info');
        let currentUserId = null;
        if (userData) {
            const user = JSON.parse(userData);
            currentUserId = user.userId || user.id || user.uid;
        }

        container.innerHTML = collections.map(mv => {
            const mvId = mv.mvId;
            const title = mv.mvName || '未知MV';
            const artist = mv.artistName || '未知艺术家';
            let coverUrl = mv.coverUrl || '';
            if (!coverUrl || coverUrl === 'null' || coverUrl === 'undefined') {
                coverUrl = 'https://via.placeholder.com/280x157?text=MV';
            }
            const playCount = mv.playCount || 0;
            let durationText = '';
            if (mv.duration) {
                let durationMs = mv.duration;
                if (durationMs < 1000) {
                    durationMs = durationMs * 1000;
                }
                durationText = this.formatDuration(durationMs);
            }
            
            const isOwner = currentUserId && mv.userId === currentUserId;
            const ownerLabel = mv.userId ? `<span style="font-size: 11px; color: #999;">收藏者ID: ${mv.userId}</span>` : '';
            
            return `
                <div class="video-item" data-id="${mvId}">
                    <div style="position: relative;">
                        <img src="${coverUrl}" alt="${title}" class="video-cover" onclick="window.location.href='mv-detail.jsp?id=${mvId}'" style="cursor: pointer;" onerror="this.src='https://via.placeholder.com/280x157?text=MV'">
                        ${durationText ? `<div class="video-duration">${durationText}</div>` : ''}
                    </div>
                    <div class="video-info">
                        <div class="video-title" title="${title}" onclick="window.location.href='mv-detail.jsp?id=${mvId}'" style="cursor: pointer;">${title}</div>
                        <div class="video-artist">${artist}</div>
                        <div style="font-size: 12px; color: #999; margin-top: 4px;">
                            <i class="fa fa-play"></i> ${this.formatCount(playCount)}
                        </div>
                        ${ownerLabel}
                    </div>
                    ${isOwner ? `
                    <div style="padding: 8px 12px; border-top: 1px solid #f0f0f0;">
                        <button class="btn btn-danger" style="width: 100%; padding: 6px;" onclick="uncollectMV(${mvId})">
                            <i class="fa fa-heart-broken"></i> 取消收藏
                        </button>
                    </div>
                    ` : ''}
                </div>
            `;
        }).join('');
    }

    async loadSubscribedArtists() {
        console.log('加载收藏的歌手');
        const container = document.getElementById('sub-artist-container');
        container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
        
        try {
            const response = await fetch('/api/artist/all-collections');
            const result = await response.json();
            
            console.log('全部收藏歌手响应:', result);
            
            if (result.code === 200 && result.data && result.data.collections) {
                const collections = result.data.collections || [];
                this.renderArtistCollections(collections);
            } else {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">🎤</div>
                        <p>暂无收藏的歌手</p>
                    </div>
                `;
            }
        } catch (error) {
            console.error('加载收藏歌手失败:', error);
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">❌</div>
                    <p>加载失败，请检查网络连接</p>
                </div>
            `;
        }
    }

    renderArtistCollections(collections) {
        const container = document.getElementById('sub-artist-container');
        
        if (!collections || collections.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎤</div>
                    <p>暂无收藏的歌手</p>
                </div>
            `;
            return;
        }

        const userData = localStorage.getItem('netease_user_info');
        let currentUserId = null;
        if (userData) {
            const user = JSON.parse(userData);
            currentUserId = user.userId || user.id || user.uid;
        }

        container.innerHTML = collections.map(artist => {
            const artistId = artist.artistId;
            const name = artist.artistName || '未知歌手';
            let avatarUrl = artist.avatarUrl || '';
            if (!avatarUrl || avatarUrl === 'null' || avatarUrl === 'undefined') {
                avatarUrl = 'https://via.placeholder.com/120x120?text=Artist';
            }
            const albumSize = artist.albumSize || 0;
            const musicSize = artist.musicSize || 0;
            const mvSize = artist.mvSize || 0;
            
            const isOwner = currentUserId && artist.userId === currentUserId;
            
            return `
                <div class="artist-item" data-id="${artistId}">
                    <div class="artist-avatar-wrapper" onclick="window.location.href='artist-detail.jsp?id=${artistId}'" style="cursor: pointer;">
                        <img src="${avatarUrl}" alt="${name}" class="artist-avatar" onerror="this.src='https://via.placeholder.com/120x120?text=Artist'">
                    </div>
                    <div class="artist-info">
                        <div class="artist-name" title="${name}" onclick="window.location.href='artist-detail.jsp?id=${artistId}'" style="cursor: pointer;">${name}</div>
                        <div class="artist-stats">
                            <span>${musicSize}首歌曲</span>
                            <span>${albumSize}张专辑</span>
                            <span>${mvSize}个MV</span>
                        </div>
                    </div>
                    ${isOwner ? `
                    <div style="padding: 8px 12px; border-top: 1px solid #f0f0f0;">
                        <button class="btn btn-danger" style="width: 100%; padding: 6px;" onclick="uncollectArtist(${artistId})">
                            <i class="fa fa-heart-broken"></i> 取消收藏
                        </button>
                    </div>
                    ` : ''}
                </div>
            `;
        }).join('');
    }

    async loadSubscribedVideos() {
        console.log('加载收藏的视频');
        const container = document.getElementById('sub-video-container');
        container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
        
        try {
            const rawCookie = localStorage.getItem('netease_cookie');
            const cleanedCookie = this.cleanCookie(rawCookie);
            
            const url = '/api/netease/video/sublist?cookie=' + encodeURIComponent(cleanedCookie);
            console.log('请求URL:', url);
            
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('收藏视频响应:', result);
            
            if (result.code === 200 && result.data) {
                const videos = result.data || [];
                this.renderSubscribedVideos(videos);
            } else {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">🎥</div>
                        <p>暂无收藏的视频</p>
                    </div>
                `;
            }
        } catch (error) {
            console.error('加载收藏视频失败:', error);
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">❌</div>
                    <p>加载失败，请检查网络连接</p>
                </div>
            `;
        }
    }

    renderSubscribedVideos(videos) {
        const container = document.getElementById('sub-video-container');
        
        if (!videos || videos.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">🎥</div>
                    <p>暂无收藏的视频</p>
                </div>
            `;
            return;
        }

        container.innerHTML = videos.map(video => {
            const videoId = video.id || video.vid;
            const title = video.title || video.name || '未知视频';
            const artist = video.creator?.nickname || video.artistName || '未知创作者';
            const coverUrl = video.coverUrl || video.cover || 'https://via.placeholder.com/280x157';
            const playCount = video.playTime || video.playCount || 0;
            const duration = video.duration ? this.formatDuration(video.duration) : '';
            
            return `
                <div class="video-item" data-id="${videoId}">
                    <div style="position: relative;">
                        <img src="${coverUrl}" alt="${title}" class="video-cover" onclick="playVideo('${videoId}')" style="cursor: pointer;">
                        ${duration ? `<div class="video-duration">${duration}</div>` : ''}
                    </div>
                    <div class="video-info">
                        <div class="video-title" title="${title}" onclick="playVideo('${videoId}')" style="cursor: pointer;">${title}</div>
                        <div class="video-artist">${artist}</div>
                        <div style="font-size: 12px; color: #999; margin-top: 4px;">
                            <i class="fa fa-play"></i> ${this.formatCount(playCount)}
                        </div>
                    </div>
                    <div style="padding: 8px 12px; border-top: 1px solid #f0f0f0;">
                        <button class="btn btn-danger" style="width: 100%; padding: 6px;" onclick="unsubscribeVideo('${videoId}')">
                            <i class="fa fa-heart-broken"></i> 取消收藏
                        </button>
                    </div>
                </div>
            `;
        }).join('');
    }

    async loadSubscribedTopics() {
        console.log('加载收藏的专栏');
        const container = document.getElementById('sub-topic-container');
        container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
        
        try {
            const rawCookie = localStorage.getItem('netease_cookie');
            const cleanedCookie = this.cleanCookie(rawCookie);
            
            const url = '/api/netease/topic/sublist?limit=50&cookie=' + encodeURIComponent(cleanedCookie);
            console.log('请求URL:', url);
            
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('收藏专栏响应:', result);
            
            if (result.code === 200 && result.data) {
                const topics = result.data || [];
                this.renderSubscribedTopics(topics);
            } else {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-state-icon">📚</div>
                        <p>暂无收藏的专栏</p>
                    </div>
                `;
            }
        } catch (error) {
            console.error('加载收藏专栏失败:', error);
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">❌</div>
                    <p>加载失败，请检查网络连接</p>
                </div>
            `;
        }
    }

    renderSubscribedTopics(topics) {
        const container = document.getElementById('sub-topic-container');
        
        if (!topics || topics.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <div class="empty-state-icon">📚</div>
                    <p>暂无收藏的专栏</p>
                </div>
            `;
            return;
        }

        container.innerHTML = topics.map(topic => {
            const topicId = topic.id || topic.actId;
            const title = topic.name || topic.title || '未知专栏';
            const coverUrl = topic.coverUrl || topic.picUrl || topic.sharePicUrl || 'https://via.placeholder.com/200';
            const readCount = topic.readCount || topic.readCnt || 0;
            const articleCount = topic.articleCount || 0;
            
            return `
                <div class="playlist-item" data-id="${topicId}">
                    <img src="${coverUrl}" alt="${title}" class="playlist-cover" onclick="window.location.href='topic-detail.jsp?actid=${topicId}'" style="cursor: pointer;">
                    <div class="playlist-info">
                        <div class="playlist-name" title="${title}" onclick="window.location.href='topic-detail.jsp?actid=${topicId}'" style="cursor: pointer;">${title}</div>
                        <div class="playlist-count">${this.formatCount(readCount)} 阅读</div>
                        ${articleCount ? `<div style="font-size: 12px; color: #999; margin-top: 4px;">${articleCount} 篇文章</div>` : ''}
                    </div>
                </div>
            `;
        }).join('');
    }

    formatCount(count) {
        if (!count) return '0';
        if (count >= 100000000) {
            return (count / 100000000).toFixed(1) + '亿';
        }
        if (count >= 10000) {
            return (count / 10000).toFixed(1) + '万';
        }
        return count.toString();
    }

    renderRecentAlbums(albums) {
        const container = document.getElementById('recent-container');

        container.innerHTML = albums.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...专辑信息 } }
            const albumData = item.data || item;
            const albumId = item.resourceId || albumData.id || albumData.albumId;
            const title = albumData.name || albumData.title || '未知专辑';
            const artist = albumData.ar?.map(a => a.name).join(', ') || albumData.artist?.name || albumData.artistName || '未知艺术家';
            const coverUrl = albumData.picUrl || albumData.coverImgUrl || albumData.coverUrl || albumData.cover || 'https://via.placeholder.com/48';
            const trackCount = albumData.size || albumData.trackCount || 0;
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${albumId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-duration">${trackCount}首</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="window.location.href='album-detail.jsp?id=${albumId}'">查看</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    renderRecentDjs(djs) {
        const container = document.getElementById('recent-container');

        container.innerHTML = djs.map((item, index) => {
            // 【修复】最近播放API返回的数据结构是 { resourceId, playTime, resourceType, data: { ...播客信息 } }
            const djData = item.data || item;
            const djId = item.resourceId || djData.id || djData.djId;
            const title = djData.name || djData.title || '未知播客';
            const artist = djData.creator?.nickname || djData.dj?.nickname || djData.artistName || '未知主播';
            const coverUrl = djData.picUrl || djData.coverImgUrl || djData.coverUrl || djData.cover || 'https://via.placeholder.com/48';
            const programCount = djData.programCount || 0;
            // 【新增】格式化播放时间
            const playTime = item.playTime ? this.formatPlayTime(item.playTime) : '';

            return `
                <div class="song-item" data-id="${djId}">
                    <div class="song-index">${index + 1}</div>
                    <img src="${coverUrl}" alt="${title}" class="song-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="song-info">
                        <div class="song-title" title="${title}">${title}</div>
                        <div class="song-artist">${artist}</div>
                    </div>
                    <div class="song-duration">${programCount}期</div>
                    <div class="song-play-time" style="font-size: 12px; color: #999; margin-right: 12px;">${playTime}</div>
                    <div class="song-actions">
                        <button class="btn btn-primary" onclick="window.location.href='dj-detail.jsp?id=${djId}'">查看</button>
                    </div>
                </div>
            `;
        }).join('');
    }

    formatDuration(ms) {
        const seconds = Math.floor(ms / 1000);
        const minutes = Math.floor(seconds / 60);
        const remainingSeconds = seconds % 60;
        return `${minutes}:${remainingSeconds.toString().padStart(2, '0')}`;
    }

    getTypeName(type) {
        const typeNames = {
            'song': '歌曲',
            'video': '视频',
            'voice': '声音',
            'playlist': '歌单',
            'album': '专辑',
            'dj': '播客'
        };
        return typeNames[type] || '内容';
    }

    showError(elementId, message) {
        const element = document.getElementById(elementId);
        if (element) {
            element.innerHTML = `<div class="error-message">${message}</div>`;
        }
    }

    showSuccess(elementId, message) {
        const element = document.getElementById(elementId);
        if (element) {
            element.innerHTML = `<div class="success-message">${message}</div>`;
        }
    }

    hideError(elementId) {
        const element = document.getElementById(elementId);
        if (element) {
            element.innerHTML = '';
        }
    }

    showCreatePlaylistModal() {
        document.getElementById('create-playlist-modal').classList.add('active');
    }

    createPlaylistFromModal() {
        const name = document.getElementById('modal-playlist-name').value.trim();
        const privacy = document.getElementById('modal-playlist-privacy').checked ? '10' : null;
        const type = document.getElementById('modal-playlist-type').value;

        if (!name) {
            alert('请输入歌单名称');
            return;
        }

        this.createPlaylistFromData(name, privacy, type);
    }

    async createPlaylistFromData(name, privacy, type) {
        console.log('=== 从模态框创建歌单 ===');

        try {
            const userData = localStorage.getItem('netease_user_info');
            const cookie = localStorage.getItem('netease_cookie');
            
            if (cookie && userData) {
                const user = JSON.parse(userData);
                const userId = user.userId || user.id || user.uid;
                
                if (!userId) {
                    alert('无法获取用户信息');
                    return;
                }

                const params = new URLSearchParams();
                params.append('name', name);
                if (privacy) params.append('privacy', privacy);
                params.append('type', type);
                params.append('cookie', cookie);

                console.log('发送创建网易云歌单请求...');
                const response = await fetch('/api/netease/playlist/create', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: params
                });

                const result = await response.json();
                console.log('创建网易云歌单响应:', JSON.stringify(result, null, 2));

                if (result.code === 200) {
                    console.log('✓ 创建网易云歌单成功');
                    alert('歌单创建成功！');
                    this.closeModal('create-playlist-modal');
                    document.getElementById('modal-playlist-name').value = '';
                    document.getElementById('modal-playlist-privacy').checked = false;
                    document.getElementById('modal-playlist-type').value = 'NORMAL';
                    this.loadUserPlaylists();
                } else {
                    console.error('✗ 创建网易云歌单失败:', result.message);
                    alert(result.message || '创建失败');
                }
            } else {
                const userId = Date.now();
                
                const requestBody = {
                    userId: userId,
                    name: name,
                    privacy: privacy ? parseInt(privacy) : 0
                };

                console.log('发送创建本地歌单请求...');
                const response = await fetch('/api/playlist/create', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(requestBody)
                });

                const result = await response.json();
                console.log('创建本地歌单响应:', JSON.stringify(result, null, 2));

                if (result.code === 200) {
                    console.log('✓ 创建本地歌单成功');
                    alert('歌单创建成功！');
                    this.closeModal('create-playlist-modal');
                    document.getElementById('modal-playlist-name').value = '';
                    document.getElementById('modal-playlist-privacy').checked = false;
                    document.getElementById('modal-playlist-type').value = 'NORMAL';
                    this.loadUserPlaylists();
                } else {
                    console.error('✗ 创建本地歌单失败:', result.message);
                    alert(result.message || '创建失败');
                }
            }
        } catch (error) {
            console.error('✗ 创建歌单异常:', error);
            alert('创建失败，请检查网络连接');
        }
    }

    showManagePlaylistModal(id, name) {
        document.getElementById('manage-playlist-id').value = id;
        document.getElementById('manage-playlist-name').value = name;
        document.getElementById('manage-playlist-modal').classList.add('active');
    }

    showEditPlaylistModal(id, name, desc, tags) {
        document.getElementById('edit-playlist-id').value = id;
        document.getElementById('edit-playlist-name').value = name || '';
        document.getElementById('edit-playlist-desc').value = desc || '';
        document.getElementById('edit-playlist-tags').value = tags || '';
        document.getElementById('edit-playlist-cover').value = '';
        document.getElementById('edit-playlist-modal').classList.add('active');
    }

    resetCreateForm() {
        document.getElementById('modal-playlist-name').value = '';
        document.getElementById('modal-playlist-privacy').checked = false;
        document.getElementById('modal-playlist-type').value = 'NORMAL';
    }

    async deletePlaylist(id) {
        if (!confirm('确定要删除这个歌单吗？')) {
            return;
        }

        try {
            const response = await fetch('/api/playlist/delete', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    id: Number(id)
                })
            });
            const result = await response.json();

            if (result.code === 200) {
                alert('删除成功');
                this.loadUserPlaylists();
            } else {
                alert('删除失败：' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('删除歌单失败:', error);
            alert('删除失败，请重试');
        }
    }

    async subscribePlaylist(id, t) {
        try {
            const userData = localStorage.getItem('netease_user_info');
            if (!userData) {
                alert('请先登录');
                return;
            }

            const user = JSON.parse(userData);
            const cookie = localStorage.getItem('netease_cookie');

            const params = new URLSearchParams();
            params.append('id', id);
            params.append('t', t);
            if (cookie) {
                params.append('cookie', cookie);
            }

            const response = await fetch('/api/netease/playlist/subscribe', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });

            const result = await response.json();

            if (result.code === 200) {
                alert(t === '1' ? '收藏成功' : '取消收藏成功');
                this.loadUserPlaylists();
            } else {
                alert('操作失败：' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('操作失败:', error);
            alert('操作失败，请重试');
        }
    }

    async showPlaylistSubscribers(id) {
        try {
            const response = await fetch(`/api/playlist/subscribers/${id}`);
            const result = await response.json();

            if (result.code === 200 && result.data) {
                const subscribers = result.data.subscribers || [];
                const message = subscribers.length > 0 
                    ? `收藏者列表：\n${subscribers.map(s => s.nickname).join('\n')}` 
                    : '暂无收藏者';
                alert(message);
            } else {
                alert('获取收藏者失败');
            }
        } catch (error) {
            console.error('获取收藏者失败:', error);
            alert('获取收藏者失败，请重试');
        }
    }

    async addTracksToPlaylist() {
        const playlistId = document.getElementById('manage-playlist-id').value;
        const trackIds = document.getElementById('add-track-ids').value.trim();

        if (!trackIds) {
            alert('请输入歌曲ID');
            return;
        }

        try {
            const response = await fetch('/api/playlist/tracks/add', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    playlistId: playlistId,
                    trackId: trackIds
                })
            });

            const result = await response.json();

            if (result.code === 200) {
                alert('添加成功');
                document.getElementById('add-track-ids').value = '';
            } else {
                alert('添加失败：' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('添加歌曲失败:', error);
            alert('添加失败，请重试');
        }
    }

    async removeTracksFromPlaylist() {
        const playlistId = document.getElementById('manage-playlist-id').value;
        const trackIds = document.getElementById('remove-track-ids').value.trim();

        if (!trackIds) {
            alert('请输入歌曲ID');
            return;
        }

        if (!confirm('确定要删除这些歌曲吗？')) {
            return;
        }

        try {
            const response = await fetch('/api/playlist/tracks/remove', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    playlistId: playlistId,
                    trackId: trackIds
                })
            });

            const result = await response.json();

            if (result.code === 200) {
                alert('删除成功');
                document.getElementById('remove-track-ids').value = '';
            } else {
                alert('删除失败：' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('删除歌曲失败:', error);
            alert('删除失败，请重试');
        }
    }

    async savePlaylistEdit() {
        const playlistId = document.getElementById('edit-playlist-id').value;
        const name = document.getElementById('edit-playlist-name').value.trim();
        const desc = document.getElementById('edit-playlist-desc').value.trim();
        const tags = document.getElementById('edit-playlist-tags').value.trim();
        const coverFile = document.getElementById('edit-playlist-cover').files[0];

        console.log('=== 保存歌单编辑 ===');
        console.log('playlistId:', playlistId);
        console.log('playlistId type:', typeof playlistId);
        console.log('name:', name);
        console.log('description:', desc);
        console.log('tags:', tags);
        console.log('coverFile:', coverFile);

        if (!name) {
            alert('请输入歌单名称');
            return;
        }

        try {
            const requestBody = {
                id: Number(playlistId),
                name: name
            };

            if (desc) requestBody.description = desc;
            if (tags) requestBody.tags = tags;

            console.log('发送请求体:', JSON.stringify(requestBody, null, 2));

            const response = await fetch('/api/playlist/update', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify(requestBody)
            });

            console.log('响应状态:', response.status);
            const result = await response.json();
            console.log('响应数据:', result);

            if (result.code === 200) {
                if (coverFile) {
                    await this.uploadPlaylistCover(playlistId, coverFile);
                }
                alert('保存成功');
                this.closeModal('edit-playlist-modal');
                this.loadUserPlaylists();
            } else {
                alert('保存失败：' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('保存歌单失败:', error);
            alert('保存失败，请重试');
        }
    }

    async uploadPlaylistCover(playlistId, coverFile) {
        try {
            const formData = new FormData();
            formData.append('playlistId', playlistId);
            formData.append('cover', coverFile);

            const response = await fetch('/api/playlist/upload-cover', {
                method: 'POST',
                body: formData
            });

            const result = await response.json();

            if (result.code !== 200) {
                console.error('上传封面失败:', result.message);
            }
        } catch (error) {
            console.error('上传封面失败:', error);
        }
    }

    closeModal(modalId) {
        document.getElementById(modalId).classList.remove('active');
    }
}

const myMusicManager = new MyMusicManager();

function showCreatePlaylistModal() {
    myMusicManager.showCreatePlaylistModal();
}

function createPlaylist() {
    myMusicManager.showCreatePlaylistModal();
}

function resetCreateForm() {
    myMusicManager.resetCreateForm();
}

function deletePlaylist(id) {
    myMusicManager.deletePlaylist(id);
}

function subscribePlaylist(id, t) {
    myMusicManager.subscribePlaylist(id, t);
}

function showPlaylistSubscribers(id) {
    myMusicManager.showPlaylistSubscribers(id);
}

function addTracksToPlaylist() {
    myMusicManager.addTracksToPlaylist();
}

function removeTracksFromPlaylist() {
    myMusicManager.removeTracksFromPlaylist();
}

function showEditPlaylistModal(id, name, desc, tags) {
    myMusicManager.showEditPlaylistModal(id, name, desc, tags);
}

function savePlaylistEdit() {
    myMusicManager.savePlaylistEdit();
}

function showManagePlaylistModal(id, name) {
    myMusicManager.showManagePlaylistModal(id, name);
}

function closeModal(modalId) {
    document.getElementById(modalId).classList.remove('active');
}

function createPlaylistFromModal() {
    myMusicManager.createPlaylistFromModal();
}

function loadRecentVideos() {
    myMusicManager.loadRecentVideos();
}

function loadRecentData() {
    myMusicManager.loadRecentData();
}

function loadSubscribedMVs() {
    myMusicManager.loadSubscribedMVs();
}

function loadSubscribedArtists() {
    myMusicManager.loadSubscribedArtists();
}

function loadSubscribedVideos() {
    myMusicManager.loadSubscribedVideos();
}

function loadSubscribedTopics() {
    myMusicManager.loadSubscribedTopics();
}

async function unsubscribeMV(mvId) {
    if (!confirm('确定要取消收藏这个MV吗？')) {
        return;
    }
    
    try {
        const rawCookie = localStorage.getItem('netease_cookie');
        const cleanedCookie = myMusicManager.cleanCookie(rawCookie);
        
        const url = '/api/netease/mv/sub?mvid=' + mvId + '&t=0&cookie=' + encodeURIComponent(cleanedCookie);
        const response = await fetch(url);
        const result = await response.json();
        
        if (result.code === 200) {
            alert('取消收藏成功');
            myMusicManager.loadSubscribedMVs();
        } else {
            alert('操作失败：' + (result.msg || '未知错误'));
        }
    } catch (error) {
        console.error('取消收藏MV失败:', error);
        alert('操作失败，请重试');
    }
}

async function unsubscribeVideo(videoId) {
    if (!confirm('确定要取消收藏这个视频吗？')) {
        return;
    }
    
    try {
        const rawCookie = localStorage.getItem('netease_cookie');
        const cleanedCookie = myMusicManager.cleanCookie(rawCookie);
        
        const url = '/api/netease/video/sub?id=' + videoId + '&t=0&cookie=' + encodeURIComponent(cleanedCookie);
        const response = await fetch(url);
        const result = await response.json();
        
        if (result.code === 200) {
            alert('取消收藏成功');
            myMusicManager.loadSubscribedVideos();
        } else {
            alert('操作失败：' + (result.msg || '未知错误'));
        }
    } catch (error) {
        console.error('取消收藏视频失败:', error);
        alert('操作失败，请重试');
    }
}

function playMV(mvId) {
    window.location.href = 'mv-detail.jsp?id=' + mvId;
}

function playVideo(videoId) {
    window.location.href = 'video-detail.jsp?id=' + videoId;
}

async function uncollectMV(mvId) {
    if (!confirm('确定要取消收藏这个MV吗？')) {
        return;
    }
    
    try {
        const userData = localStorage.getItem('netease_user_info');
        if (!userData) {
            alert('请先登录');
            return;
        }
        
        const user = JSON.parse(userData);
        const userId = user.userId || user.id || user.uid;
        
        if (!userId) {
            alert('请先登录');
            return;
        }
        
        const response = await fetch('/api/mv/uncollect', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                userId: userId,
                mvId: mvId
            })
        });
        
        const result = await response.json();
        
        if (result.code === 200) {
            alert('取消收藏成功');
            myMusicManager.loadSubscribedMVs();
        } else {
            alert('操作失败：' + (result.message || '未知错误'));
        }
    } catch (error) {
        console.error('取消收藏MV失败:', error);
        alert('操作失败，请重试');
    }
}

async function uncollectArtist(artistId) {
    if (!confirm('确定要取消收藏这个歌手吗？')) {
        return;
    }
    
    try {
        const userData = localStorage.getItem('netease_user_info');
        if (!userData) {
            alert('请先登录');
            return;
        }
        
        const user = JSON.parse(userData);
        const userId = user.userId || user.id || user.uid;
        
        if (!userId) {
            alert('请先登录');
            return;
        }
        
        const response = await fetch('/api/artist/uncollect', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                userId: userId,
                artistId: artistId
            })
        });
        
        const result = await response.json();
        
        if (result.code === 200) {
            alert('取消收藏成功');
            myMusicManager.loadSubscribedArtists();
        } else {
            alert('操作失败：' + (result.message || '未知错误'));
        }
    } catch (error) {
        console.error('取消收藏歌手失败:', error);
        alert('操作失败，请重试');
    }
}
