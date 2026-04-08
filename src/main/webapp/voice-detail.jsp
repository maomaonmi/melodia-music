<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>声音详情 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .voice-detail-page {
            padding: 20px;
        }
        
        .voice-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 24px;
            display: flex;
            gap: 24px;
            color: white;
        }
        
        .voice-cover {
            width: 200px;
            height: 200px;
            border-radius: 12px;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
        }
        
        .voice-cover img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .voice-info {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .voice-name {
            font-size: 28px;
            font-weight: 600;
            margin-bottom: 12px;
        }
        
        .voice-podcast {
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 8px;
        }
        
        .voice-podcast a {
            color: white;
            text-decoration: underline;
        }
        
        .voice-meta {
            display: flex;
            gap: 20px;
            font-size: 13px;
            opacity: 0.85;
            margin-bottom: 20px;
        }
        
        .voice-actions {
            display: flex;
            gap: 12px;
        }
        
        .play-btn {
            padding: 12px 32px;
            background: white;
            color: #ec4141;
            border: none;
            border-radius: 25px;
            font-size: 15px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .play-btn:hover {
            transform: scale(1.05);
        }
        
        .action-btn {
            padding: 12px 24px;
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: none;
            border-radius: 25px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        
        .action-btn:hover {
            background: rgba(255, 255, 255, 0.35);
        }
        
        .voice-content {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            margin-bottom: 24px;
        }
        
        .voice-content-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .voice-description {
            font-size: 14px;
            color: #666;
            line-height: 1.8;
            white-space: pre-wrap;
        }
        
        .voice-audio-player {
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
            margin-bottom: 24px;
        }
        
        .audio-progress {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
        }
        
        .audio-progress-bar {
            flex: 1;
            height: 4px;
            background: #e5e7eb;
            border-radius: 2px;
            cursor: pointer;
            position: relative;
        }
        
        .audio-progress-fill {
            height: 100%;
            background: #ec4141;
            border-radius: 2px;
            width: 0%;
            position: relative;
        }
        
        .audio-progress-fill::after {
            content: '';
            position: absolute;
            right: -6px;
            top: 50%;
            transform: translateY(-50%);
            width: 12px;
            height: 12px;
            background: #ec4141;
            border-radius: 50%;
            opacity: 0;
            transition: opacity 0.2s ease;
        }
        
        .audio-progress-bar:hover .audio-progress-fill::after {
            opacity: 1;
        }
        
        .audio-time {
            font-size: 12px;
            color: #999;
            min-width: 45px;
        }
        
        .audio-controls {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
        }
        
        .control-btn {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: #f5f5f5;
            border: none;
            font-size: 16px;
            cursor: pointer;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .control-btn:hover {
            background: #eee;
        }
        
        .control-btn.main {
            width: 56px;
            height: 56px;
            background: #ec4141;
            color: white;
            font-size: 22px;
        }
        
        .control-btn.main:hover {
            background: #d63636;
        }
        
        .loading-state, .error-state {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .loading-state i, .error-state i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .related-voices {
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .related-title {
            font-size: 16px;
            font-weight: 600;
            color: #333;
            margin-bottom: 16px;
        }
        
        .related-item {
            display: flex;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid #f5f5f5;
            cursor: pointer;
            transition: background 0.2s ease;
        }
        
        .related-item:hover {
            background: #fafafa;
        }
        
        .related-item:last-child {
            border-bottom: none;
        }
        
        .related-cover {
            width: 48px;
            height: 48px;
            border-radius: 6px;
            margin-right: 12px;
            object-fit: cover;
        }
        
        .related-info {
            flex: 1;
        }
        
        .related-name {
            font-size: 14px;
            color: #333;
            margin-bottom: 4px;
        }
        
        .related-meta {
            font-size: 12px;
            color: #999;
        }
        
        .related-duration {
            font-size: 12px;
            color: #999;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="voice-detail-page">
                    <div id="voice-content">
                        <div class="loading-state">
                            <i>⏳</i>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let voiceId = null;
        let voiceData = null;
        let audioElement = null;
        let isPlaying = false;
        
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            voiceId = urlParams.get('id');
            
            if (voiceId) {
                loadVoiceDetail();
            } else {
                document.getElementById('voice-content').innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>未找到声音信息</p>
                    </div>
                `;
            }
            
            if (typeof onPlayStateChange === 'function') {
                onPlayStateChange(function(song, isPlaying) {
                    updatePlayState();
                });
            }
        });
        
        async function loadVoiceDetail() {
            try {
                const response = await fetch(`http://localhost:3000/dj/program/detail?id=${voiceId}`);
                const data = await response.json();
                
                console.log('声音详情响应:', data);
                
                if (data.code === 200 && data.program) {
                    voiceData = data.program;
                    renderVoiceDetail(voiceData);
                    initAudio();
                } else {
                    document.getElementById('voice-content').innerHTML = `
                        <div class="error-state">
                            <i>😔</i>
                            <p>加载失败: ${data.msg || data.message || '未知错误'}</p>
                        </div>
                    `;
                }
            } catch (error) {
                console.error('加载声音详情失败:', error);
                document.getElementById('voice-content').innerHTML = `
                    <div class="error-state">
                        <i>❌</i>
                        <p>网络错误，请检查连接</p>
                    </div>
                `;
            }
        }
        
        function renderVoiceDetail(voice) {
            const name = voice.name || voice.mainSong?.name || '未知声音';
            const cover = voice.coverUrl || voice.picUrl || voice.mainSong?.al?.picUrl || voice.radio?.picUrl || 'https://via.placeholder.com/200x200?text=🎙️';
            const description = voice.description || voice.desc || voice.radio?.desc || '暂无介绍';
            const duration = voice.duration || voice.mainSong?.dt || 0;
            const playCount = voice.listenerCount || voice.playCount || 0;
            const createTime = voice.createTime || voice.scheduledPublishTime;
            const radioId = voice.radio?.id || voice.radioId;
            const radioName = voice.radio?.name || voice.radioName || '未知播客';
            
            document.title = name + ' - Vibe Music';
            
            const container = document.getElementById('voice-content');
            container.innerHTML = `
                <div class="voice-header">
                    <div class="voice-cover">
                        <img src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/200x200?text=🎙️'">
                    </div>
                    <div class="voice-info">
                        <div class="voice-name">${name}</div>
                        <div class="voice-podcast">
                            播客：<a href="podcast-detail.jsp?id=${radioId}">${radioName}</a>
                        </div>
                        <div class="voice-meta">
                            <span>▶ ${formatPlayCount(playCount)}次播放</span>
                            <span>⏱ ${formatDuration(duration)}</span>
                            ${createTime ? `<span>📅 ${formatDate(createTime)}</span>` : ''}
                        </div>
                        <div class="voice-actions">
                            <button class="play-btn" onclick="togglePlay()">
                                <span id="playIcon">▶</span>
                                <span id="playText">播放</span>
                            </button>
                            <button class="action-btn" onclick="addToPlaylist()">添加到播放列表</button>
                        </div>
                    </div>
                </div>
                
                <div class="voice-audio-player">
                    <div class="audio-progress">
                        <span class="audio-time" id="voiceCurrentTime">00:00</span>
                        <div class="audio-progress-bar" id="voiceProgressBar" onclick="seekAudio(event)">
                            <div class="audio-progress-fill" id="voiceProgressFill"></div>
                        </div>
                        <span class="audio-time" id="voiceTotalTime">${formatDuration(duration)}</span>
                    </div>
                    <div class="audio-controls">
                        <button class="control-btn" onclick="seekBackward()">⏪</button>
                        <button class="control-btn main" id="mainPlayBtn" onclick="togglePlay()">▶</button>
                        <button class="control-btn" onclick="seekForward()">⏩</button>
                    </div>
                </div>
                
                <div class="voice-content">
                    <div class="voice-content-title">声音介绍</div>
                    <div class="voice-description">${description}</div>
                </div>
                
                <div class="related-voices" id="relatedVoices">
                    <div class="related-title">该播客其他声音</div>
                    <div id="relatedList">
                        <p style="color: #999; font-size: 14px;">加载中...</p>
                    </div>
                </div>
            `;
            
            if (radioId) {
                loadRelatedVoices(radioId);
            }
        }
        
        function initAudio() {
            if (!voiceData) return;
            
            const song = {
                id: voiceData.id || voiceData.mainSong?.id || voiceId,
                name: voiceData.name || voiceData.mainSong?.name || '未知声音',
                ar: [{ name: voiceData.radio?.name || '播客' }],
                al: { picUrl: voiceData.coverUrl || voiceData.picUrl || voiceData.mainSong?.al?.picUrl || voiceData.radio?.picUrl },
                dt: voiceData.duration || voiceData.mainSong?.dt || 0
            };
            
            if (typeof playerState !== 'undefined') {
                if (playerState.currentSong && playerState.currentSong.id == song.id) {
                    updatePlayState();
                }
            }
        }
        
        async function togglePlay() {
            if (!voiceData) return;
            
            // 获取播客对应的歌曲ID
            const songId = voiceData.mainSong?.id || voiceData.id;
            
            const song = {
                id: songId,
                name: voiceData.name || voiceData.mainSong?.name || '未知声音',
                ar: [{ name: voiceData.radio?.name || '播客' }],
                al: { picUrl: voiceData.coverUrl || voiceData.picUrl || voiceData.mainSong?.al?.picUrl || voiceData.radio?.picUrl },
                dt: voiceData.duration || voiceData.mainSong?.dt || 0
            };
            
            if (typeof playerState !== 'undefined' && typeof playSongInPlayer === 'function') {
                const isCurrentVoice = playerState.currentSong && (
                    playerState.currentSong.id == song.id ||
                    playerState.currentSong.id == voiceId ||
                    playerState.currentSong.id == voiceData?.id ||
                    playerState.currentSong.id == voiceData?.mainSong?.id
                );
                
                if (isCurrentVoice) {
                    // 切换播放/暂停状态
                    const audioEl = playerState.audioElement;
                    if (!audioEl) {
                        console.error('音频元素未初始化');
                        return;
                    }
                    if (playerState.isPlaying) {
                        audioEl.pause();
                        playerState.isPlaying = false;
                    } else {
                        audioEl.play();
                        playerState.isPlaying = true;
                    }
                    // 更新UI
                    if (typeof updatePlayButton === 'function') {
                        updatePlayButton();
                    }
                    if (typeof notifyPlayStateChange === 'function') {
                        notifyPlayStateChange();
                    }
                } else {
                    // 先获取音频URL
                    try {
                        console.log('[VIP] 获取播客音频URL:', songId);
                        // 【VIP修复】使用 /song/url/v1 接口并传递Cookie
                        // 【关键修复】Cookie通过URL参数传递，因为浏览器禁止在fetch中设置Cookie请求头
                        const neteaseCookie = localStorage.getItem('netease_cookie') || '';
                        let apiUrl = (typeof contextPath !== 'undefined' ? contextPath : '') + '/api/netease/song/url/v1?id=' + songId + '&level=exhigh';
                        if (neteaseCookie) {
                            apiUrl += '&cookie=' + encodeURIComponent(neteaseCookie);
                        }
                        console.log('[VIP] 请求URL:', apiUrl);
                        console.log('[VIP] Cookie长度:', neteaseCookie.length);

                        const response = await fetch(apiUrl);
                        const data = await response.json();
                        console.log('[VIP] 音频URL响应:', data);
                        
                        if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
                            const audioUrl = data.data.data[0].url;
                            const freeTrialInfo = data.data.data[0].freeTrialInfo;
                            
                            if (freeTrialInfo) {
                                console.warn('[VIP] 警告：当前为试听模式');
                            } else {
                                console.log('[VIP] VIP权限正常');
                            }
                            
                            if (audioUrl) {
                                song.url = audioUrl;
                                playerState.playlist = [song];
                                playerState.currentIndex = 0;
                                playSongInPlayer(song);
                            } else {
                                alert('该播客暂无音频资源');
                            }
                        } else {
                            alert('获取音频失败，请稍后重试');
                        }
                    } catch (error) {
                        console.error('[VIP] 获取音频URL失败:', error);
                        alert('获取音频失败，请检查网络连接');
                    }
                }
                setTimeout(updatePlayState, 100);
            } else {
                alert('播放器未加载，请刷新页面重试');
            }
        }
        
        function updatePlayState() {
            if (typeof playerState === 'undefined') return;
            
            const playIcon = document.getElementById('playIcon');
            const playText = document.getElementById('playText');
            const mainPlayBtn = document.getElementById('mainPlayBtn');
            const currentTimeEl = document.getElementById('voiceCurrentTime');
            const progressFill = document.getElementById('voiceProgressFill');
            
            const isCurrentVoice = playerState.currentSong && (
                playerState.currentSong.id == voiceId || 
                playerState.currentSong.id == voiceData?.id || 
                playerState.currentSong.id == voiceData?.mainSong?.id
            );
            
            if (playerState.isPlaying && isCurrentVoice) {
                if (playIcon) playIcon.textContent = '⏸';
                if (playText) playText.textContent = '暂停';
                if (mainPlayBtn) mainPlayBtn.textContent = '⏸';
                isPlaying = true;
                
                if (playerState.audioElement && playerState.duration > 0) {
                    if (currentTimeEl) currentTimeEl.textContent = formatDuration(playerState.audioElement.currentTime * 1000);
                    if (progressFill) {
                        progressFill.style.width = (playerState.audioElement.currentTime / playerState.duration * 100) + '%';
                    }
                }
            } else {
                if (playIcon) playIcon.textContent = '▶';
                if (playText) playText.textContent = '播放';
                if (mainPlayBtn) mainPlayBtn.textContent = '▶';
                isPlaying = false;
            }
        }
        
        function seekAudio(event) {
            if (typeof playerState === 'undefined' || !playerState.audioElement) return;
            
            const progressBar = document.getElementById('voiceProgressBar');
            const rect = progressBar.getBoundingClientRect();
            const percent = (event.clientX - rect.left) / rect.width;
            const duration = playerState.duration || voiceData?.duration || 0;
            
            if (duration > 0) {
                playerState.audioElement.currentTime = percent * duration;
            }
        }
        
        function seekBackward() {
            if (typeof playerState === 'undefined' || !playerState.audioElement) return;
            playerState.audioElement.currentTime = Math.max(0, playerState.audioElement.currentTime - 10);
        }
        
        function seekForward() {
            if (typeof playerState === 'undefined' || !playerState.audioElement) return;
            playerState.audioElement.currentTime = Math.min(playerState.duration, playerState.audioElement.currentTime + 10);
        }
        
        function addToPlaylist() {
            if (!voiceData) return;
            
            const song = {
                id: voiceData.id || voiceData.mainSong?.id || voiceId,
                name: voiceData.name || voiceData.mainSong?.name || '未知声音',
                ar: [{ name: voiceData.radio?.name || '播客' }],
                al: { picUrl: voiceData.coverUrl || voiceData.picUrl || voiceData.mainSong?.al?.picUrl || voiceData.radio?.picUrl },
                dt: voiceData.duration || voiceData.mainSong?.dt || 0
            };
            
            if (typeof playerState !== 'undefined') {
                playerState.playlist.push(song);
                alert('已添加到播放列表');
            }
        }
        
        async function loadRelatedVoices(radioId) {
            try {
                const response = await fetch(`http://localhost:3000/dj/program?rid=${radioId}&limit=10`);
                const data = await response.json();
                
                console.log('相关声音响应:', data);
                
                const container = document.getElementById('relatedList');
                
                if (data.code === 200 && data.programs && data.programs.length > 0) {
                    const voices = data.programs.filter(v => v.id != voiceId).slice(0, 5);
                    
                    if (voices.length > 0) {
                        container.innerHTML = voices.map(voice => {
                            const name = voice.name || voice.mainSong?.name || '未知声音';
                            const cover = voice.coverUrl || voice.picUrl || voice.mainSong?.al?.picUrl || 'https://via.placeholder.com/48x48?text=🎙️';
                            const duration = voice.duration || voice.mainSong?.dt || 0;
                            const playCount = voice.listenerCount || voice.playCount || 0;
                            
                            return `
                                <div class="related-item" onclick="window.location.href='voice-detail.jsp?id=${voice.id}'">
                                    <img class="related-cover" src="${cover}" alt="${name}" onerror="this.src='https://via.placeholder.com/48x48?text=🎙️'">
                                    <div class="related-info">
                                        <div class="related-name">${name}</div>
                                        <div class="related-meta">▶ ${formatPlayCount(playCount)}</div>
                                    </div>
                                    <div class="related-duration">${formatDuration(duration)}</div>
                                </div>
                            `;
                        }).join('');
                    } else {
                        container.innerHTML = '<p style="color: #999; font-size: 14px;">暂无其他声音</p>';
                    }
                } else {
                    container.innerHTML = '<p style="color: #999; font-size: 14px;">暂无其他声音</p>';
                }
            } catch (error) {
                console.error('加载相关声音失败:', error);
            }
        }
        
        function formatDuration(ms) {
            if (!ms) return '00:00';
            const totalSeconds = Math.floor(ms / 1000);
            const hours = Math.floor(totalSeconds / 3600);
            const mins = Math.floor((totalSeconds % 3600) / 60);
            const secs = totalSeconds % 60;
            
            if (hours > 0) {
                return `${hours}:${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
            }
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
        
        function formatDate(timestamp) {
            if (!timestamp) return '';
            const date = new Date(timestamp);
            return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
        }
        
        setInterval(function() {
            if (typeof playerState !== 'undefined' && playerState.isPlaying) {
                updatePlayState();
            }
        }, 500);
    </script>
</body>
</html>
