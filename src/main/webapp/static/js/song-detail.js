
        // const contextPath = '${pageContext.request.contextPath}';
        
        // 当前歌曲信息（全局变量，用于添加到播放列表等功能）
        let currentSong = null;
        
        // 获取URL参数
        function getUrlParam(name) {
            console.log('========== 获取URL参数 ==========');
            console.log('参数名称:', name);
            console.log('当前URL:', window.location.href);
            console.log('查询字符串:', window.location.search);
            
            const urlParams = new URLSearchParams(window.location.search);
            const value = urlParams.get(name);
            
            console.log('参数值:', value);
            console.log('========== 获取URL参数结束 ==========');
            
            return value;
        }
        
        // 格式化时间
        function formatTime(milliseconds) {
            const totalSeconds = Math.floor(milliseconds / 1000);
            const minutes = Math.floor(totalSeconds / 60);
            const remainingSeconds = totalSeconds % 60;
            return minutes + ':' + (remainingSeconds < 10 ? '0' + remainingSeconds : remainingSeconds);
        }
        
        // 格式化日期
        function formatDate(timestamp) {
            const date = new Date(timestamp);
            const year = date.getFullYear();
            const month = (date.getMonth() + 1).toString().padStart(2, '0');
            const day = date.getDate().toString().padStart(2, '0');
            return year + '-' + month + '-' + day;
        }
        
        // 格式化评论时间
        function formatCommentTime(timestamp) {
            const now = Date.now();
            const diff = now - timestamp;
            const minute = 60 * 1000;
            const hour = 60 * minute;
            const day = 24 * hour;
            const month = 30 * day;
            const year = 365 * day;
            
            if (diff < minute) {
                return '刚刚';
            } else if (diff < hour) {
                return Math.floor(diff / minute) + '分钟前';
            } else if (diff < day) {
                return Math.floor(diff / hour) + '小时前';
            } else if (diff < month) {
                return Math.floor(diff / day) + '天前';
            } else if (diff < year) {
                return Math.floor(diff / month) + '个月前';
            } else {
                return Math.floor(diff / year) + '年前';
            }
        }
        
        // 加载歌曲详情
        async function loadSongDetail() {
            const songId = getUrlParam('id');
            console.log('========== 开始加载歌曲详情 ==========');
            console.log('Song ID:', songId);
            console.log('Context Path:', contextPath);
            console.log('Full URL:', window.location.href);
            
            if (!songId) {
                console.error('歌曲ID不存在');
                document.getElementById('songTitle').textContent = '歌曲ID不存在';
                return;
            }
            
            try {
                const apiUrl = contextPath + '/api/netease/song/detail?ids=' + songId;
                console.log('API URL:', apiUrl);
                const response = await fetch(apiUrl);
                console.log('Response Status:', response.status);
                console.log('Response OK:', response.ok);
                
                if (!response.ok) {
                    throw new Error('HTTP error! status: ' + response.status);
                }
                
                const data = await response.json();
                console.log('API Response:', data);
                console.log('API Response Type:', typeof data);
                console.log('API Response Keys:', Object.keys(data));
                
                // 检查响应格式
                if (data.code === 200) {
                    console.log('响应码正确，开始解析数据');
                    
                    let song = null;
                    
                    // 处理网易云API直接返回的格式
                    if (data.songs && data.songs.length > 0) {
                        console.log('使用直接格式，歌曲数量:', data.songs.length);
                        song = data.songs[0];
                    }
                    // 处理后端封装的格式
                    else if (data.data && data.data.songs && data.data.songs.length > 0) {
                        console.log('使用封装格式，歌曲数量:', data.data.songs.length);
                        song = data.data.songs[0];
                    }
                    
                    if (song) {
                        processSongData(song);
                    } else {
                        console.error('API Response Error - 没有找到歌曲数据');
                        console.error('data.songs:', data.songs);
                        console.error('data.data:', data.data);
                        console.error('data.data.songs:', data.data ? data.data.songs : undefined);
                        document.getElementById('songTitle').textContent = '加载失败：没有找到歌曲数据';
                    }
                } else {
                    console.error('API Response Error - 响应码不正确');
                    console.error('Response Code:', data.code);
                    console.error('Response Message:', data.message);
                    document.getElementById('songTitle').textContent = '加载失败：' + (data.message || '未知错误');
                }
            } catch (error) {
                console.error('加载歌曲详情失败:', error);
                console.error('Error Stack:', error.stack);
                document.getElementById('songTitle').textContent = '加载失败：' + error.message;
            }
            
            console.log('========== 加载歌曲详情结束 ==========');
        }
        
        // 处理歌曲数据
        function processSongData(song) {
            currentSong = song;
            
            // 更新歌曲封面
            const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square';
            document.getElementById('songCover').querySelector('img').src = coverUrl;
            
            // 更新歌曲标题
            document.getElementById('songTitle').textContent = song.name || '未知歌曲';
            
            // 更新VIP标识
            const vipBadge = document.getElementById('vipBadge');
            if (song.fee === 1 || song.fee === 4) {
                vipBadge.style.display = 'inline-flex';
                vipBadge.textContent = 'VIP';
            } else {
                vipBadge.style.display = 'none';
            }
            
            // 更新音质标识
            const qualityBadge = document.getElementById('qualityBadge');
            const qualityMap = {
                'hr': 'Hi-Res',
                'sq': 'SQ',
                'h': '高清',
                'm': '标准',
                'l': '低音质'
            };
            
            let quality = 'm';
            if (song.hr) {
                quality = 'hr';
            } else if (song.sq) {
                quality = 'sq';
            } else if (song.h) {
                quality = 'h';
            } else if (song.m) {
                quality = 'm';
            } else if (song.l) {
                quality = 'l';
            }
            
            qualityBadge.className = 'quality-badge quality-' + quality;
            qualityBadge.textContent = qualityMap[quality] || '标准';
            qualityBadge.style.display = 'inline-flex';
            
            // 更新歌曲副标题
            const subtitle = [];
            if (song.alia && song.alia.length > 0) {
                subtitle.push(song.alia.join(' / '));
            }
            if (song.al && song.al.name) {
                const albumId = song.al.id || '';
                subtitle.push('专辑：<span class="album-link" onclick="goToAlbumDetail(' + albumId + ')">' + song.al.name + '</span>');
            }
            document.getElementById('songSubtitle').innerHTML = subtitle.join(' | ');
            
            // 更新歌手信息
            const artistsContainer = document.getElementById('songArtists');
            if (song.ar && song.ar.length > 0) {
                const artistLinks = song.ar.map(artist => {
                    return '<a href="' + contextPath + '/artist-detail.jsp?id=' + artist.id + '" class="artist-link">' + artist.name + '</a>';
                });
                artistsContainer.innerHTML = '歌手：' + artistLinks.join(' / ');
            } else {
                artistsContainer.textContent = '歌手：未知';
            }
            
            // 更新歌曲统计信息
            const stats = [];
            if (song.dt) {
                stats.push('时长：' + formatTime(song.dt));
            }
            if (song.pop) {
                stats.push('热度：' + song.pop);
            }
            const songStatsEl = document.getElementById('songStats');
            if (songStatsEl) {
                songStatsEl.textContent = stats.join(' | ');
            }
            
            // 更新歌曲详细信息（如果元素存在）
            const albumNameEl = document.getElementById('albumName');
            if (albumNameEl) {
                albumNameEl.textContent = song.al && song.al.name ? song.al.name : '未知专辑';
            }
            
            const songDurationEl = document.getElementById('songDuration');
            if (songDurationEl) {
                songDurationEl.textContent = song.dt ? formatTime(song.dt) : '未知';
            }
            
            const publishTimeEl = document.getElementById('publishTime');
            if (publishTimeEl) {
                publishTimeEl.textContent = song.publishTime ? formatDate(song.publishTime) : '未知';
            }
            
            const songPopularityEl = document.getElementById('songPopularity');
            if (songPopularityEl) {
                songPopularityEl.textContent = song.pop ? song.pop : '未知';
            }
            
            // 加载相似歌曲、评论、包含这首歌的歌单和相关视频
            const songId = getUrlParam('id');
            
            // 获取歌手ID
            let artistId = null;
            if (song.ar && song.ar.length > 0) {
                artistId = song.ar[0].id;
            } else if (song.artists && song.artists.length > 0) {
                artistId = song.artists[0].id;
            }
            
            loadRecentUsers(songId);
            loadSimilarSongs(songId);
            loadComments(songId);
            loadPlaylistsContaining(songId);
            loadRelatedVideos(songId, song.mv, artistId);
            loadSheetMusic(songId);
        }
        
        // 加载包含这首歌的歌单
        async function loadPlaylistsContaining(songId) {
            try {
                console.log('开始加载包含这首歌的歌单:', songId);
                const response = await fetch(contextPath + '/api/netease/simi/playlist?id=' + songId);
                console.log('歌单API响应状态:', response.status);
                const data = await response.json();
                console.log('歌单API响应数据:', data);
                
                if (data.code === 200) {
                    let playlists = [];
                    
                    // 处理网易云API直接返回的格式
                    if (data.playlists && data.playlists.length > 0) {
                        playlists = data.playlists;
                    }
                    // 处理后端封装的格式
                    else if (data.data && data.data.playlists && data.data.playlists.length > 0) {
                        playlists = data.data.playlists;
                    }
                    
                    if (playlists && playlists.length > 0) {
                        console.log('找到歌单数量:', playlists.length);
                        console.log('Context Path:', contextPath);
                        const container = document.getElementById('playlistsContaining');
                        container.innerHTML = playlists.map(playlist => {
                            const coverUrl = playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square';
                            const trackCount = playlist.trackCount || 0;
                            const playCount = playlist.playCount || 0;
                            const playlistLink = 'playlist-detail.jsp?id=' + playlist.id;
                            console.log('歌单链接:', playlistLink);
                            
                            return '<div class="playlist-item">' +
                                '<a href="' + playlistLink + '" class="playlist-link">' +
                                '<div class="playlist-cover">' +
                                '<img src="' + coverUrl + '" alt="' + playlist.name + '">' +
                                '<div class="playlist-play-count">' +
                                '<span>▶</span> ' + formatPlayCount(playCount) +
                                '</div>' +
                                '</div>' +
                                '<div class="playlist-info">' +
                                '<div class="playlist-name">' + playlist.name + '</div>' +
                                '<div class="playlist-meta">' + trackCount + '首</div>' +
                                '</div>' +
                                '</a>' +
                                '</div>';
                        }).join('');
                    } else {
                        console.log('没有找到包含这首歌的歌单');
                        document.getElementById('playlistsContaining').innerHTML = '<div class="no-data">暂无相关歌单</div>';
                    }
                } else {
                    console.log('API响应错误:', data);
                    document.getElementById('playlistsContaining').innerHTML = '<div class="no-data">加载失败</div>';
                }
            } catch (error) {
                console.error('加载包含这首歌的歌单失败:', error);
                document.getElementById('playlistsContaining').innerHTML = '<div class="no-data">加载失败</div>';
            }
        }
        
        // 格式化播放次数
        function formatPlayCount(count) {
            if (count >= 100000000) {
                return (count / 100000000).toFixed(1) + '亿';
            } else if (count >= 10000) {
                return (count / 10000).toFixed(1) + '万';
            }
            return count.toString();
        }
        
        // 加载相关视频和MV
        async function loadRelatedVideos(songId, mvId, artistId) {
            const container = document.getElementById('videosGrid');
            if (!container) return;
            
            container.innerHTML = '<div class="loading">加载视频中...</div>';
            
            const videos = [];
            
            // 1. 首先加载这首歌本身的MV（放在第一位）
            if (mvId && mvId !== '0') {
                try {
                    console.log('加载歌曲本身的MV:', mvId);
                    const currentMV = await loadCurrentSongMV(mvId);
                    if (currentMV) {
                        videos.push(currentMV);
                    }
                } catch (error) {
                    console.error('加载当前歌曲MV失败:', error);
                }
            }
            
            // 2. 加载歌手的其他MV
            if (artistId) {
                try {
                    console.log('加载歌手MV:', artistId);
                    const artistMVs = await loadArtistMVs(artistId, mvId);
                    if (artistMVs && artistMVs.length > 0) {
                        // 去重后添加（排除已添加的当前MV）
                        artistMVs.forEach(mv => {
                            if (!videos.find(v => v.id === mv.id)) {
                                videos.push(mv);
                            }
                        });
                    }
                } catch (error) {
                    console.error('加载歌手MV失败:', error);
                }
            }
            
            // 3. 如果视频不足，加载相似MV
            if (videos.length < 4 && mvId && mvId !== '0') {
                try {
                    console.log('加载相似MV:', mvId);
                    const simiMVs = await loadSimiMVs(mvId);
                    if (simiMVs && simiMVs.length > 0) {
                        // 去重后添加
                        simiMVs.forEach(mv => {
                            if (!videos.find(v => v.id === mv.id)) {
                                videos.push(mv);
                            }
                        });
                    }
                } catch (error) {
                    console.error('加载相似MV失败:', error);
                }
            }
            
            // 4. 如果还没有视频，加载Mlog
            if (videos.length === 0) {
                try {
                    let apiUrl = contextPath + '/api/netease/mlog/music/rcmd?songid=' + songId;
                    apiUrl += '&limit=8';
                    
                    console.log('加载Mlog视频URL:', apiUrl);
                    const response = await fetch(apiUrl);
                    const data = await response.json();
                    console.log('Mlog视频API响应:', data);
                    
                    if (data.code === 200) {
                        let mlogVideos = [];
                        
                        if (data.data && Array.isArray(data.data)) {
                            mlogVideos = data.data;
                        } else if (data.data && data.data.feeds && Array.isArray(data.data.feeds)) {
                            mlogVideos = data.data.feeds;
                        }
                        
                        if (mlogVideos && mlogVideos.length > 0) {
                            mlogVideos.forEach(video => {
                                videos.push(video);
                            });
                        }
                    }
                } catch (error) {
                    console.error('加载Mlog视频失败:', error);
                }
            }
            
            // 5. 渲染视频列表
            if (videos.length > 0) {
                renderVideos(videos, container);
            } else {
                container.innerHTML = '<div class="no-videos"><div class="no-videos-icon">🎬</div><p>暂无相关视频</p></div>';
            }
        }
        
        // 加载当前歌曲的MV（标记为当前播放）
        async function loadCurrentSongMV(mvId) {
            try {
                const response = await fetch(contextPath + '/api/netease/mv/detail?mvid=' + mvId);
                const data = await response.json();
                console.log('当前歌曲MV详情:', data);
                
                if (data.code === 200 && data.data) {
                    let mvData = data.data.data || data.data;
                    
                    return {
                        type: 'mv',
                        id: mvId,
                        coverUrl: mvData.cover || mvData.coverUrl || mvData.imgurl || mvData.imgurl16v9 || '',
                        title: mvData.name || '歌曲MV',
                        duration: mvData.duration || 0,
                        playCount: mvData.playCount || 0,
                        publishTime: mvData.publishTime || '',
                        creator: { nickname: '当前歌曲MV', name: '当前歌曲MV' },
                        url: '/mv-detail?id=' + mvId,
                        isCurrentSong: true  // 标记为当前歌曲的MV
                    };
                }
                return null;
            } catch (error) {
                console.error('获取当前歌曲MV失败:', error);
                return null;
            }
        }
        
        // 加载歌手的MV
        async function loadArtistMVs(artistId, currentMvId) {
            try {
                const response = await fetch(contextPath + '/api/netease/artist/mv?id=' + artistId + '&limit=8');
                const data = await response.json();
                console.log('歌手MV API响应:', data);
                
                if (data.code === 200 && data.data) {
                    let mvs = [];
                    
                    // 处理嵌套格式
                    if (data.data.mvs && Array.isArray(data.data.mvs)) {
                        mvs = data.data.mvs;
                    } else if (Array.isArray(data.data)) {
                        mvs = data.data;
                    }
                    
                    // 转换为统一格式，过滤掉当前歌曲的MV
                    return mvs
                        .filter(mv => mv.id != currentMvId)
                        .slice(0, 6)
                        .map(mv => ({
                            type: 'mv',
                            id: mv.id,
                            coverUrl: mv.imgurl16v9 || mv.cover || mv.imgurl || '',
                            title: mv.name || 'MV',
                            duration: mv.duration || 0,
                            playCount: mv.playCount || 0,
                            publishTime: mv.publishTime || '',
                            creator: { nickname: '官方MV', name: '官方MV' },
                            url: '/mv-detail?id=' + mv.id
                        }));
                }
                return [];
            } catch (error) {
                console.error('获取歌手MV失败:', error);
                return [];
            }
        }
        
        // 加载相似MV
        async function loadSimiMVs(mvId) {
            try {
                const response = await fetch(contextPath + '/api/netease/simi/mv?mvid=' + mvId);
                const data = await response.json();
                console.log('相似MV API响应:', data);
                
                if (data.code === 200 && data.data) {
                    let mvs = [];
                    
                    if (data.data.mvs && Array.isArray(data.data.mvs)) {
                        mvs = data.data.mvs;
                    } else if (Array.isArray(data.data)) {
                        mvs = data.data;
                    }
                    
                    return mvs.slice(0, 4).map(mv => ({
                        type: 'mv',
                        id: mv.id,
                        coverUrl: mv.cover || mv.coverUrl || mv.imgurl || '',
                        title: mv.name || '相似MV',
                        duration: mv.duration || 0,
                        playCount: mv.playCount || 0,
                        creator: { nickname: '相似推荐', name: '相似推荐' },
                        url: '/mv-detail?id=' + mv.id
                    }));
                }
                return [];
            } catch (error) {
                console.error('获取相似MV失败:', error);
                return [];
            }
        }
        
        // 加载MV详情
        async function loadMvDetail(mvId) {
            try {
                const response = await fetch(contextPath + '/api/netease/mv/detail?mvid=' + mvId);
                const data = await response.json();
                console.log('MV详情API响应:', data);
                
                if (data.code === 200 && data.data) {
                    // 处理直接返回格式
                    if (data.data.data) {
                        return data.data.data;
                    }
                    // 处理嵌套格式
                    return data.data;
                }
                return null;
            } catch (error) {
                console.error('获取MV详情失败:', error);
                return null;
            }
        }
        
        // 渲染视频列表
        function renderVideos(videos, container) {
            container.innerHTML = videos.map(video => {
                // 提取视频信息
                let coverUrl = '';
                let title = '';
                let creatorName = '';
                let creatorAvatar = '';
                let duration = '';
                let videoUrl = '';
                let videoId = '';
                let isMV = false;
                let playCount = 0;
                
                // 处理MV类型（我们手动构建的MV数据）
                if (video.type === 'mv') {
                    coverUrl = video.coverUrl || '';
                    title = video.title || '官方MV';
                    duration = video.duration ? formatTime(video.duration) : '';
                    creatorName = video.isCurrentSong ? '当前歌曲MV' : '官方MV';
                    videoUrl = video.url || '';
                    playCount = video.playCount || 0;
                    isMV = true;
                    // 提取MV ID
                    if (video.id) {
                        videoId = video.id;
                    } else if (videoUrl) {
                        const match = videoUrl.match(/id=(\d+)/);
                        if (match) videoId = match[1];
                    }
                }
                // 处理Mlog视频（API返回的数据）
                else if (video.resource) {
                    const resource = video.resource;
                    coverUrl = resource.coverUrl || resource.cover || '';
                    title = resource.title || resource.name || '未知视频';
                    duration = resource.duration ? formatTime(resource.duration) : '';
                    playCount = resource.playCount || resource.playTime || 0;
                    
                    if (resource.creator) {
                        creatorName = resource.creator.nickname || resource.creator.name || '未知用户';
                        creatorAvatar = resource.creator.avatarUrl || '';
                    }
                    
                    videoUrl = resource.url || resource.webUrl || '';
                } else {
                    coverUrl = video.coverUrl || video.cover || '';
                    title = video.title || video.name || '未知视频';
                    duration = video.duration ? formatTime(video.duration) : '';
                    playCount = video.playCount || video.playTime || 0;
                    
                    if (video.creator) {
                        creatorName = video.creator.nickname || video.creator.name || '未知用户';
                        creatorAvatar = video.creator.avatarUrl || '';
                    }
                    
                    videoUrl = video.url || video.webUrl || '';
                }
                
                // 如果没有封面，使用默认图片
                if (!coverUrl) {
                    coverUrl = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgZmlsbD0iI2YwZjBmMCIvPjx0ZXh0IHg9IjUwJSIgeT0iNTAlIiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iNDAiIGZpbGw9IiM5OTkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGR5PSIuM2VtIj7wn5O8PC90ZXh0Pjwvc3ZnPg==';
                }
                
                // MV标签（当前歌曲的MV用不同颜色）
                let mvBadge = '';
                if (isMV) {
                    if (video.isCurrentSong) {
                        mvBadge = '<span style="position: absolute; top: 8px; left: 8px; background: #1890ff; color: #fff; padding: 2px 8px; border-radius: 4px; font-size: 12px; font-weight: 600;">本曲MV</span>';
                    } else {
                        mvBadge = '<span style="position: absolute; top: 8px; left: 8px; background: #ff4d4f; color: #fff; padding: 2px 8px; border-radius: 4px; font-size: 12px; font-weight: 600;">MV</span>';
                    }
                }
                
                // 播放量显示
                const playCountBadge = playCount > 0 ? '<span style="position: absolute; top: 8px; right: 8px; background: rgba(0,0,0,0.6); color: #fff; padding: 2px 8px; border-radius: 4px; font-size: 12px;">▶ ' + formatPlayCount(playCount) + '</span>' : '';
                
                return '<div class="video-card" data-id="' + (videoId || '') + '" data-url="' + (videoUrl || '') + '" data-title="' + (title || '') + '">' +
                    '<div class="video-cover">' +
                    mvBadge +
                    playCountBadge +
                    '<img src="' + coverUrl + '" alt="' + title + '" onerror="this.src=\'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgZmlsbD0iI2YwZjBmMCIvPjx0ZXh0IHg9IjUwJSIgeT0iNTAlIiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iNDAiIGZpbGw9IiM5OTkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGR5PSIuM2VtIj7wn5O8PC90ZXh0Pjwvc3ZnPg==\'">' +
                    '<div class="video-play-icon">▶</div>' +
                    (duration ? '<div class="video-duration">' + duration + '</div>' : '') +
                    '</div>' +
                    '<div class="video-info">' +
                    '<div class="video-title">' + title + '</div>' +
                    '<div class="video-creator">' +
                    (creatorAvatar ? '<img src="' + creatorAvatar + '" alt="">' : '') +
                    '<span>' + creatorName + '</span>' +
                    '</div>' +
                    '</div>' +
                    '</div>';
            }).join('');
            
            // 添加点击事件
            document.querySelectorAll('.video-card').forEach(card => {
                card.addEventListener('click', function() {
                    const videoUrl = this.getAttribute('data-url');
                    const videoId = this.getAttribute('data-id');
                    const videoTitle = this.getAttribute('data-title');
                    
                    if (videoId && videoUrl && videoUrl.startsWith('/mv-detail')) {
                        // MV类型，弹窗播放
                        openVideoModal(videoId, videoTitle);
                    } else if (videoUrl) {
                        // 外部链接
                        window.open(videoUrl, '_blank');
                    } else {
                        alert('该视频暂无法播放');
                    }
                });
            });
        }
        
        // 打开视频播放弹窗
        async function openVideoModal(mvId, title) {
            const modal = document.getElementById('videoModal');
            const player = document.getElementById('videoPlayer');
            const info = document.getElementById('videoModalInfo');
            
            // 显示弹窗
            modal.style.display = 'flex';
            document.body.style.overflow = 'hidden'; // 禁止背景滚动
            
            // 设置视频信息
            info.innerHTML = '<div class="video-modal-title">' + (title || 'MV播放') + '</div>';
            
            // 获取MV播放地址
            try {
                player.innerHTML = '<div style="display: flex; align-items: center; justify-content: center; height: 100%; color: #999;">加载中...</div>';
                
                const response = await fetch(contextPath + '/api/netease/mv/url?id=' + mvId);
                const data = await response.json();
                console.log('MV播放地址:', data);
                
                if (data.code === 200 && data.data) {
                    let videoUrl = '';
                    
                    // 处理不同格式的返回数据
                    if (data.data.data && data.data.data.url) {
                        videoUrl = data.data.data.url;
                    } else if (data.data.url) {
                        videoUrl = data.data.url;
                    }
                    
                    if (videoUrl) {
                        player.src = videoUrl;
                        player.play();
                    } else {
                        player.innerHTML = '<div style="display: flex; align-items: center; justify-content: center; height: 100%; color: #999;">暂无播放地址</div>';
                    }
                } else {
                    player.innerHTML = '<div style="display: flex; align-items: center; justify-content: center; height: 100%; color: #999;">获取播放地址失败</div>';
                }
            } catch (error) {
                console.error('获取MV播放地址失败:', error);
                player.innerHTML = '<div style="display: flex; align-items: center; justify-content: center; height: 100%; color: #999;">加载失败</div>';
            }
        }
        
        // 关闭视频播放弹窗
        function closeVideoModal() {
            const modal = document.getElementById('videoModal');
            const player = document.getElementById('videoPlayer');
            
            // 停止播放
            player.pause();
            player.src = '';
            
            // 隐藏弹窗
            modal.style.display = 'none';
            document.body.style.overflow = ''; // 恢复背景滚动
        }
        
        // ESC键关闭弹窗
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeVideoModal();
            }
        });
        
        // 加载最近活跃听众（通过最新评论获取）
        async function loadRecentUsers(songId) {
            try {
                console.log('开始加载最近活跃听众, songId:', songId);
                // 使用评论接口获取最新评论的用户
                const response = await fetch(contextPath + '/api/netease/comment/music?id=' + songId + '&limit=8&offset=0');
                const data = await response.json();
                console.log('Recent Listeners API Response:', data);
                
                if (data.code === 200) {
                    let users = [];
                    
                    // 获取实际数据
                    let actualData = data.data;
                    if (actualData && actualData.data) {
                        actualData = actualData.data;
                    }
                    
                    // 从评论中提取用户
                    if (actualData && actualData.comments && Array.isArray(actualData.comments)) {
                        // 提取评论中的用户，去重
                        const userMap = new Map();
                        actualData.comments.forEach(comment => {
                            if (comment.user && !userMap.has(comment.user.userId)) {
                                userMap.set(comment.user.userId, comment.user);
                            }
                        });
                        users = Array.from(userMap.values());
                        console.log('从评论中获取用户:', users.length);
                    }
                    
                    if (users && users.length > 0) {
                        const container = document.getElementById('recentUsers');
                        container.innerHTML = '<div class="recent-users-grid">' + 
                            users.slice(0, 8).map(user => {
                                const avatarUrl = user.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%20placeholder&image_size=square';
                                const nickname = user.nickname || '未知用户';
                                
                                return '<div class="recent-user-item" data-id="' + user.userId + '">' +
                                    '<div class="recent-user-avatar">' +
                                    '<img src="' + avatarUrl + '" alt="' + nickname + '">' +
                                    '</div>' +
                                    '<div class="recent-user-name">' + nickname + '</div>' +
                                    '</div>';
                            }).join('') + 
                            '</div>';
                        
                        // 为用户添加点击事件
                        document.querySelectorAll('.recent-user-item').forEach(item => {
                            item.addEventListener('click', function() {
                                const userId = this.getAttribute('data-id');
                                if (userId) {
                                    window.location.href = contextPath + '/user-detail.jsp?id=' + userId;
                                }
                            });
                        });
                    } else {
                        // 没有数据时隐藏整个区域
                        const section = document.getElementById('recentUsers').closest('.sidebar-section');
                        if (section) {
                            section.style.display = 'none';
                        }
                    }
                } else {
                    // 加载失败时隐藏整个区域
                    const section = document.getElementById('recentUsers').closest('.sidebar-section');
                    if (section) {
                        section.style.display = 'none';
                    }
                }
            } catch (error) {
                console.error('加载最近听众失败:', error);
                // 出错时隐藏整个区域
                const section = document.getElementById('recentUsers').closest('.sidebar-section');
                if (section) {
                    section.style.display = 'none';
                }
            }
        }
        
        // 加载相似歌曲
        async function loadSimilarSongs(songId) {
            try {
                const response = await fetch(contextPath + '/api/netease/simi/song?id=' + songId);
                const data = await response.json();
                console.log('Similar Songs API Response:', data);
                
                if (data.code === 200) {
                    // 处理网易云API直接返回的格式
                    if (data.songs && data.songs.length > 0) {
                        const container = document.getElementById('similarSongs');
                        container.innerHTML = data.songs.map(song => {
                            const coverUrl = song.album && song.album.picUrl ? song.album.picUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square';
                            const artistNames = song.artists ? song.artists.map(a => a.name).join(' / ') : '未知歌手';
                            const duration = song.duration ? formatTime(song.duration) : '未知';
                            
                            return '<div class="similar-song-item" data-id="' + song.id + '">' +
                                '<div class="similar-song-cover">' +
                                '<img src="' + coverUrl + '" alt="' + song.name + '">' +
                                '</div>' +
                                '<div class="similar-song-info">' +
                                '<div class="similar-song-title">' + song.name + '</div>' +
                                '<div class="similar-song-artist">' + artistNames + '</div>' +
                                '</div>' +
                                '<div class="similar-song-action">▶</div>' +
                                '</div>';
                        }).join('');
                        
                        // 为相似歌曲添加点击事件
                        document.querySelectorAll('.similar-song-item').forEach(item => {
                            item.addEventListener('click', function() {
                                const songId = this.getAttribute('data-id');
                                window.location.href = contextPath + '/song-detail?id=' + songId + '&v=' + Date.now();
                            });
                        });
                    }
                    // 处理后端封装的格式
                    else if (data.data && data.data.songs && data.data.songs.length > 0) {
                        const container = document.getElementById('similarSongs');
                        container.innerHTML = data.data.songs.map(song => {
                            const coverUrl = song.album && song.album.picUrl ? song.album.picUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square';
                            const artistNames = song.artists ? song.artists.map(a => a.name).join(' / ') : '未知歌手';
                            const duration = song.duration ? formatTime(song.duration) : '未知';
                            
                            return '<div class="similar-song-item" data-id="' + song.id + '">' +
                                '<div class="similar-song-cover">' +
                                '<img src="' + coverUrl + '" alt="' + song.name + '">' +
                                '</div>' +
                                '<div class="similar-song-info">' +
                                '<div class="similar-song-title">' + song.name + '</div>' +
                                '<div class="similar-song-artist">' + artistNames + '</div>' +
                                '</div>' +
                                '<div class="similar-song-action">▶</div>' +
                                '</div>';
                        }).join('');
                        
                        // 为相似歌曲添加点击事件
                        document.querySelectorAll('.similar-song-item').forEach(item => {
                            item.addEventListener('click', function() {
                                const songId = this.getAttribute('data-id');
                                window.location.href = contextPath + '/song-detail?id=' + songId + '&v=' + Date.now();
                            });
                        });
                    }
                    else {
                        document.getElementById('similarSongs').innerHTML = '<div class="loading">暂无相似歌曲</div>';
                    }
                } else {
                    document.getElementById('similarSongs').innerHTML = '<div class="loading">暂无相似歌曲</div>';
                }
            } catch (error) {
                console.error('加载相似歌曲失败:', error);
                document.getElementById('similarSongs').innerHTML = '<div class="error-message">加载失败</div>';
            }
        }
        
        // 评论分页状态
        const commentPagination = {
            currentPage: 1,
            pageSize: 20,
            totalComments: 0,
            totalPages: 1
        };

        // 获取歌曲评论
        async function getSongComments(limit = 20, offset = 0) {
            const songId = getUrlParam('id');
            
            try {
                const response = await fetch('http://localhost:8083/api/netease/comment/music?id=' + songId + '&limit=' + limit + '&offset=' + offset + '&_=' + Date.now());
                const data = await response.json();
                
                if (data.code === 200 && data.data) {
                    const comments = data.data.comments || [];
                    const total = data.data.total || 0;
                    return { comments, total };
                } else {
                    return { comments: [], total: 0 };
                }
            } catch (error) {
                console.error('网络错误:', error);
                return { comments: [], total: 0 };
            }
        }

        // 获取热门评论
        async function getHotComments(limit = 10) {
            const songId = getUrlParam('id');
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment/hot?id=' + songId + '&type=0&limit=' + limit + '&_=' + Date.now();
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url);
                const data = await response.json();
                
                if (data.code === 200 && data.data) {
                    let hotComments = data.data.hotComments || [];
                    if (hotComments.length === 0 && data.data.comments && data.data.comments.length > 0) {
                        hotComments = data.data.comments;
                    }
                    return hotComments;
                } else {
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }

        // 获取楼层评论
        async function getFloorComments(parentCommentId, limit = 20) {
            const songId = getUrlParam('id');
            try {
                const response = await fetch('http://localhost:8083/api/netease/comment/floor?parentCommentId=' + parentCommentId + '&id=' + songId + '&type=0&limit=' + limit);
                const data = await response.json();
                console.log('楼层评论API响应:', data);
                console.log('楼层评论data.data:', data.data);
                
                if (data.code === 200 && data.data) {
                    const comments = data.data.comments || data.data.data?.comments || [];
                    console.log('楼层评论数组:', comments);
                    return comments;
                } else {
                    console.error('获取楼层评论失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }

        // 渲染热门评论
        async function renderHotComments() {
            const container = document.getElementById('hot-comments-list');
            
            try {
                const comments = await getHotComments();
                if (comments.length > 0) {
                    const commentElements = comments.map(comment => {
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.replyCount || comment.replyCount || 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        
                        return '<div class="comment-item" data-comment-id="' + commentId + '" data-user-id="' + userId + '">' +
                               '<div class="comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="comment-content">' +
                               '<div class="comment-header">' +
                               '<span class="comment-user">' + userName + '</span>' +
                               '<span class="comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="comment-text">' + content + '</div>' +
                               '<div class="comment-actions">' +
                               '<button class="comment-action-btn like-btn ' + (isLiked ? 'liked' : '') + '" onclick="likeComment(\'' + commentId + '\', ' + isLiked + ')">' +
                               '👍 <span class="like-count">' + likedCount + '</span>' +
                               '</button>' +
                               '<button class="comment-action-btn hug-btn" onclick="hugComment(\'' + commentId + '\', \'' + userId + '\')">' +
                               '🤗' +
                               '</button>' +
                               '<button class="comment-action-btn reply-btn" onclick="showReplyInput(\'' + commentId + '\')">' +
                               '💬 回复' +
                               '</button>' +
                               '<button class="comment-action-btn floor-btn" onclick="toggleFloorComments(\'' + commentId + '\')">' +
                               '📋 ' + replyCount + '楼层' +
                               '</button>' +
                               '</div>' +
                               '<div class="reply-input-container" id="reply-input-' + commentId + '" style="display: none;">' +
                               '<textarea class="reply-textarea" id="reply-textarea-' + commentId + '" placeholder="写下你的回复..."></textarea>' +
                               '<div class="reply-buttons">' +
                               '<button class="reply-submit-btn" onclick="submitReply(\'' + commentId + '\')">发送</button>' +
                               '<button class="reply-cancel-btn" onclick="hideReplyInput(\'' + commentId + '\')">取消</button>' +
                               '</div>' +
                               '</div>' +
                               '<div class="floor-comments" id="floor-comments-' + commentId + '" style="display: none;">' +
                               '<div class="floor-comments-loading">加载中...</div>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = commentElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">' +
                               '暂无热门评论' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染热门评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }

        // 渲染最新评论
        async function renderNewComments() {
            const container = document.getElementById('comments-list');
            
            try {
                const offset = (commentPagination.currentPage - 1) * commentPagination.pageSize;
                const result = await getSongComments(commentPagination.pageSize, offset);
                const comments = result.comments;
                const total = result.total;
                
                commentPagination.totalComments = total;
                commentPagination.totalPages = Math.ceil(total / commentPagination.pageSize) || 1;
                
                const totalCountEl = document.getElementById('comment-total-count');
                if (totalCountEl) {
                    totalCountEl.textContent = `(共 ${total} 条)`;
                }
                
                updatePaginationControls();
                
                if (comments.length > 0) {
                    const commentElements = comments.map(comment => {
                        const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '未知用户';
                        const content = comment.content || '暂无内容';
                        const time = formatCommentTime(comment.time || Date.now());
                        const likedCount = comment.likedCount || 0;
                        const commentId = comment.commentId || comment.id;
                        const replyCount = comment.replyCount || comment.replyCount || 0;
                        const isLiked = comment.liked || false;
                        const userId = comment.user && comment.user.userId ? comment.user.userId : '';
                        
                        return '<div class="comment-item" data-comment-id="' + commentId + '" data-user-id="' + userId + '">' +
                               '<div class="comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="comment-content">' +
                               '<div class="comment-header">' +
                               '<span class="comment-user">' + userName + '</span>' +
                               '<span class="comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="comment-text">' + content + '</div>' +
                               '<div class="comment-actions">' +
                               '<button class="comment-action-btn like-btn ' + (isLiked ? 'liked' : '') + '" onclick="likeComment(\'' + commentId + '\', ' + isLiked + ')">' +
                               '👍 <span class="like-count">' + likedCount + '</span>' +
                               '</button>' +
                               '<button class="comment-action-btn hug-btn" onclick="hugComment(\'' + commentId + '\', \'' + userId + '\')">' +
                               '🤗' +
                               '</button>' +
                               '<button class="comment-action-btn reply-btn" onclick="showReplyInput(\'' + commentId + '\')">' +
                               '💬 回复' +
                               '</button>' +
                               '<button class="comment-action-btn floor-btn" onclick="toggleFloorComments(\'' + commentId + '\')">' +
                               '📋 ' + replyCount + '楼层' +
                               '</button>' +
                               '</div>' +
                               '<div class="reply-input-container" id="reply-input-' + commentId + '" style="display: none;">' +
                               '<textarea class="reply-textarea" id="reply-textarea-' + commentId + '" placeholder="写下你的回复..."></textarea>' +
                               '<div class="reply-buttons">' +
                               '<button class="reply-submit-btn" onclick="submitReply(\'' + commentId + '\')">发送</button>' +
                               '<button class="reply-cancel-btn" onclick="hideReplyInput(\'' + commentId + '\')">取消</button>' +
                               '</div>' +
                               '</div>' +
                               '<div class="floor-comments" id="floor-comments-' + commentId + '" style="display: none;">' +
                               '<div class="floor-comments-loading">加载中...</div>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = commentElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '暂无评论' +
                               '</div>';
                }
            } catch (error) {
                console.error('渲染最新评论失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">' +
                               '加载失败，请刷新重试' +
                               '</div>';
            }
        }

        // 发送评论
        async function submitComment() {
            const songId = getUrlParam('id');
            const textarea = document.getElementById('comment-textarea');
            if (!textarea || !textarea.value.trim()) {
                alert('请输入评论内容');
                return;
            }
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment?t=1&type=0&id=' + songId + '&content=' + encodeURIComponent(textarea.value);
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('评论成功！');
                    textarea.value = '';
                    await renderNewComments();
                } else {
                    alert('评论失败，请重试');
                }
            } catch (error) {
                console.error('评论失败:', error);
                alert('评论失败，请重试');
            }
        }

        // 点赞评论
        async function likeComment(commentId, isLiked) {
            const songId = getUrlParam('id');
            try {
                const t = isLiked ? 0 : 1;
                const cookie = localStorage.getItem('netease_cookie');
                console.log('从localStorage获取的cookie:', cookie ? cookie.substring(0, 100) + '...' : 'null');
                console.log('cookie长度:', cookie ? cookie.length : 0);
                
                let url = 'http://localhost:8083/api/netease/comment/like?id=' + songId + '&cid=' + commentId + '&t=' + t + '&type=0';
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                
                console.log('点赞API响应状态:', response.status);
                const text = await response.text();
                console.log('点赞API响应内容:', text);
                
                let data;
                try {
                    data = JSON.parse(text);
                } catch (e) {
                    console.error('解析JSON失败:', e);
                    alert('点赞失败，服务器返回错误');
                    return;
                }
                
                console.log('点赞API解析后数据:', data);
                
                if (data.code === 200) {
                    const commentItem = document.querySelector('[data-comment-id="' + commentId + '"]');
                    if (commentItem) {
                        const likeBtn = commentItem.querySelector('.like-btn');
                        const likeCount = likeBtn.querySelector('.like-count');
                        const currentCount = parseInt(likeCount.textContent);
                        
                        if (isLiked) {
                            likeBtn.classList.remove('liked');
                            likeCount.textContent = currentCount - 1;
                        } else {
                            likeBtn.classList.add('liked');
                            likeCount.textContent = currentCount + 1;
                        }
                        
                        likeBtn.onclick = function() {
                            likeComment(commentId, !isLiked);
                        };
                    }
                } else {
                    alert('点赞失败: ' + (data.message || '未知错误') + '\n请先登录网易云音乐账号');
                }
            } catch (error) {
                console.error('点赞失败:', error);
                alert('点赞失败，请重试');
            }
        }

        // 抱一抱评论
        async function hugComment(commentId, userId) {
            const songId = getUrlParam('id');
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/hug/comment?uid=' + userId + '&cid=' + commentId + '&sid=' + songId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('抱一抱成功！');
                } else {
                    alert('抱一抱失败，请重试');
                }
            } catch (error) {
                console.error('抱一抱失败:', error);
                alert('抱一抱失败，请重试');
            }
        }

        // 显示回复输入框
        function showReplyInput(commentId) {
            const replyInput = document.getElementById('reply-input-' + commentId);
            if (replyInput) {
                replyInput.style.display = 'block';
                const textarea = document.getElementById('reply-textarea-' + commentId);
                if (textarea) {
                    textarea.focus();
                }
            }
        }

        // 隐藏回复输入框
        function hideReplyInput(commentId) {
            const replyInput = document.getElementById('reply-input-' + commentId);
            if (replyInput) {
                replyInput.style.display = 'none';
                const textarea = document.getElementById('reply-textarea-' + commentId);
                if (textarea) {
                    textarea.value = '';
                }
            }
        }

        // 提交回复
        async function submitReply(commentId) {
            const songId = getUrlParam('id');
            const textarea = document.getElementById('reply-textarea-' + commentId);
            if (!textarea || !textarea.value.trim()) {
                alert('请输入回复内容');
                return;
            }
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = 'http://localhost:8083/api/netease/comment?t=2&type=0&id=' + songId + '&content=' + encodeURIComponent(textarea.value) + '&commentId=' + commentId;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('回复成功！');
                    hideReplyInput(commentId);
                    await renderNewComments();
                } else {
                    alert('回复失败，请重试');
                }
            } catch (error) {
                console.error('回复失败:', error);
                alert('回复失败，请重试');
            }
        }

        // 展开/收起楼层评论
        async function toggleFloorComments(commentId) {
            const floorContainer = document.getElementById('floor-comments-' + commentId);
            if (!floorContainer) return;
            
            const isVisible = floorContainer.style.display !== 'none';
            
            if (isVisible) {
                floorContainer.style.display = 'none';
            } else {
                floorContainer.style.display = 'block';
                const floorComments = await getFloorComments(commentId);
                if (floorComments.length > 0) {
                    const floorElements = floorComments.map(floorComment => {
                        const userAvatar = floorComment.user && floorComment.user.avatarUrl ? floorComment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                        const userName = floorComment.user && floorComment.user.nickname ? floorComment.user.nickname : '未知用户';
                        const content = floorComment.content || '暂无内容';
                        const time = formatCommentTime(floorComment.time || Date.now());
                        const likedCount = floorComment.likedCount || 0;
                        
                        return '<div class="floor-comment-item">' +
                               '<div class="floor-comment-avatar">' +
                               '<img src="' + userAvatar + '" alt="' + userName + '">' +
                               '</div>' +
                               '<div class="floor-comment-content">' +
                               '<div class="floor-comment-header">' +
                               '<span class="floor-comment-user">' + userName + '</span>' +
                               '<span class="floor-comment-time">' + time + '</span>' +
                               '</div>' +
                               '<div class="floor-comment-text">' + content + '</div>' +
                               '<div class="floor-comment-actions">' +
                               '<span class="floor-comment-likes">👍 ' + likedCount + '</span>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    floorContainer.innerHTML = floorElements.join('');
                } else {
                    floorContainer.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无回复</div>';
                }
            }
        }

        // 更新分页控件状态
        function updatePaginationControls() {
            const paginationContainer = document.getElementById('pagination-container');
            const currentPageEl = document.getElementById('current-page');
            const totalPagesEl = document.getElementById('total-pages');
            const prevBtn = document.getElementById('prev-page');
            const nextBtn = document.getElementById('next-page');
            
            if (!paginationContainer || !currentPageEl || !totalPagesEl || !prevBtn || !nextBtn) {
                return;
            }
            
            // 如果有评论，显示分页控件
            if (commentPagination.totalComments > 0) {
                paginationContainer.style.display = 'block';
                
                // 更新页码显示
                currentPageEl.textContent = commentPagination.currentPage;
                totalPagesEl.textContent = commentPagination.totalPages;
                
                // 更新按钮状态
                prevBtn.disabled = commentPagination.currentPage <= 1;
                nextBtn.disabled = commentPagination.currentPage >= commentPagination.totalPages;
            } else {
                paginationContainer.style.display = 'none';
            }
        }

        // 切换页面
        async function changePage(delta) {
            const newPage = commentPagination.currentPage + delta;
            
            if (newPage < 1 || newPage > commentPagination.totalPages) {
                return;
            }
            
            commentPagination.currentPage = newPage;
            
            // 重新加载评论
            await renderNewComments();
            
            // 滚动到评论区域顶部
            const commentsSection = document.querySelector('.comment-section');
            if (commentsSection) {
                commentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }

        // 加载评论
        async function loadComments(songId) {
            // 重置分页状态
            commentPagination.currentPage = 1;
            commentPagination.totalComments = 0;
            commentPagination.totalPages = 1;
            
            // 强制清空现有评论
            const hotCommentsList = document.getElementById('hot-comments-list');
            const commentsList = document.getElementById('comments-list');
            const totalCountEl = document.getElementById('comment-total-count');
            
            if (hotCommentsList) {
                hotCommentsList.innerHTML = '';
            }
            if (commentsList) {
                commentsList.innerHTML = '';
            }
            if (totalCountEl) {
                totalCountEl.textContent = '';
            }
            
            await renderHotComments();
            await renderNewComments();
        }
        
        // 页面加载完成后执行
        document.addEventListener('DOMContentLoaded', function() {
            loadSongDetail();
            
            // 播放按钮点击事件
            document.getElementById('playBtn').addEventListener('click', async function() {
                const songId = getUrlParam('id');
                if (songId) {
                    // 获取当前歌曲信息
                    const songTitleEl = document.getElementById('songTitle');
                    const songArtistsEl = document.getElementById('songArtists');
                    const songCoverEl = document.getElementById('songCover');
                    
                    if (!songTitleEl || !songArtistsEl || !songCoverEl) {
                        console.error('歌曲信息元素未找到');
                        return;
                    }
                    
                    const song = {
                        id: songId,
                        name: songTitleEl.textContent,
                        artists: Array.from(songArtistsEl.querySelectorAll('.artist-link')).map(link => link.textContent).join(' / '),
                        ar: Array.from(songArtistsEl.querySelectorAll('.artist-link')).map(link => ({
                            name: link.textContent
                        })),
                        al: {
                            picUrl: songCoverEl.querySelector('img')?.src || ''
                        }
                    };
                    
                    // 更新歌词面板歌曲信息
                    updateLyricPanelSongInfo(song.name, song.artists);
                    
                    // 获取歌词
                    await fetchLyricForPanel(songId);
                    
                    // 打开歌词面板
                    openLyricPanel();
                    
                    // 调用播放函数
                    if (typeof playSongInPlayer === 'function') {
                        await playSongInPlayer(song);
                        
                        // 【关键】在用户交互上下文中连接音频源
                        // 延迟一点时间确保音频元素已创建
                        setTimeout(async () => {
                            if (window.playerState && window.playerState.audioElement) {
                                console.log('>>> [音效] 播放按钮点击，正在连接音频源...');
                                await window.audioEngine.connectSource(window.playerState.audioElement);
                            }
                        }, 100);
                    } else {
                        alert('播放功能初始化失败');
                    }
                }
            });
            
            // 下载按钮点击事件
            document.getElementById('downloadBtn').addEventListener('click', openDownloadModal);
            
            // 分享按钮点击事件
            document.getElementById('shareBtn').addEventListener('click', openShareModal);
            
            // 收藏按钮点击事件
            document.getElementById('favoriteBtn').addEventListener('click', openFavoriteModal);
            
            // 云盘上传按钮点击事件
            document.getElementById('cloudUploadBtn').addEventListener('click', openCloudUploadModal);
            
            // 点击遮罩关闭弹窗
            document.querySelectorAll('.modal-overlay').forEach(modal => {
                modal.addEventListener('click', function(e) {
                    if (e.target === this) {
                        this.classList.remove('active');
                    }
                });
            });
            
            // 初始化歌词面板拖动调整大小
            initLyricResize();

            // 绑定添加到播放列表按钮事件（统一使用 currentSong 对象）
            const addToPlaylistBtn = document.getElementById('addToPlaylistBtn');
            if (addToPlaylistBtn) {
                addToPlaylistBtn.addEventListener('click', function() {
                    if (currentSong) {
                        // 构建符合播放列表格式的歌曲对象
                        const songForPlaylist = {
                            id: currentSong.id,
                            name: currentSong.name,
                            ar: currentSong.ar || currentSong.artists,
                            al: currentSong.al || currentSong.album,
                            dt: currentSong.dt || currentSong.duration,
                            coverUrl: currentSong.al?.picUrl || currentSong.coverUrl
                        };

                        // 调用 common.js 中的 addToPlaylist 函数
                        if (typeof addToPlaylist === 'function') {
                            const success = addToPlaylist(songForPlaylist);
                            if (success) {
                                showToast('已添加到播放列表', 'success');
                            } else {
                                showToast('歌曲已在播放列表中', 'info');
                            }
                        } else {
                            console.error('addToPlaylist 函数未找到，请确保 common.js 已加载');
                            showToast('添加失败，请刷新页面重试', 'error');
                        }
                    } else {
                        showToast('歌曲信息加载中，请稍后再试', 'warning');
                    }
                });
                console.log('[Song Detail] 添加到播放列表按钮事件已绑定');
            }
        });

        // 下载功能
        let selectedQuality = 'standard';
        
        function openDownloadModal() {
            const modal = document.getElementById('downloadModal');
            modal.classList.add('active');
            
            if (currentSong) {
                renderQualityOptions(currentSong);
            }
        }
        
        function closeDownloadModal() {
            const modal = document.getElementById('downloadModal');
            modal.classList.remove('active');
        }
        
        function renderQualityOptions(song) {
            const container = document.getElementById('qualityOptions');
            const duration = song.dt || 0;
            const durationMinutes = duration / 1000 / 60;
            
            const qualities = [
                {
                    id: 'lossless',
                    name: '无损',
                    size: (durationMinutes * 8).toFixed(1) + ' MB',
                    vip: true,
                    available: song.hr || song.sq
                },
                {
                    id: 'high',
                    name: '高品质',
                    size: (durationMinutes * 5).toFixed(1) + ' MB',
                    vip: true,
                    available: song.h || song.sq
                },
                {
                    id: 'standard',
                    name: '标准',
                    size: (durationMinutes * 3).toFixed(1) + ' MB',
                    vip: false,
                    available: true
                },
                {
                    id: 'low',
                    name: '低音质',
                    size: (durationMinutes * 1.5).toFixed(1) + ' MB',
                    vip: false,
                    available: song.l || true
                }
            ];
            
            container.innerHTML = qualities.filter(q => q.available).map(quality => {
                const vipBadge = quality.vip ? '<span class="quality-option-vip">VIP</span>' : '';
                const selectedClass = quality.id === selectedQuality ? 'selected' : '';
                
                return '<div class="quality-option ' + selectedClass + '" data-quality="' + quality.id + '" onclick="selectQuality(\'' + quality.id + '\')">' +
                       '<div class="quality-option-info">' +
                       '<span class="quality-option-name">' + quality.name + '</span>' +
                       vipBadge +
                       '<span class="quality-option-size">' + quality.size + '</span>' +
                       '</div>' +
                       '<div class="quality-option-check"></div>' +
                       '</div>';
            }).join('');
        }
        
        function selectQuality(qualityId) {
            selectedQuality = qualityId;
            document.querySelectorAll('.quality-option').forEach(option => {
                option.classList.remove('selected');
                if (option.getAttribute('data-quality') === qualityId) {
                    option.classList.add('selected');
                }
            });
        }
        
        async function confirmDownload() {
            const songId = getUrlParam('id');
            const qualityMap = {
                'lossless': '999000',
                'high': '320000',
                'standard': '128000',
                'low': '64000'
            };
            
            const level = selectedQuality || 'standard';

            try {
                // 【VIP修复】使用 /song/url/v1 接口并传递Cookie
                // 【关键修复】Cookie通过URL参数传递，因为浏览器禁止在fetch中设置Cookie请求头
                const cookie = localStorage.getItem('netease_cookie') || '';
                let url = contextPath + '/api/netease/song/url/v1?id=' + songId + '&level=' + level;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                console.log('[VIP] 下载请求URL:', url);
                console.log('[VIP] Cookie长度:', cookie.length);

                const response = await fetch(url);
                const data = await response.json();
                console.log('[VIP] 下载响应:', data);

                if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
                    const songUrl = data.data.data[0].url;
                    const freeTrialInfo = data.data.data[0].freeTrialInfo;

                    if (freeTrialInfo) {
                        console.warn('[VIP] 警告：当前为试听模式');
                    }

                    if (songUrl) {
                        const link = document.createElement('a');
                        link.href = songUrl;
                        link.download = (currentSong ? currentSong.name : 'song') + '.mp3';
                        link.click();
                        closeDownloadModal();
                    } else {
                        alert('下载失败：该歌曲可能需要VIP权限');
                    }
                } else {
                    alert('下载失败：' + (data.message || '未知错误'));
                }
            } catch (error) {
                console.error('[VIP] 下载失败:', error);
                alert('下载失败，请重试');
            }
        }
        
        // 分享功能
        function openShareModal() {
            const modal = document.getElementById('shareModal');
            modal.classList.add('active');
            
            const songId = getUrlParam('id');
            const shareUrl = window.location.origin + contextPath + '/song-detail?id=' + songId;
            document.getElementById('shareLinkInput').value = shareUrl;
        }
        
        function closeShareModal() {
            const modal = document.getElementById('shareModal');
            modal.classList.remove('active');
        }
        
        function copyShareLink() {
            const shareLinkInput = document.getElementById('shareLinkInput');
            shareLinkInput.select();
            document.execCommand('copy');
            alert('链接已复制到剪贴板');
        }
        
        function shareToWechat() {
            alert('请使用微信扫一扫功能扫描二维码分享');
        }
        
        function shareToWeibo() {
            const songId = getUrlParam('id');
            const songName = currentSong ? currentSong.name : '歌曲';
            const shareUrl = encodeURIComponent(window.location.href);
            const title = encodeURIComponent('分享歌曲：' + songName);
            window.open('http://service.weibo.com/share/share.php?url=' + shareUrl + '&title=' + title, '_blank');
        }
        
        function shareToQQ() {
            const songId = getUrlParam('id');
            const songName = currentSong ? currentSong.name : '歌曲';
            const shareUrl = encodeURIComponent(window.location.href);
            const title = encodeURIComponent('分享歌曲：' + songName);
            window.open('http://connect.qq.com/widget/shareqq/index.html?url=' + shareUrl + '&title=' + title, '_blank');
        }
        
        // 收藏功能
        
        function openFavoriteModal() {
            const modal = document.getElementById('favoriteModal');
            modal.classList.add('active');
            loadUserPlaylists();
        }
        
        function closeFavoriteModal() {
            const modal = document.getElementById('favoriteModal');
            modal.classList.remove('active');
            selectedPlaylistId = null;
        }
        
        async function loadUserPlaylists() {
            try {
                const cookie = localStorage.getItem('netease_cookie');
                console.log('Cookie存在:', !!cookie);
                console.log('Cookie长度:', cookie ? cookie.length : 0);
                
                // 先获取用户ID
                let userId = null;
                if (cookie) {
                    try {
                        const statusUrl = contextPath + '/api/netease/login/status?cookie=' + encodeURIComponent(cookie);
                        console.log('请求登录状态URL:', statusUrl);
                        
                        const statusResponse = await fetch(statusUrl);
                        console.log('登录状态响应状态:', statusResponse.status);
                        
                        const statusData = await statusResponse.json();
                        console.log('登录状态响应数据:', statusData);
                        console.log('登录状态响应数据结构:', JSON.stringify(statusData, null, 2));
                        
                        if (statusData.code === 200 && statusData.data && statusData.data.data) {
                            console.log('statusData.data:', statusData.data);
                            console.log('statusData.data.data:', statusData.data.data);
                            console.log('statusData.data.data.account:', statusData.data.data.account);
                            console.log('statusData.data.data.profile:', statusData.data.data.profile);
                            
                            userId = statusData.data.data.account ? statusData.data.data.account.id : 
                                     statusData.data.data.profile ? statusData.data.data.profile.userId : null;
                            console.log('获取到的用户ID:', userId);
                        }
                    } catch (error) {
                        console.error('获取用户ID失败:', error);
                    }
                }
                
                if (!userId) {
                    console.log('用户ID为空，显示请先登录');
                    document.getElementById('playlistList').innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">请先登录</div>';
                    return;
                }
                
                // 同时获取本地数据库歌单和网易云歌单
                const [localResponse, neteaseResponse] = await Promise.all([
                    fetch(contextPath + '/api/playlist/user-created?userId=' + userId),
                    fetch(contextPath + '/api/netease/user/playlist?uid=' + userId)
                ]);
                
                console.log('本地歌单响应状态:', localResponse.status);
                console.log('网易云歌单响应状态:', neteaseResponse.status);
                
                const localData = await localResponse.json();
                const neteaseData = await neteaseResponse.json();
                
                console.log('本地歌单响应数据:', localData);
                console.log('网易云歌单响应数据:', neteaseData);
                
                let allPlaylists = [];
                
                // 处理本地数据库歌单
                if (localData.code === 200 && localData.data && localData.data.playlists) {
                    const localPlaylists = localData.data.playlists.map(playlist => ({
                        id: playlist.playlistId || playlist.id,
                        name: playlist.name,
                        coverImgUrl: playlist.coverUrl || playlist.coverImgUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square',
                        trackCount: playlist.trackCount || 0,
                        source: 'local'
                    }));
                    allPlaylists = allPlaylists.concat(localPlaylists);
                    console.log('本地歌单数量:', localPlaylists.length);
                }
                
                // 处理网易云歌单
                if (neteaseData.code === 200) {
                    let neteasePlaylists = [];
                    
                    if (neteaseData.data && neteaseData.data.playlist && neteaseData.data.playlist.length > 0) {
                        neteasePlaylists = neteaseData.data.playlist;
                    } else if (neteaseData.playlist && neteaseData.playlist.length > 0) {
                        neteasePlaylists = neteaseData.playlist;
                    }
                    
                    // 过滤出用户自己创建的歌单（排除"我喜欢的音乐"等系统歌单）
                    const filteredNeteasePlaylists = neteasePlaylists.filter(playlist => {
                        // 排除"我喜欢的音乐"（通常是第一个歌单）
                        if (playlist.name === '我喜欢的音乐' || playlist.specialType === 5) {
                            return false;
                        }
                        // 只显示用户自己创建的歌单（userId与creatorId相同的）
                        if (playlist.userId && playlist.creator && playlist.userId === playlist.creator.userId) {
                            return true;
                        }
                        return false;
                    }).map(playlist => ({
                        id: playlist.id,
                        name: playlist.name,
                        coverImgUrl: playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square',
                        trackCount: playlist.trackCount || 0,
                        source: 'netease'
                    }));
                    
                    allPlaylists = allPlaylists.concat(filteredNeteasePlaylists);
                    console.log('网易云歌单数量:', filteredNeteasePlaylists.length);
                }
                
                // 去重（根据歌单ID）
                const uniquePlaylists = [];
                const seenIds = new Set();
                
                allPlaylists.forEach(playlist => {
                    if (!seenIds.has(playlist.id)) {
                        seenIds.add(playlist.id);
                        uniquePlaylists.push(playlist);
                    }
                });
                
                console.log('合并后的歌单数量:', uniquePlaylists.length);
                console.log('合并后的歌单列表:', uniquePlaylists);
                
                if (uniquePlaylists.length > 0) {
                    const container = document.getElementById('playlistList');
                    container.innerHTML = uniquePlaylists.map(playlist => {
                        const coverUrl = playlist.coverImgUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square';
                        const trackCount = playlist.trackCount || 0;
                        const sourceBadge = playlist.source === 'local' ? '<span style="font-size: 10px; background: #52c41a; color: white; padding: 2px 6px; border-radius: 4px; margin-left: 4px;">本地</span>' : '';
                        
                        return '<div class="playlist-option" data-id="' + playlist.id + '" data-source="' + playlist.source + '" onclick="selectPlaylist(\'' + playlist.id + '\', \'' + playlist.source + '\')">' +
                               '<div class="playlist-option-cover">' +
                               '<img src="' + coverUrl + '" alt="' + playlist.name + '">' +
                               '</div>' +
                               '<div class="playlist-option-info">' +
                               '<div class="playlist-option-name">' + playlist.name + sourceBadge + '</div>' +
                               '<div class="playlist-option-count">' + trackCount + ' 首</div>' +
                               '</div>' +
                               '<div class="playlist-option-check"></div>' +
                               '</div>';
                    }).join('');
                } else {
                    document.getElementById('playlistList').innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无创建的歌单</div>';
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                document.getElementById('playlistList').innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败</div>';
            }
        }
        
        function selectPlaylist(playlistId, source) {
            selectedPlaylistId = playlistId;
            selectedPlaylistSource = source;
            document.querySelectorAll('.playlist-option').forEach(option => {
                option.classList.remove('selected');
                if (option.getAttribute('data-id') === playlistId) {
                    option.classList.add('selected');
                }
            });
        }
        
        async function confirmFavorite() {
            if (!selectedPlaylistId) {
                alert('请选择一个歌单');
                return;
            }
            
            const songId = getUrlParam('id');
            
            try {
                if (selectedPlaylistSource === 'local') {
                    // 本地数据库歌单，调用本地API
                    const trackName = currentSong ? (currentSong.name || currentSong.title) : null;
                    const trackArtists = currentSong ? (currentSong.ar || currentSong.artists) : null;
                    const trackAlbum = currentSong ? (currentSong.al || currentSong.album) : null;
                    const trackCoverUrl = currentSong ? (currentSong.al?.picUrl || currentSong.coverUrl || currentSong.picUrl) : null;
                    const trackDuration = currentSong ? (currentSong.dt || currentSong.duration) : null;
                    
                    const requestBody = {
                        playlistId: selectedPlaylistId,
                        trackId: songId
                    };
                    
                    if (trackName) requestBody.trackName = trackName;
                    if (trackArtists) requestBody.trackArtists = trackArtists;
                    if (trackAlbum) requestBody.trackAlbum = trackAlbum;
                    if (trackCoverUrl) requestBody.trackCoverUrl = trackCoverUrl;
                    if (trackDuration) requestBody.trackDuration = trackDuration;
                    
                    const response = await fetch(contextPath + '/api/playlist/tracks/add', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify(requestBody)
                    });
                    
                    const data = await response.json();
                    
                    if (data.code === 200) {
                        alert('添加成功！');
                        closeFavoriteModal();
                    } else {
                        alert('添加失败：' + (data.message || '未知错误'));
                    }
                } else {
                    // 网易云歌单，调用网易云API
                    const op = 'add';
                    const timestamp = Date.now();
                    const cookie = localStorage.getItem('netease_cookie');
                    
                    let url = contextPath + '/api/netease/playlist/tracks?op=' + op + '&pid=' + selectedPlaylistId + '&tracks=' + songId + '&timestamp=' + timestamp;
                    if (cookie) {
                        url += '&cookie=' + encodeURIComponent(cookie);
                    }
                    
                    const response = await fetch(url, {
                        method: 'POST'
                    });
                    const data = await response.json();
                    
                    if (data.code === 200) {
                        alert('添加成功！');
                        closeFavoriteModal();
                    } else {
                        alert('添加失败：' + (data.message || '未知错误'));
                    }
                }
            } catch (error) {
                console.error('添加到歌单失败:', error);
                alert('添加失败，请重试');
            }
        }
        
        // 云盘上传功能
        function openCloudUploadModal() {
            const modal = document.getElementById('cloudUploadModal');
            modal.classList.add('active');
            
            // 如果有当前歌曲信息，自动填充
            if (currentSong) {
                document.getElementById('cloudUploadName').value = currentSong.name || '';
                document.getElementById('cloudUploadArtist').value = currentSong.ar ? currentSong.ar.map(a => a.name).join(' / ') : '';
                document.getElementById('cloudUploadAlbum').value = currentSong.al ? currentSong.al.name : '';
            }
        }
        
        function closeCloudUploadModal() {
            const modal = document.getElementById('cloudUploadModal');
            modal.classList.remove('active');
            
            // 清空表单
            document.getElementById('cloudUploadInput').value = '';
            document.getElementById('cloudUploadName').value = '';
            document.getElementById('cloudUploadArtist').value = '';
            document.getElementById('cloudUploadAlbum').value = '';
        }
        
        async function confirmCloudUpload() {
            const fileInput = document.getElementById('cloudUploadInput');
            const songName = document.getElementById('cloudUploadName').value.trim();
            const artist = document.getElementById('cloudUploadArtist').value.trim();
            const album = document.getElementById('cloudUploadAlbum').value.trim();
            
            if (!fileInput.files || fileInput.files.length === 0) {
                alert('请选择要上传的文件');
                return;
            }
            
            if (!songName) {
                alert('请输入歌曲名称');
                return;
            }
            
            const file = fileInput.files[0];
            const formData = new FormData();
            formData.append('songFile', file);
            formData.append('songName', songName);
            formData.append('artist', artist);
            formData.append('album', album);
            
            try {
                const cookie = localStorage.getItem('netease_cookie');
                let url = contextPath + '/api/netcloud/upload';
                if (cookie) {
                    formData.append('cookie', cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST',
                    body: formData
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    alert('上传成功！');
                    closeCloudUploadModal();
                } else {
                    alert('上传失败：' + (data.message || '未知错误'));
                }
            } catch (error) {
                console.error('上传失败:', error);
                alert('上传失败，请重试');
            }
        }
        
        // ========== 歌词面板功能 ==========
        
        // 歌词状态
        const lyricPanelState = {
            isOpen: false,
            currentLyric: null,
            currentLines: [],
            currentIndex: -1,
            currentSongId: null,
            currentProgress: 0,
            animationId: null
        };
        
        // 启动歌词动画循环（使用 requestAnimationFrame 实现60fps平滑更新）
        function startLyricAnimation() {
            if (lyricPanelState.animationId) return;
            
            function animate() {
                if (!lyricPanelState.isOpen) {
                    lyricPanelState.animationId = null;
                    return;
                }
                
                // 获取当前播放时间
                if (typeof playerState !== 'undefined' && playerState.audioElement) {
                    const currentTime = playerState.audioElement.currentTime;
                    updateLyricProgressSmooth(currentTime);
                }
                
                lyricPanelState.animationId = requestAnimationFrame(animate);
            }
            
            animate();
        }
        
        // 停止歌词动画
        function stopLyricAnimation() {
            if (lyricPanelState.animationId) {
                cancelAnimationFrame(lyricPanelState.animationId);
                lyricPanelState.animationId = null;
            }
        }
        
        // 平滑更新歌词进度（高频调用，60fps）
        function updateLyricProgressSmooth(currentTime) {
            if (!lyricPanelState.currentLines || lyricPanelState.currentLines.length === 0) return;
            
            const currentTimeMs = currentTime * 1000;
            
            // 检查是否需要切换歌词行
            let newIndex = -1;
            for (let i = 0; i < lyricPanelState.currentLines.length; i++) {
                if (lyricPanelState.currentLines[i].time <= currentTimeMs) {
                    newIndex = i;
                } else {
                    break;
                }
            }
            
            // 歌词行切换时重新渲染
            if (newIndex !== lyricPanelState.currentIndex) {
                lyricPanelState.currentIndex = newIndex;
                renderLyricForPanel();
                scrollToActiveLyricInPanel();
            }
            
            // 更新当前行的进度高亮
            const index = lyricPanelState.currentIndex;
            if (index >= 0 && index < lyricPanelState.currentLines.length) {
                const currentLine = lyricPanelState.currentLines[index];
                const nextLine = lyricPanelState.currentLines[index + 1];
                
                const lineStartTime = currentLine.time;
                const lineEndTime = nextLine ? nextLine.time : (currentTimeMs + 5000);
                const lineDuration = lineEndTime - lineStartTime;
                
                const progress = Math.min(100, Math.max(0, ((currentTimeMs - lineStartTime) / lineDuration) * 100));
                
                // 直接更新CSS变量，不重新渲染DOM
                const activeText = document.querySelector('.lyric-panel-line.active .lyric-text');
                if (activeText) {
                    activeText.style.setProperty('--progress', progress + '%');
                }
            }
        }
        
        // 切换歌词面板显示/隐藏
        function toggleLyricPanel() {
            const panel = document.getElementById('lyricPanel');
            const toggleBtn = document.getElementById('lyricToggleBtn');
            const container = document.querySelector('.song-detail-container');
            lyricPanelState.isOpen = !lyricPanelState.isOpen;
            
            if (lyricPanelState.isOpen) {
                panel.classList.add('active');
                if (toggleBtn) toggleBtn.classList.add('hidden');
                if (container) container.classList.add('lyric-open');
                startLyricAnimation();
            } else {
                panel.classList.remove('active');
                if (toggleBtn) toggleBtn.classList.remove('hidden');
                if (container) {
                    container.classList.remove('lyric-open');
                    container.style.paddingRight = '';
                }
                panel.style.width = '';
                stopLyricAnimation();
            }
        }
        
        // 打开歌词面板
        function openLyricPanel() {
            const panel = document.getElementById('lyricPanel');
            const toggleBtn = document.getElementById('lyricToggleBtn');
            const container = document.querySelector('.song-detail-container');
            lyricPanelState.isOpen = true;
            panel.classList.add('active');
            if (toggleBtn) toggleBtn.classList.add('hidden');
            if (container) container.classList.add('lyric-open');
            startLyricAnimation();
        }
        
        // 关闭歌词面板
        function closeLyricPanel() {
            const panel = document.getElementById('lyricPanel');
            const toggleBtn = document.getElementById('lyricToggleBtn');
            const container = document.querySelector('.song-detail-container');
            lyricPanelState.isOpen = false;
            panel.classList.remove('active');
            if (toggleBtn) toggleBtn.classList.remove('hidden');
            if (container) {
                container.classList.remove('lyric-open');
                container.style.paddingRight = '';
            }
            panel.style.width = '';
            stopLyricAnimation();
        }
        
        // 拖动调整歌词面板大小
        function initLyricResize() {
            const handle = document.getElementById('lyricResizeHandle');
            const panel = document.getElementById('lyricPanel');
            const container = document.querySelector('.song-detail-container');
            
            if (!handle || !panel) return;
            
            let isResizing = false;
            let startX = 0;
            let startWidth = 0;
            
            handle.addEventListener('mousedown', function(e) {
                isResizing = true;
                startX = e.clientX;
                startWidth = panel.offsetWidth;
                handle.classList.add('dragging');
                document.body.style.cursor = 'ew-resize';
                document.body.style.userSelect = 'none';
                e.preventDefault();
            });
            
            document.addEventListener('mousemove', function(e) {
                if (!isResizing) return;
                
                const deltaX = startX - e.clientX;
                const newWidth = Math.max(300, Math.min(800, startWidth + deltaX));
                panel.style.width = newWidth + 'px';
                
                // 同步调整容器的 padding
                if (container) {
                    container.style.paddingRight = (newWidth + 20) + 'px';
                }
            });
            
            document.addEventListener('mouseup', function() {
                if (isResizing) {
                    isResizing = false;
                    handle.classList.remove('dragging');
                    document.body.style.cursor = '';
                    document.body.style.userSelect = '';
                }
            });
            
            // 触摸设备支持
            handle.addEventListener('touchstart', function(e) {
                isResizing = true;
                startX = e.touches[0].clientX;
                startWidth = panel.offsetWidth;
                handle.classList.add('dragging');
                e.preventDefault();
            });
            
            document.addEventListener('touchmove', function(e) {
                if (!isResizing) return;
                
                const deltaX = startX - e.touches[0].clientX;
                const newWidth = Math.max(300, Math.min(800, startWidth + deltaX));
                panel.style.width = newWidth + 'px';
                
                // 同步调整容器的 padding
                if (container) {
                    container.style.paddingRight = (newWidth + 20) + 'px';
                }
            });
            
            document.addEventListener('touchend', function() {
                if (isResizing) {
                    isResizing = false;
                    handle.classList.remove('dragging');
                }
            });
        }
        
        // 获取歌词
        async function fetchLyricForPanel(songId) {
            try {
                console.log('请求歌词:', songId);
                const response = await fetch(contextPath + '/api/netease/lyric?id=' + songId);
                const data = await response.json();
                console.log('歌词响应:', data);
                
                if (data.code === 200 && data.data) {
                    const lyric = data.data.lrc && data.data.lrc.lyric ? data.data.lrc.lyric : '';
                    
                    // 解析歌词
                    const parsedLyric = parseLyricForPanel(lyric);
                    lyricPanelState.currentLyric = parsedLyric;
                    lyricPanelState.currentLines = parsedLyric;
                    lyricPanelState.currentIndex = -1;
                    lyricPanelState.currentSongId = songId;
                    
                    // 渲染歌词
                    renderLyricForPanel();
                    console.log('歌词获取成功，共', parsedLyric.length, '行');
                    return parsedLyric;
                }
            } catch (error) {
                console.error('获取歌词失败:', error);
            }
            
            // 清空歌词
            lyricPanelState.currentLyric = null;
            lyricPanelState.currentLines = [];
            lyricPanelState.currentIndex = -1;
            renderLyricForPanel();
            return [];
        }
        
        // 解析歌词
        function parseLyricForPanel(lyricText) {
            const lines = [];
            const lyricRegex = /\[(\d{2}):(\d{2})\.(\d{2,3})\](.+)/g;
            let match;
            
            while ((match = lyricRegex.exec(lyricText)) !== null) {
                const minutes = parseInt(match[1]);
                const seconds = parseInt(match[2]);
                const milliseconds = match[3].length === 2 ? parseInt(match[3]) * 10 : parseInt(match[3]);
                const time = minutes * 60 * 1000 + seconds * 1000 + milliseconds;
                const text = match[4].trim();
                
                if (text) {
                    lines.push({ time, text });
                }
            }
            
            // 按时间排序
            lines.sort((a, b) => a.time - b.time);
            return lines;
        }
        
        // 渲染歌词
        function renderLyricForPanel() {
            const lyricBody = document.getElementById('lyricPanelBody');
            if (!lyricBody) return;
            
            if (!lyricPanelState.currentLines || lyricPanelState.currentLines.length === 0) {
                lyricBody.innerHTML = '<div class="lyric-panel-empty"><div>暂无歌词</div></div>';
                return;
            }
            
            const lyricElements = lyricPanelState.currentLines.map(function(line, index) {
                const isActive = index === lyricPanelState.currentIndex;
                const text = line.text || '';
                const progress = isActive ? (lyricPanelState.currentProgress || 0) : 0;
                
                return '<div class="lyric-panel-line ' + (isActive ? 'active' : '') + '" data-index="' + index + '" data-time="' + line.time + '">' +
                    '<span class="lyric-text" style="--progress: ' + progress + '%">' + text + '</span>' +
                    '</div>';
            });
            
            lyricBody.innerHTML = lyricElements.join('');
            
            // 为每行歌词添加点击事件
            const lyricLines = lyricBody.querySelectorAll('.lyric-panel-line');
            lyricLines.forEach(function(line) {
                line.addEventListener('click', function(e) {
                    const index = parseInt(this.getAttribute('data-index'));
                    const time = parseInt(this.getAttribute('data-time'));
                    seekToLyricInPanel(index, time);
                });
            });
        }
        
        // 更新歌词同步（只处理歌词行切换，进度更新由 requestAnimationFrame 处理）
        function updateLyricSyncForPanel(currentTime) {
            if (!lyricPanelState.currentLines || lyricPanelState.currentLines.length === 0) return;
            
            const currentTimeMs = currentTime * 1000;
            let newIndex = -1;
            
            // 找到当前时间对应的歌词行
            for (let i = 0; i < lyricPanelState.currentLines.length; i++) {
                if (lyricPanelState.currentLines[i].time <= currentTimeMs) {
                    newIndex = i;
                } else {
                    break;
                }
            }
            
            // 只有歌词行变化时才重新渲染
            if (newIndex !== lyricPanelState.currentIndex) {
                lyricPanelState.currentIndex = newIndex;
                renderLyricForPanel();
                scrollToActiveLyricInPanel();
            }
        }
        
        // 平滑滚动到当前歌词行
        function scrollToActiveLyricInPanel() {
            const lyricBody = document.getElementById('lyricPanelBody');
            if (!lyricBody) return;
            
            const activeLine = lyricBody.querySelector('.lyric-panel-line.active');
            if (activeLine) {
                const lyricBodyHeight = lyricBody.clientHeight;
                const activeLineTop = activeLine.offsetTop;
                const activeLineHeight = activeLine.clientHeight;
                
                const targetScroll = activeLineTop - lyricBodyHeight / 2 + activeLineHeight / 2;
                
                // 平滑滚动
                lyricBody.scrollTo({
                    top: targetScroll,
                    behavior: 'smooth'
                });
            }
        }
        
        // 点击歌词跳转到对应时间位置
        function seekToLyricInPanel(index, time) {
            // 调用全局播放器跳转
            if (typeof playerState !== 'undefined' && playerState.audioElement) {
                const targetTime = time / 1000;
                playerState.audioElement.currentTime = targetTime;
                playerState.currentTime = targetTime;
                
                // 更新歌词状态
                lyricPanelState.currentIndex = index;
                
                // 更新UI显示
                if (typeof updateProgress === 'function') {
                    updateProgress();
                }
                renderLyricForPanel();
            }
            
            console.log('跳转到歌词行:', index, '时间:', time / 1000 + 's');
        }
        
        // 更新歌词面板进度条和时间显示
        function updateLyricPanelProgress(currentTime, duration) {
            // 更新进度条
            const progressFill = document.getElementById('lyricProgressFill');
            if (progressFill && duration > 0) {
                const progress = (currentTime / duration) * 100;
                progressFill.style.width = progress + '%';
            }
            
            // 更新时间显示
            const currentTimeEl = document.getElementById('lyricCurrentTime');
            const totalTimeEl = document.getElementById('lyricTotalTime');
            
            if (currentTimeEl) {
                currentTimeEl.textContent = formatLyricTime(currentTime);
            }
            if (totalTimeEl) {
                totalTimeEl.textContent = formatLyricTime(duration);
            }
        }
        
        // 格式化歌词时间
        function formatLyricTime(seconds) {
            const mins = Math.floor(seconds / 60);
            const secs = Math.floor(seconds % 60);
            return mins + ':' + (secs < 10 ? '0' + secs : secs);
        }
        
        // 点击进度条跳转
        function seekLyricProgress(event) {
            const progressBar = document.getElementById('lyricProgressBar');
            if (!progressBar) return;
            
            const rect = progressBar.getBoundingClientRect();
            const pos = (event.clientX - rect.left) / rect.width;
            
            if (typeof playerState !== 'undefined' && playerState.audioElement && playerState.duration > 0) {
                const targetTime = pos * playerState.duration;
                playerState.audioElement.currentTime = targetTime;
                playerState.currentTime = targetTime;
            }
        }
        
        // 更新歌词面板歌曲信息
        function updateLyricPanelSongInfo(songName, artistName) {
            const nameEl = document.getElementById('lyricSongName');
            const artistEl = document.getElementById('lyricArtistName');
            
            if (nameEl) {
                nameEl.textContent = songName || '未知歌曲';
            }
            if (artistEl) {
                artistEl.textContent = artistName || '未知歌手';
            }
        }
        
        // 歌词面板控制按钮
        function lyricTogglePlay() {
            console.log('>>> [歌词面板] lyricTogglePlay 被调用');
            console.log('>>> [歌词面板] window.togglePlay:', typeof window.togglePlay);
            console.log('>>> [歌词面板] playerState:', window.playerState);
            console.log('>>> [歌词面板] isPlaying:', window.playerState ? window.playerState.isPlaying : 'N/A');
            
            if (typeof window.togglePlay === 'function') {
                window.togglePlay();
            } else if (typeof togglePlay === 'function') {
                togglePlay();
            } else {
                console.error('>>> [歌词面板] togglePlay 函数未找到');
            }
        }
        
        function lyricPrevSong() {
            if (typeof playPrevious === 'function') {
                playPrevious();
            }
        }
        
        function lyricNextSong() {
            if (typeof playNext === 'function') {
                playNext();
            }
        }
        
        // 更新歌词面板播放按钮状态
        function updateLyricPlayButton(isPlaying) {
            const playBtn = document.getElementById('lyricPlayBtn');
            if (playBtn) {
                playBtn.textContent = isPlaying ? '⏸' : '▶';
            }
        }
        
        // 显示播放提示
        function showPlayToast(message) {
            const toast = document.createElement('div');
            toast.style.cssText = `
                position: fixed;
                top: 100px;
                right: 20px;
                background: rgba(0, 0, 0, 0.8);
                color: white;
                padding: 12px 20px;
                border-radius: 4px;
                z-index: 1001;
                font-size: 14px;
                max-width: 300px;
                word-wrap: break-word;
            `;
            toast.textContent = message;
            document.body.appendChild(toast);
            
            setTimeout(() => {
                if (toast.parentNode) {
                    document.body.removeChild(toast);
                }
            }, 3000);
        }
        
        // ==================== 乐谱功能 ====================
        
        // 加载乐谱列表
        async function loadSheetMusic(songId) {
            const section = document.getElementById('sheetMusicSection');
            const listContainer = document.getElementById('sheetList');
            
            if (!section || !listContainer) {
                console.error('乐谱区域元素未找到');
                return;
            }
            
            // 始终显示乐谱区域
            section.style.display = 'block';
            listContainer.innerHTML = '<div class="sheet-loading">加载乐谱中...</div>';
            
            try {
                console.log('加载乐谱列表, 歌曲ID:', songId);
                const apiUrl = contextPath + '/api/netease/sheet/list?id=' + songId;
                console.log('API URL:', apiUrl);
                
                const response = await fetch(apiUrl);
                const data = await response.json();
                console.log('乐谱列表完整响应:', data);
                console.log('data.code:', data.code);
                console.log('data.data:', data.data);
                console.log('data.data 类型:', typeof data.data);
                
                if (data.code === 200 && data.data) {
                    let sheets = [];
                    
                    // 处理不同返回格式
                    if (Array.isArray(data.data)) {
                        console.log('data.data 是数组, 长度:', data.data.length);
                        sheets = data.data;
                    } else if (data.data.sheets && Array.isArray(data.data.sheets)) {
                        console.log('从 data.data.sheets 获取, 长度:', data.data.sheets.length);
                        sheets = data.data.sheets;
                    } else if (data.data.data && Array.isArray(data.data.data)) {
                        console.log('从 data.data.data 获取, 长度:', data.data.data.length);
                        sheets = data.data.data;
                    } else if (data.data.sheetList && Array.isArray(data.data.sheetList)) {
                        console.log('从 data.data.sheetList 获取, 长度:', data.data.sheetList.length);
                        sheets = data.data.sheetList;
                    } else if (data.data.data && data.data.data.musicSheetSimpleInfoVOS && Array.isArray(data.data.data.musicSheetSimpleInfoVOS)) {
                        // 网易云乐谱接口格式
                        console.log('从 data.data.data.musicSheetSimpleInfoVOS 获取, 长度:', data.data.data.musicSheetSimpleInfoVOS.length);
                        sheets = data.data.data.musicSheetSimpleInfoVOS;
                    } else {
                        console.log('尝试直接遍历 data.data 的键:');
                        console.log('data.data 的键:', Object.keys(data.data));
                        // 可能是对象格式，尝试提取值
                        const values = Object.values(data.data);
                        if (values.length > 0 && Array.isArray(values[0])) {
                            sheets = values[0];
                        }
                    }
                    
                    console.log('解析到的乐谱数量:', sheets.length);
                    
                    if (sheets.length > 0) {
                        console.log('第一条乐谱数据:', sheets[0]);
                        renderSheetList(sheets);
                    } else {
                        console.log('乐谱数组为空');
                        showNoSheetMusic();
                    }
                } else {
                    console.log('API 返回错误或无数据:', data);
                    showNoSheetMusic();
                }
            } catch (error) {
                console.error('加载乐谱列表失败:', error);
                showNoSheetMusic();
            }
        }
        
        // 显示暂无乐谱
        function showNoSheetMusic() {
            const listContainer = document.getElementById('sheetList');
            listContainer.innerHTML = '<div class="sheet-empty"><div class="sheet-empty-icon">🎼</div><p>暂无乐谱</p><p style="font-size: 13px; margin-top: 8px;">这首歌暂时没有可用的乐谱</p></div>';
        }
        
        // 渲染乐谱列表
        function renderSheetList(sheets) {
            const container = document.getElementById('sheetList');
            
            console.log('开始渲染乐谱列表, 数量:', sheets.length);
            
            container.innerHTML = sheets.map((sheet, index) => {
                console.log('渲染第' + (index + 1) + '条乐谱:', sheet);
                
                // 处理可能的字段名差异（网易云乐谱接口字段名）
                const sheetId = sheet.id || sheet.musicSheetId || sheet.sheetId || 0;
                const sheetName = sheet.musicSheetName || sheet.name || sheet.sheetName || sheet.title || '未知乐谱';
                
                // 处理类型 - 可能是数组或字符串
                let sheetType = 'other';
                if (sheet.type && Array.isArray(sheet.type) && sheet.type.length > 0) {
                    sheetType = sheet.type[0].typeName || sheet.type[0].name || sheet.type[0];
                } else if (sheet.type && typeof sheet.type === 'string') {
                    sheetType = sheet.type;
                } else if (sheet.musicSheetType) {
                    sheetType = sheet.musicSheetType;
                }
                
                // 难度 - 可能是字符串（如"中"）或数字
                let sheetDifficulty = sheet.difficulty || sheet.level || sheet.grade || '未知';
                
                // 页数
                const sheetPages = sheet.totalPageSize || sheet.pageSize || sheet.pages || 0;
                
                // 版本/演奏方式
                const sheetVersion = sheet.playVersion || sheet.version || '';
                
                const typeIcon = getSheetTypeIcon(sheetType);
                const difficulty = getSheetDifficultyText(sheetDifficulty);
                
                // 转义单引号防止JS错误
                const escapedName = sheetName.replace(/'/g, "\\'");
                
                return '<div class="sheet-item" onclick="loadSheetPreview(' + sheetId + ', \'' + escapedName + '\')">' +
                    '<div class="sheet-item-header">' +
                    '<div class="sheet-type-icon ' + typeIcon.class + '">' + typeIcon.emoji + '</div>' +
                    '<div class="sheet-item-title">' +
                    '<h4>' + sheetName + '</h4>' +
                    '<span>' + (sheetVersion || typeIcon.name) + '</span>' +
                    '</div>' +
                    '</div>' +
                    '<div class="sheet-item-meta">' +
                    '<span>📊 难度: ' + difficulty + '</span>' +
                    '<span>📄 ' + sheetPages + '页</span>' +
                    '</div>' +
                    '</div>';
            }).join('');
            
            console.log('乐谱列表渲染完成');
        }
        
        // 获取乐谱类型图标
        function getSheetTypeIcon(type) {
            // 处理数字类型或字符串类型
            const typeStr = String(type).toLowerCase();
            const typeMap = {
                'piano': { class: 'piano', emoji: '🎹', name: '钢琴谱' },
                '1': { class: 'piano', emoji: '🎹', name: '钢琴谱' },
                '钢琴': { class: 'piano', emoji: '🎹', name: '钢琴谱' },
                'guitar': { class: 'guitar', emoji: '🎸', name: '吉他谱' },
                '2': { class: 'guitar', emoji: '🎸', name: '吉他谱' },
                '吉他': { class: 'guitar', emoji: '🎸', name: '吉他谱' },
                'jianpu': { class: 'jianpu', emoji: '🎼', name: '简谱' },
                '3': { class: 'jianpu', emoji: '🎼', name: '简谱' },
                '简谱': { class: 'jianpu', emoji: '🎼', name: '简谱' },
                'drum': { class: 'other', emoji: '🥁', name: '鼓谱' },
                '4': { class: 'other', emoji: '🥁', name: '鼓谱' },
                '鼓': { class: 'other', emoji: '🥁', name: '鼓谱' },
                'violin': { class: 'other', emoji: '🎻', name: '小提琴谱' },
                '5': { class: 'other', emoji: '🎻', name: '小提琴谱' },
                '小提琴': { class: 'other', emoji: '🎻', name: '小提琴谱' },
                'ukulele': { class: 'guitar', emoji: '🎸', name: '尤克里里谱' },
                '6': { class: 'guitar', emoji: '🎸', name: '尤克里里谱' },
                '尤克里里': { class: 'guitar', emoji: '🎸', name: '尤克里里谱' }
            };
            return typeMap[typeStr] || { class: 'other', emoji: '🎵', name: '乐谱' };
        }
        
        // 获取难度文本
        function getSheetDifficultyText(difficulty) {
            // 如果已经是中文，直接返回
            if (typeof difficulty === 'string' && ['入门', '简单', '中', '中等', '困难', '专家'].includes(difficulty)) {
                return difficulty === '中' ? '中等' : difficulty;
            }
            
            // 数字映射
            const difficultyMap = {
                1: '入门',
                2: '简单',
                3: '中等',
                4: '困难',
                5: '专家'
            };
            
            const result = difficultyMap[difficulty];
            return result || (difficulty || '未知');
        }
        
        // 加载乐谱预览
        async function loadSheetPreview(sheetId, sheetName) {
            const listContainer = document.getElementById('sheetList');
            const previewContainer = document.getElementById('sheetPreview');
            const imagesContainer = document.getElementById('sheetImages');
            const titleEl = document.getElementById('sheetPreviewTitle');
            
            // 显示预览区域
            listContainer.style.display = 'none';
            previewContainer.style.display = 'block';
            titleEl.textContent = sheetName || '乐谱预览';
            
            // 显示加载状态
            imagesContainer.innerHTML = '<div class="sheet-loading">加载乐谱中...</div>';
            
            try {
                console.log('加载乐谱预览:', sheetId);
                const response = await fetch(contextPath + '/api/netease/sheet/preview?id=' + sheetId);
                const data = await response.json();
                console.log('乐谱预览响应:', data);
                
                if (data.code === 200 && data.data) {
                    let imageUrls = [];
                    
                    // 处理不同返回格式
                    if (data.data.pics && Array.isArray(data.data.pics)) {
                        imageUrls = data.data.pics;
                    } else if (data.data.images && Array.isArray(data.data.images)) {
                        imageUrls = data.data.images;
                    } else if (data.data.data && data.data.data.picUrlList && Array.isArray(data.data.data.picUrlList)) {
                        // 网易云乐谱预览接口格式 - picUrlList
                        imageUrls = data.data.data.picUrlList;
                    } else if (data.data.picUrlList && Array.isArray(data.data.picUrlList)) {
                        imageUrls = data.data.picUrlList;
                    } else if (data.data.data && Array.isArray(data.data.data)) {
                        // 网易云乐谱预览接口格式 - data数组，每个元素有url字段
                        console.log('从 data.data.data 数组提取url, 长度:', data.data.data.length);
                        imageUrls = data.data.data.map(item => item.url).filter(url => url);
                    } else if (Array.isArray(data.data)) {
                        // 直接是数组，每个元素有url字段
                        console.log('从 data.data 数组提取url, 长度:', data.data.length);
                        imageUrls = data.data.map(item => item.url).filter(url => url);
                    }
                    
                    console.log('提取到的图片URL数量:', imageUrls.length);
                    console.log('第一张图片URL:', imageUrls[0]);
                    
                    if (imageUrls.length > 0) {
                        imagesContainer.innerHTML = imageUrls.map((imgUrl, index) => 
                            '<img src="' + imgUrl + '" alt="乐谱第' + (index + 1) + '页" class="sheet-image" onerror="this.style.display=\'none\'">'
                        ).join('');
                    } else {
                        imagesContainer.innerHTML = '<div class="sheet-empty"><div class="sheet-empty-icon">📄</div><p>暂无乐谱图片</p></div>';
                    }
                } else {
                    imagesContainer.innerHTML = '<div class="sheet-empty"><div class="sheet-empty-icon">🔒</div><p>该乐谱需要登录或权限不足</p></div>';
                }
            } catch (error) {
                console.error('加载乐谱预览失败:', error);
                imagesContainer.innerHTML = '<div class="sheet-empty"><div class="sheet-empty-icon">❌</div><p>加载失败，请稍后重试</p></div>';
            }
        }
        
        // 返回乐谱列表
        function showSheetList() {
            const listContainer = document.getElementById('sheetList');
            const previewContainer = document.getElementById('sheetPreview');
            
            listContainer.style.display = 'grid';
            previewContainer.style.display = 'none';
        }
        
        // ==================== 歌曲详细信息面板 ====================
        
        // 切换详细信息面板
        function toggleDetailPanel() {
            const panel = document.getElementById('detailPanel');
            panel.classList.toggle('active');
            
            if (panel.classList.contains('active')) {
                loadDetailPanelContent();
            }
        }
        
        // 加载详细信息面板内容
        function loadDetailPanelContent() {
            const body = document.getElementById('detailPanelBody');
            
            if (!currentSong) {
                body.innerHTML = '<div style="text-align: center; padding: 40px; color: rgba(255,255,255,0.6);">加载中...</div>';
                return;
            }
            
            // 先显示加载状态
            body.innerHTML = '<div style="text-align: center; padding: 40px; color: rgba(255,255,255,0.6);">加载中...</div>';
            
            // 调用歌曲百科接口获取详细信息
            fetch(contextPath + '/api/netease/song/wiki/summary?id=' + currentSong.id)
                .then(r => r.json())
                .then(res => {
                    console.log('歌曲百科接口返回:', res);
                    renderDetailPanel(body, res.data);
                })
                .catch(err => {
                    console.error('加载歌曲百科失败:', err);
                    // 使用默认数据渲染
                    renderDetailPanel(body, null);
                });
        }
        
        // 渲染详细信息面板
        function renderDetailPanel(body, wikiData) {
            // 从百科数据中提取信息
            let genre = '古典-浪漫主义时期';
            let language = '纯音乐';
            let bpm = '200';
            let composer = 'Frédéric François Chopin';
            let albumName = currentSong.al && currentSong.al.name ? currentSong.al.name : '';
            let publishTime = '';
            let mvInfo = '';
            let awardTitle = '第1届企鹅唱片指南';
            let awardLevel = '三星带花';
            let sheetCount = 0;
            let hasSheet = false;
            let musicComment = ''; // 乐评
            let sheetList = []; // 乐谱列表（包含类型和封面）
            
            // 尝试不同的数据结构获取 blocks
            let blocks = null;
            if (wikiData && wikiData.blocks) {
                blocks = wikiData.blocks;
            } else if (wikiData && wikiData.data && wikiData.data.blocks) {
                blocks = wikiData.data.blocks;
            }
            
            if (blocks) {
                // 查找基本信息 block (showType: 'SONG_PLAY_ABOUT_TAB_SONG_BASIC')
                const basicBlock = blocks.find(b => b.showType === 'SONG_PLAY_ABOUT_TAB_SONG_BASIC');
                console.log('basicBlock:', basicBlock);
                
                if (basicBlock) {
                    // 尝试从 uiElement.mainTitle 获取标题
                    if (basicBlock.uiElement && basicBlock.uiElement.mainTitle) {
                        console.log('basicBlock.uiElement.mainTitle:', basicBlock.uiElement.mainTitle);
                    }
                    
                    // 遍历 creatives
                    if (basicBlock.creatives && basicBlock.creatives.length > 0) {
                        basicBlock.creatives.forEach((creative, idx) => {
                            // 获取 creative 的标题（如"曲风"、"语种"）
                            const title = creative.uiElement && creative.uiElement.mainTitle 
                                ? creative.uiElement.mainTitle.title 
                                : '';
                            
                            // 获取 subTitle（值可能在 subTitle 里）
                            const subTitleValue = creative.uiElement && creative.uiElement.subTitle 
                                ? creative.uiElement.subTitle.title 
                                : '';
                            
                            // 获取 textLinks（BPM 的值可能在这里）
                            let textLinksValue = '';
                            if (creative.uiElement && creative.uiElement.textLinks && creative.uiElement.textLinks.length > 0) {
                                textLinksValue = creative.uiElement.textLinks[0].text || '';
                            }
                            
                            // 从 resources 获取值
                            let resourceValue = '';
                            let resourceLabel = '';
                            if (creative.resources && creative.resources.length > 0) {
                                // 遍历所有 resources 找值
                                creative.resources.forEach((res, ridx) => {
                                    if (res.uiElement) {
                                        const resLabel = res.uiElement.mainTitle ? res.uiElement.mainTitle.title : '';
                                        const resValue = res.uiElement.subTitle ? res.uiElement.subTitle.title : '';
                                        
                                        if (ridx === 0) {
                                            resourceLabel = resLabel;
                                        }
                                        if (resValue) {
                                            resourceValue = resValue;
                                        }
                                    }
                                });
                            }
                            
                            // 优先使用 subTitleValue，其次是 textLinksValue，最后是 resourceValue
                             const finalValue = subTitleValue || textLinksValue || resourceValue || resourceLabel;
                            
                            console.log('creative[' + idx + '] title:', title, 'subTitle:', subTitleValue, 'resLabel:', resourceLabel, 'resValue:', resourceValue, 'final:', finalValue);
                            
                            // 曲风
                            if (title === '曲风') {
                                if (finalValue) genre = finalValue;
                            }
                            // 语种
                            else if (title === '语种') {
                                if (finalValue) language = finalValue;
                            }
                            // BPM
                            else if (title === 'BPM') {
                                if (finalValue) bpm = finalValue;
                            }
                            // 制作/作曲
                            else if (title === '作曲' || title === '制作') {
                                if (finalValue) composer = finalValue;
                            }
                            // 获奖成就
                            else if (title === '获奖成就') {
                                if (finalValue) {
                                    awardTitle = finalValue;
                                }
                            }
                            // 影视节目
                            else if (title === '影视节目') {
                                if (finalValue) {
                                    mvInfo = finalValue;
                                }
                            }
                            // 乐谱
                            else if (title === '乐谱') {
                                // 从 buttons[0].text 获取乐谱数量（如"7个"）
                                let sheetStatus = '';
                                if (creative.uiElement && creative.uiElement.buttons && creative.uiElement.buttons.length > 0) {
                                    sheetStatus = creative.uiElement.buttons[0].text || '';
                                }
                                // 或者从 resources 判断
                                const resourceCount = creative.resources ? creative.resources.length : 0;
                                
                                if ((sheetStatus && sheetStatus !== '暂无乐谱') || resourceCount > 0) {
                                    hasSheet = true;
                                    // 使用 buttons 里的数量（如"7个"）
                                    const match = sheetStatus.match(/(\d+)/);
                                    sheetCount = match ? parseInt(match[1]) : resourceCount;
                                    
                                    // 收集乐谱列表
                                    if (creative.resources && creative.resources.length > 0) {
                                        creative.resources.forEach(res => {
                                            if (res.uiElement && res.uiElement.images && res.uiElement.images.length > 0) {
                                                const image = res.uiElement.images[0];
                                                sheetList.push({
                                                    type: image.title || '钢琴',
                                                    cover: image.imageUrl || ''
                                                });
                                            }
                                        });
                                    }
                                }
                            }
                            // 乐评
                            else if (title === '乐评') {
                                // 乐评信息
                                if (finalValue) {
                                    musicComment = finalValue;
                                }
                            }
                        });
                    }
                }
            }
            
            // 构建详细信息HTML
            let html = '';
            
            // 基本信息区域
            html += '<div class="detail-section">';
            html += '<div class="detail-section-title">基本信息</div>';
            
            // 曲风
            html += '<div class="detail-item-row">';
            html += '<span class="detail-item-label">曲风</span>';
            html += '<span class="detail-item-value detail-genre-link" onclick="goToGenreDetail(\'' + genre + '\')">' + genre + '</span>';
            html += '</div>';
            
            // 专辑
            if (currentSong.al && currentSong.al.name) {
                const albumId = currentSong.al.id || '';
                html += '<div class="detail-item-row">';
                html += '<span class="detail-item-label">专辑</span>';
                html += '<span class="detail-item-value detail-album-link" onclick="goToAlbumDetail(' + albumId + ')">' + currentSong.al.name + '</span>';
                html += '</div>';
            }
            
            // 语种（纯音乐不跳转）
            html += '<div class="detail-item-row">';
            html += '<span class="detail-item-label">语种</span>';
            html += '<span class="detail-item-value">' + language + '</span>';
            html += '</div>';
            
            // 发行时间
            const pubTime = publishTime || (currentSong.publishTimeStr || formatDate(currentSong.publishTime));
            if (pubTime) {
                html += '<div class="detail-item-row">';
                html += '<span class="detail-item-label">发行</span>';
                html += '<span class="detail-item-value">' + pubTime + '(录音室版)</span>';
                html += '</div>';
            }
            
            // BPM
            html += '<div class="detail-item-row">';
            html += '<span class="detail-item-label">BPM</span>';
            html += '<span class="detail-item-value">' + bpm + '</span>';
            html += '</div>';
            
            // 制作人
            html += '<div class="detail-item-row">';
            html += '<span class="detail-item-label">制作</span>';
            html += '<span class="detail-item-value">作曲 ' + composer + '</span>';
            html += '</div>';
            
            // 影综（影视综艺信息）
            if (mvInfo) {
                html += '<div class="detail-item-row">';
                html += '<span class="detail-item-label">影综</span>';
                html += '<span class="detail-item-value">' + mvInfo + '</span>';
                html += '<span style="color: rgba(255,255,255,0.5); margin-left: 8px;">2个 ></span>';
                html += '</div>';
            }
            
            html += '</div>';
            
            // 奖项区域
            html += '<div class="detail-section">';
            html += '<div class="detail-section-title">荣誉奖项</div>';
            html += '<div class="detail-awards">';
            html += '<div class="detail-award-icon" style="background: linear-gradient(135deg, #ffd700 0%, #ffaa00 100%);">🏆</div>';
            html += '<div class="detail-award-info">';
            html += '<div class="detail-award-title">' + awardTitle + '</div>';
            html += '<div class="detail-award-level">' + awardLevel + '</div>';
            html += '</div>';
            html += '</div>';
            html += '</div>';
            
            // 乐谱预览区域
            if (hasSheet && sheetCount > 0) {
                html += '<div class="detail-section">';
                html += '<div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">';
                html += '<div class="detail-section-title" style="margin-bottom: 0;">乐谱</div>';
                html += '<span style="color: rgba(255,255,255,0.5); font-size: 13px;">' + sheetCount + '个 ></span>';
                html += '</div>';
                html += '<div class="detail-sheet-preview" id="detailSheetPreview">';
                // 显示实际的乐谱缩略图（最多显示4个）
                const displaySheets = sheetList.length > 0 ? sheetList.slice(0, 4) : [];
                if (displaySheets.length > 0) {
                    displaySheets.forEach(sheet => {
                        html += '<div class="detail-sheet-thumb" onclick="scrollToSheetMusic()">';
                        if (sheet.cover) {
                            html += '<img src="' + sheet.cover + '" style="width: 100%; height: 80px; object-fit: cover; border-radius: 4px; margin-bottom: 4px;">';
                        } else {
                            html += '<div class="detail-sheet-thumb-icon">🎹</div>';
                        }
                        html += '<span>' + sheet.type + '</span>';
                        html += '</div>';
                    });
                } else {
                    // 如果没有详细数据，显示默认的
                    for (let i = 0; i < Math.min(sheetCount, 2); i++) {
                        html += '<div class="detail-sheet-thumb" onclick="scrollToSheetMusic()">';
                        html += '<div class="detail-sheet-thumb-icon">🎹</div>';
                        html += '<span>钢琴</span>';
                        html += '</div>';
                    }
                }
                html += '</div>';
                html += '</div>';
            }
            
            // 乐评区域
            if (musicComment) {
                html += '<div class="detail-section">';
                html += '<div class="detail-section-title">乐评</div>';
                html += '<div class="detail-music-comment" style="background: rgba(255,255,255,0.05); padding: 12px; border-radius: 8px; font-size: 13px; color: rgba(255,255,255,0.8); line-height: 1.6;">';
                html += musicComment;
                html += '</div>';
                html += '</div>';
            }
            
            // 关于艺人区域
            html += '<div class="detail-section">';
            html += '<div class="detail-section-title">关于艺人</div>';
            html += '<div class="detail-artist-full" id="detailArtistFull" onclick="goToArtistDetail()">';
            html += '<div class="detail-artist-loading">加载中...</div>';
            html += '</div>';
            html += '</div>';
            
            body.innerHTML = html;
            
            // 加载艺人详情
            loadArtistDetailInfo();
        }
        
        // 加载艺人详细信息
        function loadArtistDetailInfo() {
            if (!currentSong || !currentSong.ar || !currentSong.ar[0]) {
                return;
            }
            
            const artistId = currentSong.ar[0].id;
            const artistName = currentSong.ar[0].name;
            const artistCover = currentSong.ar[0].picUrl || '';
            
            // 同时调用两个接口
            Promise.all([
                fetch(contextPath + '/api/netease/artist/detail?id=' + artistId).then(r => r.json()),
                fetch(contextPath + '/api/netease/artist/desc?id=' + artistId).then(r => r.json())
            ]).then(([detailRes, descRes]) => {
                let fansCount = '14万';
                let awards = '第20届格莱美奖等15奖项';
                let cover = artistCover;
                
                // 解析艺人详情
                if (detailRes.code === 200 && detailRes.data) {
                    const data = detailRes.data;
                    if (data.data && data.data.artist) {
                        const artist = data.data.artist;
                        if (artist.cover) cover = artist.cover;
                        if (artist.avatar) cover = artist.avatar;
                        // 粉丝数处理
                        if (artist.fansCount) {
                            fansCount = formatFansCount(artist.fansCount);
                        }
                    }
                }
                
                // 解析艺人描述中的奖项信息
                if (descRes.code === 200 && descRes.data) {
                    const data = descRes.data;
                    // 可以从描述中提取奖项信息
                    if (data.introduction && data.introduction.length > 0) {
                        // 查找包含奖项的介绍
                        const awardIntro = data.introduction.find(i => i.ti && i.ti.includes('奖'));
                        if (awardIntro) {
                            awards = awardIntro.ti;
                        }
                    }
                }
                
                // 更新艺人卡片
                const artistContainer = document.getElementById('detailArtistFull');
                if (artistContainer) {
                    artistContainer.innerHTML = `
                        <div class="detail-artist-full-cover">
                            <img src="${cover}" alt="${artistName}">
                        </div>
                        <div class="detail-artist-full-info">
                            <div class="detail-artist-full-name">${artistName}</div>
                            <div class="detail-artist-full-desc">
                                <span>${fansCount}粉丝 · ${awards}</span>
                            </div>
                        </div>
                        <button class="detail-artist-follow">+ 关注</button>
                    `;
                }
            }).catch(err => {
                console.error('加载艺人详情失败:', err);
                // 使用默认数据
                const artistContainer = document.getElementById('detailArtistFull');
                if (artistContainer) {
                    artistContainer.innerHTML = `
                        <div class="detail-artist-full-cover">
                            <img src="${artistCover}" alt="${artistName}">
                        </div>
                        <div class="detail-artist-full-info">
                            <div class="detail-artist-full-name">${artistName}</div>
                            <div class="detail-artist-full-desc">
                                <span>14万粉丝 · 第20届格莱美奖等15奖项</span>
                            </div>
                        </div>
                        <button class="detail-artist-follow">+ 关注</button>
                    `;
                }
            });
        }
        
        // 格式化粉丝数
        function formatFansCount(count) {
            if (count >= 10000) {
                return (count / 10000).toFixed(0) + '万';
            }
            return count.toString();
        }
        
        // 跳转到艺人详情页
        function goToArtistDetail() {
            if (currentSong && currentSong.ar && currentSong.ar[0]) {
                const artistId = currentSong.ar[0].id;
                window.location.href = contextPath + '/artist-detail.jsp?id=' + artistId;
            }
        }
        
        // 滚动到乐谱区域
        function scrollToSheetMusic() {
            toggleDetailPanel();
            const sheetSection = document.getElementById('sheetMusicSection');
            if (sheetSection) {
                sheetSection.scrollIntoView({ behavior: 'smooth' });
            }
        }
        
        // 格式化日期
        function formatDate(timestamp) {
            if (!timestamp) return '未知';
            const date = new Date(timestamp);
            return date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0') + '-' + String(date.getDate()).padStart(2, '0');
        }
        
        // 跳转到专辑详情页
        function goToAlbumDetail(albumId) {
            if (albumId) {
                window.location.href = contextPath + '/album-detail.jsp?id=' + albumId;
            }
        }
        
        // 跳转到曲风详情页
        function goToGenreDetail(genre) {
            if (genre) {
                window.location.href = contextPath + '/genre-detail.jsp?genre=' + encodeURIComponent(genre);
            }
        }

        // ============================================
        // 音效控制功能
        // ============================================

        let visualizer = null;
        let audioEffectEnabled = true;

        /**
         * 初始化音效引擎和可视化器
         */
        async function initAudioEffect() {
            console.log('>>> [音效] 初始化音效引擎...');

            // 初始化音频引擎
            if (window.audioEngine) {
                await window.audioEngine.init();
            }

            // 初始化可视化器
            const canvas = document.getElementById('visualizerCanvas');
            if (canvas && window.AudioVisualizer && window.audioEngine) {
                visualizer = new window.AudioVisualizer('visualizerCanvas', window.audioEngine);
            }

            // 监听播放状态变化，自动连接音频源
            setupAudioSourceListener();

            console.log('>>> [音效] 音效引擎初始化完成');
        }

        /**
         * 设置音频源监听器
         * 注意：实际连接需要在用户交互（点击播放）时进行
         */
        function setupAudioSourceListener() {
            // 监听 playerState 变化，仅用于更新 UI，不自动连接音频源
            // 音频源连接必须在用户交互上下文中进行（如点击播放按钮）
            console.log('>>> [音效] 音频源监听器已设置（连接将在点击播放时进行）');
        }

        /**
         * 连接音频源到音效引擎
         */
        async function connectAudioSource() {
            console.log('>>> [音效] 尝试连接音频源...');
            console.log('>>> [音效] audioEngine:', !!window.audioEngine);
            console.log('>>> [音效] playerState:', !!window.playerState);
            console.log('>>> [音效] audioElement:', !!(window.playerState && window.playerState.audioElement));
            
            if (window.audioEngine && window.playerState && window.playerState.audioElement) {
                try {
                    await window.audioEngine.connectSource(window.playerState.audioElement);
                    console.log('>>> [音效] 音频源已连接成功');
                } catch (error) {
                    console.error('>>> [音效] 连接音频源失败:', error);
                }
            } else {
                console.warn('>>> [音效] 无法连接音频源，缺少必要组件');
            }
        }

        /**
         * 切换音效开关
         */
        function toggleAudioEffect(enabled) {
            audioEffectEnabled = enabled;

            const onBtn = document.getElementById('effectOnBtn');
            const offBtn = document.getElementById('effectOffBtn');
            const panel = document.getElementById('audioEffectPanel');

            if (enabled) {
                onBtn.classList.add('active');
                offBtn.classList.remove('active');
                panel.style.opacity = '1';
                if (visualizer) visualizer.start();
            } else {
                onBtn.classList.remove('active');
                offBtn.classList.add('active');
                panel.style.opacity = '0.5';
                if (visualizer) visualizer.stop();
                if (window.audioEngine) window.audioEngine.reset();
            }

            console.log('>>> [音效] 音效开关:', enabled);
        }

        /**
         * 更新均衡器
         */
        function updateEQ(band, value) {
            const valueEl = document.getElementById(band + 'Value');
            if (valueEl) {
                valueEl.textContent = value + ' dB';
            }

            if (window.audioEngine) {
                window.audioEngine.setEQBand(band, parseInt(value));
            }

            // 更新预设按钮状态（手动调整后取消预设高亮）
            document.querySelectorAll('.preset-btn').forEach(btn => btn.classList.remove('active'));
        }

        /**
         * 应用音效预设
         */
        function applyPreset(presetName) {
            console.log('>>> [音效] 应用预设:', presetName);

            // 更新按钮状态
            document.querySelectorAll('.preset-btn').forEach(btn => {
                btn.classList.remove('active');
                if (btn.textContent.toLowerCase().includes(presetName) || 
                    btn.onclick.toString().includes(presetName)) {
                    btn.classList.add('active');
                }
            });

            // 找到对应的预设按钮并高亮
            const presetBtns = document.querySelectorAll('.preset-btn');
            presetBtns.forEach(btn => {
                btn.classList.remove('active');
                if (btn.getAttribute('onclick') && btn.getAttribute('onclick').includes("'" + presetName + "'")) {
                    btn.classList.add('active');
                }
            });

            if (window.audioEngine) {
                const preset = window.audioEngine.getDefaultPreset(presetName);
                window.audioEngine.applyPreset(preset);

                // 更新滑块显示
                document.getElementById('lowSlider').value = preset.lowGain || 0;
                document.getElementById('midSlider').value = preset.midGain || 0;
                document.getElementById('highSlider').value = preset.highGain || 0;
                document.getElementById('lowValue').textContent = (preset.lowGain || 0) + ' dB';
                document.getElementById('midValue').textContent = (preset.midGain || 0) + ' dB';
                document.getElementById('highValue').textContent = (preset.highGain || 0) + ' dB';

                // 更新环绕开关
                const surroundToggle = document.getElementById('surroundToggle');
                if (surroundToggle) {
                    surroundToggle.checked = preset.surround || false;
                }
            }
        }

        /**
         * 切换 3D 环绕效果
         */
        function toggleSurround(enabled) {
            if (window.audioEngine) {
                if (enabled) {
                    window.audioEngine.startSurroundEffect(0.3);
                } else {
                    window.audioEngine.stopSurroundEffect();
                }
            }
            console.log('>>> [音效] 3D环绕:', enabled);
        }

        /**
         * 更新总音量
         */
        function updateMasterVolume(value) {
            const volume = parseInt(value) / 100;
            document.getElementById('masterVolumeValue').textContent = value + '%';
            
            if (window.audioEngine) {
                window.audioEngine.setVolume(volume);
            }
            console.log('>>> [音效] 总音量:', volume);
        }

        /**
         * 更新混响效果
         */
        function updateReverb(value) {
            const intensity = parseInt(value) / 100;
            document.getElementById('reverbValue').textContent = value + '%';
            
            if (window.audioEngine) {
                window.audioEngine.setReverb(intensity);
            }
            console.log('>>> [音效] 混响:', intensity);
        }

        /**
         * 设置播放速度
         */
        function setPlaybackSpeed(speed) {
            // 更新按钮状态
            document.querySelectorAll('.speed-btn').forEach(btn => {
                btn.classList.remove('active');
                if (btn.textContent.includes(speed + 'x')) {
                    btn.classList.add('active');
                }
            });
            
            // 设置音频播放速度
            if (window.playerState && window.playerState.audioElement) {
                window.playerState.audioElement.playbackRate = speed;
            }
            console.log('>>> [音效] 播放速度:', speed);
        }

        /**
         * 切换高级设置显示/隐藏
         */
        function toggleAdvancedSettings() {
            const advancedSettings = document.getElementById('advancedSettings');
            const toggleIcon = document.getElementById('advancedToggleIcon');
            
            if (advancedSettings.style.display === 'none') {
                advancedSettings.style.display = 'block';
                toggleIcon.textContent = '▲';
            } else {
                advancedSettings.style.display = 'none';
                toggleIcon.textContent = '▼';
            }
        }

        /**
         * 切换压缩器
         */
        function toggleCompressor(enabled) {
            const compressorParams = document.getElementById('compressorParams');
            compressorParams.style.display = enabled ? 'block' : 'none';
            
            if (window.audioEngine) {
                window.audioEngine.toggleCompressor(enabled);
            }
            console.log('>>> [音效] 压缩器:', enabled);
        }

        /**
         * 更新压缩器参数
         */
        function updateCompressor(param, value) {
            if (param === 'threshold') {
                document.getElementById('thresholdValue').textContent = value + ' dB';
            } else if (param === 'ratio') {
                document.getElementById('ratioValue').textContent = value + ':1';
            }
            
            if (window.audioEngine) {
                window.audioEngine.setCompressorParam(param, parseFloat(value));
            }
            console.log('>>> [音效] 压缩器参数:', param, value);
        }

        /**
         * 更新立体声宽度
         */
        function updateStereoWidth(value) {
            document.getElementById('stereoWidthValue').textContent = value + '%';
            
            if (window.audioEngine) {
                window.audioEngine.setStereoWidth(parseInt(value) / 100);
            }
            console.log('>>> [音效] 立体声宽度:', value);
        }

        /**
         * 更新音调
         */
        function updatePitch(value) {
            document.getElementById('pitchValue').textContent = value + ' semitones';
            
            if (window.audioEngine) {
                window.audioEngine.setPitch(parseInt(value));
            }
            console.log('>>> [音效] 音调:', value);
        }

        /**
         * 切换噪声门
         */
        function toggleNoiseGate(enabled) {
            if (window.audioEngine) {
                window.audioEngine.toggleNoiseGate(enabled);
            }
            console.log('>>> [音效] 噪声门:', enabled);
        }

        /**
         * 更新失真效果
         */
        function updateDistortion(value) {
            document.getElementById('distortionValue').textContent = value + '%';
            
            if (window.audioEngine) {
                window.audioEngine.setDistortion(parseInt(value) / 100);
            }
            console.log('>>> [音效] 失真:', value);
        }

        /**
         * 切换延迟/回声效果
         */
        function toggleDelay(enabled) {
            const delayParams = document.getElementById('delayParams');
            delayParams.style.display = enabled ? 'block' : 'none';
            
            if (window.audioEngine) {
                window.audioEngine.toggleDelay(enabled);
            }
            console.log('>>> [音效] 延迟效果:', enabled);
        }

        /**
         * 更新延迟参数
         */
        function updateDelay(param, value) {
            if (param === 'time') {
                document.getElementById('delayTimeValue').textContent = value + ' ms';
            } else if (param === 'feedback') {
                document.getElementById('feedbackValue').textContent = value + '%';
            } else if (param === 'mix') {
                document.getElementById('delayMixValue').textContent = value + '%';
            }
            
            if (window.audioEngine) {
                window.audioEngine.setDelayParam(param, parseFloat(value));
            }
            console.log('>>> [音效] 延迟参数:', param, value);
        }

        /**
         * 更新声道平衡
         */
        function updateBalance(value) {
            const intValue = parseInt(value);
            let displayValue;
            if (intValue === 0) {
                displayValue = 'C';
            } else if (intValue < 0) {
                displayValue = 'L' + Math.abs(intValue);
            } else {
                displayValue = 'R' + intValue;
            }
            document.getElementById('balanceValue').textContent = displayValue;
            
            if (window.audioEngine) {
                window.audioEngine.setBalance(intValue / 100);
            }
            console.log('>>> [音效] 声道平衡:', value);
        }

        /**
         * 切换高通滤波器
         */
        function toggleHPF(enabled) {
            const hpfParams = document.getElementById('hpfParams');
            hpfParams.style.display = enabled ? 'block' : 'none';
            
            if (window.audioEngine) {
                window.audioEngine.toggleHPF(enabled);
            }
            console.log('>>> [音效] 高通滤波器:', enabled);
        }

        /**
         * 更新高通滤波器频率
         */
        function updateHPF(value) {
            document.getElementById('hpfFreqValue').textContent = value + ' Hz';
            
            if (window.audioEngine) {
                window.audioEngine.setHPFFrequency(parseInt(value));
            }
            console.log('>>> [音效] 高通频率:', value);
        }

        /**
         * 切换低通滤波器
         */
        function toggleLPF(enabled) {
            const lpfParams = document.getElementById('lpfParams');
            lpfParams.style.display = enabled ? 'block' : 'none';
            
            if (window.audioEngine) {
                window.audioEngine.toggleLPF(enabled);
            }
            console.log('>>> [音效] 低通滤波器:', enabled);
        }

        /**
         * 更新低通滤波器频率
         */
        function updateLPF(value) {
            document.getElementById('lpfFreqValue').textContent = value + ' Hz';
            
            if (window.audioEngine) {
                window.audioEngine.setLPFFrequency(parseInt(value));
            }
            console.log('>>> [音效] 低通频率:', value);
        }

        /**
         * 切换颤音效果
         */
        function toggleTremolo(enabled) {
            const tremoloParams = document.getElementById('tremoloParams');
            tremoloParams.style.display = enabled ? 'block' : 'none';
            
            if (window.audioEngine) {
                window.audioEngine.toggleTremolo(enabled);
            }
            console.log('>>> [音效] 颤音效果:', enabled);
        }

        /**
         * 更新颤音参数
         */
        function updateTremolo(param, value) {
            if (param === 'rate') {
                document.getElementById('tremoloRateValue').textContent = value + ' Hz';
            } else if (param === 'depth') {
                document.getElementById('tremoloDepthValue').textContent = value + '%';
            }
            
            if (window.audioEngine) {
                window.audioEngine.setTremoloParam(param, parseFloat(value));
            }
            console.log('>>> [音效] 颤音参数:', param, value);
        }

        /**
         * 切换自动增益控制
         */
        function toggleAGC(enabled) {
            if (window.audioEngine) {
                window.audioEngine.toggleAGC(enabled);
            }
            console.log('>>> [音效] 自动增益控制:', enabled);
        }

        /**
         * 设置可视化模式
         */
        function setVisualizerMode(mode) {
            // 更新按钮状态
            document.querySelectorAll('.viz-mode-btn').forEach(btn => {
                btn.classList.remove('active');
                if (btn.getAttribute('onclick') && btn.getAttribute('onclick').includes("'" + mode + "'")) {
                    btn.classList.add('active');
                }
            });

            if (visualizer) {
                visualizer.setMode(mode);
            }

            console.log('>>> [音效] 可视化模式:', mode);
        }

        /**
         * 从 PC-B 获取 AI 推荐的音效预设
         */
        async function fetchAIPreset(genre, bpm) {
            if (window.audioEngine) {
                const preset = await window.audioEngine.fetchRecommendedPreset(genre, bpm);
                if (preset) {
                    window.audioEngine.applyPreset(preset);

                    // 更新 UI
                    document.getElementById('lowSlider').value = preset.lowGain || 0;
                    document.getElementById('midSlider').value = preset.midGain || 0;
                    document.getElementById('highSlider').value = preset.highGain || 0;
                    document.getElementById('lowValue').textContent = (preset.lowGain || 0) + ' dB';
                    document.getElementById('midValue').textContent = (preset.midGain || 0) + ' dB';
                    document.getElementById('highValue').textContent = (preset.highGain || 0) + ' dB';

                    console.log('>>> [音效] AI 推荐预设已应用:', preset.name);
                }
            }
        }

        // 页面加载完成后初始化音效
        document.addEventListener('DOMContentLoaded', function() {
            // 延迟初始化，确保其他组件已加载
            setTimeout(async function() {
                await initAudioEffect();
                
                // 如果页面加载时已经有歌曲在播放，连接音频源
                if (window.playerState && window.playerState.audioElement && window.playerState.isPlaying) {
                    await connectAudioSource();
                }
            }, 500);
        });

