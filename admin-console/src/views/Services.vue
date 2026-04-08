<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useMonitorStore } from '@/stores/monitor'
import { monitorApi } from '@/api'
import { RefreshRight, VideoPlay, WarningFilled } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { NodeStatus } from '@/types'

const monitorStore = useMonitorStore()
const loading = ref(false)
const restartingNode = ref<string | null>(null)

const services = computed(() => {
  return monitorStore.nodes.map(node => ({
    ...node,
    uptimeFormatted: formatUptime(node.uptime || 0),
    lastHeartbeatFormatted: formatTime(node.lastHeartbeat)
  }))
})

const healthyCount = computed(() => 
  monitorStore.nodes.filter(n => n.status === 'healthy').length
)

const warningCount = computed(() => 
  monitorStore.nodes.filter(n => n.status === 'warning').length
)

const errorCount = computed(() => 
  monitorStore.nodes.filter(n => n.status === 'error').length
)

function formatUptime(seconds: number): string {
  const days = Math.floor(seconds / 86400)
  const hours = Math.floor((seconds % 86400) / 3600)
  const mins = Math.floor((seconds % 3600) / 60)
  if (days > 0) return `${days}d ${hours}h`
  if (hours > 0) return `${hours}h ${mins}m`
  return `${mins}m`
}

function formatTime(timestamp: number): string {
  return new Date(timestamp).toLocaleTimeString('zh-CN')
}

async function handleRestart(node: NodeStatus) {
  try {
    await ElMessageBox.confirm(
      `确定要重启服务 ${node.name} 吗？这可能会导致短暂的服务中断。`,
      '重启确认',
      {
        confirmButtonText: '确认重启',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    restartingNode.value = node.id
    await monitorApi.restartNode(node.id)
    ElMessage.success(`服务 ${node.name} 重启指令已发送`)
  } catch (e) {
    if (e !== 'cancel') {
      ElMessage.error('重启失败: ' + (e as Error).message)
    }
  } finally {
    restartingNode.value = null
  }
}

async function refreshServices() {
  loading.value = true
  try {
    await monitorApi.getNodes()
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  refreshServices()
})
</script>

<template>
  <div class="services-page">
    <div class="page-header">
      <div class="summary-cards">
        <div class="summary-card healthy">
          <span class="count">{{ healthyCount }}</span>
          <span class="label">健康</span>
        </div>
        <div class="summary-card warning">
          <span class="count">{{ warningCount }}</span>
          <span class="label">警告</span>
        </div>
        <div class="summary-card error">
          <span class="count">{{ errorCount }}</span>
          <span class="label">异常</span>
        </div>
      </div>
      <el-button 
        :icon="RefreshRight" 
        @click="refreshServices"
        :loading="loading"
      >
        刷新状态
      </el-button>
    </div>

    <div class="services-grid">
      <div 
        v-for="service in services" 
        :key="service.id"
        class="service-card"
        :class="service.status"
      >
        <div class="service-header">
          <div class="service-title">
            <span class="status-indicator"></span>
            <h3>{{ service.name }}</h3>
          </div>
          <el-tag 
            :type="service.status === 'healthy' ? 'success' : service.status === 'warning' ? 'warning' : 'danger'"
            size="small"
          >
            {{ service.status.toUpperCase() }}
          </el-tag>
        </div>
        
        <div class="service-info">
          <div class="info-row">
            <span class="label">类型</span>
            <span class="value">{{ service.type.toUpperCase() }}</span>
          </div>
          <div class="info-row">
            <span class="label">地址</span>
            <span class="value">{{ service.host }}:{{ service.port }}</span>
          </div>
          <div class="info-row">
            <span class="label">运行时间</span>
            <span class="value">{{ service.uptimeFormatted }}</span>
          </div>
          <div class="info-row">
            <span class="label">最后心跳</span>
            <span class="value">{{ service.lastHeartbeatFormatted }}</span>
          </div>
        </div>

        <div class="service-metrics" v-if="service.cpu || service.memory || service.gpu">
          <div class="metric" v-if="service.cpu">
            <span class="metric-label">CPU</span>
            <el-progress 
              :percentage="service.cpu" 
              :color="getProgressColor(service.cpu)"
              :stroke-width="8"
            />
          </div>
          <div class="metric" v-if="service.memory">
            <span class="metric-label">内存</span>
            <el-progress 
              :percentage="service.memory" 
              :color="getProgressColor(service.memory)"
              :stroke-width="8"
            />
          </div>
          <div class="metric" v-if="service.gpu">
            <span class="metric-label">GPU</span>
            <el-progress 
              :percentage="service.gpu" 
              :color="getProgressColor(service.gpu)"
              :stroke-width="8"
            />
          </div>
        </div>

        <div class="service-actions">
          <el-button 
            size="small" 
            :icon="VideoPlay"
            @click="handleRestart(service)"
            :loading="restartingNode === service.id"
            :disabled="service.status === 'offline'"
          >
            重启服务
          </el-button>
        </div>
      </div>
    </div>
  </div>
</template>

<script lang="ts">
function getProgressColor(value: number): string {
  if (value < 60) return '#48bb78'
  if (value < 80) return '#ecc94b'
  return '#f56565'
}
</script>

<style scoped>
.services-page {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.summary-cards {
  display: flex;
  gap: 16px;
}

.summary-card {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 16px 32px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  min-width: 100px;
}

.summary-card .count {
  font-size: 32px;
  font-weight: 700;
}

.summary-card .label {
  font-size: 14px;
  color: #a0aec0;
}

.summary-card.healthy .count { color: #48bb78; }
.summary-card.warning .count { color: #ecc94b; }
.summary-card.error .count { color: #f56565; }

.services-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
  gap: 20px;
}

.service-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-top: 3px solid;
  transition: transform 0.2s, box-shadow 0.2s;
}

.service-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
}

.service-card.healthy { border-top-color: #48bb78; }
.service-card.warning { border-top-color: #ecc94b; }
.service-card.error { border-top-color: #f56565; }
.service-card.offline { border-top-color: #718096; }

.service-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.service-title {
  display: flex;
  align-items: center;
  gap: 12px;
}

.service-title h3 {
  margin: 0;
  font-size: 18px;
  font-weight: 500;
}

.status-indicator {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  animation: pulse 2s infinite;
}

.service-card.healthy .status-indicator { background: #48bb78; }
.service-card.warning .status-indicator { background: #ecc94b; }
.service-card.error .status-indicator { background: #f56565; }
.service-card.offline .status-indicator { background: #718096; }

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

.service-info {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin-bottom: 16px;
}

.info-row {
  display: flex;
  justify-content: space-between;
  font-size: 14px;
}

.info-row .label {
  color: #718096;
}

.info-row .value {
  color: #e2e8f0;
  font-family: 'Monaco', monospace;
}

.service-metrics {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 16px;
  padding-top: 16px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.metric {
  display: flex;
  align-items: center;
  gap: 12px;
}

.metric-label {
  width: 40px;
  font-size: 12px;
  color: #a0aec0;
}

.metric .el-progress {
  flex: 1;
}

.service-actions {
  display: flex;
  justify-content: flex-end;
}
</style>
