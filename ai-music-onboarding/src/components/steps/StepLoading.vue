<template>
  <div class="step-loading">
    <div class="loading-content">
      <!-- 3D 气泡背景 -->
      <div class="bubble-container">
        <div 
          v-for="bubble in bubbles" 
          :key="bubble.id"
          class="bubble"
          :style="getBubbleStyle(bubble)"
        >
          <span class="bubble-text">{{ bubble.text }}</span>
        </div>
      </div>
      
      <!-- 进度列表 -->
      <div class="progress-list">
        <div 
          v-for="(item, index) in progressItems" 
          :key="index"
          class="progress-item"
          :class="{ active: item.progress > 0 }"
        >
          <div class="progress-content">
            <div class="progress-icon">
              <svg v-if="item.progress >= 100" width="24" height="24" viewBox="0 0 24 24" fill="none">
                <circle cx="12" cy="12" r="10" stroke="#4ecdc4" stroke-width="2" fill="none"/>
                <path d="M8 12L11 15L16 9" stroke="#4ecdc4" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
              <div v-else class="loading-spinner" :style="getSpinnerStyle(item.progress)">
                <div class="spinner-track"></div>
                <div class="spinner-fill"></div>
              </div>
            </div>
            <div class="progress-info">
              <span class="progress-name">{{ item.name }}</span>
              <span class="progress-value">{{ item.progress }}%</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed } from 'vue'

interface ProgressItem {
  name: string
  progress: number
  target: number
}

interface Bubble {
  id: number
  x: number
  y: number
  z: number
  size: number
  speed: number
  delay: number
  text: string
  opacity: number
}

const progressItems = ref<ProgressItem[]>([
  { name: '千亿参数语言模型歌词推理组件', progress: 0, target: 72 },
  { name: 'MusicLM 音频语言模型', progress: 0, target: 91 },
  { name: 'JukeBox Transformer 神经网络', progress: 0, target: 80 },
  { name: 'Stable Audio2.0 潜空间生成框架', progress: 0, target: 60 },
  { name: 'Lyria RealTime 实时光谱扩散引擎', progress: 0, target: 48 },
  { name: 'MuseGAN 多轨对抗生成网络', progress: 0, target: 42 },
])

const bubbles = ref<Bubble[]>([])
const bubbleTexts = ['JEN-1', 'MuseNet', 'Udio', 'JukeBox', 'MusicLM', 'Stable Audio', 'Lyria', 'MuseGAN', 'Riffusion', 'NSynth', 'EnCodec', 'AudioLM', 'SoundStream', 'DiffSound', 'MusicGen']
let animationFrameId: number
let lastTime = 0

// 创建气泡
const createBubbles = () => {
  const newBubbles: Bubble[] = []
  for (let i = 0; i < 80; i++) {
    newBubbles.push({
      id: i,
      x: Math.random() * 100,
      y: Math.random() * 100 + 100, // 从底部开始
      z: Math.random() * 100, // 深度
      size: Math.random() * 4 + 2,
      speed: Math.random() * 0.3 + 0.2,
      delay: Math.random() * 5,
      text: bubbleTexts[Math.floor(Math.random() * bubbleTexts.length)],
      opacity: Math.random() * 0.5 + 0.2,
    })
  }
  bubbles.value = newBubbles
}

// 获取气泡样式（3D 效果）
const getBubbleStyle = (bubble: Bubble) => {
  const currentY = (bubble.y - (Date.now() / 1000 * bubble.speed * 10)) % 200
  const actualY = currentY < 0 ? currentY + 200 : currentY
  
  // 3D 透视效果
  const scale = 0.5 + (bubble.z / 200)
  const blur = (100 - bubble.z) / 100 * 2
  
  return {
    left: `${bubble.x}%`,
    bottom: `${actualY - 50}%`,
    width: `${bubble.size * scale}px`,
    height: `${bubble.size * scale}px`,
    opacity: bubble.opacity * scale,
    transform: `translateZ(${bubble.z}px) scale(${scale})`,
    filter: `blur(${blur}px)`,
  }
}

// 获取进度环样式
const getSpinnerStyle = (progress: number) => {
  const dashArray = 2 * Math.PI * 8 // r=8
  const dashOffset = dashArray - (progress / 100) * dashArray
  return {
    '--dash-offset': `${dashOffset}px`,
  }
}

// 模拟进度更新
const updateProgress = () => {
  const now = Date.now()
  const deltaTime = now - lastTime
  
  if (deltaTime > 100) { // 每 100ms 更新一次
    lastTime = now
    
    progressItems.value.forEach((item, index) => {
      if (item.progress < item.target) {
        // 随机增量，模拟真实加载
        const increment = Math.random() * 2 + 0.5
        item.progress = Math.min(item.progress + increment, item.target)
        
        // 最后一个项目完成后，准备跳转
        if (index === progressItems.value.length - 1 && item.progress >= item.target) {
          setTimeout(() => {
            emit('finish')
          }, 1000)
        }
      }
    })
  }
  
  animationFrameId = requestAnimationFrame(updateProgress)
}

const emit = defineEmits<{
  (e: 'finish'): void
}>()

onMounted(() => {
  createBubbles()
  lastTime = Date.now()
  updateProgress()
})

onUnmounted(() => {
  if (animationFrameId) {
    cancelAnimationFrame(animationFrameId)
  }
})
</script>

<style scoped lang="scss">
.step-loading {
  position: relative;
  width: 100%;
  height: 100%;
  overflow: hidden;
  background: linear-gradient(180deg, #0f172a 0%, #1e293b 50%, #0c4a6e 100%);
}

.loading-content {
  position: relative;
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  padding: 60px 40px;
}

// 3D 气泡容器
.bubble-container {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  perspective: 1000px;
  transform-style: preserve-3d;
  overflow: hidden;
}

.bubble {
  position: absolute;
  border-radius: 50%;
  background: radial-gradient(
    circle at 30% 30%,
    rgba(78, 205, 196, 0.8),
    rgba(78, 205, 196, 0.2) 50%,
    rgba(78, 205, 196, 0.1) 100%
  );
  box-shadow: 
    0 0 10px rgba(78, 205, 196, 0.3),
    inset 0 0 10px rgba(255, 255, 255, 0.2);
  display: flex;
  align-items: center;
  justify-content: center;
  animation: float-up linear infinite;
  will-change: transform, opacity;
  
  .bubble-text {
    font-size: 10px;
    color: rgba(255, 255, 255, 0.6);
    white-space: nowrap;
    pointer-events: none;
    text-shadow: 0 0 5px rgba(78, 205, 196, 0.5);
  }
}

@keyframes float-up {
  0% {
    transform: translateY(0) translateZ(0);
    opacity: 0;
  }
  10% {
    opacity: 0.8;
  }
  90% {
    opacity: 0.8;
  }
  100% {
    transform: translateY(-800px) translateZ(100px);
    opacity: 0;
  }
}

// 进度列表
.progress-list {
  position: relative;
  z-index: 10;
  display: flex;
  flex-direction: column;
  gap: 20px;
  max-width: 600px;
  width: 100%;
  margin: 0 auto;
}

.progress-item {
  opacity: 0.3;
  transition: all 0.5s ease;
  
  &.active {
    opacity: 1;
  }
}

.progress-content {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 12px 16px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s ease;
  
  &:hover {
    background: rgba(255, 255, 255, 0.08);
    transform: translateX(5px);
  }
}

.progress-icon {
  flex-shrink: 0;
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.loading-spinner {
  position: relative;
  width: 24px;
  height: 24px;
  
  .spinner-track,
  .spinner-fill {
    position: absolute;
    width: 100%;
    height: 100%;
    border-radius: 50%;
    border: 2px solid transparent;
  }
  
  .spinner-track {
    border-color: rgba(78, 205, 196, 0.2);
  }
  
  .spinner-fill {
    border-color: #4ecdc4;
    border-top-color: transparent;
    animation: spin 1s linear infinite;
    transform: rotate(-90deg);
    transform-origin: center;
  }
}

@keyframes spin {
  to {
    transform: rotate(270deg);
  }
}

.progress-info {
  flex: 1;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.progress-name {
  font-size: 14px;
  color: rgba(255, 255, 255, 0.9);
  font-weight: 400;
}

.progress-value {
  font-size: 14px;
  color: #4ecdc4;
  font-weight: 600;
  font-family: 'Courier New', monospace;
}
</style>
