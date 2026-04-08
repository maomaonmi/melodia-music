<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>音乐播放器</title>
    <link rel="stylesheet" type="text/css" href="${contextPath}/static/css/common.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: transparent;
            overflow: hidden;
        }
        
        /* 嵌入模式下的播放器栏样式 */
        .player-bar {
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            height: 80px;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            align-items: center;
            padding: 0 20px;
            z-index: 9999;
            box-shadow: 0 -4px 20px rgba(0, 0, 0, 0.3);
        }
        
        .player-bar.embedded {
            /* position: relative; */
            border-radius: 12px 12px 0 0;
        }
        
        /* 热门话题栏 */
        .hot-topics-bar {
            position: absolute;
            top: -35px;
            left: 0;
            right: 0;
            height: 35px;
            background: linear-gradient(90deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.9));
            display: flex;
            align-items: center;
            padding: 0 20px;
            overflow: hidden;
        }
        
        .hot-topics-title {
            color: #fff;
            font-size: 14px;
            font-weight: bold;
            margin-right: 15px;
            white-space: nowrap;
        }
        
        .hot-topics-scroll {
            flex: 1;
            overflow: hidden;
            mask-image: linear-gradient(to right, transparent, black 10%, black 90%, transparent);
        }
        
        .hot-topics-track {
            display: flex;
            gap: 30px;
            animation: scrollTopics 30s linear infinite;
        }
        
        @keyframes scrollTopics {
            0% { transform: translateX(0); }
            100% { transform: translateX(-50%); }
        }
        
        .hot-topic-item {
            color: rgba(255, 255, 255, 0.9);
            font-size: 13px;
            white-space: nowrap;
            cursor: pointer;
            transition: color 0.3s;
        }
        
        .hot-topic-item:hover {
            color: #fff;
        }
        
        /* 播放器信息 */
        .player-info {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 250px;
            flex-shrink: 0;
        }
        
        .player-cover {
            width: 50px;
            height: 50px;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
        }
        
        .player-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .player-song {
            overflow: hidden;
        }
        
        .player-song-title {
            color: #fff;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .player-song-artist {
            color: rgba(255, 255, 255, 0.6);
            font-size: 12px;
            margin-top: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        /* 播放控制 */
        .player-controls {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            padding: 0 20px;
        }
        
        .player-main-controls {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .player-btn {
            background: rgba(255, 255, 255, 0.1);
            border: none;
            color: #fff;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            cursor: pointer;
            font-size: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s;
        }
        
        .player-btn:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: scale(1.1);
        }
        
        .player-btn.play-btn {
            width: 44px;
            height: 44px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            font-size: 16px;
        }
        
        .player-btn.play-btn:hover {
            background: linear-gradient(135deg, #764ba2 0%, #667eea 100%);
        }
        
        .player-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-left: 15px;
        }
        
        .player-action-btn {
            background: transparent;
            border: none;
            color: rgba(255, 255, 255, 0.6);
            font-size: 16px;
            cursor: pointer;
            padding: 5px;
            transition: all 0.3s;
        }
        
        .player-action-btn:hover {
            color: #fff;
            transform: scale(1.1);
        }
        
        .playlist-toggle-btn {
            background: rgba(255, 255, 255, 0.1);
            border: none;
            color: #fff;
            padding: 8px 12px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            margin-left: 10px;
            transition: all 0.3s;
        }
        
        .playlist-toggle-btn:hover {
            background: rgba(255, 255, 255, 0.2);
        }
        
        /* 进度条 */
        .player-progress {
            display: flex;
            align-items: center;
            gap: 10px;
            width: 100%;
            max-width: 500px;
        }
        
        .player-time {
            color: rgba(255, 255, 255, 0.6);
            font-size: 12px;
            min-width: 40px;
            text-align: center;
        }
        
        .progress-bar {
            flex: 1;
            height: 4px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 2px;
            cursor: pointer;
            position: relative;
        }
        
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            border-radius: 2px;
            width: 0%;
            transition: width 0.1s;
        }
        
        /* 音量控制 */
        .player-volume {
            display: flex;
            align-items: center;
            gap: 10px;
            width: 150px;
            flex-shrink: 0;
        }
        
        .volume-bar {
            flex: 1;
            height: 4px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 2px;
            cursor: pointer;
            position: relative;
        }
        
        .volume-fill {
            height: 100%;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            border-radius: 2px;
            width: 70%;
        }
        
        /* 音质选择器 */
        .quality-selector {
            position: relative;
        }
        
        .quality-dropdown {
            position: absolute;
            bottom: 100%;
            right: 0;
            background: #1a1a2e;
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            padding: 8px 0;
            min-width: 120px;
            display: none;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
        }
        
        .quality-dropdown.show {
            display: block;
        }
        
        .quality-option {
            padding: 8px 16px;
            color: rgba(255, 255, 255, 0.8);
            font-size: 13px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .quality-option:hover,
        .quality-option.active {
            background: rgba(102, 126, 234, 0.3);
            color: #fff;
        }
        
        /* 播放列表面板 */
        .playlist-panel {
            position: fixed;
            bottom: 80px;
            right: 20px;
            width: 400px;
            /* height: 500px; */
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            display: none;
            flex-direction: column;
            box-shadow: 0 -4px 30px rgba(0, 0, 0, 0.4);
            z-index: 10000;
            resize: both;
            overflow: hidden;
            min-width: 300px;
            min-height: 300px;
        }
        
        .playlist-panel.show {
            display: flex;
        }
        
        .playlist-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 20px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .playlist-title {
            color: #fff;
            font-size: 16px;
            font-weight: 500;
        }
        
        .playlist-count {
            color: rgba(255, 255, 255, 0.5);
            font-size: 14px;
            margin-left: 8px;
        }
        
        .playlist-header-actions {
            display: flex;
            gap: 10px;
        }
        
        .playlist-clear-btn,
        .playlist-close-btn {
            background: transparent;
            border: none;
            color: rgba(255, 255, 255, 0.6);
            font-size: 16px;
            cursor: pointer;
            padding: 5px;
            transition: all 0.3s;
        }
        
        .playlist-clear-btn:hover,
        .playlist-close-btn:hover {
            color: #fff;
        }
        
        .playlist-container {
            flex: 1;
            display: flex;
            overflow: hidden;
        }
        
        .playlist-content {
            flex: 1;
            overflow-y: auto;
            padding: 10px;
        }
        
        .playlist-empty {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 100%;
            color: rgba(255, 255, 255, 0.4);
        }
        
        .playlist-empty-icon {
            font-size: 48px;
            margin-bottom: 10px;
        }
        
        .playlist-item {
            display: flex;
            align-items: center;
            padding: 10px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
            margin-bottom: 5px;
        }
        
        .playlist-item:hover {
            background: rgba(255, 255, 255, 0.05);
        }
        
        .playlist-item.active {
            background: rgba(102, 126, 234, 0.2);
        }
        
        .playlist-item-number {
            color: rgba(255, 255, 255, 0.4);
            font-size: 12px;
            width: 30px;
            text-align: center;
        }
        
        .playlist-item-info {
            flex: 1;
            overflow: hidden;
        }
        
        .playlist-item-title {
            color: #fff;
            font-size: 13px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .playlist-item-artist {
            color: rgba(255, 255, 255, 0.5);
            font-size: 11px;
            margin-top: 2px;
        }
        
        .playlist-item-actions {
            display: flex;
            gap: 5px;
            opacity: 0;
            transition: opacity 0.3s;
        }
        
        .playlist-item:hover .playlist-item-actions {
            opacity: 1;
        }
        
        .playlist-item-btn {
            background: transparent;
            border: none;
            color: rgba(255, 255, 255, 0.5);
            font-size: 14px;
            cursor: pointer;
            padding: 5px;
            transition: all 0.3s;
        }
        
        .playlist-item-btn:hover {
            color: #fff;
        }
        
        /* 歌词区域 */
        .lyric-content {
            width: 200px;
            border-left: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            flex-direction: column;
        }
        
        .lyric-header {
            padding: 10px 15px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .lyric-header h3 {
            color: #fff;
            font-size: 14px;
            font-weight: 500;
        }
        
        .lyric-body {
            flex: 1;
            overflow-y: auto;
            padding: 15px;
            text-align: center;
        }
        
        .lyric-line {
            color: rgba(255, 255, 255, 0.5);
            font-size: 13px;
            line-height: 2;
            transition: all 0.3s;
        }
        
        .lyric-line.active {
            color: #fff;
            font-size: 15px;
            font-weight: 500;
        }
        
        .lyric-empty {
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100%;
            color: rgba(255, 255, 255, 0.4);
            font-size: 13px;
        }
        
        /* 调整大小手柄 */
        .resize-handle {
            position: absolute;
            width: 10px;
            height: 10px;
            z-index: 10;
        }
        
        .resize-handle.nw { top: 0; left: 0; cursor: nw-resize; }
        .resize-handle.ne { top: 0; right: 0; cursor: ne-resize; }
        .resize-handle.sw { bottom: 0; left: 0; cursor: sw-resize; }
        .resize-handle.se { bottom: 0; right: 0; cursor: se-resize; }
        
        /* 滚动条样式 */
        ::-webkit-scrollbar {
            width: 6px;
            height: 6px;
        }
        
        ::-webkit-scrollbar-track {
            background: transparent;
        }
        
        ::-webkit-scrollbar-thumb {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 3px;
        }
        
        ::-webkit-scrollbar-thumb:hover {
            background: rgba(255, 255, 255, 0.3);
        }
    </style>
</head>
<body>
    <!-- 播放控制栏 -->
    <footer class="player-bar embedded" id="playerBar">
        <!-- 热门话题栏 -->
        <div class="hot-topics-bar" id="hotTopicsBar">
            <div class="hot-topics-title">热门话题</div>
            <div class="hot-topics-scroll">
                <div class="hot-topics-track" id="hotTopicsTrack">
                    <!-- 话题将通过JavaScript动态生成 -->
                </div>
            </div>
        </div>
        
        <div class="player-info">
            <div class="player-cover">
                <img id="playerCoverImg" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square" alt="当前播放">
            </div>
            <div class="player-song">
                <div class="player-song-title" id="playerSongTitle" style="cursor: pointer;" title="点击查看歌曲详情">未播放</div>
                <div class="player-song-artist" id="playerSongArtist">-</div>
            </div>
        </div>
        
        <div class="player-controls">
            <div class="player-main-controls">
                <button class="player-btn" id="playModeBtn" title="列表循环">🔁</button>
                <button class="player-btn" id="prevBtn">⏮</button>
                <button class="player-btn play-btn" id="playerPlayBtn">▶</button>
                <button class="player-btn" id="nextBtn">⏭</button>
                <button class="playlist-toggle-btn" id="playlistToggleBtn" title="播放列表">📋</button>
                <div class="player-actions">
                    <button class="player-action-btn" id="playerFavoriteBtn" title="收藏">♡</button>
                    <button class="player-action-btn" id="playerDownloadBtn" title="下载">⬇</button>
                    <button class="player-action-btn" id="playerShareBtn" title="分享">🔗</button>
                    <div class="quality-selector">
                        <button class="player-action-btn" id="qualityBtn" title="音质选择">🎧</button>
                        <div class="quality-dropdown" id="qualityDropdown">
                            <div class="quality-option active" data-quality="standard">标准音质</div>
                            <div class="quality-option" data-quality="higher">较高音质</div>
                            <div class="quality-option" data-quality="exhigh">极高音质</div>
                            <div class="quality-option" data-quality="lossless">无损音质</div>
                            <div class="quality-option" data-quality="hires">Hi-Res音质</div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="player-progress">
                <span class="player-time" id="currentTime">00:00</span>
                <div class="progress-bar" id="progressBar">
                    <div class="progress-fill" id="progressFill"></div>
                </div>
                <span class="player-time" id="totalTime">00:00</span>
            </div>
        </div>
        
        <div class="player-volume">
            <button class="player-btn" id="volumeBtn">🔊</button>
            <div class="volume-bar" id="volumeBar">
                <div class="volume-fill" id="volumeFill"></div>
            </div>
        </div>
        
        <!-- 播放列表面板 -->
        <div class="playlist-panel" id="playlistPanel">
            <div class="resize-handle nw" data-direction="nw"></div>
            <div class="resize-handle ne" data-direction="ne"></div>
            <div class="resize-handle sw" data-direction="sw"></div>
            <div class="resize-handle se" data-direction="se"></div>
            <div class="playlist-header">
                <div>
                    <span class="playlist-title">播放列表</span>
                    <span class="playlist-count" id="playlistCount">(0)</span>
                </div>
                <div class="playlist-header-actions">
                    <button class="playlist-clear-btn" id="playlistClearBtn" title="清空列表">🗑</button>
                    <button class="playlist-close-btn" id="playlistCloseBtn">✕</button>
                </div>
            </div>
            <div class="playlist-container">
                <div class="playlist-content" id="playlistContent">
                    <div class="playlist-empty">
                        <div class="playlist-empty-icon">🎵</div>
                        <div class="playlist-empty-text">播放列表为空</div>
                    </div>
                </div>
                <div class="lyric-content" id="lyricContent">
                    <div class="lyric-header">
                        <h3>歌词</h3>
                    </div>
                    <div class="lyric-body" id="lyricBody">
                        <div class="lyric-empty">
                            <div>暂无歌词</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </footer>

    <script src="${contextPath}/static/js/common.js"></script>
    <!-- 加载播放列表同步模块（postMessage 方式） -->
    <script src="${contextPath}/static/js/playlist-sync.js"></script>
    <!-- 加载播放列表 Redis 同步模块 -->
    <script src="${contextPath}/static/js/playlist-sync-redis.js"></script>
    <script>
        // 嵌入模式初始化
        document.addEventListener('DOMContentLoaded', function() {
            console.log('>>> [Player Embed] 播放器嵌入页面已加载');

            // 先初始化播放器（创建 audioElement 和绑定事件）
            if (typeof initPlayer === 'function') {
                console.log('>>> [Player Embed] 调用 initPlayer()');
                initPlayer();
            } else {
                console.error('>>> [Player Embed] initPlayer 函数未找到！');
            }

            // 检查 URL 中是否有用户ID
            const urlParams = new URLSearchParams(window.location.search);
            const uid = urlParams.get('uid') || urlParams.get('userId');

            if (uid) {
                console.log('>>> [Player Embed] 从 URL 获取到用户ID:', uid);
                // 初始化 Redis 同步模块（会自动从 Redis 获取播放列表）
                if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.init === 'function') {
                    window.PlaylistSyncRedis.init();
                }
            } else {
                // 如果没有用户ID，尝试从父页面获取
                console.log('>>> [Player Embed] URL 中没有用户ID，尝试从父页面获取');
                if (window.parent !== window) {
                    window.parent.postMessage({ type: 'playerReady' }, '*');
                    window.parent.postMessage({ type: 'requestUserId' }, '*');
                }
            }
        });

        // 接收来自父页面的消息
        window.addEventListener('message', function(event) {
            console.log('>>> [Player Embed] 收到消息:', event.data);

            if (event.data && event.data.type === 'userId') {
                console.log('>>> [Player Embed] 收到用户ID:', event.data.userId);
                // 将用户ID设置到 URL 参数中，以便 playlist-sync-redis.js 获取
                const url = new URL(window.location.href);
                url.searchParams.set('uid', event.data.userId);
                window.history.replaceState({}, '', url.toString());

                // 重新初始化 Redis 同步模块
                if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.init === 'function') {
                    console.log('>>> [Player Embed] 调用 PlaylistSyncRedis.init()');
                    window.PlaylistSyncRedis.init();
                } else {
                    console.log('>>> [Player Embed] PlaylistSyncRedis 未就绪，延迟初始化');
                    // 延迟重试
                    setTimeout(function() {
                        if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.init === 'function') {
                            window.PlaylistSyncRedis.init();
                        }
                    }, 500);
                }
            }
        });

        // 直接绑定播放按钮事件（确保嵌入页面可以正常工作）
        document.addEventListener('DOMContentLoaded', function() {
            setTimeout(function() {
                const playBtn = document.getElementById('playerPlayBtn');
                if (playBtn) {
                    // 移除之前可能绑定的事件（通过克隆节点）
                    const newPlayBtn = playBtn.cloneNode(true);
                    playBtn.parentNode.replaceChild(newPlayBtn, playBtn);

                    // 重新绑定点击事件
                    newPlayBtn.addEventListener('click', function(e) {
                        console.log('>>> [Player Embed] 播放按钮被点击（直接绑定）');
                        e.preventDefault();
                        e.stopPropagation();
                        if (typeof togglePlay === 'function') {
                            togglePlay();
                        } else {
                            console.error('>>> [Player Embed] togglePlay 函数未找到');
                        }
                    });
                    console.log('>>> [Player Embed] 播放按钮事件已直接绑定');
                }
            }, 1000);
        });
    </script>
</body>
</html>
