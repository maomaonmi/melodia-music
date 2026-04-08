/**
 * ============================================
 * 音准瀑布流图可视化器
 * PC-A (UI 渲染)
 * 
 * 功能：
 * - 在屏幕上画出"音准线条"
 * - 显示实时得分
 * - 滚动的音准瀑布流效果
 * - Perfect/Great/Good/Miss 评级显示
 * ============================================
 */

class ScoreVisualizer {
    constructor(canvasId) {
        this.canvas = document.getElementById(canvasId);
        this.ctx = null;

        // 可视化参数
        this.width = 0;
        this.height = 0;

        // 音高范围 (Hz)
        this.minFreq = 80;
        this.maxFreq = 1000;

        // 滚动参数
        this.scrollSpeed = 2;
        this.currentOffset = 0;

        // 音准线条数据
        this.pitchHistory = [];
        this.standardLine = [];
        // 在完整模式下，需要存储更多数据点（230秒 * 50fps = 11500个点）
        this.maxHistoryLength = 15000;

        // 音轨总时长（用于完整显示模式）
        this.trackDuration = 0;

        // 评分统计
        this.stats = {
            perfect: 0,
            great: 0,
            good: 0,
            ok: 0,
            miss: 0,
            total: 0
        };

        // 连击系统
        this.combo = 0;
        this.maxCombo = 0;

        // 颜色配置
        this.colors = {
            perfect: '#FFD700',
            great: '#00FF00',
            good: '#00BFFF',
            ok: '#FFA500',
            miss: '#FF4444',
            standard: 'rgba(255, 255, 255, 0.3)',
            user: '#4facfe',
            background: '#1a1a2e',
            grid: 'rgba(255, 255, 255, 0.1)'
        };

        // 动画状态
        this.isRunning = false;
        this.animationId = null;

        // 初始化
        this.init();
    }

    /**
     * 初始化可视化器
     */
    init() {
        if (!this.canvas) {
            console.error('>>> [ScoreVisualizer] 找不到 Canvas 元素');
            return;
        }

        this.ctx = this.canvas.getContext('2d');
        this.resize();

        // 监听窗口大小变化
        window.addEventListener('resize', () => this.resize());

        console.log('>>> [ScoreVisualizer] 可视化器初始化完成');
    }

    /**
     * 调整画布大小
     */
    resize() {
        if (!this.canvas) return;

        const rect = this.canvas.parentElement.getBoundingClientRect();
        this.width = rect.width || 800;
        this.height = rect.height || 400;

        this.canvas.width = this.width;
        this.canvas.height = this.height;

        console.log('>>> [ScoreVisualizer] Canvas 尺寸:', this.width, 'x', this.height);
    }

    /**
     * 设置标准音轨线
     */
    setStandardLine(melodyData) {
        this.standardLine = melodyData || [];
        console.log('>>> [ScoreVisualizer] 设置标准音轨，共', this.standardLine.length, '个音符');

        // 计算音轨总时长，用于完整显示模式
        if (this.standardLine.length > 0) {
            const lastNote = this.standardLine[this.standardLine.length - 1];
            this.trackDuration = lastNote.time + (lastNote.duration || 0.5);
            console.log('>>> [ScoreVisualizer] 音轨总时长:', this.trackDuration, '秒');
        }
    }

    /**
     * 开始可视化
     */
    start() {
        if (this.isRunning) return;

        this.isRunning = true;
        this.render();
        console.log('>>> [ScoreVisualizer] 开始渲染');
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
        console.log('>>> [ScoreVisualizer] 停止渲染');
    }

    /**
     * 重置可视化器
     */
    reset() {
        this.pitchHistory = [];
        this.currentOffset = 0;
        this.stats = { perfect: 0, great: 0, good: 0, ok: 0, miss: 0, total: 0 };
        this.combo = 0;
        this.maxCombo = 0;
        // 注意：保留 trackDuration 和 standardLine，以便重新开始时仍能显示完整音轨
        console.log('>>> [ScoreVisualizer] 已重置（保留音轨数据）');
    }

    /**
     * 添加音高数据点
     */
    addPitchPoint(data) {
        const point = {
            freq: data.freq,
            note: data.note,
            time: data.time,
            rating: data.score ? data.score.rating : 'none',
            standardFreq: data.score ? data.score.standardFreq : 0,
            diff: data.score ? data.score.diff : 0
        };

        this.pitchHistory.push(point);

        // 限制历史长度（保留约 10 秒的数据，与显示窗口匹配）
        // 波形滚动模式显示 10 秒窗口
        const maxPointsForWaveform = 600; // 10 秒 * 60fps
        if (this.pitchHistory.length > maxPointsForWaveform) {
            this.pitchHistory.shift();
        }

        // 更新统计
        if (point.rating !== 'none') {
            this.stats.total++;
            if (this.stats[point.rating] !== undefined) {
                this.stats[point.rating]++;
            }

            // 更新连击
            if (point.rating === 'perfect' || point.rating === 'great') {
                this.combo++;
                if (this.combo > this.maxCombo) {
                    this.maxCombo = this.combo;
                }
            } else if (point.rating === 'miss') {
                this.combo = 0;
            }
        }
    }

    /**
     * 主渲染循环
     */
    render() {
        if (!this.isRunning) return;

        // 清空画布
        this.clearCanvas();

        // 绘制背景网格
        this.drawGrid();

        // 绘制标准音轨线（波形滚动模式）
        this.drawStandardLineWaveform();

        // 绘制用户音高线（波形滚动模式）
        this.drawUserPitchLineWaveform();

        // 绘制当前指示器（固定在右侧）
        this.drawCurrentIndicatorFixed();

        // 绘制评分显示
        this.drawScoreDisplay();

        // 继续下一帧
        this.animationId = requestAnimationFrame(() => this.render());
    }

    /**
     * 清空画布
     */
    clearCanvas() {
        if (!this.ctx) return;

        // 渐变背景
        const gradient = this.ctx.createLinearGradient(0, 0, 0, this.height);
        gradient.addColorStop(0, this.colors.background);
        gradient.addColorStop(1, '#16213e');

        this.ctx.fillStyle = gradient;
        this.ctx.fillRect(0, 0, this.width, this.height);
    }

    /**
     * 绘制背景网格
     */
    drawGrid() {
        if (!this.ctx) return;

        this.ctx.strokeStyle = this.colors.grid;
        this.ctx.lineWidth = 1;

        // 水平线（音高刻度）
        const freqSteps = [100, 200, 300, 400, 500, 600, 700, 800, 900];
        for (const freq of freqSteps) {
            const y = this.freqToY(freq);
            this.ctx.beginPath();
            this.ctx.moveTo(0, y);
            this.ctx.lineTo(this.width, y);
            this.ctx.stroke();

            // 频率标签
            this.ctx.fillStyle = 'rgba(255, 255, 255, 0.3)';
            this.ctx.font = '10px Arial';
            this.ctx.fillText(freq + 'Hz', 5, y - 3);
        }

        // 垂直线（时间刻度）
        const timeStep = 50;
        for (let x = 0; x < this.width; x += timeStep) {
            this.ctx.beginPath();
            this.ctx.moveTo(x, 0);
            this.ctx.lineTo(x, this.height);
            this.ctx.stroke();
        }
    }

    /**
     * 绘制标准音轨线
     * 完整显示模式：绘制整首歌曲的音轨
     */
    drawStandardLine() {
        if (!this.ctx || this.standardLine.length === 0) return;

        // 使用更醒目的样式绘制标准音轨
        this.ctx.strokeStyle = 'rgba(255, 255, 255, 0.5)';
        this.ctx.lineWidth = 2;
        this.ctx.beginPath();

        let started = false;

        for (let i = 0; i < this.standardLine.length; i++) {
            const note = this.standardLine[i];
            const x = this.timeToX(note.time);
            const y = this.freqToY(note.freq);

            // 在完整模式下，所有音符都应该在画布范围内
            // 但为了性能，仍然跳过明显超出范围的
            if (x < -10 || x > this.width + 10) continue;

            if (!started) {
                this.ctx.moveTo(x, y);
                started = true;
            } else {
                this.ctx.lineTo(x, y);
            }

            // 绘制音符块（根据音高显示不同颜色）
            const duration = note.duration || 0.5;
            const endX = this.timeToX(note.time + duration);
            const width = Math.max(2, endX - x);

            // 根据频率选择颜色
            let noteColor;
            if (note.freq < 200) {
                noteColor = 'rgba(102, 126, 234, 0.6)'; // 低音 - 紫色
            } else if (note.freq < 500) {
                noteColor = 'rgba(79, 172, 254, 0.6)'; // 中音 - 蓝色
            } else {
                noteColor = 'rgba(0, 242, 254, 0.6)'; // 高音 - 青色
            }

            this.ctx.fillStyle = noteColor;
            this.ctx.fillRect(x, y - 6, width, 12);
        }

        this.ctx.stroke();

        // 绘制小节线（每 4 拍一条）
        this.drawMeasureLines();
    }

    /**
     * 绘制小节线
     */
    drawMeasureLines() {
        if (!this.trackDuration) return;

        // 假设每拍 0.5 秒，每小节 4 拍 = 2 秒
        const measureInterval = 2;
        this.ctx.strokeStyle = 'rgba(255, 255, 255, 0.1)';
        this.ctx.lineWidth = 1;
        this.ctx.setLineDash([5, 5]);

        for (let t = 0; t < this.trackDuration; t += measureInterval) {
            const x = this.timeToX(t);
            this.ctx.beginPath();
            this.ctx.moveTo(x, 0);
            this.ctx.lineTo(x, this.height);
            this.ctx.stroke();
        }

        this.ctx.setLineDash([]);
    }

    /**
     * 绘制用户音高线
     * 完整显示模式：绘制用户的演唱轨迹
     */
    drawUserPitchLine() {
        if (!this.ctx || this.pitchHistory.length === 0) return;

        let prevPoint = null;

        for (let i = 0; i < this.pitchHistory.length; i++) {
            const point = this.pitchHistory[i];
            const x = this.timeToX(point.time);
            const y = this.freqToY(point.freq);

            // 在完整模式下放宽可见区域检查
            if (x < -10 || x > this.width + 10) continue;

            // 根据评级选择颜色
            const color = this.colors[point.rating] || this.colors.user;

            // 绘制连线
            if (prevPoint) {
                const prevX = this.timeToX(prevPoint.time);
                const prevY = this.freqToY(prevPoint.freq);

                this.ctx.strokeStyle = color;
                this.ctx.lineWidth = 2;
                this.ctx.beginPath();
                this.ctx.moveTo(prevX, prevY);
                this.ctx.lineTo(x, y);
                this.ctx.stroke();
            }

            // 绘制数据点（在完整模式下缩小点的大小）
            this.ctx.fillStyle = color;
            this.ctx.beginPath();
            const dotSize = this.isFullMode() ? 2 : 4;
            this.ctx.arc(x, y, dotSize, 0, Math.PI * 2);
            this.ctx.fill();

            // 绘制评级文字（仅在非完整模式或重要节点）
            if (point.rating !== 'none' && (!this.isFullMode() || point.rating === 'perfect')) {
                this.ctx.fillStyle = color;
                this.ctx.font = 'bold 10px Arial';
                this.ctx.fillText(point.rating.toUpperCase(), x - 15, y - 10);
            }

            prevPoint = point;
        }
    }

    /**
     * 绘制当前指示器
     * 在完整模式下，显示当前演唱位置的竖线
     */
    drawCurrentIndicator() {
        if (!this.ctx || this.pitchHistory.length === 0) return;

        const lastPoint = this.pitchHistory[this.pitchHistory.length - 1];
        const y = this.freqToY(lastPoint.freq);

        // 根据模式确定 X 坐标
        let indicatorX;
        if (this.isFullMode()) {
            // 完整模式：根据当前时间计算位置
            indicatorX = this.timeToX(lastPoint.time);
        } else {
            // 滚动模式：固定在右侧
            indicatorX = this.width - 100;
        }

        // 绘制当前位置线
        this.ctx.strokeStyle = 'rgba(79, 172, 254, 0.8)';
        this.ctx.lineWidth = 2;
        this.ctx.setLineDash([5, 5]);
        this.ctx.beginPath();
        this.ctx.moveTo(indicatorX, 0);
        this.ctx.lineTo(indicatorX, this.height);
        this.ctx.stroke();
        this.ctx.setLineDash([]);

        // 绘制当前音高指示器
        this.ctx.fillStyle = this.colors[lastPoint.rating] || this.colors.user;
        this.ctx.beginPath();
        this.ctx.arc(indicatorX, y, 8, 0, Math.PI * 2);
        this.ctx.fill();

        // 绘制音符名称
        this.ctx.fillStyle = '#fff';
        this.ctx.font = 'bold 14px Arial';
        const textX = indicatorX + 10;
        this.ctx.fillText(lastPoint.note, textX, y + 5);

        // 在完整模式下，绘制进度百分比
        if (this.isFullMode()) {
            const progress = Math.min(100, Math.round((lastPoint.time / this.trackDuration) * 100));
            this.ctx.fillStyle = 'rgba(255, 255, 255, 0.7)';
            this.ctx.font = '12px Arial';
            this.ctx.fillText(progress + '%', indicatorX + 10, 20);
        }
    }

    /**
     * 绘制评分显示
     */
    drawScoreDisplay() {
        if (!this.ctx) return;

        // 计算总分
        const totalScore = this.calculateScore();

        // 绘制分数
        this.ctx.fillStyle = '#fff';
        this.ctx.font = 'bold 36px Arial';
        this.ctx.textAlign = 'right';
        this.ctx.fillText(totalScore + '分', this.width - 20, 40);

        // 绘制连击
        if (this.combo > 0) {
            this.ctx.fillStyle = this.colors.perfect;
            this.ctx.font = 'bold 24px Arial';
            this.ctx.fillText(this.combo + ' COMBO', this.width - 20, 70);
        }

        // 绘制评级统计
        this.ctx.font = '14px Arial';
        this.ctx.textAlign = 'left';

        const ratings = [
            { name: 'Perfect', key: 'perfect', color: this.colors.perfect },
            { name: 'Great', key: 'great', color: this.colors.great },
            { name: 'Good', key: 'good', color: this.colors.good },
            { name: 'OK', key: 'ok', color: this.colors.ok },
            { name: 'Miss', key: 'miss', color: this.colors.miss }
        ];

        let yOffset = 30;
        for (const rating of ratings) {
            this.ctx.fillStyle = rating.color;
            this.ctx.fillText(rating.name + ': ' + this.stats[rating.key], 20, yOffset);
            yOffset += 20;
        }

        // 绘制最大连击
        this.ctx.fillStyle = '#fff';
        this.ctx.fillText('最大连击: ' + this.maxCombo, 20, yOffset + 10);

        this.ctx.textAlign = 'left';
    }

    /**
     * 绘制标准音轨线 - 波形滚动模式
     * 从右向左滚动，显示当前演唱位置附近的音轨
     */
    drawStandardLineWaveform() {
        if (!this.ctx || this.standardLine.length === 0 || this.pitchHistory.length === 0) return;

        // 获取当前演唱时间（最后一个数据点的时间）
        const currentTime = this.pitchHistory[this.pitchHistory.length - 1].time;

        // 设置显示窗口：显示当前时间前后各 5 秒的音轨
        const windowSize = 10; // 10 秒窗口
        const startTime = Math.max(0, currentTime - windowSize);
        const endTime = currentTime + 2; // 稍微显示一点未来的音轨

        // 计算时间到 X 坐标的映射（从右向左滚动）
        // 当前时间固定在画布右侧 100px 处
        const rightMargin = 100;
        const pixelsPerSecond = (this.width - rightMargin - 40) / windowSize;

        const timeToXWaveform = (time) => {
            return this.width - rightMargin - (currentTime - time) * pixelsPerSecond;
        };

        // 批量绘制：先收集所有可见音符，然后一次性绘制
        const visibleNotes = [];
        for (let i = 0; i < this.standardLine.length; i++) {
            const note = this.standardLine[i];
            const noteStart = note.time;
            const noteEnd = note.time + (note.duration || 0.5);

            // 跳过不在显示窗口内的音符
            if (noteEnd < startTime || noteStart > endTime) continue;

            const x = timeToXWaveform(noteStart);
            const y = this.freqToY(note.freq);
            const width = Math.max(4, timeToXWaveform(noteEnd) - x);

            // 根据频率选择颜色
            let noteColor;
            if (note.freq < 200) {
                noteColor = 'rgba(102, 126, 234, 0.6)'; // 低音 - 紫色
            } else if (note.freq < 500) {
                noteColor = 'rgba(79, 172, 254, 0.6)'; // 中音 - 蓝色
            } else {
                noteColor = 'rgba(0, 242, 254, 0.6)'; // 高音 - 青色
            }

            visibleNotes.push({ x, y, width, color: noteColor });
        }

        // 一次性绘制所有音符块（减少状态切换）
        for (const note of visibleNotes) {
            this.ctx.fillStyle = note.color;
            this.ctx.fillRect(note.x, note.y - 6, note.width, 12);
        }
    }

    /**
     * 绘制圆角矩形辅助函数
     */
    roundRect(x, y, width, height, radius) {
        this.ctx.beginPath();
        this.ctx.moveTo(x + radius, y);
        this.ctx.lineTo(x + width - radius, y);
        this.ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
        this.ctx.lineTo(x + width, y + height - radius);
        this.ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
        this.ctx.lineTo(x + radius, y + height);
        this.ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
        this.ctx.lineTo(x, y + radius);
        this.ctx.quadraticCurveTo(x, y, x + radius, y);
        this.ctx.closePath();
    }

    /**
     * 绘制用户音高线 - 波形滚动模式
     * 从右向左滚动，像示波器一样显示波形
     */
    drawUserPitchLineWaveform() {
        if (!this.ctx || this.pitchHistory.length === 0) return;

        // 获取当前演唱时间
        const currentTime = this.pitchHistory[this.pitchHistory.length - 1].time;

        // 设置显示窗口
        const windowSize = 10; // 10 秒窗口
        const startTime = Math.max(0, currentTime - windowSize);

        // 计算时间到 X 坐标的映射
        const rightMargin = 100;
        const pixelsPerSecond = (this.width - rightMargin - 40) / windowSize;

        const timeToXWaveform = (time) => {
            return this.width - rightMargin - (currentTime - time) * pixelsPerSecond;
        };

        // 获取所有在显示窗口内的点（不采样，使用全部数据）
        const visiblePoints = [];
        for (let i = 0; i < this.pitchHistory.length; i++) {
            const point = this.pitchHistory[i];
            if (point.time >= startTime) {
                visiblePoints.push({
                    ...point,
                    x: timeToXWaveform(point.time),
                    y: this.freqToY(point.freq)
                });
            }
        }

        if (visiblePoints.length < 2) return;

        // 绘制彩色曲线 - 根据评级分段绘制不同颜色
        this.ctx.lineWidth = 5;
        this.ctx.lineCap = 'round';
        this.ctx.lineJoin = 'round';

        // 按评级分组绘制彩色线段
        for (let i = 0; i < visiblePoints.length - 1; i++) {
            const point = visiblePoints[i];
            const nextPoint = visiblePoints[i + 1];

            // 根据当前点评级选择颜色
            let strokeColor;
            switch (point.rating) {
                case 'perfect':
                    strokeColor = 'rgba(255, 215, 0, 0.9)'; // 金色
                    break;
                case 'great':
                    strokeColor = 'rgba(0, 255, 0, 0.9)'; // 绿色
                    break;
                case 'good':
                    strokeColor = 'rgba(0, 191, 255, 0.9)'; // 蓝色
                    break;
                case 'ok':
                    strokeColor = 'rgba(255, 165, 0, 0.9)'; // 橙色
                    break;
                case 'miss':
                    strokeColor = 'rgba(255, 68, 68, 0.9)'; // 红色
                    break;
                default:
                    strokeColor = 'rgba(79, 172, 254, 0.7)'; // 默认蓝色
            }

            this.ctx.strokeStyle = strokeColor;
            this.ctx.beginPath();
            this.ctx.moveTo(point.x, point.y);
            this.ctx.lineTo(nextPoint.x, nextPoint.y);
            this.ctx.stroke();
        }

        // 绘制当前点（最右侧）的发光效果
        const currentPoint = visiblePoints[visiblePoints.length - 1];
        const currentColor = this.colors[currentPoint.rating] || this.colors.user;

        // 外发光
        this.ctx.shadowColor = currentColor;
        this.ctx.shadowBlur = 20;
        this.ctx.fillStyle = currentColor;
        this.ctx.beginPath();
        this.ctx.arc(currentPoint.x, currentPoint.y, 8, 0, Math.PI * 2);
        this.ctx.fill();
        this.ctx.shadowBlur = 0;

        // 中心白点
        this.ctx.fillStyle = '#fff';
        this.ctx.beginPath();
        this.ctx.arc(currentPoint.x, currentPoint.y, 4, 0, Math.PI * 2);
        this.ctx.fill();
    }

    /**
     * 绘制当前指示器 - 固定在右侧
     */
    drawCurrentIndicatorFixed() {
        if (!this.ctx || this.pitchHistory.length === 0) return;

        const lastPoint = this.pitchHistory[this.pitchHistory.length - 1];
        const y = this.freqToY(lastPoint.freq);
        const indicatorX = this.width - 100; // 固定在右侧

        // 绘制当前位置竖线（贯穿整个画布）
        this.ctx.strokeStyle = 'rgba(79, 172, 254, 0.6)';
        this.ctx.lineWidth = 2;
        this.ctx.setLineDash([8, 4]);
        this.ctx.beginPath();
        this.ctx.moveTo(indicatorX, 0);
        this.ctx.lineTo(indicatorX, this.height);
        this.ctx.stroke();
        this.ctx.setLineDash([]);

        // 绘制当前音高指示器（圆形）
        this.ctx.fillStyle = this.colors[lastPoint.rating] || this.colors.user;
        this.ctx.beginPath();
        this.ctx.arc(indicatorX, y, 10, 0, Math.PI * 2);
        this.ctx.fill();

        // 添加发光效果
        this.ctx.shadowColor = this.colors[lastPoint.rating] || this.colors.user;
        this.ctx.shadowBlur = 15;
        this.ctx.stroke();
        this.ctx.shadowBlur = 0;

        // 绘制音符名称
        this.ctx.fillStyle = '#fff';
        this.ctx.font = 'bold 16px Arial';
        this.ctx.fillText(lastPoint.note, indicatorX + 15, y + 5);

        // 绘制频率值
        this.ctx.fillStyle = 'rgba(255, 255, 255, 0.7)';
        this.ctx.font = '12px Arial';
        this.ctx.fillText(Math.round(lastPoint.freq) + 'Hz', indicatorX + 15, y + 20);
    }

    /**
     * 计算总分 - 使用实时平均法
     */
    calculateScore() {
        if (this.stats.total === 0) return 0;

        const weights = {
            perfect: 100,
            great: 80,
            good: 60,
            ok: 40,
            miss: 0
        };

        // 实时平均法：计算加权平均分
        let totalPoints = 0;
        for (const key in weights) {
            totalPoints += this.stats[key] * weights[key];
        }

        // 基础平均分
        const averageScore = totalPoints / this.stats.total;

        // 连击加成（小幅奖励，不超过10分）
        const comboBonus = Math.min(10, this.maxCombo / 10);

        // 计算最终分数（平均分 + 小幅连击奖励）
        const finalScore = Math.min(100, Math.round(averageScore + comboBonus));

        return finalScore;
    }

    /**
     * 频率转 Y 坐标
     */
    freqToY(freq) {
        // 使用对数刻度
        const logMin = Math.log10(this.minFreq);
        const logMax = Math.log10(this.maxFreq);
        const logFreq = Math.log10(Math.max(this.minFreq, Math.min(this.maxFreq, freq)));

        const ratio = (logFreq - logMin) / (logMax - logMin);
        return this.height * (1 - ratio);
    }

    /**
     * 时间转 X 坐标
     * 支持两种模式：
     * 1. 滚动模式 - 瀑布流效果，跟随当前演唱位置
     * 2. 完整模式 - 将整首歌曲缩放到画布宽度
     */
    timeToX(time) {
        // 如果有音轨数据且时长较长，使用完整显示模式
        if (this.isFullMode()) {
            // 完整模式：将整首歌曲缩放到画布宽度
            // 留出左右边距
            const padding = 40;
            const availableWidth = this.width - padding * 2;
            return padding + (time / this.trackDuration) * availableWidth;
        } else {
            // 滚动模式：当前时间点在画布右侧 100px 处
            return this.width - 100 - (this.currentOffset - time * 100);
        }
    }

    /**
     * 检查是否使用完整显示模式
     */
    isFullMode() {
        return this.trackDuration && this.trackDuration > 10;
    }

    /**
     * 获取统计信息
     */
    getStats() {
        return {
            ...this.stats,
            combo: this.combo,
            maxCombo: this.maxCombo,
            score: this.calculateScore()
        };
    }

    /**
     * 销毁可视化器
     */
    destroy() {
        this.stop();
        console.log('>>> [ScoreVisualizer] 可视化器已销毁');
    }
}

// 导出到全局
window.ScoreVisualizer = ScoreVisualizer;

console.log('>>> [ScoreVisualizer] 模块加载完成');
