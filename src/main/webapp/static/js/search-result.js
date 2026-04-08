// 提前定义点击处理函数，避免 HTML 中 onclick 找不到函数
        function switchTab(type) {
            // 更新标签状态
            document.querySelectorAll('.search-tab').forEach(function(tab) {
                tab.classList.remove('active');
            });
            if (event && event.target) {
                event.target.classList.add('active');
            }
            
            // 执行搜索
            var keyword = document.getElementById('search-input');
            if (keyword && keyword.value.trim()) {
                searchMusic(keyword.value.trim(), type, 1);
            }
        }
        
        function performSearch() {
            var keyword = document.getElementById('search-input');
            if (keyword && keyword.value.trim()) {
                window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent(keyword.value.trim()) + '&type=1&page=1';
            }
        }

        // 添加歌曲到播放列表
        function addSongToPlaylist(btn) {
            const songData = btn.getAttribute('data-song');
            if (!songData) {
                console.error('歌曲数据为空');
                return;
            }

            try {
                const song = JSON.parse(songData);

                // 构建符合播放列表格式的歌曲对象
                const songForPlaylist = {
                    id: song.id,
                    name: song.name,
                    ar: song.ar || song.artists,
                    al: song.al || song.album,
                    dt: song.dt || song.duration,
                    coverUrl: (song.al && song.al.picUrl) || (song.album && song.album.picUrl) || ''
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
            } catch (error) {
                console.error('解析歌曲数据失败:', error);
                showToast('添加失败，请重试', 'error');
            }
        }

        // 从列表直接播放歌曲
        function playSongFromList(btn) {
            const songData = btn.getAttribute('data-song');
            if (!songData) {
                console.error('歌曲数据为空');
                return;
            }

            try {
                const song = JSON.parse(songData);
                console.log('[Search] 从列表播放歌曲:', song.name);
                console.log('[Search] 原始歌曲数据:', song);

                // 【修复】构建符合播放器格式的歌曲对象，确保所有字段都正确映射
                const songForPlayer = {
                    id: song.id,
                    name: song.name,
                    // 兼容两种数据结构：ar/artists 和 al/album
                    ar: song.ar || song.artists || [],
                    al: song.al || song.album || {},
                    dt: song.dt || song.duration || 0,
                    // 封面URL从多个可能的位置获取
                    coverUrl: (song.al && song.al.picUrl) || 
                              (song.album && song.album.picUrl) || 
                              (song.artists && song.artists[0] && song.artists[0].img1v1Url) || 
                              ''
                };

                console.log('[Search] 构建的播放歌曲对象:', songForPlayer);

                // 调用 common.js 中的 playSongInPlayer 函数
                if (typeof playSongInPlayer === 'function') {
                    playSongInPlayer(songForPlayer);
                    showToast('开始播放: ' + song.name, 'success');
                } else {
                    console.error('playSongInPlayer 函数未找到，请确保 common.js 已加载');
                    showToast('播放失败，请刷新页面重试', 'error');
                }
            } catch (error) {
                console.error('解析歌曲数据失败:', error);
                showToast('播放失败，请重试', 'error');
            }
        }

        // 获取URL参数
        function getUrlParam(name) {
            const urlParams = new URLSearchParams(window.location.search);
            return urlParams.get(name);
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
        
        // 格式化时长
        function formatDuration(milliseconds) {
            const seconds = Math.floor(milliseconds / 1000);
            const minutes = Math.floor(seconds / 60);
            const remainingSeconds = seconds % 60;
            return minutes + ':' + remainingSeconds.toString().padStart(2, '0');
        }
        
        // 全局变量
        let currentKeywords = getUrlParam('keywords') || '';
        let currentType = parseInt(getUrlParam('type') || '1');
        let currentPage = parseInt(getUrlParam('page') || '1');
        
        // 页面加载完成后执行
        window.onload = function() {
            // 初始化搜索框
            const searchInput = document.getElementById('search-input');
            if (currentKeywords) {
                searchInput.value = currentKeywords;
                // 执行搜索
                searchMusic(currentKeywords, currentType, currentPage);
            }
            
            // 搜索框事件
            searchInput.addEventListener('input', function() {
                const keyword = this.value.trim();
                if (keyword) {
                    showSearchSuggestions(keyword);
                } else {
                    hideSearchSuggestions();
                }
            });
            
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    performSearch();
                }
            });
            
            // 点击页面其他地方隐藏搜索建议
            document.addEventListener('click', function(e) {
                if (!e.target.closest('.search-form')) {
                    hideSearchSuggestions();
                }
            });
            
            // 加载热门搜索
            loadHotSearches();
        };
        
        // 获取歌曲封面URL（兼容不同API数据结构）
        function getCoverUrl(song) {
            // 1. 尝试从歌单详情结构的 al 字段拿
            if (song.al && song.al.picUrl) {
                return song.al.picUrl;
            }
            
            // 2. 尝试从搜索结构的 album 字段拿 picUrl
            if (song.album && song.album.picUrl) {
                return song.album.picUrl;
            }
            
            // 3. 【重点修复】/search 接口只返回 album.picId，没有 picUrl
            // 使用歌手的 img1v1Url 作为封面（这是网易云官方推荐的做法）
            if (song.artists && song.artists[0] && song.artists[0].img1v1Url) {
                return song.artists[0].img1v1Url;
            }
            
            // 4. 尝试从 ar 字段拿歌手图片
            if (song.ar && song.ar[0] && song.ar[0].img1v1Url) {
                return song.ar[0].img1v1Url;
            }
            
            // 5. 兜底：网易云默认封面
            return 'https://p3.music.126.net/UeTuwE7pvjBpypWLudqukA==/3132508627578625.jpg';
        }
        
        // 统一搜索入口：确保所有请求都经过 Java 后端（为了使用 Cookie 和 realIP）
        async function searchMusic(keyword, type, page) {
            const container = document.getElementById('search-results');
            const searchInfo = document.getElementById('search-info');

            // 设置默认值
            page = page || 1;
            type = type || 1;  // 默认搜索单曲

            // 将点击传来的 'lyric' 映射为网易云标准代码 1006
            const apiType = (type === 'lyric') ? 1006 : type;

            container.innerHTML = '<div style="text-align: center; padding: 40px;"><div class="loading-spinner"></div>搜索中...</div>';

            // 如果是 1014 (视频)，依然走你写好的 B站 逻辑
            if (type == 1014) {
                searchBilibiliVideos(keyword, page);
                return;
            }

            try {
                const limit = 30;
                const offset = (page - 1) * limit;

                // 【关键修复】：一律请求 Java 后端接口，并带上 Cookie
                const neteaseCookie = localStorage.getItem('netease_cookie') || '';
                const url = '/api/netease/search?keywords=' + encodeURIComponent(keyword) + '&type=' + apiType + '&limit=' + limit + '&offset=' + offset;

                console.log(">>> 发起请求:", url);
                const response = await fetch(url, {
                    headers: {
                        'Cookie': neteaseCookie
                    }
                });
                const resData = await response.json();

                console.log(">>> 原始响应:", resData);

                // 【层级适配】：Java后端返回的是 {code, message, data: {result: {...}}}
                let searchResult;
                if (resData.data && resData.data.result) {
                    // 标准格式：{code, message, data: {result: {...}}}
                    searchResult = resData.data.result;
                } else if (resData.data) {
                    // 可能直接是 data: {...}
                    searchResult = resData.data.result || resData.data;
                } else if (resData.result) {
                    // 直接返回 result
                    searchResult = resData.result;
                } else {
                    searchResult = resData;
                }

                console.log(">>> 解析后的结果:", searchResult);
                
                // 【调试】打印第一首歌曲的完整数据结构
                if (searchResult.songs && searchResult.songs.length > 0) {
                    console.log(">>> 第一首歌曲数据结构:", JSON.stringify(searchResult.songs[0], null, 2));
                }

                if (resData.code === 200) {
                    // 更新搜索信息
                    if (apiType === 1006) {
                        searchInfo.innerHTML = '搜索 "<strong>' + keyword + '</strong>" 的歌词匹配结果';
                    } else {
                        searchInfo.innerHTML = '搜索 "<strong>' + keyword + '</strong>"，找到相关结果';
                    }

                    // 如果是歌词搜索，调用专门的渲染函数
                    if (apiType === 1006) {
                        renderLyricSearchResults(searchResult, keyword);
                    } else {
                        renderSearchResults(searchResult, type, keyword, page);
                    }
                } else {
                    throw new Error("API 返回错误代码: " + resData.code);
                }
            } catch (error) {
                console.error('搜索失败:', error);
                container.innerHTML = '<div class="no-results"><h3>搜索失败</h3><p>请检查网络或重新登录后重试</p></div>';
            }
        }
        
        // 渲染歌词搜索结果
        function renderLyricResults(data, keyword) {
            const container = document.getElementById('search-results');
            
            let html = '';
            
            // 显示歌曲匹配结果
            if (data.songs && data.songs.length > 0) {
                html += '<div class="lyric-section">';
                html += '<h3 class="section-title">🎵 相关歌曲 (' + data.songs.length + ')</h3>';
                html += '<div class="lyric-song-list">';
                
                data.songs.forEach(function(song, index) {
                    const songName = song.name || '未知歌曲';
                    // 【修复】兼容 /search 接口返回的 artists 和 album 字段
                    const artists = song.ar ? song.ar.map(function(a) { return a.name; }).join('/') : 
                                   (song.artists ? song.artists.map(function(a) { return a.name; }).join('/') : '未知歌手');
                    const album = song.al ? song.al.name : 
                                 (song.album ? song.album.name : '未知专辑');
                    // 【修复】使用 getCoverUrl 函数获取封面
                    const coverUrl = getCoverUrl(song) + '?param=100y100';
                    
                    html += '<div class="lyric-song-item" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                           '<div class="lyric-song-cover">' +
                           '<img src="' + coverUrl + '" alt="' + songName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                           '</div>' +
                           '<div class="lyric-song-info">' +
                           '<div class="lyric-song-name">' + highlightKeyword(songName, keyword) + '</div>' +
                           '<div class="lyric-song-artist">' + artists + ' - ' + album + '</div>' +
                           '</div>' +
                           '</div>';
                });
                
                html += '</div></div>';
            }
            
            // 显示艺术家匹配
            if (data.artists && data.artists.length > 0) {
                html += '<div class="lyric-section">';
                html += '<h3 class="section-title">🎤 相关歌手 (' + data.artists.length + ')</h3>';
                html += '<div class="lyric-artist-list">';
                
                data.artists.forEach(function(artist) {
                    const artistName = artist.name || '未知歌手';
                    const picUrl = artist.picUrl ? artist.picUrl + '?param=100y100' : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square';
                    
                    html += '<div class="lyric-artist-item" onclick="window.location.href=\'artist-detail.jsp?id=' + artist.id + '\'">' +
                           '<div class="lyric-artist-avatar">' +
                           '<img src="' + picUrl + '" alt="' + artistName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                           '</div>' +
                           '<div class="lyric-artist-name">' + highlightKeyword(artistName, keyword) + '</div>' +
                           '</div>';
                });
                
                html += '</div></div>';
            }
            
            // 显示专辑匹配
            if (data.albums && data.albums.length > 0) {
                html += '<div class="lyric-section">';
                html += '<h3 class="section-title">💿 相关专辑 (' + data.albums.length + ')</h3>';
                html += '<div class="lyric-song-list">';
                
                data.albums.forEach(function(album) {
                    const albumName = album.name || '未知专辑';
                    const artist = album.artist ? album.artist.name : '未知歌手';
                    const picUrl = album.picUrl ? album.picUrl + '?param=100y100' : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square';
                    
                    html += '<div class="lyric-song-item" onclick="window.location.href=\'album-detail.jsp?id=' + album.id + '\'">' +
                           '<div class="lyric-song-cover">' +
                           '<img src="' + picUrl + '" alt="' + albumName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                           '</div>' +
                           '<div class="lyric-song-info">' +
                           '<div class="lyric-song-name">' + highlightKeyword(albumName, keyword) + '</div>' +
                           '<div class="lyric-song-artist">' + artist + '</div>' +
                           '</div>' +
                           '</div>';
                });
                
                html += '</div></div>';
            }
            
            if (html === '') {
                html = '<div class="no-results">' +
                       '<h3>未找到包含 "' + keyword + '" 的多重匹配结果</h3>' +
                       '<p>请尝试其他关键词，或切换到"单曲"标签搜索</p>' +
                       '</div>';
            }
            
            container.innerHTML = html;
        }
        
        // 渲染歌词搜索结果（type=1006 返回的结构）
        // 修复歌词搜索的渲染逻辑
        function renderLyricSearchResults(result, keyword) {
            const container = document.getElementById('search-results');
            // 注意：歌词搜索返回的数组在 songs 字段
            const songs = result.songs || [];

            console.log(">>> 歌词搜索结果:", result);
            console.log(">>> 第一首歌:", songs[0]);

            if (songs.length === 0) {
                container.innerHTML = '<div class="no-results"><h3>未找到匹配的歌词</h3><p>换个短句试试？</p></div>';
                return;
            }

            let html = '<div class="lyric-search-section">';
            html += '<h3 class="section-title">🎵 匹配到的歌词歌曲 (' + (result.songCount || songs.length) + ')</h3>';
            html += '<div class="lyric-search-list">';

            songs.forEach(function(song, index) {
                const songName = song.name || '未知歌曲';
                // 【修复】兼容 /search 接口返回的 artists 和 album 字段
                const artists = song.ar ? song.ar.map(function(a) { return a.name; }).join('/') :
                               (song.artists ? song.artists.map(function(a) { return a.name; }).join('/') : '未知歌手');
                const album = song.al ? song.al.name :
                             (song.album ? song.album.name : '未知专辑');
                const duration = formatDuration(song.dt || 0);

                // 【新功能】处理歌词显示 - 默认显示包含关键词的歌词片段，点击展开获取完整歌词
                let lyricHtml = '';

                // 尝试从多个可能的位置获取歌词
                let lyrics = [];
                
                // 【修复】song.lyrics 可能是对象 {txt: '歌词文本', range: [...]}
                if (song.lyrics && song.lyrics.txt) {
                    // 歌词在 txt 字段中，按行分割
                    lyrics = song.lyrics.txt.split('\n').filter(function(line) { return line.trim(); });
                } else if (Array.isArray(song.lyrics)) {
                    // 歌词已经是数组
                    lyrics = song.lyrics;
                }
                
                // 如果没有歌词，尝试从 lrc 字段获取
                if (!lyrics.length && song.lrc && song.lrc.lyric) {
                    lyrics = parseLyricForSearch(song.lrc.lyric);
                }

                console.log(">>> 歌曲", index, "解析后的歌词:", lyrics);

                // 【新功能】提取包含关键词的歌词片段（最多5句）
                function extractKeywordLyrics(lyrics, keyword, maxLines) {
                    if (!lyrics || !lyrics.length || !keyword) return [];

                    const lowerKeyword = keyword.toLowerCase();
                    const result = [];

                    // 找到所有包含关键词的行
                    for (let i = 0; i < lyrics.length; i++) {
                        if (lyrics[i].toLowerCase().includes(lowerKeyword)) {
                            // 找到关键词所在行，提取前后各2行（共5行）
                            const start = Math.max(0, i - 2);
                            const end = Math.min(lyrics.length, i + 3);

                            for (let j = start; j < end && result.length < maxLines; j++) {
                                if (!result.includes(lyrics[j])) {
                                    result.push(lyrics[j]);
                                }
                            }

                            if (result.length >= maxLines) break;
                        }
                    }

                    return result;
                }

                // 提取包含关键词的歌词片段
                const keywordLyrics = extractKeywordLyrics(lyrics, keyword, 5);

                if (keywordLyrics && keywordLyrics.length > 0) {
                    // 显示包含关键词的歌词片段
                    lyricHtml = '<div class="lyric-text-container" id="lyric-text-' + index + '">';
                    lyricHtml += '<div class="lyric-text-lines" id="lyric-preview-' + index + '">';
                    keywordLyrics.forEach(function(line) {
                        lyricHtml += '<div class="lyric-text-line">' + highlightKeyword(line, keyword) + '</div>';
                    });
                    lyricHtml += '</div>';

                    // 【新功能】完整歌词容器（初始隐藏）
                    lyricHtml += '<div class="lyric-full-content" id="lyric-full-' + index + '" style="display: none;">';
                    lyricHtml += '<div class="lyric-loading">加载中...</div>';
                    lyricHtml += '</div>';

                    // 展开按钮 - 点击后获取完整歌词
                    lyricHtml += '<button class="lyric-text-toggle" id="lyric-toggle-' + index + '" onclick="toggleFullLyric(' + song.id + ', ' + index + ', \'' + keyword + '\', event)">展开 ▼</button>';
                    lyricHtml += '</div>';
                } else if (lyrics && lyrics.length > 0) {
                    // 没有找到包含关键词的行，显示前5行
                    const maxLines = 5;
                    const displayLyrics = lyrics.slice(0, maxLines);

                    lyricHtml = '<div class="lyric-text-container" id="lyric-text-' + index + '">';
                    lyricHtml += '<div class="lyric-text-lines" id="lyric-preview-' + index + '">';
                    displayLyrics.forEach(function(line) {
                        lyricHtml += '<div class="lyric-text-line">' + highlightKeyword(line, keyword) + '</div>';
                    });
                    lyricHtml += '</div>';

                    // 【新功能】完整歌词容器（初始隐藏）
                    lyricHtml += '<div class="lyric-full-content" id="lyric-full-' + index + '" style="display: none;">';
                    lyricHtml += '<div class="lyric-loading">加载中...</div>';
                    lyricHtml += '</div>';

                    // 展开按钮 - 点击后获取完整歌词
                    lyricHtml += '<button class="lyric-text-toggle" id="lyric-toggle-' + index + '" onclick="toggleFullLyric(' + song.id + ', ' + index + ', \'' + keyword + '\', event)">展开 ▼</button>';
                    lyricHtml += '</div>';
                } else {
                    // 没有歌词数据，显示提示并添加展开按钮获取完整歌词
                    lyricHtml = '<div class="lyric-text-container" id="lyric-text-' + index + '">';
                    lyricHtml += '<div class="lyric-text-lines" id="lyric-preview-' + index + '">';
                    lyricHtml += '<div class="lyric-text-line" style="color: #999; font-style: italic;">暂无歌词</div>';
                    lyricHtml += '</div>';
                    lyricHtml += '</div>';
                }

                // 构建歌曲信息行（类似网易云官方样式）
                html += '<div class="lyric-search-item" id="lyric-item-' + index + '">' +
                       // 第一行：歌曲信息
                       '<div class="lyric-song-header" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                       '<span class="lyric-song-icon">▶</span>' +
                       '<span class="lyric-song-title">' + highlightKeyword(songName, keyword) + '</span>' +
                       '<span class="lyric-song-meta">' + artists + ' - 《' + album + '》</span>' +
                       '<span class="lyric-song-duration">' + duration + '</span>' +
                       '</div>' +
                       // 第二行：歌词内容
                       lyricHtml +
                       '</div>';
            });

            html += '</div></div>';
            container.innerHTML = html;
        }

        // 【新功能】展开/收起完整歌词
        async function toggleFullLyric(songId, index, keyword, event) {
            event.stopPropagation(); // 阻止事件冒泡
            const fullContainer = document.getElementById('lyric-full-' + index);
            const previewContainer = document.getElementById('lyric-preview-' + index);
            const btn = document.getElementById('lyric-toggle-' + index);

            // 如果已经加载过完整歌词，直接切换显示/隐藏
            if (fullContainer.dataset.loaded === 'true') {
                if (fullContainer.style.display === 'none') {
                    fullContainer.style.display = 'block';
                    previewContainer.style.display = 'none';
                    btn.textContent = '收起 ▲';
                } else {
                    fullContainer.style.display = 'none';
                    previewContainer.style.display = 'flex';
                    btn.textContent = '展开 ▼';
                }
                return;
            }

            // 首次展开，需要获取完整歌词
            btn.textContent = '加载中...';
            btn.disabled = true;

            try {
                const response = await fetch('/api/netease/lyric?id=' + songId);
                const data = await response.json();

                if (data.code === 200 && data.data) {
                    // 解析歌词
                    let lyrics = [];
                    if (data.data.lrc && data.data.lrc.lyric) {
                        lyrics = parseLyricForSearch(data.data.lrc.lyric);
                    }

                    if (lyrics.length > 0) {
                        // 生成完整歌词HTML
                        let fullLyricHtml = '<div class="lyric-full-lines">';
                        lyrics.forEach(function(line) {
                            fullLyricHtml += '<div class="lyric-text-line">' + highlightKeyword(line, keyword) + '</div>';
                        });
                        fullLyricHtml += '</div>';
                        fullContainer.innerHTML = fullLyricHtml;
                    } else {
                        fullContainer.innerHTML = '<div class="lyric-no-content">暂无歌词</div>';
                    }

                    // 标记已加载
                    fullContainer.dataset.loaded = 'true';

                    // 显示完整歌词，隐藏预览
                    fullContainer.style.display = 'block';
                    previewContainer.style.display = 'none';
                    btn.textContent = '收起 ▲';
                } else {
                    fullContainer.innerHTML = '<div class="lyric-no-content">获取歌词失败</div>';
                    fullContainer.style.display = 'block';
                    previewContainer.style.display = 'none';
                    btn.textContent = '收起 ▲';
                    fullContainer.dataset.loaded = 'true';
                }
            } catch (err) {
                console.error('获取歌词失败:', err);
                fullContainer.innerHTML = '<div class="lyric-no-content">获取歌词失败</div>';
                fullContainer.style.display = 'block';
                previewContainer.style.display = 'none';
                btn.textContent = '收起 ▲';
                fullContainer.dataset.loaded = 'true';
            } finally {
                btn.disabled = false;
            }
        }

        // 【新功能】解析歌词文本（用于搜索结果显示，返回纯文本数组）
        function parseLyricForSearch(lyricText) {
            if (!lyricText) return [];

            const lines = lyricText.split('\n');
            const result = [];

            lines.forEach(function(line) {
                // 移除时间戳 [00:00.000]
                const cleanLine = line.replace(/\[\d{2}:\d{2}\.\d{2,3}\]/g, '').trim();
                if (cleanLine) {
                    result.push(cleanLine);
                }
            });

            return result;
        }

        // 【新功能】切换歌词展开/收起（旧函数，保留兼容）
        function toggleLyricText(index, event) {
            event.stopPropagation();
            const container = document.getElementById('lyric-text-' + index);
            const moreDiv = container.querySelector('.lyric-text-more');
            const btn = container.querySelector('.lyric-text-toggle');

            if (moreDiv.style.display === 'none') {
                moreDiv.style.display = 'block';
                btn.textContent = '收起 ▲';
            } else {
                moreDiv.style.display = 'none';
                btn.textContent = '展开 ▼';
            }
        }

        // 【新功能】切换歌词展开/收起
        function toggleLyric(index, event) {
            event.stopPropagation(); // 阻止事件冒泡，避免触发歌曲点击
            const container = document.getElementById('lyric-' + index);
            const moreDiv = container.querySelector('.lyric-more');
            const btn = container.querySelector('.lyric-toggle-btn');

            if (moreDiv.style.display === 'none') {
                moreDiv.style.display = 'block';
                btn.textContent = '收起 ▲';
            } else {
                moreDiv.style.display = 'none';
                btn.textContent = '展开 ▼';
            }
        }

        // 高亮关键词
        function highlightKeyword(text, keyword) {
            if (!text || !keyword) return text;
            // 使用 split 和 join 避免正则表达式中的特殊字符被 JSP 解析
            var lowerText = text.toLowerCase();
            var lowerKeyword = keyword.toLowerCase();
            var result = '';
            var lastIndex = 0;
            var index = lowerText.indexOf(lowerKeyword);
            while (index !== -1) {
                result += text.substring(lastIndex, index);
                result += '<span style="color: #1890ff; font-weight: bold;">';
                result += text.substring(index, index + keyword.length);
                result += '</span>';
                lastIndex = index + keyword.length;
                index = lowerText.indexOf(lowerKeyword, lastIndex);
            }
            result += text.substring(lastIndex);
            return result;
        }
        
        // 渲染搜索结果
        function renderSearchResults(result, type, keyword, page) {
            const container = document.getElementById('search-results');
            page = page || 1;
            
            switch(type) {
                case 1018: // 综合搜索
                    renderCompositeResults(result, keyword, page);
                    return;

                case 1: // 单曲
                    if (result.songs && result.songs.length > 0) {
                        const songElements = result.songs.map(function(song, index) {
                            const songName = song.name || '未知歌曲';
                            const artistsData = song.artists || song.ar;
                            const artists = artistsData && artistsData.length > 0 ? artistsData.map(ar => ar.name).join('/') : '未知歌手';
                            const album = (song.al && song.al.name) ? song.al.name : (song.album && song.album.name ? song.album.name : '未知专辑');
                            const duration = formatDuration(song.dt || 0);
                            
                            let coverUrl = getCoverUrl(song);
                            
                            if (coverUrl && !coverUrl.includes('?') && !coverUrl.includes('param=')) {
                                coverUrl += '?param=100y100';
                            }
                            
                            // VIP标识
                            const vipBadge = (song.fee === 1 || song.fee === 4) ? '<span class="song-vip-badge">VIP</span>' : '';
                            
                            // 音质标识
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
                            
                            const qualityBadge = '<span class="song-quality-badge quality-' + quality + '">' + qualityMap[quality] + '</span>';
                            
                            // 兼容性获取专辑 ID
                            const albumId = (song.al && song.al.id) || (song.album && song.album.id);
                            
                            // 生成专辑链接 - 只有当 albumId 存在且有效时才生成链接
                            let albumHtml = album;
                            if (albumId && albumId !== 'undefined' && albumId !== '') {
                                albumHtml = '<a href="album-detail.jsp?id=' + albumId + '" style="color: #666; text-decoration: none; transition: color 0.3s;" onmouseover="this.style.color=\'#667eea\'" onmouseout="this.style.color=\'#666\'">' + album + '</a>';
                            } else {
                                console.warn("无法获取歌曲专辑ID", song);
                            }
                            
                            return '<div class="song-item-detail" data-song-id="' + song.id + '">' +
                                   '<div class="col-1" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                                   (index + 1) +
                                   '<div class="play-icon">▶</div>' +
                                   '</div>' +
                                   '<div class="col-2" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' +
                                   '<div class="song-item-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + songName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                                   '</div>' +
                                   '<div class="song-item-info">' +
                                   '<div class="song-item-title">' + songName + vipBadge + qualityBadge + '</div>' +
                                   '<div class="song-item-artist">' + artists + ' - ' + albumHtml + '</div>' +
                                   '</div>' +
                                   '</div>' +
                                   '<div class="col-3" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' + artists + '</div>' +
                                   '<div class="col-4" onclick="window.location.href=\'song-detail.jsp?id=' + song.id + '\'">' + duration + '</div>' +
                                   '<div class="col-5 song-actions">' +
                                   '<button class="song-action-btn play-btn" title="播放" data-song=\'' + JSON.stringify(song).replace(/'/g, "&#39;") + '\' onclick="event.stopPropagation(); playSongFromList(this)">▶</button>' +
                                   '<button class="song-action-btn add-to-playlist-btn" title="添加到播放列表" data-song=\'' + JSON.stringify(song).replace(/'/g, "&#39;") + '\' onclick="event.stopPropagation(); addSongToPlaylist(this)">📋</button>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = songElements.join('');
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关歌曲</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;
                
                case 1000: // 歌单
                    if (result.playlists && result.playlists.length > 0) {
                        const playlistElements = result.playlists.map(function(playlist) {
                            let coverUrl = playlist.coverImgUrl || playlist.picUrl;
                            
                            if (!coverUrl) {
                                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square';
                            } else {
                                if (coverUrl.startsWith('http://')) {
                                    coverUrl = coverUrl.replace('http://', 'https://');
                                }
                                if (!coverUrl.includes('?')) {
                                    coverUrl += '?param=200y200';
                                }
                            }
                            
                            return '<div class="playlist-card" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                                   '<div class="playlist-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + (playlist.name || '歌单') + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20high%20quality&image_size=square\'">' +
                                   '</div>' +
                                   '<div class="playlist-info">' +
                                   '<div class="playlist-title">' + playlist.name + '</div>' +
                                   '<div class="playlist-desc">' + (playlist.description || '歌单') + '</div>' +
                                   '<div class="playlist-stats">' +
                                   '<span>' + playlist.trackCount + '首歌曲</span>' +
                                   '<span>' + formatPlayCount(playlist.playCount) + '播放</span>' +
                                   '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = '<div class="playlist-grid">' + playlistElements.join('') + '</div>';
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关歌单</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;
                
                case 10: // 专辑
                    if (result.albums && result.albums.length > 0) {
                        const albumElements = result.albums.map(function(album) {
                            // let coverUrl = album.picUrl || album.blurPicUrl;
                            const albumId = album.id || album.albumId || album.productId || album.resourceId || 
                                             album.album_id || album.product_id || album.resource_id ||
                                             album.albumIdStr || album.productIdStr || album.resourceIdStr ||
                                             album.albumID || album.productID || album.resourceID || '';
                            
                            if (!albumId) {
                                console.warn('搜索结果专辑ID不存在，跳过:', album);
                                return '';
                            }
                            
                            let coverUrl = album.picUrl || album.blurPicUrl || album.coverUrl || album.pic || album.cover || album.imgUrl || album.image;
                            
                            if (!coverUrl) {
                                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20artistic&image_size=square';
                            } else if (coverUrl.startsWith('http://')) {
                                coverUrl = coverUrl.replace('http://', 'https://');
                            }
                            
                            const artists = album.artists && album.artists.length > 0 ? album.artists.map(ar => ar.name).join('/') : '未知歌手';
                            const albumName = album.name || album.albumName || '未知专辑';
                            
                            return '<div class="album-card" onclick="window.location.href=\'album-detail.jsp?id=' + albumId + '\'">' +
                                   '<div class="album-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + albumName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20artistic&image_size=square\'">' +
                                   '</div>' +
                                   '<div class="album-info">' +
                                   '<div class="album-title">' + albumName + '</div>' +
                                   '<div class="album-artist">' + artists + '</div>' +
                                   '<div class="album-stats">' +
                                   '<span>' + (album.size || album.trackCount || 0) + '首歌曲</span>' +
                                   '<span>' + formatPlayCount(album.playCount || 0) + '播放</span>' +
                                   '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = '<div class="album-grid">' + albumElements.filter(el => el !== '').join('') + '</div>';
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关专辑</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;
                
                case 100: // 歌手
                    if (result.artists && result.artists.length > 0) {
                        const artistElements = result.artists.map(function(artist) {
                            let coverUrl = artist.picUrl || artist.img1v1Url;
                            
                            if (!coverUrl) {
                                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20portrait%2C%20professional&image_size=square';
                            } else if (coverUrl.startsWith('http://')) {
                                coverUrl = coverUrl.replace('http://', 'https://');
                            }
                            
                            return '<div class="artist-card" onclick="window.location.href=\'artist-detail.jsp?id=' + artist.id + '\'">' +
                                   '<div class="artist-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + (artist.name || '歌手') + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%20portrait%2C%20professional&image_size=square\'">' +
                                   '</div>' +
                                   '<div class="artist-info">' +
                                   '<div class="artist-name">' + artist.name + '</div>' +
                                   '<div class="album-count">' + (artist.albumSize || 0) + '张专辑</div>' +
                                   '<div class="mv-count">' + (artist.mvSize || 0) + '个MV</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = '<div class="artist-grid">' + artistElements.join('') + '</div>';
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关歌手</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;
                
                case 1014: // 视频 - 使用B站搜索
                    searchBilibiliVideos(keyword, page);
                    break;

                case 1004: // MV
                    if (result.mvs && result.mvs.length > 0) {
                        const mvElements = result.mvs.map(function(mv) {
                            let coverUrl = mv.cover || mv.picUrl || mv.imgurl || mv.imgurl16v9 || mv.coverUrl || '';
                            
                            if (!coverUrl) {
                                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=landscape_16_9';
                            } else if (coverUrl.startsWith('http://')) {
                                coverUrl = coverUrl.replace('http://', 'https://');
                            }
                            
                            const playCount = formatPlayCount(mv.playCount || mv.playcount || 0);
                            const artistName = mv.artistName || (mv.artists && mv.artists[0] ? mv.artists[0].name : '未知歌手');
                            const duration = formatDuration(mv.duration || 0);
                            
                            return '<div class="mv-card" onclick="window.location.href=\'mv-detail.jsp?id=' + mv.id + '\'">' +
                                   '<div class="mv-cover">' +
                                   '<img src="' + coverUrl + '" alt="' + (mv.name || 'MV') + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=landscape_16_9\'">' +
                                   '<div class="mv-play-overlay">' +
                                   '<button class="mv-play-btn">▶</button>' +
                                   '</div>' +
                                   '<div class="mv-play-count">' +
                                   '<span>▶</span>' +
                                   '<span>' + playCount + '</span>' +
                                   '</div>' +
                                   '</div>' +
                                   '<div class="mv-info">' +
                                   '<div class="mv-title">' + (mv.name || 'MV') + '</div>' +
                                   '<div class="mv-artist">' + artistName + '</div>' +
                                   '<div class="mv-duration">' + duration + '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = '<div class="mv-grid">' + mvElements.join('') + '</div>';
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关MV</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;

                case 1002: // 用户
                    if (result.userprofiles && result.userprofiles.length > 0) {
                        const userElements = result.userprofiles.map(function(user) {
                            let avatarUrl = user.avatarUrl;
                            
                            if (!avatarUrl) {
                                avatarUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20minimalist&image_size=square';
                            } else if (avatarUrl.startsWith('http://')) {
                                avatarUrl = avatarUrl.replace('http://', 'https://');
                            }
                            
                            return '<div class="user-card" onclick="window.location.href=\'user-detail.jsp?id=' + user.userId + '\'">' +
                                   '<div class="user-avatar">' +
                                   '<img src="' + avatarUrl + '" alt="' + (user.nickname || '用户') + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20minimalist&image_size=square\'">' +
                                   '</div>' +
                                   '<div class="user-info">' +
                                   '<div class="user-name">' + user.nickname + '</div>' +
                                   '<div class="user-signature">' + (user.signature || '这个人很懒，什么都没留下') + '</div>' +
                                   '<div class="user-stats">' +
                                   '<span>' + (user.followeds || 0) + '粉丝</span>' +
                                   '<span>' + (user.follows || 0) + '关注</span>' +
                                   '</div>' +
                                   '</div>' +
                                   '</div>';
                        });
                        container.innerHTML = '<div class="user-grid">' + userElements.join('') + '</div>';
                    } else {
                        container.innerHTML = '<div class="no-results">' +
                                             '<h3>没有找到相关用户</h3>' +
                                             '<p>换个关键词试试吧</p>' +
                                             '</div>';
                    }
                    break;
                
                default:
                    container.innerHTML = '<div class="no-results">' +
                                         '<h3>暂不支持此类型的搜索结果展示</h3>' +
                                         '<p>请选择其他搜索类型</p>' +
                                         '</div>';
            }
        }

        // 渲染综合搜索结果 (type=1018)
        function renderCompositeResults(result, keyword, page) {
            const container = document.getElementById('search-results');
            let html = '';

            // 1. 显示最佳匹配 ( multimatch )
            if (result.artist && result.artist.artists && result.artist.artists.length > 0) {
                const artist = result.artist.artists[0];
                html += '<div class="composite-section">';
                html += '<h3 class="section-title">🎯 最佳匹配</h3>';
                html += '<div class="best-match-artist" onclick="window.location.href=\'artist-detail.jsp?id=' + artist.id + '\'">' +
                       '<div class="best-match-avatar">' +
                       '<img src="' + (artist.picUrl || '') + '?param=150y150" alt="' + artist.name + '">' +
                       '</div>' +
                       '<div class="best-match-info">' +
                       '<div class="best-match-name">' + artist.name + '</div>' +
                       '<div class="best-match-type">歌手</div>' +
                       '</div>' +
                       '</div>';
                html += '</div>';
            }

            // 2. 显示单曲
            if (result.song && result.song.songs && result.song.songs.length > 0) {
                html += '<div class="composite-section">';
                html += '<h3 class="section-title">🎵 单曲 (' + result.song.songs.length + ')</h3>';
                html += '<div class="song-list">';

                result.song.songs.slice(0, 5).forEach(function(song, index) {
                    const songName = song.name || '未知歌曲';
                    // 【修复】兼容 /search 接口返回的 artists 和 album 字段
                    const artists = song.ar ? song.ar.map(function(a) { return a.name; }).join('/') : 
                                   (song.artists ? song.artists.map(function(a) { return a.name; }).join('/') : '未知歌手');
                    const album = song.al ? song.al.name : 
                                 (song.album ? song.album.name : '未知专辑');
                    const duration = formatDuration(song.dt || 0);
                    // 【修复】使用 getCoverUrl 函数获取封面
                    const coverUrl = getCoverUrl(song) + '?param=60y60';

                    html += '<div class="song-item" onclick="playMusic(' + song.id + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\')">' +
                           '<div class="song-number">' + (index + 1) + '</div>' +
                           '<div class="song-cover-small">' +
                           '<img src="' + coverUrl + '" alt="' + songName + '">' +
                           '<div class="play-overlay">▶</div>' +
                           '</div>' +
                           '<div class="song-info">' +
                           '<div class="song-title">' + songName + '</div>' +
                           '<div class="song-artist-album">' + artists + ' - ' + album + '</div>' +
                           '</div>' +
                           '<div class="song-duration">' + duration + '</div>' +
                           '</div>';
                });

                html += '</div>';
                if (result.song.songs.length > 5) {
                    html += '<div class="view-more" onclick="switchTab(1)">查看更多单曲 >></div>';
                }
                html += '</div>';
            }

            // 3. 显示歌单
            if (result.playList && result.playList.playLists && result.playList.playLists.length > 0) {
                html += '<div class="composite-section">';
                html += '<h3 class="section-title">📋 歌单 (' + result.playList.playLists.length + ')</h3>';
                html += '<div class="playlist-grid">';

                result.playList.playLists.slice(0, 4).forEach(function(playlist) {
                    const name = playlist.name || '未知歌单';
                    const coverUrl = playlist.coverImgUrl ? playlist.coverImgUrl + '?param=200y200' : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square';
                    const playCount = formatPlayCount(playlist.playCount || 0);

                    html += '<div class="playlist-card" onclick="window.location.href=\'playlist-detail.jsp?id=' + playlist.id + '\'">' +
                           '<div class="playlist-cover">' +
                           '<img src="' + coverUrl + '" alt="' + name + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                           '<div class="playlist-play-count">▶ ' + playCount + '</div>' +
                           '</div>' +
                           '<div class="playlist-title">' + name + '</div>' +
                           '</div>';
                });

                html += '</div>';
                if (result.playList.playLists.length > 4) {
                    html += '<div class="view-more" onclick="switchTab(1000)">查看更多歌单 >></div>';
                }
                html += '</div>';
            }

            // 4. 显示歌手
            if (result.artist && result.artist.artists && result.artist.artists.length > 0) {
                html += '<div class="composite-section">';
                html += '<h3 class="section-title">🎤 歌手 (' + result.artist.artists.length + ')</h3>';
                html += '<div class="artist-grid">';

                result.artist.artists.slice(0, 6).forEach(function(artist) {
                    const name = artist.name || '未知歌手';
                    const picUrl = artist.picUrl ? artist.picUrl + '?param=120y120' : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square';

                    html += '<div class="artist-card" onclick="window.location.href=\'artist-detail.jsp?id=' + artist.id + '\'">' +
                           '<div class="artist-avatar">' +
                           '<img src="' + picUrl + '" alt="' + name + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist%20design&image_size=square\'">' +
                           '</div>' +
                           '<div class="artist-name">' + name + '</div>' +
                           '</div>';
                });

                html += '</div>';
                if (result.artist.artists.length > 6) {
                    html += '<div class="view-more" onclick="switchTab(100)">查看更多歌手 >></div>';
                }
                html += '</div>';
            }

            if (html === '') {
                html = '<div class="no-results">' +
                       '<h3>未找到 "' + keyword + '" 的相关结果</h3>' +
                       '<p>请尝试其他关键词</p>' +
                       '</div>';
            }

            container.innerHTML = html;
        }

        // 加载热门搜索
        async function loadHotSearches() {
            const container = document.getElementById('hot-search-list');
            
            try {
                const response = await fetch('http://localhost:3000/search/hot/detail');
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const hotSearches = data.data.slice(0, 10); // 取前10个
                    const hotSearchElements = hotSearches.map(function(item, index) {
                        const rank = index + 1;
                        let rankClass = 'rank-other';
                        if (rank === 1) rankClass = 'rank-1';
                        else if (rank === 2) rankClass = 'rank-2';
                        else if (rank === 3) rankClass = 'rank-3';
                        
                        const score = item.score || item.content || '';
                        
                        return '<div class="hot-search-item" onclick="searchHotKeyword(\'' + item.searchWord + '\')">' +
                               '<span class="hot-search-rank ' + rankClass + '">' + rank + '</span>' +
                               '<span>' + item.searchWord + '</span>' +
                               (score ? '<span class="hot-search-score">' + score + '</span>' : '') +
                               '</div>';
                    });
                    container.innerHTML = hotSearchElements.join('');
                } else {
                    container.innerHTML = '<div style="text-align: center; color: #999;">加载热门搜索失败</div>';
                }
            } catch (error) {
                console.error('加载热门搜索失败:', error);
                container.innerHTML = '<div style="text-align: center; color: #999;">加载热门搜索失败</div>';
            }
        }
        
        // 搜索热门关键词
        function searchHotKeyword(keyword) {
            document.getElementById('search-input').value = keyword;
            performSearch();
        }
        
        // 显示搜索建议
        async function showSearchSuggestions(keyword) {
            const container = document.getElementById('search-suggestions');
            
            try {
                const response = await fetch('http://localhost:3000/search/suggest?keywords=' + encodeURIComponent(keyword));
                const data = await response.json();
                
                if (data.code === 200) {
                    const suggestions = [];
                    
                    // 添加单曲建议
                    if (data.result.songs && data.result.songs.length > 0) {
                        data.result.songs.slice(0, 3).forEach(function(song) {
                            const artists = song.artists.map(ar => ar.name).join('/');
                            suggestions.push({
                                type: 'song',
                                name: song.name,
                                artists: artists,
                                id: song.id
                            });
                        });
                    }
                    
                    // 添加歌手建议
                    if (data.result.artists && data.result.artists.length > 0) {
                        data.result.artists.slice(0, 2).forEach(function(artist) {
                            suggestions.push({
                                type: 'artist',
                                name: artist.name,
                                id: artist.id
                            });
                        });
                    }
                    
                    // 添加专辑建议
                    if (data.result.albums && data.result.albums.length > 0) {
                        data.result.albums.slice(0, 2).forEach(function(album) {
                            const artists = album.artists.map(ar => ar.name).join('/');
                            suggestions.push({
                                type: 'album',
                                name: album.name,
                                artists: artists,
                                id: album.id
                            });
                        });
                    }
                    
                    // 添加歌单建议
                    if (data.result.playlists && data.result.playlists.length > 0) {
                        data.result.playlists.slice(0, 2).forEach(function(playlist) {
                            suggestions.push({
                                type: 'playlist',
                                name: playlist.name,
                                id: playlist.id
                            });
                        });
                    }
                    
                    if (suggestions.length > 0) {
                        const suggestionElements = suggestions.map(function(item) {
                            if (item.type === 'song') {
                                return '<div class="suggestion-item" onclick="selectSuggestion(\'' + item.name + '\')">' +
                                       '<span class="suggestion-type">🎵</span>' +
                                       '<span class="suggestion-name">' + item.name + '</span>' +
                                       '<span class="suggestion-artists">' + item.artists + '</span>' +
                                       '</div>';
                            } else if (item.type === 'artist') {
                                return '<div class="suggestion-item" onclick="selectSuggestion(\'' + item.name + '\')">' +
                                       '<span class="suggestion-type">🎤</span>' +
                                       '<span class="suggestion-name">' + item.name + '</span>' +
                                       '<span class="suggestion-artists">歌手</span>' +
                                       '</div>';
                            } else if (item.type === 'album') {
                                return '<div class="suggestion-item" onclick="selectSuggestion(\'' + item.name + '\')">' +
                                       '<span class="suggestion-type">💿</span>' +
                                       '<span class="suggestion-name">' + item.name + '</span>' +
                                       '<span class="suggestion-artists">' + item.artists + '</span>' +
                                       '</div>';
                            } else if (item.type === 'playlist') {
                                return '<div class="suggestion-item" onclick="selectSuggestion(\'' + item.name + '\')">' +
                                       '<span class="suggestion-type">📋</span>' +
                                       '<span class="suggestion-name">' + item.name + '</span>' +
                                       '</div>';
                            }
                        });
                        
                        container.innerHTML = suggestionElements.join('');
                        container.style.display = 'block';
                    } else {
                        hideSearchSuggestions();
                    }
                }
            } catch (error) {
                console.error('获取搜索建议失败:', error);
                hideSearchSuggestions();
            }
        }
        
        // 隐藏搜索建议
        function hideSearchSuggestions() {
            document.getElementById('search-suggestions').style.display = 'none';
        }
        
        // 选择搜索建议
        function selectSuggestion(keyword) {
            document.getElementById('search-input').value = keyword;
            hideSearchSuggestions();
            performSearch();
        }
        
        // 播放歌曲
        function playSong(songId, songName, artists, coverUrl) {
            console.log('播放歌曲:', songId, songName, artists, coverUrl);
            
            const song = {
                id: songId,
                name: songName,
                artists: artists,
                album: '',
                coverUrl: coverUrl,
                duration: 0
            };
            
            if (typeof playSongInPlayer === 'function') {
                playSongInPlayer(song);
            } else {
                console.error('playSongInPlayer 函数未定义');
                alert('播放器未初始化，请刷新页面重试');
            }
        }
        
        async function searchBilibiliVideos(keyword, page) {
            const container = document.getElementById('search-results');
            const searchInfo = document.getElementById('search-info');
            
            container.innerHTML = '<div style="text-align: center; padding: 40px;"><div class="loading-spinner"></div><p>正在搜索B站视频...</p></div>';
            searchInfo.innerHTML = '搜索 "<strong>' + keyword + '</strong>" 的B站视频结果';
            
            try {
                const ps = 30;
                const pn = page || 1;
                
                const response = await fetch('http://localhost:3000/bilibili/search?keyword=' + encodeURIComponent(keyword) + '&ps=' + ps + '&pn=' + pn);
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const videoElements = data.data.map(function(video) {
                        const coverUrl = video.cover || video.coverUrl || '';
                        const playCount = formatPlayCount(video.playCount || 0);
                        const danmakuCount = formatPlayCount(video.danmakuCount || 0);
                        const duration = formatBiliDuration(video.duration);
                        const videoTitle = video.title || '未知视频';
                        const bvid = video.bvid;
                        const author = video.author || '未知UP主';
                        
                        return '<div class="bili-video-card" onclick="openBiliPlayer(\'' + bvid + '\', \'' + videoTitle.replace(/'/g, "\\'") + '\')">' +
                               '<div class="bili-video-cover">' +
                               '<img src="' + coverUrl + '@320w_180h.webp" alt="' + videoTitle + '" referrerpolicy="no-referrer" onerror="this.src=\'https://via.placeholder.com/320x180?text=Video\'">' +
                               '<div class="bili-video-duration">' + duration + '</div>' +
                               '<div class="bili-video-stats">' +
                               '<span><i class="fa fa-play"></i> ' + playCount + '</span>' +
                               '<span><i class="fa fa-comment"></i> ' + danmakuCount + '</span>' +
                               '</div>' +
                               '<div class="bili-play-overlay">' +
                               '<i class="fa fa-play-circle"></i>' +
                               '</div>' +
                               '</div>' +
                               '<div class="bili-video-info">' +
                               '<h3 class="bili-video-title">' + videoTitle + '</h3>' +
                               '<p class="bili-video-author"><i class="fa fa-user"></i> ' + author + '</p>' +
                               '</div>' +
                               '<div class="bili-source-badge"><i class="fa fa-television"></i> B站</div>' +
                               '</div>';
                    });
                    
                    container.innerHTML = '<div class="bili-video-grid">' + videoElements.join('') + '</div>' +
                        '<div class="bili-pagination">' +
                        '<span class="bili-result-info">找到 ' + (data.total || videoElements.length) + ' 个相关视频</span>' +
                        '</div>';
                } else {
                    container.innerHTML = '<div class="no-results">' +
                        '<h3>没有找到相关视频</h3>' +
                        '<p>换个关键词试试吧</p>' +
                        '</div>';
                }
            } catch (error) {
                console.error('B站视频搜索失败:', error);
                container.innerHTML = '<div class="no-results">' +
                    '<h3>搜索失败</h3>' +
                    '<p>请稍后重试</p>' +
                    '</div>';
            }
        }
        
        function formatBiliDuration(duration) {
            if (!duration) return '00:00';
            
            if (typeof duration === 'string') {
                if (duration.includes(':')) {
                    return duration;
                }
                duration = parseInt(duration);
                if (isNaN(duration)) return '00:00';
            }
            
            if (duration > 10000) {
                duration = Math.floor(duration / 1000);
            }
            
            const mins = Math.floor(duration / 60);
            const secs = Math.floor(duration % 60);
            return mins.toString().padStart(2, '0') + ':' + secs.toString().padStart(2, '0');
        }
        
        function openBiliPlayer(bvid, title) {
            const overlay = document.getElementById('bili-player-overlay');
            const container = document.getElementById('bili-player-content');
            
            container.innerHTML = 
                '<button class="bili-player-close" onclick="closeBiliPlayer()">&times;</button>' +
                '<div class="bili-player-header">' +
                '<h3>' + title + '</h3>' +
                '<span class="bili-player-source">B站视频</span>' +
                '</div>' +
                '<div class="bili-player-frame-wrap">' +
                '<iframe src="//player.bilibili.com/player.html?bvid=' + bvid + '&page=1&high_quality=1&danmaku=1" ' +
                'scrolling="no" border="0" frameborder="no" framespacing="0" allowfullscreen="true" class="bili-player-iframe"></iframe>' +
                '</div>';
            
            overlay.style.display = 'flex';
            document.body.style.overflow = 'hidden';
        }
        
        function closeBiliPlayer() {
            const overlay = document.getElementById('bili-player-overlay');
            const container = document.getElementById('bili-player-content');
            
            container.innerHTML = '';
            overlay.style.display = 'none';
            document.body.style.overflow = '';
        }
