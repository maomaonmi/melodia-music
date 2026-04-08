import axios from 'axios'
import type { SystemStatus, NodeStatus, QueueStatus, RedisStatus, CICDPipeline, ApiResponse, TopologyEdge } from '@/types'

const api = axios.create({
  baseURL: '/api/admin',
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json'
  }
})

api.interceptors.response.use(
  (response) => response,
  (error) => {
    console.error('[API Error]', error)
    return Promise.reject(error)
  }
)

export const monitorApi = {
  async getSystemStatus(): Promise<SystemStatus> {
    const res = await api.get<ApiResponse<SystemStatus>>('/system/status')
    return res.data.data!
  },

  async getNodes(): Promise<NodeStatus[]> {
    const res = await api.get<ApiResponse<NodeStatus[]>>('/nodes')
    return res.data.data!
  },

  async getQueues(): Promise<QueueStatus[]> {
    const res = await api.get<ApiResponse<QueueStatus[]>>('/queues')
    return res.data.data!
  },

  async getRedisInfo(): Promise<RedisStatus> {
    const res = await api.get<ApiResponse<RedisStatus>>('/redis/info')
    return res.data.data!
  },

  async getTopology(): Promise<{ nodes: NodeStatus[]; edges: TopologyEdge[] }> {
    const res = await api.get<ApiResponse<{ nodes: NodeStatus[]; edges: TopologyEdge[] }>>('/topology')
    return res.data.data!
  },

  async restartNode(nodeId: string): Promise<void> {
    await api.post(`/nodes/${nodeId}/restart`)
  },

  async clearQueue(queueName: string): Promise<void> {
    await api.post(`/queues/${queueName}/clear`)
  },

  async clearRedisCache(pattern: string = '*'): Promise<void> {
    await api.post('/redis/clear', { pattern })
  }
}

export const cicdApi = {
  async getPipelines(): Promise<CICDPipeline[]> {
    const res = await api.get<ApiResponse<CICDPipeline[]>>('/cicd/pipelines')
    return res.data.data!
  },

  async getPipelineLogs(pipelineId: string, stage?: string): Promise<string[]> {
    const res = await api.get<ApiResponse<string[]>>(`/cicd/pipelines/${pipelineId}/logs`, {
      params: { stage }
    })
    return res.data.data!
  },

  async triggerDeploy(branch: string): Promise<CICDPipeline> {
    const res = await api.post<ApiResponse<CICDPipeline>>('/cicd/deploy', { branch })
    return res.data.data!
  }
}

export default api
