<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的歌单详情 - Vibe Music</title>
     <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <style type="text/css">
        /* 顶部栏 */
        .top-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 30px;
            background: linear-gradient(135deg, #f92448 0%, #e1e1e1 100%);
            padding: 20px 30px;
            /* border-radius: 16px; */
            box-shadow: 0 8px 24px rgba(215, 48, 76, 0.25);
        }

        .page-title {
            font-size: 28px;
            font-weight: 700;
            color: #fff;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .main-content {
            margin-left: 280px !important;
        }
        
        /* 歌单头部 */
        .playlist-header {
            display: flex;
            gap: 30px;
            margin-bottom: 40px;
            background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
            padding: 30px;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }
        
        .playlist-cover-large {
            width: 220px;
            height: 220px;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
            transition: transform 0.3s ease;
        }
        
        .playlist-cover-large:hover {
            transform: scale(1.05);
        }
        
        .playlist-cover-large img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .playlist-info-detail {
            flex: 1;
            display: flex;
            flex-direction: column;
        }
        
        .playlist-title-detail {
            font-size: 36px;
            font-weight: 800;
            margin-bottom: 20px;
            line-height: 1.2;
            background: linear-gradient(135deg, #fffafb 0%, #764ba2 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .playlist-meta {
            display: flex;
            align-items: center;
            gap: 20px;
            margin-bottom: 24px;
            font-size: 14px;
            opacity: 0.9;
            color: #ffffff;
        }
        
        .playlist-stats-detail {
            display: flex;
            align-items: center;
            gap: 20px;
            font-size: 14px;
            opacity: 0.9;
            color: #ffffff;
        }
        
        .playlist-description {
            background-color: rgba(255, 255, 255, 0.9);
            border-radius: 12px;
            padding: 20px;
            margin-top: 20px;
            font-size: 14px;
            line-height: 1.6;
            color: #ffffff;
            border-left: 4px solid #667eea;
        }
        
        .playlist-actions {
            margin-top: 28px;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .action-btn {
            padding: 12px 28px;
            border: none;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        
        .action-btn.primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }
        
        .action-btn.primary:hover {
            background: linear-gradient(135deg, #764ba2 0%, #667eea 100%);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
        }
        
        .action-btn.secondary {
            background-color: #fff;
            color: #333;
            border: 2px solid #e5e7eb;
        }
        
        .action-btn.secondary:hover {
            background-color: #f8f9fa;
            border-color: #667eea;
            color: #667eea;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(102, 126, 234, 0.2);
        }
        
        .action-btn.danger {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a6f 100%);
            color: #fff;
        }
        
        .action-btn.danger:hover {
            background: linear-gradient(135deg, #ee5a6f 0%, #ff6b6b 100%);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(238, 90, 111, 0.4);
        }
        
        /* 歌曲列表 */
        .song-list-container {
            background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(102, 126, 234, 0.1);
        }
        
        .song-list-header {
            display: flex;
            padding: 16px 20px;
            border-bottom: 2px solid rgba(102, 126, 234, 0.1);
            font-size: 13px;
            color: #666;
            font-weight: 600;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.05) 0%, rgba(118, 75, 162, 0.05) 100%);
            border-radius: 12px 12px 0 0;
        }
        
        .song-list-header-item {
            flex: 1;
        }
        
        .song-list-header-item:nth-child(1) {
            flex: 0 0 60px;
            text-align: center;
        }
        
        .song-list-header-item:nth-child(4) {
            flex: 0 0 120px;
            text-align: right;
        }
        
        .song-item {
            display: flex;
            align-items: center;
            padding: 16px 20px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.05);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            cursor: pointer;
            border-radius: 12px;
            margin: 4px 0;
        }
        
        .song-item:hover {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.08) 0%, rgba(118, 75, 162, 0.08) 100%);
            transform: translateX(8px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.15);
        }
        
        .song-item.playing {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.15) 0%, rgba(118, 75, 162, 0.15) 100%);
            border-left: 4px solid #667eea;
        }
        
        .song-index {
            flex: 0 0 60px;
            text-align: center;
            font-size: 15px;
            color: #999;
            font-weight: 500;
        }
        
        .song-info {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .song-cover {
            width: 48px;
            height: 48px;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease;
        }
        
        .song-item:hover .song-cover {
            transform: scale(1.1);
        }
        
        .song-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .song-details {
            flex: 1;
        }
        
        .song-name {
            font-size: 15px;
            color: #333;
            margin-bottom: 6px;
            font-weight: 500;
            transition: color 0.3s ease;
        }
        
        .song-name-link {
            font-size: 15px;
            color: #333;
            margin-bottom: 6px;
            font-weight: 500;
            transition: color 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }
        
        .song-name-link:hover {
            color: #667eea;
        }
        
        .song-cover-link {
            display: block;
            position: relative;
            overflow: hidden;
            border-radius: 8px;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .song-cover-link:hover {
            transform: scale(1.05);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
        }
        
        .song-cover-link img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }
        
        .song-item:hover .song-name {
            color: #667eea;
        }
        
        .song-artists {
            font-size: 13px;
            color: #999;
        }
        
        .song-album {
            flex: 1;
            font-size: 14px;
            color: #666;
            font-weight: 400;
        }
        
        .song-duration {
            flex: 0 0 120px;
            text-align: right;
            font-size: 14px;
            color: #999;
            font-weight: 500;
        }
        
        .song-actions {
            display: flex;
            gap: 10px;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .song-item:hover .song-actions {
            opacity: 1;
        }
        
        .song-action-btn {
            padding: 6px 16px;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
            background-color: #fff;
            color: #666;
            font-size: 12px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        .song-action-btn:hover {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            border-color: transparent;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
        }
        
        .song-action-btn.delete {
            color: #ff6b6b;
            border-color: #ffccc7;
        }
        
        .song-action-btn.delete:hover {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a6f 100%);
            color: #fff;
            border-color: transparent;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(255, 107, 107, 0.3);
        }
        
        /* VIP标识 */
        .vip-badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 10px;
            background: linear-gradient(135deg, #ffd700 0%, #ffaa00 100%);
            color: #fff;
            font-size: 11px;
            font-weight: 700;
            border-radius: 12px;
            margin-left: 8px;
            box-shadow: 0 2px 8px rgba(255, 215, 0, 0.4);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            animation: vipGlow 2s ease-in-out infinite alternate;
        }
        
        @keyframes vipGlow {
            from {
                box-shadow: 0 2px 8px rgba(255, 215, 0, 0.4);
            }
            to {
                box-shadow: 0 4px 16px rgba(255, 215, 0, 0.6);
            }
        }
        
        .vip-badge::before {
            content: '👑';
            margin-right: 4px;
            font-size: 10px;
        }
        
        /* 音质标识 */
        .quality-badge {
            display: inline-flex;
            align-items: center;
            padding: 3px 8px;
            border-radius: 8px;
            font-size: 11px;
            font-weight: 600;
            margin-left: 6px;
        }
        
        .quality-badge.standard {
            background: linear-gradient(135deg, #a8a8a8 0%, #888888 100%);
            color: #fff;
        }
        
        .quality-badge.higher {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: #fff;
        }
        
        .quality-badge.exhigh {
            background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
            color: #fff;
        }
        
        .quality-badge.lossless {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }
        
        .quality-badge.hires {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: #fff;
        }
        
        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        
        .empty-state-icon {
            font-size: 64px;
            margin-bottom: 16px;
        }
        
        .empty-state-text {
            font-size: 16px;
            margin-bottom: 24px;
        }
        
        /* 模态框 */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }
        
        .modal.active {
            display: flex;
        }
        
        .modal-content {
            background-color: #fff;
            border-radius: 12px;
            padding: 24px;
            width: 90%;
            max-width: 500px;
            max-height: 80vh;
            overflow-y: auto;
        }
        
        .modal-header {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 20px;
        }
        
        .form-group {
            margin-bottom: 16px;
        }
        
        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 8px;
        }

        #playlist-header {
            background: linear-gradient(135deg, #e35555 0%, #f5a3af 100%);
            display: flex;
            flex-direction: row;
            border-radius: 16px;
            color: #000000;
            padding: 16px 24px;
            margin: 30px 0;
            column-gap: 40px
        }

        .form-input {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #d9d9d9;
            border-radius: 6px;
            font-size: 14px;
            transition: border-color 0.2s;
        }
        
        .form-input:focus {
            outline: none;
            border-color: #1890ff;
        }
        
        .modal-actions {
            display: flex;
            gap: 12px;
            margin-top: 24px;
        }
        
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
        }
        
        .btn-primary {
            background-color: #1890ff;
            color: #fff;
        }
        
        .btn-primary:hover {
            background-color: #40a9ff;
        }
        
        .btn-secondary {
            background-color: #f5f5f5;
            color: #333;
        }
        
        .btn-secondary:hover {
            background-color: #e8e8e8;
        }
        
        .btn-success {
            background-color: #52c41a;
            color: #fff;
        }
        
        .btn-success:hover {
            background-color: #73d13d;
        }
        
        .btn-danger {
            background-color: #ff4d4f;
            color: #fff;
        }
        
        .btn-danger:hover {
            background-color: #ff7875;
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- 主内容区 -->
        <div class="main-content">
            <!-- 顶部栏 -->
            <header class="top-bar">
                <div class="logo-mobile">音乐网站</div>
                <div class="search-container">
                    <form action="search-results.jsp" method="get">
                        <input type="text" class="search-input" name="keywords" placeholder="搜索歌曲、歌手、专辑...">
                    </form>
                </div>
                <div class="user-actions">
                    <a href="login.jsp" class="login-btn">登录</a>
                    <a href="register.jsp" class="register-btn">注册</a>
                </div>
            </header>
            
            <!-- 歌单头部 -->
            <div id="playlist-header"></div>
            
            <!-- 歌曲列表 -->
            <div class="song-list-container">
                <div class="song-list-header">
                    <div class="song-list-header-item"></div>
                    <div class="song-list-header-item">歌曲</div>
                    <div class="song-list-header-item">专辑</div>
                    <div class="song-list-header-item">时长</div>
                    <div class="song-list-header-item">操作</div>
                </div>
                <div id="song-list"></div>
            </div>
        </div>
    </div>
    
    <!-- 添加歌曲模态框 -->
    <div class="modal" id="add-track-modal">
        <div class="modal-content">
            <div class="modal-header">添加歌曲</div>
            <div class="form-group">
                <label class="form-label">歌曲ID</label>
                <input type="text" class="form-input" id="add-track-ids" placeholder="多个ID用逗号分隔">
            </div>
            <div class="modal-actions">
                <button class="btn btn-success" onclick="addTracksToPlaylist()">添加</button>
                <button class="btn btn-secondary" onclick="closeAddTrackModal()">取消</button>
            </div>
        </div>
    </div>
    
    <!-- 编辑歌单模态框 -->
    <div class="modal" id="edit-playlist-modal">
        <div class="modal-content">
            <div class="modal-header">编辑歌单</div>
            <div class="form-group">
                <label class="form-label">歌单名称</label>
                <input type="text" class="form-input" id="edit-playlist-name">
            </div>
            <div class="form-group">
                <label class="form-label">描述</label>
                <textarea class="form-input" id="edit-playlist-desc" rows="3"></textarea>
            </div>
            <div class="form-group">
                <label class="form-label">标签</label>
                <input type="text" class="form-input" id="edit-playlist-tags" placeholder="多个标签用逗号分隔">
            </div>
            <div class="modal-actions">
                <button class="btn btn-primary" onclick="savePlaylistEdit()">保存</button>
                <button class="btn btn-secondary" onclick="closeEditPlaylistModal()">取消</button>
            </div>
        </div>
    </div>
    
    <script type="text/javascript">
        let playlistData = null;
        let songs = [];
        
        // 获取URL参数
        function getUrlParameter(name) {
            const urlParams = new URLSearchParams(window.location.search);
            return urlParams.get(name);
        }
        
        // 渲染歌单头部
        async function renderPlaylistHeader() {
            const playlistId = getUrlParameter('id');
            if (!playlistId) {
                document.getElementById('playlist-header').innerHTML = '<div class="empty-state"><p>歌单ID不存在</p></div>';
                return;
            }
            
            try {
                console.log('=== 获取歌单详情 ===');
                console.log('playlistId:', playlistId);
                console.log('contextPath:', contextPath);
                const url = contextPath + '/api/playlist/detail/' + playlistId;
                console.log('完整URL:', url);
                
                const response = await fetch(url);
                console.log('响应状态:', response.status);
                console.log('响应类型:', response.headers.get('content-type'));
                
                const result = await response.json();
                console.log('响应数据:', result);
                
                if (result.code === 200 && result.data && result.data.playlist) {
                    playlistData = result.data.playlist;
                    await loadSongs();
                    renderPlaylistInfo(playlistData);
                } else {
                    document.getElementById('playlist-header').innerHTML = '<div class="empty-state"><p>' + (result.message || '歌单不存在') + '</p></div>';
                }
            } catch (error) {
                console.error('获取歌单详情失败:', error);
                document.getElementById('playlist-header').innerHTML = '<div class="empty-state"><p>加载失败</p></div>';
            }
        }
        
        // 渲染歌单信息
        function renderPlaylistInfo(playlist) {
            const container = document.getElementById('playlist-header');
            
            const coverUrl = playlist.coverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20minimalist&image_size=square';
            const trackCount = songs.length;
            const createTime = new Date(playlist.createTime).toLocaleDateString();
            
            container.innerHTML = '<div class="playlist-cover-large">' +
                       '<img src="' + coverUrl + '" alt="' + playlist.name + '">' +
                       '</div>' +
                       '<div class="playlist-info-detail">' +
                       '<h1 class="playlist-title-detail">' + playlist.name + '</h1>' +
                       '<div class="playlist-meta">' +
                       '<span>创建于 ' + createTime + '</span>' +
                       '</div>' +
                       '<div class="playlist-stats-detail">' +
                       '<span>' + trackCount + ' 首歌曲</span>' +
                       '</div>' +
                       (playlist.description ? ('<div class="playlist-description">' + playlist.description + '</div>') : '') +
                       '<div class="playlist-actions">' +
                       '<button class="action-btn primary" onclick="playAllSongs()">' +
                       '<span>▶</span>' +
                       '<span>播放全部</span>' +
                       '</button>' +
                       '<button class="action-btn secondary" onclick="showAddTrackModal()">' +
                       '<span>➕</span>' +
                       '<span>添加歌曲</span>' +
                       '</button>' +
                       '<button class="action-btn secondary" onclick="showEditPlaylistModal()">' +
                       '<span>✏️</span>' +
                       '<span>编辑</span>' +
                       '</button>' +
                       '<button class="action-btn danger" onclick="deletePlaylist()">' +
                       '<span>🗑️</span>' +
                       '<span>删除歌单</span>' +
                       '</button>' +
                       '</div>' +
                       '</div>';
        }
        
        // 加载歌曲列表
        async function loadSongs() {
            const container = document.getElementById('song-list');
            const playlistId = getUrlParameter('id');
            
            try {
                const response = await fetch(contextPath + '/api/playlist/tracks/' + playlistId);
                const result = await response.json();
                
                if (result.code === 200 && result.data) {
                    songs = result.data.tracks || [];
                    renderSongs();
                    updateTrackCount();
                } else {
                    songs = [];
                    renderSongs();
                    updateTrackCount();
                }
            } catch (error) {
                console.error('获取歌曲列表失败:', error);
                songs = [];
                renderSongs();
                updateTrackCount();
            }
        }
        
        // 更新歌曲数量显示
        function updateTrackCount() {
            const trackCountElement = document.querySelector('.playlist-stats-detail span');
            if (trackCountElement) {
                trackCountElement.textContent = songs.length + ' 首歌曲';
            }
        }
        
        // 渲染歌曲列表
        function renderSongs() {
            const container = document.getElementById('song-list');
            
            if (!songs || songs.length === 0) {
                container.innerHTML = '<div class="empty-state">' +
                       '<div class="empty-state-icon">🎵</div>' +
                       '<p class="empty-state-text">暂无歌曲</p>' +
                       '<button class="btn btn-primary" onclick="showAddTrackModal()" style="margin-top: 16px;">添加歌曲</button>' +
                       '</div>';
                return;
            }
            
            const currentSongId = playerState.currentSong ? playerState.currentSong.id : null;
            
            container.innerHTML = songs.map((song, index) => {
                const isPlaying = currentSongId === song.trackId;
                const songDetailUrl = contextPath + '/song-detail.jsp?id=' + song.trackId;
                return '<div class="song-item' + (isPlaying ? ' playing' : '') + '">' +
                       '<div class="song-index">' + (isPlaying ? '▶' : (index + 1)) + '</div>' +
                       '<div class="song-info">' +
                       '<div class="song-cover">' +
                       '<a href="' + songDetailUrl + '" class="song-cover-link">' +
                       '<img src="' + (song.trackCoverUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20minimalist&image_size=square') + '" alt="' + song.trackName + '">' +
                       '</a>' +
                       '</div>' +
                       '<div class="song-details">' +
                       '<a href="' + songDetailUrl + '" class="song-name-link">' + song.trackName + '</a>' +
                       '<div class="song-artists">' + (song.trackArtists || '未知歌手') + '</div>' +
                       '</div>' +
                       '</div>' +
                       '<div class="song-album">' + (song.trackAlbum || '未知专辑') + '</div>' +
                       '<div class="song-duration">' + formatDuration(song.trackDuration) + '</div>' +
                       '<div class="song-actions">' +
                       '<button class="song-action-btn" onclick="playSong(' + index + ')">' + (isPlaying ? '暂停' : '播放') + '</button>' +
                       '<button class="song-action-btn delete" onclick="removeSong(' + index + ')">删除</button>' +
                       '</div>' +
                       '</div>';
            }).join('');
        }
        
        // 播放全部
        function playAllSongs() {
            if (songs.length === 0) {
                alert('歌单中没有歌曲');
                return;
            }
            
            // 设置播放列表
            const playlist = songs.map(song => ({
                id: song.trackId,
                name: song.trackName,
                artists: song.trackArtists,
                album: song.trackAlbum,
                coverUrl: song.trackCoverUrl,
                duration: song.trackDuration
            }));
            
            setPlaylist(playlist, 0);
            playSongInPlayer(playlist[0]);
            renderSongs();
        }
        
        // 播放歌曲
        function playSong(index) {
            const song = songs[index];
            const currentSongId = playerState.currentSong ? playerState.currentSong.id : null;
            
            // 如果点击的是当前正在播放的歌曲，则暂停/继续
            if (currentSongId === song.trackId) {
                togglePlay();
                renderSongs();
                return;
            }
            
            // 设置播放列表
            const playlist = songs.map(s => ({
                id: s.trackId,
                name: s.trackName,
                artists: s.trackArtists,
                album: s.trackAlbum,
                coverUrl: s.trackCoverUrl,
                duration: s.trackDuration
            }));
            
            setPlaylist(playlist, index);
            
            // 播放歌曲
            const songToPlay = {
                id: song.trackId,
                name: song.trackName,
                artists: song.trackArtists,
                album: song.trackAlbum,
                coverUrl: song.trackCoverUrl,
                duration: song.trackDuration
            };
            
            playSongInPlayer(songToPlay);
            renderSongs();
        }
        
        // 添加歌曲
        async function addTracksToPlaylist() {
            const trackIds = document.getElementById('add-track-ids').value.trim();
            if (!trackIds) {
                alert('请输入歌曲ID');
                return;
            }
            
            const playlistId = getUrlParameter('id');
            
            try {
                const idArray = trackIds.split(',').map(id => id.trim()).filter(id => id);
                
                for (const trackId of idArray) {
                    const response = await fetch(contextPath + '/api/netease/song/detail?ids=' + trackId);
                    const result = await response.json();
                    
                    if (result.code === 200 && result.data && result.data.songs && result.data.songs.length > 0) {
                        const track = result.data.songs[0];
                        
                        const requestBody = {
                            playlistId: playlistId,
                            trackId: track.id,
                            trackName: track.name,
                            trackArtists: track.ar ? track.ar.map(a => a.name).join(', ') : '',
                            trackAlbum: track.al ? track.al.name : '',
                            trackCoverUrl: track.al ? track.al.picUrl : '',
                            trackDuration: track.dt
                        };
                        
                        const addResponse = await fetch(contextPath + '/api/playlist/tracks/add', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/json',
                            },
                            body: JSON.stringify(requestBody)
                        });
                        
                        const addResult = await addResponse.json();
                        if (addResult.code !== 200) {
                            alert('添加歌曲 ' + trackId + ' 失败: ' + addResult.message);
                            continue; // 继续处理下一个歌曲，而不是终止整个函数
                        }
                    } else {
                        alert('歌曲ID ' + trackId + ' 不存在');
                        return;
                    }
                }
                
                alert('添加歌曲成功！');
                closeAddTrackModal();
                await loadSongs();
            } catch (error) {
                console.error('添加歌曲失败:', error);
                alert('添加失败，请检查网络连接');
            }
        }
        
        // 删除歌曲
        async function removeSong(index) {
            if (!confirm('确定要删除这首歌曲吗？')) {
                return;
            }
            
            const song = songs[index];
            const playlistId = getUrlParameter('id');
            
            try {
                const requestBody = {
                    playlistId: playlistId,
                    trackId: song.trackId
                };
                
                const response = await fetch(contextPath + '/api/playlist/tracks/remove', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const result = await response.json();
                
                if (result.code === 200) {
                    songs.splice(index, 1);
                    renderSongs();
                    updateTrackCount();
                } else {
                    alert(result.message || '删除失败');
                }
            } catch (error) {
                console.error('删除歌曲失败:', error);
                alert('删除失败，请检查网络连接');
            }
        }
        
        // 编辑歌单
        function showEditPlaylistModal() {
            if (!playlistData) return;
            
            document.getElementById('edit-playlist-name').value = playlistData.name || '';
            document.getElementById('edit-playlist-desc').value = playlistData.description || '';
            document.getElementById('edit-playlist-tags').value = playlistData.tags || '';
            document.getElementById('edit-playlist-modal').classList.add('active');
        }
        
        function closeEditPlaylistModal() {
            document.getElementById('edit-playlist-modal').classList.remove('active');
        }
        
        async function savePlaylistEdit() {
            const name = document.getElementById('edit-playlist-name').value.trim();
            const description = document.getElementById('edit-playlist-desc').value.trim();
            const tags = document.getElementById('edit-playlist-tags').value.trim();
            
            if (!name) {
                alert('请输入歌单名称');
                return;
            }
            
            const playlistId = getUrlParameter('id');
            
            try {
                const requestBody = {
                    id: playlistId,
                    name: name,
                    description: description,
                    tags: tags
                };
                
                const response = await fetch('/api/playlist/update', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const result = await response.json();
                
                if (result.code === 200) {
                    alert('保存成功！');
                    closeEditPlaylistModal();
                    renderPlaylistHeader();
                } else {
                    alert(result.message || '保存失败');
                }
            } catch (error) {
                console.error('保存失败:', error);
                alert('保存失败，请检查网络连接');
            }
        }
        
        // 删除歌单
        async function deletePlaylist() {
            if (!confirm('确定要删除这个歌单吗？')) {
                return;
            }
            
            const playlistId = getUrlParameter('id');
            
            try {
                const requestBody = {
                    id: playlistId
                };
                
                const response = await fetch('/api/playlist/delete', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const result = await response.json();
                
                if (result.code === 200) {
                    alert('删除成功！');
                    window.location.href = 'my-music.jsp';
                } else {
                    alert(result.message || '删除失败');
                }
            } catch (error) {
                console.error('删除失败:', error);
                alert('删除失败，请检查网络连接');
            }
        }
        
        // 添加歌曲模态框
        function showAddTrackModal() {
            document.getElementById('add-track-modal').classList.add('active');
        }
        
        function closeAddTrackModal() {
            document.getElementById('add-track-modal').classList.remove('active');
        }
        
        // 格式化时长
        function formatDuration(milliseconds) {
            const seconds = Math.floor(milliseconds / 1000);
            const minutes = Math.floor(seconds / 60);
            const remainingSeconds = seconds % 60;
            return minutes + ':' + remainingSeconds.toString().padStart(2, '0');
        }
        
        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            renderPlaylistHeader();
            
            // 注册播放状态变化回调
            if (typeof onPlayStateChange === 'function') {
                onPlayStateChange(function(currentSong, isPlaying) {
                    renderSongs();
                });
            }
        });
    </script>
</body>
</html>
