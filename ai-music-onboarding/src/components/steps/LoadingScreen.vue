<template>
  <div class="loading-container">
    <!-- 加载文字 -->
    <div class="loading-text">
      <p>声音更有故事感和画面感</p>
      <span class="dot"></span>
    </div>

    <!-- 进度条 -->
    <div class="progress-container">
      <div class="progress-bar">
        <div class="progress-fill" :style="{ width: progress + '%' }"></div>
        <div class="progress-glow" :style="{ left: progress + '%' }"></div>
      </div>
      <div class="progress-text">{{ Math.round(progress) }}%</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'

const emit = defineEmits<{
  'complete': []
}>()

const progress = ref(0)
let animationId: number

onMounted(() => {
  const duration = 3000 // 3秒加载时间
  const startTime = Date.now()

  const animate = () => {
    const elapsed = Date.now() - startTime
    const newProgress = Math.min((elapsed / duration) * 100, 100)
    
    // 使用缓动函数让进度更自然
    progress.value = easeOutCubic(newProgress / 100) * 100

    if (progress.value < 100) {
      animationId = requestAnimationFrame(animate)
    } else {
      setTimeout(() => {
        emit('complete')
      }, 500)
    }
  }

  animationId = requestAnimationFrame(animate)
})

onUnmounted(() => {
  if (animationId) {
    cancelAnimationFrame(animationId)
  }
})

// 缓动函数
const easeOutCubic = (x: number): number => {
  return 1 - Math.pow(1 - x, 3)
}
</script>

<style scoped>
.loading-container {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px;
}

.loading-text {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 40px;
}

.loading-text p {
  color: #fff;
  font-size: 18px;
  font-weight: 500;
  margin: 0;
}

.dot {
  width: 8px;
  height: 8px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 50%;
  animation: pulse 1.5s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    transform: scale(1);
    opacity: 1;
  }
  50% {
    transform: scale(1.3);
    opacity: 0.7;
  }
}

.progress-container {
  width: 100%;
  max-width: 300px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
}

.progress-bar {
  width: 100%;
  height: 4px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  position: relative;
  overflow: visible;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #06b6d4 0%, #3b82f6 100%);
  border-radius: 2px;
  transition: width 0.1s linear;
  box-shadow: 0 0 10px rgba(6, 182, 212, 0.5);
}

.progress-glow {
  position: absolute;
  top: 50%;
  transform: translate(-50%, -50%);
  width: 12px;
  height: 12px;
  background: #fff;
  border-radius: 50%;
  box-shadow: 
    0 0 20px rgba(6, 182, 212, 0.8),
    0 0 40px rgba(6, 182, 212, 0.4);
  transition: left 0.1s linear;
}

.progress-text {
  color: #fff;
  font-size: 24px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}
</style>
