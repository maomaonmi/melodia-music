<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { useMonitorStore } from '@/stores/monitor'
import { FolderOpened, User, Headset, List, VideoPlay, Refresh } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'

const monitorStore = useMonitorStore()

const tableChartRef = ref<HTMLElement>()
const growthChartRef = ref<HTMLElement>()
let tableChart: echarts.ECharts | null = null
let growthChart: echarts.ECharts | null = null

const dbStats = computed(() => monitorStore.dbStats)

const defaultDbStats = {
  connected: true,
  version: '8.0.28',
  database: 'netease_music_db',
  host: 'localhost:3306',
  tables: {
    users: { count: 156, size: '2.3 MB', lastUpdate: Date.now() },
    songs: { count: 4521, size: '12.5 MB', lastUpdate: Date.now() },
    playlists: { count: 89, size: '1.2 MB', lastUpdate: Date.now() },
    albums: { count: 342, size: '3.8 MB', lastUpdate: Date.now() },
    artists: { count: 128, size: '1.5 MB', lastUpdate: Date.now() },
    comments: { count: 2341, size: '4.2 MB', lastUpdate: Date.now() },
    play_history: { count: 15678, size: '8.9 MB', lastUpdate: Date.now() },
    artist_collections: { count: 234, size: '0.5 MB', lastUpdate: Date.now() },
    mv_collections: { count: 56, size: '0.3 MB', lastUpdate: Date.now() },
    playlist_tracks: { count: 892, size: '1.1 MB', lastUpdate: Date.now() },
    search_history: { count: 456, size: '0.2 MB', lastUpdate: Date.now() }
  },
  connections: 12,
  queries: 52341,
  slowQueries: 3,
  uptime: 86400,
  bytesReceived: 1073741824,
  bytesSent: 2147483648
}

const stats = computed(() => dbStats.value || defaultDbStats)

const tableList = computed(() => {
  const tables = stats.value.tables
  return Object.entries(tables).map(([name, data]) => ({
    name,
    ...data
  })).sort((a, b) => b.count - a.count)
})

const totalRecords = computed(() => {
  return tableList.value.reduce((sum, t) => sum + t.count, 0)
})

function initCharts() {
  if (tableChartRef.value) {
    tableChart = echarts.init(tableChartRef.value)
    updateTableChart()
  }
  
  if (growthChartRef.value) {
    growthChart = echarts.init(growthChartRef.value)
    updateGrowthChart()
  }
}

function updateTableChart() {
  if (!tableChart) return
  
  const data = tableList.value.slice(0, 8).map(t => ({
    name: t.name,
    value: t.count
  }))
  
  tableChart.setOption({
    backgroundColor: 'transparent',
    tooltip: {
      trigger: 'item',
      formatter: '{b}: {c} ({d}%)'
    },
    legend: {
      orient: 'vertical',
      right: 10,
      top: 'center',
      textStyle: { color: '#a0aec0', fontSize: 11 }
    },
    series: [{
      type: 'pie',
      radius: ['40%', '70%'],
      center: ['35%', '50%'],
      avoidLabelOverlap: false,
      itemStyle: {
        borderRadius: 6,
        borderColor: '#1a202c',
        borderWidth: 2
      },
      label: { show: false },
      emphasis: {
        label: {
          show: true,
          fontSize: 14,
          fontWeight: 'bold',
          color: '#e2e8f0'
        }
      },
      labelLine: { show: false },
      data: data.map((d, i) => ({
        ...d,
        itemStyle: {
          color: ['#667eea', '#48bb78', '#ed8936', '#f56565', '#38b2ac', '#9f7aea', '#ecc94b', '#fc8181'][i]
        }
      }))
    }]
  })
}

function updateGrowthChart() {
  if (!growthChart) return
  
  const now = Date.now()
  const hours = Array.from({ length: 24 }, (_, i) => {
    const h = new Date(now - (23 - i) * 3600000).getHours()
    return `${h}:00`
  })
  
  growthChart.setOption({
    backgroundColor: 'transparent',
    tooltip: { trigger: 'axis' },
    legend: {
      data: ['新增歌曲', '播放次数', '新用户'],
      textStyle: { color: '#a0aec0' },
      top: 0
    },
    grid: { left: '3%', right: '4%', bottom: '3%', top: '15%', containLabel: true },
    xAxis: {
      type: 'category',
      boundaryGap: false,
      data: hours,
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: '#a0aec0', fontSize: 10 }
    },
    yAxis: {
      type: 'value',
      axisLine: { show: false },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } },
      axisLabel: { color: '#a0aec0' }
    },
    series: [
      {
        name: '新增歌曲',
        type: 'line',
        smooth: true,
        data: Array.from({ length: 24 }, () => Math.floor(Math.random() * 50 + 10)),
        lineStyle: { color: '#667eea', width: 2 },
        itemStyle: { color: '#667eea' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(102, 126, 234, 0.3)' },
            { offset: 1, color: 'rgba(102, 126, 234, 0.05)' }
          ])
        }
      },
      {
        name: '播放次数',
        type: 'line',
        smooth: true,
        data: Array.from({ length: 24 }, () => Math.floor(Math.random() * 500 + 100)),
        lineStyle: { color: '#48bb78', width: 2 },
        itemStyle: { color: '#48bb78' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(72, 187, 120, 0.3)' },
            { offset: 1, color: 'rgba(72, 187, 120, 0.05)' }
          ])
        }
      },
      {
        name: '新用户',
        type: 'line',
        smooth: true,
        data: Array.from({ length: 24 }, () => Math.floor(Math.random() * 20 + 5)),
        lineStyle: { color: '#ed8936', width: 2 },
        itemStyle: { color: '#ed8936' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(237, 137, 54, 0.3)' },
            { offset: 1, color: 'rgba(237, 137, 54, 0.05)' }
          ])
        }
      }
    ]
  })
}

function formatSize(bytes: number): string {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB'
  if (bytes < 1024 * 1024 * 1024) return (bytes / 1024 / 1024).toFixed(1) + ' MB'
  return (bytes / 1024 / 1024 / 1024).toFixed(2) + ' GB'
}

function formatUptime(seconds: number): string {
  const days = Math.floor(seconds / 86400)
  const hours = Math.floor((seconds % 86400) / 3600)
  const mins = Math.floor((seconds % 3600) / 60)
  return `${days}天 ${hours}时 ${mins}分`
}

function refreshData() {
  ElMessage.success('数据已刷新')
}

let resizeObserver: ResizeObserver

onMounted(() => {
  initCharts()
  resizeObserver = new ResizeObserver(() => {
    tableChart?.resize()
    growthChart?.resize()
  })
  if (tableChartRef.value) resizeObserver.observe(tableChartRef.value)
  if (growthChartRef.value) resizeObserver.observe(growthChartRef.value)
})
</script>

<template>
  <div class="data-center">
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #667eea, #764ba2)">
          <el-icon :size="24"><FolderOpened /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ totalRecords.toLocaleString() }}</span>
          <span class="stat-label">总记录数</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #48bb78, #38a169)">
          <el-icon :size="24"><Headset /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.tables.songs?.count?.toLocaleString() || 0 }}</span>
          <span class="stat-label">歌曲数量</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #ed8936, #dd6b20)">
          <el-icon :size="24"><User /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.tables.users?.count?.toLocaleString() || 0 }}</span>
          <span class="stat-label">用户数量</span>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg, #38b2ac, #319795)">
          <el-icon :size="24"><List /></el-icon>
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ stats.tables.playlists?.count || 0 }}</span>
          <span class="stat-label">歌单数量</span>
        </div>
      </div>
    </div>

    <div class="db-info-bar">
      <div class="info-item">
        <span class="label">数据库:</span>
        <span class="value">{{ stats.database }}</span>
      </div>
      <div class="info-item">
        <span class="label">版本:</span>
        <span class="value">MySQL {{ stats.version }}</span>
      </div>
      <div class="info-item">
        <span class="label">主机:</span>
        <span class="value">{{ stats.host }}</span>
      </div>
      <div class="info-item">
        <span class="label">连接数:</span>
        <span class="value">{{ stats.connections }}</span>
      </div>
      <div class="info-item">
        <span class="label">运行时间:</span>
        <span class="value">{{ formatUptime(stats.uptime) }}</span>
      </div>
      <div class="info-item">
        <span class="label">总查询:</span>
        <span class="value">{{ stats.queries?.toLocaleString() }}</span>
      </div>
      <div class="info-item">
        <span class="label">慢查询:</span>
        <span class="value warn" :class="{ warning: stats.slowQueries > 5 }">{{ stats.slowQueries }}</span>
      </div>
      <div class="info-item">
        <span class="label">接收:</span>
        <span class="value">{{ formatSize(stats.bytesReceived) }}</span>
      </div>
      <div class="info-item">
        <span class="label">发送:</span>
        <span class="value">{{ formatSize(stats.bytesSent) }}</span>
      </div>
    </div>

    <div class="charts-row">
      <div class="chart-card">
        <h3>数据表分布</h3>
        <div ref="tableChartRef" class="chart-container"></div>
      </div>
      <div class="chart-card wide">
        <div class="chart-header">
          <h3>24小时数据趋势</h3>
          <el-button :icon="Refresh" @click="refreshData" circle size="small" />
        </div>
        <div ref="growthChartRef" class="chart-container"></div>
      </div>
    </div>

    <div class="tables-section">
      <div class="section-header">
        <h3>数据表详情</h3>
        <el-tag type="success">{{ tableList.length }} 张表</el-tag>
      </div>
      
      <div class="tables-grid">
        <div v-for="table in tableList" :key="table.name" class="table-card">
          <div class="table-header">
            <span class="table-name">{{ table.name }}</span>
            <el-tag size="small" type="info">{{ table.size }}</el-tag>
          </div>
          <div class="table-stats">
            <div class="stat">
              <span class="num">{{ table.count.toLocaleString() }}</span>
              <span class="text">记录</span>
            </div>
          </div>
          <div class="table-footer">
            <span>最后更新: {{ new Date(table.lastUpdate).toLocaleString('zh-CN') }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.data-center {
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

.db-info-bar {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 12px;
  padding: 16px 24px;
  display: flex;
  flex-wrap: wrap;
  gap: 24px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.info-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.info-item .label {
  color: #a0aec0;
  font-size: 13px;
}

.info-item .value {
  color: #e2e8f0;
  font-weight: 500;
  font-size: 14px;
}

.info-item .value.warn {
  color: #48bb78;
}

.info-item .value.warning {
  color: #f56565;
}

.charts-row {
  display: grid;
  grid-template-columns: 1fr 2fr;
  gap: 20px;
}

.chart-card {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.chart-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.chart-card h3 {
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 500;
  color: #e2e8f0;
}

.chart-header h3 {
  margin: 0;
}

.chart-container {
  height: 250px;
}

.tables-section {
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

.tables-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 12px;
}

.table-card {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  padding: 16px;
  transition: background 0.2s;
}

.table-card:hover {
  background: rgba(255, 255, 255, 0.08);
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.table-name {
  font-weight: 500;
  color: #e2e8f0;
  font-family: 'Monaco', monospace;
  font-size: 14px;
}

.table-stats {
  display: flex;
  justify-content: center;
  margin-bottom: 12px;
}

.table-stats .stat {
  text-align: center;
}

.table-stats .num {
  display: block;
  font-size: 24px;
  font-weight: 700;
  color: #667eea;
}

.table-stats .text {
  font-size: 12px;
  color: #a0aec0;
}

.table-footer {
  font-size: 11px;
  color: #718096;
  text-align: center;
}
</style>
