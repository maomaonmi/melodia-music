<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { useMonitorStore } from '@/stores/monitor'
import { monitorApi } from '@/api'
import { Delete, Refresh, Search } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'

const monitorStore = useMonitorStore()
const memoryChartRef = ref<HTMLElement>()
const hitRateChartRef = ref<HTMLElement>()
let memoryChart: echarts.ECharts | null = null
let hitRateChart: echarts.ECharts | null = null

const loading = ref(false)
const clearingCache = ref(false)
const searchPattern = ref('*')
const hotKeys = ref<{ key: string; count: number }[]>([])

const redisInfo = computed(() => monitorStore.redisInfo)

const memoryUsagePercent = computed(() => {
  if (!redisInfo.value) return 0
  return Math.round((redisInfo.value.usedMemory / redisInfo.value.totalMemory) * 100)
})

const hitRate = computed(() => {
  if (!redisInfo.value) return 0
  const total = redisInfo.value.hits + redisInfo.value.misses
  if (total === 0) return 0
  return Math.round((redisInfo.value.hits / total) * 100)
})

function initCharts() {
  if (memoryChartRef.value) {
    memoryChart = echarts.init(memoryChartRef.value)
    memoryChart.setOption({
      series: [{
        type: 'gauge',
        startAngle: 200,
        endAngle: -20,
        min: 0,
        max: 100,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
            { offset: 0, color: '#48bb78' },
            { offset: 0.7, color: '#ecc94b' },
            { offset: 1, color: '#f56565' }
          ])
        },
        progress: { show: true, width: 20 },
        pointer: { show: false },
        axisLine: { lineStyle: { width: 20, color: [[1, 'rgba(255,255,255,0.1)']] } },
        axisTick: { show: false },
        splitLine: { show: false },
        axisLabel: { show: false },
        title: { show: false },
        detail: {
          valueAnimation: true,
          fontSize: 32,
          fontWeight: 'bold',
          color: '#e2e8f0',
          formatter: '{value}%'
        },
        data: [{ value: memoryUsagePercent.value }]
      }]
    })
  }

  if (hitRateChartRef.value) {
    hitRateChart = echarts.init(hitRateChartRef.value)
    hitRateChart.setOption({
      series: [{
        type: 'gauge',
        startAngle: 200,
        endAngle: -20,
        min: 0,
        max: 100,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
            { offset: 0, color: '#667eea' },
            { offset: 1, color: '#764ba2' }
          ])
        },
        progress: { show: true, width: 20 },
        pointer: { show: false },
        axisLine: { lineStyle: { width: 20, color: [[1, 'rgba(255,255,255,0.1)']] } },
        axisTick: { show: false },
        splitLine: { show: false },
        axisLabel: { show: false },
        title: { show: false },
        detail: {
          valueAnimation: true,
          fontSize: 32,
          fontWeight: 'bold',
          color: '#e2e8f0',
          formatter: '{value}%'
        },
        data: [{ value: hitRate.value }]
      }]
    })
  }
}

function updateCharts() {
  memoryChart?.setOption({
    series: [{ data: [{ value: memoryUsagePercent.value }] }]
  })
  hitRateChart?.setOption({
    series: [{ data: [{ value: hitRate.value }] }]
  })
}

async function handleClearCache() {
  try {
    await ElMessageBox.confirm(
      `确定要清空匹配 "${searchPattern.value}" 的缓存吗？此操作不可恢复。`,
      '清空缓存',
      {
        confirmButtonText: '确认清空',
        cancelButtonText: '取消',
        type: 'warning',
        inputPlaceholder: '输入 key 模式',
        inputValue: searchPattern.value
      }
    )
    
    clearingCache.value = true
    await monitorApi.clearRedisCache(searchPattern.value)
    ElMessage.success('缓存已清空')
  } catch (e) {
    if (e !== 'cancel') {
      ElMessage.error('清空失败: ' + (e as Error).message)
    }
  } finally {
    clearingCache.value = false
  }
}

async function refreshRedis() {
  loading.value = true
  try {
    await monitorApi.getRedisInfo()
    updateCharts()
  } finally {
    loading.value = false
  }
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB'
  if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(2) + ' MB'
  return (bytes / (1024 * 1024 * 1024)).toFixed(2) + ' GB'
}

let resizeObserver: ResizeObserver

onMounted(() => {
  initCharts()
  refreshRedis()
  
  hotKeys.value = [
    { key: 'user:session:*', count: 1234 },
    { key: 'playlist:cache:*', count: 856 },
    { key: 'melody:*', count: 432 },
    { key: 'task:status:*', count: 128 },
    { key: 'api:response:*', count: 64 }
  ]
  
  resizeObserver = new ResizeObserver(() => {
    memoryChart?.resize()
    hitRateChart?.resize()
  })
  if (memoryChartRef.value) resizeObserver.observe(memoryChartRef.value)
  if (hitRateChartRef.value) resizeObserver.observe(hitRateChartRef.value)
})
</script>

<template>
  <div class="redis-page">
    <div class="page-header">
      <div class="header-info" v-if="redisInfo">
        <el-tag type="info">Redis {{ redisInfo.version }}</el-tag>
        <span class="uptime">运行时间: {{ Math.floor(redisInfo.uptime / 3600) }} 小时</span>
      </div>
      <el-button :icon="Refresh" @click="refreshRedis" :loading="loading">
        刷新
      </el-button>
    </div>

    <div class="stats-grid">
      <div class="stat-card">
        <span class="stat-value">{{ redisInfo?.connectedClients || 0 }}</span>
        <span class="stat-label">连接数</span>
      </div>
      <div class="stat-card">
        <span class="stat-value">{{ formatBytes(redisInfo?.usedMemory || 0) }}</span>
        <span class="stat-label">已用内存</span>
      </div>
      <div class="stat-card">
        <span class="stat-value">{{ redisInfo?.keysCount?.toLocaleString() || 0 }}</span>
        <span class="stat-label">Key 数量</span>
      </div>
      <div class="stat-card">
        <span class="stat-value">{{ redisInfo?.opsPerSec?.toLocaleString() || 0 }}</span>
        <span class="stat-label">操作/秒</span>
      </div>
    </div>

    <div class="charts-row">
      <div class="chart-card">
        <h3>内存使用率</h3>
        <div ref="memoryChartRef" class="chart-container"></div>
        <div class="chart-detail">
          {{ formatBytes(redisInfo?.usedMemory || 0) }} / {{ formatBytes(redisInfo?.totalMemory || 0) }}
        </div>
      </div>
      <div class="chart-card">
        <h3>缓存命中率</h3>
        <div ref="hitRateChartRef" class="chart-container"></div>
        <div class="chart-detail">
          命中: {{ redisInfo?.hits?.toLocaleString() || 0 }} | 未命中: {{ redisInfo?.misses?.toLocaleString() || 0 }}
        </div>
      </div>
    </div>

    <div class="content-grid">
      <div class="hot-keys-section">
        <h3>热点 Key</h3>
        <div class="hot-keys-list">
          <div v-for="(item, index) in hotKeys" :key="item.key" class="hot-key-item">
            <span class="rank">{{ index + 1 }}</span>
            <span class="key-name">{{ item.key }}</span>
            <span class="key-count">{{ item.count.toLocaleString() }} 次</span>
          </div>
        </div>
      </div>

      <div class="actions-section">
        <h3>缓存管理</h3>
        <div class="action-form">
          <el-input 
            v-model="searchPattern" 
            placeholder="输入 Key 模式 (如: user:*)"
            :prefix-icon="Search"
          />
          <el-button 
            type="danger" 
            :icon="Delete"
            @click="handleClearCache"
            :loading="clearingCache"
          >
            清空匹配缓存
          </el-button>
        </div>
        <div class="warning-text">
          <el-icon><Search /></el-icon>
          <span>支持通配符: * 匹配任意字符, ? 匹配单个字符</span>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.redis-page {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-info {
  display: flex;
  align-items: center;
  gap: 16px;
}

.uptime {
  color: #a0aec0;
  font-size: 14px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
}

.stat-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 12px;
  padding: 20px;
  text-align: center;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.stat-value {
  display: block;
  font-size: 28px;
  font-weight: 700;
  color: #e2e8f0;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 14px;
  color: #a0aec0;
}

.charts-row {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 20px;
}

.chart-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  text-align: center;
}

.chart-card h3 {
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 500;
}

.chart-container {
  height: 180px;
}

.chart-detail {
  margin-top: 12px;
  font-size: 14px;
  color: #a0aec0;
}

.content-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

.hot-keys-section, .actions-section {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.hot-keys-section h3, .actions-section h3 {
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 500;
}

.hot-keys-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.hot-key-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
}

.hot-key-item .rank {
  width: 24px;
  height: 24px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 600;
  color: white;
}

.hot-key-item .key-name {
  flex: 1;
  font-family: 'Monaco', monospace;
  font-size: 13px;
  color: #e2e8f0;
}

.hot-key-item .key-count {
  font-size: 13px;
  color: #a0aec0;
}

.action-form {
  display: flex;
  gap: 12px;
  margin-bottom: 12px;
}

.action-form .el-input {
  flex: 1;
}

.warning-text {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #718096;
}
</style>
