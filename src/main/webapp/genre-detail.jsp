<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>曲风详情 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .genre-detail-page {
            padding: 20px;
        }
        
        .genre-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 30px;
            color: white;
        }
        
        .genre-header h1 {
            font-size: 32px;
            margin-bottom: 10px;
        }
        
        .genre-header p {
            font-size: 14px;
            opacity: 0.9;
            line-height: 1.6;
        }
        
        .genre-tabs {
            display: flex;
            gap: 4px;
            margin-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
            padding-bottom: 0;
        }
        
        .genre-tab {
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
        
        .genre-tab:hover {
            color: #333;
        }
        
        .genre-tab.active {
            color: #ec4141;
            border-bottom-color: #ec4141;
            font-weight: 500;
        }
        
        .genre-content {
            min-height: 400px;
        }
        
        .genre-content-section {
            display: none;
        }
        
        .genre-content-section.active {
            display: block;
        }
        
        .song-list {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            border-bottom: 1px solid #f5f5f5;
            transition: background-color 0.2s ease;
            cursor: pointer;
        }
        
        .song-item:hover {
            background-color: #f9f9f9;
        }
        
        .song-item:last-child {
            border-bottom: none;
        }
        
        .song-index {
            width: 40px;
            color: #999;
            font-size: 14px;
        }
        
        .song-cover {
            width: 48px;
            height: 48px;
            border-radius: 6px;
            overflow: hidden;
            margin-right: 12px;
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-info {
            flex: 1;
            min-width: 0;
        }
        
        .song-name {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .song-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .song-artist a {
            color: #666;
            text-decoration: none;
        }
        
        .song-artist a:hover {
            color: #ec4141;
        }
        
        .song-album {
            width: 150px;
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            padding: 0 16px;
        }
        
        .song-duration {
            width: 60px;
            text-align: right;
            font-size: 12px;
            color: #999;
        }
        
        .album-grid, .playlist-grid, .artist-grid {
            display: grid;
            gap: 20px;
        }
        
        .album-grid {
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
        }
        
        .playlist-grid {
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
        }
        
        .artist-grid {
            grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
        }
        
        .album-card, .playlist-card, .artist-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            transition: all 0.3s ease;
            cursor: pointer;
            text-decoration: none;
        }
        
        .album-card:hover, .playlist-card:hover, .artist-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
        }
        
        .album-cover, .playlist-cover {
            width: 100%;
            aspect-ratio: 1;
            overflow: hidden;
        }
        
        .album-cover img, .playlist-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .artist-avatar {
            width: 100%;
            aspect-ratio: 1;
            border-radius: 50%;
            overflow: hidden;
            padding: 20px;
        }
        
        .artist-avatar img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
        }
        
        .album-info, .playlist-info, .artist-info {
            padding: 12px;
            text-align: center;
        }
        
        .album-name, .playlist-name, .artist-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .album-artist, .playlist-count {
            font-size: 12px;
            color: #999;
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
            border-radius: 0 0 12px 12px;
        }
        
        .load-more-btn:hover {
            background: #eee;
            color: #333;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="genre-detail-page">
                    <div class="genre-header" id="genre-header">
                        <h1 id="genre-title">加载中...</h1>
                        <p id="genre-desc">正在获取曲风信息</p>
                    </div>
                    
                    <div class="genre-tabs">
                        <button class="genre-tab active" data-tab="songs">歌曲</button>
                        <button class="genre-tab" data-tab="albums">专辑</button>
                        <button class="genre-tab" data-tab="playlists">歌单</button>
                        <button class="genre-tab" data-tab="artists">歌手</button>
                    </div>
                    
                    <div class="genre-content">
                        <div class="genre-content-section active" id="songs-section">
                            <div class="loading-state"><i>⏳</i><p>加载中...</p></div>
                        </div>
                        <div class="genre-content-section" id="albums-section">
                            <div class="loading-state"><i>⏳</i><p>加载中...</p></div>
                        </div>
                        <div class="genre-content-section" id="playlists-section">
                            <div class="loading-state"><i>⏳</i><p>加载中...</p></div>
                        </div>
                        <div class="genre-content-section" id="artists-section">
                            <div class="loading-state"><i>⏳</i><p>加载中...</p></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let tagId = null;
        let genreName = '';
        let songCursor = 0;
        let albumCursor = 0;
        let playlistCursor = 0;
        let artistCursor = 0;
        let currentSort = 0;
        
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            tagId = urlParams.get('id');
            genreName = urlParams.get('name') || '曲风';
            
            document.getElementById('genre-title').textContent = genreName;
            document.title = genreName + ' - Vibe Music';
            
            if (tagId) {
                loadGenreDetail();
                loadSongs();
                loadAlbums();
                loadPlaylists();
                loadArtists();
            } else {
                document.getElementById('genre-desc').textContent = '未找到曲风信息';
            }
            
            document.querySelectorAll('.genre-tab').forEach(tab => {
                tab.addEventListener('click', function() {
                    const tabName = this.dataset.tab;
                    
                    document.querySelectorAll('.genre-tab').forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    
                    document.querySelectorAll('.genre-content-section').forEach(s => s.classList.remove('active'));
                    document.getElementById(tabName + '-section').classList.add('active');
                });
            });
        });
        
        async function loadGenreDetail() {
            try {
                const response = await fetch(`http://localhost:3000/style/detail?tagId=${tagId}`);
                const data = await response.json();
                
                console.log('曲风详情响应:', data);
                
                if (data.code === 200 && data.data) {
                    const desc = data.data.description || data.data.desc || '探索这个曲风的精彩音乐';
                    document.getElementById('genre-desc').textContent = desc;
                }
            } catch (error) {
                console.error('加载曲风详情失败:', error);
            }
        }
        
        async function loadSongs(cursor = 0, append = false) {
            const container = document.getElementById('songs-section');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                const response = await fetch(`http://localhost:3000/style/song?tagId=${tagId}&cursor=${cursor}&size=20&sort=${currentSort}`);
                const data = await response.json();
                
                console.log('曲风歌曲响应:', data);
                
                if (data.code === 200 && data.data) {
                    const songs = data.data.songs || data.data || [];
                    const newCursor = data.data.cursor || 0;
                    
                    if (songs.length > 0) {
                        songCursor = newCursor;
                        renderSongs(songs, append, songs.length >= 20);
                    } else if (!append) {
                        container.innerHTML = '<div class="empty-state"><i>🎵</i><p>暂无歌曲</p></div>';
                    }
                } else {
                    container.innerHTML = '<div class="error-state"><i>😔</i><p>加载失败</p></div>';
                }
            } catch (error) {
                console.error('加载歌曲失败:', error);
                container.innerHTML = '<div class="error-state"><i>❌</i><p>网络错误</p></div>';
            }
        }
        
        function renderSongs(songs, append, hasMore) {
            const container = document.getElementById('songs-section');
            
            const songsHtml = songs.map((song, index) => {
                const id = song.id || song.songId;
                const name = song.name || '未知歌曲';
                const artists = song.ar || song.artists || [];
                const artistNames = artists.map(a => a.name).join(' / ');
                const artistId = artists[0]?.id;
                const album = song.al || song.album;
                const albumName = album?.name || '';
                const albumId = album?.id;
                const cover = album?.picUrl || song.cover || 'https://via.placeholder.com/48x48?text=🎵';
                const duration = song.dt || song.duration || 0;
                
                return `
                    <div class="song-item" onclick="playSong(${id})">
                        <div class="song-index">${(append ? songCursor - songs.length : 0) + index + 1}</div>
                        <div class="song-cover">
                            <img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/48x48?text=🎵'">
                        </div>
                        <div class="song-info">
                            <div class="song-name">${name}</div>
                            <div class="song-artist">
                                ${artists.map(a => `<a href="artist-detail.jsp?id=${a.id}">${a.name}</a>`).join(' / ')}
                            </div>
                        </div>
                        <div class="song-album">
                            <a href="album-detail.jsp?id=${albumId}" style="color: inherit; text-decoration: none;">${albumName}</a>
                        </div>
                        <div class="song-duration">${formatDuration(duration)}</div>
                    </div>
                `;
            }).join('');
            
            if (append) {
                const existingList = container.querySelector('.song-list');
                if (existingList) {
                    existingList.insertAdjacentHTML('beforeend', songsHtml);
                    const loadMoreBtn = container.querySelector('.load-more-btn');
                    if (loadMoreBtn && !hasMore) {
                        loadMoreBtn.remove();
                    }
                }
            } else {
                container.innerHTML = `
                    <div class="song-list">
                        ${songsHtml}
                    </div>
                    ${hasMore ? `<button class="load-more-btn" onclick="loadMoreSongs()">加载更多</button>` : ''}
                `;
            }
        }
        
        function loadMoreSongs() {
            loadSongs(songCursor, true);
        }
        
        async function loadAlbums(cursor = 0, append = false) {
            const container = document.getElementById('albums-section');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                const response = await fetch(`http://localhost:3000/style/album?tagId=${tagId}&cursor=${cursor}&size=20&sort=${currentSort}`);
                const data = await response.json();
                
                console.log('曲风专辑响应:', data);
                
                if (data.code === 200 && data.data) {
                    const albums = data.data.albums || data.data || [];
                    const newCursor = data.data.cursor || 0;
                    
                    if (albums.length > 0) {
                        albumCursor = newCursor;
                        renderAlbums(albums, append, albums.length >= 20);
                    } else if (!append) {
                        container.innerHTML = '<div class="empty-state"><i>💿</i><p>暂无专辑</p></div>';
                    }
                } else {
                    container.innerHTML = '<div class="error-state"><i>😔</i><p>加载失败</p></div>';
                }
            } catch (error) {
                console.error('加载专辑失败:', error);
                container.innerHTML = '<div class="error-state"><i>❌</i><p>网络错误</p></div>';
            }
        }
        
        function renderAlbums(albums, append, hasMore) {
            const container = document.getElementById('albums-section');
            
            const albumsHtml = albums.map(album => {
                const id = album.id || album.albumId;
                const name = album.name || '未知专辑';
                const artist = album.artist || album.ar?.[0]?.name || '';
                const cover = album.picUrl || album.cover || 'https://via.placeholder.com/160x160?text=💿';
                
                return `
                    <a href="album-detail.jsp?id=${id}" class="album-card">
                        <div class="album-cover">
                            <img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/160x160?text=💿'">
                        </div>
                        <div class="album-info">
                            <div class="album-name">${name}</div>
                            <div class="album-artist">${artist}</div>
                        </div>
                    </a>
                `;
            }).join('');
            
            if (append) {
                const existingGrid = container.querySelector('.album-grid');
                if (existingGrid) {
                    existingGrid.insertAdjacentHTML('beforeend', albumsHtml);
                }
            } else {
                container.innerHTML = `<div class="album-grid">${albumsHtml}</div>`;
            }
        }
        
        async function loadPlaylists(cursor = 0, append = false) {
            const container = document.getElementById('playlists-section');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                const response = await fetch(`http://localhost:3000/style/playlist?tagId=${tagId}&cursor=${cursor}&size=20`);
                const data = await response.json();
                
                console.log('曲风歌单响应:', data);
                
                if (data.code === 200 && data.data) {
                    const playlists = data.data.playlists || data.data || [];
                    const newCursor = data.data.cursor || 0;
                    
                    if (playlists.length > 0) {
                        playlistCursor = newCursor;
                        renderPlaylists(playlists, append, playlists.length >= 20);
                    } else if (!append) {
                        container.innerHTML = '<div class="empty-state"><i>📋</i><p>暂无歌单</p></div>';
                    }
                } else {
                    container.innerHTML = '<div class="error-state"><i>😔</i><p>加载失败</p></div>';
                }
            } catch (error) {
                console.error('加载歌单失败:', error);
                container.innerHTML = '<div class="error-state"><i>❌</i><p>网络错误</p></div>';
            }
        }
        
        function renderPlaylists(playlists, append, hasMore) {
            const container = document.getElementById('playlists-section');
            
            const playlistsHtml = playlists.map(playlist => {
                const id = playlist.id || playlist.playlistId;
                const name = playlist.name || '未知歌单';
                const playCount = playlist.playCount || 0;
                const cover = playlist.coverImgUrl || playlist.cover || 'https://via.placeholder.com/200x200?text=📋';
                
                return `
                    <a href="playlist-detail.jsp?id=${id}" class="playlist-card">
                        <div class="playlist-cover">
                            <img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/200x200?text=📋'">
                        </div>
                        <div class="playlist-info">
                            <div class="playlist-name">${name}</div>
                            <div class="playlist-count">${formatPlayCount(playCount)}次播放</div>
                        </div>
                    </a>
                `;
            }).join('');
            
            if (append) {
                const existingGrid = container.querySelector('.playlist-grid');
                if (existingGrid) {
                    existingGrid.insertAdjacentHTML('beforeend', playlistsHtml);
                }
            } else {
                container.innerHTML = `<div class="playlist-grid">${playlistsHtml}</div>`;
            }
        }
        
        async function loadArtists(cursor = 0, append = false) {
            const container = document.getElementById('artists-section');
            
            if (!append) {
                container.innerHTML = '<div class="loading-state"><i>⏳</i><p>加载中...</p></div>';
            }
            
            try {
                const response = await fetch(`http://localhost:3000/style/artist?tagId=${tagId}&cursor=${cursor}&size=20`);
                const data = await response.json();
                
                console.log('曲风歌手响应:', data);
                
                if (data.code === 200 && data.data) {
                    const artists = data.data.artists || data.data || [];
                    const newCursor = data.data.cursor || 0;
                    
                    if (artists.length > 0) {
                        artistCursor = newCursor;
                        renderArtists(artists, append, artists.length >= 20);
                    } else if (!append) {
                        container.innerHTML = '<div class="empty-state"><i>🎤</i><p>暂无歌手</p></div>';
                    }
                } else {
                    container.innerHTML = '<div class="error-state"><i>😔</i><p>加载失败</p></div>';
                }
            } catch (error) {
                console.error('加载歌手失败:', error);
                container.innerHTML = '<div class="error-state"><i>❌</i><p>网络错误</p></div>';
            }
        }
        
        function renderArtists(artists, append, hasMore) {
            const container = document.getElementById('artists-section');
            
            const artistsHtml = artists.map(artist => {
                const id = artist.id || artist.artistId;
                const name = artist.name || '未知歌手';
                const cover = artist.picUrl || artist.avatar || 'https://via.placeholder.com/140x140?text=🎤';
                
                return `
                    <a href="artist-detail.jsp?id=${id}" class="artist-card">
                        <div class="artist-avatar">
                            <img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/140x140?text=🎤'">
                        </div>
                        <div class="artist-info">
                            <div class="artist-name">${name}</div>
                        </div>
                    </a>
                `;
            }).join('');
            
            if (append) {
                const existingGrid = container.querySelector('.artist-grid');
                if (existingGrid) {
                    existingGrid.insertAdjacentHTML('beforeend', artistsHtml);
                }
            } else {
                container.innerHTML = `<div class="artist-grid">${artistsHtml}</div>`;
            }
        }
        
        function formatDuration(ms) {
            if (!ms) return '00:00';
            const seconds = Math.floor(ms / 1000);
            const mins = Math.floor(seconds / 60);
            const secs = seconds % 60;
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
        
        function playSong(songId) {
            console.log('播放歌曲:', songId);
        }
    </script>
</body>
</html>
