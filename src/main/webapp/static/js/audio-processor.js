/**
 * ============================================
 * AI 智能调音处理器
 * PC-A (音效处理核心)
 * 
 * 功能：
 * - 接收 PC-B 的 AI 调音参数
 * - 实时 DSP 处理（均衡器、动态压缩）
 * - 防止爆音保护
 * - 视觉反馈联动
 * ============================================
 */

class AIAudioProcessor {
    constructor(audioElement) {
        this.audioElement = audioElement;
        this.context = null;
        this.source = null;

        // 均衡器滤波器
        this.lowFilter = null;
        this.midFilter = null;
        this.highFilter = null;

        // 动态压缩器（防止爆音）
        this.compressor = null;

        // 实时音频分析器
        this.analyser = null;
        this.frequencyData = null;
        this.animationId = null;

        // 当前 AI 参数
        this.currentConfig = null;
        this.isProcessing = false;

        console.log('>>> [AIAudioProcessor] 实例已创建');
    }

    /**
     * 初始化音频处理链
     */
    async init() {
        if (this.isProcessing) {
            console.log('>>> [AIAudioProcessor] 已初始化，跳过');
            return true;
        }

        try {
            // 创建音频上下文
            const AudioContext = window.AudioContext || window.webkitAudioContext;
            this.context = new AudioContext();

            // 捕获音源
            this.source = this.context.createMediaElementSource(this.audioElement);

            // 创建均衡器滤波器
            // 低音滤波器 (Bass: 20Hz - 250Hz)
            this.lowFilter = this.context.createBiquadFilter();
            this.lowFilter.type = 'lowshelf';
            this.lowFilter.frequency.value = 250;
            this.lowFilter.gain.value = 0;

            // 中音滤波器 (Mid: 250Hz - 4000Hz，人声区域)
            this.midFilter = this.context.createBiquadFilter();
            this.midFilter.type = 'peaking';
            this.midFilter.frequency.value = 1000;
            this.midFilter.Q.value = 1.0;
            this.midFilter.gain.value = 0;

            // 高音滤波器 (Treble: 4000Hz - 20000Hz)
            this.highFilter = this.context.createBiquadFilter();
            this.highFilter.type = 'highshelf';
            this.highFilter.frequency.value = 4000;
            this.highFilter.gain.value = 0;

            // 创建动态压缩器（防止爆音）
            this.compressor = this.context.createDynamicsCompressor();
            this.compressor.threshold.value = -24;    // 阈值：-24dB
            this.compressor.knee.value = 30;          // 膝盖：30dB
            this.compressor.ratio.value = 12;         // 压缩比：12:1
            this.compressor.attack.value = 0.003;     // 启动时间：3ms
            this.compressor.release.value = 0.25;     // 释放时间：250ms

            // 创建实时音频分析器
            this.analyser = this.context.createAnalyser();
            this.analyser.fftSize = 64;  // 较小的 FFT 大小，减少计算量
            this.analyser.smoothingTimeConstant = 0.8;  // 平滑系数
            this.frequencyData = new Uint8Array(this.analyser.frequencyBinCount);

            // 连接处理链：源 -> 低音 -> 中音 -> 高音 -> 压缩器 -> 分析器 -> 输出
            this.source.connect(this.lowFilter);
            this.lowFilter.connect(this.midFilter);
            this.midFilter.connect(this.highFilter);
            this.highFilter.connect(this.compressor);
            this.compressor.connect(this.analyser);
            this.analyser.connect(this.context.destination);

            this.isProcessing = true;
            console.log('>>> [AIAudioProcessor] 音频处理链已建立');
            console.log('>>> [AIAudioProcessor] 采样率:', this.context.sampleRate);

            // 启动实时可视化
            this.startRealtimeVisualization();

            return true;
        } catch (error) {
            console.error('>>> [AIAudioProcessor] 初始化失败:', error);
            return false;
        }
    }

    /**
     * 应用来自 PC-B 的 AI 调音参数
     * @param {Object} config - AI 调音配置
     */
    async applyAITuning(config) {
        if (!config) {
            console.log('>>> [AIAudioProcessor] 无 AI 参数，跳过');
            return;
        }

        // 确保已初始化
        if (!this.isProcessing) {
            await this.init();
        }

        // 恢复音频上下文（浏览器安全策略）
        if (this.context.state === 'suspended') {
            await this.context.resume();
        }

        console.log('>>> [AIAudioProcessor] 正在应用 AI 音效:', config.presetName || config.name);

        // 保存当前配置
        this.currentConfig = config;

        // 获取当前时间（用于平滑过渡）
        const now = this.context.currentTime;
        const transitionTime = 1.0; // 1秒平滑过渡

        // 应用低音增益
        if (config.lowGain !== undefined) {
            const lowGain = this.clampGain(config.lowGain);
            this.lowFilter.gain.linearRampToValueAtTime(lowGain, now + transitionTime);
            console.log('>>> [AIAudioProcessor] 低音增益:', lowGain, 'dB');
        }

        // 应用中音增益
        if (config.midGain !== undefined) {
            const midGain = this.clampGain(config.midGain);
            this.midFilter.gain.linearRampToValueAtTime(midGain, now + transitionTime);
            console.log('>>> [AIAudioProcessor] 中音增益:', midGain, 'dB');
        }

        // 应用高音增益
        if (config.highGain !== undefined) {
            const highGain = this.clampGain(config.highGain);
            this.highFilter.gain.linearRampToValueAtTime(highGain, now + transitionTime);
            console.log('>>> [AIAudioProcessor] 高音增益:', highGain, 'dB');
        }

        // 显示提示
        this.showToast(config.presetName || config.name || 'AI 智能调音');

        // 触发视觉反馈
        this.triggerVisualFeedback(config);
    }

    /**
     * 限制增益范围，防止过度增强
     */
    clampGain(gain) {
        // 限制在 -12dB 到 +12dB 之间
        return Math.max(-12, Math.min(12, gain));
    }

    /**
     * 手动调整单个频段
     * @param {string} band - 频段 ('low', 'mid', 'high')
     * @param {number} gain - 增益值 (-12 到 12)
     */
    setBandGain(band, gain) {
        if (!this.isProcessing) return;

        const clampedGain = this.clampGain(gain);
        const now = this.context.currentTime;

        switch (band) {
            case 'low':
                this.lowFilter.gain.linearRampToValueAtTime(clampedGain, now + 0.1);
                break;
            case 'mid':
                this.midFilter.gain.linearRampToValueAtTime(clampedGain, now + 0.1);
                break;
            case 'high':
                this.highFilter.gain.linearRampToValueAtTime(clampedGain, now + 0.1);
                break;
        }

        console.log('>>> [AIAudioProcessor] 手动调整:', band, '=', clampedGain, 'dB');
    }

    /**
     * 启动实时可视化
     * 分析音频频率数据并更新 EQ 条
     */
    startRealtimeVisualization() {
        if (!this.analyser) return;

        const updateVisualization = () => {
            if (!this.isProcessing) return;

            // 获取频率数据
            this.analyser.getByteFrequencyData(this.frequencyData);

            // 计算三个频段的平均能量
            // 假设采样率 44100Hz，FFT 大小 64，每个 bin 约 344Hz
            const binCount = this.frequencyData.length;
            const lowEnd = Math.floor(binCount * 0.15);    // 低音: 0-15%
            const midEnd = Math.floor(binCount * 0.5);     // 中音: 15-50%
            // 高音: 50-100%

            let lowSum = 0, midSum = 0, highSum = 0;

            for (let i = 0; i < lowEnd; i++) {
                lowSum += this.frequencyData[i];
            }
            for (let i = lowEnd; i < midEnd; i++) {
                midSum += this.frequencyData[i];
            }
            for (let i = midEnd; i < binCount; i++) {
                highSum += this.frequencyData[i];
            }

            // 计算平均值 (0-255)
            const lowAvg = lowSum / lowEnd / 255;
            const midAvg = midSum / (midEnd - lowEnd) / 255;
            const highAvg = highSum / (binCount - midEnd) / 255;

            // 更新 EQ 可视化
            this.updateEQVisualization(lowAvg, midAvg, highAvg);

            // 继续下一帧
            this.animationId = requestAnimationFrame(updateVisualization);
        };

        // 启动可视化循环
        updateVisualization();
        console.log('>>> [AIAudioProcessor] 实时可视化已启动');
    }

    /**
     * 更新 EQ 可视化条
     */
    updateEQVisualization(lowEnergy, midEnergy, highEnergy) {
        const eqVisualizer = document.getElementById('aiEqVisualizer');
        if (!eqVisualizer) return;

        const bars = eqVisualizer.querySelectorAll('.eq-bar');
        if (bars.length < 3) return;

        // 获取基础高度（来自 AI 调音配置）
        const baseLow = this.currentConfig ? (this.currentConfig.lowGain || 0) : 0;
        const baseMid = this.currentConfig ? (this.currentConfig.midGain || 0) : 0;
        const baseHigh = this.currentConfig ? (this.currentConfig.highGain || 0) : 0;

        // 计算动态高度：基础高度 + 音频能量响应
        // 基础高度 50%，增益影响 ±20%，音频能量影响 ±30%
        const lowHeight = Math.min(100, Math.max(20, 50 + baseLow * 1.5 + lowEnergy * 30));
        const midHeight = Math.min(100, Math.max(20, 50 + baseMid * 1.5 + midEnergy * 30));
        const highHeight = Math.min(100, Math.max(20, 50 + baseHigh * 1.5 + highEnergy * 30));

        // 应用高度
        bars[0].style.height = lowHeight + '%';
        bars[1].style.height = midHeight + '%';
        bars[2].style.height = highHeight + '%';

        // 激活可视化器
        eqVisualizer.classList.add('active');
    }

    /**
     * 停止实时可视化
     */
    stopRealtimeVisualization() {
        if (this.animationId) {
            cancelAnimationFrame(this.animationId);
            this.animationId = null;
        }
    }

    /**
     * 重置为默认值
     */
    reset() {
        // 停止可视化
        this.stopRealtimeVisualization();
        if (!this.isProcessing) return;

        const now = this.context.currentTime;
        const transitionTime = 0.5;

        this.lowFilter.gain.linearRampToValueAtTime(0, now + transitionTime);
        this.midFilter.gain.linearRampToValueAtTime(0, now + transitionTime);
        this.highFilter.gain.linearRampToValueAtTime(0, now + transitionTime);

        this.currentConfig = null;
        console.log('>>> [AIAudioProcessor] 已重置为默认音效');
    }

    /**
     * 显示 AI 调音提示
     */
    showToast(name) {
        // 移除已有的 toast
        const existingToast = document.querySelector('.ai-tuning-toast');
        if (existingToast) {
            existingToast.remove();
        }

        const toast = document.createElement('div');
        toast.className = 'ai-tuning-toast';
        toast.innerHTML = '<div class="ai-toast-icon">✨</div><div class="ai-toast-text">AI 智能调音：' + name + '</div>';
        document.body.appendChild(toast);

        // 动画显示
        setTimeout(() => toast.classList.add('show'), 10);

        // 3秒后移除
        setTimeout(() => {
            toast.classList.remove('show');
            setTimeout(() => toast.remove(), 300);
        }, 3000);
    }

    /**
     * 触发视觉反馈（均衡器动画）
     */
    triggerVisualFeedback(config) {
        const eqVisualizer = document.getElementById('aiEqVisualizer');
        if (!eqVisualizer) return;

        // 更新均衡器条形图
        const bars = eqVisualizer.querySelectorAll('.eq-bar');
        if (bars.length >= 3) {
            // 低音条
            const lowHeight = Math.min(100, 50 + (config.lowGain || 0) * 4);
            bars[0].style.height = lowHeight + '%';
            bars[0].style.background = 'linear-gradient(to top, #667eea, #764ba2)';

            // 中音条
            const midHeight = Math.min(100, 50 + (config.midGain || 0) * 4);
            bars[1].style.height = midHeight + '%';
            bars[1].style.background = 'linear-gradient(to top, #f093fb, #f5576c)';

            // 高音条
            const highHeight = Math.min(100, 50 + (config.highGain || 0) * 4);
            bars[2].style.height = highHeight + '%';
            bars[2].style.background = 'linear-gradient(to top, #4facfe, #00f2fe)';
        }

        // 添加激活状态
        eqVisualizer.classList.add('active');
    }

    /**
     * 获取当前配置
     */
    getCurrentConfig() {
        return this.currentConfig ? { ...this.currentConfig } : null;
    }

    /**
     * 暂停音频上下文
     */
    async suspend() {
        if (this.context && this.context.state === 'running') {
            await this.context.suspend();
        }
    }

    /**
     * 恢复音频上下文
     */
    async resume() {
        if (this.context && this.context.state === 'suspended') {
            await this.context.resume();
        }
    }

    /**
     * 销毁处理器
     */
    destroy() {
        // 停止可视化
        this.stopRealtimeVisualization();

        if (this.source) {
            this.source.disconnect();
            this.source = null;
        }

        if (this.context) {
            this.context.close();
            this.context = null;
        }

        this.isProcessing = false;
        console.log('>>> [AIAudioProcessor] 处理器已销毁');
    }
}

// 导出类
window.AIAudioProcessor = AIAudioProcessor;

console.log('>>> [AIAudioProcessor] 模块加载完成');
