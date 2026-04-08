export interface SystemStatus {
  timestamp: number
  uptime: number
  cpuUsage: number
  memoryUsage: number
  totalRequests: number
  activeConnections: number
  onlineUsers: number
  aiTasksRunning: number
}

export interface NodeStatus {
  id: string
  name: string
  type: 'java' | 'python' | 'redis' | 'rabbitmq' | 'ray' | 'minio' | 'mysql'
  host: string
  port: number
  status: 'healthy' | 'warning' | 'error' | 'offline'
  cpu?: number
  memory?: number
  gpu?: number
  gpuMemory?: number
  lastHeartbeat: number
  uptime?: number
  version?: string
  connections?: number
  queries?: number
}

export interface QueueStatus {
  name: string
  messages: number
  consumers: number
  rate: number
  status: 'normal' | 'warning' | 'critical'
}

export interface RedisStatus {
  version: string
  uptime: number
  connectedClients: number
  usedMemory: number
  totalMemory: number
  keysCount: number
  hits: number
  misses: number
  opsPerSec: number
}

export interface ServiceHealth {
  name: string
  status: 'UP' | 'DOWN' | 'DEGRADED'
  responseTime: number
  lastCheck: number
  details?: Record<string, unknown>
}

export interface TopologyNode {
  id: string
  label: string
  type: string
  status: string
  x?: number
  y?: number
}

export interface TopologyEdge {
  id: string
  source: string
  target: string
  label: string
  status: string
}

export interface CICDPipeline {
  id: string
  name: string
  status: 'success' | 'failed' | 'running' | 'pending'
  branch: string
  commit: string
  commitMessage: string
  author: string
  startedAt: number
  finishedAt?: number
  duration?: number
  stages: PipelineStage[]
}

export interface PipelineStage {
  name: string
  status: 'success' | 'failed' | 'running' | 'pending' | 'skipped'
  duration?: number
  logs?: string[]
}

export interface MetricPoint {
  timestamp: number
  value: number
}

export interface ApiResponse<T> {
  success: boolean
  data?: T
  error?: string
  timestamp: number
}

export interface TableStats {
  count: number
  size: string
  lastUpdate: number
}

export interface DbStats {
  connected: boolean
  version: string
  database: string
  host: string
  tables: Record<string, TableStats>
  connections: number
  queries: number
  slowQueries: number
  uptime: number
  bytesReceived: number
  bytesSent: number
  error?: string
}
