<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useMonitorStore } from '@/stores/monitor'
import { 
  Monitor, Share, Service, Message, Coin, Connection, FolderOpened, Grid,
  Refresh, Bell, FullScreen, Moon, Sunny
} from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const monitorStore = useMonitorStore()

const isDark = ref(false)
const isFullscreen = ref(false)
const currentTime = ref(new Date())

const menuItems = [
  { path: '/dashboard', icon: Monitor, title: '系统总览' },
  { path: '/topology', icon: Share, title: '拓扑可视化' },
  { path: '/architecture', icon: Grid, title: '分层架构' },
  { path: '/services', icon: Service, title: '服务监控' },
  { path: '/rabbitmq', icon: Message, title: '消息队列' },
  { path: '/redis', icon: Coin, title: '缓存中心' },
  { path: '/datacenter', icon: FolderOpened, title: '数据中心' },
  { path: '/cicd', icon: Connection, title: 'CI/CD' }
]

function toggleDark() {
  isDark.value = !isDark.value
  document.documentElement.classList.toggle('dark', isDark.value)
}

function toggleFullscreen() {
  if (!document.fullscreenElement) {
    document.documentElement.requestFullscreen()
    isFullscreen.value = true
  } else {
    document.exitFullscreen()
    isFullscreen.value = false
  }
}

function handleRefresh() {
  monitorStore.disconnect()
  monitorStore.connectWebSocket()
}

let timeInterval: ReturnType<typeof setInterval>

onMounted(() => {
  monitorStore.connectWebSocket()
  timeInterval = setInterval(() => {
    currentTime.value = new Date()
  }, 1000)
})

onUnmounted(() => {
  monitorStore.disconnect()
  clearInterval(timeInterval)
})
</script>

<template>
  <div class="admin-layout" :class="{ dark: isDark }">
    <aside class="sidebar">
      <div class="logo">
        <div class="logo-icon">
          <el-icon :size="28"><Monitor /></el-icon>
        </div>
        <div class="logo-text">
          <h1>VibeMusic</h1>
          <span>运维控制中心</span>
        </div>
      </div>
      
      <el-menu
        :default-active="route.path"
        class="sidebar-menu"
        background-color="transparent"
        text-color="#a3aed0"
        active-text-color="#667eea"
        @select="(path: string) => router.push(path)"
      >
        <el-menu-item v-for="item in menuItems" :key="item.path" :index="item.path">
          <el-icon><component :is="item.icon" /></el-icon>
          <span>{{ item.title }}</span>
        </el-menu-item>
      </el-menu>

      <div class="sidebar-footer">
        <div class="status-indicator" :class="{ connected: monitorStore.wsConnected }">
          <span class="dot"></span>
          {{ monitorStore.wsConnected ? '已连接' : '断开' }}
        </div>
      </div>
    </aside>

    <main class="main-content">
      <header class="top-bar">
        <div class="left">
          <h2>{{ menuItems.find(m => m.path === route.path)?.title || '控制台' }}</h2>
          <span class="update-time" v-if="monitorStore.lastUpdate">
            最后更新: {{ monitorStore.lastUpdate.toLocaleTimeString() }}
          </span>
        </div>
        <div class="right">
          <div class="alert-badge" v-if="monitorStore.alertCount > 0">
            <el-badge :value="monitorStore.alertCount" type="danger">
              <el-icon :size="20"><Bell /></el-icon>
            </el-badge>
          </div>
          <el-button-group>
            <el-button :icon="Refresh" @click="handleRefresh" circle />
            <el-button :icon="isDark ? Sunny : Moon" @click="toggleDark" circle />
            <el-button :icon="FullScreen" @click="toggleFullscreen" circle />
          </el-button-group>
          <div class="time-display">
            {{ currentTime.toLocaleString('zh-CN') }}
          </div>
        </div>
      </header>

      <div class="content-area">
        <router-view v-slot="{ Component }">
          <transition name="fade" mode="out-in">
            <component :is="Component" />
          </transition>
        </router-view>
      </div>
    </main>
  </div>
</template>

<style scoped>
.admin-layout {
  display: flex;
  min-height: 100vh;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
  color: #e2e8f0;
}

.sidebar {
  width: 240px;
  background: rgba(26, 32, 44, 0.8);
  backdrop-filter: blur(10px);
  border-right: 1px solid rgba(255, 255, 255, 0.1);
  display: flex;
  flex-direction: column;
}

.logo {
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 12px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.logo-icon {
  width: 48px;
  height: 48px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
}

.logo-text h1 {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  background: linear-gradient(90deg, #667eea, #764ba2);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.logo-text span {
  font-size: 12px;
  color: #a0aec0;
}

.sidebar-menu {
  flex: 1;
  border: none;
  padding: 10px;
}

.sidebar-menu .el-menu-item {
  border-radius: 8px;
  margin-bottom: 4px;
}

.sidebar-menu .el-menu-item:hover {
  background: rgba(102, 126, 234, 0.1) !important;
}

.sidebar-menu .el-menu-item.is-active {
  background: linear-gradient(90deg, rgba(102, 126, 234, 0.2), rgba(118, 75, 162, 0.2)) !important;
  border-left: 3px solid #667eea;
}

.sidebar-footer {
  padding: 16px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.status-indicator {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #a0aec0;
}

.status-indicator .dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #f56565;
  animation: pulse 2s infinite;
}

.status-indicator.connected .dot {
  background: #48bb78;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

.main-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.top-bar {
  height: 64px;
  background: rgba(26, 32, 44, 0.6);
  backdrop-filter: blur(10px);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
}

.top-bar .left {
  display: flex;
  align-items: center;
  gap: 16px;
}

.top-bar h2 {
  margin: 0;
  font-size: 20px;
  font-weight: 500;
}

.update-time {
  font-size: 12px;
  color: #a0aec0;
}

.top-bar .right {
  display: flex;
  align-items: center;
  gap: 16px;
}

.alert-badge {
  cursor: pointer;
}

.time-display {
  font-size: 14px;
  color: #a0aec0;
  font-family: 'Monaco', monospace;
}

.content-area {
  flex: 1;
  padding: 24px;
  overflow-y: auto;
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
