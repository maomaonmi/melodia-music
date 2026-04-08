/**
 * ============================================
 * AI 镜像画布 - 音准修复可视化
 * PC-A 高级可视化组件
 *
 * 功能：
 * - 钢琴卷帘风格背景
 * - 红色曲线：用户原始音高（真实波动）
 * - 绿色曲线：AI 修正后的完美音高
 * - 实时显示升降调偏移量
 * ============================================
 */
class AIKaraokePainter {
    constructor(canvasId, options = {}) {
        this.canvas = document.getElementById(canvasId);
        if (!this.canvas) {
            console.error('>>> [AI-Painter] Canvas 元素未找到:', canvasId);
            return;
        }
        this.ctx = this.canvas.getContext('2d');
        this.resize();

        // 映射配置：Y轴显示 C3 到 C6 的音域
        this.minMidi = 48; // C3
        this.maxMidi = 84; // C6
        this.noteRange = this.maxMidi - this.minMidi;

        // 动画配置
        this.animationProgress = 0;
        this.isAnimating = false;

        // 缓存网格
        this.gridCanvas = document.createElement('canvas');
        this.gridCanvas.width = this.width;
        this.gridCanvas.height = this.height;
        this.gridCtx = this.gridCanvas.getContext('2d');
        this.drawGridToCache();

        // 音频播放配置
        this.userAudioUrl = options.userAudioUrl || null;  // 用户录音 URL
        this.targetAudioUrl = options.targetAudioUrl || null;  // 原唱/伴奏 URL
        this.userAudioPlayer = null;
        this.targetAudioPlayer = null;
        this.isPlayingUser = false;
        this.isPlayingTarget = false;

        // 绑定点击事件
        this.bindClickEvents();

        console.log('>>> [AI-Painter] 初始化完成，画布尺寸:', this.width, 'x', this.height);
    }

    /**
     * 调整画布尺寸
     */
    resize() {
        const rect = this.canvas.getBoundingClientRect();
        this.canvas.width = rect.width;
        this.canvas.height = rect.height;
        this.width = this.canvas.width;
        this.height = this.canvas.height;
        this.pixelsPerNote = this.height / this.noteRange;
    }

    /**
     * 绘制钢琴卷帘网格到缓存
     */
    drawGridToCache() {
        const ctx = this.gridCtx;
        const width = this.gridCanvas.width;
        const height = this.gridCanvas.height;

        // 深色背景
        ctx.fillStyle = '#0a0a0a';
        ctx.fillRect(0, 0, width, height);

        // 绘制水平网格线（音阶线）
        for (let i = 0; i <= this.noteRange; i++) {
            const midi = this.minMidi + i;
            const y = height - (i * this.pixelsPerNote);

            // 判断是否是 C 音（Do）
            const isC = midi % 12 === 0;
            const isBlackKey = [1, 3, 6, 8, 10].includes(midi % 12);

            if (isC) {
                // C 音用亮色线
                ctx.strokeStyle = 'rgba(255, 255, 255, 0.3)';
                ctx.lineWidth = 2;
                // 标注音名
                ctx.fillStyle = 'rgba(255, 255, 255, 0.5)';
                ctx.font = '10px Arial';
                ctx.fillText('C' + (Math.floor(midi / 12) - 1), 5, y + 3);
            } else if (isBlackKey) {
                // 黑键区域用深色背景
                ctx.fillStyle = 'rgba(255, 255, 255, 0.03)';
                ctx.fillRect(0, y - this.pixelsPerNote, width, this.pixelsPerNote);
                continue;
            } else {
                // 其他白键用细线
                ctx.strokeStyle = 'rgba(255, 255, 255, 0.08)';
                ctx.lineWidth = 1;
            }

            ctx.beginPath();
            ctx.moveTo(0, y);
            ctx.lineTo(width, y);
            ctx.stroke();
        }

        // 绘制垂直时间线（每5秒一条）
        ctx.strokeStyle = 'rgba(255, 255, 255, 0.05)';
        ctx.lineWidth = 1;
        for (let x = 0; x < width; x += 100) {
            ctx.beginPath();
            ctx.moveTo(x, 0);
            ctx.lineTo(x, height);
            ctx.stroke();
        }
    }

    /**
     * 清空画布并绘制网格
     */
    clear() {
        if (!this.ctx) return;
        // 从缓存复制网格
        this.ctx.drawImage(this.gridCanvas, 0, 0);
    }

    /**
     * ============================================
     * 核心功能：绘制双动态曲线
     * @param {Array} rawData - PC-B 返回的原始比对数据包
     * @param {Number} keyShift - AI 自动识别的升降调偏移
     * ============================================
     */
    renderComparison(rawData, keyShift = 0) {
        if (!this.ctx) {
            console.error('>>> [AI-Painter] 画布未初始化');
            return;
        }

        this.clear();

        if (!rawData || rawData.length === 0) {
            console.warn('>>> [AI-Painter] 无数据可渲染');
            this.drawNoDataMessage();
            return;
        }

        console.log(`>>> [AI-Painter] 正在渲染 AI 修正曲线，数据点数: ${rawData.length}，偏移量: ${keyShift}`);

        // 数据预处理：过滤无效点并计算范围
        const validData = rawData.filter(p => p.user_note > 0 || p.target_note > 0);
        if (validData.length === 0) {
            console.warn('>>> [AI-Painter] 无有效音高数据');
            this.drawNoDataMessage();
            return;
        }

        // 自动调整音域范围
        this.autoAdjustRange(validData);

        // 启动动画
        this.startAnimation(validData, keyShift);

        // 绘制 UI 信息
        this.drawShiftInfo(keyShift, validData.length);
    }

    /**
     * 自动调整显示范围
     */
    autoAdjustRange(data) {
        let minNote = 127, maxNote = 0;
        data.forEach(p => {
            if (p.user_note > 0) {
                minNote = Math.min(minNote, p.user_note);
                maxNote = Math.max(maxNote, p.user_note);
            }
            if (p.target_note > 0) {
                minNote = Math.min(minNote, p.target_note);
                maxNote = Math.max(maxNote, p.target_note);
            }
        });

        // 添加边距
        const margin = 6;
        this.minMidi = Math.max(0, Math.floor(minNote) - margin);
        this.maxMidi = Math.min(127, Math.ceil(maxNote) + margin);
        this.noteRange = this.maxMidi - this.minMidi;
        this.pixelsPerNote = this.height / this.noteRange;

        // 重新绘制网格缓存
        this.drawGridToCache();
    }

    /**
     * 启动绘制动画
     */
    startAnimation(data, keyShift) {
        this.animationProgress = 0;
        this.isAnimating = true;

        const animate = () => {
            if (!this.isAnimating) return;

            this.animationProgress += 0.02;
            if (this.animationProgress >= 1) {
                this.animationProgress = 1;
                this.isAnimating = false;
            }

            this.clear();

            // 绘制用户原始音高 (红色、虚线)
            this.drawCurve(data, 'user_note', '#ff4d4f', [3, 3], 2, false);

            // 绘制 AI 修正后的音高 (绿色、实线、发光)
            this.drawCurve(data, 'target_note', '#52c41a', [], 3, true);

            // 绘制修正差异区域
            this.drawCorrectionArea(data);

            // 绘制 UI 信息
            this.drawShiftInfo(keyShift, data.length);

            if (this.isAnimating) {
                requestAnimationFrame(animate);
            }
        };

        animate();
    }

    /**
     * 绘制曲线
     */
    drawCurve(data, field, color, dash, width, glow = false) {
        const ctx = this.ctx;
        const displayCount = Math.floor(data.length * this.animationProgress);
        if (displayCount < 2) return;

        ctx.save();
        ctx.beginPath();
        ctx.setLineDash(dash);
        ctx.strokeStyle = color;
        ctx.lineWidth = width;
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';

        if (glow) {
            ctx.shadowBlur = 15;
            ctx.shadowColor = color;
        }

        const stepX = this.width / (data.length - 1);
        let firstPoint = true;

        for (let i = 0; i < displayCount; i++) {
            const point = data[i];
            const midi = point[field];

            if (midi <= 0 || midi > 127) {
                firstPoint = true;
                continue;
            }

            const x = i * stepX;
            const y = this.height - (midi - this.minMidi) * this.pixelsPerNote;

            if (firstPoint) {
                ctx.moveTo(x, y);
                firstPoint = false;
            } else {
                // 使用贝塞尔曲线使线条更平滑
                const prevPoint = data[i - 1];
                const prevMidi = prevPoint[field];
                if (prevMidi > 0) {
                    const prevX = (i - 1) * stepX;
                    const prevY = this.height - (prevMidi - this.minMidi) * this.pixelsPerNote;
                    const cpX = (prevX + x) / 2;
                    ctx.quadraticCurveTo(prevX, prevY, cpX, (prevY + y) / 2);
                    ctx.lineTo(x, y);
                }
            }
        }

        ctx.stroke();
        ctx.restore();
    }

    /**
     * 绘制修正区域（红绿线之间的填充）
     */
    drawCorrectionArea(data) {
        const ctx = this.ctx;
        const displayCount = Math.floor(data.length * this.animationProgress);
        if (displayCount < 2) return;

        const stepX = this.width / (data.length - 1);

        ctx.save();
        ctx.globalAlpha = 0.15;

        for (let i = 0; i < displayCount; i++) {
            const point = data[i];
            const userMidi = point.user_note;
            const targetMidi = point.target_note;

            if (userMidi <= 0 || targetMidi <= 0) continue;

            const x = i * stepX;
            const userY = this.height - (userMidi - this.minMidi) * this.pixelsPerNote;
            const targetY = this.height - (targetMidi - this.minMidi) * this.pixelsPerNote;

            // 绘制连接线
            const gradient = ctx.createLinearGradient(x, userY, x, targetY);
            if (Math.abs(userMidi - targetMidi) > 1) {
                // 差异大用红色渐变
                gradient.addColorStop(0, '#ff4d4f');
                gradient.addColorStop(1, '#52c41a');
            } else {
                // 差异小用绿色渐变
                gradient.addColorStop(0, '#52c41a');
                gradient.addColorStop(1, '#52c41a');
            }

            ctx.strokeStyle = gradient;
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.moveTo(x, userY);
            ctx.lineTo(x, targetY);
            ctx.stroke();
        }

        ctx.restore();
    }

    /**
     * 绘制升降调信息
     */
    drawShiftInfo(shift, dataCount) {
        const ctx = this.ctx;

        // 背景面板
        ctx.fillStyle = 'rgba(0, 0, 0, 0.7)';
        ctx.roundRect = ctx.roundRect || function(x, y, w, h, r) {
            ctx.beginPath();
            ctx.moveTo(x + r, y);
            ctx.lineTo(x + w - r, y);
            ctx.quadraticCurveTo(x + w, y, x + w, y + r);
            ctx.lineTo(x + w, y + h - r);
            ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
            ctx.lineTo(x + r, y + h);
            ctx.quadraticCurveTo(x, y + h, x, y + h - r);
            ctx.lineTo(x, y + r);
            ctx.quadraticCurveTo(x, y, x + r, y);
            ctx.closePath();
        };

        // 绘制信息卡片
        const cardWidth = 200;
        const cardHeight = 70;
        const x = this.width - cardWidth - 20;
        const y = 20;

        ctx.save();
        ctx.fillStyle = 'rgba(20, 20, 30, 0.9)';
        ctx.strokeStyle = 'rgba(82, 196, 26, 0.5)';
        ctx.lineWidth = 1;

        // 使用圆角矩形
        ctx.beginPath();
        ctx.roundRect(x, y, cardWidth, cardHeight, 8);
        ctx.fill();
        ctx.stroke();

        // 标题
        ctx.fillStyle = '#888';
        ctx.font = '12px Arial';
        ctx.fillText('AI 音准分析', x + 15, y + 20);

        // 升降调信息
        ctx.fillStyle = shift === 0 ? '#52c41a' : '#faad14';
        ctx.font = 'bold 16px Arial';
        const shiftText = shift === 0 ? '标准调式' : `自动适配: ${shift > 0 ? '+' : ''}${shift} 半音`;
        ctx.fillText(shiftText, x + 15, y + 45);

        // 数据点信息
        ctx.fillStyle = '#666';
        ctx.font = '11px Arial';
        ctx.fillText(`采样点: ${dataCount}`, x + 15, y + 62);

        ctx.restore();
    }

    /**
     * 绑定点击事件 - 点击曲线播放音频
     */
    bindClickEvents() {
        if (!this.canvas) return;

        this.canvas.style.cursor = 'pointer';

        this.canvas.addEventListener('click', (e) => {
            const rect = this.canvas.getBoundingClientRect();
            const y = e.clientY - rect.top;
            const height = rect.height;

            // 判断点击位置：上半部分点击绿线（原唱），下半部分点击红线（用户录音）
            const isTopHalf = y < height / 2;

            if (isTopHalf) {
                // 点击上半部分 - 播放原唱/AI修正音轨
                this.toggleTargetAudio();
            } else {
                // 点击下半部分 - 播放用户录音
                this.toggleUserAudio();
            }
        });

        // 鼠标移动时改变光标样式
        this.canvas.addEventListener('mousemove', (e) => {
            const rect = this.canvas.getBoundingClientRect();
            const y = e.clientY - rect.top;
            const height = rect.height;

            if (y < height / 2) {
                this.canvas.title = '点击播放原唱/AI修正音轨 (绿线)';
            } else {
                this.canvas.title = '点击播放用户录音 (红线)';
            }
        });
    }

    /**
     * 切换用户录音播放
     */
    toggleUserAudio() {
        if (!this.userAudioUrl) {
            console.warn('>>> [AI-Painter] 没有用户录音数据');
            this.showToast('暂无用户录音');
            return;
        }

        if (this.isPlayingUser) {
            this.stopUserAudio();
        } else {
            this.playUserAudio();
        }
    }

    /**
     * 切换原唱/AI音轨播放
     */
    toggleTargetAudio() {
        if (!this.targetAudioUrl) {
            console.warn('>>> [AI-Painter] 没有原唱音轨数据');
            this.showToast('暂无原唱音轨');
            return;
        }

        if (this.isPlayingTarget) {
            this.stopTargetAudio();
        } else {
            this.playTargetAudio();
        }
    }

    /**
     * 播放用户录音
     */
    playUserAudio() {
        if (this.userAudioPlayer) {
            this.userAudioPlayer.pause();
        }

        this.userAudioPlayer = new Audio(this.userAudioUrl);
        this.userAudioPlayer.play();
        this.isPlayingUser = true;

        this.userAudioPlayer.onended = () => {
            this.isPlayingUser = false;
            this.drawPlayIndicator();
        };

        this.userAudioPlayer.onerror = () => {
            console.error('>>> [AI-Painter] 用户录音播放失败');
            this.isPlayingUser = false;
            this.showToast('播放失败');
        };

        this.showToast('🔴 播放用户录音');
        this.drawPlayIndicator();
        console.log('>>> [AI-Painter] 开始播放用户录音');
    }

    /**
     * 停止用户录音
     */
    stopUserAudio() {
        if (this.userAudioPlayer) {
            this.userAudioPlayer.pause();
            this.userAudioPlayer.currentTime = 0;
        }
        this.isPlayingUser = false;
        this.drawPlayIndicator();
        console.log('>>> [AI-Painter] 停止播放用户录音');
    }

    /**
     * 播放原唱/AI音轨
     */
    playTargetAudio() {
        if (this.targetAudioPlayer) {
            this.targetAudioPlayer.pause();
        }

        this.targetAudioPlayer = new Audio(this.targetAudioUrl);

        // 添加跨域支持
        this.targetAudioPlayer.crossOrigin = 'anonymous';

        this.targetAudioPlayer.onended = () => {
            this.isPlayingTarget = false;
            this.drawPlayIndicator();
        };

        this.targetAudioPlayer.onerror = (e) => {
            console.error('>>> [AI-Painter] 原唱音轨播放失败:', e);
            this.isPlayingTarget = false;
            this.drawPlayIndicator();
            this.showToast('🟡 原唱加载失败，仅展示音准曲线');
        };

        // 尝试播放
        const playPromise = this.targetAudioPlayer.play();
        if (playPromise !== undefined) {
            playPromise.then(() => {
                this.isPlayingTarget = true;
                this.showToast('🟢 播放原唱/AI修正音轨');
                this.drawPlayIndicator();
                console.log('>>> [AI-Painter] 开始播放原唱音轨');
            }).catch(err => {
                console.error('>>> [AI-Painter] 播放被拒绝:', err);
                this.isPlayingTarget = false;
                this.drawPlayIndicator();
                this.showToast('🟡 原唱暂不可用');
            });
        }
    }

    /**
     * 停止原唱/AI音轨
     */
    stopTargetAudio() {
        if (this.targetAudioPlayer) {
            this.targetAudioPlayer.pause();
            this.targetAudioPlayer.currentTime = 0;
        }
        this.isPlayingTarget = false;
        this.drawPlayIndicator();
        console.log('>>> [AI-Painter] 停止播放原唱音轨');
    }

    /**
     * 绘制播放指示器
     */
    drawPlayIndicator() {
        if (!this.ctx) return;

        // 在画布底部绘制播放状态指示器
        const ctx = this.ctx;
        const padding = 10;
        const size = 30;

        // 清除之前的指示器区域
        ctx.clearRect(padding, this.height - size - padding, size * 2 + 20, size + 10);

        // 绘制用户录音指示器（左下角）
        ctx.save();
        ctx.fillStyle = this.isPlayingUser ? '#ff4d4f' : 'rgba(255, 77, 79, 0.3)';
        ctx.beginPath();
        ctx.arc(padding + size/2, this.height - padding - size/2, size/2, 0, Math.PI * 2);
        ctx.fill();

        // 绘制播放图标
        ctx.fillStyle = '#fff';
        ctx.font = '14px Arial';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText(this.isPlayingUser ? '⏸' : '▶', padding + size/2, this.height - padding - size/2);
        ctx.restore();

        // 绘制原唱指示器
        ctx.save();
        ctx.fillStyle = this.isPlayingTarget ? '#52c41a' : 'rgba(82, 196, 26, 0.3)';
        ctx.beginPath();
        ctx.arc(padding + size + 20 + size/2, this.height - padding - size/2, size/2, 0, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = '#fff';
        ctx.fillText(this.isPlayingTarget ? '⏸' : '▶', padding + size + 20 + size/2, this.height - padding - size/2);
        ctx.restore();
    }

    /**
     * 显示提示信息
     */
    showToast(message) {
        // 创建临时提示元素
        const toast = document.createElement('div');
        toast.style.cssText = `
            position: fixed;
            bottom: 100px;
            left: 50%;
            transform: translateX(-50%);
            background: rgba(0, 0, 0, 0.8);
            color: #fff;
            padding: 12px 24px;
            border-radius: 25px;
            font-size: 14px;
            z-index: 10000;
            animation: fadeInOut 2s ease;
            pointer-events: none;
        `;
        toast.textContent = message;
        document.body.appendChild(toast);

        setTimeout(() => {
            toast.remove();
        }, 2000);
    }

    /**
     * 绘制无数据提示
     */
    drawNoDataMessage() {
        const ctx = this.ctx;
        ctx.save();
        ctx.fillStyle = 'rgba(255, 255, 255, 0.5)';
        ctx.font = '16px Arial';
        ctx.textAlign = 'center';
        ctx.fillText('暂无音准数据', this.width / 2, this.height / 2);
        ctx.restore();
    }

    /**
     * 销毁画布
     */
    destroy() {
        this.isAnimating = false;
        this.ctx = null;
        this.canvas = null;
    }
}

// 导出到全局
window.AIKaraokePainter = AIKaraokePainter;

console.log('>>> [AI-Painter] AI Karaoke Painter 已加载');
