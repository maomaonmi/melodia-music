<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed, watch } from 'vue'
import * as echarts from 'echarts'
import { useMonitorStore } from '@/stores/monitor'
import { Cpu, Timer, User, VideoPlay } from '@element-plus/icons-vue'

const monitorStore = useMonitorStore()

const cpuChart = ref<echarts.ECharts | null>(null)
const memoryChart = ref<echarts.ECharts | null>(null)
const networkChart = ref<echarts.ECharts | null>(null)

const cpuChartEl = ref<HTMLElement>()
const memoryChartEl = ref<HTMLElement>()
const networkChartEl = ref<HTMLElement>()

const stats = computed(() => {
  const status = monitorStore.systemStatus
  if (!status) {
    return {
      onlineUsers: 156,
      aiTasks: 2,
      cpuUsage: 35,
      memoryUsage: 48,
      totalRequests: 52341,
      activeConnections: 23
    }
  }
  return {
    onlineUsers: status.onlineUsers || 0,
    aiTasks: status.aiTasksRunning || 0,
    cpuUsage: status.cpuUsage || 0,
    memoryUsage: status.memoryUsage || 0,
    totalRequests: status.totalRequests || 0,
    activeConnections: status.activeConnections || 0
  }
})

const healthyNodes = computed(() => {
  return monitorStore.nodes.filter(n => n.status === 'healthy').length
})

const totalNodes = computed(() => monitorStore.nodes.length)

function initCharts() {
  if (cpuChartEl.value) {
    cpuChart.value = echarts.init(cpuChartEl.value)
    updateCpuChart()
  }

  if (memoryChartEl.value) {
    memoryChart.value = echarts.init(memoryChartEl.value)
    updateMemoryChart()
  }

  if (networkChartEl.value) {
    networkChart.value = echarts.init(networkChartEl.value)
    updateNetworkChart()
  }
}

function updateCpuChart() {
  if (!cpuChart.value) return
  cpuChart.value.setOption({
    series: [{
      type: 'gauge',
      startAngle: 200,
      endAngle: -20,
      min: 0,
      max: 100,
      splitNumber: 10,
      itemStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
          { offset: 0, color: '#48bb78' },
          { offset: 0.5, color: '#ecc94b' },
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
      data: [{ value: stats.value.cpuUsage }]
    }]
  })
}

function updateMemoryChart() {
  if (!memoryChart.value) return
  memoryChart.value.setOption({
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
      data: [{ value: stats.value.memoryUsage }]
    }]
  })
}

function updateNetworkChart() {
  if (!networkChart.value) return
  networkChart.value.setOption({
    tooltip: { trigger: 'axis' },
    grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
    xAxis: {
      type: 'category',
      boundaryGap: false,
      data: ['00:00', '04:00', '08:00', '12:00', '16:00', '20:00', '24:00'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: '#a0aec0' }
    },
    yAxis: {
      type: 'value',
      axisLine: { show: false },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } },
      axisLabel: { color: '#a0aec0' }
    },
    series: [
      {
        name: '请求量',
        type: 'line',
        smooth: true,
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(102, 126, 234, 0.5)' },
            { offset: 1, color: 'rgba(102, 126, 234, 0.05)' }
          ])
        },
        lineStyle: { color: '#667eea', width: 2 },
        itemStyle: { color: '#667eea' },
        data: [820, 932, 901, 1234, 1890, 1530, 1320]
      }
    ]
  })
}

watch(() => stats.value, () => {
  updateCpuChart()
  updateMemoryChart()
}, { deep: true })

let resizeObserver: ResizeObserver

onMounted(() => {
  initCharts()
  resizeObserver = new ResizeObserver(() => {
    cpuChart.value?.resize()
    memoryChart.value?.resize()
    networkChart.value?.resize()
  })
  if (cpuChartEl.value) resizeObserver.observe(cpuChartEl.value)
  if (memoryChartEl.value) resizeObserver.observe(memoryChartEl.value)
  if (networkChartEl.value) resizeObserver.observe(networkChartEl.value)
})

onUnmounted(() => {
  cpuChart.value?.dispose()
  memoryChart.value?.dispose()
  networkChart.value?.dispose()
  resizeObserver?.disconnect()
})
</script>

<template>
  <div class="dashboard">
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #48bb78, #38a169)">
          <el-icon :size="24"><User /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.onlineUsers }}</span>
          <span class="stat-label">在线用户</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #667eea, #764ba2)">
          <el-icon :size="24"><VideoPlay /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.aiTasks }}</span>
          <span class="stat-label">AI任务运行</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #ed8936, #dd6b20)">
          <el-icon :size="24"><Cpu /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ healthyNodes }}/{{ totalNodes || 4 }}</span>
          <span class="stat-label">健康节点</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #38b2ac, #319795)">
          <el-icon :size="24"><Timer /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.totalRequests.toLocaleString() }}</span>
          <span class="stat-label">总请求数</span>
        </div>
      </div>
    </div>

    <div class="charts-row">
      <div class="chart-card">
        <h3>CPU 使用率</h3>
        <div ref="cpuChartEl" class="chart-container"></div>
      </div>
      <div class="chart-card">
        <h3>内存使用率</h3>
        <div ref="memoryChartEl" class="chart-container"></div>
      </div>
      <div class="chart-card wide">
        <h3>网络流量趋势</h3>
        <div ref="networkChartEl" class="chart-container"></div>
      </div>
    </div>

    <div class="nodes-grid">
      <div class="section-header">
        <h3>节点状态</h3>
        <el-tag :type="monitorStore.isHealthy ? 'success' : 'danger'">
          {{ monitorStore.isHealthy ? '系统正常' : '存在异常' }}
        </el-tag>
      </div>
      <div class="nodes-list">
        <div 
          v-for="node in monitorStore.nodes" 
          :key="node.id" 
          class="node-card"
          :class="node.status"
        >
          <div class="node-header">
            <span class="node-name">{{ node.name }}</span>
            <el-tag 
              :type="node.status === 'healthy' ? 'success' : node.status === 'warning' ? 'warning' : 'danger'"
              size="small"
            >
              {{ node.status }}
            </el-tag>
          </div>
          <div class="node-details">
            <span>{{ node.host }}:{{ node.port }}</span>
            <span v-if="node.cpu">CPU: {{ node.cpu }}%</span>
            <span v-if="node.memory">内存: {{ node.memory }}%</span>
            <span v-if="node.gpu">GPU: {{ node.gpu }}%</span>
            <span v-if="node.connections">连接: {{ node.connections }}</span>
            <span v-if="node.queries">查询: {{ node.queries }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.dashboard {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
}

.stat-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  transition: transform 0.2s, box-shadow 0.2s;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
}

.stat-info {
  display: flex;
  flex-direction: column;
}

.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: #e2e8f0;
}

.stat-label {
  font-size: 14px;
  color: #a0aec0;
}

.charts-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 20px;
}

.chart-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.chart-card h3 {
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 500;
  color: #e2e8f0;
}

.chart-card.wide {
  grid-column: span 1;
}

.chart-container {
  height: 200px;
}

.nodes-grid {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.section-header h3 {
  margin: 0;
  font-size: 16px;
  font-weight: 500;
}

.nodes-list {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 12px;
}

.node-card {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  padding: 16px;
  border-left: 3px solid;
  transition: background 0.2s;
}

.node-card.healthy { border-left-color: #48bb78; }
.node-card.warning { border-left-color: #ecc94b; }
.node-card.error { border-left-color: #f56565; }
.node-card.offline { border-left-color: #718096; }

.node-card:hover {
  background: rgba(255, 255, 255, 0.08);
}

.node-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.node-name {
  font-weight: 500;
  color: #e2e8f0;
}

.node-details {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  font-size: 13px;
  color: #a0aec0;
}
</style>
