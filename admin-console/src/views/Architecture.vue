<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed } from 'vue'
import * as echarts from 'echarts'
import { FullScreen, Close, Grid, Connection } from '@element-plus/icons-vue'

const chartRef = ref<HTMLElement>()
const containerRef = ref<HTMLElement>()
let chart: echarts.ECharts | null = null

const isFullscreen = ref(false)
const viewMode = ref<'layered' | 'flow'>('layered')
const isPcbExpanded = ref(false)

const aiTasks = ref<any[]>([])
const selectedTask = ref<any>(null)

interface TaskStage {
  name: string
  status: 'pending' | 'running' | 'completed' | 'failed'
  duration: number
}

interface AITask {
  taskId: string
  songName: string
  status: string
  currentStage: string
  progress: number
  submittedAt: number
  updatedAt: number
  stages: TaskStage[]
}

const stageNames: Record<string, string> = {
  LYRICS_GENERATION: '歌词生成',
  DEEPSEEK_COMPOSE: 'DeepSeek作曲',
  MUSICGEN_COMPOSE: 'MusicGen编曲',
  SOVITS_INFERENCE: 'So-VITS演唱',
  MIXING: '自动混音',
  COMPLETED: '完成'
}

const stageOrder = ['LYRICS_GENERATION', 'DEEPSEEK_COMPOSE', 'MUSICGEN_COMPOSE', 'SOVITS_INFERENCE', 'MIXING', 'COMPLETED']

const layerColors = {
  presentation: '#667eea',
  controller: '#f093fb', 
  service: '#4fd1c5',
  dao: '#f6ad55',
  infrastructure: '#fc8181',
  external: '#805ad5'
}

const flowColors = {
  sync: '#48bb78',
  async: '#ed8936', 
  cache: '#9f7aea',
  external: '#4299e1',
  internal: '#38b2ac'
}

const pageApiMapping = {
  'index.jsp': ['netease-ctrl:/search', 'netease-ctrl:/personalized', 'netease-ctrl:/top/song', 'netease-ctrl:/playlist/detail'],
  'search-results.jsp': ['netease-ctrl:/search', 'netease-ctrl:/search/hot/detail', 'netease-ctrl:/search/suggest'],
  'song-detail.jsp': ['netease-ctrl:/song/detail', 'netease-ctrl:/song/url', 'netease-ctrl:/lyric', 'netease-ctrl:/comment/music', 'netease-ctrl:/simi/song'],
  'playlist.jsp': ['netease-ctrl:/playlist/detail', 'netease-ctrl:/playlist/track/all', 'netease-ctrl:/comment/playlist'],
  'playlist-detail.jsp': ['netease-ctrl:/playlist/detail', 'netease-ctrl:/playlist/track/all', 'netease-ctrl:/playlist/detail/rcmd/get'],
  'artist.jsp': ['netease-ctrl:/artist/detail', 'netease-ctrl:/artist/songs', 'netease-ctrl:/artist/mv', 'netease-ctrl:/artist/album'],
  'artist-detail.jsp': ['netease-ctrl:/artist/detail', 'netease-ctrl:/artist/desc', 'netease-ctrl:/artist/follow/count'],
  'album-detail.jsp': ['netease-ctrl:/album', 'netease-ctrl:/album/detail/dynamic', 'netease-ctrl:/album/privilege'],
  'mv.jsp': ['netease-ctrl:/mv/detail', 'netease-ctrl:/mv/url', 'netease-ctrl:/simi/mv'],
  'mv-detail.jsp': ['netease-ctrl:/mv/detail', 'netease-ctrl:/mv/url', 'netease-ctrl:/comment/mv'],
  'profile.jsp': ['user-ctrl:/api/user/profile', 'user-ctrl:/api/user/favorites', 'netease-ctrl:/user/playlist'],
  'login.jsp': ['netease-ctrl:/login/cellphone', 'netease-ctrl:/login', 'netease-ctrl:/login/qr/key', 'netease-ctrl:/captcha/sent'],
  'register.jsp': ['netease-ctrl:/register/cellphone', 'netease-ctrl:/register', 'netease-ctrl:/cellphone/existence/check'],
  'my-music.jsp': ['user-ctrl:/api/user/profile', 'netease-ctrl:/user/playlist', 'netease-ctrl:/likelist', 'netease-ctrl:/record/recent/song'],
  'favorite.jsp': ['netease-ctrl:/likelist', 'netease-ctrl:/album/sublist', 'netease-ctrl:/artist/sublist', 'netease-ctrl:/mv/sublist'],
  'karaoke.jsp': ['ai-ctrl:/api/ai/chat', 'ai-ctrl:/api/ai/chat/stream', 'netease-ctrl:/song/url'],
  'voice-clone.jsp': ['internal-ctrl:/api/internal/voice-clone', 'internal-ctrl:/api/internal/upload-finished-audio'],
  'voice-detail.jsp': ['internal-ctrl:/api/internal/results', 'internal-ctrl:/api/internal/status'],
  'voice-upload.jsp': ['upload-ctrl:/api/upload/audio', 'internal-ctrl:/api/internal/submit-task'],
  'podcast.jsp': ['netease-ctrl:/dj/category/recommend', 'netease-ctrl:/dj/recommend', 'netease-ctrl:/dj/personalize/recommend'],
  'podcast-detail.jsp': ['netease-ctrl:/dj/detail', 'netease-ctrl:/dj/program', 'netease-ctrl:/dj/program/detail'],
  'radio.jsp': ['netease-ctrl:/dj/catelist', 'netease-ctrl:/dj/radio/hot', 'netease-ctrl:/dj/toplist'],
  'radio-detail.jsp': ['netease-ctrl:/dj/detail', 'netease-ctrl:/dj/program', 'netease-ctrl:/dj/subscriber'],
  'video.jsp': ['netease-ctrl:/video/timeline/recommend', 'netease-ctrl:/video/category/list', 'netease-ctrl:/video/group/list'],
  'video-detail.jsp': ['netease-ctrl:/video/detail', 'netease-ctrl:/video/url', 'netease-ctrl:/related/allvideo'],
  'toplist.jsp': ['netease-ctrl:/top/list', 'netease-ctrl:/toplist/detail', 'netease-ctrl:/toplist/artist'],
  'new-songs.jsp': ['netease-ctrl:/top/song', 'netease-ctrl:/personalized/newsong', 'netease-ctrl:/album/newest'],
  'featured-playlists.jsp': ['netease-ctrl:/top/playlist/highquality', 'netease-ctrl:/top/playlist', 'netease-ctrl:/playlist/catlist'],
  'hot-playlists.jsp': ['netease-ctrl:/playlist/hot', 'netease-ctrl:/top/playlist/highquality', 'netease-ctrl:/personalized'],
  'playlist-categories.jsp': ['netease-ctrl:/playlist/catlist', 'netease-ctrl:/playlist/hot'],
  'genre.jsp': ['netease-ctrl:/playlist/catlist', 'netease-ctrl:/top/playlist'],
  'genre-detail.jsp': ['netease-ctrl:/top/playlist', 'netease-ctrl:/playlist/highquality/tags'],
  'edit-profile.jsp': ['user-ctrl:/api/user/update', 'netease-ctrl:/user/update', 'netease-ctrl:/avatar/upload'],
  'user-detail.jsp': ['netease-ctrl:/user/detail', 'netease-ctrl:/user/event', 'netease-ctrl:/user/level'],
  'user-contents.jsp': ['netease-ctrl:/user/event', 'netease-ctrl:/event', 'netease-ctrl:/topic/detail'],
  'topic-detail.jsp': ['netease-ctrl:/topic/detail', 'netease-ctrl:/comment/event', 'netease-ctrl:/event/forward'],
  'program-detail.jsp': ['netease-ctrl:/dj/program/detail', 'netease-ctrl:/dj/program/toplist', 'netease-ctrl:/comment/dj'],
  'classical-detail.jsp': ['netease-ctrl:/album', 'netease-ctrl:/artist/detail', 'netease-ctrl:/song/detail'],
  'album.jsp': ['netease-ctrl:/album/new', 'netease-ctrl:/album/newest', 'netease-ctrl:/top/album'],
  'album-all.jsp': ['netease-ctrl:/album/list', 'netease-ctrl:/album/list/style'],
  'onboarding.jsp': ['user-ctrl:/api/user/register', 'netease-ctrl:/activate/init/profile'],
  'common.jsp': ['netease-ctrl:/login/status', 'netease-ctrl:/logout'],
  'index-entry.jsp': ['netease-ctrl:/homepage/dragon/ball', 'netease-ctrl:/homepage/block/page'],
  'my-playlist-detail.jsp': ['playlist-ctrl:/api/playlist/create', 'playlist-ctrl:/api/playlist/update', 'netease-ctrl:/playlist/tracks'],
  'test-profile.jsp': ['user-ctrl:/api/user/test', 'user-ctrl:/api/user/debug'],
  'test_login.jsp': ['netease-ctrl:/login/status', 'netease-ctrl:/login/refresh']
}

const apiGroups = {
  'netease-ctrl': {
    name: 'NeteaseApiController',
    desc: '118个接口',
    apis: ['/search', '/song/detail', '/song/url', '/lyric', '/playlist/detail', '/album', '/artist/detail', 
           '/personalized', '/top/song', '/comment/music', '/login/cellphone', '/user/playlist', '/mv/detail']
  },
  'ai-ctrl': {
    name: 'AIProxyController', 
    desc: 'DeepSeek AI',
    apis: ['/chat', '/chat/stream', '/recommend']
  },
  'user-ctrl': {
    name: 'UserController',
    desc: '用户管理',
    apis: ['/profile', '/favorites', '/update', '/register', '/test']
  },
  'music-ctrl': {
    name: 'MusicController',
    desc: '音乐管理',
    apis: ['/list', '/detail', '/update', '/delete']
  },
  'playlist-ctrl': {
    name: 'PlaylistController',
    desc: '歌单管理',
    apis: ['/create', '/update', '/delete', '/sync']
  },
  'internal-ctrl': {
    name: 'InternalApiController',
    desc: '内部通信',
    apis: ['/voice-clone', '/upload-finished-audio', '/results', '/status', '/submit-task']
  },
  'upload-ctrl': {
    name: 'UploadController',
    desc: '文件上传',
    apis: ['/audio', '/image', '/avatar']
  }
}

// ==================== 流动粒子动画系统 (使用 convertToPixel) ====================
interface FlowParticle {
  id: string
  sourceId: string
  targetId: string
  progress: number
  speed: number
  color: string
  size: number
}

let particles: FlowParticle[] = []
let particleAnimationId: number | null = null
let particleGraphics: any[] = []

// 初始化粒子
function initParticles(nodes: any[], links: any[]) {
  particles = []
  
  // 为每条连线创建多个粒子
  links.forEach((link, linkIndex) => {
    const particleCount = 2 + Math.floor(Math.random() * 2) // 2-3 个粒子
    
    for (let i = 0; i < particleCount; i++) {
      particles.push({
        id: `particle-${linkIndex}-${i}`,
        sourceId: link.source,
        targetId: link.target,
        progress: Math.random(), // 随机初始位置
        speed: 0.003 + Math.random() * 0.004, // 随机速度
        color: link.lineStyle?.color || '#fff',
        size: 4 + Math.random() * 2
      })
    }
  })
}

// 更新粒子位置 - 使用 convertToPixel 转换坐标
function updateParticles() {
  if (!chart) return
  
  try {
    // 更新粒子进度
    particles.forEach(particle => {
      particle.progress += particle.speed
      if (particle.progress > 1) {
        particle.progress = 0
      }
    })
    
    // 获取 graph 系列
    const option = chart.getOption()
    if (!option || !option.series) return
    
    const series = (option.series as any[])?.find((s: any) => s.type === 'graph')
    if (!series || !series.data) return
    
    const nodeMap = new Map((series.data as any[]).map((n: any) => [n.id, n]))
    
    // 使用 convertToPixel 获取节点的实际渲染位置
    const particleElements = particles.map(particle => {
      const sourceNode = nodeMap.get(particle.sourceId)
      const targetNode = nodeMap.get(particle.targetId)
      
      if (!sourceNode || !targetNode) return null
      
      // 使用 convertToPixel 转换坐标（关键！）
      const sourcePos = chart?.convertToPixel({ seriesIndex: 0 }, [sourceNode.x, sourceNode.y])
      const targetPos = chart?.convertToPixel({ seriesIndex: 0 }, [targetNode.x, targetNode.y])
      
      if (!sourcePos || !targetPos) return null
      
      // 计算粒子当前位置（线性插值）
      const t = particle.progress
      const x = sourcePos[0] + (targetPos[0] - sourcePos[0]) * t
      const y = sourcePos[1] + (targetPos[1] - sourcePos[1]) * t
      
      return {
        type: 'circle',
        id: particle.id,
        shape: { r: particle.size },
        position: [x, y],
        style: {
          fill: particle.color,
          shadowBlur: 10,
          shadowColor: particle.color,
          opacity: 0.9
        },
        z: 100,
        zlevel: 2
      }
    }).filter(Boolean)
    
    // 更新 graphic
    chart.setOption({
      graphic: particleElements
    })
  } catch (e) {
    // 忽略错误，避免影响图表渲染
    console.debug('粒子更新失败:', e)
  }
}

// 动画循环
function startParticleAnimation() {
  if (particleAnimationId) {
    cancelAnimationFrame(particleAnimationId)
  }
  
  function animate() {
    if (!chart) return
    updateParticles()
    particleAnimationId = requestAnimationFrame(animate)
  }
  
  animate()
}

function stopParticleAnimation() {
  if (particleAnimationId) {
    cancelAnimationFrame(particleAnimationId)
    particleAnimationId = null
  }
}

function generateClusterNodes() {
  const nodes: any[] = []
  const links: any[] = []
  const centerX = 500
  const centerY = 400
  
  const pageNodes = Object.keys(pageApiMapping).map((page, index) => {
    const angle = (index / Object.keys(pageApiMapping).length) * Math.PI * 2
    const radius = 420
    return {
      id: `page-${index}`,
      name: page.replace('.jsp', ''),
      x: centerX + Math.cos(angle) * radius,
      y: centerY + Math.sin(angle) * radius,
      symbolSize: 25,
      category: 'page',
      itemStyle: {
        color: layerColors.presentation,
        borderColor: '#fff',
        borderWidth: 2,
        shadowBlur: 15,
        shadowColor: layerColors.presentation + '60'
      },
      label: {
        show: true,
        position: 'inside',
        color: '#fff',
        fontSize: 7,
        fontWeight: 'bold',
        formatter: function(params: any) {
          const name = params.name.replace(/-/g, '\n')
          return name.length > 8 ? name.substring(0, 6) + '..' : name
        }
      },
      data: { name: page, type: 'jsp', apis: pageApiMapping[page as keyof typeof pageApiMapping] }
    }
  })
  
  const apiControllerNodes = Object.entries(apiGroups).map(([key, group], index) => {
    const angle = (index / Object.keys(apiGroups).length) * Math.PI * 2 + Math.PI
    const radius = 200
    return {
      id: key,
      name: group.name,
      x: centerX + Math.cos(angle) * radius,
      y: centerY + Math.sin(angle) * radius,
      symbolSize: 55,
      category: 'controller',
      itemStyle: {
        color: layerColors.controller,
        borderColor: '#fff',
        borderWidth: 3,
        shadowBlur: 25,
        shadowColor: layerColors.controller + '80'
      },
      label: {
        show: true,
        position: 'inside',
        color: '#fff',
        fontSize: 10,
        fontWeight: 'bold',
        formatter: group.name.replace('Controller', '')
      },
      data: { name: group.name, desc: group.desc, apis: group.apis }
    }
  })
  
  pageNodes.forEach((pageNode, pageIndex) => {
    const apis = pageNode.data.apis
    if (apis && Array.isArray(apis)) {
      apis.forEach((apiCall: string) => {
        if (typeof apiCall === 'string') {
          const [controllerId] = apiCall.split(':')
          const targetNode = apiControllerNodes.find(n => n.id === controllerId)
          if (targetNode) {
            links.push({
              source: pageNode.id,
              target: targetNode.id,
              value: apiCall.split(':')[1],
              lineStyle: {
                color: flowColors.sync,
                width: 1,
                curveness: 0.3,
                opacity: 0.6
              }
            })
          }
        }
      })
    }
  })
  
  const serviceNodes = [
    { id: 'netease-svc', name: 'NeteaseApiService', x: centerX - 380, y: centerY - 500, desc: 'API封装' },
    { id: 'cookie-svc', name: 'CookieManager', x: centerX - 190, y: centerY - 580, desc: 'VIP Cookie' },
    { id: 'user-svc', name: 'UserService', x: centerX + 95, y: centerY - 560, desc: '用户业务' },
    { id: 'music-svc', name: 'MusicService', x: centerX + 285, y: centerY - 500, desc: '音乐业务' },
    { id: 'playlist-svc', name: 'PlaylistService', x: centerX + 380, y: centerY - 560, desc: '歌单业务' }
  ].map(svc => ({
    ...svc,
    symbolSize: 40,
    category: 'service',
    itemStyle: {
      color: layerColors.service,
      borderColor: '#fff',
      borderWidth: 2,
      shadowBlur: 20,
      shadowColor: layerColors.service + '60'
    },
    label: {
      show: true,
      position: 'inside',
      color: '#fff',
      fontSize: 9,
      fontWeight: 'bold'
    },
    data: { name: svc.name, desc: svc.desc }
  }))
  
  const infraNodes = [
    { id: 'mysql', name: 'MySQL', x: centerX - 480, y: centerY + 560, desc: '数据库' },
    { id: 'redis', name: 'Redis', x: centerX - 100, y: centerY + 600, desc: '缓存' },
    { id: 'rabbitmq', name: 'RabbitMQ', x: centerX + 190, y: centerY + 560, desc: '消息队列' },
    { id: 'nodejs', name: 'Node.js', x: centerX + 480, y: centerY + 520, desc: 'API代理' }
  ].map(infra => ({
    ...infra,
    symbolSize: 45,
    category: 'infrastructure',
    itemStyle: {
      color: layerColors.infrastructure,
      borderColor: '#fff',
      borderWidth: 2,
      shadowBlur: 20,
      shadowColor: layerColors.infrastructure + '60'
    },
    label: {
      show: true,
      position: 'inside',
      color: '#fff',
      fontSize: 10,
      fontWeight: 'bold'
    },
    data: { name: infra.name, desc: infra.desc }
  }))
  
  const externalNodes = [
    { id: 'netease-official', name: '网易云官方', x: centerX + 650, y: centerY + 650, desc: '官方API' },
    { id: 'deepseek', name: 'DeepSeek', x: centerX + 900, y: centerY + 500, desc: 'AI大模型' },
    { id: 'pc-b', name: 'PC-B AI', x: centerX + 380, y: centerY + 700, desc: 'AI算力' }
  ].map(ext => ({
    ...ext,
    symbolSize: 50,
    category: 'external',
    itemStyle: {
      color: layerColors.external,
      borderColor: '#fff',
      borderWidth: 3,
      shadowBlur: 25,
      shadowColor: layerColors.external + '60'
    },
    label: {
      show: true,
      position: 'inside',
      color: '#fff',
      fontSize: 10,
      fontWeight: 'bold'
    },
    data: { name: ext.name, desc: ext.desc }
  }))
  
  serviceNodes.forEach(svc => {
    links.push({
      source: 'netease-ctrl',
      target: svc.id,
      lineStyle: { color: flowColors.internal, width: 2, curveness: 0.2, type: 'dashed' }
    })
  })
  
  infraNodes.forEach(infra => {
    const targetService = serviceNodes[Math.floor(Math.random() * serviceNodes.length)]
    links.push({
      source: targetService.id,
      target: infra.id,
      lineStyle: { 
        color: infra.id === 'redis' ? flowColors.cache : flowColors.sync, 
        width: 2, 
        curveness: 0.2 
      }
    })
  })
  
  links.push({
    source: 'nodejs',
    target: 'netease-official',
    lineStyle: { color: flowColors.external, width: 3, curveness: 0.3 }
  })
  
  links.push({
    source: 'ai-ctrl',
    target: 'deepseek',
    lineStyle: { color: flowColors.external, width: 3, curveness: 0.3 }
  })
  
  links.push({
    source: 'rabbitmq',
    target: 'pc-b',
    lineStyle: { color: flowColors.async, width: 2, curveness: 0.3, type: 'dashed' }
  })
  
  return { nodes: [...pageNodes, ...apiControllerNodes, ...serviceNodes, ...infraNodes, ...externalNodes], links }
}

function generateLayeredNodes() {
  const nodes: any[] = []
  const links: any[] = []
  
  const layers = [
    { name: '前端层', y: 80, color: layerColors.presentation, items: [
      { id: 'jsp-cluster', name: 'JSP页面\n(46个)', x: 280, desc: 'index, search, detail...' },
      { id: 'vue-admin', name: 'Vue3 Admin\n(7模块)', x: 500, desc: 'Dashboard, Topology...' },
      { id: 'js-modules', name: 'JS模块\n(40+)', x: 720, desc: 'audio, player, search...' }
    ]},
    { name: 'API层', y: 220, color: layerColors.controller, items: [
      { id: 'netease-ctrl', name: 'NeteaseApi\n(118接口)', x: 180, desc: '搜索/歌曲/歌单/登录' },
      { id: 'ai-ctrl', name: 'AIProxy', x: 340, desc: 'DeepSeek对话' },
      { id: 'user-ctrl', name: 'User', x: 480, desc: '用户管理' },
      { id: 'music-ctrl', name: 'Music', x: 620, desc: '音乐管理' },
      { id: 'playlist-ctrl', name: 'Playlist', x: 760, desc: '歌单管理' },
      { id: 'internal-ctrl', name: 'Internal', x: 900, desc: '内部通信' }
    ]},
    { name: '业务层', y: 400, color: layerColors.service, items: [
      { id: 'netease-svc', name: 'NeteaseService', x: 260, desc: 'API封装' },
      { id: 'cookie-svc', name: 'CookieManager', x: 460, desc: 'VIP管理' },
      { id: 'user-svc', name: 'UserService', x: 660, desc: '用户业务' },
      { id: 'playlist-svc', name: 'PlaylistService', x: 860, desc: '歌单业务' }
    ]},
    { name: '数据层', y: 560, color: layerColors.dao, items: [
      { id: 'user-repo', name: 'UserRepo', x: 280, desc: '用户数据' },
      { id: 'playlist-repo', name: 'PlaylistRepo', x: 500, desc: '歌单数据' },
      { id: 'music-dao', name: 'MusicDAO', x: 720, desc: '音乐数据' },
      { id: 'redis-svc', name: 'RedisService', x: 920, desc: '缓存服务' }
    ]},
    { name: '基础设施', y: 720, color: layerColors.infrastructure, items: [
      { id: 'mysql', name: 'MySQL', x: 220, desc: '数据库' },
      { id: 'redis', name: 'Redis', x: 440, desc: '缓存' },
      { id: 'rabbitmq', name: 'RabbitMQ', x: 660, desc: '消息队列' },
      { id: 'nodejs', name: 'Node.js', x: 880, desc: 'API代理' }
    ]}
  ]
  
  layers.forEach((layer, layerIndex) => {
    layer.items.forEach(item => {
      nodes.push({
        id: item.id,
        name: item.name,
        x: item.x,
        y: layer.y + (Math.random() - 0.5) * 30,
        symbolSize: item.name.includes('\n') ? 50 : 40,
        category: layer.name,
        itemStyle: {
          color: layer.color,
          borderColor: '#fff',
          borderWidth: 2,
          shadowBlur: 20,
          shadowColor: layer.color + '80'
        },
        label: {
          show: true,
          position: 'inside',
          color: '#fff',
          fontSize: 10,
          fontWeight: 'bold',
          formatter: item.name
        },
        data: { name: item.name, desc: item.desc, layer: layer.name }
      })
    })
  })
  
  const externalNodes = [
    { id: 'netease-official', name: '网易云官方', x: 100, y: 880, desc: 'music.163.com' },
    { id: 'deepseek', name: 'DeepSeek AI', x: 500, y: 880, desc: '大模型' }
  ]

  if (!isPcbExpanded.value) {
    externalNodes.push({ id: 'pc-b', name: 'PC-B', x: 900, y: 880, desc: 'AI算力' })
  } else {
    nodes.push({
      id: 'pc-b-container',
      name: 'PC-B 宿主',
      x: 900,
      y: 880,
      symbolSize: 70,
      category: '外部服务',
      itemStyle: {
        color: layerColors.external,
        borderColor: '#fff',
        borderWidth: 3,
        shadowBlur: 25,
        shadowColor: layerColors.external + '80'
      },
      label: {
        show: true,
        position: 'inside',
        color: '#fff',
        fontSize: 11,
        fontWeight: 'bold'
      },
      data: { name: 'PC-B 宿主', desc: 'AI算力节点' }
    })

    const pcbSubNodes = [
      { id: 'sovits-engine', name: 'So-VITS\n推理器', x: 720, y: 780, desc: '音色渲染' },
      { id: 'musicgen-engine', name: 'MusicGen\n编曲机', x: 900, y: 780, desc: '编曲生成' },
      { id: 'mixer', name: '自动混音', x: 1080, y: 780, desc: '混音输出' }
    ]

    pcbSubNodes.forEach(sub => {
      nodes.push({
        id: sub.id,
        name: sub.name,
        x: sub.x,
        y: sub.y,
        symbolSize: 45,
        category: 'AI引擎',
        itemStyle: {
          color: '#805ad5',
          borderColor: '#fff',
          borderWidth: 2,
          shadowBlur: 20,
          shadowColor: '#805ad580'
        },
        label: {
          show: true,
          position: 'inside',
          color: '#fff',
          fontSize: 10,
          fontWeight: 'bold'
        },
        data: { name: sub.name, desc: sub.desc }
      })
    })
  }
  
  externalNodes.forEach(ext => {
    nodes.push({
      id: ext.id,
      name: ext.name,
      x: ext.x,
      y: ext.y,
      symbolSize: 55,
      category: '外部服务',
      itemStyle: {
        color: layerColors.external,
        borderColor: '#fff',
        borderWidth: 3,
        shadowBlur: 25,
        shadowColor: layerColors.external + '80'
      },
      label: {
        show: true,
        position: 'inside',
        color: '#fff',
        fontSize: 11,
        fontWeight: 'bold'
      },
      data: { name: ext.name, desc: ext.desc }
    })
  })
  
  const flowConnections = [
    { from: 'jsp-cluster', to: 'netease-ctrl', type: 'sync' },
    { from: 'vue-admin', to: 'user-ctrl', type: 'sync' },
    { from: 'js-modules', to: 'music-ctrl', type: 'sync' },
    { from: 'netease-ctrl', to: 'netease-svc', type: 'internal' },
    { from: 'ai-ctrl', to: 'deepseek', type: 'external' },
    { from: 'user-ctrl', to: 'user-svc', type: 'internal' },
    { from: 'music-ctrl', to: 'music-dao', type: 'sync' },
    { from: 'playlist-ctrl', to: 'playlist-svc', type: 'internal' },
    { from: 'internal-ctrl', to: 'rabbitmq', type: 'async' },
    { from: 'netease-svc', to: 'nodejs', type: 'external' },
    { from: 'nodejs', to: 'netease-official', type: 'external' },
    { from: 'user-svc', to: 'user-repo', type: 'sync' },
    { from: 'playlist-svc', to: 'playlist-repo', type: 'sync' },
    { from: 'user-repo', to: 'mysql', type: 'sync' },
    { from: 'music-dao', to: 'mysql', type: 'sync' },
    { from: 'playlist-repo', to: 'mysql', type: 'sync' },
    { from: 'redis-svc', to: 'redis', type: 'cache' },
    { from: 'netease-svc', to: 'redis-svc', type: 'cache' },
    { from: 'rabbitmq', to: 'pc-b', type: 'async' },
    { from: 'pc-b', to: 'internal-ctrl', type: 'async' }
  ]

  if (isPcbExpanded.value) {
    flowConnections.push(
      { from: 'rabbitmq', to: 'pc-b-container', type: 'async' },
      { from: 'pc-b-container', to: 'sovits-engine', type: 'internal' },
      { from: 'pc-b-container', to: 'musicgen-engine', type: 'internal' },
      { from: 'sovits-engine', to: 'mixer', type: 'internal' },
      { from: 'musicgen-engine', to: 'mixer', type: 'internal' },
      { from: 'mixer', to: 'internal-ctrl', type: 'async' }
    )
  }
  
  flowConnections.forEach(conn => {
    links.push({
      source: conn.from,
      target: conn.to,
      lineStyle: {
        color: flowColors[conn.type as keyof typeof flowColors],
        width: conn.type === 'external' ? 3 : 2,
        curveness: 0.2,
        type: conn.type === 'async' ? 'dashed' : 'solid'
      }
    })
  })
  
  return { nodes, links }
}

function initChart() {
  if (!chartRef.value) return
  chart = echarts.init(chartRef.value, undefined, { renderer: 'svg' })
  updateChart()
}

function updateChart() {
  if (!chart) return
  
  const data = viewMode.value === 'flow' ? generateClusterNodes() : generateLayeredNodes()
  
  const categories = [
    { name: '前端层', itemStyle: { color: layerColors.presentation } },
    { name: 'API层', itemStyle: { color: layerColors.controller } },
    { name: '业务层', itemStyle: { color: layerColors.service } },
    { name: '数据层', itemStyle: { color: layerColors.dao } },
    { name: '基础设施', itemStyle: { color: layerColors.infrastructure } },
    { name: '外部服务', itemStyle: { color: layerColors.external } },
    { name: 'page', itemStyle: { color: layerColors.presentation } },
    { name: 'controller', itemStyle: { color: layerColors.controller } },
    { name: 'service', itemStyle: { color: layerColors.service } },
    { name: 'infrastructure', itemStyle: { color: layerColors.infrastructure } },
    { name: 'external', itemStyle: { color: layerColors.external } }
  ]
  
  chart.setOption({
    backgroundColor: 'transparent',
    animation: true,
    animationDuration: 1500,
    animationEasing: 'cubicOut',
    animationDurationUpdate: 1000,
    animationEasingUpdate: 'cubicInOut',
    title: {
      text: viewMode.value === 'flow' ? '页面-API调用关系图' : '系统分层架构图',
      subtext: viewMode.value === 'flow'
        ? '46个JSP页面 → 118个API端点的调用映射'
        : 'Layered Architecture with Natural Distribution',
      left: 'center',
      top: 10,
      textStyle: {
        color: '#e2e8f0',
        fontSize: 24,
        fontWeight: 'bold'
      },
      subtextStyle: {
        color: '#a0aec0',
        fontSize: 14
      }
    },
    tooltip: {
      trigger: 'item',
      formatter: (params: any) => {
        if (params.dataType === 'node') {
          const node = params.data.data
          return `
            <div style="padding: 12px; background: rgba(0,0,0,0.9); border-radius: 8px; border: 1px solid ${params.color};">
              <strong style="font-size: 14px; color: ${params.color};">${node.name.replace('\n', ' ')}</strong><br/>
              <span style="color: #a0aec0; font-size: 12px;">${node.desc || ''}</span>
              ${node.apis ? `<br/><span style="color: #48bb78; font-size: 11px;">关联API: ${node.apis.length}个</span>` : ''}
            </div>
          `
        }
        return ''
      }
    },
    legend: [{
      data: ['前端层', 'API层', '业务层', '数据层', '基础设施', '外部服务'],
      orient: 'vertical',
      left: 10,
      top: 80,
      textStyle: { color: '#e2e8f0', fontSize: 12 }
    }],
    series: [
      {
        type: 'graph',
        layout: 'none',
        roam: true,
        draggable: true,
        center: ['50%', '50%'],
        zoom: 0.75,
        categories: categories,
        emphasis: {
          focus: 'adjacency',
          itemStyle: { shadowBlur: 30, shadowColor: 'rgba(102, 126, 234, 0.8)' },
          lineStyle: { width: 4 }
        },
        data: data.nodes.map((node: any) => ({
          ...node,
          animationDelay: (idx: number) => idx * 50
        })),
        links: data.links.map((link: any, idx: number) => ({
          ...link,
          lineStyle: {
            ...link.lineStyle,
            curveness: link.lineStyle?.curveness || 0.2
          },
          animationDelay: (i: number) => i * 30
        })),
        edgeSymbol: ['circle', 'arrow'],
        edgeSymbolSize: [4, 10],
        lineStyle: { 
          opacity: 0.6, 
          curveness: 0.2,
          width: 2
        },
        z: 10,
        zlevel: 1
      }
    ]
  })
  
  // 初始化并启动粒子动画（两种视图都支持）
  initParticles(data.nodes, data.links)
  startParticleAnimation()
}

function toggleFullscreen() {
  isFullscreen.value = !isFullscreen.value
  setTimeout(() => chart?.resize(), 100)
}

function switchView(mode: 'layered' | 'flow') {
  viewMode.value = mode
  isPcbExpanded.value = false
  
  // 先停止动画并清空粒子
  stopParticleAnimation()
  particleAnimationId = null
  particles = []
  
  // 延迟清空旧的 graphic 元素，避免在渲染过程中调用 setOption
  setTimeout(() => {
    if (chart) {
      chart.setOption({
        graphic: []
      })
    }
  }, 0)
  
  // 更新图表
  updateChart()
}

function togglePcbExpand() {
  console.log('[DEBUG] togglePcbExpand called, current:', isPcbExpanded.value)
  isPcbExpanded.value = !isPcbExpanded.value
  console.log('[DEBUG] togglePcbExpand result:', isPcbExpanded.value)
  
  stopParticleAnimation()
  particleAnimationId = null
  particles = []
  
  setTimeout(() => {
    if (chart) {
      chart.setOption({
        graphic: []
      })
    }
  }, 0)
  
  updateChart()
}

let resizeObserver: ResizeObserver
let ws: WebSocket | null = null
let taskPollingInterval: ReturnType<typeof setInterval> | null = null

async function fetchAITasks() {
  try {
    const response = await fetch('/api/admin/ai/tasks')
    const result = await response.json()
    if (result.success && result.tasks) {
      aiTasks.value = result.tasks
      if (aiTasks.value.length > 0 && !selectedTask.value) {
        selectedTask.value = aiTasks.value.find((t: any) => t.status === 'processing') || aiTasks.value[0]
      }
    }
  } catch (e) {
    console.debug('获取AI任务失败:', e)
  }
}

function connectWebSocket() {
  try {
    const wsUrl = `ws://localhost:8083/api/admin/ws`
    ws = new WebSocket(wsUrl)
    
    ws.onopen = () => {
      console.log('[WS] AI任务监控已连接')
    }
    
    ws.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data)
        if (data.type === 'NODE_REFRESH' && data.data) {
          const nodeData = data.data
          if (nodeData.current_stage) {
            const task = aiTasks.value.find((t: any) => t.taskId === nodeData.task_id)
            if (task) {
              task.currentStage = nodeData.current_stage
              task.progress = nodeData.progress || task.progress
              task.status = nodeData.status || task.status
              task.updatedAt = Date.now()
            }
          }
        }
      } catch (e) {
        console.debug('解析WebSocket消息失败:', e)
      }
    }
    
    ws.onclose = () => {
      console.log('[WS] AI任务监控连接断开，5秒后重连...')
      setTimeout(connectWebSocket, 5000)
    }
    
    ws.onerror = () => {
      console.log('[WS] AI任务监控连接错误')
    }
  } catch (e) {
    console.debug('WebSocket连接失败:', e)
  }
}

function getStageStatus(task: any, stageKey: string): 'pending' | 'running' | 'completed' | 'failed' {
  const stageIndex = stageOrder.indexOf(stageKey)
  const currentIndex = stageOrder.indexOf(task.currentStage)
  
  if (stageIndex < currentIndex) return 'completed'
  if (stageIndex === currentIndex) return 'running'
  return 'pending'
}

function getTaskDuration(task: any): number {
  if (!task.stages) return 0
  return task.stages.reduce((sum: number, s: any) => sum + (s.duration || 0), 0)
}

onMounted(() => {
  initChart()
  
  // 监听图表渲染完成事件
  if (chart) {
    chart.on('finished', () => {
      // 确保有粒子数据且动画未启动
      if (particles.length > 0 && !particleAnimationId) {
        startParticleAnimation()
      }
    })
    
    // 监听 roam 事件（拖拽、缩放）
    chart.on('mousewheel', () => {
      updateParticles()
    })
    
    chart.on('mousedown', () => {
      updateParticles()
    })
    
    chart.on('graphRoam', () => {
      updateParticles()
    })

    chart.on('dblclick', (params: any) => {
      console.log('[DEBUG] dblclick:', params.dataType, params.data?.id, params.data?.name)
      if (params.data?.id === 'pc-b' || params.data?.name === 'PC-B') {
        console.log('[DEBUG] PC-B clicked, toggling expand')
        togglePcbExpand()
      }
    })
  }
  
  resizeObserver = new ResizeObserver(() => chart?.resize())
  if (chartRef.value) resizeObserver.observe(chartRef.value)

  fetchAITasks()
  connectWebSocket()
  taskPollingInterval = setInterval(fetchAITasks, 10000)
})

onUnmounted(() => {
  stopParticleAnimation()
  chart?.dispose()
  resizeObserver?.disconnect()
  if (ws) {
    ws.close()
    ws = null
  }
  if (taskPollingInterval) {
    clearInterval(taskPollingInterval)
    taskPollingInterval = null
  }
})

const pageApiStats = computed(() => {
  const stats: Record<string, number> = {}
  Object.values(pageApiMapping).forEach((apis: any) => {
    if (Array.isArray(apis)) {
      apis.forEach((api: string) => {
        const [controller] = api.split(':')
        stats[controller] = (stats[controller] || 0) + 1
      })
    }
  })
  return stats
})
</script>

<template>
  <div class="architecture-page" :class="{ fullscreen: isFullscreen }">
    <div class="architecture-header">
      <div class="title-section">
        <h2>系统架构可视化</h2>
        <p class="subtitle">{{ viewMode === 'flow' ? '页面-API调用关系' : '分层架构 + 自然分布' }}</p>
      </div>
      <div class="header-actions">
        <div class="view-switcher">
          <el-button 
            :type="viewMode === 'layered' ? 'primary' : 'default'" 
            :icon="Grid"
            @click="switchView('layered')"
          >
            分层架构
          </el-button>
          <el-button 
            :type="viewMode === 'flow' ? 'primary' : 'default'" 
            :icon="Connection"
            @click="switchView('flow')"
          >
            调用关系
          </el-button>
        </div>
        <div class="flow-legend">
          <span class="flow-item sync"><span class="dot"></span> 同步</span>
          <span class="flow-item async"><span class="dot dashed"></span> 异步</span>
          <span class="flow-item cache"><span class="dot"></span> 缓存</span>
          <span class="flow-item external"><span class="dot"></span> 外部</span>
        </div>
        <el-button :icon="isFullscreen ? Close : FullScreen" circle @click="toggleFullscreen" />
        <el-button @click="togglePcbExpand" type="warning" size="small">
          {{ isPcbExpanded ? '收起 PC-B' : '展开 PC-B' }}
        </el-button>
      </div>
    </div>
    
    <div ref="containerRef" class="architecture-container" :class="{ fullscreen: isFullscreen }">
      <div ref="chartRef" class="chart"></div>
    </div>
    
    <div v-if="!isFullscreen" class="info-section">
      <div class="stats-row">
        <div class="stat-card" v-for="(count, controller) in pageApiStats" :key="controller">
          <div class="stat-value">{{ count }}</div>
          <div class="stat-label">{{ apiGroups[controller as keyof typeof apiGroups]?.name || controller }}</div>
        </div>
      </div>

      <div class="pipeline-dashboard" v-if="isPcbExpanded">
        <h3>🤖 AI 生产线追踪</h3>
        <div class="pipeline-container">
          <div class="task-selector" v-if="aiTasks.length > 0">
            <div
              v-for="task in aiTasks"
              :key="task.taskId"
              class="task-item"
              :class="{ active: selectedTask?.taskId === task.taskId, processing: task.status === 'processing' }"
              @click="selectedTask = task"
            >
              <span class="task-name">{{ task.songName }}</span>
              <span class="task-status" :class="task.status">{{ task.status === 'processing' ? '处理中' : '已完成' }}</span>
            </div>
          </div>

          <div class="pipeline-stages" v-if="selectedTask">
            <div class="pipeline-line">
              <div
                v-for="(stage, index) in stageOrder.filter(s => s !== 'COMPLETED')"
                :key="stage"
                class="stage-node"
                :class="getStageStatus(selectedTask, stage)"
              >
                <div class="stage-icon">
                  <span v-if="getStageStatus(selectedTask, stage) === 'completed'">✓</span>
                  <span v-else-if="getStageStatus(selectedTask, stage) === 'running'" class="spinner">◌</span>
                  <span v-else>{{ index + 1 }}</span>
                </div>
                <div class="stage-name">{{ stageNames[stage] }}</div>
                <div class="stage-duration" v-if="selectedTask.stages">
                  {{ selectedTask.stages[index]?.duration || 0 }}s
                </div>
              </div>
            </div>

            <div class="pipeline-progress">
              <div class="progress-bar">
                <div class="progress-fill" :style="{ width: selectedTask.progress + '%' }"></div>
              </div>
              <span class="progress-text">{{ selectedTask.progress }}%</span>
            </div>

            <div class="task-meta">
              <span>任务ID: {{ selectedTask.taskId }}</span>
              <span>耗时: {{ getTaskDuration(selectedTask) }}s</span>
            </div>
          </div>

          <div class="pipeline-empty" v-else>
            <p>暂无AI任务</p>
          </div>
        </div>
      </div>
      
      <div class="mapping-preview">
        <h3>📄 页面-API调用映射示例</h3>
        <div class="mapping-list">
          <div class="mapping-item" v-for="([page, apis]) in Object.entries(pageApiMapping).slice(0, 5)" :key="page">
            <div class="page-name">{{ page }}</div>
            <div class="api-flow">
              <span class="arrow">→</span>
              <span class="api-count">{{ Array.isArray(apis) ? apis.length : 0 }}个API</span>
              <span class="arrow">→</span>
              <span class="controllers">
                {{ Array.isArray(apis) ? [...new Set(apis.map((a: string) => a.split(':')[0]))].join(', ') : 'N/A' }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.architecture-page {
  padding: 20px;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
  min-height: 100vh;
  color: #e2e8f0;
}

.architecture-page.fullscreen {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  z-index: 9999;
  padding: 0;
}

.architecture-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.title-section h2 {
  margin: 0;
  font-size: 28px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.subtitle {
  margin: 5px 0 0 0;
  color: #a0aec0;
  font-size: 14px;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 20px;
}

.view-switcher {
  display: flex;
  gap: 8px;
}

.flow-legend {
  display: flex;
  gap: 15px;
}

.flow-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #cbd5e0;
}

.flow-item .dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
}

.flow-item.sync .dot { background: #48bb78; }
.flow-item.async .dot { 
  background: transparent;
  border: 2px dashed #ed8936;
}
.flow-item.cache .dot { background: #9f7aea; }
.flow-item.external .dot { background: #4299e1; }

.architecture-container {
  background: rgba(0, 0, 0, 0.3);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  overflow: hidden;
  height: 650px;
  margin-bottom: 20px;
}

.architecture-container.fullscreen {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  height: 100vh;
  border-radius: 0;
  margin: 0;
}

.chart {
  width: 100%;
  height: 100%;
}

/* 保持简洁，不添加动画 */

.info-section {
  display: grid;
  grid-template-columns: 1fr 2fr;
  gap: 20px;
}

.stats-row {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px;
}

.stat-card {
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  text-align: center;
}

.stat-value {
  font-size: 28px;
  font-weight: bold;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.stat-label {
  font-size: 12px;
  color: #a0aec0;
  margin-top: 5px;
}

.mapping-preview {
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.mapping-preview h3 {
  margin: 0 0 15px 0;
  font-size: 16px;
  color: #e2e8f0;
}

.mapping-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.mapping-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 12px;
  background: rgba(255, 255, 255, 0.03);
  border-radius: 8px;
  border-left: 3px solid #667eea;
}

.page-name {
  font-weight: 500;
  color: #667eea;
  min-width: 150px;
  font-size: 13px;
}

.api-flow {
  display: flex;
  align-items: center;
  gap: 10px;
  flex: 1;
}

.arrow {
  color: #48bb78;
  font-weight: bold;
}

.api-count {
  background: rgba(72, 187, 120, 0.2);
  color: #48bb78;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 12px;
}

.controllers {
  color: #a0aec0;
  font-size: 12px;
}

.pipeline-dashboard {
  grid-column: 1 / -1;
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.pipeline-dashboard h3 {
  margin: 0 0 15px 0;
  font-size: 16px;
  color: #e2e8f0;
}

.pipeline-container {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.task-selector {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.task-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 15px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  cursor: pointer;
  transition: all 0.3s;
}

.task-item:hover {
  background: rgba(255, 255, 255, 0.1);
}

.task-item.active {
  border-color: #667eea;
  background: rgba(102, 126, 234, 0.2);
}

.task-item.processing .task-status {
  color: #48bb78;
}

.task-name {
  font-size: 13px;
  color: #e2e8f0;
}

.task-status {
  font-size: 11px;
  color: #a0aec0;
}

.pipeline-stages {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.pipeline-line {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  position: relative;
  padding: 0 20px;
}

.pipeline-line::before {
  content: '';
  position: absolute;
  top: 20px;
  left: 60px;
  right: 60px;
  height: 3px;
  background: linear-gradient(90deg, #48bb78 0%, #667eea 100%);
  border-radius: 2px;
}

.stage-node {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  z-index: 1;
}

.stage-icon {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  font-weight: bold;
  background: rgba(255, 255, 255, 0.1);
  border: 3px solid #4a5568;
  color: #a0aec0;
  transition: all 0.3s;
}

.stage-node.completed .stage-icon {
  background: #48bb78;
  border-color: #48bb78;
  color: white;
}

.stage-node.running .stage-icon {
  background: #667eea;
  border-color: #667eea;
  color: white;
  animation: pulse 1.5s infinite;
}

.stage-node.pending .stage-icon {
  background: rgba(255, 255, 255, 0.05);
  border-color: #4a5568;
  color: #718096;
}

@keyframes pulse {
  0%, 100% { box-shadow: 0 0 0 0 rgba(102, 126, 234, 0.7); }
  50% { box-shadow: 0 0 0 10px rgba(102, 126, 234, 0); }
}

.stage-icon .spinner {
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.stage-name {
  font-size: 12px;
  color: #e2e8f0;
  text-align: center;
  max-width: 80px;
}

.stage-duration {
  font-size: 11px;
  color: #718096;
}

.pipeline-progress {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 0 20px;
}

.progress-bar {
  flex: 1;
  height: 8px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
  border-radius: 4px;
  transition: width 0.5s ease;
}

.progress-text {
  font-size: 14px;
  font-weight: bold;
  color: #667eea;
  min-width: 50px;
}

.task-meta {
  display: flex;
  justify-content: space-between;
  padding: 10px 20px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 8px;
  font-size: 12px;
  color: #718096;
}

.pipeline-empty {
  text-align: center;
  padding: 30px;
  color: #718096;
}
</style>
