<template>
  <div class="onboarding-container" v-if="showOnboarding">
    <!-- 背景动画 -->
    <div class="bg-gradient"></div>
    <div class="bg-particles">
      <div v-for="n in 20" :key="n" class="particle"></div>
    </div>

    <!-- 进度指示器 -->
    <div class="progress-indicator" v-if="currentStep !== 8.5 && currentStep !== 10">
      <span class="current-step">{{ Math.floor(currentStep) }}</span>
      <span class="separator">/</span>
      <span class="total-steps">10</span>
    </div>

    <!-- 返回按钮 -->
    <button 
      v-if="currentStep > 1" 
      class="back-btn"
      @click="goBack"
    >
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="M19 12H5M12 19l-7-7 7-7"/>
      </svg>
    </button>

    <!-- 步骤内容 -->
    <div class="step-content" ref="stepContent">
      <!-- AI 头像 -->
      <div class="ai-avatar-container">
        <div class="ai-avatar">
          <div class="avatar-face">
            <div class="eyes">
              <div class="eye left"></div>
              <div class="eye right"></div>
            </div>
            <div class="mouth"></div>
          </div>
          <div class="avatar-headphones">🎧</div>
        </div>
        <div class="avatar-glow"></div>
      </div>

      <!-- 步骤 1: 个人信息 -->
      <StepPersonalInfo 
        v-if="currentStep === 1"
        @next="goToStep(2)"
        @skip="skipOnboarding"
        v-model:gender="userData.gender"
        v-model:age="userData.age"
      />

      <!-- 步骤 2: AI 歌曲质量 -->
      <StepQualityCheck 
        v-if="currentStep === 2"
        @next="goToStep(3)"
        @back="goBack"
        v-model:qualityIssue="userData.qualityIssue"
      />

      <!-- 步骤 3: 曲风选择 -->
      <StepGenreSelect 
        v-if="currentStep === 3"
        @next="goToStep(4)"
        @back="goBack"
        v-model:selectedGenres="userData.selectedGenres"
        v-model:useGenreFeature="userData.useGenreFeature"
      />

      <!-- 步骤 4: 情绪/场景 -->
      <StepMoodSelect 
        v-if="currentStep === 4"
        @next="goToStep(5)"
        @back="goBack"
        v-model:selectedMoods="userData.selectedMoods"
      />

      <!-- 步骤 5: 版权服务 -->
      <StepCopyright 
        v-if="currentStep === 5"
        @next="goToStep(6)"
        @back="goBack"
        v-model:useCopyright="userData.useCopyright"
      />

      <!-- 步骤 6: 声音克隆 -->
      <StepVoiceClone 
        v-if="currentStep === 6"
        @next="goToStep(7)"
        @back="goBack"
        v-model:useVoiceClone="userData.useVoiceClone"
      />

      <!-- 步骤 7: 一键翻唱 -->
      <StepCoverSong 
        v-if="currentStep === 7"
        @next="goToStep(8)"
        @back="goBack"
        v-model:useCoverSong="userData.useCoverSong"
      />

      <!-- 步骤 8: 音乐模型组件 -->
      <StepModelComponents 
        v-if="currentStep === 8"
        @next="goToLoading"
        @back="goBack"
        v-model:selectedEffects="userData.selectedEffects"
        v-model:selectedStyles="userData.selectedStyles"
        v-model:useModelComponents="userData.useModelComponents"
      />

      <!-- 加载动效 -->
      <LoadingScreen 
        v-if="currentStep === 8.5"
        @complete="goToStep(9)"
      />

      <!-- 步骤 9: 音乐播放器 -->
      <StepMusicPlayer 
        v-if="currentStep === 9"
        @next="goToStep(10)"
        @back="goBack"
        v-model:useStableAudio="userData.useStableAudio"
      />

      <!-- 步骤 10: 加载动画 -->
      <StepLoading 
        v-if="currentStep === 10"
        @finish="finishOnboarding"
      />

      <!-- 步骤 11: 最终功能选择 -->
      <StepFinalFeatures 
        v-if="currentStep === 11"
        @finish="finishOnboarding"
        v-model:selectedFeatures="userData.selectedFeatures"
      />
    </div>

    <!-- DeepSeek AI 聊天装饰 -->
    <AIChatDecoration ref="aiChat" />
  </div>

  <!-- 主网站内容（引导完成后显示） -->
  <div v-else class="main-content">
    <slot></slot>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, nextTick } from 'vue'
import { gsap } from 'gsap'
import StepPersonalInfo from '../components/steps/StepPersonalInfo.vue'
import StepQualityCheck from '../components/steps/StepQualityCheck.vue'
import StepGenreSelect from '../components/steps/StepGenreSelect.vue'
import StepMoodSelect from '../components/steps/StepMoodSelect.vue'
import StepCopyright from '../components/steps/StepCopyright.vue'
import StepVoiceClone from '../components/steps/StepVoiceClone.vue'
import StepCoverSong from '../components/steps/StepCoverSong.vue'
import StepModelComponents from '../components/steps/StepModelComponents.vue'
import LoadingScreen from '../components/steps/LoadingScreen.vue'
import StepMusicPlayer from '../components/steps/StepMusicPlayer.vue'
import StepLoading from '../components/steps/StepLoading.vue'
import StepFinalFeatures from '../components/steps/StepFinalFeatures.vue'
import AIChatDecoration from '../components/AIChatDecoration.vue'
import { useOnboardingStore } from '../stores/onboarding'

const store = useOnboardingStore()
const showOnboarding = ref(false)
const currentStep = ref(1)
const stepContent = ref<HTMLElement>()

const userData = reactive({
  gender: '',
  age: 18,
  qualityIssue: null as boolean | null,
  selectedGenres: [] as string[],
  useGenreFeature: null as boolean | null,
  selectedMoods: [] as string[],
  useCopyright: null as boolean | null,
  useVoiceClone: null as boolean | null,
  useCoverSong: null as boolean | null,
  selectedEffects: [] as string[],
  selectedStyles: [] as string[],
  useModelComponents: null as boolean | null,
  useStableAudio: null as boolean | null,
  selectedFeatures: [] as string[],
})

// 检查是否首次访问
onMounted(async () => {
  // 检查是否有重置参数
  const urlParams = new URLSearchParams(window.location.search)
  const shouldReset = urlParams.get('reset') === '1' || urlParams.get('reset') === 'true'
  
  if (shouldReset) {
    // 清除本地存储
    localStorage.removeItem('onboarding_completed')
    localStorage.removeItem('onboarding_data')
    console.log('[Onboarding] 已重置引导状态')
  }
  
  const hasCompleted = await store.checkOnboardingStatus()
  showOnboarding.value = !hasCompleted
  
  if (showOnboarding.value) {
    nextTick(() => {
      initAnimations()
    })
  }
})

const initAnimations = () => {
  // 背景粒子动画
  gsap.to('.particle', {
    y: -100,
    opacity: 0,
    duration: 3,
    stagger: {
      each: 0.2,
      repeat: -1,
    },
    ease: 'none',
  })

  // AI 头像呼吸动画
  gsap.to('.ai-avatar', {
    scale: 1.05,
    duration: 2,
    repeat: -1,
    yoyo: true,
    ease: 'power1.inOut',
  })

  // 眼睛眨动动画
  gsap.to('.eye', {
    scaleY: 0.1,
    duration: 0.1,
    repeat: -1,
    repeatDelay: 3,
    yoyo: true,
    ease: 'power1.inOut',
  })
}

const goToStep = (step: number) => {
  // 保存当前步骤数据
  store.saveStepData(currentStep.value, { ...userData })
  
  // 动画过渡
  if (stepContent.value) {
    gsap.to(stepContent.value, {
      opacity: 0,
      x: -50,
      duration: 0.3,
      onComplete: () => {
        currentStep.value = step
        nextTick(() => {
          if (stepContent.value) {
            gsap.fromTo(stepContent.value, 
              { opacity: 0, x: 50 },
              { opacity: 1, x: 0, duration: 0.3 }
            )
          }
        })
      },
    })
  } else {
    currentStep.value = step
  }
}

const goToLoading = () => {
  // 保存当前步骤数据
  store.saveStepData(currentStep.value, { ...userData })
  
  // 切换到加载页面
  currentStep.value = 8.5
}

const goBack = () => {
  if (currentStep.value > 1) {
    if (stepContent.value) {
      gsap.to(stepContent.value, {
        opacity: 0,
        x: 50,
        duration: 0.3,
        onComplete: () => {
          currentStep.value--
          nextTick(() => {
            if (stepContent.value) {
              gsap.fromTo(stepContent.value,
                { opacity: 0, x: -50 },
                { opacity: 1, x: 0, duration: 0.3 }
              )
            }
          })
        },
      })
    } else {
      currentStep.value--
    }
  }
}

const skipOnboarding = async () => {
  await store.markOnboardingComplete(true)
  showOnboarding.value = false
}

const finishOnboarding = async () => {
  // 保存所有数据到 localStorage
  await store.saveAllData({ ...userData })
  await store.markOnboardingComplete(false)
  
  // 获取返回 URL - 始终使用 8083 端口的主站
  const returnUrl = localStorage.getItem('onboarding_return_url') || 'http://localhost:8083/index.jsp'
  
  // 完成动画
  gsap.to('.onboarding-container', {
    opacity: 0,
    scale: 1.1,
    duration: 0.5,
    onComplete: () => {
      showOnboarding.value = false
      // 跳转回主站
      window.location.href = returnUrl
    },
  })
}
</script>

<style scoped>
.onboarding-container {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
  overflow: hidden;
  z-index: 9999;
}

.bg-gradient {
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(
    ellipse at 30% 20%,
    rgba(6, 182, 212, 0.15) 0%,
    transparent 50%
  ),
  radial-gradient(
    ellipse at 70% 80%,
    rgba(59, 130, 246, 0.15) 0%,
    transparent 50%
  );
  animation: gradientMove 20s ease-in-out infinite;
}

@keyframes gradientMove {
  0%, 100% { transform: translate(0, 0) rotate(0deg); }
  50% { transform: translate(-5%, -5%) rotate(5deg); }
}

.bg-particles {
  position: absolute;
  width: 100%;
  height: 100%;
  overflow: hidden;
}

.particle {
  position: absolute;
  width: 4px;
  height: 4px;
  background: rgba(255, 255, 255, 0.3);
  border-radius: 50%;
  bottom: -10px;
}

.progress-indicator {
  position: absolute;
  top: 60px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 18px;
  color: rgba(255, 255, 255, 0.6);
  z-index: 10;
}

.current-step {
  color: #fff;
  font-weight: 600;
}

.back-btn {
  position: absolute;
  top: 60px;
  left: 24px;
  width: 40px;
  height: 40px;
  border: none;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
  z-index: 10;
}

.back-btn:hover {
  background: rgba(255, 255, 255, 0.2);
  transform: scale(1.1);
}

.step-content {
  position: relative;
  z-index: 5;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 100px 24px 40px;
}

.ai-avatar-container {
  position: relative;
  margin-bottom: 40px;
}

.ai-avatar {
  width: 100px;
  height: 100px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  box-shadow: 0 0 40px rgba(6, 182, 212, 0.5);
}

.avatar-face {
  width: 60px;
  height: 40px;
  background: #fff;
  border-radius: 20px;
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

.eyes {
  display: flex;
  gap: 16px;
  margin-bottom: 4px;
}

.eye {
  width: 8px;
  height: 8px;
  background: #333;
  border-radius: 50%;
}

.mouth {
  width: 16px;
  height: 4px;
  background: #333;
  border-radius: 2px;
}

.avatar-headphones {
  position: absolute;
  top: -10px;
  right: -10px;
  font-size: 32px;
  animation: headphoneFloat 3s ease-in-out infinite;
}

@keyframes headphoneFloat {
  0%, 100% { transform: translateY(0) rotate(-10deg); }
  50% { transform: translateY(-5px) rotate(-5deg); }
}

.avatar-glow {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 150px;
  height: 150px;
  background: radial-gradient(
    circle,
    rgba(102, 126, 234, 0.3) 0%,
    transparent 70%
  );
  border-radius: 50%;
  animation: glowPulse 3s ease-in-out infinite;
}

@keyframes glowPulse {
  0%, 100% { opacity: 0.5; transform: translate(-50%, -50%) scale(1); }
  50% { opacity: 1; transform: translate(-50%, -50%) scale(1.1); }
}
</style>
