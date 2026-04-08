import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { SystemStatus, NodeStatus, QueueStatus, RedisStatus, DbStats } from '@/types'

export const useMonitorStore = defineStore('monitor', () => {
  const systemStatus = ref<SystemStatus | null>(null)
  const nodes = ref<NodeStatus[]>([])
  const queues = ref<QueueStatus[]>([])
  const redisInfo = ref<RedisStatus | null>(null)
  const dbStats = ref<DbStats | null>(null)
  const loading = ref(false)
  const lastUpdate = ref<Date | null>(null)
  const wsConnected = ref(false)
  
  let ws: WebSocket | null = null
  let reconnectTimer: ReturnType<typeof setTimeout> | null = null
  let pingInterval: ReturnType<typeof setInterval> | null = null

  const isHealthy = computed(() => {
    if (!nodes.value.length) return true
    return nodes.value.every(n => n.status === 'healthy')
  })

  const alertCount = computed(() => {
    return nodes.value.filter(n => n.status !== 'healthy' && n.status !== 'offline').length +
           queues.value.filter(q => q.messages > 100).length
  })

  function loadDefaultData() {
    systemStatus.value = {
      timestamp: Date.now(),
      uptime: 3600,
      cpuUsage: 35,
      memoryUsage: 48,
      totalRequests: 52341,
      activeConnections: 23,
      onlineUsers: 156,
      aiTasksRunning: 2
    }
    
    nodes.value = [
      {
        id: 'pc-a',
        name: 'PC-A (主服务)',
        type: 'java',
        host: 'localhost',
        port: 8083,
        status: 'healthy',
        cpu: 35,
        memory: 48,
        lastHeartbeat: Date.now(),
        uptime: 3600
      },
      {
        id: 'pc-b',
        name: 'PC-B (AI算力)',
        type: 'python',
        host: '192.168.1.100',
        port: 8085,
        status: 'healthy',
        cpu: 62,
        memory: 55,
        gpu: 78,
        gpuMemory: 45,
        lastHeartbeat: Date.now()
      },
      {
        id: 'redis',
        name: 'Redis 缓存',
        type: 'redis',
        host: 'localhost',
        port: 6379,
        status: 'healthy',
        cpu: 8,
        memory: 12,
        lastHeartbeat: Date.now()
      },
      {
        id: 'rabbitmq',
        name: 'RabbitMQ 消息队列',
        type: 'rabbitmq',
        host: 'localhost',
        port: 5672,
        status: 'healthy',
        cpu: 5,
        memory: 8,
        lastHeartbeat: Date.now()
      }
    ]
    
    queues.value = [
      { name: 'audio_task_queue', messages: 12, consumers: 2, rate: 8, status: 'normal' },
      { name: 'audio_result_queue', messages: 3, consumers: 1, rate: 5, status: 'normal' },
      { name: 'rvc_task_queue', messages: 5, consumers: 1, rate: 3, status: 'normal' }
    ]
    
    redisInfo.value = {
      version: '7.0.5',
      uptime: 86400,
      connectedClients: 12,
      usedMemory: 104857600,
      totalMemory: 1073741824,
      keysCount: 2345,
      hits: 12500,
      misses: 850,
      opsPerSec: 156
    }
    
    lastUpdate.value = new Date()
  }

  function connectWebSocket(url?: string) {
    if (ws) {
      ws.close()
    }
    
    const wsUrl = url || 'ws://localhost:8083/api/admin/ws'
    console.log('[WS] 连接中...', wsUrl)
    
    try {
      ws = new WebSocket(wsUrl)
      
      ws.onopen = () => {
        console.log('[WS] 连接成功')
        wsConnected.value = true
        
        if (pingInterval) clearInterval(pingInterval)
        pingInterval = setInterval(() => {
          if (ws && ws.readyState === WebSocket.OPEN) {
            ws.send('ping')
          }
        }, 30000)
      }
      
      ws.onmessage = (event) => {
        try {
          const data = JSON.parse(event.data)
          handleWsMessage(data)
        } catch (e) {
          console.log('[WS] 收到非JSON消息:', event.data)
        }
      }
      
      ws.onerror = (error) => {
        console.log('[WS] 连接错误:', error)
        wsConnected.value = false
      }
      
      ws.onclose = () => {
        console.log('[WS] 连接关闭')
        wsConnected.value = false
        
        if (pingInterval) {
          clearInterval(pingInterval)
          pingInterval = null
        }
        
        if (!reconnectTimer) {
          reconnectTimer = setTimeout(() => {
            console.log('[WS] 尝试重连...')
            reconnectTimer = null
            connectWebSocket(url)
          }, 5000)
        }
      }
      
    } catch (e) {
      console.log('[WS] 创建连接失败:', e)
      loadDefaultData()
    }
  }

  function handleWsMessage(data: any) {
    if (data.systemStatus) {
      systemStatus.value = data.systemStatus
    }
    
    if (data.nodes) {
      const nodeList: NodeStatus[] = []
      for (const [id, node] of Object.entries(data.nodes)) {
        nodeList.push({
          id,
          ...(node as object)
        } as NodeStatus)
      }
      nodes.value = nodeList
    }
    
    if (data.queues) {
      const queueList: QueueStatus[] = []
      for (const [name, queue] of Object.entries(data.queues)) {
        queueList.push({
          name,
          ...(queue as object)
        } as QueueStatus)
      }
      queues.value = queueList
    }
    
    if (data.redisInfo) {
      redisInfo.value = data.redisInfo
    }
    
    if (data.dbStats) {
      dbStats.value = data.dbStats
    }
    
    lastUpdate.value = new Date()
  }

  function disconnect() {
    if (ws) {
      ws.close()
      ws = null
    }
    if (reconnectTimer) {
      clearTimeout(reconnectTimer)
      reconnectTimer = null
    }
    if (pingInterval) {
      clearInterval(pingInterval)
      pingInterval = null
    }
  }

  return {
    systemStatus,
    nodes,
    queues,
    redisInfo,
    dbStats,
    loading,
    lastUpdate,
    wsConnected,
    isHealthy,
    alertCount,
    connectWebSocket,
    disconnect
  }
})
