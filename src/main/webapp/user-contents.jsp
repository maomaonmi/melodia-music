<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户内容 - Vibe Music</title>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 引入FontAwesome图标库 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        .container {
            max-width: 160vh !important;
            margin: 0 auto;
            padding: 20px;
        }
        
        .user-contents-page {
            background-color: #fff;
            border-radius: 8px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .user-info-section {
            display: flex;
            gap: 24px;
            padding: 20px 0;
            border-bottom: 1px solid #e5e7eb;
            margin-bottom: 24px;
        }
        
        .user-avatar-large {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .user-avatar-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .user-info-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .user-name-large {
            font-size: 24px;
            font-weight: 600;
            color: #333;
            margin-bottom: 12px;
        }
        
        .user-meta {
            display: flex;
            gap: 24px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }
        
        .user-meta-item {
            display: flex;
            align-items: center;
        }
        
        .user-meta-link {
            color: #666;
            text-decoration: none;
            cursor: pointer;
            transition: color 0.3s;
            font-size: 14px;
        }
        
        .user-meta-link:hover {
            color: #1890ff;
        }
        
        .user-meta-link-count {
            font-weight: 600;
            margin-left: 4px;
        }
        
        .user-buttons {
            display: flex;
            gap: 12px;
        }
        
        .follow-btn {
            padding: 8px 24px;
            border: 1px solid #1890ff;
            background: #fff;
            color: #1890ff;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s;
        }
        
        .follow-btn:hover {
            background: #1890ff;
            color: #fff;
        }
        
        .follow-btn.following {
            background: #1890ff;
            color: #fff;
        }
        
        .tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            border-bottom: 1px solid #e5e7eb;
            padding-bottom: 12px;
        }
        
        .tab {
            padding: 8px 20px;
            border: none;
            background: none;
            color: #666;
            cursor: pointer;
            font-size: 14px;
            border-radius: 20px;
            transition: all 0.3s;
        }
        
        .tab:hover {
            color: #1890ff;
            background: #f0f7ff;
        }
        
        .tab.active {
            background: #1890ff;
            color: #fff;
        }
        
        .tab-content {
            display: none;
        }
        
        .tab-content.active {
            display: block;
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
        }
        
        .radio-list,
        .playlist-list,
        .album-list,
        .mv-list,
        .song-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .radio-item,
        .playlist-item,
        .album-item,
        .mv-item,
        .song-item {
            background: #f9f9f9;
            border-radius: 8px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .radio-item:hover,
        .playlist-item:hover,
        .album-item:hover,
        .mv-item:hover,
        .song-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }
        
        .radio-cover,
        .playlist-cover,
        .album-cover,
        .mv-cover,
        .song-cover {
            width: 100%;
            aspect-ratio: 1;
            overflow: hidden;
            position: relative;
        }
        
        .play-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s;
            color: #fff;
            font-size: 24px;
        }
        
        .song-item:hover .play-overlay {
            opacity: 1;
        }
        
        .song-duration {
            font-size: 12px;
            color: #999;
            margin-top: 4px;
        }
        
        .radio-cover img,
        .playlist-cover img,
        .album-cover img,
        .mv-cover img,
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .radio-info,
        .playlist-info,
        .album-info,
        .mv-info,
        .song-info {
            padding: 12px;
        }
        
        .radio-name,
        .playlist-name,
        .album-name,
        .mv-name,
        .song-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .radio-desc,
        .playlist-desc,
        .album-desc,
        .mv-desc,
        .song-desc {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        .loading {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .no-data {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            background: #f5f5f5;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            margin-bottom: 20px;
            transition: all 0.3s;
        }
        
        .back-btn:hover {
            background: #e0e0e0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="user-contents-page">
            <button class="back-btn" onclick="goBack()">
                <i class="fas fa-arrow-left"></i>
                返回
            </button>
            
            <!-- 歌手信息区域 -->
            <div class="user-info-section">
                <div class="user-avatar-large">
                    <img id="userAvatar" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=artist%20avatar%2C%20high%20quality&image_size=square" alt="歌手头像">
                </div>
                <div class="user-info-content">
                    <div class="user-name-large" id="userName">加载中...</div>
                    <div class="user-meta">
                        <div class="user-meta-item">
                            <span>歌曲: <span id="songCount">0</span></span>
                        </div>
                        <div class="user-meta-item">
                            <span>专辑: <span id="albumCount">0</span></span>
                        </div>
                        <div class="user-meta-item">
                            <span>MV: <span id="mvCount">0</span></span>
                        </div>
                        <div class="user-meta-item">
                            <span>播放: <span id="playCount">0</span></span>
                        </div>
                    </div>
                    <div class="user-buttons">
                        <button class="follow-btn" id="followBtn">关注</button>
                    </div>
                </div>
            </div>
            
            <!-- 标签页导航 -->
            <div class="tabs">
                <button class="tab" id="tab-songs" onclick="switchTab('songs')">单曲</button>
                <button class="tab" id="tab-albums" onclick="switchTab('albums')">专辑</button>
                <button class="tab" id="tab-mvs" onclick="switchTab('mvs')">MV</button>
            </div>
            
            <!-- 标签页内容 -->
            <div id="content-songs" class="tab-content">
                <div class="section-title">单曲列表</div>
                <div id="songList" class="song-list">
                    <div class="loading">加载中...</div>
                </div>
            </div>
            
            <div id="content-albums" class="tab-content">
                <div class="section-title">专辑列表</div>
                <div id="albumList" class="album-list">
                    <div class="loading">加载中...</div>
                </div>
            </div>
            
            <div id="content-mvs" class="tab-content">
                <div class="section-title">MV列表</div>
                <div id="mvList" class="mv-list">
                    <div class="loading">加载中...</div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        console.log('=== JavaScript开始执行 ===');
        console.log('当前URL:', window.location.href);
        console.log('URL参数:', window.location.search);
        
        const urlParams = new URLSearchParams(window.location.search);
        const userId = urlParams.get('id');
        let currentTab = 'songs';
        
        console.log('歌手ID:', userId);
        console.log('歌手ID类型:', typeof userId);
        console.log('歌手ID是否为空:', !userId);
        
        async function init() {
            console.log('=== init函数开始执行 ===');
            
            if (!userId || userId === 'null' || userId === '') {
                console.error('歌手ID不存在');
                document.getElementById('userName').textContent = '歌手ID不存在';
                document.getElementById('songList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                document.getElementById('albumList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                document.getElementById('mvList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                return;
            }
            
            console.log('歌手ID验证通过，开始加载数据');
            
            console.log('开始加载歌手信息');
            await loadUserInfo();
            
            const type = urlParams.get('type');
            console.log('URL中的type参数:', type);
            if (type) {
                switchTab(type);
            } else {
                switchTab('songs');
            }
        }
        
        async function loadUserInfo() {
            console.log('=== loadUserInfo函数开始执行 ===');
            console.log('请求URL:', 'http://localhost:3000/artist/detail?id=' + userId);
            
            try {
                const response = await fetch('http://localhost:3000/artist/detail?id=' + userId);
                console.log('响应状态:', response.status);
                const data = await response.json();
                console.log('歌手数据:', data);
                
                if (data.code === 200 && data.data && data.data.artist) {
                    const artist = data.data.artist;
                    const artistName = artist.name || '未知歌手';
                    const artistAvatar = artist.picUrl || artist.coverImgUrl || artist.avatar || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=artist%20avatar%2C%20high%20quality&image_size=square';
                    
                    document.getElementById('userName').textContent = artistName;
                    document.getElementById('userAvatar').src = artistAvatar;
                    
                    if (artist.musicSize !== undefined) {
                        document.getElementById('songCount').textContent = artist.musicSize || 0;
                    }
                    if (artist.albumSize !== undefined) {
                        document.getElementById('albumCount').textContent = artist.albumSize || 0;
                    }
                    if (artist.mvSize !== undefined) {
                        document.getElementById('mvCount').textContent = artist.mvSize || 0;
                    }
                    if (artist.playCount !== undefined) {
                        document.getElementById('playCount').textContent = formatNumber(artist.playCount || 0);
                    }
                } else {
                    console.error('歌手数据格式错误');
                }
            } catch (error) {
                console.error('加载歌手信息失败:', error);
            }
        }
        
        function formatNumber(num) {
            if (!num && num !== 0) return '0';
            if (num >= 100000000) {
                return (num / 100000000).toFixed(1) + '亿';
            } else if (num >= 10000) {
                return (num / 10000).toFixed(1) + '万';
            }
            return num.toString();
        }
        
        function switchTab(tabName) {
            console.log('=== switchTab函数开始执行 ===');
            console.log('切换到标签页:', tabName);
            
            currentTab = tabName;
            
            document.querySelectorAll('.tab').forEach(function(tab) {
                tab.classList.remove('active');
            });
            document.querySelectorAll('.tab-content').forEach(function(content) {
                content.classList.remove('active');
            });
            
            var tabElement = document.getElementById('tab-' + tabName);
            var contentElement = document.getElementById('content-' + tabName);
            
            console.log('tab元素:', tabElement);
            console.log('content元素:', contentElement);
            
            if (tabElement) {
                tabElement.classList.add('active');
            }
            if (contentElement) {
                contentElement.classList.add('active');
            }
            
            console.log('开始加载标签页数据');
            
            switch (tabName) {
                case 'songs':
                    console.log('加载单曲数据');
                    if (document.getElementById('songList') && document.getElementById('songList').innerHTML.indexOf('加载中') !== -1) {
                        loadArtistSongs();
                    }
                    break;
                case 'albums':
                    console.log('加载专辑数据');
                    if (document.getElementById('albumList') && document.getElementById('albumList').innerHTML.indexOf('加载中') !== -1) {
                        loadArtistAlbums();
                    }
                    break;
                case 'mvs':
                    console.log('加载MV数据');
                    if (document.getElementById('mvList') && document.getElementById('mvList').innerHTML.indexOf('加载中') !== -1) {
                        loadArtistMvs();
                    }
                    break;
            }
        }
        
        async function loadArtistSongs() {
            console.log('=== loadArtistSongs函数开始执行 ===');
            console.log('请求URL:', 'http://localhost:3000/artist/songs?id=' + userId + '&limit=50&offset=0');
            
            if (!userId) {
                console.error('歌手ID不存在，无法加载单曲');
                document.getElementById('songList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                return;
            }
            
            try {
                const response = await fetch('http://localhost:3000/artist/songs?id=' + userId + '&limit=50&offset=0');
                console.log('响应状态:', response.status);
                const data = await response.json();
                console.log('单曲数据:', data);
                
                if (data.code === 200 && data.songs && data.songs.length > 0) {
                    console.log('单曲数量:', data.songs.length);
                    renderSongs(data.songs);
                } else {
                    console.log('暂无单曲数据');
                    document.getElementById('songList').innerHTML = '<div class="no-data">暂无单曲</div>';
                }
            } catch (error) {
                console.error('加载单曲失败:', error);
                document.getElementById('songList').innerHTML = '<div class="no-data">加载失败</div>';
            }
        }
        
        async function loadArtistAlbums() {
            console.log('=== loadArtistAlbums函数开始执行 ===');
            console.log('请求URL:', 'http://localhost:3000/artist/album?id=' + userId + '&limit=50');
            
            if (!userId) {
                console.error('歌手ID不存在，无法加载专辑');
                document.getElementById('albumList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                return;
            }
            
            try {
                const response = await fetch('http://localhost:3000/artist/album?id=' + userId + '&limit=50');
                console.log('响应状态:', response.status);
                const data = await response.json();
                console.log('专辑数据:', data);
                
                if (data.code === 200 && data.hotAlbums && data.hotAlbums.length > 0) {
                    renderAlbums(data.hotAlbums);
                } else {
                    document.getElementById('albumList').innerHTML = '<div class="no-data">暂无专辑</div>';
                }
            } catch (error) {
                console.error('加载专辑失败:', error);
                document.getElementById('albumList').innerHTML = '<div class="no-data">加载失败</div>';
            }
        }
        
        async function loadArtistMvs() {
            console.log('=== loadArtistMvs函数开始执行 ===');
            console.log('请求URL:', 'http://localhost:3000/artist/mv?id=' + userId + '&limit=50');
            
            if (!userId) {
                console.error('歌手ID不存在，无法加载MV');
                document.getElementById('mvList').innerHTML = '<div class="no-data">歌手ID不存在</div>';
                return;
            }
            
            try {
                const response = await fetch('http://localhost:3000/artist/mv?id=' + userId + '&limit=50');
                console.log('响应状态:', response.status);
                const data = await response.json();
                console.log('MV数据:', data);
                
                if (data.code === 200 && data.mvs && data.mvs.length > 0) {
                    renderMvs(data.mvs);
                } else {
                    document.getElementById('mvList').innerHTML = '<div class="no-data">暂无MV</div>';
                }
            } catch (error) {
                console.error('加载MV失败:', error);
                document.getElementById('mvList').innerHTML = '<div class="no-data">加载失败</div>';
            }
        }
        
        function renderSongs(songs) {
            console.log('=== renderSongs函数开始执行 ===');
            console.log('单曲数据:', songs);
            
            var container = document.getElementById('songList');
            var html = '';
            
            for (var i = 0; i < songs.length; i++) {
                var song = songs[i];
                var picUrl = song.al && song.al.picUrl ? song.al.picUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=song%20cover%2C%20high%20quality&image_size=square';
                var name = song.name || '未知歌曲';
                var artistName = song.ar && song.ar.length > 0 ? song.ar[0].name : '未知歌手';
                var albumName = song.al && song.al.name ? song.al.name : '未知专辑';
                var duration = song.dt ? Math.floor(song.dt / 1000) : 0;
                var minutes = Math.floor(duration / 60);
                var seconds = duration % 60;
                var durationStr = (minutes < 10 ? '0' + minutes : minutes) + ':' + (seconds < 10 ? '0' + seconds : seconds);
                
                html += '<div class="song-item" onclick="playSong(' + song.id + ')">';
                html += '<div class="song-cover">';
                html += '<img src="' + picUrl + '" alt="' + name + '">';
                html += '<div class="play-overlay"><i class="fas fa-play"></i></div>';
                html += '</div>';
                html += '<div class="song-info">';
                html += '<div class="song-name">' + name + '</div>';
                html += '<div class="song-desc">' + artistName + ' - ' + albumName + '</div>';
                html += '<div class="song-duration">' + durationStr + '</div>';
                html += '</div>';
                html += '</div>';
            }
            
            container.innerHTML = html;
            console.log('单曲渲染完成');
        }
        
        function renderAlbums(albums) {
            console.log('=== renderAlbums函数开始执行 ===');
            console.log('专辑数据:', albums);
            
            var container = document.getElementById('albumList');
            var html = '';
            
            for (var i = 0; i < albums.length; i++) {
                var album = albums[i];
                var picUrl = album.picUrl || album.blurPicUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=album%20cover%2C%20high%20quality&image_size=square';
                var name = album.name || '未知专辑';
                var size = album.size || 0;
                
                html += '<div class="album-item" onclick="window.location.href=\'album-detail.jsp?id=' + album.id + '\'">';
                html += '<div class="album-cover">';
                html += '<img src="' + picUrl + '" alt="' + name + '">';
                html += '</div>';
                html += '<div class="album-info">';
                html += '<div class="album-name">' + name + '</div>';
                html += '<div class="album-desc">' + size + ' 首歌曲</div>';
                html += '</div>';
                html += '</div>';
            }
            
            container.innerHTML = html;
            console.log('专辑渲染完成');
        }
        
        function renderMvs(mvs) {
            console.log('=== renderMvs函数开始执行 ===');
            console.log('MV数据:', mvs);
            
            var container = document.getElementById('mvList');
            var html = '';
            
            for (var i = 0; i < mvs.length; i++) {
                var mv = mvs[i];
                var coverUrl = mv.cover || mv.imgurl || mv.imgurl16v9 || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=mv%20cover%2C%20high%20quality&image_size=square';
                var name = mv.name || '未知MV';
                var playCount = mv.playCount || 0;
                
                html += '<div class="mv-item" onclick="window.location.href=\'mv-detail.jsp?id=' + mv.id + '\'">';
                html += '<div class="mv-cover">';
                html += '<img src="' + coverUrl + '" alt="' + name + '">';
                html += '</div>';
                html += '<div class="mv-info">';
                html += '<div class="mv-name">' + name + '</div>';
                html += '<div class="mv-desc">' + playCount + ' 次播放</div>';
                html += '</div>';
                html += '</div>';
            }
            
            container.innerHTML = html;
            console.log('MV渲染完成');
        }
        
        function playSong(songId) {
            console.log('播放歌曲:', songId);
            alert('播放歌曲ID: ' + songId);
        }
        
        function goBack() {
            window.history.back();
        }
        
        init();
    </script>
</body>
</html>