<template>
  <div class="step-container">
    <!-- 海洋背景图 -->
    <div class="ocean-card">
      <div class="ocean-image">
        <div class="ocean-waves"></div>
        <div class="oh-text">OH</div>
      </div>
      <button class="sound-btn" @click="toggleSound">
        <span v-if="isPlaying">🔊</span>
        <span v-else>🔇</span>
      </button>
    </div>

    <!-- 功能介绍 -->
    <div class="feature-intro">
      <p class="label">是否开启</p>
      <h2>一键翻唱</h2>
      <p class="description">让你的声音，唱任何AI歌曲</p>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="secondary-btn" @click="selectNo">
        我不需要
      </button>
      <button class="primary-btn" @click="selectYes">
        开启
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

const props = defineProps<{
  useCoverSong: boolean | null
}>()

const emit = defineEmits<{
  'update:useCoverSong': [value: boolean]
  'next': []
  'back': []
}>()

const isPlaying = ref(false)

const toggleSound = () => {
  isPlaying.value = !isPlaying.value
}

const selectYes = () => {
  emit('update:useCoverSong', true)
  emit('next')
}

const selectNo = () => {
  emit('update:useCoverSong', false)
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

.ocean-card {
  width: 100%;
  max-width: 320px;
  aspect-ratio: 1;
  border-radius: 20px;
  overflow: hidden;
  position: relative;
  margin-bottom: 24px;
  box-shadow: 0 10px 40px rgba(0, 100, 200, 0.3);
}

.ocean-image {
  width: 100%;
  height: 100%;
  background: linear-gradient(180deg, #87CEEB 0%, #4682B4 30%, #1E3A5F 100%);
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
}

.ocean-waves {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 60%;
  background: 
    radial-gradient(ellipse 80% 50% at 50% 100%, rgba(255,255,255,0.1) 0%, transparent 50%),
    radial-gradient(ellipse 60% 40% at 30% 90%, rgba(255,255,255,0.15) 0%, transparent 40%),
    radial-gradient(ellipse 70% 45% at 70% 85%, rgba(255,255,255,0.12) 0%, transparent 45%);
  animation: wave 3s ease-in-out infinite;
}

@keyframes wave {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

.oh-text {
  font-size: 80px;
  font-weight: 900;
  color: #fff;
  text-shadow: 0 4px 20px rgba(0,0,0,0.3);
  z-index: 1;
  font-style: italic;
  letter-spacing: -5px;
}

.sound-btn {
  position: absolute;
  top: 12px;
  right: 12px;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: none;
  background: rgba(255,255,255,0.2);
  backdrop-filter: blur(10px);
  color: #fff;
  font-size: 16px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.sound-btn:hover {
  background: rgba(255,255,255,0.3);
}

.feature-intro {
  text-align: center;
  margin-bottom: 32px;
}

.label {
  color: rgba(255, 255, 255, 0.6);
  font-size: 14px;
  margin-bottom: 8px;
}

.feature-intro h2 {
  color: #fff;
  font-size: 28px;
  font-weight: 600;
  margin-bottom: 8px;
}

.description {
  color: rgba(255, 255, 255, 0.5);
  font-size: 14px;
}

.action-buttons {
  width: 100%;
  display: flex;
  gap: 12px;
  margin-top: auto;
  padding-bottom: 10px;
}

.secondary-btn, .primary-btn {
  flex: 1;
  height: 48px;
  border-radius: 24px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.secondary-btn {
  border: 1px solid rgba(255, 255, 255, 0.3);
  background: transparent;
  color: rgba(255, 255, 255, 0.7);
}

.secondary-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
}

.primary-btn {
  border: none;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}
</style>
