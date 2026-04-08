<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { useMonitorStore } from '@/stores/monitor'
import { monitorApi } from '@/api'
import { Delete, Refresh, WarningFilled } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'

const monitorStore = useMonitorStore()
const chartRef = ref<HTMLElement>()
let chart: echarts.ECharts | null = null

const loading = ref(false)
const clearingQueue = ref<string | null>(null)

const queues = computed(() => monitorStore.queues)

const totalMessages = computed(() => 
  queues.value.reduce((sum, q) => sum + q.messages, 0)
)

const totalConsumers = computed(() => 
  queues.value.reduce((sum, q) => sum + q.consumers, 0)
)

const warningQueues = computed(() => 
  queues.value.filter(q => q.messages > 100).length
)

function initChart() {
  if (!chartRef.value) return
  
  chart = echarts.init(chartRef.value)
  updateChart()
}

function updateChart() {
  if (!chart) return
  
  const data = queues.value.map(q => ({
    name: q.name,
    value: q.messages
  }))
  
  chart.setOption({
    backgroundColor: 'transparent',
    tooltip: {
      trigger: 'item',
      formatter: '{b}: {c} 条消息'
    },
    series: [{
      type: 'pie',
      radius: ['40%', '70%'],
      center: ['50%', '50%'],
      avoidLabelOverlap: false,
      itemStyle: {
        borderRadius: 8,
        borderColor: 'rgba(26, 32, 44, 0.8)',
        borderWidth: 2
      },
      label: {
        show: true,
        color: '#e2e8f0',
        formatter: '{b}\n{c}条'
      },
      emphasis: {
        label: {
          show: true,
          fontSize: 16,
          fontWeight: 'bold'
        }
      },
      data: data.map((item, index) => ({
        ...item,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: getColor(index, 0.8) },
            { offset: 1, color: getColor(index, 0.4) }
          ])
        }
      }))
    }]
  })
}

function getColor(index: number, alpha: number = 1): string {
  const colors = [
    `rgba(102, 126, 234, ${alpha})`,
    `rgba(118, 75, 162, ${alpha})`,
    `rgba(72, 187, 120, ${alpha})`,
    `rgba(236, 201, 75, ${alpha})`,
    `rgba(245, 101, 101, ${alpha})`
  ]
  return colors[index % colors.length]
}

async function handleClearQueue(queueName: string) {
  try {
    await ElMessageBox.confirm(
      `确定要清空队列 ${queueName} 吗？这将删除队列中的所有消息。`,
      '清空队列',
      {
        confirmButtonText: '确认清空',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    clearingQueue.value = queueName
    await monitorApi.clearQueue(queueName)
    ElMessage.success(`队列 ${queueName} 已清空`)
  } catch (e) {
    if (e !== 'cancel') {
      ElMessage.error('清空失败: ' + (e as Error).message)
    }
  } finally {
    clearingQueue.value = null
  }
}

async function refreshQueues() {
  loading.value = true
  try {
    await monitorApi.getQueues()
    updateChart()
  } finally {
    loading.value = false
  }
}

let resizeObserver: ResizeObserver

onMounted(() => {
  initChart()
  refreshQueues()
  resizeObserver = new ResizeObserver(() => chart?.resize())
  if (chartRef.value) resizeObserver.observe(chartRef.value)
})
</script>

<template>
  <div class="rabbitmq-page">
    <div class="page-header">
      <div class="stats-row">
        <div class="stat-item">
          <span class="stat-value">{{ totalMessages }}</span>
          <span class="stat-label">总消息数</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">{{ totalConsumers }}</span>
          <span class="stat-label">消费者数</span>
        </div>
        <div class="stat-item warning" v-if="warningQueues > 0">
          <el-icon><WarningFilled /></el-icon>
          <span>{{ warningQueues }} 个队列积压</span>
        </div>
      </div>
      <el-button :icon="Refresh" @click="refreshQueues" :loading="loading">
        刷新
      </el-button>
    </div>

    <div class="content-grid">
      <div class="chart-section">
        <h3>消息分布</h3>
        <div ref="chartRef" class="chart-container"></div>
      </div>

      <div class="queues-section">
        <h3>队列列表</h3>
        <div class="queues-list">
          <div 
            v-for="queue in queues" 
            :key="queue.name"
            class="queue-card"
            :class="{ warning: queue.messages > 100, critical: queue.messages > 500 }"
          >
            <div class="queue-header">
              <span class="queue-name">{{ queue.name }}</span>
              <el-tag 
                :type="queue.status === 'normal' ? 'success' : queue.status === 'warning' ? 'warning' : 'danger'"
                size="small"
              >
                {{ queue.status }}
              </el-tag>
            </div>
            
            <div class="queue-stats">
              <div class="stat">
                <span class="label">消息数</span>
                <span class="value">{{ queue.messages.toLocaleString() }}</span>
              </div>
              <div class="stat">
                <span class="label">消费者</span>
                <span class="value">{{ queue.consumers }}</span>
              </div>
              <div class="stat">
                <span class="label">速率</span>
                <span class="value">{{ queue.rate }}/s</span>
              </div>
            </div>

            <div class="queue-progress">
              <el-progress 
                :percentage="Math.min((queue.messages / 500) * 100, 100)" 
                :color="queue.messages > 500 ? '#f56565' : queue.messages > 100 ? '#ecc94b' : '#48bb78'"
                :show-text="false"
                :stroke-width="4"
              />
            </div>

            <div class="queue-actions">
              <el-button 
                size="small" 
                :icon="Delete"
                @click="handleClearQueue(queue.name)"
                :loading="clearingQueue === queue.name"
                :disabled="queue.messages === 0"
                type="danger"
                plain
              >
                清空队列
              </el-button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.rabbitmq-page {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.stats-row {
  display: flex;
  gap: 24px;
  align-items: center;
}

.stat-item {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: #e2e8f0;
}

.stat-label {
  font-size: 13px;
  color: #a0aec0;
}

.stat-item.warning {
  flex-direction: row;
  align-items: center;
  gap: 8px;
  padding: 8px 16px;
  background: rgba(245, 101, 101, 0.2);
  border-radius: 8px;
  color: #f56565;
}

.content-grid {
  display: grid;
  grid-template-columns: 1fr 2fr;
  gap: 24px;
}

.chart-section, .queues-section {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.chart-section h3, .queues-section h3 {
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 500;
}

.chart-container {
  height: 300px;
}

.queues-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  max-height: 500px;
  overflow-y: auto;
}

.queue-card {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  padding: 16px;
  border-left: 3px solid #48bb78;
  transition: all 0.2s;
}

.queue-card.warning {
  border-left-color: #ecc94b;
  background: rgba(236, 201, 75, 0.1);
}

.queue-card.critical {
  border-left-color: #f56565;
  background: rgba(245, 101, 101, 0.1);
}

.queue-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.queue-name {
  font-weight: 500;
  font-family: 'Monaco', monospace;
  font-size: 14px;
}

.queue-stats {
  display: flex;
  gap: 24px;
  margin-bottom: 12px;
}

.queue-stats .stat {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.queue-stats .label {
  font-size: 12px;
  color: #718096;
}

.queue-stats .value {
  font-size: 16px;
  font-weight: 600;
  color: #e2e8f0;
}

.queue-progress {
  margin-bottom: 12px;
}

.queue-actions {
  display: flex;
  justify-content: flex-end;
}
</style>
