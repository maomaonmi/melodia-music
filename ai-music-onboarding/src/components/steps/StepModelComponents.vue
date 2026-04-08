<template>
  <div class="step-container">
    <!-- AI 提示 -->
    <div class="ai-hint">
      <p>选择你想要开启的音乐模型组件</p>
    </div>

    <!-- 音乐效果 -->
    <div class="component-section">
      <div class="section-header">
        <div class="checkbox" :class="{ checked: musicEffectsEnabled }" @click="toggleMusicEffects">
          <span v-if="musicEffectsEnabled">✓</span>
        </div>
        <div class="title">
          <span class="name">音乐效果</span>
          <span class="desc">提升音质&人声质感</span>
        </div>
      </div>
      <div class="tags-container">
        <button
          v-for="effect in musicEffects"
          :key="effect"
          class="tag-btn"
          :class="{ active: selectedEffects.includes(effect) }"
          @click="toggleEffect(effect)"
        >
          {{ effect }}
        </button>
      </div>
    </div>

    <!-- 风格库 -->
    <div class="component-section">
      <div class="section-header">
        <div class="checkbox" :class="{ checked: styleLibraryEnabled }" @click="toggleStyleLibrary">
          <span v-if="styleLibraryEnabled">✓</span>
        </div>
        <div class="title">
          <span class="name">风格库</span>
          <span class="desc">提升风格多样性&可控性</span>
        </div>
      </div>
      <div class="tags-container">
        <button
          v-for="style in styleLibrary"
          :key="style"
          class="tag-btn"
          :class="{ active: selectedStyles.includes(style) }"
          @click="toggleStyle(style)"
        >
          {{ style }}
        </button>
      </div>
    </div>

    <!-- 选择统计 -->
    <div class="selection-summary">
      <p>已选择{{ selectedCount }}个模型组件</p>
      <p class="question">是否启用？</p>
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
import { ref, computed } from 'vue'

const props = defineProps<{
  selectedEffects: string[]
  selectedStyles: string[]
  useModelComponents: boolean | null
}>()

const emit = defineEmits<{
  'update:selectedEffects': [value: string[]]
  'update:selectedStyles': [value: string[]]
  'update:useModelComponents': [value: boolean]
  'next': []
  'back': []
}>()

const musicEffectsEnabled = ref(true)
const styleLibraryEnabled = ref(true)

const musicEffects = [
  '五度循环调性映射', '拉丁多层节奏分解',
  '中东四分之三音调式', '布鲁斯音阶',
  '蓝调音阶', '全球音乐风格乐理数据库',
  '北欧空灵分解和声体系', '卡农和弦',
  '旋律波浪理论', '非洲跨拍多拍子聚合律',
  '垂直旋律互补语汇模型'
]

const styleLibrary = [
  '流行', '摇滚', '嘻哈', '爵士',
  '节奏蓝调', '古典', '电子舞曲'
]

const selectedEffects = computed({
  get: () => props.selectedEffects,
  set: (val) => emit('update:selectedEffects', val)
})

const selectedStyles = computed({
  get: () => props.selectedStyles,
  set: (val) => emit('update:selectedStyles', val)
})

const selectedCount = computed(() => {
  return selectedEffects.value.length + selectedStyles.value.length
})

const toggleMusicEffects = () => {
  musicEffectsEnabled.value = !musicEffectsEnabled.value
}

const toggleStyleLibrary = () => {
  styleLibraryEnabled.value = !styleLibraryEnabled.value
}

const toggleEffect = (effect: string) => {
  const index = selectedEffects.value.indexOf(effect)
  if (index > -1) {
    selectedEffects.value = selectedEffects.value.filter(e => e !== effect)
  } else {
    selectedEffects.value = [...selectedEffects.value, effect]
  }
}

const toggleStyle = (style: string) => {
  const index = selectedStyles.value.indexOf(style)
  if (index > -1) {
    selectedStyles.value = selectedStyles.value.filter(s => s !== style)
  } else {
    selectedStyles.value = [...selectedStyles.value, style]
  }
}

const selectYes = () => {
  emit('update:useModelComponents', true)
  emit('next')
}

const selectNo = () => {
  emit('update:useModelComponents', false)
  emit('next')
}
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 420px;
  height: 100%;
  max-height: 70vh;
  display: flex;
  flex-direction: column;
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

.component-section {
  background: rgba(6, 182, 212, 0.15);
  border: 1px solid rgba(6, 182, 212, 0.3);
  border-radius: 16px;
  padding: 16px;
  margin-bottom: 12px;
}

.component-section:last-of-type {
  margin-bottom: 0;
}

.section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}

.checkbox {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  border: 2px solid rgba(6, 182, 212, 0.5);
  background: transparent;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  flex-shrink: 0;
}

.checkbox.checked {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-color: transparent;
}

.checkbox span {
  color: #fff;
  font-size: 12px;
  font-weight: bold;
}

.title {
  display: flex;
  align-items: center;
  gap: 8px;
}

.title .name {
  color: #fff;
  font-size: 15px;
  font-weight: 600;
}

.title .desc {
  color: rgba(255, 255, 255, 0.5);
  font-size: 12px;
}

.tags-container {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.tag-btn {
  padding: 8px 14px;
  border-radius: 20px;
  border: none;
  background: rgba(6, 182, 212, 0.3);
  color: #fff;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
  white-space: nowrap;
}

.tag-btn:hover {
  background: rgba(6, 182, 212, 0.5);
  transform: translateY(-2px);
}

.tag-btn.active {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  box-shadow: 0 4px 15px rgba(6, 182, 212, 0.4);
}

.selection-summary {
  text-align: center;
  margin: 16px 0;
  flex-shrink: 0;
}

.selection-summary p {
  color: rgba(255, 255, 255, 0.6);
  font-size: 14px;
  margin: 0;
}

.selection-summary .question {
  color: #fff;
  font-size: 16px;
  font-weight: 500;
  margin-top: 4px;
}

.action-buttons {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: auto;
  flex-shrink: 0;
  padding-bottom: 10px;
}

.primary-btn {
  width: 100%;
  height: 48px;
  border: none;
  border-radius: 24px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.text-btn {
  width: 100%;
  height: 40px;
  border: none;
  background: transparent;
  color: rgba(255, 255, 255, 0.5);
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.text-btn:hover {
  color: rgba(255, 255, 255, 0.8);
}
</style>
