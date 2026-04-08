<template>
  <div class="step-container">
    <!-- AI 欢迎语 -->
    <div class="welcome-message">
      <div class="message-bubble">
        <p>我将根据性别、年龄的不同加载</p>
        <p>适合您风格的AI音乐模型</p>
      </div>
    </div>

    <!-- 性别选择 -->
    <div class="selection-section">
      <h3 class="question">请问您的性别是？</h3>
      <div class="gender-options">
        <button 
          class="gender-btn"
          :class="{ active: genderValue === 'male' }"
          @click="selectGender('male')"
        >
          <span class="icon">♂</span>
          <span class="label">男</span>
        </button>
        <button 
          class="gender-btn"
          :class="{ active: genderValue === 'female' }"
          @click="selectGender('female')"
        >
          <span class="icon">♀</span>
          <span class="label">女</span>
        </button>
      </div>
    </div>

    <!-- 年龄选择 -->
    <div class="selection-section" v-if="genderValue">
      <h3 class="question">请问您的年龄是？</h3>
      <div class="age-picker">
        <div class="age-wheel" ref="ageWheel">
          <div 
            v-for="age in ageRange" 
            :key="age"
            class="age-item"
            :class="{ 
              active: age === ageValue,
              near: Math.abs(age - ageValue) === 1
            }"
            @click="selectAge(age)"
          >
            {{ age }}岁
          </div>
        </div>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button 
        class="continue-btn"
        :disabled="!genderValue || !ageValue"
        @click="$emit('next')"
      >
        继续
      </button>
      <button class="skip-btn" @click="$emit('skip')">
        跳过
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  gender: string
  age: number
}>()

const emit = defineEmits<{
  'update:gender': [value: string]
  'update:age': [value: number]
  'next': []
  'skip': []
}>()

const genderValue = computed({
  get: () => props.gender,
  set: (val) => emit('update:gender', val)
})

const ageValue = computed({
  get: () => props.age,
  set: (val) => emit('update:age', val)
})

const ageRange = Array.from({ length: 69 }, (_, i) => i + 12) // 12-80岁

const selectGender = (gender: string) => {
  genderValue.value = gender
}

const selectAge = (age: number) => {
  ageValue.value = age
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

.welcome-message {
  margin-bottom: 24px;
  flex-shrink: 0;
}

.message-bubble {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 16px 20px;
  text-align: center;
}

.message-bubble p {
  color: #fff;
  font-size: 14px;
  line-height: 1.5;
  margin: 0;
}

.selection-section {
  width: 100%;
  margin-bottom: 20px;
  flex-shrink: 0;
}

.question {
  color: #fff;
  font-size: 16px;
  font-weight: 500;
  text-align: center;
  margin-bottom: 16px;
}

.gender-options {
  display: flex;
  gap: 16px;
  justify-content: center;
}

.gender-btn {
  flex: 1;
  max-width: 140px;
  height: 48px;
  border: 2px solid rgba(255, 255, 255, 0.2);
  border-radius: 14px;
  background: rgba(255, 255, 255, 0.05);
  color: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: all 0.3s ease;
}

.gender-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.3);
}

.gender-btn.active {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-color: transparent;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.gender-btn .icon {
  font-size: 18px;
}

.gender-btn .label {
  font-size: 14px;
  font-weight: 500;
}

.age-picker {
  height: 180px;
  overflow-y: auto;
  overflow-x: hidden;
  position: relative;
  padding: 0 20px;
}

.age-picker::-webkit-scrollbar {
  width: 4px;
}

.age-picker::-webkit-scrollbar-track {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
}

.age-picker::-webkit-scrollbar-thumb {
  background: rgba(6, 182, 212, 0.5);
  border-radius: 2px;
}

.age-wheel {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.age-item {
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: rgba(255, 255, 255, 0.4);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s ease;
  flex-shrink: 0;
}

.age-item.near {
  color: rgba(255, 255, 255, 0.7);
  font-size: 16px;
}

.age-item.active {
  color: #fff;
  font-size: 22px;
  font-weight: 600;
  text-shadow: 0 0 20px rgba(6, 182, 212, 0.5);
}

.action-buttons {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-top: auto;
  flex-shrink: 0;
  padding-bottom: 10px;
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

.skip-btn {
  width: 100%;
  height: 44px;
  border: none;
  background: transparent;
  color: rgba(255, 255, 255, 0.5);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.skip-btn:hover {
  color: rgba(255, 255, 255, 0.8);
}
</style>
