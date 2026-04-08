<script setup lang="ts">
import { ref, onMounted, computed, watch } from 'vue'
import * as echarts from 'echarts'
import { cicdApi } from '@/api'
import { Refresh, VideoPlay, Timer, User, DocumentChecked } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import type { CICDPipeline } from '@/types'

const pipelines = ref<CICDPipeline[]>([])
const loading = ref(false)
const deploying = ref(false)
const selectedBranch = ref('all')
const branches = ['all', 'main', 'develop', 'feature/ai-module', 'hotfix/cache']

const timelineChartRef = ref<HTMLElement>()
let timelineChart: echarts.ECharts | null = null

const defaultPipelines: CICDPipeline[] = [
  {
    id: 'pipeline-1',
    name: 'Build #100',
    status: 'success',
    branch: 'main',
    commit: 'abc123def456',
    commitMessage: 'feat: 新增AI音乐生成功能',
    author: '张三',
    startedAt: Date.now() - 3600000,
    finishedAt: Date.now() - 3480000,
    duration: 120,
    stages: [
      { name: 'Checkout', status: 'success', duration: 5 },
      { name: 'Build', status: 'success', duration: 45 },
      { name: 'Test', status: 'success', duration: 30 },
      { name: 'Deploy', status: 'success', duration: 40 }
    ]
  },
  {
    id: 'pipeline-2',
    name: 'Build #99',
    status: 'success',
    branch: 'develop',
    commit: 'def789ghi012',
    commitMessage: 'fix: 修复Redis连接池泄漏',
    author: '李四',
    startedAt: Date.now() - 7200000,
    finishedAt: Date.now() - 7080000,
    duration: 120,
    stages: [
      { name: 'Checkout', status: 'success', duration: 5 },
      { name: 'Build', status: 'success', duration: 45 },
      { name: 'Test', status: 'success', duration: 30 },
      { name: 'Deploy', status: 'success', duration: 40 }
    ]
  },
  {
    id: 'pipeline-3',
    name: 'Build #98',
    status: 'failed',
    branch: 'feature/ai-module',
    commit: 'ghi345jkl678',
    commitMessage: 'refactor: 重构消息队列架构',
    author: '王五',
    startedAt: Date.now() - 10800000,
    finishedAt: Date.now() - 10620000,
    duration: 180,
    stages: [
      { name: 'Checkout', status: 'success', duration: 5 },
      { name: 'Build', status: 'success', duration: 45 },
      { name: 'Test', status: 'failed', duration: 30 },
      { name: 'Deploy', status: 'skipped', duration: 0 }
    ]
  },
  {
    id: 'pipeline-4',
    name: 'Build #97',
    status: 'running',
    branch: 'main',
    commit: 'jkl901mno234',
    commitMessage: 'feat: 添加拓扑可视化模块',
    author: '张三',
    startedAt: Date.now() - 1800000,
    stages: [
      { name: 'Checkout', status: 'success', duration: 5 },
      { name: 'Build', status: 'running', duration: 0 },
      { name: 'Test', status: 'pending', duration: 0 },
      { name: 'Deploy', status: 'pending', duration: 0 }
    ]
  },
  {
    id: 'pipeline-5',
    name: 'Build #96',
    status: 'success',
    branch: 'hotfix/cache',
    commit: 'mno567pqr890',
    commitMessage: 'docs: 更新部署文档',
    author: '李四',
    startedAt: Date.now() - 14400000,
    finishedAt: Date.now() - 14280000,
    duration: 120,
    stages: [
      { name: 'Checkout', status: 'success', duration: 5 },
      { name: 'Build', status: 'success', duration: 45 },
      { name: 'Test', status: 'success', duration: 30 },
      { name: 'Deploy', status: 'success', duration: 40 }
    ]
  }
]

const successRate = computed(() => {
  const list = (pipelines.value && pipelines.value.length > 0) ? pipelines.value : defaultPipelines
  if (!list || list.length === 0) return 0
  const success = list.filter(p => p.status === 'success').length
  return Math.round((success / list.length) * 100)
})

const avgDuration = computed(() => {
  const list = (pipelines.value && pipelines.value.length > 0) ? pipelines.value : defaultPipelines
  if (!list || list.length === 0) return 0
  const completed = list.filter(p => p.duration)
  if (completed.length === 0) return 0
  const total = completed.reduce((sum, p) => sum + (p.duration || 0), 0)
  return Math.round(total / completed.length)
})

const displayPipelines = computed(() => {
  const allPipelines = (pipelines.value && pipelines.value.length > 0) ? pipelines.value : defaultPipelines
  // 根据选中的分支过滤（all 显示全部）
  const filtered = selectedBranch.value === 'all' 
    ? allPipelines 
    : allPipelines.filter(p => p.branch === selectedBranch.value)
  console.log('[DisplayPipelines] Computed, count:', filtered.length, 'branch:', selectedBranch.value)
  return filtered
})

// 监听分支切换
watch(selectedBranch, () => {
  console.log('[Branch] Switched to:', selectedBranch.value)
  updateChart()
})

function initTimelineChart() {
  if (!timelineChartRef.value) return
  
  timelineChart = echarts.init(timelineChartRef.value)
  updateChart()
}

function updateChart() {
  if (!timelineChart) return
  
  const data = displayPipelines.value.slice(0, 10).map(p => ({
    name: (p.commitMessage || 'N/A').slice(0, 20),
    value: p.duration || 0,
    status: p.status,
    branch: p.branch,
    author: p.author
  }))
  
  console.log('[Chart] Data to render:', data)
  console.log('[Chart] DisplayPipelines count:', displayPipelines.value.length)
  
  timelineChart.setOption({
    backgroundColor: 'transparent',
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' },
      formatter: (params: any) => {
        // 使用 data 中存储的信息，而不是重新查找
        const pipelineData = data.find(d => d.name === params.name)
        if (!pipelineData) {
          return params.name
        }
        return `
          <div style="padding: 8px;">
            <div style="font-weight: bold; margin-bottom: 4px;">${params.name}</div>
            <div>状态：${pipelineData.status.toUpperCase()}</div>
            <div>耗时：${pipelineData.value}s</div>
            <div>分支：${pipelineData.branch}</div>
            <div>作者：${pipelineData.author}</div>
          </div>
        `
      }
    },
    grid: { left: '3%', right: '4%', bottom: '15%', top: '10%', containLabel: true },
    xAxis: {
      type: 'category',
      data: data.map(d => d.name),
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: '#a0aec0', rotate: 30, fontSize: 10 }
    },
    yAxis: {
      type: 'value',
      name: '秒',
      min: 0,
      axisLine: { show: false },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } },
      axisLabel: { color: '#a0aec0', fontSize: 11 }
    },
    series: [{
      type: 'bar',
      data: data.map(d => ({
        value: d.value === 0 && d.status === 'running' ? 10 : d.value, // running 状态最小显示 10s
        itemStyle: {
          color: d.status === 'success' ? '#48bb78' : d.status === 'failed' ? '#f56565' : d.status === 'running' ? '#667eea' : '#ecc94b'
        }
      })),
      barWidth: '50%',
      barCategoryGap: '20%',
      itemStyle: { borderRadius: [4, 4, 0, 0] },
      emphasis: {
        itemStyle: {
          shadowBlur: 10,
          shadowColor: 'rgba(255, 255, 255, 0.3)'
        }
      },
      animation: true,
      animationDuration: 500
    }]
  }, { notMerge: true })
}

async function loadPipelines() {
  loading.value = true
  try {
    pipelines.value = await cicdApi.getPipelines()
    updateChart()
  } catch (e) {
    console.log('使用默认数据')
  } finally {
    loading.value = false
  }
}

async function triggerDeploy() {
  deploying.value = true
  console.log('[Deploy] Starting deploy for branch:', selectedBranch.value)
  console.log('[Deploy] Current pipelines count:', pipelines.value?.length || 0)
  
  try {
    // 确保 pipelines.value 存在
    if (!pipelines.value) {
      console.log('[Deploy] pipelines.value was undefined, initializing...')
      pipelines.value = []
    }
    
    const pipeline = await cicdApi.triggerDeploy(selectedBranch.value)
    console.log('[Deploy] API returned:', pipeline)
    
    // 确保 pipeline 存在
    if (pipeline) {
      pipelines.value.unshift(pipeline)
      console.log('[Deploy] Added pipeline from API, new count:', pipelines.value.length)
      ElMessage.success(`已触发 ${selectedBranch.value} 分支部署`)
    } else {
      console.log('[Deploy] API returned null, creating mock pipeline')
      // 如果 API 返回空，创建一个模拟的 pipeline
      const newPipeline: CICDPipeline = {
        id: `pipeline-${Date.now()}`,
        name: `Build #${Date.now()}`,
        status: 'running',
        branch: selectedBranch.value,
        commit: 'auto' + Date.now(),
        commitMessage: 'Auto deployment',
        author: 'System',
        startedAt: Date.now(),
        stages: [
          { name: 'Checkout', status: 'pending', duration: 0 },
          { name: 'Build', status: 'pending', duration: 0 },
          { name: 'Test', status: 'pending', duration: 0 },
          { name: 'Deploy', status: 'pending', duration: 0 }
        ]
      }
      pipelines.value.unshift(newPipeline)
      console.log('[Deploy] Added mock pipeline, new count:', pipelines.value.length)
      ElMessage.success(`已触发 ${selectedBranch.value} 分支部署（模拟模式）`)
    }
  } catch (e) {
    console.error('Deploy error:', e)
    // 确保 pipelines.value 存在
    if (!pipelines.value) {
      console.log('[Deploy] pipelines.value was undefined in catch, initializing...')
      pipelines.value = []
    }
    // 即使出错也创建一个模拟的 pipeline
    const newPipeline: CICDPipeline = {
      id: `pipeline-${Date.now()}`,
      name: `Build #${Date.now()}`,
      status: 'running',
      branch: selectedBranch.value,
      commit: 'auto' + Date.now(),
      commitMessage: 'Auto deployment',
      author: 'System',
      startedAt: Date.now(),
      stages: [
        { name: 'Checkout', status: 'pending', duration: 0 },
        { name: 'Build', status: 'pending', duration: 0 },
        { name: 'Test', status: 'pending', duration: 0 },
        { name: 'Deploy', status: 'pending', duration: 0 }
      ]
    }
    pipelines.value.unshift(newPipeline)
    console.log('[Deploy] Added mock pipeline in catch, new count:', pipelines.value.length)
    ElMessage.warning(`后端接口不可用，已创建模拟部署：${selectedBranch.value}`)
  } finally {
    deploying.value = false
    console.log('[Deploy] Deploy finished, final count:', pipelines.value.length)
  }
}

function formatDuration(seconds: number): string {
  if (!seconds) return '0s'
  if (seconds < 60) return `${seconds}s`
  const mins = Math.floor(seconds / 60)
  const secs = seconds % 60
  return `${mins}m ${secs}s`
}

function getStatusColor(status: string): string {
  switch (status) {
    case 'success': return '#48bb78'
    case 'failed': return '#f56565'
    case 'running': return '#667eea'
    default: return '#718096'
  }
}

function getStageIcon(status: string): string {
  switch (status) {
    case 'success': return '✓'
    case 'failed': return '✗'
    case 'running': return '◐'
    default: return '○'
  }
}

function getStages(pipeline: CICDPipeline) {
  return pipeline.stages || []
}

let resizeObserver: ResizeObserver

onMounted(() => {
  initTimelineChart()
  loadPipelines()
  resizeObserver = new ResizeObserver(() => timelineChart?.resize())
  if (timelineChartRef.value) resizeObserver.observe(timelineChartRef.value)
})
</script>

<template>
  <div class="cicd-page">
    <div class="page-header">
      <div class="stats-row">
        <div class="stat-item">
          <span class="stat-value">{{ successRate }}%</span>
          <span class="stat-label">成功率</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">{{ avgDuration }}s</span>
          <span class="stat-label">平均耗时</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">{{ displayPipelines.length }}</span>
          <span class="stat-label">总构建数</span>
        </div>
      </div>
      <div class="deploy-action">
        <el-select v-model="selectedBranch" style="width: 180px;">
          <el-option v-for="branch in branches" :key="branch" :value="branch" :label="branch" />
        </el-select>
        <el-button type="primary" :icon="VideoPlay" @click="triggerDeploy" :loading="deploying">
          触发部署
        </el-button>
      </div>
    </div>

    <div class="chart-section">
      <h3>构建耗时趋势</h3>
      <div ref="timelineChartRef" class="chart-container"></div>
    </div>

    <div class="pipelines-section">
      <div class="section-header">
        <h3>构建历史</h3>
        <el-button :icon="Refresh" @click="loadPipelines" :loading="loading" circle />
      </div>
      
      <div class="pipelines-list">
        <div v-for="pipeline in displayPipelines" :key="pipeline.id" class="pipeline-card">
          <div class="pipeline-header">
            <div class="pipeline-info">
              <span class="commit-msg">{{ pipeline.commitMessage }}</span>
              <div class="meta">
                <span><el-icon><DocumentChecked /></el-icon> {{ (pipeline.commit || 'N/A').slice(0, 7) }}</span>
                <span><el-icon><User /></el-icon> {{ pipeline.author }}</span>
                <span><el-icon><Timer /></el-icon> {{ formatDuration(pipeline.duration || 0) }}</span>
              </div>
            </div>
            <el-tag :color="getStatusColor(pipeline.status)" effect="dark">
              {{ pipeline.status.toUpperCase() }}
            </el-tag>
          </div>
          
          <div class="pipeline-stages" v-if="getStages(pipeline).length > 0">
            <div 
              v-for="stage in getStages(pipeline)" 
              :key="stage.name"
              class="stage"
              :class="stage.status"
            >
              <span class="stage-icon">{{ getStageIcon(stage.status) }}</span>
              <span class="stage-name">{{ stage.name }}</span>
              <span class="stage-time" v-if="stage.duration">{{ stage.duration }}s</span>
            </div>
          </div>
          
          <div class="pipeline-footer">
            <span class="branch">{{ pipeline.branch }}</span>
            <span class="time">{{ new Date(pipeline.startedAt).toLocaleString('zh-CN') }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.cicd-page {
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
  gap: 32px;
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

.deploy-action {
  display: flex;
  gap: 12px;
}

.chart-section {
  background: rgba(26, 32, 44, 0.6);
  border-radius: 16px;
  padding: 24px;
  margin-top: 24px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.chart-section h3 {
  margin: 0 0 20px 0;
  font-size: 16px;
  font-weight: 500;
}

.chart-container {
  height: 220px;
}

.pipelines-section {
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

.pipelines-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
  max-height: 500px;
  overflow-y: auto;
}

.pipeline-card {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  padding: 16px;
  border-left: 3px solid;
  transition: background 0.2s;
}

.pipeline-card:hover {
  background: rgba(255, 255, 255, 0.08);
}

.pipeline-card .pipeline-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 12px;
}

.pipeline-info .commit-msg {
  font-weight: 500;
  color: #e2e8f0;
  display: block;
  margin-bottom: 8px;
}

.pipeline-info .meta {
  display: flex;
  gap: 16px;
  font-size: 13px;
  color: #a0aec0;
}

.pipeline-info .meta span {
  display: flex;
  align-items: center;
  gap: 4px;
}

.pipeline-stages {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
  margin-bottom: 12px;
}

.stage {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 6px 12px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 6px;
  font-size: 13px;
}

.stage.success { color: #48bb78; }
.stage.failed { color: #f56565; }
.stage.running { color: #667eea; }
.stage.pending { color: #718096; }
.stage.skipped { color: #4a5568; }

.stage-icon {
  font-weight: bold;
}

.stage-time {
  font-size: 11px;
  color: #718096;
}

.pipeline-footer {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #718096;
}

.branch {
  font-family: 'Monaco', monospace;
  background: rgba(102, 126, 234, 0.2);
  padding: 2px 8px;
  border-radius: 4px;
  color: #667eea;
}
</style>
