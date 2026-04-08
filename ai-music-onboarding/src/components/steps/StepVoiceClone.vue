<template>
  <div class="step-container">
    <!-- AI 头像 -->
    <div class="ai-avatar-large">
      <div class="avatar-face-large">
        <div class="eyes-large">
          <div class="eye-large left"></div>
          <div class="eye-large right"></div>
        </div>
      </div>
      <div class="avatar-headphones-large">🎧</div>
    </div>

    <!-- 麦克风图标 -->
    <div class="mic-icon">
      <div class="mic-body">
        <div class="mic-grill">
          <div v-for="n in 5" :key="n" class="grill-line"></div>
        </div>
      </div>
      <div class="mic-stand"></div>
      <div class="mic-base"></div>
    </div>

    <!-- 问题 -->
    <div class="question-box">
      <p>你制作的AI歌曲是否</p>
      <p class="highlight">想要用自己的声音演唱？</p>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button 
        class="primary-btn"
        :class="{ active: useVoiceCloneValue === true }"
        @click="selectYes"
      >
        是
      </button>
      <button 
        class="secondary-btn"
        :class="{ active: useVoiceCloneValue === false }"
        @click="selectNo"
      >
        否
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  useVoiceClone: boolean | null
}>()

const emit = defineEmits<{
  'update:useVoiceClone': [value: boolean]
  'next': []
  'back': []
}>()

const useVoiceCloneValue = computed({
  get: () => props.useVoiceClone,
  set: (val: boolean | null) => emit('update:useVoiceClone', val as boolean)
})

const selectYes = () => {
  useVoiceCloneValue.value = true
  emit('next')
}

const selectNo = () => {
  useVoiceCloneValue.value = false
  emit('next')
}
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 400px;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.ai-avatar-large {
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  margin-bottom: 20px;
  box-shadow: 0 0 40px rgba(6, 182, 212, 0.5);
  animation: float 3s ease-in-out infinite;
}

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

.avatar-face-large {
  width: 50px;
  height: 35px;
  background: #fff;
  border-radius: 18px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

.eyes-large {
  display: flex;
  gap: 14px;
}

.eye-large {
  width: 8px;
  height: 8px;
  background: #333;
  border-radius: 50%;
}

.avatar-headphones-large {
  position: absolute;
  top: -8px;
  right: -8px;
  font-size: 28px;
}

.mic-icon {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin-bottom: 32px;
  animation: micFloat 2s ease-in-out infinite;
}

@keyframes micFloat {
  0%, 100% { transform: translateY(0) rotate(0deg); }
  50% { transform: translateY(-5px) rotate(5deg); }
}

.mic-body {
  width: 50px;
  height: 70px;
  background: linear-gradient(135deg, #3b82f6 0%, #1d4ed8 100%);
  border-radius: 25px 25px 15px 15px;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  box-shadow: 0 0 30px rgba(59, 130, 246, 0.5);
}

.mic-grill {
  width: 30px;
  height: 50px;
  display: flex;
  flex-direction: column;
  justify-content: space-evenly;
  align-items: center;
}

.grill-line {
  width: 24px;
  height: 3px;
  background: rgba(255, 255, 255, 0.3);
  border-radius: 2px;
}

.mic-stand {
  width: 6px;
  height: 20px;
  background: linear-gradient(to bottom, #3b82f6, #1e40af);
}

.mic-base {
  width: 30px;
  height: 8px;
  background: linear-gradient(to bottom, #1e40af, #1e3a8a);
  border-radius: 4px;
}

.question-box {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 24px 32px;
  text-align: center;
  margin-bottom: 40px;
}

.question-box p {
  color: #fff;
  font-size: 16px;
  line-height: 1.6;
  margin: 0;
}

.question-box .highlight {
  color: #60a5fa;
  font-weight: 600;
  font-size: 18px;
  margin-top: 4px;
}

.action-buttons {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.primary-btn, .secondary-btn {
  width: 100%;
  height: 52px;
  border-radius: 26px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
}

.primary-btn {
  border: none;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.primary-btn:hover,
.primary-btn.active {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.secondary-btn {
  border: 1px solid rgba(255, 255, 255, 0.3);
  background: transparent;
  color: rgba(255, 255, 255, 0.7);
}

.secondary-btn:hover,
.secondary-btn.active {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  border-color: rgba(255, 255, 255, 0.5);
}
</style>
