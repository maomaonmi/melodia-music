<script setup lang="ts">
import { ref, shallowRef, onMounted, onUnmounted, computed, triggerRef } from 'vue'
import * as echarts from 'echarts'
import { useMonitorStore } from '@/stores/monitor'
import { FullScreen, Close } from '@element-plus/icons-vue'

const monitorStore = useMonitorStore()
const chartRef = ref<HTMLElement>()
const containerRef = ref<HTMLElement>()
let chart: echarts.ECharts | null = null

const isFullscreen = ref(false)
const isPcbExpanded = ref(false)
const expandedNodes = shallowRef<Set<string>>(new Set())
const updateTrigger = ref(0) // 用于触发更新的计数器

// GPU 温度状态
const gpuTemperature = ref(0)
const isOverheating = computed(() => gpuTemperature.value > 80)

// 异步链路日志
const logs = ref<Array<{
  id: number
  timestamp: string
  source: string
  message: string
  type: 'info' | 'warn' | 'error' | 'debug'
}>>([])
const maxLogs = 100 // 最多显示 100 条日志
let logId = 0

// 日志颜色映射
const logColors: Record<string, string> = {
  'pc-a': '#48bb78',      // 绿色
  'pc-b': '#4299e1',      // 蓝色
  'redis': '#ecc94b',     // 黄色
  'mysql': '#9f7aea',     // 紫色
  'rabbitmq': '#ed64a6',  // 粉色
  'netease-api': '#ed8936', // 橙色
  'deepseek': '#38b2ac',  // 青色
  'default': '#a0aec0'    // 灰色
}

// 热力粒子系统
let heatParticles: Array<{
  x: number
  y: number
  vx: number
  vy: number
  life: number
  maxLife: number
  size: number
}> = []
let heatParticleAnimationId: number | null = null

// PC-B 子节点定义
const pcbSubNodes = [
  { id: 'pc-audio-engine', name: '音频引擎', x: 600, y: 350, type: 'python', desc: 'RVC 推理核心', status: 'healthy' },
  { id: 'pc-rvc-model', name: 'RVC 模型', x: 550, y: 450, type: 'python', desc: 'So-VITS-SVC', status: 'healthy' },
  { id: 'pc-musicgen', name: 'MusicGen', x: 650, y: 450, type: 'python', desc: '编曲生成', status: 'healthy' },
  { id: 'pc-deepseek', name: 'DeepSeek 本地', x: 500, y: 520, type: 'ai', desc: '本地 AI 代理', status: 'healthy' },
]

// PC-A 子节点定义
const pcaSubNodes = [
  { id: 'pca-netease-controller', name: 'NeteaseController', x: 400, y: 130, type: 'java', desc: '网易云 API 控制器', status: 'healthy' },
  { id: 'pca-netease-service', name: 'NeteaseService', x: 350, y: 230, type: 'java', desc: '网易云业务逻辑', status: 'healthy' },
  { id: 'pca-ai-proxy', name: 'AIProxyController', x: 450, y: 130, type: 'java', desc: 'AI 代理控制器', status: 'healthy' },
  { id: 'pca-cookie-manager', name: 'CookieManager', x: 350, y: 280, type: 'java', desc: 'Cookie 管理服务', status: 'healthy' },
  { id: 'pca-user-service', name: 'UserService', x: 450, y: 280, type: 'java', desc: '用户业务逻辑', status: 'healthy' },
]

// Redis 子节点定义
const redisSubNodes = [
  { id: 'redis-session', name: 'Session 缓存', x: 650, y: 130, type: 'redis', desc: '用户会话存储', status: 'healthy' },
  { id: 'redis-hot', name: '热点数据', x: 700, y: 180, type: 'redis', desc: '热门歌曲/歌单', status: 'healthy' },
  { id: 'redis-queue', name: '任务队列', x: 650, y: 230, type: 'redis', desc: '临时任务缓存', status: 'healthy' },
]

// RabbitMQ 子节点定义
const rabbitmqSubNodes = [
  { id: 'mq-audio-task', name: 'audio_task_queue', x: 350, y: 450, type: 'rabbitmq', desc: 'AI 音频任务队列', status: 'healthy' },
  { id: 'mq-ai-infer', name: 'ai_inference_queue', x: 400, y: 500, type: 'rabbitmq', desc: 'AI 推理队列', status: 'healthy' },
]

// MySQL 子节点定义
const mysqlSubNodes = [
  { id: 'mysql-user', name: '用户表', x: 150, y: 450, type: 'mysql', desc: '用户信息/权限', status: 'healthy' },
  { id: 'mysql-song', name: '歌曲表', x: 200, y: 500, type: 'mysql', desc: '歌曲元数据', status: 'healthy' },
  { id: 'mysql-ai-history', name: 'AI 历史表', x: 250, y: 450, type: 'mysql', desc: 'AI 生成历史', status: 'healthy' },
]

// Node.js API 子节点定义
const nodejsSubNodes = [
  { id: 'nodejs-search', name: '搜索 API', x: 200, y: 230, type: 'nodejs', desc: '歌曲/歌手搜索', status: 'healthy' },
  { id: 'nodejs-player', name: '播放 API', x: 250, y: 280, type: 'nodejs', desc: '歌曲播放/URL', status: 'healthy' },
  { id: 'nodejs-login', name: '登录 API', x: 300, y: 230, type: 'nodejs', desc: '登录/Cookie', status: 'healthy' },
]

// DeepSeek 子节点定义
const deepseekSubNodes = [
  { id: 'ds-chat', name: '对话 API', x: 800, y: 130, type: 'ai', desc: '智能对话', status: 'healthy' },
  { id: 'ds-music-rec', name: '音乐推荐', x: 850, y: 180, type: 'ai', desc: 'AI 推荐算法', status: 'healthy' },
  { id: 'ds-control', name: '语音控制', x: 800, y: 230, type: 'ai', desc: '自然语言控制', status: 'healthy' },
]

// 子节点边定义
const subNodeEdges: Record<string, Array<{source: string, target: string, label: string}>> = {
  'pc-b': [
    { source: 'pc-b', target: 'pc-audio-engine', label: '调用' },
    { source: 'pc-audio-engine', target: 'pc-rvc-model', label: '加载' },
    { source: 'pc-audio-engine', target: 'pc-musicgen', label: '调用' },
    { source: 'pc-audio-engine', target: 'pc-deepseek', label: '控制' },
  ],
  'pc-a': [
    { source: 'pc-a', target: 'pca-netease-controller', label: '路由' },
    { source: 'pc-a', target: 'pca-ai-proxy', label: '路由' },
    { source: 'pca-netease-controller', target: 'pca-netease-service', label: '调用' },
    { source: 'pca-netease-service', target: 'pca-cookie-manager', label: '使用' },
    { source: 'pca-ai-proxy', target: 'pca-user-service', label: '调用' },
  ],
  'redis': [
    { source: 'redis', target: 'redis-session', label: '存储' },
    { source: 'redis', target: 'redis-hot', label: '缓存' },
    { source: 'redis', target: 'redis-queue', label: '队列' },
  ],
  'rabbitmq': [
    { source: 'rabbitmq', target: 'mq-audio-task', label: '队列' },
    { source: 'rabbitmq', target: 'mq-ai-infer', label: '队列' },
  ],
  'mysql': [
    { source: 'mysql', target: 'mysql-user', label: '表' },
    { source: 'mysql', target: 'mysql-song', label: '表' },
    { source: 'mysql', target: 'mysql-ai-history', label: '表' },
  ],
  'netease-api': [
    { source: 'netease-api', target: 'nodejs-search', label: '接口' },
    { source: 'netease-api', target: 'nodejs-player', label: '接口' },
    { source: 'netease-api', target: 'nodejs-login', label: '接口' },
  ],
  'deepseek': [
    { source: 'deepseek', target: 'ds-chat', label: '服务' },
    { source: 'deepseek', target: 'ds-music-rec', label: '服务' },
    { source: 'deepseek', target: 'ds-control', label: '服务' },
  ],
}

// 子节点数据映射
const subNodesMap: Record<string, typeof pcbSubNodes> = {
  'pc-b': pcbSubNodes,
  'pc-a': pcaSubNodes,
  'redis': redisSubNodes,
  'rabbitmq': rabbitmqSubNodes,
  'mysql': mysqlSubNodes,
  'netease-api': nodejsSubNodes,
  'deepseek': deepseekSubNodes,
}

// 检查节点是否展开
function isNodeExpanded(nodeId: string): boolean {
  return expandedNodes.value.has(nodeId)
}

// 切换节点展开状态
function toggleNodeExpand(nodeId: string) {
  const newSet = new Set(expandedNodes.value)
  if (newSet.has(nodeId)) {
    newSet.delete(nodeId)
  } else {
    newSet.add(nodeId)
  }
  console.log('[DEBUG] Before set:', expandedNodes.value, 'New set:', newSet)
  expandedNodes.value = newSet
  updateTrigger.value++ // 增加计数器，触发 computed 更新
  console.log('[DEBUG] After set:', expandedNodes.value, 'updateTrigger:', updateTrigger.value)
  console.log('[DEBUG Topology] toggleNodeExpand:', nodeId, 'expandedNodes:', Array.from(expandedNodes.value))
  
  // 手动更新图表
  setTimeout(() => {
    updateChart()
  }, 50)
}

const staticNodes = [
  { id: 'browser', name: '用户浏览器', type: 'client', x: 500, y: 40, status: 'healthy', desc: 'JSP + Vue3 Admin' },
  { id: 'netease-api', name: '网易云API\n(Node.js:3000)', type: 'nodejs', x: 250, y: 180, status: 'healthy', desc: 'NeteaseCloudMusicApi' },
  { id: 'netease-official', name: '网易云音乐\n官方API', type: 'external', x: 80, y: 320, status: 'healthy', desc: 'music.163.com' },
  { id: 'deepseek', name: 'DeepSeek AI\n(大模型)', type: 'ai', x: 750, y: 180, status: 'healthy', desc: '智能对话/音乐推荐' },
]

const staticEdges = [
  { source: 'browser', target: 'pc-a', label: 'HTTP请求', status: 'normal', desc: 'JSP/Vue页面请求' },
  { source: 'pc-a', target: 'netease-api', label: 'API调用', status: 'normal', desc: '搜索/歌曲/歌词' },
  { source: 'netease-api', target: 'netease-official', label: '代理请求', status: 'normal', desc: '登录/数据同步' },
  { source: 'pc-a', target: 'deepseek', label: 'AI对话', status: 'normal', desc: '智能推荐/控制' },
  { source: 'pc-a', target: 'redis', label: '缓存', status: 'normal', desc: '会话/热点数据' },
  { source: 'pc-a', target: 'mysql', label: '持久化', status: 'normal', desc: '用户/歌单/历史' },
  { source: 'pc-a', target: 'rabbitmq', label: '任务发布', status: 'normal', desc: 'audio_task_queue' },
  { source: 'rabbitmq', target: 'pc-b', label: '任务消费', status: 'normal', desc: 'RVC/AI处理' },
  { source: 'pc-b', target: 'pc-a', label: '反向调用', status: 'normal', lineStyle: 'dashed', desc: '获取MP3 URL' },
  { source: 'pc-b', target: 'redis', label: '结果缓存', status: 'normal', desc: 'AI输出缓存' },
  { source: 'pc-b', target: 'mysql', label: 'AI数据', status: 'normal', desc: '模型/特征存储' },
]

const internalModules = [
  { id: 'netease-controller', name: 'NeteaseApiController', parent: 'pc-a', x: 340, y: 140, type: 'controller' },
  { id: 'netease-service', name: 'NeteaseApiService', parent: 'pc-a', x: 340, y: 200, type: 'service' },
  { id: 'ai-proxy', name: 'AIProxyController', parent: 'pc-a', x: 460, y: 140, type: 'controller' },
  { id: 'cookie-manager', name: 'CookieManagerService', parent: 'pc-a', x: 460, y: 200, type: 'service' },
  { id: 'user-service', name: 'UserService', parent: 'pc-a', x: 400, y: 260, type: 'service' },
]

const internalEdges = [
  { source: 'netease-controller', target: 'netease-service', label: '' },
  { source: 'netease-service', target: 'netease-api', label: '' },
  { source: 'ai-proxy', target: 'deepseek', label: '' },
  { source: 'netease-service', target: 'cookie-manager', label: '' },
  { source: 'netease-controller', target: 'user-service', label: '' },
  { source: 'user-service', target: 'mysql', label: '' },
]

const dynamicNodes = computed(() => {
  const trigger = updateTrigger.value // 读取触发器，建立响应式依赖
  console.log('[DEBUG] dynamicNodes computed, trigger:', trigger, 'expandedNodes:', Array.from(expandedNodes.value))
  console.log('[DEBUG] dynamicNodes - expandedNodes.value === expandedNodes.value:', expandedNodes.value === expandedNodes.value)
  const positions: Record<string, {x: number, y: number}> = {
    'pc-a': { x: 400, y: 180 },
    'pc-b': { x: 600, y: 400 },
    'redis': { x: 600, y: 180 },
    'rabbitmq': { x: 400, y: 400 },
    'mysql': { x: 200, y: 400 },
  }
  
  const iconMap: Record<string, string> = {
    java: 'path://M512 0C229.2 0 0 229.2 0 512s229.2 512 512 512 512-229.2 512-512S794.8 0 512 0zm0 896C299.9 896 128 724.1 128 512S299.9 128 512 128s384 171.9 384 384-171.9 384-384 384z',
    python: 'path://M204.8 924.8h294.4v-41.6c0-17.7 14.3-32 32-32h192c17.7 0 32 14.3 32 32v41.6h294.4c35.3 0 64-28.7 64-64V160c0-35.3-28.7-64-64-64H204.8c-35.3 0-64 28.7-64 64v700.8c0 35.3 28.7 64 64 64z',
    redis: 'rect',
    rabbitmq: 'roundRect',
    mysql: 'path://M0,0 L40,0 L40,30 L0,30 Z M0,30 L40,30 L40,60 L0,60 Z M0,60 L40,60 L40,90 L0,90 Z M40,0 L80,0 L80,30 L40,30 Z M40,30 L80,30 L80,60 L40,60 Z',
    client: 'path://M928 140H96c-17.7 0-32 14.3-32 32v496c0 17.7 14.3 32 32 32h380v112H304c-8.8 0-16 7.2-16 16v48c0 4.4 3.6 8 8 8h432c4.4 0 8-3.6 8-8v-48c0-8.8-7.2-16-16-16H548V700h380c17.7 0 32-14.3 32-32V172c0-17.7-14.3-32-32-32z',
    nodejs: 'path://M512 64L128 288v448l384 224 384-224V288L512 64zm0 76.8L819.2 320 512 499.2 204.8 320 512 140.8zM192 384l320 186.7L832 384v288L512 858.7 192 672V384z',
    external: 'path://M888 680h-54V540H546v-92h238c8.8 0 16-7.2 16-16V176c0-8.8-7.2-16-16-16H546V96c0-8.8-7.2-16-16-16h-36c-8.8 0-16 7.2-16 16v64H240c-8.8 0-16 7.2-16 16v256c0 8.8 7.2 16 16 16h238v92H240c-8.8 0-16 7.2-16 16v256c0 8.8 7.2 16 16 16h238v64c0 8.8 7.2 16 16 16h36c8.8 0 16-7.2 16-16v-64h238c8.8 0 16-7.2 16-16V696c0-8.8-7.2-16-16-16z',
    ai: 'path://M512 64C264.6 64 64 264.6 64 512s200.6 448 448 448 448-200.6 448-448S759.4 64 512 64zm0 820c-205.4 0-372-166.6-372-372s166.6-372 372-372 372 166.6 372 372-166.6 372-372 372z',
  }
  
  const colorMap: Record<string, string> = {
    healthy: '#48bb78',
    warning: '#ecc94b',
    error: '#f56565',
    offline: '#718096',
    overheating: '#ff0000' // GPU 过热颜色
  }
  
  const result: any[] = []
  
  staticNodes.forEach(node => {
    result.push({
      id: node.id,
      name: node.name,
      x: node.x,
      y: node.y,
      symbol: iconMap[node.type] || 'circle',
      symbolSize: node.type === 'external' ? 55 : 50,
      itemStyle: {
        color: colorMap[node.status] || '#718096',
        borderColor: '#fff',
        borderWidth: 2,
        shadowBlur: 15,
        shadowColor: 'rgba(102, 126, 234, 0.4)'
      },
      label: {
        show: true,
        position: 'bottom',
        distance: 8,
        color: '#e2e8f0',
        fontSize: 11,
        fontWeight: 'bold'
      },
      data: node
    })
  })
  
  monitorStore.nodes.forEach(node => {
    const pos = positions[node.id]
    if (pos) {
      // 检查是否是 PC-B 并且 GPU 过热
      const isOverheatingNode = node.id === 'pc-b' && isOverheating.value
      const nodeColor = isOverheatingNode ? colorMap.overheating : (colorMap[node.status] || '#718096')
      
      result.push({
        id: node.id,
        name: node.name,
        x: pos.x,
        y: pos.y,
        symbol: iconMap[node.type] || 'circle',
        symbolSize: 50,
        itemStyle: {
          color: nodeColor,
          borderColor: isOverheatingNode ? '#ffff00' : '#fff',
          borderWidth: isOverheatingNode ? 4 : 2,
          shadowBlur: isOverheatingNode ? 30 : 15,
          shadowColor: isOverheatingNode ? 'rgba(255, 0, 0, 0.8)' : 'rgba(102, 126, 234, 0.4)'
        },
        label: {
          show: true,
          position: 'bottom',
          distance: 8,
          color: isOverheatingNode ? '#ff6666' : '#e2e8f0',
          fontSize: 11,
          fontWeight: 'bold'
        },
        data: { ...node, gpuTemp: gpuTemperature.value }
      })
    }
  })
  
  // 添加展开节点的子节点
  Array.from(expandedNodes.value).forEach(nodeId => {
    const subNodes = subNodesMap[nodeId]
    if (subNodes) {
      console.log('[DEBUG] Adding sub nodes for', nodeId, subNodes)
      subNodes.forEach(node => {
        const pos = positions[node.id] || { x: node.x, y: node.y }
        console.log('[DEBUG] Adding sub node', node.id, 'at', pos)
        result.push({
          id: node.id,
          name: node.name,
          x: pos.x,
          y: pos.y,
          symbol: iconMap[node.type] || 'circle',
          symbolSize: 35,
          itemStyle: {
            color: colorMap[node.status] || '#718096',
            borderColor: '#fff',
            borderWidth: 2,
            shadowBlur: 10,
            shadowColor: 'rgba(102, 126, 234, 0.3)'
          },
          label: {
            show: true,
            position: 'bottom',
            distance: 5,
            color: '#a0aec0',
            fontSize: 9,
            fontWeight: 'normal'
          },
          data: node
        })
      })
    }
  })
  
  console.log('[DEBUG] dynamicNodes result count:', result.length)
  return result
})

const dynamicEdges = computed(() => {
  const nodeIds = monitorStore.nodes.map(n => n.id)
  const nodeStatus: Record<string, string> = {}
  monitorStore.nodes.forEach(n => nodeStatus[n.id] = n.status)
  
  let edges = staticEdges.map(edge => {
    const sourceExists = edge.source.startsWith('netease') || edge.source === 'browser' || edge.source === 'deepseek' || nodeIds.includes(edge.source)
    const targetExists = edge.target.startsWith('netease') || edge.target === 'browser' || edge.target === 'deepseek' || nodeIds.includes(edge.target)
    
    let status = 'normal'
    if (sourceExists && targetExists) {
      const sourceStatus = nodeStatus[edge.source]
      const targetStatus = nodeStatus[edge.target]
      if (sourceStatus === 'offline' || targetStatus === 'offline') {
        status = 'error'
      } else if (sourceStatus === 'warning' || targetStatus === 'warning') {
        status = 'warning'
      }
    }
    
    return {
      source: edge.source,
      target: edge.target,
      label: {
        show: true,
        formatter: edge.label,
        color: '#a0aec0',
        fontSize: 9
      },
      lineStyle: {
        color: status === 'normal' ? '#48bb78' : status === 'warning' ? '#ecc94b' : '#f56565',
        width: 2,
        curveness: 0.15,
        type: edge.lineStyle === 'dashed' ? 'dashed' : 'solid'
      }
    }
  }).filter(edge => {
    const nodeIds = dynamicNodes.value.map(n => n.id)
    return nodeIds.includes(edge.source) && nodeIds.includes(edge.target)
  })
  
  // 添加展开节点的子节点边
  Array.from(expandedNodes.value).forEach(nodeId => {
    const subEdges = subNodeEdges[nodeId]
    if (subEdges) {
      const currentNodeIds = dynamicNodes.value.map(n => n.id)
      subEdges.forEach(edge => {
        if (currentNodeIds.includes(edge.source) && currentNodeIds.includes(edge.target)) {
          edges.push({
            source: edge.source,
            target: edge.target,
            label: {
              show: true,
              formatter: edge.label,
              color: '#a0aec0',
              fontSize: 8
            },
            lineStyle: {
              color: '#48bb78',
              width: 1.5,
              curveness: 0.1,
              type: 'solid'
            }
          })
        }
      })
    }
  })
  
  return edges
})

function initChart() {
  if (!chartRef.value) return
  
  chart = echarts.init(chartRef.value)
  updateChart()
}

function updateChart() {
  if (!chart) return
  
  chart.setOption({
    backgroundColor: 'transparent',
    tooltip: {
      trigger: 'item',
      formatter: (params: any) => {
        if (params.dataType === 'node') {
          const node = params.data.data
          if (node.type === 'client' || node.type === 'nodejs' || node.type === 'external' || node.type === 'ai') {
            return `
              <div style="padding: 8px;">
                <strong>${node.name.replace('\n', ' ')}</strong><br/>
                类型：${node.type}<br/>
                ${node.desc ? `说明：${node.desc}` : ''}
              </div>
            `
          }
          return `
            <div style="padding: 8px;">
              <strong>${node.name}</strong><br/>
              状态：${node.status}<br/>
              地址：${node.host}:${node.port}<br/>
              ${node.cpu ? `CPU: ${node.cpu}%<br/>` : ''}
              ${node.memory ? `内存：${node.memory}%<br/>` : ''}
              ${node.gpu ? `GPU: ${node.gpu}%<br/>` : ''}
              ${node.connections ? `连接数：${node.connections}<br/>` : ''}
              ${node.queries ? `查询数：${node.queries}` : ''}
            </div>
          `
        }
        return ''
      }
    },
    series: [{
      type: 'graph',
      layout: 'none',
      roam: true,
      draggable: true,
      emphasis: {
        focus: 'adjacency',
        itemStyle: {
          shadowBlur: 30,
          shadowColor: 'rgba(102, 126, 234, 0.8)'
        },
        lineStyle: {
          width: 4
        }
      },
      data: dynamicNodes.value,
      links: dynamicEdges.value,
      edgeSymbol: ['none', 'arrow'],
      edgeSymbolSize: [0, 6],
      label: {
        show: true,
        position: 'bottom',
        color: '#e2e8f0',
        fontSize: 11
      }
    }]
  }, { notMerge: true }) // 不合并，完全替换
  
  // 添加双击事件监听
  chart.on('dblclick', (params: any) => {
    console.log('[DEBUG Topology] dblclick:', params.data?.id, params.data?.name)
    const nodeId = params.data?.id
    if (nodeId && subNodesMap[nodeId]) {
      console.log('[DEBUG Topology] Node clicked, toggling expand:', nodeId)
      toggleNodeExpand(nodeId)
    }
  })
}

function toggleFullscreen() {
  isFullscreen.value = !isFullscreen.value
  setTimeout(() => {
    chart?.resize()
  }, 100)
}

function togglePcbExpand() {
  console.log('[DEBUG Topology] togglePcbExpand called, current:', isPcbExpanded.value)
  isPcbExpanded.value = !isPcbExpanded.value
  console.log('[DEBUG Topology] togglePcbExpand result:', isPcbExpanded.value)
  setTimeout(() => {
    updateChart()
  }, 50)
}

// 初始化热力粒子
function initHeatParticles() {
  heatParticles = []
  heatParticleAnimationId = null
}

// 更新热力粒子
function updateHeatParticles() {
  if (!isOverheating.value || !chart) {
    if (heatParticleAnimationId) {
      cancelAnimationFrame(heatParticleAnimationId)
      heatParticleAnimationId = null
    }
    return
  }
  
  // 获取 PC-B 的位置
  const pcbNode = monitorStore.nodes.find(n => n.id === 'pc-b')
  if (!pcbNode) {
    heatParticleAnimationId = requestAnimationFrame(updateHeatParticles)
    return
  }
  
  // 生成新粒子
  if (heatParticles.length < 20) {
    heatParticles.push({
      x: 600 + (Math.random() - 0.5) * 40,
      y: 400 + (Math.random() - 0.5) * 40,
      vx: (Math.random() - 0.5) * 2,
      vy: -Math.random() * 3 - 1,
      life: 0,
      maxLife: Math.random() * 30 + 20,
      size: Math.random() * 4 + 2
    })
  }
  
  // 更新粒子位置
  heatParticles.forEach(p => {
    p.x += p.vx
    p.y += p.vy
    p.life++
    p.vy -= 0.05 // 向上加速
  })
  
  // 移除死亡粒子
  heatParticles = heatParticles.filter(p => p.life < p.maxLife)
  
  // 使用 ECharts graphic 绘制粒子
  const elements = heatParticles.map((p, i) => ({
    type: 'circle',
    x: p.x,
    y: p.y,
    shape: { r: p.size * (1 - p.life / p.maxLife) },
    style: {
      fill: `rgba(255, ${Math.floor(100 * p.life / p.maxLife)}, 0, ${0.8 * (1 - p.life / p.maxLife)})`
    },
    z: 100
  }))
  
  chart.setOption({
    graphic: {
      elements: elements
    }
  }, { notMerge: true })
  
  heatParticleAnimationId = requestAnimationFrame(updateHeatParticles)
}

// 模拟 GPU 温度数据（实际应该从后端获取）
function simulateGPUTemperature() {
  // 每 3 秒更新一次 GPU 温度
  setInterval(() => {
    // 模拟温度波动：60-90 度之间
    const newTemp = 60 + Math.random() * 30
    gpuTemperature.value = Math.round(newTemp * 10) / 10
    
    console.log('[GPU Temp]', gpuTemperature.value + '°C', isOverheating.value ? '⚠️ OVERHEATING' : '✓ Normal')
    
    // 触发图表更新
    updateTrigger.value++
    setTimeout(() => {
      updateChart()
      updateHeatParticles()
    }, 50)
  }, 3000)
}

// 添加日志
function addLog(source: string, message: string, type: 'info' | 'warn' | 'error' | 'debug' = 'info') {
  const now = new Date()
  const timestamp = now.toLocaleTimeString('zh-CN', { hour12: false }) + '.' + String(now.getMilliseconds()).padStart(3, '0')
  
  logs.value.push({
    id: ++logId,
    timestamp,
    source,
    message,
    type
  })
  
  // 限制日志数量
  if (logs.value.length > maxLogs) {
    logs.value.shift()
  }
}

// 模拟异步链路日志
function simulateAsyncLogs() {
  const logSources = [
    { source: 'pc-a', messages: ['处理 API 请求', '调用 NeteaseService', '缓存命中', '用户认证通过', '发布任务到 MQ'] },
    { source: 'pc-b', messages: ['消费 audio_task_queue', 'RVC 推理中...', 'MusicGen 编曲完成', 'So-VITS 音色转换', 'GPU 利用率 95%'] },
    { source: 'redis', messages: ['SET session:user:123', 'GET cache:song:456', 'EXPIRE key:789', 'LPUSH queue:audio_task'] },
    { source: 'mysql', messages: ['SELECT * FROM users WHERE id=123', 'INSERT INTO ai_history', 'UPDATE song_play_count'] },
    { source: 'rabbitmq', messages: ['Publish to audio_task_queue', 'Consume message', 'ACK received', 'Queue depth: 15'] },
    { source: 'netease-api', messages: ['搜索：周杰伦', '获取歌曲 URL', '歌词同步', 'VIP Cookie 验证'] },
    { source: 'deepseek', messages: ['AI 对话请求', '生成音乐推荐', '流式响应中', 'Token 计数：1024'] },
  ]
  
  // 每 500-1500ms 生成一条日志
  function scheduleNextLog() {
    const delay = Math.random() * 1000 + 500
    setTimeout(() => {
      const logSource = logSources[Math.floor(Math.random() * logSources.length)]
      const message = logSource.messages[Math.floor(Math.random() * logSource.messages.length)]
      const type = Math.random() > 0.9 ? 'warn' : (Math.random() > 0.95 ? 'error' : 'info')
      
      addLog(logSource.source, message, type)
      scheduleNextLog()
    }, delay)
  }
  
  scheduleNextLog()
}

let resizeObserver: ResizeObserver

onMounted(() => {
  initChart()
  resizeObserver = new ResizeObserver(() => chart?.resize())
  if (chartRef.value) resizeObserver.observe(chartRef.value)
  
  // 启动 GPU 温度模拟
  simulateGPUTemperature()
  
  // 启动异步日志模拟
  simulateAsyncLogs()
})

onUnmounted(() => {
  chart?.dispose()
  resizeObserver?.disconnect()
  if (heatParticleAnimationId) {
    cancelAnimationFrame(heatParticleAnimationId)
  }
})
</script>

<template>
  <div class="topology-page" :class="{ fullscreen: isFullscreen }">
    <div class="topology-header">
      <div class="title-section">
        <h2>系统架构拓扑</h2>
        <p class="subtitle">完整调用链路：用户 → 后端 → Node.js/DeepSeek → 外部服务</p>
      </div>
      <div class="header-actions">
        <div class="legend">
          <span class="legend-item"><span class="dot healthy"></span> 健康</span>
          <span class="legend-item"><span class="dot warning"></span> 警告</span>
          <span class="legend-item"><span class="dot error"></span> 异常</span>
          <span class="legend-item"><span class="dot offline"></span> 离线</span>
        </div>
        <el-button :icon="isFullscreen ? Close : FullScreen" circle @click="toggleFullscreen" />
        <el-button @click="togglePcbExpand" type="warning" size="small">
          {{ isPcbExpanded ? '收起 PC-B' : '展开 PC-B' }}
        </el-button>
        <el-button @click="() => toggleNodeExpand('pc-a')" type="success" size="small">
          {{ isNodeExpanded('pc-a') ? '收起 PC-A' : '展开 PC-A' }}
        </el-button>
      </div>
    </div>
    
    <div ref="containerRef" class="topology-container" :class="{ fullscreen: isFullscreen }">
      <div ref="chartRef" class="chart"></div>
      
      <!-- 异步链路日志窗口 -->
      <div class="async-log-window" v-if="!isFullscreen">
        <div class="log-header">
          <span class="log-title">🔗 异步链路日志</span>
          <span class="log-count">{{ logs.length }} / {{ maxLogs }}</span>
        </div>
        <div class="log-content">
          <div v-for="log in logs" :key="log.id" class="log-entry" :style="{ borderLeftColor: logColors[log.source] || logColors.default }">
            <span class="log-timestamp">{{ log.timestamp }}</span>
            <span class="log-source" :style="{ color: logColors[log.source] || logColors.default }">{{ log.source }}</span>
            <span class="log-message">{{ log.message }}</span>
            <span class="log-type" :class="log.type">{{ log.type }}</span>
          </div>
        </div>
      </div>
    </div>
    
    <div v-if="!isFullscreen" class="architecture-info">
      <div class="info-card">
        <h3>📱 前端层</h3>
        <ul>
          <li><strong>用户浏览器</strong> - JSP页面 + Vue3 Admin</li>
          <li>HTTP请求 → Spring Boot 后端</li>
          <li>WebSocket 实时监控</li>
        </ul>
      </div>
      
      <div class="info-card">
        <h3>☕ 后端服务层 (PC-A)</h3>
        <ul>
          <li><strong>NeteaseApiController</strong> - 网易云API网关</li>
          <li><strong>NeteaseApiService</strong> - API调用封装</li>
          <li><strong>AIProxyController</strong> - DeepSeek AI代理</li>
          <li><strong>CookieManagerService</strong> - VIP Cookie管理</li>
          <li><strong>UserService</strong> - 用户业务逻辑</li>
        </ul>
      </div>
      
      <div class="info-card">
        <h3>🟢 Node.js API层</h3>
        <ul>
          <li><strong>NeteaseCloudMusicApi</strong> :3000</li>
          <li>搜索/歌曲/歌词/登录</li>
          <li>代理网易云官方API</li>
          <li>Cookie认证转发</li>
        </ul>
      </div>
      
      <div class="info-card">
        <h3>🤖 AI服务层</h3>
        <ul>
          <li><strong>DeepSeek API</strong> - 大模型对话</li>
          <li>智能音乐推荐</li>
          <li>自然语言控制播放</li>
          <li>流式响应 (SSE)</li>
        </ul>
      </div>
      
      <div class="info-card">
        <h3>🐍 AI算力层 (PC-B)</h3>
        <ul>
          <li><strong>Python/Ray</strong> - AI服务 :8085</li>
          <li>消费 RabbitMQ 任务</li>
          <li>反向调用 PC-A 获取MP3</li>
          <li>RVC音色转换</li>
        </ul>
      </div>
      
      <div class="info-card">
        <h3>🌐 外部服务</h3>
        <ul>
          <li><strong>网易云音乐官方API</strong></li>
          <li>音乐数据/用户信息</li>
          <li>VIP歌曲URL获取</li>
        </ul>
      </div>
    </div>
    
    <div v-if="!isFullscreen" class="flow-diagram">
      <h3>🔄 核心调用链路</h3>
      <div class="flow-steps">
        <div class="flow-step">
          <div class="step-num">1</div>
          <div class="step-content">
            <strong>用户搜索</strong>
            <p>Browser → NeteaseApiController → NeteaseApiService → Node.js API → 网易云官方</p>
          </div>
        </div>
        <div class="flow-step">
          <div class="step-num">2</div>
          <div class="step-content">
            <strong>缓存策略</strong>
            <p>搜索结果 → Redis缓存 (2小时) / Cookie → CookieManagerService</p>
          </div>
        </div>
        <div class="flow-step">
          <div class="step-num">3</div>
          <div class="step-content">
            <strong>AI对话</strong>
            <p>Browser → AIProxyController → DeepSeek API → 智能推荐/控制</p>
          </div>
        </div>
        <div class="flow-step">
          <div class="step-num">4</div>
          <div class="step-content">
            <strong>AI任务</strong>
            <p>PC-A → RabbitMQ → PC-B (RVC音色转换)</p>
          </div>
        </div>
        <div class="flow-step">
          <div class="step-num">5</div>
          <div class="step-content">
            <strong>反向调用</strong>
            <p>PC-B → NeteaseApiController.song-url → 获取MP3 URL</p>
          </div>
        </div>
        <div class="flow-step">
          <div class="step-num">6</div>
          <div class="step-content">
            <strong>数据持久化</strong>
            <p>UserService → MySQL (用户/歌单/播放历史)</p>
          </div>
        </div>
      </div>
    </div>
    
    <div v-if="!isFullscreen" class="api-list">
      <h3>📡 主要API端点</h3>
      <div class="api-groups">
        <div class="api-group">
          <h4>NeteaseApiController (/api/netease/*)</h4>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/search</span>
            <span class="api-desc">搜索音乐</span>
          </div>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/song/url</span>
            <span class="api-desc">获取歌曲URL</span>
          </div>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/lyric</span>
            <span class="api-desc">获取歌词</span>
          </div>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/playlist/detail</span>
            <span class="api-desc">歌单详情</span>
          </div>
          <div class="api-items">
            <span class="api-tag post">POST</span>
            <span class="api-path">/cookie/refresh</span>
            <span class="api-desc">刷新VIP Cookie</span>
          </div>
        </div>
        <div class="api-group">
          <h4>AIProxyController (/api/ai/*)</h4>
          <div class="api-items">
            <span class="api-tag post">POST</span>
            <span class="api-path">/chat</span>
            <span class="api-desc">AI对话</span>
          </div>
          <div class="api-items">
            <span class="api-tag post">POST</span>
            <span class="api-path">/chat/stream</span>
            <span class="api-desc">流式AI对话 (SSE)</span>
          </div>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/health</span>
            <span class="api-desc">健康检查</span>
          </div>
        </div>
        <div class="api-group">
          <h4>内部接口 (/api/internal/*)</h4>
          <div class="api-items">
            <span class="api-tag get">GET</span>
            <span class="api-path">/song-url</span>
            <span class="api-desc">PC-B反向调用获取MP3</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.topology-page {
  display: flex;
  flex-direction: column;
  gap: 16px;
  height: 100%;
  overflow-y: auto;
  transition: all 0.3s ease;
}

.topology-page.fullscreen {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  z-index: 9999;
  background: linear-gradient(135deg, #1a1f2e 0%, #0f1419 100%);
  padding: 16px;
}

.topology-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.title-section h2 {
  margin: 0;
  color: #e2e8f0;
  font-size: 16px;
}

.subtitle {
  margin: 2px 0 0;
  color: #718096;
  font-size: 12px;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 16px;
}

.legend {
  display: flex;
  gap: 16px;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #a0aec0;
}

.dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
}

.dot.healthy { background: #48bb78; }
.dot.warning { background: #ecc94b; }
.dot.error { background: #f56565; }
.dot.offline { background: #718096; }

.topology-container {
  height: 380px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  overflow: hidden;
  transition: all 0.3s ease;
}

.topology-container.fullscreen {
  height: calc(100vh - 100px);
  border-radius: 16px;
}

.chart {
  width: 100%;
  height: 100%;
}

.architecture-info {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 12px;
}

.info-card {
  padding: 12px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.info-card h3 {
  margin: 0 0 8px;
  font-size: 13px;
  color: #e2e8f0;
}

.info-card ul {
  margin: 0;
  padding-left: 14px;
  list-style: none;
}

.info-card li {
  font-size: 11px;
  color: #a0aec0;
  margin-bottom: 4px;
  position: relative;
}

.info-card li::before {
  content: '•';
  position: absolute;
  left: -10px;
  color: #667eea;
}

.info-card li strong {
  color: #e2e8f0;
}

.flow-diagram {
  padding: 12px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.flow-diagram h3 {
  margin: 0 0 12px;
  font-size: 13px;
  color: #e2e8f0;
}

.flow-steps {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 10px;
}

.flow-step {
  display: flex;
  gap: 10px;
  padding: 10px;
  background: rgba(102, 126, 234, 0.1);
  border-radius: 8px;
  border: 1px solid rgba(102, 126, 234, 0.2);
}

.step-num {
  width: 24px;
  height: 24px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
  color: #fff;
  font-size: 12px;
  flex-shrink: 0;
}

.step-content strong {
  display: block;
  color: #e2e8f0;
  font-size: 12px;
  margin-bottom: 2px;
}

.step-content p {
  margin: 0;
  color: #718096;
  font-size: 10px;
}

.api-list {
  padding: 12px;
  background: rgba(26, 32, 44, 0.6);
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.api-list h3 {
  margin: 0 0 12px;
  font-size: 13px;
  color: #e2e8f0;
}

.api-groups {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 12px;
}

.api-group {
  padding: 10px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 8px;
}

.api-group h4 {
  margin: 0 0 8px;
  font-size: 11px;
  color: #667eea;
  font-weight: 600;
}

.api-items {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
}

.api-tag {
  padding: 2px 6px;
  border-radius: 4px;
  font-size: 10px;
  font-weight: 600;
  min-width: 36px;
  text-align: center;
}

.api-tag.get {
  background: rgba(72, 187, 120, 0.2);
  color: #48bb78;
}

.api-tag.post {
  background: rgba(236, 201, 75, 0.2);
  color: #ecc94b;
}

.api-path {
  font-family: monospace;
  font-size: 11px;
  color: #e2e8f0;
}

.api-desc {
  font-size: 10px;
  color: #718096;
}
.async-log-window {
  position: absolute;
  bottom: 20px;
  right: 20px;
  width: 450px;
  max-height: 300px;
  background: rgba(0, 0, 0, 0.85);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.5);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  backdrop-filter: blur(10px);
  z-index: 100;
}

.log-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 12px;
  background: rgba(255, 255, 255, 0.05);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.log-title {
  color: #e2e8f0;
  font-size: 12px;
  font-weight: bold;
}

.log-count {
  color: #718096;
  font-size: 11px;
}

.log-content {
  flex: 1;
  overflow-y: auto;
  padding: 8px;
  font-family: 'Courier New', monospace;
  font-size: 11px;
  max-height: 260px;
}

.log-content::-webkit-scrollbar {
  width: 6px;
}

.log-content::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.2);
  border-radius: 3px;
}

.log-entry {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 8px;
  margin-bottom: 2px;
  background: rgba(255, 255, 255, 0.03);
  border-left: 3px solid;
  border-radius: 2px;
  animation: slideIn 0.3s ease;
}

@keyframes slideIn {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

.log-timestamp {
  color: #718096;
  font-size: 10px;
  white-space: nowrap;
}

.log-source {
  font-weight: bold;
  min-width: 80px;
  text-align: center;
  padding: 1px 4px;
  border-radius: 3px;
  background: rgba(255, 255, 255, 0.1);
  font-size: 10px;
}

.log-message {
  color: #a0aec0;
  flex: 1;
  word-break: break-all;
}

.log-type {
  font-size: 9px;
  padding: 1px 4px;
  border-radius: 3px;
  text-transform: uppercase;
  font-weight: bold;
}

.log-type.info {
  background: rgba(72, 187, 120, 0.3);
  color: #48bb78;
}

.log-type.warn {
  background: rgba(236, 201, 75, 0.3);
  color: #ecc94b;
}

.log-type.error {
  background: rgba(245, 101, 101, 0.3);
  color: #f56565;
}

.log-type.debug {
  background: rgba(159, 122, 234, 0.3);
  color: #9f7aea;
}
</style>
