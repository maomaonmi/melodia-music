<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>新歌速递 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .container {
            display: flex;
            min-height: 100vh;
            margin: 0 auto;
            background-color: white;
        }
        
        .main-content {
            flex: 1;
            margin-left: 240px;
            min-height: 100vh;
        }
        
        .content-wrapper {
            padding: 30px 40px;
            padding-bottom: 120px;
        }
        
        .page-header {
            margin-bottom: 30px;
        }
        
        .page-title {
            font-size: 28px;
            font-weight: 600;
            color: #333;
            margin-bottom: 10px;
        }
        
        .page-subtitle {
            font-size: 14px;
            color: #999;
        }
        
        .filter-bar {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 24px;
            padding: 16px;
            background: #f8f9fa;
            border-radius: 12px;
        }
        
        .filter-item {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .filter-label {
            font-size: 14px;
            color: #666;
        }
        
        .filter-select {
            padding: 8px 16px;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            font-size: 14px;
            color: #333;
            background: white;
            cursor: pointer;
        }
        
        .filter-select:focus {
            outline: none;
            border-color: #1890ff;
        }
        
        .song-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.1);
            transition: all 0.2s ease;
            cursor: pointer;
            position: relative;
        }
        
        .song-item:hover {
            background-color: #f8f9fa;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }
        
        .song-item:hover .song-play-btn {
            opacity: 1;
        }
        
        .song-cover {
            width: 56px;
            height: 56px;
            border-radius: 6px;
            margin-right: 14px;
            overflow: hidden;
            position: relative;
            flex-shrink: 0;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-play-btn {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 32px;
            height: 32px;
            background: rgba(24, 144, 255, 0.9);
            border: none;
            border-radius: 50%;
            color: white;
            font-size: 14px;
            cursor: pointer;
            opacity: 0;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .song-play-btn:hover {
            background: #1890ff;
            transform: translate(-50%, -50%) scale(1.1);
        }
        
        .song-info {
            flex: 1;
            min-width: 0;
        }
        
        .song-title {
            font-size: 15px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .song-artist {
            font-size: 13px;
            color: #666;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .song-duration {
            font-size: 12px;
            color: #999;
            margin-left: 12px;
        }
        
        .song-add-btn {
            width: 28px;
            height: 28px;
            background: #f0f0f0;
            border: none;
            border-radius: 50%;
            color: #666;
            font-size: 18px;
            cursor: pointer;
            margin-left: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }
        
        .song-add-btn:hover {
            background: #1890ff;
            color: white;
        }
        
        .song-vip-badge {
            display: inline-flex;
            align-items: center;
            padding: 2px 6px;
            background: linear-gradient(135deg, #ff6b6b, #ee5a5a);
            color: #fff;
            font-size: 10px;
            font-weight: 600;
            border-radius: 3px;
        }
        
        .song-quality-badge {
            display: inline-flex;
            align-items: center;
            padding: 2px 6px;
            background: #e6f7ff;
            color: #1890ff;
            font-size: 10px;
            font-weight: 600;
            border-radius: 3px;
        }
        
        .song-quality-hr {
            background: #fff7e6;
            color: #fa8c16;
        }
        
        .song-quality-sq {
            background: #f6ffed;
            color: #52c41a;
        }
        
        .loading-state, .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            grid-column: span 2;
        }
        
        .loading-state i, .empty-state i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .load-more-btn {
            display: block;
            width: 200px;
            margin: 30px auto 0;
            padding: 12px 24px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .load-more-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .load-more-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-wrapper">
                <div class="page-header">
                    <h1 class="page-title">新歌速递</h1>
                    <p class="page-subtitle">发现最新上架的优质音乐</p>
                </div>
                
                <div class="filter-bar">
                    <div class="filter-item">
                        <span class="filter-label">类型：</span>
                        <select class="filter-select" id="typeSelect">
                            <option value="0">全部</option>
                            <option value="7">华语</option>
                            <option value="96">欧美</option>
                            <option value="8">日本</option>
                            <option value="16">韩国</option>
                        </select>
                    </div>
                </div>
                
                <div class="song-grid" id="songGrid">
                    <div class="loading-state">
                        <i>🎵</i>
                        <p>加载中...</p>
                    </div>
                </div>
                
                <button class="load-more-btn" id="loadMoreBtn" style="display: none;">加载更多</button>
            </div>
        </div>
    </div>
    
    <script>
        let allSongs = [];
        let currentOffset = 0;
        const limit = 20;
        let isLoading = false;
        let hasMore = true;
        let currentType = 0;
        
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            const typeParam = urlParams.get('type');
            if (typeParam) {
                currentType = parseInt(typeParam);
                document.getElementById('typeSelect').value = currentType;
            }
            
            loadNewSongs();
            
            document.getElementById('typeSelect').addEventListener('change', function() {
                currentType = parseInt(this.value);
                console.log('类型切换为:', currentType);
                currentOffset = 0;
                allSongs = [];
                hasMore = true;
                isLoading = false; // 重置加载状态
                loadNewSongs();
            });
            
            document.getElementById('loadMoreBtn').addEventListener('click', function() {
                if (!isLoading && hasMore) {
                    loadNewSongs();
                }
            });
        });
        
        async function loadNewSongs() {
            if (isLoading) return;
            isLoading = true;
            
            console.log('loadNewSongs 被调用, currentType:', currentType, 'currentOffset:', currentOffset);
            
            const container = document.getElementById('songGrid');
            const loadMoreBtn = document.getElementById('loadMoreBtn');
            
            if (currentOffset === 0) {
                container.innerHTML = '<div class="loading-state"><i>🎵</i><p>加载中...</p></div>';
            }
            
            loadMoreBtn.disabled = true;
            loadMoreBtn.textContent = '加载中...';
            
            try {
                const url = 'http://localhost:3000/top/song?type=' + currentType;
                console.log('请求URL:', url);
                
                const response = await fetch(url);
                const data = await response.json();
                console.log('API返回数据:', data);
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const songs = data.data;
                    console.log('获取到歌曲数量:', songs.length);
                    
                    if (currentOffset === 0) {
                        allSongs = songs;
                    } else {
                        allSongs = allSongs.concat(songs);
                    }
                    
                    renderSongs(songs, currentOffset === 0);
                    
                    currentOffset += songs.length;
                    hasMore = false; // 新歌速递API不支持分页
                    
                    loadMoreBtn.style.display = 'none';
                } else {
                    if (currentOffset === 0) {
                        container.innerHTML = '<div class="empty-state"><i>😔</i><p>暂无新歌</p></div>';
                    }
                    hasMore = false;
                    loadMoreBtn.style.display = 'none';
                }
            } catch (error) {
                console.error('加载新歌失败:', error);
                if (currentOffset === 0) {
                    container.innerHTML = '<div class="empty-state"><i>❌</i><p>加载失败，请刷新重试</p></div>';
                }
            }
            
            isLoading = false;
        }
        
        function renderSongs(songs, clear) {
            const container = document.getElementById('songGrid');
            
            if (clear) {
                container.innerHTML = '';
            }
            
            songs.forEach(function(song) {
                const duration = Math.floor(song.duration / 1000);
                const minutes = Math.floor(duration / 60);
                const seconds = duration % 60;
                const durationText = minutes + ':' + seconds.toString().padStart(2, '0');
                
                const vipBadge = (song.fee === 1 || song.fee === 4) ? '<span class="song-vip-badge">VIP</span>' : '';
                
                const artists = song.artists ? song.artists.map(a => a.name).join(' / ') : '未知歌手';
                const coverUrl = song.album && song.album.picUrl ? song.album.picUrl : 'https://via.placeholder.com/56x56?text=🎵';
                
                const songItem = document.createElement('div');
                songItem.className = 'song-item';
                songItem.onclick = function() {
                    window.location.href = 'song-detail.jsp?id=' + song.id;
                };
                
                songItem.innerHTML = 
                    '<div class="song-cover">' +
                    '<img src="' + coverUrl + '" alt="' + song.name + '">' +
                    '<button class="song-play-btn" onclick="event.stopPropagation(); playSong(' + song.id + ', \'' + song.name.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\', ' + song.duration + ')" title="播放">▶</button>' +
                    '</div>' +
                    '<div class="song-info">' +
                    '<div class="song-title">' + song.name + vipBadge + '</div>' +
                    '<div class="song-artist">' + artists + '</div>' +
                    '</div>' +
                    '<div class="song-duration">' + durationText + '</div>' +
                    '<button class="song-add-btn" onclick="event.stopPropagation(); addToPlaylist(' + song.id + ', \'' + song.name.replace(/'/g, "\\'") + '\', \'' + artists.replace(/'/g, "\\'") + '\', \'' + coverUrl + '\', ' + song.duration + ')" title="添加到播放列表">+</button>';
                
                container.appendChild(songItem);
            });
        }
        
        function playSong(id, name, artist, cover, duration) {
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
        
        function addToPlaylist(id, name, artist, cover, duration) {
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
    </script>
</body>
</html>
