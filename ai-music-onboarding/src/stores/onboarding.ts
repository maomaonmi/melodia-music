import { defineStore } from 'pinia'
import { ref, reactive } from 'vue'
import axios from 'axios'

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8083'

export interface UserOnboardingData {
  gender: string
  age: number
  qualityIssue: boolean | null
  selectedGenres: string[]
  useGenreFeature: boolean | null
  selectedMoods: string[]
  useCopyright: boolean | null
  useVoiceClone: boolean | null
  useCoverSong: boolean | null
  selectedEffects: string[]
  selectedStyles: string[]
  useModelComponents: boolean | null
  useStableAudio: boolean | null
  selectedFeatures: string[]
}

export const useOnboardingStore = defineStore('onboarding', () => {
  // 用户数据
  const userData = reactive<UserOnboardingData>({
    gender: '',
    age: 18,
    qualityIssue: null,
    selectedGenres: [],
    useGenreFeature: null,
    selectedMoods: [],
    useCopyright: null,
    useVoiceClone: null,
    useCoverSong: null,
    selectedEffects: [],
    selectedStyles: [],
    useModelComponents: null,
    useStableAudio: null,
    selectedFeatures: [],
  })

  // 是否已完成引导
  const hasCompletedOnboarding = ref(false)

  // 检查引导状态（从 Redis 获取）
  const checkOnboardingStatus = async (uid?: string): Promise<boolean> => {
    try {
      // 获取用户 ID（从参数或 localStorage）
      const userId = uid || getUserId()
      
      if (!userId) {
        // 未登录用户，检查 localStorage
        const localStatus = localStorage.getItem('onboarding_completed')
        hasCompletedOnboarding.value = localStatus === 'true'
        return hasCompletedOnboarding.value
      }

      // 优先使用 localStorage（后端 API 尚未实现）
      const localStatus = localStorage.getItem(`onboarding_completed_${userId}`)
      hasCompletedOnboarding.value = localStatus === 'true'
      
      if (hasCompletedOnboarding.value) {
        // 加载本地存储的用户数据
        const savedData = localStorage.getItem(`onboarding_data_${userId}`)
        if (savedData) {
          try {
            Object.assign(userData, JSON.parse(savedData))
          } catch (e) {
            console.error('解析本地数据失败:', e)
          }
        }
      }
      
      // TODO: 后端 API 实现后再启用
      // const response = await axios.get(`${API_BASE_URL}/api/onboarding/status`, {
      //   params: { userId }
      // })
      // ...

      return hasCompletedOnboarding.value
    } catch (error) {
      console.warn('检查引导状态失败，使用本地存储:', error)
      // 出错时检查 localStorage 作为备用
      const localStatus = localStorage.getItem('onboarding_completed')
      hasCompletedOnboarding.value = localStatus === 'true'
      return hasCompletedOnboarding.value
    }
  }

  // 保存步骤数据
  const saveStepData = async (step: number, data: Partial<UserOnboardingData>) => {
    try {
      // 更新本地数据
      Object.assign(userData, data)

      const userId = getUserId()
      
      // TODO: 后端 API 实现后再启用
      // if (userId) {
      //   await axios.post(`${API_BASE_URL}/api/onboarding/step`, {
      //     userId,
      //     step,
      //     data
      //   })
      // }

      // 保存到 localStorage
      if (userId) {
        localStorage.setItem(`onboarding_data_${userId}`, JSON.stringify(userData))
      }
      localStorage.setItem('onboarding_data', JSON.stringify(userData))
    } catch (error) {
      console.warn('保存步骤数据失败，使用本地存储:', error)
      // 出错时保存到 localStorage
      const userId = getUserId()
      if (userId) {
        localStorage.setItem(`onboarding_data_${userId}`, JSON.stringify(userData))
      }
      localStorage.setItem('onboarding_data', JSON.stringify(userData))
    }
  }

  // 保存所有数据
  const saveAllData = async (data: UserOnboardingData) => {
    try {
      Object.assign(userData, data)

      const userId = getUserId()
      
      // TODO: 后端 API 实现后再启用
      // if (userId) {
      //   await axios.post(`${API_BASE_URL}/api/onboarding/complete`, {
      //     userId,
      //     data
      //   })
      // }

      // 保存到 localStorage
      if (userId) {
        localStorage.setItem(`onboarding_data_${userId}`, JSON.stringify(userData))
        localStorage.setItem(`onboarding_completed_${userId}`, 'true')
      }
      localStorage.setItem('onboarding_data', JSON.stringify(userData))
      localStorage.setItem('onboarding_completed', 'true')
    } catch (error) {
      console.warn('保存数据失败，使用本地存储:', error)
      const userId = getUserId()
      if (userId) {
        localStorage.setItem(`onboarding_data_${userId}`, JSON.stringify(userData))
        localStorage.setItem(`onboarding_completed_${userId}`, 'true')
      }
      localStorage.setItem('onboarding_data', JSON.stringify(userData))
      localStorage.setItem('onboarding_completed', 'true')
    }
  }

  // 标记引导完成
  const markOnboardingComplete = async (skipped: boolean = false) => {
    try {
      hasCompletedOnboarding.value = true

      const userId = getUserId()
      
      // TODO: 后端 API 实现后再启用
      // if (userId) {
      //   await axios.post(`${API_BASE_URL}/api/onboarding/mark-complete`, {
      //     userId,
      //     skipped,
      //     completedAt: new Date().toISOString()
      //   })
      // }

      // 保存到 localStorage
      if (userId) {
        localStorage.setItem(`onboarding_completed_${userId}`, 'true')
        localStorage.setItem(`onboarding_skipped_${userId}`, skipped ? 'true' : 'false')
      }
      localStorage.setItem('onboarding_completed', 'true')
      localStorage.setItem('onboarding_skipped', skipped ? 'true' : 'false')
    } catch (error) {
      console.warn('标记完成失败，使用本地存储:', error)
      const userId = getUserId()
      if (userId) {
        localStorage.setItem(`onboarding_completed_${userId}`, 'true')
        localStorage.setItem(`onboarding_skipped_${userId}`, skipped ? 'true' : 'false')
      }
      localStorage.setItem('onboarding_completed', 'true')
      localStorage.setItem('onboarding_skipped', skipped ? 'true' : 'false')
    }
  }

  // 重置引导状态（用于测试）
  const resetOnboarding = async () => {
    try {
      hasCompletedOnboarding.value = false

      const userId = getUserId()
      
      if (userId) {
        await axios.post(`${API_BASE_URL}/api/onboarding/reset`, {
          userId
        })
      }

      // 清除 localStorage
      localStorage.removeItem('onboarding_completed')
      localStorage.removeItem('onboarding_skipped')
      localStorage.removeItem('onboarding_data')

      // 重置数据
      Object.assign(userData, {
        gender: '',
        age: 18,
        qualityIssue: null,
        selectedGenres: [],
        useGenreFeature: null,
        selectedMoods: [],
        useCopyright: null,
        useVoiceClone: null,
      })
    } catch (error) {
      console.error('重置失败:', error)
    }
  }

  // 获取用户ID
  const getUserId = (): string | null => {
    // 优先从 URL 参数获取
    const urlParams = new URLSearchParams(window.location.search)
    const uidFromUrl = urlParams.get('uid') || urlParams.get('userId')
    if (uidFromUrl) return uidFromUrl

    // 从 localStorage 获取
    const userInfoStr = localStorage.getItem('netease_user_info')
    if (userInfoStr) {
      try {
        const userInfo = JSON.parse(userInfoStr)
        return userInfo.userId || userInfo.id || userInfo.uid
      } catch (e) {
        console.error('解析用户信息失败:', e)
      }
    }

    return null
  }

  return {
    userData,
    hasCompletedOnboarding,
    checkOnboardingStatus,
    saveStepData,
    saveAllData,
    markOnboardingComplete,
    resetOnboarding,
    getUserId
  }
})
