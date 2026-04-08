<template>
  <div class="step-container">
    <!-- AI 问题 -->
    <div class="question-section">
      <div class="ai-message">
        <p>你制作的AI歌曲是否总是跟你的提示词描述不符合？</p>
      </div>
    </div>

    <!-- 选项 -->
    <div class="options-section">
      <button 
        class="option-btn"
        :class="{ active: qualityIssueValue === true }"
        @click="selectOption(true)"
      >
        <span class="check-icon">✓</span>
        <span class="label">是</span>
      </button>
      <button 
        class="option-btn"
        :class="{ active: qualityIssueValue === false }"
        @click="selectOption(false)"
      >
        <span class="cross-icon">✗</span>
        <span class="label">否</span>
      </button>
    </div>

    <!-- 说明文字 -->
    <div class="description" v-if="qualityIssueValue !== null">
      <p v-if="qualityIssueValue === true">
        别担心，我们的AI模型会更好地理解您的需求
      </p>
      <p v-else>
        太棒了！我们会继续优化您的体验
      </p>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button 
        class="continue-btn"
        :disabled="qualityIssueValue === null"
        @click="$emit('next')"
      >
        继续
      </button>
      <button class="back-btn" @click="$emit('back')">
        返回
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  qualityIssue: boolean | null
}>()

const emit = defineEmits<{
  'update:qualityIssue': [value: boolean]
  'next': []
  'back': []
}>()

const qualityIssueValue = computed({
  get: () => props.qualityIssue,
  set: (val: boolean | null) => emit('update:qualityIssue', val as boolean)
})

const selectOption = (value: boolean) => {
  qualityIssueValue.value = value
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

.question-section {
  margin-bottom: 40px;
  text-align: center;
}

.ai-message {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 24px 32px;
}

.ai-message p {
  color: #fff;
  font-size: 18px;
  line-height: 1.6;
  margin: 0;
}

.options-section {
  display: flex;
  gap: 20px;
  margin-bottom: 32px;
}

.option-btn {
  width: 120px;
  height: 120px;
  border: 2px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.05);
  color: #fff;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  transition: all 0.3s ease;
}

.option-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.3);
  transform: translateY(-4px);
}

.option-btn.active {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-color: transparent;
  box-shadow: 0 8px 30px rgba(6, 182, 212, 0.4);
}

.check-icon, .cross-icon {
  font-size: 32px;
  font-weight: bold;
}

.option-btn .label {
  font-size: 18px;
  font-weight: 500;
}

.description {
  text-align: center;
  margin-bottom: 32px;
  padding: 16px 24px;
  background: rgba(6, 182, 212, 0.1);
  border-radius: 12px;
  border: 1px solid rgba(6, 182, 212, 0.3);
}

.description p {
  color: rgba(255, 255, 255, 0.8);
  font-size: 14px;
  margin: 0;
}

.action-buttons {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: auto;
}

.continue-btn {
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

.continue-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.continue-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.back-btn {
  width: 100%;
  height: 44px;
  border: 1px solid rgba(255, 255, 255, 0.3);
  border-radius: 22px;
  background: transparent;
  color: rgba(255, 255, 255, 0.7);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.back-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
}
</style>
