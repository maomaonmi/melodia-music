/**
 * ============================================
 * 实时音高检测引擎
 * PC-A (交互与实时检测)
 * 
 * 功能：
 * - 麦克风监控：捕获用户声音
 * - 前端 Pitch Detection：实时计算当前的频率值（Hz）
 * - 使用 YIN 算法 / 自相关算法提取基频
 * - 数据收集：打包用户唱的完整频率序列
 * ============================================
 */

class PitchDetector {
    constructor() {
        this.audioContext = null;
        this.analyser = null;
        this.mediaStream = null;
        this.sourceNode = null;

        // 频率分析器（用于 EQ 可视化）
        this.freqAnalyser = null;
        this.frequencyData = null;

        // 检测参数
        this.bufferSize = 1024;  // 减小 buffer 大小，提高检测频率
        this.sampleRate = 44100;

        // YIN 算法参数
        this.threshold = 0.15;
        this.minFreq = 80;
        this.maxFreq = 1000;

        // 检测状态
        this.isListening = false;
        this.currentFreq = 0;
        this.currentNote = '';
        this.currentVolume = 0;

        // 录制数据
        this.recordedPitches = [];
        this.startTime = 0;

        // 回调函数
        this.onPitchDetected = null;
        this.onVolumeChange = null;
        this.onError = null;

        // PC-B 服务器地址
        this.pcBServerUrl = 'http://192.168.2.185:8084';

        // 标准音轨数据（从 PC-B 获取）
        this.standardMelody = null;

        // AI 调音参数
        this.lastAiTuning = null;

        console.log('>>> [PitchDetector] 音高检测器实例已创建');
    }

    /**
     * 初始化麦克风
     */
    async init() {
        try {
            // 请求麦克风权限
            this.mediaStream = await navigator.mediaDevices.getUserMedia({
                audio: {
                    echoCancellation: true,
                    noiseSuppression: true,
                    autoGainControl: true,
                    sampleRate: this.sampleRate
                }
            });

            // 创建音频上下文
            const AudioContext = window.AudioContext || window.webkitAudioContext;
            this.audioContext = new AudioContext();
            this.sampleRate = this.audioContext.sampleRate;

            // 创建分析器
            this.analyser = this.audioContext.createAnalyser();
            this.analyser.fftSize = this.bufferSize * 2;
            this.analyser.smoothingTimeConstant = 0.8;

            // 连接麦克风到分析器
            this.sourceNode = this.audioContext.createMediaStreamSource(this.mediaStream);
            this.sourceNode.connect(this.analyser);

            console.log('>>> [PitchDetector] 麦克风初始化成功，采样率:', this.sampleRate);
            return true;
        } catch (error) {
            console.error('>>> [PitchDetector] 麦克风初始化失败:', error);
            if (this.onError) {
                this.onError('无法访问麦克风，请检查权限设置');
            }
            return false;
        }
    }

    /**
     * 获取音频流（用于录音）
     * @returns {MediaStream|null} - 媒体流
     */
    getAudioStream() {
        return this.mediaStream;
    }

    /**
     * 从 PC-A 转发获取标准音轨数据（支持轮询 PC-B 处理状态）
     * @param {string} songId - 歌曲ID
     * @param {function} onProgress - 进度回调函数 (progress, message) => void
     * @returns {Promise<Array|null>} - 音轨数据或 null
     */
    async fetchStandardMelody(songId, onProgress) {
        try {
            console.log('>>> [PitchDetector] 请求标准音轨，歌曲ID:', songId);

            const contextPath = window.contextPath || '';
            const url = contextPath + '/api/netease/scoring/melody?songId=' + songId;

            // 轮询函数
            const poll = async (retryCount = 0) => {
                const maxRetries = 30; // 最多轮询 30 次（约 60 秒）
                const pollInterval = 2000; // 每 2 秒轮询一次

                if (retryCount >= maxRetries) {
                    console.error('>>> [PitchDetector] 轮询超时');
                    return null;
                }

                const response = await fetch(url);
                if (!response.ok) {
                    console.log('>>> [PitchDetector] 服务器返回错误');
                    return null;
                }

                const data = await response.json();
                console.log('>>> [PitchDetector] 轮询响应:', data);

                // 兼容 Java 后端多层包装
                const root = data.data?.data || data.data || data;

                // 检查是否正在处理中（支持多种状态）
                if (root.status === 'processing' || root.status === 'pending' || root.status === 'extracting') {
                    const progress = root.progress || Math.min(90, retryCount * 3);
                    const message = root.message || this.getProcessingMessage(progress);

                    console.log('>>> [PitchDetector] AI 处理中...', progress + '%', message);

                    // 调用进度回调
                    if (onProgress) {
                        onProgress(progress, message);
                    }

                    // 等待后继续轮询
                    await new Promise(resolve => setTimeout(resolve, pollInterval));
                    return poll(retryCount + 1);
                }

                // 处理完成或错误
                return root;
            };

            // 开始轮询
            const data = await poll();

            if (!data) {
                console.log('>>> [PitchDetector] 获取音轨失败');
                return null;
            }

            // 保存 AI 调音参数（如果有）
            if (data.aiTuning) {
                this.lastAiTuning = data.aiTuning;
                console.log('>>> [PitchDetector] 获取到 AI 调音参数:', data.aiTuning);
            } else {
                this.lastAiTuning = null;
            }

            // 处理不同可能的数据格式
            if (data.melodyData && Array.isArray(data.melodyData)) {
                this.standardMelody = data.melodyData;
            } else if (data.melody && Array.isArray(data.melody)) {
                this.standardMelody = data.melody;
            } else if (data.data && Array.isArray(data.data)) {
                this.standardMelody = data.data;
            } else if (data.data && data.data.melody && Array.isArray(data.data.melody)) {
                this.standardMelody = data.data.melody;
            } else if (data.data && data.data.melodyData && Array.isArray(data.data.melodyData)) {
                this.standardMelody = data.data.melodyData;
            } else if (Array.isArray(data)) {
                this.standardMelody = data;
            } else {
                console.warn('>>> [PitchDetector] 无法识别的音轨数据格式:', data);
                this.standardMelody = null;
            }

            if (this.standardMelody && this.standardMelody.length > 0) {
                console.log('>>> [PitchDetector] 第一个音符示例:', this.standardMelody[0]);
            }

            console.log('>>> [PitchDetector] 获取到标准音轨，共', this.standardMelody ? this.standardMelody.length : 0, '个音符');
            return this.standardMelody;
        } catch (error) {
            console.error('>>> [PitchDetector] 获取标准音轨失败:', error);
            return null;
        }
    }

    /**
     * 获取处理进度提示信息
     */
    getProcessingMessage(progress) {
        if (progress < 20) return '正在连接 AI 服务器...';
        if (progress < 40) return '正在下载音频文件...';
        if (progress < 60) return '正在分离人声轨道...';
        if (progress < 80) return '正在追踪音高频率...';
        if (progress < 95) return '正在生成 MIDI 地图...';
        return '即将完成...';
    }

    /**
     * 开始监听
     */
    startListening() {
        if (this.isListening) return;

        this.isListening = true;
        this.recordedPitches = [];
        this.startTime = this.audioContext.currentTime;

        console.log('>>> [PitchDetector] 开始监听');

        // 开始检测循环
        this.detectLoop();
    }

    /**
     * 停止监听
     */
    stopListening() {
        this.isListening = false;
        console.log('>>> [PitchDetector] 停止监听');
        console.log('>>> [PitchDetector] 录制了', this.recordedPitches.length, '个音高数据');
    }

    /**
     * 检测循环
     */
    detectLoop() {
        if (!this.isListening) return;

        // 获取时域数据
        const timeData = new Float32Array(this.bufferSize);
        this.analyser.getFloatTimeDomainData(timeData);

        // 计算音量
        this.currentVolume = this.calculateVolume(timeData);

        // 【修复1】音量门槛：如果音量太小，认为是环境噪音，不进行检测
        const VOLUME_THRESHOLD = 0.02; // 音量阈值，可根据实际情况调整
        if (this.currentVolume < VOLUME_THRESHOLD) {
            // 音量太小，跳过这次检测
            if (this.onVolumeChange) {
                this.onVolumeChange(this.currentVolume);
            }
            requestAnimationFrame(() => this.detectLoop());
            return;
        }

        // 检测音高
        const freq = this.detectPitchYIN(timeData);

        if (freq > 0) {
            this.currentFreq = freq;
            this.currentNote = this.freqToNote(freq);

            // 记录数据
            const timestamp = this.audioContext.currentTime - this.startTime;
            this.recordedPitches.push({
                time: timestamp,
                freq: freq,
                note: this.currentNote,
                volume: this.currentVolume
            });

            // 触发回调
            if (this.onPitchDetected) {
                const score = this.compareWithStandard(freq, timestamp);
                this.onPitchDetected({
                    freq: freq,
                    note: this.currentNote,
                    volume: this.currentVolume,
                    time: timestamp,
                    score: score
                });
            }
        }

        if (this.onVolumeChange) {
            this.onVolumeChange(this.currentVolume);
        }

        // 更新 EQ 可视化（基于麦克风输入）
        this.updateEQFromMicrophone();

        // 继续下一帧
        requestAnimationFrame(() => this.detectLoop());
    }

    /**
     * 从麦克风输入更新 EQ 可视化
     */
    updateEQFromMicrophone() {
        // 创建频率数据分析器（如果还没有）
        if (!this.freqAnalyser) {
            this.freqAnalyser = this.audioContext.createAnalyser();
            this.freqAnalyser.fftSize = 128;  // 增大 FFT 大小以获得更好的频率分辨率
            this.freqAnalyser.smoothingTimeConstant = 0.7;
            this.sourceNode.connect(this.freqAnalyser);
            this.frequencyData = new Uint8Array(this.freqAnalyser.frequencyBinCount);
            console.log('>>> [PitchDetector] EQ 分析器已创建，bin 数量:', this.frequencyData.length);
        }

        // 获取频率数据
        this.freqAnalyser.getByteFrequencyData(this.frequencyData);

        // 计算三个频段的平均能量
        const binCount = this.frequencyData.length;
        const lowEnd = Math.max(1, Math.floor(binCount * 0.1));     // 低音: 0-10%
        const midEnd = Math.max(lowEnd + 1, Math.floor(binCount * 0.4));  // 中音: 10-40%

        let lowSum = 0, midSum = 0, highSum = 0;

        for (let i = 0; i < lowEnd && i < binCount; i++) {
            lowSum += this.frequencyData[i];
        }
        for (let i = lowEnd; i < midEnd && i < binCount; i++) {
            midSum += this.frequencyData[i];
        }
        for (let i = midEnd; i < binCount; i++) {
            highSum += this.frequencyData[i];
        }

        // 计算平均值 (0-1)，避免除以 0
        const lowAvg = lowEnd > 0 ? (lowSum / lowEnd / 255) : 0;
        const midAvg = (midEnd - lowEnd) > 0 ? (midSum / (midEnd - lowEnd) / 255) : 0;
        const highAvg = (binCount - midEnd) > 0 ? (highSum / (binCount - midEnd) / 255) : 0;

        // 调试输出（每 30 帧一次）
        if (!this.eqDebugCount) this.eqDebugCount = 0;
        this.eqDebugCount++;
        if (this.eqDebugCount % 30 === 0) {
            console.log('>>> [PitchDetector] EQ 能量:', {
                low: lowAvg.toFixed(3),
                mid: midAvg.toFixed(3),
                high: highAvg.toFixed(3),
                volume: this.currentVolume.toFixed(3)
            });
        }

        // 更新 EQ 可视化
        this.updateEQVisualization(lowAvg, midAvg, highAvg);
    }

    /**
     * 更新 EQ 可视化条（麦克风版本）
     */
    updateEQVisualization(lowEnergy, midEnergy, highEnergy) {
        const eqVisualizer = document.getElementById('aiEqVisualizer');
        if (!eqVisualizer) return;

        const bars = eqVisualizer.querySelectorAll('.eq-bar');
        if (bars.length < 3) return;

        // 获取 AI 调音配置（如果有）
        const baseLow = this.lastAiTuning ? (this.lastAiTuning.lowGain || 0) : 0;
        const baseMid = this.lastAiTuning ? (this.lastAiTuning.midGain || 0) : 0;
        const baseHigh = this.lastAiTuning ? (this.lastAiTuning.highGain || 0) : 0;

        // 计算动态高度：基础高度 + AI增益 + 音频能量响应
        // 增大音频能量的影响系数，让跳动更明显
        const lowHeight = Math.min(100, Math.max(10, 30 + baseLow * 2 + lowEnergy * 60));
        const midHeight = Math.min(100, Math.max(10, 30 + baseMid * 2 + midEnergy * 60));
        const highHeight = Math.min(100, Math.max(10, 30 + baseHigh * 2 + highEnergy * 60));

        // 应用高度
        bars[0].style.height = lowHeight + '%';
        bars[1].style.height = midHeight + '%';
        bars[2].style.height = highHeight + '%';

        // 激活可视化器
        eqVisualizer.classList.add('active');
    }

    /**
     * YIN 算法检测音高
     * 基于自相关的高精度音高检测
     */
    detectPitchYIN(buffer) {
        const bufferSize = buffer.length;
        const yinBuffer = new Float32Array(bufferSize / 2);
        let probability = 0;

        // 差分函数
        for (let tau = 0; tau < yinBuffer.length; tau++) {
            yinBuffer[tau] = 0;
            for (let i = 0; i < yinBuffer.length; i++) {
                const delta = buffer[i] - buffer[i + tau];
                yinBuffer[tau] += delta * delta;
            }
        }

        // 累积均值归一化
        yinBuffer[0] = 1;
        let runningSum = 0;
        for (let tau = 1; tau < yinBuffer.length; tau++) {
            runningSum += yinBuffer[tau];
            yinBuffer[tau] = yinBuffer[tau] * tau / runningSum;
        }

        // 找到第一个低于阈值的点
        let tauEstimate = -1;
        const minTau = Math.floor(this.sampleRate / this.maxFreq);
        const maxTau = Math.floor(this.sampleRate / this.minFreq);

        for (let tau = minTau; tau < maxTau; tau++) {
            if (yinBuffer[tau] < this.threshold) {
                while (tau + 1 < maxTau && yinBuffer[tau + 1] < yinBuffer[tau]) {
                    tau++;
                }
                tauEstimate = tau;
                break;
            }
        }

        if (tauEstimate === -1) {
            return -1;
        }

        // 抛物线插值提高精度
        let betterTau;
        const x0 = tauEstimate < 1 ? tauEstimate : tauEstimate - 1;
        const x2 = tauEstimate + 1 < yinBuffer.length ? tauEstimate + 1 : tauEstimate;

        if (x0 === tauEstimate) {
            betterTau = yinBuffer[tauEstimate] <= yinBuffer[x2] ? tauEstimate : x2;
        } else if (x2 === tauEstimate) {
            betterTau = yinBuffer[tauEstimate] <= yinBuffer[x0] ? tauEstimate : x0;
        } else {
            const s0 = yinBuffer[x0];
            const s1 = yinBuffer[tauEstimate];
            const s2 = yinBuffer[x2];
            betterTau = tauEstimate + (s2 - s0) / (2 * (2 * s1 - s2 - s0));
        }

        // 计算频率
        const freq = this.sampleRate / betterTau;

        // 验证频率范围
        if (freq < this.minFreq || freq > this.maxFreq) {
            return -1;
        }

        // 计算置信度
        probability = 1 - yinBuffer[tauEstimate];

        // 置信度太低则返回无效
        if (probability < 0.5) {
            return -1;
        }

        return freq;
    }

    /**
     * 计算音量 (RMS)
     */
    calculateVolume(buffer) {
        let sum = 0;
        for (let i = 0; i < buffer.length; i++) {
            sum += buffer[i] * buffer[i];
        }
        return Math.sqrt(sum / buffer.length);
    }

    /**
     * 频率转音符
     */
    freqToNote(freq) {
        const noteNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
        const A4 = 440;
        const C0 = A4 * Math.pow(2, -4.75);

        if (freq <= 0) return '';

        const halfSteps = 12 * Math.log2(freq / C0);
        const noteIndex = Math.round(halfSteps) % 12;
        const octave = Math.floor(Math.round(halfSteps) / 12);

        return noteNames[noteIndex] + octave;
    }

    /**
     * 音符转频率
     */
    noteToFreq(note) {
        const noteNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
        const match = note.match(/^([A-G]#?)(\d+)$/);

        if (!match) return 0;

        const noteName = match[1];
        const octave = parseInt(match[2]);
        const noteIndex = noteNames.indexOf(noteName);
        const A4 = 440;
        const halfStepsFromA4 = noteIndex - 9 + (octave - 4) * 12;

        return A4 * Math.pow(2, halfStepsFromA4 / 12);
    }

    /**
     * 与标准音轨对比
     * @param {number} userFreq - 用户当前频率
     * @param {number} timestamp - 当前时间戳
     * @returns {Object} 评分结果
     */
    compareWithStandard(userFreq, timestamp) {
        if (!this.standardMelody || this.standardMelody.length === 0) {
            return { rating: 'none', diff: 0, standardFreq: 0 };
        }

        // 找到当前时间对应的标准音符
        let standardNote = null;
        for (let i = 0; i < this.standardMelody.length; i++) {
            const note = this.standardMelody[i];
            // 【修复3】处理不同的时间字段名
            const noteTime = note.time !== undefined ? note.time : (note.startTime || 0);
            const noteEndTime = note.endTime !== undefined ? note.endTime : (noteTime + 0.5);

            if (timestamp >= noteTime && timestamp < noteEndTime) {
                standardNote = note;
                break;
            }
        }

        if (!standardNote) {
            return { rating: 'none', diff: 0, standardFreq: 0 };
        }

        // 【修复3】处理不同的频率字段名
        const standardFreq = standardNote.freq !== undefined ? standardNote.freq :
                            (standardNote.frequency !== undefined ? standardNote.frequency : 0);

        if (standardFreq <= 0 || userFreq <= 0) {
            return { rating: 'miss', diff: 0, standardFreq: 0 };
        }

        // 【修复2】八度兼容：将频率转为半音值(Midi Note)进行对比
        // 公式: 12 * log2(f / 440) + 69
        const userNote = 12 * Math.log2(userFreq / 440) + 69;
        const targetNote = 12 * Math.log2(standardFreq / 440) + 69;

        // 计算半音差距
        let diff = Math.abs(userNote - targetNote);

        // 【核心黑科技】八度兼容：如果差值接近12, 24...（即唱高了或唱低了一个八度），我们也给分
        const octaveDiff = diff % 12;
        if (octaveDiff < 1 || octaveDiff > 11) {
            diff = octaveDiff < 1 ? octaveDiff : 12 - octaveDiff;
        }

        // 根据半音差距评定等级
        let rating;
        if (diff < 0.5) {
            rating = 'perfect';  // 误差极小
        } else if (diff < 1.0) {
            rating = 'great';    // 误差在一个半音内
        } else if (diff < 2.0) {
            rating = 'good';     // 误差在两个半音内
        } else if (diff < 3.0) {
            rating = 'ok';       // 误差在三个半音内
        } else {
            rating = 'miss';
        }

        return {
            rating: rating,
            diff: diff,
            standardFreq: standardFreq,
            standardNote: standardNote.note || standardNote.pitch || ''
        };
    }

    /**
     * 获取录制数据
     */
    getRecordedPitches() {
        return this.recordedPitches;
    }

    /**
     * 上报评分数据（通过 PC-A 转发到 PC-B）
     * 只发送原始数据，计算由 PC-B 完成
     */
    async reportScore(songId, userId) {
        try {
            console.log('>>> [PitchDetector] 准备上报评分数据...');

            // 直接发送原始音高数据给 PC-B 计算
            const contextPath = window.contextPath || '';
            const url = contextPath + '/api/netease/scoring/submit';

            const data = {
                songId: songId,
                userId: userId,
                pitchData: this.recordedPitches,  // 原始音高数据，由 PC-B 计算
                duration: this.audioContext ? (this.audioContext.currentTime - this.startTime) : 0,
                timestamp: Date.now()
            };

            console.log('>>> [PitchDetector] 上报原始数据，数据点数:', this.recordedPitches.length);

            const response = await fetch(url, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(data)
            });

            const result = await response.json();
            console.log('>>> [PitchDetector] 收到 PC-B 返回的评分结果:', result);

            // 返回完整结果，包含排行榜数据
            return result;
        } catch (error) {
            console.error('>>> [PitchDetector] 上报评分失败:', error);
            return null;
        }
    }

    /**
     * 获取录制的原始数据（用于PC-B计算）
     */
    getRecordedData() {
        return this.recordedPitches;
    }

    /**
     * 计算实时得分
     */
    calculateRealtimeScore() {
        if (this.recordedPitches.length === 0) return 0;

        let totalScore = 0;
        let validCount = 0;

        for (const pitch of this.recordedPitches) {
            if (pitch.score && pitch.score.rating) {
                validCount++;
                switch (pitch.score.rating) {
                    case 'perfect': totalScore += 100; break;
                    case 'great': totalScore += 80; break;
                    case 'good': totalScore += 60; break;
                    case 'ok': totalScore += 40; break;
                    case 'miss': totalScore += 0; break;
                }
            }
        }

        return validCount > 0 ? Math.round(totalScore / validCount) : 0;
    }

    /**
     * 销毁检测器
     */
    destroy() {
        this.stopListening();

        if (this.sourceNode) {
            this.sourceNode.disconnect();
            this.sourceNode = null;
        }

        if (this.mediaStream) {
            this.mediaStream.getTracks().forEach(track => track.stop());
            this.mediaStream = null;
        }

        if (this.audioContext) {
            this.audioContext.close();
            this.audioContext = null;
        }

        console.log('>>> [PitchDetector] 检测器已销毁');
    }
}

// 创建全局实例
window.PitchDetector = PitchDetector;

console.log('>>> [PitchDetector] 模块加载完成');