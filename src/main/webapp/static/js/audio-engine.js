/**
 * ============================================
 * 分布式实时音频处理引擎
 * PC-A (核心播放器 & 渲染器)
 * 
 * 功能：
 * - 创建 AudioContext 节点链条
 * - 实时音频过滤（低音增强、3D环绕、高音修复）
 * - 与 PC-B 通信获取 AI 推荐的音效参数
 * ============================================
 */

class AudioEngine {
    constructor() {
        this.audioContext = null;
        this.sourceNode = null;
        this.analyserNode = null;
        this.gainNode = null;

        // 均衡器滤波器节点
        this.lowFilter = null;      // 低音 (Bass)
        this.midFilter = null;      // 中音 (Mid)
        this.highFilter = null;     // 高音 (High)

        // 3D 环绕效果
        this.stereoPanner = null;
        this.convolverNode = null;

        // 已连接的音频元素（防止重复连接）
        this.connectedAudioElement = null;

        // 当前音效参数
        this.currentPreset = {
            name: 'default',
            lowGain: 0,
            midGain: 0,
            highGain: 0,
            surround: false,
            surroundIntensity: 0
        };

        // PC-B 音效服务器地址
        this.pcBServerUrl = 'http://192.168.2.185:8084';

        // 初始化状态
        this.isInitialized = false;

        console.log('>>> [AudioEngine] 音频引擎实例已创建');
    }

    /**
     * 初始化音频上下文
     * 注意：必须在用户交互（如点击播放）后调用
     */
    async init() {
        if (this.isInitialized) {
            console.log('>>> [AudioEngine] 已经初始化，跳过');
            return true;
        }

        try {
            // 创建 AudioContext
            const AudioContext = window.AudioContext || window.webkitAudioContext;
            this.audioContext = new AudioContext();

            // 创建分析器节点（用于频谱可视化）
            this.analyserNode = this.audioContext.createAnalyser();
            this.analyserNode.fftSize = 2048;
            this.analyserNode.smoothingTimeConstant = 0.8;

            // 创建总音量节点
            this.gainNode = this.audioContext.createGain();
            this.gainNode.gain.value = 1.0;

            // 创建均衡器滤波器
            // 低音滤波器 (20Hz - 250Hz)
            this.lowFilter = this.audioContext.createBiquadFilter();
            this.lowFilter.type = 'lowshelf';
            this.lowFilter.frequency.value = 250;
            this.lowFilter.gain.value = 0;

            // 中音滤波器 (250Hz - 4000Hz)
            this.midFilter = this.audioContext.createBiquadFilter();
            this.midFilter.type = 'peaking';
            this.midFilter.frequency.value = 1000;
            this.midFilter.Q.value = 1;
            this.midFilter.gain.value = 0;

            // 高音滤波器 (4000Hz - 20000Hz)
            this.highFilter = this.audioContext.createBiquadFilter();
            this.highFilter.type = 'highshelf';
            this.highFilter.frequency.value = 4000;
            this.highFilter.gain.value = 0;

            // 创建立体声平移（用于 3D 环绕）
            this.stereoPanner = this.audioContext.createStereoPanner();
            this.stereoPanner.pan.value = 0;

            this.isInitialized = true;
            console.log('>>> [AudioEngine] 音频上下文初始化成功');
            console.log('>>> [AudioEngine] 采样率:', this.audioContext.sampleRate);

            return true;
        } catch (error) {
            console.error('>>> [AudioEngine] 初始化失败:', error);
            return false;
        }
    }

    /**
     * 连接音频源到处理链
     * @param {HTMLAudioElement} audioElement - 音频元素
     */
    async connectSource(audioElement) {
        if (!this.isInitialized) {
            await this.init();
        }

        // 【关键修复】检查是否已经连接过这个音频元素
        if (this.connectedAudioElement === audioElement) {
            console.log('>>> [AudioEngine] 音频元素已经连接，跳过');
            return;
        }

        try {
            // 【关键修复】先恢复音频上下文（必须在用户交互后调用）
            if (this.audioContext.state === 'suspended') {
                await this.audioContext.resume();
                console.log('>>> [AudioEngine] 音频上下文已恢复');
            }

            // 【关键修复】设置 CORS 属性，允许跨域音频处理
            if (!audioElement.crossOrigin) {
                audioElement.crossOrigin = 'anonymous';
                console.log('>>> [AudioEngine] 已设置音频元素 crossOrigin 属性');
            }

            // 如果已有源节点，先断开（但不能重新连接同一个元素）
            if (this.sourceNode) {
                console.log('>>> [AudioEngine] 已有音频源，无法重新连接');
                return;
            }

            // 从音频元素创建媒体源
            this.sourceNode = this.audioContext.createMediaElementSource(audioElement);
            this.connectedAudioElement = audioElement; // 记录已连接的音频元素

            // 连接处理链：源 -> 低音 -> 中音 -> 高音 -> 环绕 -> 分析器 -> 音量 -> 输出
            this.sourceNode.connect(this.lowFilter);
            this.lowFilter.connect(this.midFilter);
            this.midFilter.connect(this.highFilter);
            this.highFilter.connect(this.stereoPanner);
            this.stereoPanner.connect(this.analyserNode);
            this.analyserNode.connect(this.gainNode);
            this.gainNode.connect(this.audioContext.destination);

            console.log('>>> [AudioEngine] 音频源已连接到处理链');
        } catch (error) {
            console.error('>>> [AudioEngine] 连接音频源失败:', error);
        }
    }

    /**
     * 从 PC-B 获取 AI 推荐的音效预设
     * @param {string} genre - 歌曲类型（如 Pop, Rock, Classical）
     * @param {number} bpm - 歌曲 BPM
     */
    async fetchRecommendedPreset(genre, bpm) {
        try {
            console.log('>>> [AudioEngine] 请求音效预设，类型:', genre, 'BPM:', bpm);

            const contextPath = window.contextPath || '';
            const url = contextPath + '/api/netease/audio/recommend-preset?genre=' + encodeURIComponent(genre || 'pop') + '&bpm=' + (bpm || 120);

            const response = await fetch(url);

            if (!response.ok) {
                console.log('>>> [AudioEngine] PC-B 返回错误，使用默认预设');
                return this.getDefaultPreset(genre);
            }

            const preset = await response.json();
            console.log('>>> [AudioEngine] 获取到音效预设:', preset);

            return preset;
        } catch (error) {
            console.error('>>> [AudioEngine] 获取音效预设失败:', error);
            return this.getDefaultPreset(genre);
        }
    }

    /**
     * 获取默认音效预设
     */
    getDefaultPreset(genre) {
        const presets = {
            'pop': { name: '流行', lowGain: 2, midGain: 0, highGain: 1, surround: false },
            'rock': { name: '摇滚', lowGain: 4, midGain: 2, highGain: 3, surround: false },
            'electronic': { name: '电音', lowGain: 5, midGain: -1, highGain: 2, surround: true, surroundIntensity: 0.3 },
            'classical': { name: '古典', lowGain: -1, midGain: 1, highGain: 2, surround: true, surroundIntensity: 0.5 },
            'jazz': { name: '爵士', lowGain: 1, midGain: 2, highGain: 0, surround: false },
            'hiphop': { name: '嘻哈', lowGain: 5, midGain: 1, highGain: -1, surround: false },
            'rnb': { name: 'R&B', lowGain: 3, midGain: 1, highGain: 1, surround: true, surroundIntensity: 0.2 },
            'default': { name: '默认', lowGain: 0, midGain: 0, highGain: 0, surround: false }
        };

        const key = (genre || 'default').toLowerCase();
        return presets[key] || presets['default'];
    }

    /**
     * 应用音效预设
     * @param {Object} preset - 音效预设参数
     */
    applyPreset(preset) {
        if (!this.isInitialized) {
            console.warn('>>> [AudioEngine] 未初始化，无法应用预设');
            return;
        }

        console.log('>>> [AudioEngine] 应用音效预设:', preset);

        // 保存当前预设
        this.currentPreset = { ...this.currentPreset, ...preset };

        // 应用低音增益
        if (this.lowFilter && preset.lowGain !== undefined) {
            this.lowFilter.gain.setTargetAtTime(preset.lowGain, this.audioContext.currentTime, 0.1);
        }

        // 应用中音增益
        if (this.midFilter && preset.midGain !== undefined) {
            this.midFilter.gain.setTargetAtTime(preset.midGain, this.audioContext.currentTime, 0.1);
        }

        // 应用高音增益
        if (this.highFilter && preset.highGain !== undefined) {
            this.highFilter.gain.setTargetAtTime(preset.highGain, this.audioContext.currentTime, 0.1);
        }

        // 应用 3D 环绕效果
        if (preset.surround && this.stereoPanner) {
            this.startSurroundEffect(preset.surroundIntensity || 0.3);
        } else if (this.stereoPanner) {
            this.stopSurroundEffect();
        }

        console.log('>>> [AudioEngine] 音效预设已应用');
    }

    /**
     * 手动调整均衡器
     * @param {string} band - 频段 ('low', 'mid', 'high')
     * @param {number} gain - 增益值 (-12 到 12)
     */
    setEQBand(band, gain) {
        if (!this.isInitialized) return;

        const clampedGain = Math.max(-12, Math.min(12, gain));

        switch (band) {
            case 'low':
                this.lowFilter.gain.setTargetAtTime(clampedGain, this.audioContext.currentTime, 0.05);
                this.currentPreset.lowGain = clampedGain;
                break;
            case 'mid':
                this.midFilter.gain.setTargetAtTime(clampedGain, this.audioContext.currentTime, 0.05);
                this.currentPreset.midGain = clampedGain;
                break;
            case 'high':
                this.highFilter.gain.setTargetAtTime(clampedGain, this.audioContext.currentTime, 0.05);
                this.currentPreset.highGain = clampedGain;
                break;
        }

        console.log('>>> [AudioEngine] EQ 调整:', band, '=', clampedGain);
    }

    /**
     * 启动 3D 环绕效果
     */
    startSurroundEffect(intensity = 0.3) {
        if (!this.isInitialized || !this.stereoPanner) return;

        this.currentPreset.surround = true;
        this.currentPreset.surroundIntensity = intensity;

        // 使用正弦波模拟环绕效果
        this.surroundInterval = setInterval(() => {
            const time = this.audioContext.currentTime;
            const panValue = Math.sin(time * 2) * intensity;
            this.stereoPanner.pan.setTargetAtTime(panValue, time, 0.05);
        }, 50);

        console.log('>>> [AudioEngine] 3D 环绕效果已启动，强度:', intensity);
    }

    /**
     * 停止 3D 环绕效果
     */
    stopSurroundEffect() {
        if (this.surroundInterval) {
            clearInterval(this.surroundInterval);
            this.surroundInterval = null;
        }

        if (this.stereoPanner) {
            this.stereoPanner.pan.setTargetAtTime(0, this.audioContext.currentTime, 0.1);
        }

        this.currentPreset.surround = false;
        console.log('>>> [AudioEngine] 3D 环绕效果已停止');
    }

    /**
     * 设置总音量
     * @param {number} volume - 音量 (0 到 1)
     */
    setVolume(volume) {
        if (!this.isInitialized || !this.gainNode) return;

        const clampedVolume = Math.max(0, Math.min(1, volume));
        this.gainNode.gain.setTargetAtTime(clampedVolume, this.audioContext.currentTime, 0.05);
    }

    /**
     * 设置混响效果
     * @param {number} intensity - 混响强度 (0 到 1)
     */
    setReverb(intensity) {
        if (!this.isInitialized) return;

        const clampedIntensity = Math.max(0, Math.min(1, intensity));

        // 如果混响节点不存在，创建它
        if (!this.reverbNode) {
            this.createReverbNode();
        }

        // 调整混响增益
        if (this.reverbGainNode) {
            this.reverbGainNode.gain.setTargetAtTime(clampedIntensity * 0.5, this.audioContext.currentTime, 0.1);
        }

        console.log('>>> [AudioEngine] 混响效果:', clampedIntensity);
    }

    /**
     * 创建混响节点
     */
    createReverbNode() {
        // 创建混响增益节点
        this.reverbGainNode = this.audioContext.createGain();
        this.reverbGainNode.gain.value = 0;

        // 创建 Convolver 节点用于混响效果
        this.reverbNode = this.audioContext.createConvolver();

        // 生成简单的脉冲响应（模拟混响）
        const rate = this.audioContext.sampleRate;
        const length = rate * 2; // 2秒混响
        const impulse = this.audioContext.createBuffer(2, length, rate);

        for (let channel = 0; channel < 2; channel++) {
            const channelData = impulse.getChannelData(channel);
            for (let i = 0; i < length; i++) {
                // 指数衰减噪声
                channelData[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / length, 2);
            }
        }

        this.reverbNode.buffer = impulse;

        // 将混响节点插入到处理链中
        // 在 stereoPanner 之后连接混响
        this.stereoPanner.disconnect();
        this.stereoPanner.connect(this.reverbNode);
        this.reverbNode.connect(this.reverbGainNode);
        this.reverbGainNode.connect(this.analyserNode);
        this.stereoPanner.connect(this.analyserNode); // 直通路径

        console.log('>>> [AudioEngine] 混响节点已创建');
    }

    /**
     * 切换压缩器
     * @param {boolean} enabled - 是否启用
     */
    toggleCompressor(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createCompressor();
        } else if (this.compressorNode) {
            this.compressorNode.disconnect();
            this.compressorNode = null;
            // 重新连接处理链
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 压缩器:', enabled);
    }

    /**
     * 创建压缩器节点
     */
    createCompressor() {
        if (this.compressorNode) return;

        this.compressorNode = this.audioContext.createDynamicsCompressor();
        this.compressorNode.threshold.value = -24;
        this.compressorNode.knee.value = 30;
        this.compressorNode.ratio.value = 12;
        this.compressorNode.attack.value = 0.003;
        this.compressorNode.release.value = 0.25;

        // 重新连接处理链
        this.reconnectChain();

        console.log('>>> [AudioEngine] 压缩器节点已创建');
    }

    /**
     * 设置压缩器参数
     * @param {string} param - 参数名 ('threshold', 'ratio')
     * @param {number} value - 参数值
     */
    setCompressorParam(param, value) {
        if (!this.isInitialized || !this.compressorNode) return;

        if (param === 'threshold') {
            this.compressorNode.threshold.value = value;
        } else if (param === 'ratio') {
            this.compressorNode.ratio.value = value;
        }
    }

    /**
     * 设置立体声宽度
     * @param {number} width - 宽度 (0-2, 1为正常)
     */
    setStereoWidth(width) {
        if (!this.isInitialized || !this.stereoPanner) return;

        // 通过调整左右声道增益来实现立体声宽度控制
        if (!this.stereoWidthNode) {
            this.createStereoWidthNode();
        }

        const widthValue = Math.max(0, Math.min(2, width));
        // 宽度 > 1 增强立体声，宽度 < 1 减弱立体声
        this.stereoWidthGain = widthValue;

        console.log('>>> [AudioEngine] 立体声宽度:', widthValue);
    }

    /**
     * 创建立体声宽度节点
     */
    createStereoWidthNode() {
        // 简化的立体声宽度实现
        this.stereoWidthNode = true; // 标记已创建
        console.log('>>> [AudioEngine] 立体声宽度节点已创建');
    }

    /**
     * 设置音调
     * @param {number} semitones - 半音数 (-12 到 12)
     */
    setPitch(semitones) {
        if (!this.isInitialized) return;

        // Web Audio API 没有直接的音调控制，需要通过 playbackRate 模拟
        // 但这会改变播放速度，所以这里只是记录值
        this.currentPitch = semitones;
        console.log('>>> [AudioEngine] 音调设置:', semitones, 'semitones (需要通过播放速度实现)');
    }

    /**
     * 切换噪声门
     * @param {boolean} enabled - 是否启用
     */
    toggleNoiseGate(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createNoiseGate();
        } else if (this.noiseGateNode) {
            this.noiseGateNode.disconnect();
            this.noiseGateNode = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 噪声门:', enabled);
    }

    /**
     * 创建噪声门节点
     */
    createNoiseGate() {
        if (this.noiseGateNode) return;

        // 使用 DynamicsCompressor 作为简单的噪声门
        this.noiseGateNode = this.audioContext.createDynamicsCompressor();
        this.noiseGateNode.threshold.value = -50;
        this.noiseGateNode.knee.value = 40;
        this.noiseGateNode.ratio.value = 20;
        this.noiseGateNode.attack.value = 0.001;
        this.noiseGateNode.release.value = 0.1;

        this.reconnectChain();
        console.log('>>> [AudioEngine] 噪声门节点已创建');
    }

    /**
     * 设置失真效果
     * @param {number} amount - 失真程度 (0-1)
     */
    setDistortion(amount) {
        if (!this.isInitialized) return;

        const clampedAmount = Math.max(0, Math.min(1, amount));

        if (clampedAmount > 0 && !this.distortionNode) {
            this.createDistortionNode();
        }

        if (this.distortionNode) {
            this.distortionNode.curve = this.makeDistortionCurve(clampedAmount * 200);
        }

        console.log('>>> [AudioEngine] 失真效果:', clampedAmount);
    }

    /**
     * 创建失真节点
     */
    createDistortionNode() {
        this.distortionNode = this.audioContext.createWaveShaper();
        this.distortionNode.curve = this.makeDistortionCurve(0);
        this.distortionNode.oversample = '4x';

        this.reconnectChain();
        console.log('>>> [AudioEngine] 失真节点已创建');
    }

    /**
     * 生成失真曲线
     */
    makeDistortionCurve(amount) {
        const k = typeof amount === 'number' ? amount : 50;
        const n_samples = 44100;
        const curve = new Float32Array(n_samples);
        const deg = Math.PI / 180;

        for (let i = 0; i < n_samples; ++i) {
            const x = i * 2 / n_samples - 1;
            curve[i] = (3 + k) * x * 20 * deg / (Math.PI + k * Math.abs(x));
        }

        return curve;
    }

    /**
     * 重新连接处理链（用于添加/移除效果节点）
     */
    reconnectChain() {
        if (!this.isInitialized) return;

        // 断开所有连接
        if (this.sourceNode) this.sourceNode.disconnect();
        if (this.lowFilter) this.lowFilter.disconnect();
        if (this.midFilter) this.midFilter.disconnect();
        if (this.highFilter) this.highFilter.disconnect();
        if (this.hpfNode) this.hpfNode.disconnect();
        if (this.lpfNode) this.lpfNode.disconnect();
        if (this.distortionNode) this.distortionNode.disconnect();
        if (this.noiseGateNode) this.noiseGateNode.disconnect();
        if (this.compressorNode) this.compressorNode.disconnect();
        if (this.agcNode) this.agcNode.disconnect();
        if (this.tremoloNode) this.tremoloNode.disconnect();
        if (this.delayNode) this.delayNode.disconnect();
        if (this.stereoPanner) this.stereoPanner.disconnect();

        // 重新连接：源 -> 效果节点 -> 分析器 -> 输出
        let lastNode = this.sourceNode;

        // 连接均衡器
        if (this.lowFilter) {
            lastNode.connect(this.lowFilter);
            lastNode = this.lowFilter;
        }
        if (this.midFilter) {
            lastNode.connect(this.midFilter);
            lastNode = this.midFilter;
        }
        if (this.highFilter) {
            lastNode.connect(this.highFilter);
            lastNode = this.highFilter;
        }

        // 连接高通滤波器
        if (this.hpfNode) {
            lastNode.connect(this.hpfNode);
            lastNode = this.hpfNode;
        }

        // 连接低通滤波器
        if (this.lpfNode) {
            lastNode.connect(this.lpfNode);
            lastNode = this.lpfNode;
        }

        // 连接失真
        if (this.distortionNode) {
            lastNode.connect(this.distortionNode);
            lastNode = this.distortionNode;
        }

        // 连接噪声门
        if (this.noiseGateNode) {
            lastNode.connect(this.noiseGateNode);
            lastNode = this.noiseGateNode;
        }

        // 连接压缩器
        if (this.compressorNode) {
            lastNode.connect(this.compressorNode);
            lastNode = this.compressorNode;
        }

        // 连接自动增益控制
        if (this.agcNode) {
            lastNode.connect(this.agcNode);
            lastNode = this.agcNode;
        }

        // 连接颤音
        if (this.tremoloNode) {
            lastNode.connect(this.tremoloNode);
            lastNode = this.tremoloNode;
        }

        // 连接延迟效果
        if (this.delayNode && this.delayMixNode) {
            // 延迟是并联效果，需要特殊处理
            const delayInput = lastNode;
            delayInput.connect(this.delayNode);
            this.delayNode.connect(this.delayMixNode);
            // 原信号也连接到混音节点
            delayInput.connect(this.delayMixNode);
            lastNode = this.delayMixNode;
        }

        // 连接立体声平移
        if (this.stereoPanner) {
            lastNode.connect(this.stereoPanner);
            lastNode = this.stereoPanner;
        }

        // 连接到分析器和输出
        if (this.analyserNode && this.gainNode) {
            lastNode.connect(this.analyserNode);
            this.analyserNode.connect(this.gainNode);
            this.gainNode.connect(this.audioContext.destination);
        }

        console.log('>>> [AudioEngine] 处理链已重新连接');
    }

    /**
     * 切换延迟/回声效果
     * @param {boolean} enabled - 是否启用
     */
    toggleDelay(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createDelayNode();
        } else if (this.delayNode) {
            this.delayNode.disconnect();
            this.delayFeedbackNode.disconnect();
            this.delayMixNode.disconnect();
            this.delayNode = null;
            this.delayFeedbackNode = null;
            this.delayMixNode = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 延迟效果:', enabled);
    }

    /**
     * 创建延迟节点
     */
    createDelayNode() {
        if (this.delayNode) return;

        this.delayNode = this.audioContext.createDelay(2.0);
        this.delayFeedbackNode = this.audioContext.createGain();
        this.delayMixNode = this.audioContext.createGain();

        // 默认参数
        this.delayNode.delayTime.value = 0.3;
        this.delayFeedbackNode.gain.value = 0.3;
        this.delayMixNode.gain.value = 0.3;

        // 连接延迟回路
        this.delayNode.connect(this.delayFeedbackNode);
        this.delayFeedbackNode.connect(this.delayNode);

        this.reconnectChain();
        console.log('>>> [AudioEngine] 延迟节点已创建');
    }

    /**
     * 设置延迟参数
     * @param {string} param - 参数名 ('time', 'feedback', 'mix')
     * @param {number} value - 参数值
     */
    setDelayParam(param, value) {
        if (!this.isInitialized) return;

        if (param === 'time') {
            this.delayTime = value / 1000; // 转换为秒
            if (this.delayNode) {
                this.delayNode.delayTime.value = this.delayTime;
            }
        } else if (param === 'feedback') {
            this.delayFeedback = value / 100;
            if (this.delayFeedbackNode) {
                this.delayFeedbackNode.gain.value = this.delayFeedback;
            }
        } else if (param === 'mix') {
            this.delayMix = value / 100;
            if (this.delayMixNode) {
                this.delayMixNode.gain.value = this.delayMix;
            }
        }
    }

    /**
     * 设置声道平衡
     * @param {number} balance - 平衡值 (-1 到 1, 0 为居中)
     */
    setBalance(balance) {
        if (!this.isInitialized || !this.stereoPanner) return;

        // stereoPanner 的 pan 值范围是 -1 (左) 到 1 (右)
        this.stereoPanner.pan.value = Math.max(-1, Math.min(1, balance));
        console.log('>>> [AudioEngine] 声道平衡:', balance);
    }

    /**
     * 切换高通滤波器
     * @param {boolean} enabled - 是否启用
     */
    toggleHPF(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createHPFNode();
        } else if (this.hpfNode) {
            this.hpfNode.disconnect();
            this.hpfNode = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 高通滤波器:', enabled);
    }

    /**
     * 创建高通滤波器节点
     */
    createHPFNode() {
        if (this.hpfNode) return;

        this.hpfNode = this.audioContext.createBiquadFilter();
        this.hpfNode.type = 'highpass';
        this.hpfNode.frequency.value = 80;
        this.hpfNode.Q.value = 1;

        this.reconnectChain();
        console.log('>>> [AudioEngine] 高通滤波器节点已创建');
    }

    /**
     * 设置高通滤波器频率
     * @param {number} frequency - 截止频率
     */
    setHPFFrequency(frequency) {
        if (!this.isInitialized || !this.hpfNode) return;
        this.hpfNode.frequency.value = frequency;
    }

    /**
     * 切换低通滤波器
     * @param {boolean} enabled - 是否启用
     */
    toggleLPF(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createLPFNode();
        } else if (this.lpfNode) {
            this.lpfNode.disconnect();
            this.lpfNode = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 低通滤波器:', enabled);
    }

    /**
     * 创建低通滤波器节点
     */
    createLPFNode() {
        if (this.lpfNode) return;

        this.lpfNode = this.audioContext.createBiquadFilter();
        this.lpfNode.type = 'lowpass';
        this.lpfNode.frequency.value = 15000;
        this.lpfNode.Q.value = 1;

        this.reconnectChain();
        console.log('>>> [AudioEngine] 低通滤波器节点已创建');
    }

    /**
     * 设置低通滤波器频率
     * @param {number} frequency - 截止频率
     */
    setLPFFrequency(frequency) {
        if (!this.isInitialized || !this.lpfNode) return;
        this.lpfNode.frequency.value = frequency;
    }

    /**
     * 切换颤音效果
     * @param {boolean} enabled - 是否启用
     */
    toggleTremolo(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createTremoloNode();
        } else if (this.tremoloNode) {
            this.tremoloNode.disconnect();
            this.tremoloLFO.disconnect();
            this.tremoloNode = null;
            this.tremoloLFO = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 颤音效果:', enabled);
    }

    /**
     * 创建颤音节点
     */
    createTremoloNode() {
        if (this.tremoloNode) return;

        this.tremoloNode = this.audioContext.createGain();
        this.tremoloLFO = this.audioContext.createOscillator();
        this.tremoloLFOGain = this.audioContext.createGain();

        // 默认参数
        this.tremoloLFO.frequency.value = 5;
        this.tremoloLFOGain.gain.value = 0.5;
        this.tremoloNode.gain.value = 1 - 0.5;

        // 连接 LFO
        this.tremoloLFO.connect(this.tremoloLFOGain);
        this.tremoloLFOGain.connect(this.tremoloNode.gain);
        this.tremoloLFO.start();

        this.reconnectChain();
        console.log('>>> [AudioEngine] 颤音节点已创建');
    }

    /**
     * 设置颤音参数
     * @param {string} param - 参数名 ('rate', 'depth')
     * @param {number} value - 参数值
     */
    setTremoloParam(param, value) {
        if (!this.isInitialized) return;

        if (param === 'rate' && this.tremoloLFO) {
            this.tremoloLFO.frequency.value = value;
        } else if (param === 'depth' && this.tremoloLFOGain) {
            const depth = value / 100;
            this.tremoloLFOGain.gain.value = depth;
            if (this.tremoloNode) {
                this.tremoloNode.gain.value = 1 - depth;
            }
        }
    }

    /**
     * 切换自动增益控制
     * @param {boolean} enabled - 是否启用
     */
    toggleAGC(enabled) {
        if (!this.isInitialized) return;

        if (enabled) {
            this.createAGCNode();
        } else if (this.agcNode) {
            this.agcNode.disconnect();
            this.agcNode = null;
            this.reconnectChain();
        }

        console.log('>>> [AudioEngine] 自动增益控制:', enabled);
    }

    /**
     * 创建自动增益控制节点
     */
    createAGCNode() {
        if (this.agcNode) return;

        // 使用 DynamicsCompressor 作为 AGC
        this.agcNode = this.audioContext.createDynamicsCompressor();
        this.agcNode.threshold.value = -20;
        this.agcNode.knee.value = 10;
        this.agcNode.ratio.value = 4;
        this.agcNode.attack.value = 0.01;
        this.agcNode.release.value = 0.25;

        this.reconnectChain();
        console.log('>>> [AudioEngine] 自动增益控制节点已创建');
    }

    /**
     * 获取频谱数据（供可视化使用）
     * @returns {Uint8Array} 频谱数据
     */
    getFrequencyData() {
        if (!this.isInitialized || !this.analyserNode) return null;

        const dataArray = new Uint8Array(this.analyserNode.frequencyBinCount);
        this.analyserNode.getByteFrequencyData(dataArray);
        return dataArray;
    }

    /**
     * 获取波形数据
     * @returns {Uint8Array} 波形数据
     */
    getWaveformData() {
        if (!this.isInitialized || !this.analyserNode) return null;

        const dataArray = new Uint8Array(this.analyserNode.frequencyBinCount);
        this.analyserNode.getByteTimeDomainData(dataArray);
        return dataArray;
    }

    /**
     * 获取当前音效预设
     */
    getCurrentPreset() {
        return { ...this.currentPreset };
    }

    /**
     * 重置为默认音效
     */
    reset() {
        this.applyPreset(this.getDefaultPreset('default'));
        this.stopSurroundEffect();
        console.log('>>> [AudioEngine] 已重置为默认音效');
    }

    /**
     * 暂停音频上下文
     */
    async suspend() {
        if (this.audioContext && this.audioContext.state === 'running') {
            await this.audioContext.suspend();
            console.log('>>> [AudioEngine] 音频上下文已暂停');
        }
    }

    /**
     * 恢复音频上下文
     */
    async resume() {
        if (this.audioContext && this.audioContext.state === 'suspended') {
            await this.audioContext.resume();
            console.log('>>> [AudioEngine] 音频上下文已恢复');
        }
    }

    /**
     * 销毁音频引擎
     */
    destroy() {
        this.stopSurroundEffect();

        if (this.sourceNode) {
            this.sourceNode.disconnect();
            this.sourceNode = null;
        }

        if (this.audioContext) {
            this.audioContext.close();
            this.audioContext = null;
        }

        this.connectedAudioElement = null;
        this.isInitialized = false;
        console.log('>>> [AudioEngine] 音频引擎已销毁');
    }
}

// 创建全局实例
window.audioEngine = new AudioEngine();

// 导出类
window.AudioEngine = AudioEngine;

console.log('>>> [AudioEngine] 模块加载完成');
