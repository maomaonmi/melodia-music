<template>
  <div class="step-container">
    <!-- 曲风云 - 水平滚动 -->
    <div class="genre-cloud-container">
      <!-- 第一行 - 从左到右 -->
      <div class="scroll-row left-to-right">
        <div class="scroll-content">
          <div 
            v-for="genre in row1Genres" 
            :key="genre.name"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
        <div class="scroll-content" aria-hidden="true">
          <div 
            v-for="genre in row1Genres" 
            :key="genre.name + '-dup'"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
      </div>
      
      <!-- 第二行 - 从右到左 -->
      <div class="scroll-row right-to-left">
        <div class="scroll-content">
          <div 
            v-for="genre in row2Genres" 
            :key="genre.name"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
        <div class="scroll-content" aria-hidden="true">
          <div 
            v-for="genre in row2Genres" 
            :key="genre.name + '-dup'"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
      </div>
      
      <!-- 第三行 - 从左到右 -->
      <div class="scroll-row left-to-right">
        <div class="scroll-content">
          <div 
            v-for="genre in row3Genres" 
            :key="genre.name"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
        <div class="scroll-content" aria-hidden="true">
          <div 
            v-for="genre in row3Genres" 
            :key="genre.name + '-dup'"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
      </div>
      
      <!-- 第四行 - 从右到左 -->
      <div class="scroll-row right-to-left">
        <div class="scroll-content">
          <div 
            v-for="genre in row4Genres" 
            :key="genre.name"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
        <div class="scroll-content" aria-hidden="true">
          <div 
            v-for="genre in row4Genres" 
            :key="genre.name + '-dup'"
            class="genre-tag"
            :class="{ active: selectedGenres.includes(genre.name) }"
            :style="getGenreStyle(genre.color)"
            @click="toggleGenre(genre.name)"
          >
            {{ genre.name }}
          </div>
        </div>
      </div>
    </div>

    <!-- 功能介绍 -->
    <div class="feature-intro">
      <h3>是否使用</h3>
      <h2>支持100+曲风</h2>
      <p class="subtitle">3000亿参数多模态架构</p>
      <div class="features">
        <p>各种曲风、情绪、乐器，精准控制</p>
        <p>高层结构生成引擎</p>
        <p>轻松创作出独一无二的原创AI音乐</p>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="secondary-btn" @click="selectNo">
        我不需要
      </button>
      <button class="primary-btn" @click="selectYes">
        使用
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
const props = defineProps<{
  selectedGenres: string[]
  useGenreFeature: boolean | null
}>()

const emit = defineEmits<{
  'update:selectedGenres': [value: string[]]
  'update:useGenreFeature': [value: boolean]
  'next': []
  'back': []
}>()

// 将曲风分成4行，每行带有颜色配置
const row1Genres = [
  { name: '大乐队', color: 'purple' },
  { name: '黑金属', color: 'dark' },
  { name: '嘻哈鼓点音乐', color: 'orange' },
  { name: '凯尔特音乐', color: 'green' },
  { name: '大房间浩室音乐', color: 'blue' },
  { name: '蓝调摇滚', color: 'indigo' },
  { name: '英伦流行乐', color: 'pink' }
]
const row2Genres = [
  { name: '沙滩浩室音乐', color: 'cyan' },
  { name: '蓝草音乐', color: 'teal' },
  { name: '波萨诺瓦', color: 'amber' },
  { name: '卡洪鼓音乐', color: 'brown' },
  { name: '比波普爵士乐', color: 'red' },
  { name: '蓝调', color: 'blue' },
  { name: '碎拍音乐', color: 'lime' }
]
const row3Genres = [
  { name: '粤语流行乐', color: 'rose' },
  { name: '大房间迷幻舞曲', color: 'violet' },
  { name: '布吉伍吉音乐', color: 'yellow' },
  { name: '佛教音乐', color: 'emerald' },
  { name: '放克', color: 'fuchsia' },
  { name: '雷鬼', color: 'green' },
  { name: '电子', color: 'cyan' }
]
const row4Genres = [
  { name: '古典', color: 'gold' },
  { name: '爵士', color: 'orange' },
  { name: '摇滚', color: 'red' },
  { name: '流行', color: 'pink' },
  { name: '民谣', color: 'amber' },
  { name: '金属', color: 'slate' },
  { name: '乡村', color: 'yellow' }
]

// 颜色映射表
const colorMap: Record<string, { bg: string; border: string; text: string }> = {
  purple: { bg: 'rgba(147, 51, 234, 0.3)', border: 'rgba(147, 51, 234, 0.5)', text: '#e9d5ff' },
  dark: { bg: 'rgba(30, 30, 40, 0.5)', border: 'rgba(100, 100, 120, 0.4)', text: '#d1d5db' },
  orange: { bg: 'rgba(249, 115, 22, 0.3)', border: 'rgba(249, 115, 22, 0.5)', text: '#fed7aa' },
  green: { bg: 'rgba(34, 197, 94, 0.3)', border: 'rgba(34, 197, 94, 0.5)', text: '#bbf7d0' },
  blue: { bg: 'rgba(59, 130, 246, 0.3)', border: 'rgba(59, 130, 246, 0.5)', text: '#bfdbfe' },
  indigo: { bg: 'rgba(99, 102, 241, 0.3)', border: 'rgba(99, 102, 241, 0.5)', text: '#c7d2fe' },
  pink: { bg: 'rgba(236, 72, 153, 0.3)', border: 'rgba(236, 72, 153, 0.5)', text: '#fbcfe8' },
  cyan: { bg: 'rgba(6, 182, 212, 0.3)', border: 'rgba(6, 182, 212, 0.5)', text: '#a5f3fc' },
  teal: { bg: 'rgba(20, 184, 166, 0.3)', border: 'rgba(20, 184, 166, 0.5)', text: '#99f6e4' },
  amber: { bg: 'rgba(245, 158, 11, 0.3)', border: 'rgba(245, 158, 11, 0.5)', text: '#fde68a' },
  brown: { bg: 'rgba(120, 53, 15, 0.4)', border: 'rgba(120, 53, 15, 0.6)', text: '#ddd6c7' },
  red: { bg: 'rgba(239, 68, 68, 0.3)', border: 'rgba(239, 68, 68, 0.5)', text: '#fecaca' },
  lime: { bg: 'rgba(132, 204, 22, 0.3)', border: 'rgba(132, 204, 22, 0.5)', text: '#d9f99d' },
  rose: { bg: 'rgba(244, 63, 94, 0.3)', border: 'rgba(244, 63, 94, 0.5)', text: '#fecdd3' },
  violet: { bg: 'rgba(139, 92, 246, 0.3)', border: 'rgba(139, 92, 246, 0.5)', text: '#ddd6fe' },
  yellow: { bg: 'rgba(234, 179, 8, 0.3)', border: 'rgba(234, 179, 8, 0.5)', text: '#fef08a' },
  emerald: { bg: 'rgba(16, 185, 129, 0.3)', border: 'rgba(16, 185, 129, 0.5)', text: '#a7f3d0' },
  fuchsia: { bg: 'rgba(217, 70, 239, 0.3)', border: 'rgba(217, 70, 239, 0.5)', text: '#f5d0fe' },
  gold: { bg: 'rgba(202, 138, 4, 0.3)', border: 'rgba(202, 138, 4, 0.5)', text: '#fde047' },
  slate: { bg: 'rgba(71, 85, 105, 0.4)', border: 'rgba(71, 85, 105, 0.6)', text: '#cbd5e1' }
}

const getGenreStyle = (color: string) => {
  const colors = colorMap[color] || colorMap.purple
  return {
    background: colors.bg,
    borderColor: colors.border,
    color: colors.text
  }
}

const toggleGenre = (genre: string) => {
  const newSelection = [...props.selectedGenres]
  const index = newSelection.indexOf(genre)
  if (index > -1) {
    newSelection.splice(index, 1)
  } else {
    newSelection.push(genre)
  }
  emit('update:selectedGenres', newSelection)
}

const selectYes = () => {
  emit('update:useGenreFeature', true)
  emit('next')
}

const selectNo = () => {
  emit('update:useGenreFeature', false)
  emit('next')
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

.genre-cloud-container {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-bottom: 20px;
  flex: 1;
  overflow: hidden;
  padding: 10px 0;
}

.scroll-row {
  display: flex;
  width: 100%;
  overflow: hidden;
  white-space: nowrap;
}

.scroll-content {
  display: flex;
  gap: 10px;
  padding: 0 5px;
  animation: scroll-left 20s linear infinite;
}

.scroll-row.right-to-left .scroll-content {
  animation: scroll-right 25s linear infinite;
}

.scroll-row:hover .scroll-content {
  animation-play-state: paused;
}

@keyframes scroll-left {
  0% {
    transform: translateX(0);
  }
  100% {
    transform: translateX(-100%);
  }
}

@keyframes scroll-right {
  0% {
    transform: translateX(-100%);
  }
  100% {
    transform: translateX(0);
  }
}

.genre-tag {
  padding: 8px 16px;
  border-radius: 5px;
  border: 1px solid;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.3s ease;
  white-space: nowrap;
  flex-shrink: 0;
}

.genre-tag:hover {
  transform: scale(1.08);
  filter: brightness(1.2);
}

.genre-tag.active {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%) !important;
  border-color: transparent !important;
  color: #fff !important;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
}

.feature-intro {
  text-align: center;
  margin-bottom: 20px;
  flex-shrink: 0;
}

.feature-intro h3 {
  color: rgba(255, 255, 255, 0.6);
  font-size: 13px;
  font-weight: normal;
  margin-bottom: 6px;
}

.feature-intro h2 {
  color: #fff;
  font-size: 20px;
  font-weight: 600;
  margin-bottom: 6px;
}

.subtitle {
  color: rgba(255, 255, 255, 0.5);
  font-size: 12px;
  margin-bottom: 12px;
}

.features {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.features p {
  color: rgba(255, 255, 255, 0.6);
  font-size: 11px;
  margin: 0;
}

.action-buttons {
  width: 100%;
  display: flex;
  gap: 12px;
  margin-top: auto;
  flex-shrink: 0;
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
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.4);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(102, 126, 234, 0.5);
}
</style>
