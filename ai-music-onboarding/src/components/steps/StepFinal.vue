<template>
  <div class="step-container">
    <!-- 完成图标 -->
    <div class="completion-icon">
      <div class="check-circle">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3">
          <path d="M20 6L9 17l-5-5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
      <div class="glow-ring"></div>
    </div>

    <!-- 完成信息 -->
    <div class="completion-message">
      <h2>设置完成！</h2>
      <p>AI 已根据您的偏好完成配置</p>
      <div class="features-summary">
        <div class="feature-tag" v-if="userData.useGenreFeature">
          <span>🎵</span> 100+曲风
        </div>
        <div class="feature-tag" v-if="userData.useCopyright">
          <span>📜</span> 版权服务
        </div>
        <div class="feature-tag" v-if="userData.useVoiceClone">
          <span>🎤</span> 声音克隆
        </div>
      </div>
    </div>

    <!-- 进入按钮 -->
    <div class="action-buttons">
      <button class="enter-btn" @click="$emit('finish')">
        <span>进入音乐世界</span>
        <svg class="arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M5 12h14M12 5l7 7-7 7" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useOnboardingStore } from '../../stores/onboarding'

const store = useOnboardingStore()

const userData = computed(() => store.userData)

defineEmits<{
  'finish': []
  'back': []
}>()
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 400px;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.completion-icon {
  position: relative;
  margin-bottom: 40px;
}

.check-circle {
  width: 100px;
  height: 100px;
  background: linear-gradient(135deg, #10b981 0%, #059669 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 0 60px rgba(16, 185, 129, 0.5);
  animation: scaleIn 0.5s ease-out;
}

.check-circle svg {
  width: 50px;
  height: 50px;
  color: #fff;
}

@keyframes scaleIn {
  0% {
    transform: scale(0);
    opacity: 0;
  }
  50% {
    transform: scale(1.1);
  }
  100% {
    transform: scale(1);
    opacity: 1;
  }
}

.glow-ring {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 140px;
  height: 140px;
  border: 2px solid rgba(16, 185, 129, 0.3);
  border-radius: 50%;
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    transform: translate(-50%, -50%) scale(1);
    opacity: 1;
  }
  50% {
    transform: translate(-50%, -50%) scale(1.1);
    opacity: 0.5;
  }
}

.completion-message {
  text-align: center;
  margin-bottom: 40px;
}

.completion-message h2 {
  color: #fff;
  font-size: 28px;
  font-weight: 600;
  margin-bottom: 12px;
}

.completion-message p {
  color: rgba(255, 255, 255, 0.6);
  font-size: 16px;
  margin-bottom: 24px;
}

.features-summary {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 8px;
}

.feature-tag {
  background: rgba(6, 182, 212, 0.2);
  border: 1px solid rgba(6, 182, 212, 0.4);
  border-radius: 20px;
  padding: 8px 16px;
  color: #fff;
  font-size: 13px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.feature-tag span {
  font-size: 16px;
}

.action-buttons {
  width: 100%;
  margin-top: auto;
}

.enter-btn {
  width: 100%;
  height: 56px;
  border: none;
  border-radius: 28px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: all 0.3s ease;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.enter-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.enter-btn .arrow {
  width: 20px;
  height: 20px;
  transition: transform 0.3s ease;
}

.enter-btn:hover .arrow {
  transform: translateX(4px);
}
</style>
