/**
 * ============================================
 * 音频频谱可视化器
 * PC-A (核心播放器 & 渲染器)
 * 
 * 功能：
 * - 实时渲染频谱动画
 * - 多种可视化模式（条形、波形、圆形）
 * - Canvas API 绘制
 * ============================================
 */

class AudioVisualizer {
    constructor(canvasId, audioEngine) {
        this.canvas = document.getElementById(canvasId);
        this.canvasId = canvasId;
        this.audioEngine = audioEngine;

        this.ctx = null;
        this.animationId = null;
        this.isRunning = false;

        // 可视化模式
        this.mode = 'bars'; // 'bars', 'wave', 'circle', 'particles'

        // 颜色主题
        this.colors = {
            primary: '#0099ff',
            secondary: '#ff6b6b',
            background: 'rgba(0, 0, 0, 0.1)',
            gradient: ['#0099ff', '#00f2fe', '#4facfe']
        };

        // 粒子系统（用于粒子模式）
        this.particles = [];

        // 初始化
        this.init();
    }

    /**
     * 初始化可视化器
     */
    init() {
        if (!this.canvas) {
            console.error('>>> [Visualizer] 找不到 Canvas 元素:', this.canvasId);
            return;
        }

        this.ctx = this.canvas.getContext('2d');
        this.resize();

        // 监听窗口大小变化
        window.addEventListener('resize', () => this.resize());

        console.log('>>> [Visualizer] 可视化器初始化完成');
    }

    /**
     * 调整 Canvas 大小
     */
    resize() {
        if (!this.canvas) return;

        const rect = this.canvas.parentElement.getBoundingClientRect();
        this.canvas.width = rect.width || 300;
        this.canvas.height = rect.height || 150;

        console.log('>>> [Visualizer] Canvas 尺寸:', this.canvas.width, 'x', this.canvas.height);
    }

    /**
     * 设置颜色主题
     */
    setColors(colors) {
        this.colors = { ...this.colors, ...colors };
    }

    /**
     * 设置可视化模式
     */
    setMode(mode) {
        this.mode = mode;
        this.particles = []; // 重置粒子
        console.log('>>> [Visualizer] 切换模式:', mode);
    }

    /**
     * 开始可视化
     */
    start() {
        if (this.isRunning) return;

        this.isRunning = true;
        this.render();
        console.log('>>> [Visualizer] 开始渲染');
    }

    /**
     * 停止可视化
     */
    stop() {
        this.isRunning = false;
        if (this.animationId) {
            cancelAnimationFrame(this.animationId);
            this.animationId = null;
        }
        console.log('>>> [Visualizer] 停止渲染');
    }

    /**
     * 主渲染循环
     */
    render() {
        if (!this.isRunning) return;

        // 获取频谱数据
        const frequencyData = this.audioEngine ? this.audioEngine.getFrequencyData() : null;

        // 清空画布
        this.clearCanvas();

        // 根据模式渲染
        switch (this.mode) {
            case 'bars':
                this.renderBars(frequencyData);
                break;
            case 'wave':
                this.renderWave(frequencyData);
                break;
            case 'circle':
                this.renderCircle(frequencyData);
                break;
            case 'particles':
                this.renderParticles(frequencyData);
                break;
            default:
                this.renderBars(frequencyData);
        }

        // 继续下一帧
        this.animationId = requestAnimationFrame(() => this.render());
    }

    /**
     * 清空画布
     */
    clearCanvas() {
        if (!this.ctx) return;

        // 使用渐变背景
        const gradient = this.ctx.createLinearGradient(0, 0, 0, this.canvas.height);
        gradient.addColorStop(0, 'rgba(0, 0, 0, 0.05)');
        gradient.addColorStop(1, 'rgba(0, 0, 0, 0.1)');

        this.ctx.fillStyle = gradient;
        this.ctx.fillRect(0, 0, this.canvas.width, this.canvas.height);
    }

    /**
     * 条形频谱渲染
     */
    renderBars(frequencyData) {
        if (!this.ctx || !frequencyData) return;

        const barCount = 64;
        const barWidth = this.canvas.width / barCount - 2;
        const heightScale = this.canvas.height / 256;

        for (let i = 0; i < barCount; i++) {
            // 采样频率数据
            const dataIndex = Math.floor(i * frequencyData.length / barCount);
            const value = frequencyData[dataIndex];

            // 计算条形高度
            const barHeight = value * heightScale * 0.8;

            // 计算位置
            const x = i * (barWidth + 2);
            const y = this.canvas.height - barHeight;

            // 创建渐变
            const gradient = this.ctx.createLinearGradient(x, y, x, this.canvas.height);
            gradient.addColorStop(0, this.colors.gradient[0]);
            gradient.addColorStop(0.5, this.colors.gradient[1]);
            gradient.addColorStop(1, this.colors.gradient[2]);

            // 绘制条形
            this.ctx.fillStyle = gradient;
            this.ctx.fillRect(x, y, barWidth, barHeight);

            // 顶部高光
            this.ctx.fillStyle = 'rgba(255, 255, 255, 0.8)';
            this.ctx.fillRect(x, y, barWidth, 2);
        }
    }

    /**
     * 波形渲染
     */
    renderWave(frequencyData) {
        if (!this.ctx || !frequencyData) return;

        const waveformData = this.audioEngine.getWaveformData();
        if (!waveformData) return;

        this.ctx.beginPath();
        this.ctx.strokeStyle = this.colors.primary;
        this.ctx.lineWidth = 2;

        const sliceWidth = this.canvas.width / waveformData.length;
        let x = 0;

        for (let i = 0; i < waveformData.length; i++) {
            const v = waveformData[i] / 128.0;
            const y = v * this.canvas.height / 2;

            if (i === 0) {
                this.ctx.moveTo(x, y);
            } else {
                this.ctx.lineTo(x, y);
            }

            x += sliceWidth;
        }

        this.ctx.lineTo(this.canvas.width, this.canvas.height / 2);
        this.ctx.stroke();

        // 镜像波形
        this.ctx.beginPath();
        this.ctx.strokeStyle = this.colors.secondary;
        this.ctx.lineWidth = 1;

        x = 0;
        for (let i = 0; i < waveformData.length; i++) {
            const v = waveformData[i] / 128.0;
            const y = this.canvas.height - (v * this.canvas.height / 2);

            if (i === 0) {
                this.ctx.moveTo(x, y);
            } else {
                this.ctx.lineTo(x, y);
            }

            x += sliceWidth;
        }

        this.ctx.stroke();
    }

    /**
     * 圆形频谱渲染
     */
    renderCircle(frequencyData) {
        if (!this.ctx || !frequencyData) return;

        const centerX = this.canvas.width / 2;
        const centerY = this.canvas.height / 2;
        const radius = Math.min(centerX, centerY) * 0.5;
        const barCount = 180;

        for (let i = 0; i < barCount; i++) {
            const dataIndex = Math.floor(i * frequencyData.length / barCount);
            const value = frequencyData[dataIndex];

            const angle = (i / barCount) * Math.PI * 2;
            const barHeight = value * 0.3;

            const x1 = centerX + Math.cos(angle) * radius;
            const y1 = centerY + Math.sin(angle) * radius;
            const x2 = centerX + Math.cos(angle) * (radius + barHeight);
            const y2 = centerY + Math.sin(angle) * (radius + barHeight);

            // 颜色渐变
            const hue = (i / barCount) * 360;
            this.ctx.strokeStyle = 'hsl(' + hue + ', 80%, 60%)';
            this.ctx.lineWidth = 2;

            this.ctx.beginPath();
            this.ctx.moveTo(x1, y1);
            this.ctx.lineTo(x2, y2);
            this.ctx.stroke();
        }

        // 中心圆
        this.ctx.beginPath();
        this.ctx.arc(centerX, centerY, radius * 0.3, 0, Math.PI * 2);
        this.ctx.fillStyle = 'rgba(0, 153, 255, 0.3)';
        this.ctx.fill();
    }

    /**
     * 粒子模式渲染
     */
    renderParticles(frequencyData) {
        if (!this.ctx) return;

        // 根据音频数据生成新粒子
        if (frequencyData) {
            const avgValue = frequencyData.reduce((a, b) => a + b, 0) / frequencyData.length;

            if (avgValue > 50 && this.particles.length < 100) {
                this.particles.push(this.createParticle());
            }
        }

        // 更新和绘制粒子
        for (let i = this.particles.length - 1; i >= 0; i--) {
            const p = this.particles[i];

            // 更新位置
            p.x += p.vx;
            p.y += p.vy;
            p.life -= 0.02;

            // 移除死亡粒子
            if (p.life <= 0) {
                this.particles.splice(i, 1);
                continue;
            }

            // 绘制粒子
            this.ctx.beginPath();
            this.ctx.arc(p.x, p.y, p.size * p.life, 0, Math.PI * 2);
            this.ctx.fillStyle = 'rgba(' + p.color + ', ' + p.life + ')';
            this.ctx.fill();
        }
    }

    /**
     * 创建粒子
     */
    createParticle() {
        const colors = [
            '0, 153, 255',
            '255, 107, 107',
            '79, 172, 254',
            '0, 242, 254'
        ];

        return {
            x: this.canvas.width / 2,
            y: this.canvas.height / 2,
            vx: (Math.random() - 0.5) * 4,
            vy: (Math.random() - 0.5) * 4,
            size: Math.random() * 5 + 2,
            life: 1,
            color: colors[Math.floor(Math.random() * colors.length)]
        };
    }

    /**
     * 销毁可视化器
     */
    destroy() {
        this.stop();
        this.particles = [];
        console.log('>>> [Visualizer] 可视化器已销毁');
    }
}

// 导出到全局
window.AudioVisualizer = AudioVisualizer;

console.log('>>> [Visualizer] 模块加载完成');
