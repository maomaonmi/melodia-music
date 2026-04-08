<template>
  <div class="step-container">
    <!-- AI 提示 -->
    <div class="ai-hint">
      <p>接下来，听听EchoAI的玩家制作的音乐吧</p>
    </div>

    <!-- 音乐播放器卡片 - 音乐频谱 -->
    <div class="player-card">
      <!-- 背景光斑 -->
      <div class="background-blobs">
        <div class="blob blob-1"></div>
        <div class="blob blob-2"></div>
        <div class="blob blob-3"></div>
      </div>
      
      <!-- 左侧歌词 -->
      <div class="lyrics-overlay">
        <p class="current">如果时间能停一秒</p>
        <p class="next">我想听你再说一遍</p>
        <p class="next-dim">哪怕月光也会醉</p>
      </div>
      
      <!-- 扇形频谱 -->
      <div class="fan-visualizer">
        <!-- 扇形区域 1 -->
        <div class="fan-sector sector-1" :style="getFanStyle(0)">
          <div 
            v-for="n in 25" 
            :key="n"
            class="freq-bar"
            :style="getBarStyle(0, n)"
          ></div>
        </div>
        <!-- 扇形区域 2 -->
        <div class="fan-sector sector-2" :style="getFanStyle(1)">
          <div 
            v-for="n in 25" 
            :key="n"
            class="freq-bar"
            :style="getBarStyle(1, n)"
          ></div>
        </div>
        <!-- 扇形区域 3 -->
        <div class="fan-sector sector-3" :style="getFanStyle(2)">
          <div 
            v-for="n in 25" 
            :key="n"
            class="freq-bar"
            :style="getBarStyle(2, n)"
          ></div>
        </div>
        <!-- 扇形区域 4 -->
        <div class="fan-sector sector-4" :style="getFanStyle(3)">
          <div 
            v-for="n in 25" 
            :key="n"
            class="freq-bar"
            :style="getBarStyle(3, n)"
          ></div>
        </div>
      </div>
      
      <!-- 底部基础频谱环 -->
      <div class="base-ring">
        <div 
          v-for="n in 60" 
          :key="n"
          class="ring-bar"
          :style="getRingStyle(n)"
        ></div>
      </div>
      
      <!-- 音波按钮 -->
      <button class="sound-btn" @click="toggleSound">
        <div class="sound-icon" :class="{ playing: isPlaying }">
          <span></span>
          <span></span>
          <span></span>
        </div>
      </button>
    </div>

    <!-- 功能介绍 -->
    <div class="feature-intro">
      <p class="label">他开启了</p>
      <h2>Stable Audio 2.0扩散引擎</h2>
      <p class="description">让音乐情感更加丰富</p>
      <p class="question">你是否要开启？</p>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="primary-btn" @click="selectYes">
        是
      </button>
      <button class="text-btn" @click="selectNo">
        否
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'

const props = defineProps<{
  useStableAudio: boolean | null
}>()

const emit = defineEmits<{
  'update:useStableAudio': [value: boolean]
  'next': []
  'back': []
}>()

const isPlaying = ref(true)
// 4 个扇形区域的频谱数据
const fanData = ref<number[][]>([
  Array(25).fill(0),
  Array(25).fill(0),
  Array(25).fill(0),
  Array(25).fill(0)
])
// 底部环的频谱数据
const ringData = ref<number[]>(Array(60).fill(0))
// 扇形的整体缩放
const fanScale = ref<number[]>([1, 1, 1, 1])

let intervalId: number

onMounted(() => {
  // 动画更新
  intervalId = window.setInterval(() => {
    if (isPlaying.value) {
      const time = Date.now() / 1000
      
      // 更新 4 个扇形区域
      fanData.value = fanData.value.map((sector, sectorIndex) => {
        const baseFreq = Math.sin(time * 2 + sectorIndex * 0.5) * 0.3 + 0.7
        return sector.map((_, barIndex) => {
          // 每个条的频率不同，形成梯度
          const freq = Math.sin(time * 3 + barIndex * 0.2) * 0.4 + 0.6
          return Math.max(0.2, baseFreq * freq)
        })
      })
      
      // 更新扇形整体缩放（节奏感）
      fanScale.value = fanScale.value.map((_, index) => {
        const beat = Math.sin(time * 4 + index) * 0.2 + 0.9
        return Math.max(0.7, beat)
      })
      
      // 更新底部环
      ringData.value = ringData.value.map((_, index) => {
        const wave = Math.sin(time * 5 + index * 0.3) * 0.3 + 0.7
        return Math.max(0.3, wave)
      })
    }
  }, 60)
})

onUnmounted(() => {
  if (intervalId) {
    clearInterval(intervalId)
  }
})

// 扇形整体样式
const getFanStyle = (sectorIndex: number) => {
  const scale = fanScale.value[sectorIndex]
  return {
    transform: `scale(${scale})`,
    opacity: 0.6 + scale * 0.4
  }
}

// 扇形内每个条的样式
const getBarStyle = (sectorIndex: number, barIndex: number) => {
  const value = fanData.value[sectorIndex][barIndex]
  
  // 4 个扇形集中到右上区域（0-90 度范围内）
  const sectorBaseAngles = [10, 30, 50, 70]
  const baseAngle = sectorBaseAngles[sectorIndex]
  
  // 每个扇形内 25 个条，分布在 15 度范围内（更密集）
  const angleOffset = (barIndex - 12) * 0.6
  const angle = baseAngle + angleOffset
  
  const height = 40 + value * 100
  const hue = 320 + value * 40
  
  return {
    transform: `rotate(${angle}deg)`,
    height: `${height}px`,
    opacity: 0.5 + value * 0.5,
    background: `linear-gradient(to top, 
      hsl(${hue}, 90%, ${50 + value * 15}%), 
      hsl(${hue}, 90%, ${65 + value * 10}%) 70%,
      transparent 100%)`,
    boxShadow: `0 0 ${8 + value * 8}px hsl(${hue}, 90%, ${55 + value * 10}%)`
  }
}

// 底部环的样式
const getRingStyle = (index: number) => {
  const angle = ((index - 1) / 60) * 360
  const value = ringData.value[index - 1]
  
  const height = 15 + value * 25
  const hue = 320 + ((index / 60) * 40)
  
  return {
    transform: `rotate(${angle}deg)`,
    height: `${height}px`,
    opacity: 0.4 + value * 0.4,
    background: `linear-gradient(to top, 
      hsl(${hue}, 85%, 55%), 
      transparent 100%)`,
    boxShadow: `0 0 4px hsl(${hue}, 85%, 55%)`
  }
}

const toggleSound = () => {
  isPlaying.value = !isPlaying.value
}

const selectYes = () => {
  emit('update:useStableAudio', true)
  emit('next')
}

const selectNo = () => {
  emit('update:useStableAudio', false)
  emit('next')
}
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 400px;
  height: 100%;
  max-height: 70vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  overflow: hidden;
}

.ai-hint {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.15);
  border-radius: 20px;
  padding: 12px 20px;
  margin-bottom: 20px;
  flex-shrink: 0;
}

.ai-hint p {
  color: #fff;
  font-size: 14px;
  margin: 0;
}

.player-card {
  width: 100%;
  max-width: 340px;
  aspect-ratio: 1;
  background: radial-gradient(circle at center, #1a1a2e 0%, #0f0f1a 50%, #000000 100%);
  border-radius: 24px;
  position: relative;
  overflow: hidden;
  margin-bottom: 24px;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  padding-top: 40px;
  box-shadow: 
    0 20px 60px rgba(0, 0, 0, 0.6),
    inset 0 1px 1px rgba(255, 255, 255, 0.1),
    0 0 100px rgba(236, 72, 153, 0.1);
}

/* 背景光斑 */
.background-blobs {
  position: absolute;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(40px);
  opacity: 0.3;
  animation: float 8s ease-in-out infinite;
}

.blob-1 {
  width: 120px;
  height: 120px;
  background: radial-gradient(circle, rgba(236, 72, 153, 0.4) 0%, transparent 70%);
  top: 10%;
  left: 20%;
  animation-delay: 0s;
}

.blob-2 {
  width: 80px;
  height: 80px;
  background: radial-gradient(circle, rgba(59, 130, 246, 0.3) 0%, transparent 70%);
  top: 60%;
  right: 10%;
  animation-delay: 2s;
}

.blob-3 {
  width: 100px;
  height: 100px;
  background: radial-gradient(circle, rgba(139, 92, 246, 0.3) 0%, transparent 70%);
  bottom: 20%;
  left: 30%;
  animation-delay: 4s;
}

.blob-4 {
  width: 60px;
  height: 60px;
  background: radial-gradient(circle, rgba(6, 182, 212, 0.3) 0%, transparent 70%);
  top: 30%;
  right: 40%;
  animation-delay: 6s;
}

@keyframes float {
  0%, 100% {
    transform: translate(0, 0) scale(1);
  }
  33% {
    transform: translate(20px, -30px) scale(1.1);
  }
  66% {
    transform: translate(-20px, 20px) scale(0.9);
  }
}

/* 扇形频谱 */
.fan-visualizer {
  position: absolute;
  width: 320px;
  height: 320px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.fan-sector {
  position: absolute;
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: transform 0.06s ease-out;
}

.freq-bar {
  position: absolute;
  width: 2px;
  border-radius: 1px;
  transform-origin: center 160px;
  bottom: 50%;
  left: 50%;
  margin-left: -1px;
  filter: blur(0.5px);
}

/* 底部基础频谱环 */
.base-ring {
  position: absolute;
  width: 240px;
  height: 240px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.ring-bar {
  position: absolute;
  width: 2px;
  border-radius: 1px;
  transform-origin: center 120px;
  bottom: 50%;
  left: 50%;
  margin-left: -1px;
  transition: all 0.06s ease-out;
  filter: blur(0.3px);
}

/* 左侧歌词叠加 */
.lyrics-overlay {
  position: absolute;
  left: 20px;
  top: 40%;
  transform: translateY(-50%);
  z-index: 30;
  text-align: left;
  pointer-events: none;
}

.lyrics-overlay .current {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
  margin: 0 0 10px 0;
  background: linear-gradient(90deg, #ec4899, #f472b6, #ec4899);
  background-size: 200% auto;
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  animation: shimmer 3s linear infinite;
  text-shadow: 0 0 20px rgba(236, 72, 153, 0.6);
  filter: drop-shadow(0 0 10px rgba(236, 72, 153, 0.8));
  letter-spacing: 1px;
}

@keyframes shimmer {
  0% {
    background-position: -200% center;
  }
  100% {
    background-position: 200% center;
  }
}

.lyrics-overlay .next {
  color: rgba(255, 255, 255, 0.5);
  font-size: 13px;
  margin: 0 0 6px 0;
  letter-spacing: 0.5px;
  text-shadow: 0 0 8px rgba(255, 255, 255, 0.3);
}

.lyrics-overlay .next-dim {
  color: rgba(255, 255, 255, 0.25);
  font-size: 12px;
  margin: 0;
  letter-spacing: 0.5px;
}

/* 音波按钮 */
.sound-btn {
  position: absolute;
  top: 16px;
  right: 16px;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  border: none;
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.sound-btn:hover {
  background: rgba(255, 255, 255, 0.2);
}

.sound-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 2px;
  height: 16px;
}

.sound-icon span {
  width: 3px;
  background: linear-gradient(180deg, #22d3ee, #06b6d4);
  border-radius: 2px;
  transition: all 0.3s ease;
}

.sound-icon span:nth-child(1) {
  height: 8px;
}

.sound-icon span:nth-child(2) {
  height: 14px;
}

.sound-icon span:nth-child(3) {
  height: 10px;
}

.sound-icon.playing span {
  animation: soundWave 0.5s ease-in-out infinite;
}

.sound-icon.playing span:nth-child(1) {
  animation-delay: 0s;
}

.sound-icon.playing span:nth-child(2) {
  animation-delay: 0.1s;
}

.sound-icon.playing span:nth-child(3) {
  animation-delay: 0.2s;
}

@keyframes soundWave {
  0%, 100% {
    transform: scaleY(1);
  }
  50% {
    transform: scaleY(1.5);
  }
}

.feature-intro {
  text-align: center;
  margin-bottom: 24px;
  flex-shrink: 0;
}

.label {
  color: rgba(255, 255, 255, 0.4);
  font-size: 13px;
  margin-bottom: 6px;
}

.feature-intro h2 {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
  margin-bottom: 6px;
}

.description {
  color: rgba(255, 255, 255, 0.4);
  font-size: 13px;
  margin-bottom: 12px;
}

.question {
  color: #fff;
  font-size: 15px;
  font-weight: 500;
}

.action-buttons {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: auto;
  flex-shrink: 0;
  padding-bottom: 10px;
}

/* 新风格：蓝绿渐变按钮 */
.primary-btn {
  width: 100%;
  height: 52px;
  border: none;
  border-radius: 26px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 
    0 4px 20px rgba(6, 182, 212, 0.4),
    0 0 0 1px rgba(255, 255, 255, 0.1) inset;
  position: relative;
  overflow: hidden;
}

.primary-btn::before {
  content: '';
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.2),
    transparent
  );
  transition: left 0.5s ease;
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 
    0 6px 30px rgba(6, 182, 212, 0.5),
    0 0 0 1px rgba(255, 255, 255, 0.15) inset;
}

.primary-btn:hover::before {
  left: 100%;
}

.text-btn {
  width: 100%;
  height: 40px;
  border: none;
  background: transparent;
  color: rgba(255, 255, 255, 0.4);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.text-btn:hover {
  color: rgba(255, 255, 255, 0.7);
}
</style>
