<template>
  <div class="step-container">
    <!-- 标题 -->
    <div class="header">
      <h2>选择你喜欢的音乐情绪</h2>
      <p class="subtitle">这将帮助我们为你推荐更适合的音乐</p>
    </div>

    <!-- 情绪选择网格 -->
    <div class="mood-grid">
      <button
        v-for="mood in moods"
        :key="mood.id"
        class="mood-card"
        :class="{ active: selectedMoodsValue.includes(mood.id) }"
        :style="{ background: mood.gradient }"
        @click="toggleMood(mood.id)"
      >
        <span class="mood-icon">{{ mood.icon }}</span>
        <span class="mood-name">{{ mood.name }}</span>
        <div v-if="selectedMoodsValue.includes(mood.id)" class="check-mark">✓</div>
      </button>
    </div>

    <!-- 已选择提示 -->
    <div class="selection-hint" v-if="selectedMoodsValue.length > 0">
      已选择 {{ selectedMoodsValue.length }} 种情绪
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="back-btn" @click="$emit('back')">
        返回
      </button>
      <button 
        class="continue-btn"
        :disabled="selectedMoodsValue.length === 0"
        @click="$emit('next')"
      >
        继续
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  selectedMoods: string[]
}>()

const emit = defineEmits<{
  'update:selectedMoods': [value: string[]]
  'next': []
  'back': []
}>()

const selectedMoodsValue = computed({
  get: () => props.selectedMoods,
  set: (val) => emit('update:selectedMoods', val)
})

const moods = [
  { id: 'happy', name: '快乐', icon: '😊', gradient: 'linear-gradient(135deg, #f59e0b 0%, #fbbf24 100%)' },
  { id: 'sad', name: '悲伤', icon: '😢', gradient: 'linear-gradient(135deg, #3b82f6 0%, #60a5fa 100%)' },
  { id: 'energetic', name: '活力', icon: '⚡', gradient: 'linear-gradient(135deg, #ef4444 0%, #f87171 100%)' },
  { id: 'calm', name: '平静', icon: '😌', gradient: 'linear-gradient(135deg, #10b981 0%, #34d399 100%)' },
  { id: 'romantic', name: '浪漫', icon: '💕', gradient: 'linear-gradient(135deg, #ec4899 0%, #f472b6 100%)' },
  { id: 'mysterious', name: '神秘', icon: '🌙', gradient: 'linear-gradient(135deg, #6366f1 0%, #818cf8 100%)' },
  { id: 'nostalgic', name: '怀旧', icon: '📷', gradient: 'linear-gradient(135deg, #8b5cf6 0%, #a78bfa 100%)' },
  { id: 'excited', name: '兴奋', icon: '🎉', gradient: 'linear-gradient(135deg, #f97316 0%, #fb923c 100%)' },
  { id: 'melancholy', name: '忧郁', icon: '🌧️', gradient: 'linear-gradient(135deg, #64748b 0%, #94a3b8 100%)' },
  { id: 'hopeful', name: '希望', icon: '🌅', gradient: 'linear-gradient(135deg, #14b8a6 0%, #2dd4bf 100%)' },
  { id: 'dreamy', name: '梦幻', icon: '✨', gradient: 'linear-gradient(135deg, #a855f7 0%, #c084fc 100%)' },
  { id: 'intense', name: '激烈', icon: '🔥', gradient: 'linear-gradient(135deg, #dc2626 0%, #ef4444 100%)' }
]

const toggleMood = (moodId: string) => {
  const index = selectedMoodsValue.value.indexOf(moodId)
  if (index > -1) {
    selectedMoodsValue.value = selectedMoodsValue.value.filter(id => id !== moodId)
  } else {
    selectedMoodsValue.value = [...selectedMoodsValue.value, moodId]
  }
}
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 500px;
  height: 100%;
  max-height: 70vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  overflow: hidden;
}

.header {
  text-align: center;
  margin-bottom: 20px;
  flex-shrink: 0;
}

.header h2 {
  color: #fff;
  font-size: 20px;
  font-weight: 600;
  margin-bottom: 6px;
}

.subtitle {
  color: rgba(255, 255, 255, 0.5);
  font-size: 13px;
}

.mood-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 10px;
  width: 100%;
  padding: 0 10px;
  overflow-y: auto;
  overflow-x: hidden;
  flex: 1;
  margin-bottom: 16px;
}

.mood-grid::-webkit-scrollbar {
  width: 4px;
}

.mood-grid::-webkit-scrollbar-track {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
}

.mood-grid::-webkit-scrollbar-thumb {
  background: rgba(6, 182, 212, 0.5);
  border-radius: 2px;
}

.mood-card {
  aspect-ratio: 1;
  border: none;
  border-radius: 14px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 6px;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
  min-height: 90px;
}

.mood-card::before {
  content: '';
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.2);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.mood-card:hover::before {
  opacity: 1;
}

.mood-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
}

.mood-card.active {
  box-shadow: 0 0 0 3px #fff, 0 8px 25px rgba(0, 0, 0, 0.3);
}

.mood-icon {
  font-size: 28px;
  z-index: 1;
}

.mood-name {
  color: #fff;
  font-size: 13px;
  font-weight: 500;
  z-index: 1;
}

.check-mark {
  position: absolute;
  top: 8px;
  right: 8px;
  width: 20px;
  height: 20px;
  background: #fff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #333;
  font-size: 12px;
  font-weight: bold;
  z-index: 1;
}

.selection-hint {
  color: rgba(255, 255, 255, 0.6);
  font-size: 13px;
  margin-bottom: 12px;
  flex-shrink: 0;
}

.action-buttons {
  width: 100%;
  display: flex;
  gap: 12px;
  margin-top: auto;
  flex-shrink: 0;
  padding-bottom: 10px;
}

.back-btn, .continue-btn {
  flex: 1;
  height: 44px;
  border-radius: 22px;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.back-btn {
  border: 1px solid rgba(255, 255, 255, 0.3);
  background: transparent;
  color: rgba(255, 255, 255, 0.7);
}

.back-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
}

.continue-btn {
  border: none;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.continue-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.continue-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
</style>
