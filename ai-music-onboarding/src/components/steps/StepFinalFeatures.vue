<template>
  <div class="step-container">
    <!-- AI 提示 -->
    <div class="ai-hint">
      <p>我还能把你的AI音乐作品变成你的声音和原创MV</p>
    </div>

    <!-- 示例图片 -->
    <div class="demo-image">
      <div class="image-placeholder">
        <span>🎤</span>
        <p>AI生成示例</p>
      </div>
      <button class="sound-btn" @click="toggleSound">
        <span v-if="isPlaying">🔊</span>
        <span v-else>🔇</span>
      </button>
    </div>

    <!-- 功能卡片 -->
    <div class="feature-cards">
      <div 
        class="feature-card"
        :class="{ active: selectedFeatures.includes('cover') }"
        @click="toggleFeature('cover')"
      >
        <div class="check-icon" v-if="selectedFeatures.includes('cover')">✓</div>
        <h3>AI翻唱</h3>
        <p>用自己的声音</p>
        <p>翻唱这首歌</p>
      </div>
      <div 
        class="feature-card"
        :class="{ active: selectedFeatures.includes('mv') }"
        @click="toggleFeature('mv')"
      >
        <div class="check-icon" v-if="selectedFeatures.includes('mv')">✓</div>
        <h3>魔法MV</h3>
        <p>用自己的形象</p>
        <p>制作MV</p>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="primary-btn" @click="finish">
        立即使用
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'

const props = defineProps<{
  selectedFeatures: string[]
}>()

const emit = defineEmits<{
  'update:selectedFeatures': [value: string[]]
  'finish': []
}>()

const isPlaying = ref(false)

const selectedFeatures = computed({
  get: () => props.selectedFeatures,
  set: (val) => emit('update:selectedFeatures', val)
})

const toggleSound = () => {
  isPlaying.value = !isPlaying.value
}

const toggleFeature = (feature: string) => {
  const index = selectedFeatures.value.indexOf(feature)
  if (index > -1) {
    selectedFeatures.value = selectedFeatures.value.filter(f => f !== feature)
  } else {
    selectedFeatures.value = [...selectedFeatures.value, feature]
  }
}

const finish = () => {
  emit('finish')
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
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 12px 16px;
  margin-bottom: 16px;
  flex-shrink: 0;
}

.ai-hint p {
  color: #fff;
  font-size: 14px;
  margin: 0;
}

.demo-image {
  width: 100%;
  max-width: 320px;
  aspect-ratio: 16/10;
  background: linear-gradient(135deg, #2d3748 0%, #1a202c 100%);
  border-radius: 16px;
  position: relative;
  overflow: hidden;
  margin-bottom: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.image-placeholder {
  text-align: center;
  color: rgba(255, 255, 255, 0.5);
}

.image-placeholder span {
  font-size: 48px;
  display: block;
  margin-bottom: 8px;
}

.image-placeholder p {
  font-size: 12px;
  margin: 0;
}

.sound-btn {
  position: absolute;
  top: 12px;
  right: 12px;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: none;
  background: rgba(255, 255, 255, 0.2);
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
  background: rgba(255, 255, 255, 0.3);
}

.feature-cards {
  display: flex;
  gap: 12px;
  width: 100%;
  margin-bottom: 24px;
  flex-shrink: 0;
}

.feature-card {
  flex: 1;
  background: rgba(255, 255, 255, 0.05);
  border: 2px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 20px 16px;
  text-align: center;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
}

.feature-card:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.2);
}

.feature-card.active {
  background: rgba(6, 182, 212, 0.15);
  border-color: rgba(6, 182, 212, 0.5);
}

.check-icon {
  position: absolute;
  top: 8px;
  right: 8px;
  width: 20px;
  height: 20px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 12px;
  font-weight: bold;
}

.feature-card h3 {
  color: #fff;
  font-size: 16px;
  font-weight: 600;
  margin: 0 0 8px 0;
}

.feature-card p {
  color: rgba(255, 255, 255, 0.5);
  font-size: 12px;
  margin: 0;
  line-height: 1.5;
}

.action-buttons {
  width: 100%;
  margin-top: auto;
  flex-shrink: 0;
  padding-bottom: 10px;
}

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
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}
</style>
