<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI声音克隆 - 音乐网站</title>

    <script>
        window.contextPath = '${pageContext.request.contextPath}';
    </script>

    <%@ include file="common.jsp" %>

    <style>
        /* AI声音克隆页面专用样式 */
        .voice-clone-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 40px 20px;
        }

        .voice-clone-header {
            text-align: center;
            margin-bottom: 50px;
        }

        .voice-clone-header h1 {
            font-size: 42px;
            font-weight: 700;
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 15px;
        }

        .voice-clone-header p {
            font-size: 18px;
            color: #666;
            max-width: 600px;
            margin: 0 auto;
            line-height: 1.6;
        }

        /* 主功能区域 */
        .voice-clone-main {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 40px;
            margin-bottom: 50px;
        }

        @media (max-width: 900px) {
            .voice-clone-main {
                grid-template-columns: 1fr;
            }
        }

        /* 录音区域 */
        .recording-section {
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 20px;
            padding: 40px;
            color: #fff;
            position: relative;
            overflow: hidden;
        }

        .recording-section::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,215,0,0.1) 0%, transparent 70%);
            animation: rotate 20s linear infinite;
        }

        @keyframes rotate {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

        .recording-title {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            position: relative;
            z-index: 1;
        }

        .recording-visualizer {
            height: 150px;
            background: rgba(0,0,0,0.3);
            border-radius: 12px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            z-index: 1;
        }

        .recording-waves {
            display: flex;
            align-items: center;
            gap: 4px;
            height: 60px;
        }

        .recording-wave {
            width: 4px;
            background: linear-gradient(180deg, #FFD700 0%, #FFA500 100%);
            border-radius: 2px;
            animation: wave 1s ease-in-out infinite;
        }

        .recording-wave:nth-child(1) { height: 20px; animation-delay: 0s; }
        .recording-wave:nth-child(2) { height: 40px; animation-delay: 0.1s; }
        .recording-wave:nth-child(3) { height: 60px; animation-delay: 0.2s; }
        .recording-wave:nth-child(4) { height: 40px; animation-delay: 0.3s; }
        .recording-wave:nth-child(5) { height: 20px; animation-delay: 0.4s; }

        @keyframes wave {
            0%, 100% { transform: scaleY(0.5); }
            50% { transform: scaleY(1); }
        }

        .recording-waves.recording .recording-wave {
            animation-play-state: running;
        }

        .recording-waves:not(.recording) .recording-wave {
            animation-play-state: paused;
        }

        .recording-status {
            text-align: center;
            font-size: 16px;
            color: rgba(255,255,255,0.7);
            margin-bottom: 20px;
            position: relative;
            z-index: 1;
        }

        .recording-controls {
            display: flex;
            justify-content: center;
            gap: 20px;
            position: relative;
            z-index: 1;
        }

        .record-btn {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            border: none;
            background: linear-gradient(135deg, #ff4d4f 0%, #ff7875 100%);
            color: #fff;
            font-size: 32px;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 4px 15px rgba(255,77,79,0.4);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .record-btn:hover {
            transform: scale(1.05);
            box-shadow: 0 6px 20px rgba(255,77,79,0.5);
        }

        .record-btn.recording {
            background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
            animation: pulse 1.5s infinite;
        }

        @keyframes pulse {
            0%, 100% { box-shadow: 0 4px 15px rgba(82,196,26,0.4); }
            50% { box-shadow: 0 4px 25px rgba(82,196,26,0.6); }
        }

        .control-btn {
            padding: 12px 24px;
            border-radius: 25px;
            border: 2px solid rgba(255,255,255,0.3);
            background: transparent;
            color: #fff;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s;
        }

        .control-btn:hover {
            background: rgba(255,255,255,0.1);
            border-color: rgba(255,255,255,0.5);
        }

        .control-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* 歌曲选择区域 */
        .song-selection-section {
            background: #fff;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        }

        .song-selection-title {
            font-size: 24px;
            font-weight: 600;
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .song-search-box {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }

        .song-search-input {
            flex: 1;
            padding: 12px 16px;
            border: 2px solid #e5e7eb;
            border-radius: 12px;
            font-size: 14px;
            transition: all 0.3s;
        }

        .song-search-input:focus {
            outline: none;
            border-color: #FFD700;
        }

        .song-search-btn {
            padding: 12px 24px;
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            color: #fff;
            border: none;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }

        .song-search-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(255,215,0,0.3);
        }

        .selected-song-info {
            background: linear-gradient(135deg, #f0f9ff 0%, #e6f7ff 100%);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
            border-left: 4px solid #FFD700;
        }

        .selected-song-name {
            font-size: 18px;
            font-weight: 600;
            color: #333;
            margin-bottom: 5px;
        }

        .selected-song-artist {
            font-size: 14px;
            color: #666;
        }

        .song-list {
            max-height: 300px;
            overflow-y: auto;
        }

        .song-item {
            display: flex;
            align-items: center;
            padding: 12px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
            margin-bottom: 8px;
        }

        .song-item:hover {
            background: #f5f5f5;
        }

        .song-item.selected {
            background: linear-gradient(135deg, #fff7e6 0%, #ffe7ba 100%);
            border: 1px solid #FFD700;
        }

        .song-item-cover {
            width: 50px;
            height: 50px;
            border-radius: 8px;
            object-fit: cover;
            margin-right: 12px;
        }

        .song-item-info {
            flex: 1;
        }

        .song-item-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
        }

        .song-item-artist {
            font-size: 12px;
            color: #666;
        }

        /* 提交按钮区域 */
        .submit-section {
            text-align: center;
            margin-top: 40px;
        }

        .submit-btn {
            padding: 16px 48px;
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            color: #fff;
            border: none;
            border-radius: 30px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 4px 15px rgba(255,215,0,0.3);
        }

        .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255,215,0,0.4);
        }

        .submit-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        /* 历史记录区域 */
        .history-section {
            background: #fff;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        }

        .history-title {
            font-size: 24px;
            font-weight: 600;
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .history-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px;
        }

        .history-item {
            background: #f8f9fa;
            border-radius: 12px;
            padding: 20px;
            transition: all 0.3s;
        }

        .history-item:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .history-item-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        .history-item-status {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .history-item-status.pending {
            background: #fff7e6;
            color: #fa8c16;
        }

        .history-item-status.processing {
            background: #e6f7ff;
            color: #1890ff;
        }

        .history-item-status.completed {
            background: #f6ffed;
            color: #52c41a;
        }

        .history-item-status.failed {
            background: #fff1f0;
            color: #ff4d4f;
        }

        .history-item-date {
            font-size: 12px;
            color: #999;
        }

        .history-item-song {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }

        .history-item-actions {
            display: flex;
            gap: 10px;
            margin-top: 12px;
        }

        .history-item-btn {
            padding: 8px 16px;
            border-radius: 20px;
            border: none;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.3s;
        }

        .history-item-btn.play {
            background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
            color: #fff;
        }

        .history-item-btn.download {
            background: #f0f0f0;
            color: #666;
        }

        .history-item-btn.delete {
            background: #fff1f0;
            color: #ff4d4f;
            border: 1px solid #ffccc7;
        }

        .history-item-btn.delete:hover {
            background: #ff4d4f;
            color: #fff;
        }

        /* 加载层 */
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.8);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 10000;
        }

        .loading-overlay.show {
            display: flex;
        }

        .loading-content {
            text-align: center;
            color: #fff;
        }

        .loading-title {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 20px;
        }

        .loading-spinner {
            width: 60px;
            height: 60px;
            border: 4px solid rgba(255,215,0,0.3);
            border-top-color: #FFD700;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        .loading-status {
            font-size: 16px;
            color: rgba(255,255,255,0.7);
        }

        /* 结果播放器 */
        .result-player {
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 20px;
            padding: 40px;
            margin-top: 30px;
            text-align: center;
            color: #fff;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
        }

        .result-player-title {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 30px;
            color: #FFD700;
            text-shadow: 0 2px 10px rgba(255,215,0,0.3);
        }

        .result-player-song {
            font-size: 18px;
            color: rgba(255,255,255,0.8);
            margin-bottom: 25px;
            padding: 15px;
            background: rgba(255,255,255,0.05);
            border-radius: 12px;
        }

        .result-player audio {
            width: 100%;
            max-width: 600px;
            margin-bottom: 25px;
            border-radius: 30px;
        }

        .result-player audio::-webkit-media-controls-panel {
            background: rgba(255,255,255,0.1);
        }

        .result-player-actions {
            display: flex;
            justify-content: center;
            gap: 20px;
            flex-wrap: wrap;
        }

        .result-player-btn {
            padding: 14px 28px;
            border-radius: 30px;
            border: none;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .result-player-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 20px rgba(0,0,0,0.3);
        }

        .result-player-btn.download {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }

        .result-player-btn.share {
            background: transparent;
            color: #fff;
            border: 2px solid rgba(255,255,255,0.3);
        }

        .result-player-btn.share:hover {
            background: rgba(255,255,255,0.1);
            border-color: rgba(255,255,255,0.5);
        }

        .result-player-btn.new {
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            color: #fff;
        }
    </style>
</head>
<body>
    <div class="voice-clone-container">
        <!-- 页面标题 -->
        <div class="voice-clone-header">
            <h1>🎭 AI 声音克隆</h1>
            <p>录制你的声音，让 AI 学习你的声线，然后用你的声音演唱任意歌曲！</p>
        </div>

        <!-- 主功能区域 -->
        <div class="voice-clone-main">
            <!-- 录音区域 -->
            <div class="recording-section">
                <div class="recording-title">
                    <span>🎤</span>
                    <span>录制你的声音</span>
                </div>
                <div class="recording-visualizer">
                    <div class="recording-waves" id="recordingWaves">
                        <div class="recording-wave"></div>
                        <div class="recording-wave"></div>
                        <div class="recording-wave"></div>
                        <div class="recording-wave"></div>
                        <div class="recording-wave"></div>
                    </div>
                </div>
                <div class="recording-status" id="recordingStatus">点击按钮开始录音</div>
                <div class="recording-controls">
                    <button class="record-btn" id="recordBtn" onclick="toggleRecording()">🎙️</button>
                    <button class="control-btn" id="playBtn" onclick="playRecording()" disabled>▶️ 播放</button>
                    <button class="control-btn" id="clearBtn" onclick="clearRecording()" disabled>🗑️ 清除</button>
                </div>
            </div>

            <!-- 歌曲选择区域 -->
            <div class="song-selection-section">
                <div class="song-selection-title">
                    <span>🎵</span>
                    <span>选择要演唱的歌曲</span>
                </div>
                <div class="song-search-box">
                    <input type="text" class="song-search-input" id="songSearchInput" placeholder="搜索歌曲名称或歌手...">
                    <button class="song-search-btn" onclick="searchSongs()">搜索</button>
                </div>
                <div class="selected-song-info" id="selectedSongInfo" style="display: none;">
                    <div class="selected-song-name" id="selectedSongName">-</div>
                    <div class="selected-song-artist" id="selectedSongArtist">-</div>
                </div>
                <div class="song-list" id="songList">
                    <div style="text-align: center; padding: 40px; color: #999;">
                        搜索歌曲开始选择
                    </div>
                </div>
            </div>
        </div>

        <!-- 提交按钮 -->
        <div class="submit-section">
            <button class="submit-btn" id="submitBtn" onclick="submitVoiceClone()" disabled>
                🎭 开始 AI 声音克隆
            </button>
        </div>

        <!-- 结果播放器（初始隐藏） -->
        <div class="result-player" id="resultPlayer" style="display: none;">
            <div class="result-player-title">✨ AI 歌手化完成</div>
            <div class="result-player-song" id="resultSongInfo"></div>
            <audio id="resultAudio" controls></audio>
            <div class="result-player-actions">
                <button class="result-player-btn download" onclick="downloadResult()">
                    <span>⬇️</span>
                    <span>下载作品</span>
                </button>
                <button class="result-player-btn share" onclick="shareResult()">
                    <span>📤</span>
                    <span>分享作品</span>
                </button>
                <button class="result-player-btn new" onclick="resetAndNew()">
                    <span>🎭</span>
                    <span>再来一首</span>
                </button>
            </div>
        </div>

        <!-- 历史记录 -->
        <div class="history-section">
            <div class="history-title">
                <span>📜</span>
                <span>克隆历史</span>
            </div>
            <div class="history-list" id="historyList">
                <!-- 历史记录将通过 JavaScript 动态生成 -->
            </div>
        </div>
    </div>

    <!-- 加载层 -->
    <div class="loading-overlay" id="loadingOverlay">
        <div class="loading-content">
            <div class="loading-title">🎭 AI 声音克隆中</div>
            <div class="loading-spinner"></div>
            <div class="loading-status" id="loadingStatus">正在上传录音...</div>
        </div>
    </div>

    <script>
        // 全局变量
        let mediaRecorder = null;
        let recordedChunks = [];
        let recordingBlob = null;
        let isRecording = false;
        let selectedSong = null;
        let currentTaskId = null;

        // 页面加载完成后初始化
        document.addEventListener('DOMContentLoaded', function() {
            loadHistory();
        });

        // 切换录音状态
        async function toggleRecording() {
            if (isRecording) {
                stopRecording();
            } else {
                await startRecording();
            }
        }

        // 开始录音
        async function startRecording() {
            try {
                const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
                mediaRecorder = new MediaRecorder(stream);
                recordedChunks = [];

                mediaRecorder.ondataavailable = (e) => {
                    if (e.data.size > 0) {
                        recordedChunks.push(e.data);
                    }
                };

                mediaRecorder.onstop = () => {
                    recordingBlob = new Blob(recordedChunks, { type: 'audio/webm' });
                    document.getElementById('playBtn').disabled = false;
                    document.getElementById('clearBtn').disabled = false;
                    document.getElementById('recordingStatus').textContent = '录音完成，可以播放或提交';
                    updateSubmitButton();
                };

                mediaRecorder.start();
                isRecording = true;

                // 更新 UI
                document.getElementById('recordBtn').classList.add('recording');
                document.getElementById('recordBtn').textContent = '⏹️';
                document.getElementById('recordingStatus').textContent = '正在录音...';
                document.getElementById('recordingWaves').classList.add('recording');

            } catch (err) {
                console.error('启动录音失败:', err);
                alert('无法访问麦克风，请检查权限设置');
            }
        }

        // 停止录音
        function stopRecording() {
            if (mediaRecorder && mediaRecorder.state !== 'inactive') {
                mediaRecorder.stop();
                mediaRecorder.stream.getTracks().forEach(track => track.stop());
            }

            isRecording = false;
            document.getElementById('recordBtn').classList.remove('recording');
            document.getElementById('recordBtn').textContent = '🎙️';
            document.getElementById('recordingWaves').classList.remove('recording');
        }

        // 播放录音
        function playRecording() {
            if (!recordingBlob) return;

            const audio = new Audio(URL.createObjectURL(recordingBlob));
            audio.play();
        }

        // 清除录音
        function clearRecording() {
            recordingBlob = null;
            recordedChunks = [];
            document.getElementById('playBtn').disabled = true;
            document.getElementById('clearBtn').disabled = true;
            document.getElementById('recordingStatus').textContent = '点击按钮开始录音';
            updateSubmitButton();
        }

        // 搜索歌曲
        async function searchSongs() {
            const keyword = document.getElementById('songSearchInput').value.trim();
            if (!keyword) {
                alert('请输入搜索关键词');
                return;
            }

            const container = document.getElementById('songList');
            container.innerHTML = '<div style="text-align: center; padding: 40px;">搜索中...</div>';

            try {
                const contextPath = window.contextPath || '';
                const response = await fetch(contextPath + '/api/netease/search?keywords=' + encodeURIComponent(keyword) + '&type=1&limit=10');
                const result = await response.json();

                const songs = extractSongsFromResponse(result);
                if (songs && songs.length > 0) {
                    renderSongList(songs);
                } else {
                    container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">未找到相关歌曲</div>';
                }
            } catch (error) {
                console.error('搜索失败:', error);
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">搜索失败，请重试</div>';
            }
        }

        // 渲染歌曲列表
        function renderSongList(songs) {
            const container = document.getElementById('songList');

            if (songs.length === 0) {
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">未找到相关歌曲</div>';
                return;
            }

            container.innerHTML = songs.map(song => {
                // 处理不同的数据结构
                const songId = song.id;
                const songName = song.name || '';
                // 歌手可能是 artists 或 ar
                const artists = song.artists || song.ar || [];
                const artistName = artists.length > 0 ? (artists[0].name || '') : '未知歌手';
                // 专辑封面可能是 album.picUrl 或 al.picUrl
                const album = song.album || song.al || {};
                const picUrl = album.picUrl || 'https://via.placeholder.com/50';

                const safeSongName = escapeHtml(songName);
                const safeArtistName = escapeHtml(artistName);

                return `
                    <div class="song-item" onclick="selectSong(\${songId}, '\${safeSongName}', '\${safeArtistName}', '\${picUrl}')">
                        <img class="song-item-cover" src="\${picUrl}" alt="\${safeSongName}">
                        <div class="song-item-info">
                            <div class="song-item-name">\${safeSongName}</div>
                            <div class="song-item-artist">\${safeArtistName}</div>
                        </div>
                    </div>
                `;
            }).join('');
        }

        // 从响应中提取歌曲列表
        function extractSongsFromResponse(data) {
            if (!data) return null;

            // 处理不同返回格式
            // 格式: data.data.result.songs (嵌套格式)
            if (data.code === 200 && data.data) {
                if (data.data.result && data.data.result.songs && Array.isArray(data.data.result.songs)) {
                    return data.data.result.songs;
                }
            }

            // 格式1: data.result.songs
            if (data.code === 200 && data.result && data.result.songs && Array.isArray(data.result.songs)) {
                return data.result.songs;
            }
            // 格式2: data.data.songs
            if (data.code === 200 && data.data && data.data.songs && Array.isArray(data.data.songs)) {
                return data.data.songs;
            }
            // 格式3: data.songs
            if (data.songs && Array.isArray(data.songs)) {
                return data.songs;
            }

            console.log('无法识别的数据格式:', data);
            return null;
        }

        // 选择歌曲
        function selectSong(id, name, artist, picUrl) {
            selectedSong = { id, name, artist, picUrl };

            // 更新选中样式
            document.querySelectorAll('.song-item').forEach(item => item.classList.remove('selected'));
            event.currentTarget.classList.add('selected');

            // 更新选中信息显示
            document.getElementById('selectedSongName').textContent = name;
            document.getElementById('selectedSongArtist').textContent = artist;
            document.getElementById('selectedSongInfo').style.display = 'block';

            updateSubmitButton();
        }

        // 更新提交按钮状态
        function updateSubmitButton() {
            const btn = document.getElementById('submitBtn');
            if (recordingBlob && selectedSong) {
                btn.disabled = false;
            } else {
                btn.disabled = true;
            }
        }

        // 提交声音克隆任务
        async function submitVoiceClone() {
            if (!recordingBlob || !selectedSong) {
                alert('请先完成录音并选择歌曲');
                return;
            }

            const btn = document.getElementById('submitBtn');
            btn.disabled = true;
            btn.textContent = '处理中...';

            showLoading('正在上传录音...');

            try {
                const formData = new FormData();
                formData.append('file', recordingBlob, 'recording.wav');
                formData.append('songId', selectedSong.id);
                formData.append('userId', 'user_' + Date.now());

                const contextPath = window.contextPath || '';
                const response = await fetch(contextPath + '/api/netease/voice/clone', {
                    method: 'POST',
                    body: formData
                });

                const result = await response.json();

                if (result.code === 200 && result.data) {
                    currentTaskId = result.data.taskId;
                    saveToHistory(currentTaskId, selectedSong);
                    pollTaskStatus(currentTaskId);
                } else {
                    throw new Error(result.message || '提交失败');
                }

            } catch (error) {
                console.error('提交任务失败:', error);
                hideLoading();
                alert('提交任务失败: ' + error.message);
                btn.disabled = false;
                btn.textContent = '🎭 开始 AI 声音克隆';
            }
        }

        // 轮询任务状态
        async function pollTaskStatus(taskId) {
            const maxRetries = 60;
            let retries = 0;

            const checkStatus = async () => {
                try {
                    const contextPath = window.contextPath || '';
                    const response = await fetch(contextPath + '/api/netease/voice/clone/status?taskId=' + taskId);
                    const result = await response.json();

                    if (result.code === 200 && result.data) {
                        const status = result.data.status;
                        const message = result.data.message || '处理中...';

                        updateLoadingStatus(message);

                        if (status === 'ready' || status === 'completed') {
                            hideLoading();
                            // 兼容 url 和 resultUrl 两种字段名
                            const resultUrl = result.data.url || result.data.resultUrl;
                            showResult(resultUrl);
                            updateHistoryStatus(taskId, 'completed', resultUrl);
                            document.getElementById('submitBtn').textContent = '✅ 已完成';
                            return;
                        } else if (status === 'failed' || status === 'error') {
                            hideLoading();
                            alert('AI 声音克隆失败: ' + message);
                            updateHistoryStatus(taskId, 'failed');
                            document.getElementById('submitBtn').disabled = false;
                            document.getElementById('submitBtn').textContent = '🎭 开始 AI 声音克隆';
                            return;
                        }
                    }

                    retries++;
                    if (retries < maxRetries) {
                        setTimeout(checkStatus, 2000);
                    } else {
                        hideLoading();
                        alert('处理超时，请稍后查看历史记录');
                        document.getElementById('submitBtn').disabled = false;
                        document.getElementById('submitBtn').textContent = '🎭 开始 AI 声音克隆';
                    }

                } catch (error) {
                    console.error('查询状态失败:', error);
                    retries++;
                    if (retries < maxRetries) {
                        setTimeout(checkStatus, 2000);
                    }
                }
            };

            checkStatus();
        }

        // 显示加载层
        function showLoading(message) {
            document.getElementById('loadingStatus').textContent = message;
            document.getElementById('loadingOverlay').classList.add('show');
        }

        // 更新加载状态
        function updateLoadingStatus(message) {
            document.getElementById('loadingStatus').textContent = message;
        }

        // 隐藏加载层
        function hideLoading() {
            document.getElementById('loadingOverlay').classList.remove('show');
        }

        // 显示结果
        function showResult(resultUrl, songInfo) {
            const player = document.getElementById('resultPlayer');
            const audio = document.getElementById('resultAudio');
            const songInfoDiv = document.getElementById('resultSongInfo');

            // 添加时间戳防止缓存
            audio.src = resultUrl + '?t=' + Date.now();

            // 显示歌曲信息
            if (songInfo) {
                songInfoDiv.innerHTML = '🎵 <strong>' + escapeHtml(songInfo.name) + '</strong> - ' + escapeHtml(songInfo.artist);
            } else if (selectedSong) {
                songInfoDiv.innerHTML = '🎵 <strong>' + escapeHtml(selectedSong.name) + '</strong> - ' + escapeHtml(selectedSong.artist);
            } else {
                songInfoDiv.innerHTML = '🎵 AI 演唱作品';
            }

            player.style.display = 'block';
            player.scrollIntoView({ behavior: 'smooth' });

            // 监听加载错误
            audio.onerror = function() {
                console.error('音频加载失败:', resultUrl);
                alert('音频加载失败，请尝试下载后播放');
            };

            // 监听加载完成
            audio.onloadedmetadata = function() {
                console.log('音频时长:', audio.duration, '秒');
                if (audio.duration === 0 || isNaN(audio.duration)) {
                    console.warn('音频时长为0，可能存在格式问题');
                }
            };

            // 自动播放
            audio.play().catch(err => {
                console.log('自动播放被阻止:', err);
            });
        }

        // 重置并开始新的克隆
        function resetAndNew() {
            // 重置录音
            recordingBlob = null;
            recordedChunks = [];
            document.getElementById('recordingStatus').textContent = '点击麦克风开始录音';
            document.getElementById('playBtn').disabled = true;
            document.getElementById('clearBtn').disabled = true;

            // 重置歌曲选择
            selectedSong = null;
            document.querySelectorAll('.song-item').forEach(item => {
                item.classList.remove('selected');
            });

            // 隐藏结果区域
            document.getElementById('resultPlayer').style.display = 'none';
            document.getElementById('resultAudio').src = '';

            // 重置提交按钮
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.disabled = true;
            submitBtn.textContent = '🎭 开始 AI 声音克隆';

            // 滚动到顶部
            document.querySelector('.voice-clone-container').scrollIntoView({ behavior: 'smooth' });
        }

        // 下载结果
        function downloadResult() {
            const audio = document.getElementById('resultAudio');
            if (audio.src) {
                const a = document.createElement('a');
                a.href = audio.src;
                // 使用 WAV 格式，因为服务器返回的是 WAV 文件
                a.download = 'AI_Singer_' + Date.now() + '.wav';
                a.click();
            }
        }

        // 分享结果
        function shareResult() {
            const text = '我用 AI 把自己的声音变成了专业歌手的演唱！快来试试吧！';
            navigator.clipboard.writeText(text).then(() => {
                alert('分享文案已复制到剪贴板！');
            });
        }

        // 保存到历史记录
        function saveToHistory(taskId, song) {
            const history = JSON.parse(localStorage.getItem('voice_clone_history') || '[]');
            history.unshift({
                taskId: taskId,
                songId: song.id,
                songName: song.name,
                songArtist: song.artist,
                timestamp: Date.now(),
                status: 'pending'
            });
            localStorage.setItem('voice_clone_history', JSON.stringify(history.slice(0, 20)));
            loadHistory();
        }

        // 更新历史记录状态
        function updateHistoryStatus(taskId, status, resultUrl) {
            const history = JSON.parse(localStorage.getItem('voice_clone_history') || '[]');
            const item = history.find(h => h.taskId === taskId);
            if (item) {
                item.status = status;
                if (resultUrl) item.resultUrl = resultUrl;
                localStorage.setItem('voice_clone_history', JSON.stringify(history));
                loadHistory();
            }
        }

        // 加载历史记录
        function loadHistory() {
            const history = JSON.parse(localStorage.getItem('voice_clone_history') || '[]');
            const container = document.getElementById('historyList');

            if (history.length === 0) {
                container.innerHTML = '<div style="text-align: center; padding: 40px; color: #999;">暂无克隆记录</div>';
                return;
            }

            container.innerHTML = history.map(item => {
                const date = new Date(item.timestamp);
                const dateStr = date.toLocaleDateString() + ' ' + date.toLocaleTimeString();

                let statusClass = item.status;
                let statusText = {
                    'pending': '等待中',
                    'processing': '处理中',
                    'completed': '已完成',
                    'failed': '失败'
                }[item.status] || item.status;

                const songName = escapeHtml(item.songName);
                const songArtist = escapeHtml(item.songArtist);
                const resultUrl = item.resultUrl || '';

                return `
                    <div class="history-item" data-task-id="\${item.taskId}">
                        <div class="history-item-header">
                            <span class="history-item-status \${statusClass}">\${statusText}</span>
                            <span class="history-item-date">\${dateStr}</span>
                        </div>
                        <div class="history-item-song">\${songName} - \${songArtist}</div>
                        <div class="history-item-actions">
                            \${item.status === 'completed' ? `
                                <button class="history-item-btn play" onclick="playHistory('\${resultUrl || ''}', '\${item.taskId}', this)">▶️ 播放</button>
                                <button class="history-item-btn download" onclick="downloadHistory('\${resultUrl || ''}', '\${item.taskId}')">⬇️ 下载</button>
                            ` : ''}
                            <button class="history-item-btn delete" onclick="deleteHistory('\${item.taskId}')">🗑️ 删除</button>
                        </div>
                    </div>
                `;
            }).join('');
        }

        // 播放历史记录
        let currentHistoryAudio = null;
        let currentPlayingButton = null;

        async function playHistory(url, taskId, btnElement) {
            // 如果没有 URL，先从服务器获取
            if (!url) {
                btnElement.innerHTML = '⏳ 加载中...';
                url = await fetchResultUrl(taskId);
                if (!url) {
                    btnElement.innerHTML = '▶️ 播放';
                    alert('无法获取音频地址');
                    return;
                }
                // 更新 localStorage
                updateHistoryStatus(taskId, 'completed', url);
            }

            // 如果点击的是当前正在播放的按钮，则暂停
            if (currentHistoryAudio && currentPlayingButton === btnElement) {
                if (currentHistoryAudio.paused) {
                    currentHistoryAudio.play();
                    btnElement.innerHTML = '⏸️ 暂停';
                } else {
                    currentHistoryAudio.pause();
                    btnElement.innerHTML = '▶️ 播放';
                }
                return;
            }

            // 停止之前的播放
            if (currentHistoryAudio) {
                currentHistoryAudio.pause();
                currentHistoryAudio.currentTime = 0;
            }
            if (currentPlayingButton) {
                currentPlayingButton.innerHTML = '▶️ 播放';
            }

            // 创建新的音频对象
            currentHistoryAudio = new Audio(url);
            currentPlayingButton = btnElement;

            // 播放
            currentHistoryAudio.play().then(() => {
                btnElement.innerHTML = '⏸️ 暂停';
            }).catch(err => {
                console.error('播放失败:', err);
                alert('播放失败，请尝试下载后播放');
                btnElement.innerHTML = '▶️ 播放';
            });

            // 播放结束
            currentHistoryAudio.onended = function() {
                btnElement.innerHTML = '▶️ 播放';
                currentHistoryAudio = null;
                currentPlayingButton = null;
            };

            // 播放错误
            currentHistoryAudio.onerror = function() {
                console.error('音频加载失败');
                alert('音频加载失败');
                btnElement.innerHTML = '▶️ 播放';
                currentHistoryAudio = null;
                currentPlayingButton = null;
            };
        }

        // 下载历史记录
        async function downloadHistory(url, taskId) {
            // 如果没有 URL，先从服务器获取
            if (!url) {
                url = await fetchResultUrl(taskId);
                if (!url) {
                    alert('无法获取音频地址');
                    return;
                }
                // 更新 localStorage
                updateHistoryStatus(taskId, 'completed', url);
            }

            const a = document.createElement('a');
            a.href = url;
            a.download = 'AI_Singer_' + Date.now() + '.wav';
            a.click();
        }

        // 从服务器获取结果 URL
        async function fetchResultUrl(taskId) {
            try {
                const contextPath = window.contextPath || '';
                const url = contextPath + '/api/netease/voice/clone/status?taskId=' + taskId;
                console.log('正在请求:', url);

                const response = await fetch(url);
                const result = await response.json();
                console.log('服务器返回:', result);

                if (result.code === 200 && result.data) {
                    console.log('找到数据:', result.data);
                    // 检查 url 或 resultUrl 字段
                    const resultUrl = result.data.url || result.data.resultUrl;
                    if (resultUrl) {
                        return resultUrl;
                    } else {
                        console.warn('数据中没有 url 或 resultUrl');
                    }
                } else {
                    console.warn('请求失败或数据为空:', result);
                }
                return null;
            } catch (error) {
                console.error('获取结果 URL 失败:', error);
                return null;
            }
        }

        // 删除历史记录
        function deleteHistory(taskId) {
            if (!confirm('确定要删除这条记录吗？')) {
                return;
            }

            const history = JSON.parse(localStorage.getItem('voice_clone_history') || '[]');
            const newHistory = history.filter(item => item.taskId !== taskId);
            localStorage.setItem('voice_clone_history', JSON.stringify(newHistory));

            // 刷新历史列表
            loadHistory();
        }

        // HTML 转义
        function escapeHtml(text) {
            if (!text) return '';
            const div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }
    </script>
</body>
</html>
