// 推荐歌单数据 - 使用真实网易云音乐歌单
        const recommendedPlaylists = [
            {
                id: 24381616, // 热门歌单ID
                title: "热门歌曲推荐",
                desc: "最新热门歌曲合集"
            },
            {
                id: 3778678, // 云音乐热歌榜
                title: "云音乐热歌榜",
                desc: "云音乐热歌榜TOP100"
            },
            {
                id: 3779629, // 云音乐新歌榜
                title: "云音乐新歌榜",
                desc: "最新发布歌曲榜单"
            },
            {
                id: 2884035, // 原创歌曲榜
                title: "原创歌曲榜",
                desc: "优秀原创音乐作品"
            },
            {
                id: 19723756, // 云音乐飙升榜
                title: "云音乐飙升榜",
                desc: "近期热度上升最快歌曲"
            },
            {
                id: 2250011882, // 抖音热歌榜
                title: "抖音热歌榜",
                desc: "抖音平台热门歌曲"
            },
            {
                id: 71385702, // 网络热歌榜
                title: "网络热歌榜",
                desc: "网络平台热门歌曲"
            }
        ];
        
        // 相似推荐数据 - 使用真实网易云音乐歌单
        const similarPlaylists = [
            {
                id: 2829816518, // 华语流行热歌
                title: "华语流行热歌",
                desc: "最新华语流行音乐"
            },
            {
                id: 2829883282, // 电音舞曲
                title: "电音舞曲",
                desc: "派对必备"
            },
            {
                id: 2829769858, // 电影原声音乐
                title: "电影原声音乐",
                desc: "那些触动心灵的旋律"
            },
            {
                id: 2829816519, // 欧美流行
                title: "欧美流行",
                desc: "欧美最新流行歌曲"
            },
            {
                id: 2829816520, // 日韩流行
                title: "日韩流行",
                desc: "日韩热门流行歌曲"
            },
            {
                id: 2829816521, // 轻音乐
                title: "轻音乐",
                desc: "放松心情的轻音乐"
            }
        ];
        
        // ========== 轮播图功能 ==========
        
        // 轮播图状态
        const carouselState = {
            banners: [],
            currentIndex: 0,
            autoPlayTimer: null,
            isAutoPlaying: true
        };
        
        // 获取轮播图数据
        async function getBanners() {
            try {
                const response = await fetch('http://localhost:3000/banner?type=0');
                const data = await response.json();
                
                console.log('Banner API返回数据:', data);
                
                if (data.code === 200 && data.banners) {
                    return data.banners;
                } else {
                    console.error('获取Banner失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 渲染轮播图
        async function renderCarousel() {
            const track = document.getElementById('carouselTrack');
            const indicators = document.getElementById('carouselIndicators');
            
            if (!track || !indicators) {
                console.error('找不到轮播图容器');
                return;
            }
            
            carouselState.banners = await getBanners();
            
            if (carouselState.banners.length === 0) {
                track.innerHTML = '<div class="carousel-item active"><div class="carousel-content"><h3>暂无轮播图数据</h3></div></div>';
                return;
            }
            
            // 渲染轮播项
            const bannerElements = carouselState.banners.map(function(banner, index) {
                const typeTag = getBannerTypeTag(banner.targetType);
                // 支持多种图片字段名: pic, picUrl, imageUrl, encodeId
                const imgUrl = banner.pic || banner.picUrl || banner.imageUrl || banner.encodeId || '';
                console.log('Banner ' + index + ':', banner);
                console.log('图片URL:', imgUrl);
                return '<div class="carousel-item" data-index="' + index + '" data-target-type="' + banner.targetType + '" data-target-id="' + (banner.targetId || '') + '">' +
                       '<img src="' + imgUrl + '" alt="' + (banner.typeTitle || '轮播图') + '" onerror="this.src=\'https://p2.music.126.net/6y-U/eORcJCBQzr7gU9gJA==/109951169702070087.jpg\'">' +
                       '<span class="carousel-type-tag">' + typeTag + '</span>' +
                       '<div class="carousel-content">' +
                       '<h3>' + (banner.typeTitle || '') + '</h3>' +
                       '<p>' + (banner.titleColor || '') + '</p>' +
                       '</div>' +
                       '</div>';
            });
            track.innerHTML = bannerElements.join('');
            
            // 渲染指示器
            const indicatorElements = carouselState.banners.map(function(banner, index) {
                return '<div class="carousel-indicator" data-index="' + index + '"></div>';
            });
            indicators.innerHTML = indicatorElements.join('');
            
            // 初始化轮播图位置
            updateCarouselPosition();
            
            // 绑定事件
            bindCarouselEvents();
            
            // 开始自动播放
            startAutoPlay();
        }
        
        // 获取Banner类型标签
        function getBannerTypeTag(targetType) {
            const typeMap = {
                1: '单曲',
                10: '专辑',
                1000: '歌单',
                1002: '歌手',
                1004: 'MV',
                1006: '歌词',
                1009: '电台',
                1014: '视频'
            };
            return typeMap[targetType] || '推荐';
        }
        
        // 更新轮播图位置
        function updateCarouselPosition() {
            const items = document.querySelectorAll('.carousel-track .carousel-item');
            const indicators = document.querySelectorAll('.carousel-indicator');
            const total = items.length;
            
            if (total === 0) return;
            
            items.forEach(function(item, index) {
                item.classList.remove('active', 'prev', 'next', 'hidden-left', 'hidden-right');
                
                const diff = index - carouselState.currentIndex;
                const prevIndex = (carouselState.currentIndex - 1 + total) % total;
                const nextIndex = (carouselState.currentIndex + 1) % total;
                
                if (index === carouselState.currentIndex) {
                    item.classList.add('active');
                } else if (index === prevIndex) {
                    item.classList.add('prev');
                } else if (index === nextIndex) {
                    item.classList.add('next');
                } else if (diff < 0) {
                    item.classList.add('hidden-left');
                } else {
                    item.classList.add('hidden-right');
                }
            });
            
            // 更新指示器
            indicators.forEach(function(indicator, index) {
                indicator.classList.toggle('active', index === carouselState.currentIndex);
            });
        }
        
        // 切换到指定轮播项
        function goToSlide(index) {
            const total = carouselState.banners.length;
            if (total === 0) return;
            
            carouselState.currentIndex = ((index % total) + total) % total;
            updateCarouselPosition();
        }
        
        // 下一张
        function nextSlide() {
            goToSlide(carouselState.currentIndex + 1);
        }
        
        // 上一张
        function prevSlide() {
            goToSlide(carouselState.currentIndex - 1);
        }
        
        // 开始自动播放
        function startAutoPlay() {
            if (carouselState.autoPlayTimer) {
                clearInterval(carouselState.autoPlayTimer);
            }
            carouselState.isAutoPlaying = true;
            carouselState.autoPlayTimer = setInterval(function() {
                if (carouselState.isAutoPlaying) {
                    nextSlide();
                }
            }, 4000);
        }
        
        // 停止自动播放
        function stopAutoPlay() {
            carouselState.isAutoPlaying = false;
        }
        
        // 绑定轮播图事件
        function bindCarouselEvents() {
            const track = document.getElementById('carouselTrack');
            const prevBtn = document.getElementById('carouselPrev');
            const nextBtn = document.getElementById('carouselNext');
            const indicators = document.getElementById('carouselIndicators');
            
            // 上一张/下一张按钮
            if (prevBtn) {
                prevBtn.addEventListener('click', function() {
                    prevSlide();
                    startAutoPlay();
                });
            }
            
            if (nextBtn) {
                nextBtn.addEventListener('click', function() {
                    nextSlide();
                    startAutoPlay();
                });
            }
            
            // 指示器点击
            if (indicators) {
                indicators.addEventListener('click', function(e) {
                    if (e.target.classList.contains('carousel-indicator')) {
                        const index = parseInt(e.target.getAttribute('data-index'));
                        goToSlide(index);
                        startAutoPlay();
                    }
                });
            }
            
            // 轮播项点击 - 跳转详情
            if (track) {
                track.addEventListener('click', function(e) {
                    const item = e.target.closest('.carousel-item');
                    if (item && item.classList.contains('active')) {
                        const targetType = parseInt(item.getAttribute('data-target-type'));
                        const targetId = item.getAttribute('data-target-id');
                        handleBannerClick(targetType, targetId);
                    }
                });
                
                // 鼠标悬停暂停自动播放
                track.addEventListener('mouseenter', stopAutoPlay);
                track.addEventListener('mouseleave', startAutoPlay);
            }
        }
        
        // 处理轮播图点击跳转
        function handleBannerClick(targetType, targetId) {
            if (!targetId) {
                console.log('没有目标ID');
                return;
            }
            
            switch (targetType) {
                case 1:
                    window.location.href = 'song-detail.jsp?id=' + targetId;
                    break;
                case 10:
                    window.location.href = 'album-detail.jsp?id=' + targetId;
                    break;
                case 1000:
                    window.location.href = 'playlist-detail.jsp?id=' + targetId;
                    break;
                case 1002:
                    window.location.href = 'artist-detail.jsp?id=' + targetId;
                    break;
                case 1009:
                    window.location.href = 'program-detail.jsp?id=' + targetId;
                    break;
                default:
                    console.log('未知类型:', targetType);
            }
        }
        
        // 获取圆形图标入口
        async function getDragonBalls() {
            try {
                const response = await fetch('http://localhost:3000/homepage/dragon/ball');
                const data = await response.json();
                
                console.log('圆形图标入口API返回数据:', data);
                
                if (data.code === 200 && data.data) {
                    return data.data;
                } else {
                    console.error('获取圆形图标入口失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取首页信息模块
        async function getHomepageBlocks() {
            try {
                const response = await fetch('http://localhost:3000/homepage/block/page');
                const data = await response.json();
                
                console.log('首页信息模块API返回数据:', data);
                
                if (data.code === 200 && data.data) {
                    if (data.data.blocks && data.data.blocks.length > 0) {
                        return data.data.blocks;
                    } else if (data.data.data && data.data.data.length > 0) {
                        return data.data.data;
                    } else if (Array.isArray(data.data)) {
                        return data.data;
                    } else {
                        return [];
                    }
                } else {
                    console.error('获取首页信息模块失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取云村星评馆
        async function getStarPicks() {
            try {
                const response = await fetch('http://localhost:3000/starpick/comments/summary?limit=20');
                const data = await response.json();
                
                // console.log('云村星评馆API返回数据:', data);
                
                if (data.code === 200 && data.data) {
                    if (Array.isArray(data.data)) {
                        return data.data;
                    } else if (data.data.data && Array.isArray(data.data.data)) {
                        return data.data.data;
                    } else if (data.data.blocks && data.data.blocks.length > 0) {
                        const commentBlock = data.data.blocks.find(b => b.blockCode === 'HOMEPAGE_BLOCK_NEW_HOT_COMMENT');
                        if (commentBlock && commentBlock.creatives) {
                            return commentBlock.creatives;
                        }
                        return [];
                    } else {
                        return [];
                    }
                } else {
                    console.error('获取云村星评馆失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取推荐歌单
        async function getRecommendedPlaylists() {
            try {
                const response = await fetch('http://localhost:3000/personalized?limit=6');
                const data = await response.json();
                
                if (data.code === 200 && data.result) {
                    return data.result;
                } else {
                    console.error('获取推荐歌单失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取新歌速递
        async function getTopSongs(type = 0) {
            try {
                const response = await fetch('http://localhost:3000/top/song?type=' + type);
                const data = await response.json();
                console.log('新歌速递API响应:', data);
                
                if (data.code === 200 && data.data) {
                    return data.data.slice(0, 10);
                } else {
                    console.error('获取新歌速递失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 渲染新歌速递
        async function renderTopSongs(type = 0) {
            const container = document.getElementById('top-songs');
            if (!container) {
                console.error('找不到 top-songs 容器');
                return;
            }
            container.innerHTML = '<div style="text-align: center; padding: 20px; grid-column: span 2;">加载中...</div>';
            
            try {
                const songs = await getTopSongs(type);
                console.log('获取到的新歌数据:', songs);
                
                if (songs.length > 0) {
                    const songElements = songs.map(function(song) {
                        const duration = Math.floor((song.duration || 0) / 1000);
                        const minutes = Math.floor(duration / 60);
                        const seconds = duration % 60;
                        const durationText = minutes + ':' + seconds.toString().padStart(2, '0');
                        
                        const vipBadge = (song.fee === 1 || song.fee === 4) ? '<span class="song-vip-badge">VIP</span>' : '';
                        const artists = song.artists ? song.artists.map(a => a.name).join(' / ') : (song.ar ? song.ar.map(a => a.name).join(' / ') : '未知歌手');
                        const coverUrl = song.album?.picUrl || song.al?.picUrl || 'https://via.placeholder.com/48x48?text=🎵';
                        const songName = song.name || '未知歌曲';
                        
                        return '<div class="song-item" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                               '<div class="song-cover">' +
                               '<img src="' + coverUrl + '" alt="' + songName + '">' +
                               '<button class="song-play-btn" onclick="event.stopPropagation(); playSongFromTopSongs(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\', ' + (song.duration || 0) + ')" title="播放">▶</button>' +
                               '</div>' +
                               '<div class="song-info">' +
                               '<div class="song-title">' + songName + vipBadge + '</div>' +
                               '<div class="song-artist">' + artists + '</div>' +
                               '</div>' +
                               '<div class="song-duration">' + durationText + '</div>' +
                               '<button class="song-add-playlist-btn" onclick="event.stopPropagation(); addSongFromTopSongsToPlaylist(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\', ' + (song.duration || 0) + ')" title="添加到播放列表">+</button>' +
                               '</div>';
                    });
                    container.innerHTML = songElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999; grid-column: span 2;">暂无新歌速递</div>';
                }
            } catch (error) {
                console.error('渲染新歌速递失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999; grid-column: span 2;">加载失败，请刷新重试</div>';
            }
        }
        
        // 从新歌速递播放歌曲
        function playSongFromTopSongs(id, name, artist, cover, duration) {
            const song = {
                id: id,
                name: name,
                ar: [{ name: artist }],
                al: { picUrl: cover },
                dt: duration
            };
            
            if (typeof playSongInPlayer === 'function') {
                playerState.playlist = [song];
                playerState.currentIndex = 0;
                playSongInPlayer(song);
            } else {
                alert('播放器未加载，请刷新页面重试');
            }
        }
        
        // 从新歌速递添加歌曲到播放列表
        function addSongFromTopSongsToPlaylist(id, name, artist, cover, duration) {
            const song = {
                id: id,
                name: name,
                ar: [{ name: artist }],
                al: { picUrl: cover },
                dt: duration
            };
            
            if (typeof userPlaylist !== 'undefined') {
                userPlaylist.push(song);
                if (typeof renderPlaylist === 'function') {
                    renderPlaylist();
                }
                alert('已添加到播放列表');
            } else {
                alert('播放列表未加载，请刷新页面重试');
            }
        }
        
        // 获取推荐新音乐
        async function getNewSongs() {
            try {
                const response = await fetch('http://localhost:3000/personalized/newsong?limit=10');
                const data = await response.json();
                
                if (data.code === 200 && data.result) {
                    return data.result;
                } else {
                    console.error('获取推荐新音乐失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 获取推荐电台
        async function getRadioStations() {
            try {
                const response = await fetch('http://localhost:3000/personalized/djprogram?limit=6');
                const data = await response.json();
                
                if (data.code === 200 && data.result) {
                    return data.result;
                } else {
                    console.error('获取推荐电台失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 渲染推荐歌单
        async function renderRecommendedPlaylists() {
            const container = document.getElementById('recommended-playlists');
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                const playlists = await getRecommendedPlaylists();
                if (playlists.length > 0) {
                    const playlistElements = playlists.map(function(playlist) {
                        return '<div class="playlist-card">' +
                               '<div class="playlist-cover" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                               '<img src="' + (playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square') + '" alt="' + (playlist.name || '歌单') + '">' +
                               '<button class="playlist-play-btn" onclick="event.stopPropagation(); playPlaylist(' + playlist.id + ')" title="播放歌单">▶</button>' +
                               '</div>' +
                               '<div class="playlist-info" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                               '<div class="playlist-title">' + playlist.name + '</div>' +
                               '<div class="playlist-desc">' + (playlist.copywriter || '推荐歌单') + '</div>' +
                               '<div class="playlist-stats">' +
                               '<span>' + (playlist.trackCount || '未知') + '首歌曲</span>' +
                               '<span>' + formatPlayCount(playlist.playCount || 0) + '播放</span>' +
                               '</div>' +
                               '</div>' +
                               '<button class="playlist-add-playlist-btn" onclick="event.stopPropagation(); addPlaylistToPlaybackList(' + playlist.id + ', \'' + playlist.name.replace(/'/g, "\\'") + '\')" title="添加到播放列表">📋 添加到播放列表</button>' +
                               '</div>';
                    });
                    container.innerHTML = playlistElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无推荐歌单</div>';
                }
            } catch (error) {
                console.error('渲染推荐歌单失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染推荐新音乐
        async function renderNewSongs() {
            const container = document.getElementById('new-songs');
            container.innerHTML = '<div style="text-align: center; padding: 20px; grid-column: span 2;">加载中...</div>';
            
            try {
                const songs = await getNewSongs();
                if (songs.length > 0) {
                    const songElements = songs.map(function(song) {
                        const duration = Math.floor(song.song.duration / 1000);
                        const minutes = Math.floor(duration / 60);
                        const seconds = duration % 60;
                        const durationText = minutes + ':' + seconds.toString().padStart(2, '0');
                        
                        const vipBadge = (song.fee === 1 || song.fee === 4) ? '<span class="song-vip-badge">VIP</span>' : '';
                        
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
                        
                        const qualityBadge = '<span class="song-quality-badge song-quality-' + quality + '">' + qualityMap[quality] + '</span>';
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square');
                        
                        return '<div class="song-item" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                               '<div class="song-cover">' +
                               '<img src="' + coverUrl + '" alt="' + (song.name || '歌曲') + '">' +
                               '<button class="song-play-btn" onclick="event.stopPropagation(); playSongFromNewSongs(' + song.id + ', \'' + song.name.replace(/'/g, "\\'") + '\', \'' + song.song.artists[0].name.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')" title="播放">▶</button>' +
                               '</div>' +
                               '<div class="song-info">' +
                               '<div class="song-title">' + song.name + vipBadge + qualityBadge + '</div>' +
                               '<div class="song-artist">' + song.song.artists[0].name + '</div>' +
                               '</div>' +
                               '<div class="song-duration">' + durationText + '</div>' +
                               '<button class="song-add-playlist-btn" onclick="event.stopPropagation(); addSongFromNewSongsToPlaylist(' + song.id + ', \'' + song.name.replace(/'/g, "\\'") + '\', \'' + song.song.artists[0].name.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')" title="添加到播放列表">+</button>' +
                               '</div>';
                    });
                    container.innerHTML = songElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999; grid-column: span 2;">暂无推荐新音乐</div>';
                }
            } catch (error) {
                console.error('渲染推荐新音乐失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999; grid-column: span 2;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染推荐电台
        async function renderRadioStations() {
            const container = document.getElementById('radio-stations');
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                const stations = await getRadioStations();
                if (stations.length > 0) {
                    const stationElements = stations.map(function(station) {
                        return '<div class="playlist-card">' +
                               '<div class="playlist-cover" onclick="window.location.href=\'program-detail.jsp?id=' + station.id + '\'">' +
                               '<img src="' + (station.coverImgUrl || station.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20radio%20cover%2C%20high%20quality&image_size=square') + '" alt="' + (station.name || '电台') + '">' +
                               '<button class="playlist-play-btn" onclick="event.stopPropagation(); playRadioStation(' + station.id + ', \'' + station.name.replace(/'/g, "\\'") + '\')" title="播放电台">▶</button>' +
                               '</div>' +
                               '<div class="playlist-info" onclick="window.location.href=\'program-detail.jsp?id=' + station.id + '\'">' +
                               '<div class="playlist-title">' + station.name + '</div>' +
                               '<div class="playlist-desc">' + (station.copywriter || '推荐电台') + '</div>' +
                               '<div class="playlist-stats">' +
                               '<span>' + ((station.dj && station.dj.nickname) || '未知主播') + '</span>' +
                               '<span>' + formatPlayCount((station.program && station.program.adjustedPlayCount) || 0) + '播放</span>' +
                               '</div>' +
                               '</div>' +
                               '<button class="playlist-add-playlist-btn" onclick="event.stopPropagation(); addRadioStationToPlaylist(' + station.id + ', \'' + station.name.replace(/'/g, "\\'") + '\')" title="添加到播放列表">📋 添加到播放列表</button>' +
                               '</div>';
                    });
                    container.innerHTML = stationElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无推荐电台</div>';
                }
            } catch (error) {
                console.error('渲染推荐电台失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染相似推荐
        async function renderSimilarPlaylists() {
            const container = document.getElementById('similar-playlists');
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                const playlistPromises = similarPlaylists.map(async function(playlist) {
                    const playlistDetail = await getPlaylistDetail(playlist.id);
                    if (playlistDetail) {
                        return '<div class="playlist-card">' +
                               '<div class="playlist-cover" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                               '<img src="' + (playlistDetail.coverImgUrl || playlistDetail.picUrl) + '" alt="' + playlistDetail.name + '">' +
                               '<button class="playlist-play-btn" onclick="event.stopPropagation(); playPlaylist(' + playlist.id + ')" title="播放歌单">▶</button>' +
                               '</div>' +
                               '<div class="playlist-info" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                               '<div class="playlist-title">' + playlistDetail.name + '</div>' +
                               '<div class="playlist-desc">' + (playlistDetail.description || playlist.desc) + '</div>' +
                               '<div class="playlist-stats">' +
                               '<span>' + playlistDetail.trackCount + '首歌曲</span>' +
                               '<span>' + formatPlayCount(playlistDetail.playCount) + '播放</span>' +
                               '</div>' +
                               '</div>' +
                               '<button class="playlist-add-playlist-btn" onclick="event.stopPropagation(); addPlaylistToPlaybackList(' + playlist.id + ', \'' + playlistDetail.name.replace(/'/g, "\\'") + '\')" title="添加到播放列表">📋 添加到播放列表</button>' +
                               '</div>';
                    }
                    return '';
                });
                
                const playlistElements = await Promise.all(playlistPromises);
                container.innerHTML = playlistElements.join('');
            } catch (error) {
                console.error('渲染相似推荐失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染圆形图标入口
        async function renderDragonBalls() {
            const container = document.getElementById('dragon-balls');
            if (!container) {
                console.error('找不到圆形图标入口容器');
                return;
            }
            
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                let balls = await getDragonBalls();
                console.log('圆形图标入口数据:', balls);
                
                // 如果API返回空数据，使用默认数据
                if (!balls || balls.length === 0) {
                    console.log('API返回空数据，使用默认圆形图标入口');
                    balls = [
                        { id: 'daily', name: '每日推荐', url: '', uiElement: { iconStr: '📅' } },
                        { id: 'playlist', name: '歌单', url: '', uiElement: { iconStr: '📋' } },
                        { id: 'rank', name: '排行榜', url: '', uiElement: { iconStr: '🏆' } },
                        { id: 'artist', name: '歌手', url: '', uiElement: { iconStr: '🎤' } },
                        { id: 'album', name: '专辑', url: '', uiElement: { iconStr: '💿' } },
                        { id: 'radio', name: '电台', url: '', uiElement: { iconStr: '📻' } },
                        { id: 'mv', name: 'MV', url: '', uiElement: { iconStr: '🎬' } },
                        { id: 'dj', name: '播客', url: '', uiElement: { iconStr: '🎙️' } }
                    ];
                }
                
                if (balls && balls.length > 0) {
                    const ballElements = balls.map(function(ball) {
                        const iconHtml = ball.iconUrl 
                            ? '<img src="' + ball.iconUrl + '" alt="' + ball.name + '">'
                            : '<span class="icon-placeholder">' + (ball.uiElement && ball.uiElement.iconStr ? ball.uiElement.iconStr : '🎵') + '</span>';
                        
                        const ballId = ball.id || ball.resourceId || ball.targetId || '';
                        const ballName = ball.name || (ball.uiElement && ball.uiElement.mainTitle) || '未知';
                        const ballUrl = ball.url || '';
                        
                        return '<div class="dragon-ball-item" onclick="handleDragonBallClick(' + ballId + ', \'' + ballName.replace(/'/g, "\\'") + '\', \'' + ballUrl + '\')">' +
                               '<div class="dragon-ball-icon">' + iconHtml + '</div>' +
                               '<div class="dragon-ball-name">' + ballName + '</div>' +
                               '</div>';
                    });
                    container.innerHTML = ballElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无圆形图标入口</div>';
                }
            } catch (error) {
                console.error('渲染圆形图标入口失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 渲染首页信息模块
        async function renderHomepageBlocks() {
            const container = document.getElementById('homepage-blocks');
            if (!container) {
                console.error('找不到首页信息模块容器');
                return;
            }
            
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                const blocks = await getHomepageBlocks();
                console.log('首页信息模块数据:', blocks);
                
                if (blocks && blocks.length > 0) {
                    let allItems = [];
                    
                    // 遍历每个block，提取其中的creatives
                    blocks.forEach(function(block) {
                        if (block.creatives && block.creatives.length > 0) {
                            block.creatives.forEach(function(creative) {
                                if (creative.resources && creative.resources.length > 0) {
                                    creative.resources.forEach(function(resource) {
                                        let name = '未知';
                                        let coverUrl = '';
                                        let description = '';
                                        
                                        // 提取名称
                                        if (resource.uiElement && resource.uiElement.mainTitle) {
                                            if (typeof resource.uiElement.mainTitle === 'string') {
                                                name = resource.uiElement.mainTitle;
                                            } else if (resource.uiElement.mainTitle.title) {
                                                name = resource.uiElement.mainTitle.title;
                                            }
                                        } else if (resource.name && typeof resource.name === 'string') {
                                            name = resource.name;
                                        }
                                        
                                        // 提取封面URL
                                        if (resource.uiElement && resource.uiElement.image) {
                                            if (typeof resource.uiElement.image === 'string') {
                                                coverUrl = resource.uiElement.image;
                                            } else if (resource.uiElement.image.imageUrl) {
                                                coverUrl = resource.uiElement.image.imageUrl;
                                            } else if (Array.isArray(resource.uiElement.image) && resource.uiElement.image.length > 0) {
                                                coverUrl = resource.uiElement.image[0];
                                            }
                                        } else if (resource.coverImgUrl && typeof resource.coverImgUrl === 'string') {
                                            coverUrl = resource.coverImgUrl;
                                        } else if (resource.picUrl && typeof resource.picUrl === 'string') {
                                            coverUrl = resource.picUrl;
                                        }
                                        
                                        // 提取描述
                                        if (resource.uiElement && resource.uiElement.subTitle) {
                                            if (typeof resource.uiElement.subTitle === 'string') {
                                                description = resource.uiElement.subTitle;
                                            } else if (resource.uiElement.subTitle.title) {
                                                description = resource.uiElement.subTitle.title;
                                            }
                                        } else if (resource.description && typeof resource.description === 'string') {
                                            description = resource.description;
                                        } else if (resource.copywriter && typeof resource.copywriter === 'string') {
                                            description = resource.copywriter;
                                        }
                                        
                                        allItems.push({
                                            id: resource.id || resource.resourceId || '',
                                            name: name,
                                            coverUrl: coverUrl,
                                            description: description
                                        });
                                    });
                                }
                            });
                        }
                    });
                    
                    console.log('提取的所有项目:', allItems);
                    
                    if (allItems.length > 0) {
                        console.log('开始渲染，第一个项目:', allItems[0]);
                        const blockElements = allItems.map(function(item) {
                            const blockId = item.id || '';
                            const blockName = item.name || '未知';
                            const coverUrl = item.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square';
                            const blockDesc = item.description || '精选推荐';
                            
                            // console.log('渲染项目:', blockId, blockName, coverUrl);
                            
                            return '<div class="homepage-block-item" onclick="handleHomepageBlockClick(' + blockId + ', \'' + blockName.replace(/'/g, "\\'") + '\')">' +
                                   '<div class="homepage-block-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + blockName + '">' +
                                   '</div>' +
                                   '<div class="homepage-block-info">' +
                                   '<div class="homepage-block-title">' + blockName + '</div>' +
                                   '<div class="homepage-block-desc">' + blockDesc + '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = blockElements.join('');
                    } else {
                        container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无首页信息模块</div>';
                    }
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无首页信息模块</div>';
                }
            } catch (error) {
                console.error('渲染首页信息模块失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 处理圆形图标入口点击
        function handleDragonBallClick(id, name, url) {
            console.log('点击圆形图标入口:', id, name, url);
            if (url) {
                window.location.href = url;
            } else {
                alert('功能开发中...');
            }
        }
        
        // 处理首页信息模块点击
        function handleHomepageBlockClick(id, name) {
            console.log('点击首页信息模块:', id, name);
            window.location.href = 'playlist-detail.jsp?id=' + id;
        }
        
        // 渲染云村星评馆
        async function renderStarPicks() {
            const container = document.getElementById('star-picks');
            if (!container) {
                console.error('找不到云村星评馆容器');
                return;
            }
            
            container.innerHTML = '<div style="text-align: center; padding: 20px;">加载中...</div>';
            
            try {
                const picks = await getStarPicks();
                // console.log('云村星评馆数据:', picks);
                
                if (picks && picks.length > 0) {
                    // console.log('第一个星评项目:', picks[0]);
                    // console.log('第一个星评的resources:', picks[0].resources);
                    const pickElements = picks.map(function(pick) {
                        const pickId = pick.resourceId || pick.id || pick.creativeId || '';
                        let pickTitle = '未知';
                        let pickContent = '';
                        let pickCover = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20review%2C%20high%20quality&image_size=square';
                        let authorName = '未知用户';
                        let authorAvatar = '';
                        let likesCount = 0;
                        
                        // console.log('处理星评:', pick);
                        
                        // 从uiElement提取数据
                        if (pick.uiElement) {
                            const ui = pick.uiElement;
                            
                            // 提取标题
                            if (ui.mainTitle) {
                                if (typeof ui.mainTitle === 'string') {
                                    pickTitle = ui.mainTitle;
                                } else if (ui.mainTitle.title && typeof ui.mainTitle.title === 'string') {
                                    pickTitle = ui.mainTitle.title;
                                }
                            }
                            
                            // 提取内容
                            if (ui.subTitle) {
                                if (typeof ui.subTitle === 'string') {
                                    pickContent = ui.subTitle;
                                } else if (ui.subTitle.title && typeof ui.subTitle.title === 'string') {
                                    pickContent = ui.subTitle.title;
                                }
                            }
                            
                            // 提取封面
                            if (ui.image) {
                                if (typeof ui.image === 'string') {
                                    pickCover = ui.image;
                                } else if (ui.image.imageUrl && typeof ui.image.imageUrl === 'string') {
                                    pickCover = ui.image.imageUrl;
                                }
                            }
                            
                            // 提取作者信息
                            if (ui.creator) {
                                if (ui.creator.nickname && typeof ui.creator.nickname === 'string') {
                                    authorName = ui.creator.nickname;
                                }
                                if (ui.creator.avatarUrl && typeof ui.creator.avatarUrl === 'string') {
                                    authorAvatar = ui.creator.avatarUrl;
                                }
                            }
                            
                            // 提取点赞数
                            if (typeof ui.likedCount === 'number') {
                                likesCount = ui.likedCount;
                            }
                        }
                        
                        // 从resources提取数据
                        if (pick.resources && pick.resources.length > 0) {
                            const resource = pick.resources[0];
                            console.log('resource对象:', resource);
                            
                            // 提取标题
                            if (resource.uiElement && resource.uiElement.mainTitle) {
                                if (typeof resource.uiElement.mainTitle === 'string') {
                                    pickTitle = resource.uiElement.mainTitle;
                                } else if (resource.uiElement.mainTitle.title && typeof resource.uiElement.mainTitle.title === 'string') {
                                    pickTitle = resource.uiElement.mainTitle.title;
                                }
                            }
                            
                            // 提取封面
                            if (resource.resourceExtInfo && resource.resourceExtInfo.songData && resource.resourceExtInfo.songData.album) {
                                if (resource.resourceExtInfo.songData.album.picUrl) {
                                    pickCover = resource.resourceExtInfo.songData.album.picUrl;
                                } else if (resource.resourceExtInfo.songData.album.coverUrl) {
                                    pickCover = resource.resourceExtInfo.songData.album.coverUrl;
                                }
                            }
                            
                            // 提取作者信息
                            if (resource.resourceExtInfo && resource.resourceExtInfo.users && resource.resourceExtInfo.users.length > 0) {
                                const user = resource.resourceExtInfo.users[0];
                                if (user.nickname) {
                                    authorName = user.nickname;
                                }
                                if (user.avatarUrl) {
                                    authorAvatar = user.avatarUrl;
                                }
                            }
                            
                            // 提取点赞数
                            if (typeof resource.likedCount === 'number') {
                                likesCount = resource.likedCount;
                            }
                        }
                        
                        // console.log('渲染星评:', pickId, pickTitle, pickCover, authorName, likesCount);
                        
                        return '<div class="star-pick-item" onclick="handleStarPickClick(' + pickId + ')">' +
                               '<div class="star-pick-cover">' +
                               '<img src="' + pickCover + '" alt="' + pickTitle + '">' +
                               '</div>' +
                               '<div class="star-pick-info">' +
                               '<div class="star-pick-title">' + pickTitle + '</div>' +
                               '<div class="star-pick-content">' + pickContent + '</div>' +
                               '<div class="star-pick-meta">' +
                               '<div class="star-pick-author">' +
                               (authorAvatar ? '<img src="' + authorAvatar + '" alt="' + authorName + '">' : '') +
                               '<span>' + authorName + '</span>' +
                               '</div>' +
                               '<div class="star-pick-likes">' +
                               '<span>👍</span>' +
                               '<span>' + formatPlayCount(likesCount) + '</span>' +
                               '</div>' +
                               '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    container.innerHTML = pickElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无云村星评馆</div>';
                }
            } catch (error) {
                console.error('渲染云村星评馆失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败，请刷新重试</div>';
            }
        }
        
        // 处理云村星评馆点击
        function handleStarPickClick(id) {
            console.log('点击云村星评馆:', id);
            alert('功能开发中...');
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
        
        // 播放歌单
        async function playPlaylist(playlistId) {
            try {
                const songs = await getPlaylistSongs(playlistId, 100);
                if (songs.length > 0) {
                    // 将歌曲转换为播放器需要的格式
                    const playlistSongs = songs.map(function(song) {
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || '');
                        return {
                            id: song.id,
                            name: song.name,
                            artists: song.ar.map(ar => ar.name).join(' / '),
                            ar: song.ar,
                            al: song.al || null,
                            coverUrl: coverUrl,
                            duration: song.dt || 0
                        };
                    });
                    
                    // 批量添加到播放列表
                    if (typeof addMultipleToPlaylist === 'function') {
                        addMultipleToPlaylist(playlistSongs);
                    } else {
                        console.error('addMultipleToPlaylist 函数未定义');
                    }
                    
                    // 播放第一首歌曲
                    if (typeof playSongInPlayer === 'function') {
                        playSongInPlayer(playlistSongs[0]);
                    }
                    
                    // 显示播放提示
                    showPlayToast(`开始播放歌单，共 ${playlistSongs.length} 首歌曲`);
                } else {
                    alert('该歌单暂无歌曲');
                }
            } catch (error) {
                console.error('播放歌单失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 从推荐新音乐播放歌曲
        async function playSongFromNewSongs(songId, songName, artistName, coverUrl) {
            try {
                const song = {
                    id: songId,
                    name: songName,
                    artists: artistName,
                    ar: [{ name: artistName }],
                    al: coverUrl ? { picUrl: coverUrl } : null,
                    coverUrl: coverUrl
                };
                
                if (typeof playSongInPlayer === 'function') {
                    await playSongInPlayer(song);
                    showPlayToast(`正在播放: ${songName}`);
                } else {
                    console.error('playSongInPlayer 函数未定义');
                }
            } catch (error) {
                console.error('播放歌曲失败:', error);
                showPlayToast('播放失败，请稍后重试');
            }
        }
        
        // 从推荐新音乐添加歌曲到播放列表
        function addSongFromNewSongsToPlaylist(songId, songName, artistName, coverUrl) {
            try {
                const song = {
                    id: songId,
                    name: songName,
                    artists: artistName,
                    ar: [{ name: artistName }],
                    al: coverUrl ? { picUrl: coverUrl } : null,
                    coverUrl: coverUrl,
                    duration: 0
                };
                
                if (typeof addToPlaylist === 'function') {
                    const added = addToPlaylist(song);
                    if (added) {
                        showPlayToast('已添加到播放列表');
                    } else {
                        showPlayToast('歌曲已在播放列表中');
                    }
                } else {
                    console.error('addToPlaylist 函数未定义');
                }
            } catch (error) {
                console.error('添加到播放列表失败:', error);
                showPlayToast('添加失败，请稍后重试');
            }
        }
        
        // 添加歌单到播放列表（不播放）
        async function addPlaylistToPlaybackList(playlistId, playlistName) {
            try {
                const songs = await getPlaylistSongs(playlistId, 100);
                if (songs.length > 0) {
                    const playlistSongs = songs.map(function(song) {
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || '');
                        return {
                            id: song.id,
                            name: song.name,
                            artists: song.ar.map(ar => ar.name).join(' / '),
                            ar: song.ar,
                            al: song.al || null,
                            coverUrl: coverUrl,
                            duration: song.dt || 0
                        };
                    });
                    
                    if (typeof addMultipleToPlaylist === 'function') {
                        addMultipleToPlaylist(playlistSongs);
                        showPlayToast(`已将歌单 "${playlistName}" 的 ${playlistSongs.length} 首歌曲添加到播放列表`);
                    } else {
                        console.error('addMultipleToPlaylist 函数未定义');
                    }
                } else {
                    showPlayToast('该歌单暂无歌曲');
                }
            } catch (error) {
                console.error('添加歌单到播放列表失败:', error);
                showPlayToast('添加失败，请稍后重试');
            }
        }
        
        // 添加电台节目到播放列表
        async function addRadioStationToPlaylist(stationId, stationName) {
            try {
                const response = await fetch('http://localhost:3000/dj/program/detail?id=' + stationId);
                const data = await response.json();
                
                if (data.code === 200 && data.program) {
                    const program = data.program;
                    const song = {
                        id: program.id,
                        name: program.name,
                        artists: program.dj ? program.dj.nickname : '未知主播',
                        ar: program.dj ? [{ name: program.dj.nickname }] : [{ name: '未知主播' }],
                        al: program.coverUrl ? { picUrl: program.coverUrl } : null,
                        coverUrl: program.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20radio%20cover%2C%20high%20quality&image_size=square',
                        duration: program.duration || 0
                    };
                    
                    if (typeof addToPlaylist === 'function') {
                        const added = addToPlaylist(song);
                        if (added) {
                            showPlayToast(`已添加电台节目 "${program.name}" 到播放列表`);
                        } else {
                            showPlayToast('该节目已在播放列表中');
                        }
                    } else {
                        console.error('addToPlaylist 函数未定义');
                    }
                } else {
                    showPlayToast('无法获取电台节目信息');
                }
            } catch (error) {
                console.error('添加电台到播放列表失败:', error);
                showPlayToast('添加失败，请稍后重试');
            }
        }
        
        // 播放单曲
        async function playSong(songId, songName = '', artistName = '', coverUrl = '') {
            try {
                const songUrl = await getSongUrl(songId);
                if (songUrl) {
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
                    if (coverUrl) {
                        playerCover.src = coverUrl;
                    } else {
                        // 使用默认封面
                        playerCover.src = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square';
                    }
                    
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
                    window.playerState.isPlaying = true;
                } else {
                    alert('无法获取歌曲播放链接');
                }
            } catch (error) {
                // 忽略播放中断错误，这是正常的当用户快速切换歌曲时
                if (error.name !== 'AbortError') {
                    console.error('播放歌曲失败:', error);
                    alert('播放失败，请检查网络连接');
                }
            }
        }
        
        // 播放歌曲并跳转到歌曲详情页
        async function playAndNavigateToSongDetail(songId, songName = '', artistName = '', coverUrl = '') {
            try {
                // 先播放歌曲
                await playSong(songId, songName, artistName, coverUrl);
                // 然后跳转到歌曲详情页
                window.location.href = 'song-detail.jsp?id=' + songId;
            } catch (error) {
                // 即使播放失败，也跳转到详情页
                console.error('播放并跳转到详情页失败:', error);
                window.location.href = 'song-detail.jsp?id=' + songId;
            }
        }
        
        // 播放电台
        async function playRadioStation(stationId, stationName = '') {
            try {
                const response = await fetch('http://localhost:3000/dj/program/detail?id=' + stationId);
                const data = await response.json();
                
                if (data.code === 200 && data.program) {
                    const program = data.program;
                    if (program.mainSong && program.mainSong.id) {
                        const song = {
                            id: program.mainSong.id,
                            name: program.name,
                            ar: program.dj ? [{ name: program.dj.nickname }] : [{ name: '未知主播' }],
                            al: {
                                picUrl: program.coverUrl || '',
                                name: stationName || '电台节目'
                            }
                        };
                        
                        if (typeof playSongInPlayer === 'function') {
                            await playSongInPlayer(song);
                        } else {
                            console.error('playSongInPlayer 函数未定义');
                            alert('播放器未初始化');
                        }
                    } else {
                        alert('无法获取电台节目歌曲信息');
                    }
                } else {
                    alert('无法获取电台节目详情');
                }
            } catch (error) {
                console.error('播放电台失败:', error);
                alert('播放电台失败，请检查网络连接');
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
                z-index: 1000;
                font-size: 14px;
                max-width: 300px;
                word-wrap: break-word;
            `;
            toast.textContent = message;
            document.body.appendChild(toast);
            
            setTimeout(() => {
                document.body.removeChild(toast);
            }, 3000);
        }
        
        // 轮播图功能初始化
        function initCarousel() {
            renderCarousel();
        }
        
        // 获取歌曲播放URL
        async function getSongUrl(songId) {
            try {
                // 首先尝试新版接口
                const response = await fetch('http://localhost:3000/song/url/v1?id=' + songId + '&level=exhigh&randomCNIP=true');
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0 && data.data[0].url) {
                    return data.data[0].url;
                } else {
                    console.error('新版接口获取歌曲URL失败:', data);
                    // 尝试旧版接口作为备选
                    const response2 = await fetch('http://localhost:3000/song/url?id=' + songId + '&randomCNIP=true');
                    const data2 = await response2.json();
                    
                    if (data2.code === 200 && data2.data && data2.data.length > 0 && data2.data[0].url) {
                        return data2.data[0].url;
                    } else {
                        console.error('旧版接口获取歌曲URL失败:', data2);
                        return null;
                    }
                }
            } catch (error) {
                console.error('网络错误:', error);
                return null;
            }
        }
        
        // 获取歌单详情
        async function getPlaylistDetail(playlistId) {
            try {
                const response = await fetch('http://localhost:3000/playlist/detail?id=' + playlistId);
                const data = await response.json();
                
                if (data.code === 200 && data.playlist) {
                    return data.playlist;
                } else {
                    console.error('获取歌单详情失败:', data);
                    return null;
                }
            } catch (error) {
                console.error('网络错误:', error);
                return null;
            }
        }
        
        // 获取歌单所有歌曲
        async function getPlaylistSongs(playlistId, limit = 10) {
            try {
                const response = await fetch('http://localhost:3000/playlist/track/all?id=' + playlistId + '&limit=' + limit);
                const data = await response.json();
                
                if (data.code === 200 && data.songs) {
                    return data.songs;
                } else {
                    console.error('获取歌单歌曲失败:', data);
                    return [];
                }
            } catch (error) {
                console.error('网络错误:', error);
                return [];
            }
        }
        
        // 播放控制功能
        function initPlayer() {
            // 获取播放器元素
            const playBtn = document.querySelector('.player-btn.play');
            const prevBtn = document.querySelector('.player-btn:nth-child(1)');
            const nextBtn = document.querySelector('.player-btn:nth-child(3)');
            const progressBar = document.querySelector('.progress-bar');
            const progressFill = document.querySelector('.progress-fill');
            const volumeBar = document.querySelector('.volume-bar');
            const volumeFill = document.querySelector('.volume-fill');
            const currentTimeEl = document.querySelector('.player-time:nth-child(1)');
            const totalTimeEl = document.querySelector('.player-time:nth-child(3)');
            const volumeBtn = document.querySelector('.player-volume .player-btn');
            
            // 使用页面中的音频元素
            const audio = document.getElementById('audio-player');
            
            // 初始化播放器状态
            window.playerState = {
                isPlaying: false,
                currentVolume: 0.6,
                currentSongId: '33894312'
            };
            
            // 初始化音频对象
            // audio.volume = window.playerState.currentVolume;
            
            // 初始化时间显示
            currentTimeEl.textContent = '00:00';
            totalTimeEl.textContent = '00:00';
            
            // 播放/暂停切换
            playBtn.addEventListener('click', async function() {
                if (window.playerState.isPlaying) {
                    // 暂停播放
                    audio.pause();
                    this.classList.remove('playing');
                    this.textContent = '▶';
                    window.playerState.isPlaying = false;
                } else {
                    // 开始播放
                    try {
                        const songUrl = await getSongUrl(window.playerState.currentSongId);
                        if (songUrl) {
                            audio.src = songUrl;
                            await audio.play();
                            this.classList.add('playing');
                            this.textContent = '⏸';
                            window.playerState.isPlaying = true;
                        } else {
                            alert('无法获取歌曲播放链接');
                        }
                    } catch (error) {
                        console.error('播放失败:', error);
                        alert('播放失败，请检查网络连接或歌曲链接');
                    }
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
                window.playerState.isPlaying = false;
                audio.currentTime = 0;
                
                // 重置时间显示
                currentTimeEl.textContent = '00:00';
                totalTimeEl.textContent = '00:00';
                progressFill.style.width = '0%';
            });
            
            // 进度条点击
            progressBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const percent = (e.clientX - rect.left) / rect.width;
                const duration = audio.duration || 0;
                
                if (duration > 0) {
                    audio.currentTime = percent * duration;
                    progressFill.style.width = percent * 100 + '%';
                }
            });
            
            // 音量条点击
            volumeBar.addEventListener('click', function(e) {
                const rect = this.getBoundingClientRect();
                const percent = (e.clientX - rect.left) / rect.width;
                
                audio.volume = Math.max(0, Math.min(1, percent));
                volumeFill.style.width = percent * 100 + '%';
                window.playerState.currentVolume = audio.volume;
                
                // 更新音量图标
                updateVolumeIcon();
            });
            
            // 音量按钮点击
            volumeBtn.addEventListener('click', function() {
                if (audio.volume > 0) {
                    audio.volume = 0;
                    volumeFill.style.width = '0%';
                } else {
                    audio.volume = window.playerState.currentVolume;
                    volumeFill.style.width = window.playerState.currentVolume * 100 + '%';
                }
                updateVolumeIcon();
            });
            
            // 上一首按钮
            prevBtn.addEventListener('click', function() {
                // 这里可以添加切换上一首的逻辑
                console.log('切换到上一首');
            });
            
            // 下一首按钮
            nextBtn.addEventListener('click', function() {
                // 这里可以添加切换下一首的逻辑
                console.log('切换到下一首');
            });
            
            // 格式化时间
            function formatTime(seconds) {
                if (!seconds || isNaN(seconds)) return '00:00';
                
                const mins = Math.floor(seconds / 60);
                const secs = Math.floor(seconds % 60);
                return (mins < 10 ? '0' + mins : mins) + ':' + (secs < 10 ? '0' + secs : secs);
            }
            
            // 更新音量图标
            function updateVolumeIcon() {
                if (audio.volume === 0) {
                    volumeBtn.textContent = '🔇';
                } else if (audio.volume < 0.3) {
                    volumeBtn.textContent = '🔈';
                } else if (audio.volume < 0.7) {
                    volumeBtn.textContent = '🔉';
                } else {
                    volumeBtn.textContent = '🔊';
                }
            }
            
            // 初始化音量图标
            updateVolumeIcon();
        }
        
        // 搜索功能
        function initSearch() {
            const searchInput = document.querySelector('.search-input');
            
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    const keyword = this.value.trim();
                    if (keyword) {
                        // 跳转到搜索结果页面
                        window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent(keyword) + '&type=1&page=1';
                    }
                }
            });
        }
        
        // 搜索音乐（修改为跳转到搜索结果页面）
        async function searchMusic(keyword) {
            // 跳转到搜索结果页面
            window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent(keyword) + '&type=1&page=1';
        }
        
        // 渲染最新专辑
        async function renderNewestAlbums() {
            const container = document.getElementById('newest-albums');
            
            if (!container) return;
            
            container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">加载中...</div>';
            
            try {
                const response = await fetch('http://localhost:3000/album/newest');
                const data = await response.json();
                
                if (data.code === 200 && data.albums && data.albums.length > 0) {
                    const albums = data.albums.slice(0, 10); // 只显示前10个
                    
                    const albumElements = albums.map(function(album) {
                        const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                         album.album_id || album.product_id || album.resource_id ||
                                         album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                         album.albumID || album.productID || album.resourceID || '';
                        
                        if (!albumId) {
                            console.warn('首页专辑ID不存在，跳过:', album);
                            return '';
                        }
                        
                        const coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                        const artistName = album.artists && album.artists.length > 0 ? album.artists.map(ar => ar.name).join(' / ') : '未知歌手';
                        const albumName = album.name || album.albumName || '未知专辑';
                        
                        return '<div class="album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                               '<div class="album-cover">' +
                               '<img src="' + coverUrl + '" alt="' + albumName + '">' +
                               '<button class="album-play-btn" onclick="event.stopPropagation(); playAlbum(' + albumId + ', \'' + albumName.replace(/'/g, "\\'") + '\')" title="播放专辑">▶</button>' +
                               '</div>' +
                               '<div class="album-info">' +
                               '<div class="album-name">' + albumName + '</div>' +
                               '<div class="album-artist">' + artistName + '</div>' +
                               '</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = albumElements.filter(el => el !== '').join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">暂无专辑</div>';
                }
            } catch (error) {
                console.error('获取最新专辑失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">加载失败，请稍后重试</div>';
            }
        }
        
        // 播放专辑
        async function playAlbum(albumId, albumName) {
            try {
                const response = await fetch('http://localhost:3000/album?id=' + albumId);
                const data = await response.json();
                
                if (data.code === 200 && data.songs && data.songs.length > 0) {
                    const songs = data.songs.map(function(song) {
                        const coverUrl = song.al && song.al.picUrl ? song.al.picUrl : (song.coverImgUrl || song.picUrl || '');
                        return {
                            id: song.id,
                            name: song.name,
                            artists: song.ar.map(ar => ar.name).join(' / '),
                            ar: song.ar,
                            al: song.al || null,
                            coverUrl: coverUrl,
                            duration: song.dt || 0
                        };
                    });
                    
                    if (typeof addMultipleToPlaylist === 'function') {
                        addMultipleToPlaylist(songs);
                    } else {
                        console.error('addMultipleToPlaylist 函数未定义');
                    }
                    
                    if (typeof playSongInPlayer === 'function') {
                        playSongInPlayer(songs[0]);
                    }
                    
                    alert('开始播放专辑 "' + albumName + '"，共 ' + songs.length + ' 首歌曲');
                } else {
                    alert('该专辑暂无歌曲');
                }
            } catch (error) {
                console.error('播放专辑失败:', error);
                alert('播放失败，请稍后重试');
            }
        }
        
        // 导航菜单点击
        function initNavigation() {
            const navLinks = document.querySelectorAll('.nav-link');
            
            navLinks.forEach(link => {
                link.addEventListener('click', function(e) {
                    e.preventDefault();
                    
                    // 移除所有激活状态
                    navLinks.forEach(item => item.classList.remove('active'));
                    // 添加当前激活状态
                    this.classList.add('active');
                });
            });
        }
        
        // 响应式菜单
        function initResponsiveMenu() {
            const menuToggle = document.createElement('button');
            menuToggle.className = 'menu-toggle';
            menuToggle.style.cssText = `
                position: fixed;
                top: 16px;
                left: 16px;
                background: white;
                border: 1px solid #e5e7eb;
                border-radius: 4px;
                padding: 8px;
                cursor: pointer;
                z-index: 100;
                display: none;
            `;
            menuToggle.innerHTML = '☰';
            
            document.body.appendChild(menuToggle);
            
            const sidebar = document.querySelector('.sidebar');
            
            menuToggle.addEventListener('click', function() {
                sidebar.classList.toggle('open');
            });
            
            // 检测屏幕尺寸
            function checkScreenSize() {
                if (window.innerWidth <= 480) {
                    menuToggle.style.display = 'block';
                } else {
                    menuToggle.style.display = 'none';
                    sidebar.classList.remove('open');
                }
            }
            
            window.addEventListener('resize', checkScreenSize);
            checkScreenSize();
        }
        
        // 初始化所有功能
        function initApp() {
            renderRecommendedPlaylists();
            renderNewSongs();
            renderSimilarPlaylists();
            renderDragonBalls();
            renderHomepageBlocks();
            renderStarPicks();
            initCarousel();
            initPlayer();
            initSearch();
            initNavigation();
            initResponsiveMenu();
            
            console.log('Vibe Music 应用初始化完成');
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            console.log('DOM加载完成，开始初始化');
            renderRecommendedPlaylists();
            renderTopSongs();
            renderNewSongs();
            renderNewestAlbums();
            renderRadioStations();
            renderSimilarPlaylists();
            renderDragonBalls();
            renderHomepageBlocks();
            renderStarPicks();
            initSearch();
            initCarousel();
            initPlayer();
            initNewSongTabs();
            console.log('Vibe Music 应用初始化完成');
        });
        
        // 初始化新歌速递标签切换
        function initNewSongTabs() {
            const tabs = document.querySelectorAll('#newSongTabs .tab-btn');
            console.log('找到标签按钮数量:', tabs.length);
            
            tabs.forEach(function(tab) {
                tab.addEventListener('click', function(e) {
                    console.log('标签被点击:', this.getAttribute('data-type'));
                    e.preventDefault();
                    tabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    const type = this.getAttribute('data-type');
                    renderTopSongs(parseInt(type));
                });
            });
        }
        
        // 切换新歌速递标签（onclick方式）
        function switchNewSongTab(btn, type) {
            console.log('switchNewSongTab 被调用, type:', type);
            const tabs = document.querySelectorAll('#newSongTabs .tab-btn');
            tabs.forEach(t => t.classList.remove('active'));
            btn.classList.add('active');
            renderTopSongs(type);
        }
        
        // 测试API连接
        async function testApiConnection() {
            try {
                const response = await fetch('http://localhost:3000/search?keywords=周杰伦&limit=5');
                const data = await response.json();
                
                if (data.code === 200) {
                    console.log('API连接成功:', data.result.songs.length, '首歌曲');
                } else {
                    console.warn('API连接失败:', data.msg);
                }
            } catch (error) {
                console.error('API连接错误:', error);
            }
        }
        
        // 测试API连接
        setTimeout(testApiConnection, 1000);
