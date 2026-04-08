
    // 定义全局变量，供其他 JS 文件使用
    if (typeof window.contextPath === 'undefined') {
        window.contextPath = '';
    }
    
    // 听歌识曲功能
    document.addEventListener('DOMContentLoaded', async function() {
        // 初始化主题（异步从 Redis 获取最新主题）
        if (typeof initTheme === 'function') {
            await initTheme();
        }
        
        // ==================== Electron 桌面应用通信 ====================
        // 检测是否在 Electron 环境中
        const isElectron = () => {
            return window.require && typeof window.require === 'function';
        };
        
        console.log('[Debug] 页面加载完成');
        console.log('[Debug] window.require:', typeof window.require);
        console.log('[Debug] isElectron():', isElectron());
        
        // 初始化 Electron IPC 通信
        let ipcRenderer = null;
        if (isElectron()) {
            try {
                console.log('[Debug] 正在初始化 Electron IPC...');
                const electron = window.require('electron');
                console.log('[Debug] electron 对象:', electron);
                ipcRenderer = electron.ipcRenderer;
                console.log('[Debug] ipcRenderer:', ipcRenderer);
                console.log('[Electron] IPC 通信已初始化');
                
                // 监听来自主进程的"开始识曲"指令
                ipcRenderer.on('do-audio-match', () => {
                    console.log('[Electron] 收到悬浮球指令：开始识曲');
                    // 触发悬浮球的开始录音功能
                    const floatBtn = document.getElementById('audioMatchFloatBtn');
                    if (floatBtn && !isRecording) {
                        floatBtn.click();
                    } else if (isRecording) {
                        console.log('[Electron] 已经在录音中，忽略重复指令');
                    }
                });
                
                // 监听来自主进程的"停止识曲"指令
                ipcRenderer.on('stop-audio-match', () => {
                    console.log('[Electron] 收到悬浮球指令：停止识曲');
                    if (isRecording) {
                        stopRecording();
                    }
                });
                
                // 监听识曲完成通知
                ipcRenderer.on('match-completed', () => {
                    console.log('[Electron] 识曲完成');
                });
                
                // 监听主进程日志
                ipcRenderer.on('main-process-log', (event, message) => {
                    console.log(message);
                });
                
                // 监听请求当前歌词
                ipcRenderer.on('request-current-lyrics', () => {
                    console.log('[Electron] 收到请求：获取当前歌词');
                    console.log('[Electron] sendCurrentLyricsToDesktop 类型:', typeof sendCurrentLyricsToDesktop);
                    console.log('[Electron] window.sendCurrentLyricsToDesktop 类型:', typeof window.sendCurrentLyricsToDesktop);
                    console.log('[Electron] lyricState 类型:', typeof lyricState);
                    console.log('[Electron] window.lyricState 类型:', typeof window.lyricState);
                    
                    // 调用 common.js 中的函数发送当前歌词
                    // 使用延迟确保 common.js 已加载
                    setTimeout(() => {
                        console.log('[Electron] 延迟执行，检查函数...');
                        console.log('[Electron] sendCurrentLyricsToDesktop 类型:', typeof sendCurrentLyricsToDesktop);
                        console.log('[Electron] window.sendCurrentLyricsToDesktop 类型:', typeof window.sendCurrentLyricsToDesktop);
                        
                        if (typeof sendCurrentLyricsToDesktop === 'function') {
                            console.log('[Electron] 调用 sendCurrentLyricsToDesktop');
                            sendCurrentLyricsToDesktop();
                        } else if (typeof window.sendCurrentLyricsToDesktop === 'function') {
                            console.log('[Electron] 调用 window.sendCurrentLyricsToDesktop');
                            window.sendCurrentLyricsToDesktop();
                        } else {
                            console.log('[Electron] sendCurrentLyricsToDesktop 函数未找到，尝试直接发送');
                            // 如果函数不存在，尝试直接访问 lyricState
                            const ls = typeof lyricState !== 'undefined' ? lyricState : window.lyricState;
                            const ps = typeof playerState !== 'undefined' ? playerState : window.playerState;
                            
                            if (ls && ls.currentLines && ls.currentLines.length > 0) {
                                console.log('[Electron] 直接发送歌词，行数:', ls.currentLines.length);
                                const currentTime = (ps ? ps.currentTime : 0) * 1000;
                                const lrcText = ls.currentLines.map(line => {
                                    const minutes = Math.floor(line.time / 60000);
                                    const seconds = Math.floor((line.time % 60000) / 1000);
                                    const milliseconds = Math.floor((line.time % 1000) / 10);
                                    const timeStr = '[' + String(minutes).padStart(2, '0') + ':' + String(seconds).padStart(2, '0') + '.' + String(milliseconds).padStart(2, '0') + ']';
                                    return timeStr + line.text;
                                }).join('\n');
                                console.log('[Electron] 发送 lyrics-data 消息');
                                ipcRenderer.send('lyrics-data', {
                                    lyrics: lrcText,
                                    currentTime: currentTime / 1000
                                });
                            } else {
                                console.log('[Electron] 没有歌词数据');
                            }
                        }
                    }, 100);
                });
                
                // 监听来自主进程的"文件识别"指令
                ipcRenderer.on('do-file-match', async (event, fileData) => {
                    console.log('[Electron] 收到悬浮球指令：文件识别', fileData.name);
                    
                    try {
                        // 将 Base64 转换回 ArrayBuffer
                        const binaryString = atob(fileData.data);
                        const bytes = new Uint8Array(binaryString.length);
                        for (let i = 0; i < binaryString.length; i++) {
                            bytes[i] = binaryString.charCodeAt(i);
                        }
                        const arrayBuffer = bytes.buffer;
                        
                        // 创建 Blob
                        const blob = new Blob([arrayBuffer], { type: fileData.type || 'audio/mpeg' });
                        
                        // 调用文件识别函数
                        await matchAudioFile(blob);
                    } catch (err) {
                        console.error('[Electron] 文件识别失败:', err);
                        sendToElectron('match-failed');
                    }
                });
                
                // 监听来自主进程的"播放歌曲"指令
                ipcRenderer.on('play-song-in-main', (event, songInfo) => {
                    console.log('[Electron] 收到悬浮球指令：播放歌曲', songInfo);
                    
                    if (songInfo && songInfo.id) {
                        // 调用播放函数
                        playSong(songInfo.id, songInfo.name, songInfo.artist, songInfo.cover);
                    }
                });
                
            } catch (err) {
                console.error('[Electron] IPC 初始化失败:', err);
            }
        } else {
            console.log('[Electron] 不在 Electron 环境中，跳过 IPC 初始化');
        }
        
        // 发送消息给 Electron 主进程的辅助函数
        function sendToElectron(channel, data) {
            if (isElectron() && ipcRenderer) {
                ipcRenderer.send(channel, data);
            }
        }
        
        // 播放歌曲的包装函数（用于 Electron 悬浮球）
        async function playSong(id, name, artist, cover) {
            console.log('[playSong] 播放歌曲:', id, name, artist);
            
            try {
                // 获取歌曲详细信息
                const response = await fetch(contextPath + '/api/song/detail?id=' + id);
                const data = await response.json();
                
                if (data.code === 200 && data.data && data.data.length > 0) {
                    const songDetail = data.data[0];
                    
                    // 构造歌曲对象
                    const song = {
                        id: id,
                        name: name || songDetail.name,
                        artist: artist || (songDetail.ar ? songDetail.ar.map(a => a.name).join('/') : '未知歌手'),
                        cover: cover || (songDetail.al ? songDetail.al.picUrl : ''),
                        url: songDetail.url || (contextPath + '/api/song/url?id=' + id)
                    };
                    
                    // 调用播放器函数
                    if (typeof playSongInPlayer === 'function') {
                        await playSongInPlayer(song);
                    } else {
                        console.error('[playSong] playSongInPlayer 函数未找到');
                        // 降级处理：直接跳转
                        window.location.href = contextPath + '/song-detail.jsp?id=' + id;
                    }
                } else {
                    console.error('[playSong] 获取歌曲详情失败');
                    window.location.href = contextPath + '/song-detail.jsp?id=' + id;
                }
            } catch (err) {
                console.error('[playSong] 播放失败:', err);
                window.location.href = contextPath + '/song-detail.jsp?id=' + id;
            }
        }
        
        // ==================== 原有变量定义 ====================
        let mediaRecorder = null;
        let audioChunks = [];
        let isRecording = false;
        let audioContext = null;
        let analyser = null;
        let dataArray = null;
        let animationId = null;
        
        // ==================== 双模识别（麦克风 + 系统内录）====================
        let micStream = null;
        let systemStream = null;
        let mixedSource = null;
        
        // 获取系统音频源 ID（用于内录）
        async function getSystemAudioSourceId() {
            if (isElectron() && ipcRenderer) {
                try {
                    const sourceId = await ipcRenderer.invoke('get-system-audio-id');
                    return sourceId;
                } catch (err) {
                    console.error('[双模] 获取系统音频源失败:', err);
                    return null;
                }
            }
            return null;
        }
        
        // 启动双模音频捕获（麦克风 + 系统内录）
        async function startDualSourceCapture() {
            try {
                console.log('[双模] 启动双模音频捕获...');
                
                // 1. 获取麦克风流
                micStream = await navigator.mediaDevices.getUserMedia({
                    audio: {
                        channelCount: 1,
                        sampleRate: 8000,
                        echoCancellation: false,
                        noiseSuppression: false,
                        autoGainControl: true
                    }
                });
                console.log('[双模] 麦克风流获取成功');
                
                // 2. 尝试获取系统内录流
                const sourceId = await getSystemAudioSourceId();
                if (sourceId) {
                    try {
                        systemStream = await navigator.mediaDevices.getUserMedia({
                            audio: {
                                mandatory: {
                                    chromeMediaSource: 'desktop',
                                    chromeMediaSourceId: sourceId
                                }
                            },
                            video: {
                                mandatory: {
                                    chromeMediaSource: 'desktop',
                                    chromeMediaSourceId: sourceId
                                }
                            }
                        });
                        console.log('[双模] 系统内录流获取成功');
                    } catch (sysErr) {
                        console.warn('[双模] 系统内录获取失败，降级为仅麦克风:', sysErr);
                        systemStream = null;
                    }
                }
                
                // 3. 创建音频上下文
                audioContext = new (window.AudioContext || window.webkitAudioContext)({
                    sampleRate: 8000
                });
                
                // 4. 创建混音器
                const mixer = audioContext.createGain();
                mixer.gain.value = 1.0;
                
                // 5. 连接麦克风流
                const micSource = audioContext.createMediaStreamSource(micStream);
                micSource.connect(mixer);
                console.log('[双模] 麦克风已连接到混音器');
                
                // 6. 连接系统内录流（如果成功获取）
                if (systemStream) {
                    const systemSource = audioContext.createMediaStreamSource(systemStream);
                    systemSource.connect(mixer);
                    console.log('[双模] 系统内录已连接到混音器');
                }
                
                // 7. 创建分析器用于可视化
                analyser = audioContext.createAnalyser();
                analyser.fftSize = 256;
                mixer.connect(analyser);
                dataArray = new Uint8Array(analyser.frequencyBinCount);
                
                console.log('[双模] 双模音频捕获启动成功');
                return { mixer, micStream, systemStream };
                
            } catch (err) {
                console.error('[双模] 启动失败:', err);
                // 清理资源
                if (micStream) {
                    micStream.getTracks().forEach(t => t.stop());
                    micStream = null;
                }
                if (systemStream) {
                    systemStream.getTracks().forEach(t => t.stop());
                    systemStream = null;
                }
                throw err;
            }
        }
        
        // 停止双模音频捕获
        function stopDualSourceCapture() {
            console.log('[双模] 停止双模音频捕获...');
            
            if (micStream) {
                micStream.getTracks().forEach(t => t.stop());
                micStream = null;
            }
            if (systemStream) {
                systemStream.getTracks().forEach(t => t.stop());
                systemStream = null;
            }
            if (audioContext) {
                audioContext.close();
                audioContext = null;
            }
            
            console.log('[双模] 双模音频捕获已停止');
        }
        
        const modal = document.getElementById('audioMatchModal');
        const btn = document.getElementById('audioMatchBtn');
        const closeBtn = document.getElementById('audioMatchClose');
        const startBtn = document.getElementById('audioMatchStart');
        const stopBtn = document.getElementById('audioMatchStop');
        const visualizer = document.getElementById('audioVisualizer');
        const status = document.getElementById('audioMatchStatus');
        
        // 识别结果弹窗
        const resultModal = document.getElementById('audioMatchResultModal');
        const resultCloseBtn = document.getElementById('audioMatchResultClose');
        
        // 识别历史弹窗
        const historyModal = document.getElementById('audioMatchHistoryModal');
        const historyBtn = document.getElementById('audioMatchHistoryBtn');
        const historyCloseBtn = document.getElementById('audioMatchHistoryClose');
        
        if (!btn) {
            console.error('听歌识曲按钮未找到');
            return;
        }
        
        // 打开听歌识曲弹窗
        btn.addEventListener('click', function() {
            console.log('听歌识曲按钮被点击');
            modal.classList.add('active');
            resetUI();
        });
        
        // 关闭听歌识曲弹窗
        closeBtn.addEventListener('click', function() {
            modal.classList.remove('active');
            stopRecording();
        });
        
        // 点击背景关闭听歌识曲弹窗
        modal.addEventListener('click', function(e) {
            if (e.target === modal) {
                modal.classList.remove('active');
                stopRecording();
            }
        });
        
        // 打开识别历史弹窗
        historyBtn.addEventListener('click', function() {
            showHistoryModal();
        });
        
        // 关闭识别历史弹窗
        historyCloseBtn.addEventListener('click', function() {
            historyModal.classList.remove('active');
        });
        
        // 点击背景关闭识别历史弹窗
        historyModal.addEventListener('click', function(e) {
            if (e.target === historyModal) {
                historyModal.classList.remove('active');
            }
        });
        
        // 关闭识别结果弹窗
        resultCloseBtn.addEventListener('click', function() {
            resultModal.classList.remove('active');
        });
        
        // 点击背景关闭识别结果弹窗
        resultModal.addEventListener('click', function(e) {
            if (e.target === resultModal) {
                resultModal.classList.remove('active');
            }
        });
        
        // 【秒识功能】状态变量
        let isRecognized = false;
        let currentRecorderNode = null;
        let currentStream = null;
        
        // 开始录制
        startBtn.addEventListener('click', async function() {
            try {
                // 【修复】每次点击都创建新的 checkPoints，避免闭包问题
                let checkPoints = [4, 8, 12, 15];
                let localRecognized = false;
                
                console.log('[秒识] 开始录制，checkPoints:', checkPoints);
                
                // 重置秒识状态
                isRecognized = false;
                
                // 【双模识别】启动双模音频捕获（麦克风 + 系统内录）
                const { mixer } = await startDualSourceCapture();
                currentStream = micStream; // 用于兼容性
                
                // 创建分析器用于可视化
                analyser = audioContext.createAnalyser();
                analyser.fftSize = 256;
                mixer.connect(analyser);
                
                dataArray = new Uint8Array(analyser.frequencyBinCount);
                
                // 【关键修复】停止旧的录音节点
                if (currentRecorderNode) {
                    currentRecorderNode.port.postMessage({ message: 'stop' });
                    currentRecorderNode.disconnect();
                    currentRecorderNode = null;
                }
                
                // 【关键修复】加载 AudioWorklet 并录制
                await audioContext.audioWorklet.addModule('static/js/rec.js');
                currentRecorderNode = new AudioWorkletNode(audioContext, 'timed-recorder');
                
                // 【双模识别】连接混音器到录音节点
                mixer.connect(currentRecorderNode);
                
                isRecording = true;
                
                // 【秒识功能】监听录制事件
                // 【修复】使用数组副本，避免引用共享问题
                console.log('[秒识] 创建副本前 checkPoints:', checkPoints);
                const checkPointsCopy = [...checkPoints];
                console.log('[秒识] 创建副本后 checkPointsCopy:', checkPointsCopy);
                const localRecognizedRef = { value: false };
                
                // 【关键】创建会话ID，确保只处理当前会话的消息
                const sessionId = Date.now();
                currentRecorderNode.dataset = { sessionId: sessionId };
                
                // 【关键】标记是否已收到 start 确认
                let hasStarted = false;
                
                currentRecorderNode.port.onmessage = async (event) => {
                    // 【关键】只处理当前会话的消息
                    if (currentRecorderNode.dataset.sessionId !== sessionId) {
                        return;
                    }
                    
                    // 【关键】忽略 start 之前的消息
                    if (!hasStarted && event.data.message !== '[rec.js] Recording started') {
                        console.log('[秒识] 忽略 start 之前的消息:', event.data.message);
                        return;
                    }
                    
                    if (event.data.message === '[rec.js] Recording started') {
                        hasStarted = true;
                        console.log('[秒识] 录音已开始，开始处理消息');
                        return;
                    }
                    
                    switch (event.data.message) {
                        case 'finished':
                            // 15秒录制完成，如果还没识别成功，提示失败
                            if (!localRecognizedRef.value && !isRecognized) {
                                const sampleBuffer = event.data.recording;
                                console.log('[MicMatch] 录制完成，样本数:', sampleBuffer.length);
                                await processAudioBuffer(sampleBuffer);
                            }
                            break;
                        case 'bufferhealth':
                            // 【修复】health 是已录制比例，计算当前秒数
                            const recordedRatio = event.data.health;
                            const currentSeconds = Math.round(recordedRatio * 15);
                            status.textContent = `正在聆听... ${currentSeconds}s`;
                            
                            // 【秒识功能】检查是否到达尝试时间点
                            // 【调试】打印当前状态
                            console.log(`[秒识调试] currentSeconds=${currentSeconds}, checkPointsCopy=[${checkPointsCopy.join(',')}], checkPoints=[${checkPoints.join(',')}], health=${recordedRatio}`);
                            
                            // 【修复】确保 currentSeconds 是有效值且在合理范围内
                            if (!localRecognizedRef.value && !isRecognized && checkPointsCopy.length > 0 && 
                                currentSeconds >= checkPointsCopy[0] && currentSeconds <= 15 && currentSeconds >= 0) {
                                const duration = checkPointsCopy.shift();
                                console.log(`[秒识] 已录制 ${duration} 秒，发起第 ${4 - checkPointsCopy.length} 次尝试...`);
                                status.textContent = `正在识别... (${duration}s)`;
                                
                                // 请求数据快照
                                currentRecorderNode.port.postMessage({ message: 'snapshot' });
                            }
                            break;
                        case 'snapshot':
                            // 【秒识功能】收到数据快照，尝试识别
                            if (!localRecognizedRef.value && !isRecognized && event.data.recording) {
                                const snapshot = event.data.recording;
                                const duration = event.data.duration;
                                console.log(`[秒识] 收到快照，数据长度: ${snapshot.length}, 时长: ${duration}s`);
                                
                                // 异步尝试识别，不阻塞录音
                                tryIncrementalMatch(snapshot, duration, () => {
                                    localRecognizedRef.value = true;
                                    isRecognized = true;
                                });
                            }
                            break;
                    }
                };
                
                // 开始录制（15秒）
                currentRecorderNode.port.postMessage({
                    message: 'start',
                    duration: 15
                });
                
                // 更新 UI
                startBtn.style.display = 'none';
                stopBtn.style.display = 'inline-block';
                visualizer.classList.add('recording');
                btn.classList.add('recording');
                status.textContent = '正在聆听... (建议录制副歌部分)';
                
                // 开始可视化
                visualize();
                
                // 自动停止（15秒后）
                setTimeout(function() {
                    if (isRecording) {
                        stopRecording();
                    }
                }, 15000);
                
            } catch (err) {
                console.error('无法访问麦克风:', err);
                status.textContent = '无法访问麦克风，请检查权限设置';
            }
        });
        
        // 【秒识功能】增量尝试识别
        async function tryIncrementalMatch(samples, duration, onSuccess) {
            try {
                // 生成指纹
                const audioFP = await window.AFP.generateFP(samples);
                console.log(`[秒识] 指纹生成完成，长度: ${audioFP.length}`);
                
                // 发送请求（不 await，让它后台运行）
                fetch(contextPath + '/api/netease/audio/match', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        duration: String(Math.round(duration)),
                        audioFP: audioFP,
                        cookie: null
                    })
                })
                .then(res => res.json())
                .then(data => {
                    console.log(`[秒识] 后端返回:`, data);
                    
                    if (data.code === 200 && data.data) {
                        const actualData = data.data.data || data.data;
                        
                        // 检查是否识别成功
                        if (actualData.result && actualData.result.length > 0) {
                            // 调用成功回调
                            if (onSuccess) onSuccess();
                            
                            stopRecording();
                            
                            const matchResult = actualData.result[0];
                            const song = matchResult.song;
                            const allResults = actualData.result;
                            
                            console.log('[秒识] 识别成功:', song.name);
                            showResult({
                                id: song.id,
                                name: song.name,
                                artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                                cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                                startTime: matchResult.startTime || 0
                            }, allResults);
                        }
                    }
                })
                .catch(err => {
                    console.error('[秒识] 请求失败:', err);
                });
                
            } catch (err) {
                console.error('[秒识] 指纹生成失败:', err);
            }
        }
        
        // 停止录制
        stopBtn.addEventListener('click', stopRecording);
        
        function stopRecording() {
            isRecording = false;
            
            // 【双模识别】停止双模音频捕获
            stopDualSourceCapture();
            
            if (animationId) {
                cancelAnimationFrame(animationId);
            }
            
            // 更新 UI
            startBtn.style.display = 'inline-block';
            stopBtn.style.display = 'none';
            visualizer.classList.remove('recording');
            btn.classList.remove('recording');
            
            // 如果已经识别成功，不需要更新状态
            if (!isRecognized) {
                status.textContent = '正在识别...';
            }
        }
        
        // 【关键修复】处理音频缓冲区（直接使用Float32Array，不需要重采样）
        async function processAudioBuffer(sampleBuffer) {
            try {
                status.textContent = '正在提取指纹...';
                
                // 生成指纹
                let audioFP;
                try {
                    audioFP = await window.AFP.generateFP(sampleBuffer);
                } catch (fpErr) {
                    console.error('指纹提取失败:', fpErr);
                    status.textContent = '音频指纹提取失败，请重试';
                    return;
                }

                if (!audioFP) {
                    status.textContent = '未能提取音频指纹，请重试';
                    return;
                }

                console.log('[MicMatch] 指纹长度:', audioFP.length);
                status.textContent = '正在识别歌曲...';

                // 使用 JSON 格式发送 POST 请求
                const requestBody = {
                    duration: '15',
                    audioFP: audioFP,
                    cookie: null
                };

                const response = await fetch(contextPath + '/api/netease/audio/match', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });

                const data = await response.json();
                
                console.log('[AudioMatch] 后端返回数据:', data);

                if (data.code === 200 && data.data) {
                    let matchResult = null;
                    
                    // 【修复】Java后端会再包一层data，所以真正的数据在 data.data.data 里
                    const actualData = data.data.data || data.data;
                    
                    console.log('[AudioMatch] actualData:', actualData);
                    console.log('[AudioMatch] actualData.result:', actualData.result);
                    
                    if (actualData.result && Array.isArray(actualData.result) && actualData.result.length > 0) {
                        matchResult = actualData.result[0];
                    } else if (actualData.songs && Array.isArray(actualData.songs) && actualData.songs.length > 0) {
                        matchResult = { song: actualData.songs[0] };
                    } else if (actualData.song) {
                        matchResult = actualData;
                    }
                    
                    console.log('[AudioMatch] matchResult:', matchResult);
                    
                    if (matchResult && matchResult.song) {
                        const song = matchResult.song;
                        console.log('[AudioMatch] 识别成功:', song.name);
                        // 获取所有匹配结果
                        const allResults = actualData.result || actualData.songs || [matchResult];
                        showResult({
                            id: song.id,
                            name: song.name,
                            artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                            cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                            startTime: matchResult.startTime || 0
                        }, allResults);
                        return;
                    }
                }
                
                console.log('[AudioMatch] 未能识别到歌曲');
                status.textContent = '未能识别歌曲，请重试';
            } catch (err) {
                console.error('识别失败:', err);
                status.textContent = '识别失败，请重试';
            } finally {
                // 【修复】处理完成后关闭 audioContext
                if (audioContext) {
                    audioContext.close();
                    audioContext = null;
                }
            }
        }
        
        // 音频可视化
        function visualize() {
            if (!isRecording) return;
            
            animationId = requestAnimationFrame(visualize);
            analyser.getByteFrequencyData(dataArray);
            
            // 计算平均音量
            const average = dataArray.reduce((a, b) => a + b) / dataArray.length;
            const scale = 1 + (average / 255) * 0.3;
            visualizer.style.transform = `scale(${scale})`;
        }
        
        // 存储所有匹配结果（用于显示其他结果）
        let currentMatchResults = [];
        
        // 显示识别结果
        function showResult(song, allResults) {
            currentMatchResults = allResults || [song];
            
            // 关闭听歌识曲弹窗
            modal.classList.remove('active');
            
            // 显示主要结果
            document.getElementById('matchMainCover').src = song.cover || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square';
            document.getElementById('matchMainName').textContent = song.name || '未知歌曲';
            document.getElementById('matchMainArtist').textContent = song.artist || '未知歌手';
            
            // 打开识别结果弹窗
            resultModal.classList.add('active');
            status.textContent = '识别成功！';
            
            // 【Electron】通知主进程识曲成功
            sendToElectron('match-success', song);
            
            // 播放按钮点击事件
            document.getElementById('matchPlayBtnLarge').onclick = function() {
                if (song.id) {
                    window.location.href = contextPath + '/song-detail.jsp?id=' + song.id;
                }
            };
            
            // 歌名点击事件
            document.getElementById('matchMainName').onclick = function() {
                if (song.id) {
                    window.location.href = contextPath + '/song-detail.jsp?id=' + song.id;
                }
            };
            
            // 收藏按钮
            const loveBtn = document.getElementById('matchLoveBtn');
            loveBtn.classList.remove('loved');
            loveBtn.textContent = '♡';
            loveBtn.onclick = function() {
                loveBtn.classList.toggle('loved');
                loveBtn.textContent = loveBtn.classList.contains('loved') ? '♥' : '♡';
            };
            
            // 显示其他匹配结果
            showOtherResults(allResults);
            
            // 保存到历史记录
            saveToHistory(song);
        }
        
        // 显示其他匹配结果
        function showOtherResults(allResults) {
            const otherResultsDiv = document.getElementById('audioMatchOtherResults');
            const otherListDiv = document.getElementById('audioMatchOtherList');
            
            if (!allResults || allResults.length <= 1) {
                otherResultsDiv.style.display = 'none';
                return;
            }
            
            // 跳过第一个（主要结果）
            const otherResults = allResults.slice(1);
            
            var html = '';
            for (var i = 0; i < otherResults.length; i++) {
                var item = otherResults[i];
                var song = item.song || item;
                var cover = song.album ? song.album.picUrl : (song.al ? song.al.picUrl : '');
                var name = song.name || '未知歌曲';
                var artist = song.artists ? song.artists.map(function(a) { return a.name; }).join('/') : (song.ar ? song.ar.map(function(a) { return a.name; }).join('/') : '未知歌手');
                
                html += '<div class="audio-match-other-item" onclick="playSong(' + song.id + ')">' +
                    '<img class="audio-match-other-cover" src="' + cover + '" alt="">' +
                    '<div class="audio-match-other-info">' +
                        '<div class="audio-match-other-name">' + name + '</div>' +
                        '<div class="audio-match-other-artist">' + artist + '</div>' +
                    '</div>' +
                    '<button class="audio-match-other-play">▶</button>' +
                '</div>';
            }
            otherListDiv.innerHTML = html;
            
            otherResultsDiv.style.display = 'block';
        }
        
        // 保存到历史记录
        function saveToHistory(song) {
            let history = JSON.parse(localStorage.getItem('audioMatchHistory') || '[]');
            
            // 检查是否已存在
            const exists = history.some(item => item.id === song.id);
            if (exists) {
                // 移到最前面
                history = history.filter(item => item.id !== song.id);
            }
            
            // 添加新记录
            history.unshift({
                id: song.id,
                name: song.name,
                artist: song.artist,
                cover: song.cover,
                time: new Date().toISOString()
            });
            
            // 最多保存 20 条
            if (history.length > 20) {
                history = history.slice(0, 20);
            }
            
            localStorage.setItem('audioMatchHistory', JSON.stringify(history));
        }
        
        // 显示历史记录弹窗
        function showHistoryModal() {
            const historyListDiv = document.getElementById('audioMatchHistoryList');
            const historyEmptyDiv = document.getElementById('audioMatchHistoryEmpty');
            const history = JSON.parse(localStorage.getItem('audioMatchHistory') || '[]');
            
            if (history.length === 0) {
                historyListDiv.style.display = 'none';
                historyEmptyDiv.style.display = 'block';
            } else {
                historyEmptyDiv.style.display = 'none';
                historyListDiv.style.display = 'block';
                
                var html = '';
                for (var i = 0; i < history.length; i++) {
                    var item = history[i];
                    var time = new Date(item.time);
                    var timeStr = time.toLocaleDateString() + ' ' + time.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
                    var cover = item.cover || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square';
                    
                    html += '<div class="audio-match-history-item" onclick="playSong(' + item.id + ')">' +
                        '<img class="audio-match-history-cover" src="' + cover + '" alt="">' +
                        '<div class="audio-match-history-info">' +
                            '<div class="audio-match-history-name">' + item.name + '</div>' +
                            '<div class="audio-match-history-artist">' + item.artist + '</div>' +
                        '</div>' +
                        '<div class="audio-match-history-time">' + timeStr + '</div>' +
                    '</div>';
                }
                historyListDiv.innerHTML = html;
            }
            
            // 打开历史记录弹窗
            historyModal.classList.add('active');
        }
        
        // 清空历史记录
        document.getElementById('matchClearHistory').onclick = function() {
            localStorage.removeItem('audioMatchHistory');
            document.getElementById('audioMatchHistoryList').innerHTML = '';
            document.getElementById('audioMatchHistoryEmpty').style.display = 'block';
        };
        
        // 播放歌曲
        window.playSong = function(songId) {
            if (songId) {
                window.location.href = contextPath + '/song-detail.jsp?id=' + songId;
            }
        };
        
        // 重置 UI
        function resetUI() {
            status.textContent = '准备就绪';
            visualizer.style.transform = 'scale(1)';
            document.getElementById('audioMatchOtherResults').style.display = 'none';
            currentMatchResults = [];
        }
        
        // 【测试功能】文件识曲 - 用于排查麦克风问题
        const audioFileInput = document.getElementById('audioFileInput');
        const audioFileBtn = document.getElementById('audioFileBtn');
        const audioFileName = document.getElementById('audioFileName');
        
        audioFileBtn.addEventListener('click', function() {
            audioFileInput.click();
        });
        
        audioFileInput.addEventListener('change', async function(e) {
            const file = e.target.files[0];
            if (!file) return;
            
            audioFileName.textContent = file.name;
            status.textContent = '正在处理文件...';
            
            try {
                // 【关键修复】使用与Demo相同的方式：AudioContext + AudioWorklet
                // 不再使用 OfflineAudioContext 重采样，避免混叠噪声
                const DURATION = 15;
                const START_TIME = 60; // 从第 60 秒开始
                
                // 创建音频URL
                const audioUrl = URL.createObjectURL(file);
                
                // 创建音频元素
                const audio = document.createElement('audio');
                audio.src = audioUrl;
                
                // 等待音频加载
                await new Promise((resolve, reject) => {
                    audio.onloadeddata = resolve;
                    audio.onerror = reject;
                    audio.load();
                });
                
                console.log('[FileMatch] 原始时长:', audio.duration);
                
                // 检查音频长度
                if (audio.duration - START_TIME < 5) {
                    status.textContent = '音频文件太短，请选择更长的文件';
                    return;
                }
                
                // 【关键】使用 AudioContext({ sampleRate: 8000 }) 创建实时上下文
                // 浏览器会自动将音频重采样到 8000Hz
                const audioCtx = new AudioContext({ sampleRate: 8000 });
                
                // 创建音频源
                const audioSource = audioCtx.createMediaElementSource(audio);
                
                // 加载 AudioWorklet
                await audioCtx.audioWorklet.addModule('static/js/rec.js');
                const recorderNode = new AudioWorkletNode(audioCtx, 'timed-recorder');
                
                // 连接音频图：source -> recorderNode
                // 【修复】不连接到 destination，避免音频输出到扬声器
                audioSource.connect(recorderNode);
                
                // 设置从第60秒开始播放
                audio.currentTime = START_TIME;
                
                status.textContent = '正在录制音频（从第' + START_TIME + '秒开始）...';
                
                // 等待录制完成
                const sampleBuffer = await new Promise((resolve, reject) => {
                    recorderNode.port.onmessage = (event) => {
                        switch (event.data.message) {
                            case 'finished':
                                resolve(event.data.recording);
                                break;
                            case 'bufferhealth':
                                const progress = Math.round((1 - event.data.health) * DURATION);
                                status.textContent = `正在录制... ${progress}s`;
                                break;
                        }
                    };
                    
                    // 开始播放和录制
                    audio.play();
                    recorderNode.port.postMessage({
                        message: 'start',
                        duration: DURATION
                    });
                    
                    // 15秒后停止
                    setTimeout(() => {
                        audio.pause();
                    }, DURATION * 1000);
                });
                
                console.log('[FileMatch] 录制完成，样本数:', sampleBuffer.length);
                
                status.textContent = '正在提取指纹...';
                
                // 生成指纹
                const audioFP = await window.AFP.generateFP(sampleBuffer);
                
                // 【调试】打印指纹前 100 个字符，检查是否包含 + 号
                console.log('[FileMatch] 指纹前100字符:', audioFP.substring(0, 100));
                console.log('[FileMatch] 指纹是否包含+号:', audioFP.includes('+'));
                
                console.log('[FileMatch] 指纹长度:', audioFP.length);
                status.textContent = '正在识别歌曲...';
                
                // 发送到后端
                const requestBody = {
                    duration: '15',
                    audioFP: audioFP,
                    cookie: null
                };
                
                const response = await fetch(contextPath + '/api/netease/audio/match', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const data = await response.json();
                console.log('[FileMatch] 后端返回:', data);
                
                if (data.code === 200 && data.data) {
                    // 【修复】Java后端会再包一层data，所以真正的数据在 data.data.data 里
                    const actualData = data.data.data || data.data;
                    console.log('[FileMatch] actualData:', actualData);
                    
                    let matchResult = null;
                    
                    if (actualData.result && Array.isArray(actualData.result) && actualData.result.length > 0) {
                        console.log('[FileMatch] 使用 result 数组');
                        matchResult = actualData.result[0];
                    } else if (actualData.songs && Array.isArray(actualData.songs) && actualData.songs.length > 0) {
                        console.log('[FileMatch] 使用 songs 数组');
                        matchResult = { song: actualData.songs[0] };
                    }
                    
                    if (matchResult && matchResult.song) {
                        const song = matchResult.song;
                        const allResults = actualData.result || actualData.songs || [matchResult];
                        console.log('[FileMatch] 识别成功，准备显示结果:', song.name);
                        showResult({
                            id: song.id,
                            name: song.name,
                            artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                            cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                            startTime: matchResult.startTime || 0
                        }, allResults);
                        return;
                    }
                }
                
                status.textContent = '文件识曲失败，未能识别歌曲';
                
            } catch (err) {
                console.error('[FileMatch] 处理失败:', err);
                status.textContent = '文件处理失败: ' + err.message;
            }
        });
        
        // 【Demo方式】使用 AudioWorklet 录制音频文件（完全模仿官方Demo）
        const demoAudioInput = document.getElementById('demoAudioInput');
        const demoAudioBtn = document.getElementById('demoAudioBtn');
        const demoAudioName = document.getElementById('demoAudioName');
        const demoAudioContainer = document.getElementById('demoAudioPlayer').parentNode;
        
        let demoAudioCtx, demoRecorderNode, demoAudioPlayer, demoAudioSource;
        
        demoAudioBtn.addEventListener('click', function() {
            demoAudioInput.click();
        });
        
        demoAudioInput.addEventListener('change', async function(e) {
            const file = e.target.files[0];
            if (!file) return;
            
            demoAudioName.textContent = file.name;
            status.textContent = '正在加载音频...';
            
            // 【修复】移除旧的音频元素，创建新的
            if (demoAudioPlayer) {
                demoAudioPlayer.pause();
                demoAudioPlayer.remove();
            }
            
            // 创建新的音频元素
            demoAudioPlayer = document.createElement('audio');
            demoAudioPlayer.controls = true;
            demoAudioPlayer.style.width = '100%';
            demoAudioPlayer.style.marginTop = '10px';
            demoAudioContainer.appendChild(demoAudioPlayer);
            
            // 创建音频URL并播放
            const audioUrl = URL.createObjectURL(file);
            demoAudioPlayer.src = audioUrl;
            
            try {
                // 等待音频加载
                await new Promise((resolve, reject) => {
                    demoAudioPlayer.onloadeddata = resolve;
                    demoAudioPlayer.onerror = reject;
                    demoAudioPlayer.load();
                });
                
                // 从第60秒开始播放
                demoAudioPlayer.currentTime = 60;
                
                // 【修复】关闭旧的音频上下文
                if (demoAudioCtx) {
                    await demoAudioCtx.close();
                }
                
                // 初始化音频上下文（8000Hz，与Demo一致）
                demoAudioCtx = new AudioContext({ sampleRate: 8000 });
                
                // 创建音频源（新的音频元素，新的上下文）
                demoAudioSource = demoAudioCtx.createMediaElementSource(demoAudioPlayer);
                
                // 加载 AudioWorklet
                await demoAudioCtx.audioWorklet.addModule('static/js/rec.js');
                demoRecorderNode = new AudioWorkletNode(demoAudioCtx, 'timed-recorder');
                
                // 连接音频图：source -> recorderNode -> destination
                // 【修复】同时连接到 destination 才能听到声音
                demoAudioSource.connect(demoRecorderNode);
                demoAudioSource.connect(demoAudioCtx.destination);
                
                // 监听录制完成事件
                demoRecorderNode.port.onmessage = async (event) => {
                    switch (event.data.message) {
                        case 'finished':
                            status.textContent = '正在提取指纹...';
                            const sampleBuffer = event.data.recording;
                            console.log('[DemoMatch] 录制完成，样本数:', sampleBuffer.length);
                            
                            // 生成指纹
                            const audioFP = await window.AFP.generateFP(sampleBuffer);
                            console.log('[DemoMatch] 指纹前100字符:', audioFP.substring(0, 100));
                            console.log('[DemoMatch] 指纹长度:', audioFP.length);
                            
                            status.textContent = '正在识别歌曲...';
                            
                            // 发送到后端
                            const requestBody = {
                                duration: '15',
                                audioFP: audioFP,
                                cookie: null
                            };
                            
                            const response = await fetch(contextPath + '/api/netease/audio/match', {
                                method: 'POST',
                                headers: {
                                    'Content-Type': 'application/json'
                                },
                                body: JSON.stringify(requestBody)
                            });
                            
                            const data = await response.json();
                            console.log('[DemoMatch] 后端返回:', data);
                            
                            if (data.code === 200 && data.data) {
                                let matchResult = null;
                                
                                if (data.data.result && Array.isArray(data.data.result) && data.data.result.length > 0) {
                                    matchResult = data.data.result[0];
                                } else if (data.data.songs && Array.isArray(data.data.songs) && data.data.songs.length > 0) {
                                    matchResult = { song: data.data.songs[0] };
                                }
                                
                                if (matchResult && matchResult.song) {
                                    const song = matchResult.song;
                                    const allResults = data.data.result || data.data.songs || [matchResult];
                                    showResult({
                                        id: song.id,
                                        name: song.name,
                                        artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                                        cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                                        startTime: matchResult.startTime || 0
                                    }, allResults);
                                    status.textContent = 'Demo方式识别成功！';
                                    return;
                                }
                            }
                            
                            status.textContent = 'Demo方式识别失败，未能识别歌曲';
                            break;
                            
                        case 'bufferhealth':
                            const progress = Math.round((1 - event.data.health) * 15);
                            status.textContent = `正在录制... ${progress}s`;
                            break;
                    }
                };
                
                // 开始播放和录制
                status.textContent = '正在录制（从第60秒开始）...';
                await demoAudioPlayer.play();
                
                // 发送开始录制消息（15秒）
                demoRecorderNode.port.postMessage({
                    message: 'start',
                    duration: 15
                });
                
                // 15秒后停止播放
                setTimeout(() => {
                    demoAudioPlayer.pause();
                }, 15000);
                
            } catch (err) {
                console.error('[DemoMatch] 处理失败:', err);
                status.textContent = 'Demo方式处理失败: ' + err.message;
            }
        });
        
        // ==================== 悬浮球功能 ====================
        const floatBtn = document.getElementById('audioMatchFloatBtn');
        const floatTooltip = document.getElementById('audioMatchFloatTooltip');
        const floatRecording = document.getElementById('audioMatchFloatRecording');
        const floatRecordingClose = document.getElementById('audioMatchFloatRecordingClose');
        const floatRecordingStatus = document.getElementById('audioMatchFloatRecordingStatus');
        
        let isFloatDragging = false;
        let floatStartX = 0;
        let floatStartY = 0;
        let floatInitialX = 0;
        let floatInitialY = 0;
        let floatDragThreshold = 5; // 拖动阈值，超过此值视为拖动而非点击
        
        // 悬浮球拖动功能
        floatBtn.addEventListener('mousedown', function(e) {
            isFloatDragging = false;
            floatStartX = e.clientX;
            floatStartY = e.clientY;
            floatInitialX = floatBtn.offsetLeft;
            floatInitialY = floatBtn.offsetTop;
            
            floatBtn.classList.add('dragging');
            
            document.addEventListener('mousemove', onFloatDrag);
            document.addEventListener('mouseup', onFloatDragEnd);
        });
        
        // 触摸支持
        floatBtn.addEventListener('touchstart', function(e) {
            isFloatDragging = false;
            floatStartX = e.touches[0].clientX;
            floatStartY = e.touches[0].clientY;
            floatInitialX = floatBtn.offsetLeft;
            floatInitialY = floatBtn.offsetTop;
            
            floatBtn.classList.add('dragging');
            
            document.addEventListener('touchmove', onFloatDragTouch);
            document.addEventListener('touchend', onFloatDragEnd);
        });
        
        function onFloatDrag(e) {
            const dx = e.clientX - floatStartX;
            const dy = e.clientY - floatStartY;
            
            if (Math.abs(dx) > floatDragThreshold || Math.abs(dy) > floatDragThreshold) {
                isFloatDragging = true;
            }
            
            let newX = floatInitialX + dx;
            let newY = floatInitialY + dy;
            
            // 边界限制
            const maxX = window.innerWidth - floatBtn.offsetWidth;
            const maxY = window.innerHeight - floatBtn.offsetHeight;
            
            newX = Math.max(0, Math.min(newX, maxX));
            newY = Math.max(0, Math.min(newY, maxY));
            
            floatBtn.style.left = newX + 'px';
            floatBtn.style.right = 'auto';
            floatBtn.style.top = newY + 'px';
            floatBtn.style.bottom = 'auto';
            
            // 同步更新 tooltip 位置
            updateTooltipPosition(newX, newY);
        }
        
        function onFloatDragTouch(e) {
            const dx = e.touches[0].clientX - floatStartX;
            const dy = e.touches[0].clientY - floatStartY;
            
            if (Math.abs(dx) > floatDragThreshold || Math.abs(dy) > floatDragThreshold) {
                isFloatDragging = true;
            }
            
            let newX = floatInitialX + dx;
            let newY = floatInitialY + dy;
            
            const maxX = window.innerWidth - floatBtn.offsetWidth;
            const maxY = window.innerHeight - floatBtn.offsetHeight;
            
            newX = Math.max(0, Math.min(newX, maxX));
            newY = Math.max(0, Math.min(newY, maxY));
            
            floatBtn.style.left = newX + 'px';
            floatBtn.style.right = 'auto';
            floatBtn.style.top = newY + 'px';
            floatBtn.style.bottom = 'auto';
            
            updateTooltipPosition(newX, newY);
        }
        
        function onFloatDragEnd() {
            floatBtn.classList.remove('dragging');
            document.removeEventListener('mousemove', onFloatDrag);
            document.removeEventListener('mouseup', onFloatDragEnd);
            document.removeEventListener('touchmove', onFloatDragTouch);
            document.removeEventListener('touchend', onFloatDragEnd);
        }
        
        function updateTooltipPosition(btnX, btnY) {
            // tooltip 在按钮左侧
            floatTooltip.style.right = (window.innerWidth - btnX + 10) + 'px';
            floatTooltip.style.bottom = (window.innerHeight - btnY - 10) + 'px';
        }
        
        // 悬浮球点击事件 - 开始识别
        floatBtn.addEventListener('click', function(e) {
            if (isFloatDragging) {
                return; // 如果是拖动，不触发点击
            }
            
            if (isRecording) {
                // 如果正在录音，停止
                stopFloatRecording();
            } else {
                // 开始录音
                startFloatRecording();
            }
        });
        
        // 关闭录音面板
        floatRecordingClose.addEventListener('click', function() {
            stopFloatRecording();
        });
        
        // 开始悬浮球录音
        async function startFloatRecording() {
            try {
                // 【修复】每次点击都创建新的 checkPoints
                let checkPoints = [4, 8, 12, 15];
                let localRecognized = false;
                
                console.log('[悬浮球] 开始录制，checkPoints:', checkPoints);
                
                // 重置秒识状态
                isRecognized = false;
                
                // 音频配置：单声道、8000Hz、关闭降噪
                currentStream = await navigator.mediaDevices.getUserMedia({
                    audio: {
                        channelCount: 1,
                        sampleRate: 8000,
                        echoCancellation: false,
                        noiseSuppression: false,
                        autoGainControl: true
                    }
                });
                
                // 使用 8000Hz 采样率的 AudioContext
                audioContext = new (window.AudioContext || window.webkitAudioContext)({
                    sampleRate: 8000
                });
                
                // 创建麦克风源
                const micSource = audioContext.createMediaStreamSource(currentStream);
                
                // 停止旧的录音节点
                if (currentRecorderNode) {
                    currentRecorderNode.port.postMessage({ message: 'stop' });
                    currentRecorderNode.disconnect();
                    currentRecorderNode = null;
                }
                
                // 加载 AudioWorklet 并录制
                await audioContext.audioWorklet.addModule('static/js/rec.js');
                currentRecorderNode = new AudioWorkletNode(audioContext, 'timed-recorder');
                
                // 连接音频图：mic -> recorderNode
                micSource.connect(currentRecorderNode);
                
                isRecording = true;
                
                // 创建副本
                const checkPointsCopy = [...checkPoints];
                const localRecognizedRef = { value: false };
                
                // 创建会话ID
                const sessionId = Date.now();
                currentRecorderNode.dataset = { sessionId: sessionId };
                
                let hasStarted = false;
                
                currentRecorderNode.port.onmessage = async (event) => {
                    if (currentRecorderNode.dataset.sessionId !== sessionId) {
                        return;
                    }
                    
                    if (!hasStarted && event.data.message !== '[rec.js] Recording started') {
                        return;
                    }
                    
                    if (event.data.message === '[rec.js] Recording started') {
                        hasStarted = true;
                        return;
                    }
                    
                    switch (event.data.message) {
                        case 'finished':
                            if (!localRecognizedRef.value && !isRecognized) {
                                const sampleBuffer = event.data.recording;
                                await processFloatAudioBuffer(sampleBuffer);
                            }
                            break;
                        case 'bufferhealth':
                            const recordedRatio = event.data.health;
                            const currentSeconds = Math.round(recordedRatio * 15);
                            floatRecordingStatus.textContent = `正在聆听... ${currentSeconds}s`;
                            
                            if (!localRecognizedRef.value && !isRecognized && checkPointsCopy.length > 0 && 
                                currentSeconds >= checkPointsCopy[0] && currentSeconds <= 15 && currentSeconds >= 0) {
                                const duration = checkPointsCopy.shift();
                                floatRecordingStatus.textContent = `正在识别... (${duration}s)`;
                                currentRecorderNode.port.postMessage({ message: 'snapshot' });
                            }
                            break;
                        case 'snapshot':
                            if (!localRecognizedRef.value && !isRecognized && event.data.recording) {
                                const snapshot = event.data.recording;
                                tryFloatIncrementalMatch(snapshot, duration, () => {
                                    localRecognizedRef.value = true;
                                    isRecognized = true;
                                });
                            }
                            break;
                    }
                };
                
                // 开始录制（15秒）
                currentRecorderNode.port.postMessage({
                    message: 'start',
                    duration: 15
                });
                
                // 更新 UI
                floatBtn.classList.add('recording');
                floatRecording.classList.add('active');
                floatRecordingStatus.textContent = '正在聆听... (建议录制副歌部分)';
                
                // 自动停止（15秒后）
                setTimeout(function() {
                    if (isRecording) {
                        stopFloatRecording();
                    }
                }, 15000);
                
            } catch (err) {
                console.error('无法访问麦克风:', err);
                floatRecordingStatus.textContent = '无法访问麦克风，请检查权限设置';
            }
        }
        
        // 停止悬浮球录音
        function stopFloatRecording() {
            isRecording = false;
            
            if (currentStream) {
                currentStream.getTracks().forEach(track => track.stop());
                currentStream = null;
            }
            
            if (audioContext) {
                audioContext.close();
                audioContext = null;
            }
            
            floatBtn.classList.remove('recording');
            floatRecording.classList.remove('active');
        }
        
        // 悬浮球增量识别
        async function tryFloatIncrementalMatch(samples, duration, onSuccess) {
            try {
                const audioFP = await window.AFP.generateFP(samples);
                
                const requestBody = {
                    duration: String(duration),
                    audioFP: audioFP,
                    cookie: null
                };
                
                const response = await fetch(contextPath + '/api/netease/audio/match', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const data = await response.json();
                
                if (data.code === 200 && data.data) {
                    const actualData = data.data.data || data.data;
                    let matchResult = null;
                    
                    if (actualData.result && Array.isArray(actualData.result) && actualData.result.length > 0) {
                        matchResult = actualData.result[0];
                    } else if (actualData.songs && Array.isArray(actualData.songs) && actualData.songs.length > 0) {
                        matchResult = { song: actualData.songs[0] };
                    } else if (actualData.song) {
                        matchResult = actualData;
                    }
                    
                    if (matchResult && matchResult.song) {
                        const song = matchResult.song;
                        const allResults = actualData.result || actualData.songs || [matchResult];
                        
                        // 停止录音
                        stopFloatRecording();
                        
                        // 显示结果
                        showResult({
                            id: song.id,
                            name: song.name,
                            artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                            cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                            startTime: matchResult.startTime || 0
                        }, allResults);
                        
                        if (onSuccess) onSuccess();
                    }
                }
            } catch (err) {
                console.error('[悬浮球] 识别失败:', err);
            }
        }
        
        // 处理悬浮球音频缓冲区
        async function processFloatAudioBuffer(sampleBuffer) {
            try {
                floatRecordingStatus.textContent = '正在提取指纹...';
                
                let audioFP;
                try {
                    audioFP = await window.AFP.generateFP(sampleBuffer);
                } catch (fpErr) {
                    floatRecordingStatus.textContent = '音频指纹提取失败，请重试';
                    return;
                }
                
                if (!audioFP) {
                    floatRecordingStatus.textContent = '未能提取音频指纹，请重试';
                    return;
                }
                
                floatRecordingStatus.textContent = '正在识别歌曲...';
                
                const requestBody = {
                    duration: '15',
                    audioFP: audioFP,
                    cookie: null
                };
                
                const response = await fetch(contextPath + '/api/netease/audio/match', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const data = await response.json();
                
                if (data.code === 200 && data.data) {
                    const actualData = data.data.data || data.data;
                    let matchResult = null;
                    
                    if (actualData.result && Array.isArray(actualData.result) && actualData.result.length > 0) {
                        matchResult = actualData.result[0];
                    } else if (actualData.songs && Array.isArray(actualData.songs) && actualData.songs.length > 0) {
                        matchResult = { song: actualData.songs[0] };
                    } else if (actualData.song) {
                        matchResult = actualData;
                    }
                    
                    if (matchResult && matchResult.song) {
                        const song = matchResult.song;
                        const allResults = actualData.result || actualData.songs || [matchResult];
                        
                        stopFloatRecording();
                        
                        showResult({
                            id: song.id,
                            name: song.name,
                            artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                            cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                            startTime: matchResult.startTime || 0
                        }, allResults);
                        return;
                    }
                }
                
                floatRecordingStatus.textContent = '未能识别歌曲，请重试';
            } catch (err) {
                console.error('识别失败:', err);
                floatRecordingStatus.textContent = '识别失败，请重试';
            }
        }
    });
