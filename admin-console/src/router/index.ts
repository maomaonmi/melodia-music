import { createRouter, createWebHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/dashboard'
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: () => import('@/views/Dashboard.vue'),
    meta: { title: '系统总览', icon: 'Monitor' }
  },
  {
    path: '/topology',
    name: 'Topology',
    component: () => import('@/views/Topology.vue'),
    meta: { title: '拓扑可视化', icon: 'Share' }
  },
  {
    path: '/architecture',
    name: 'Architecture',
    component: () => import('@/views/Architecture.vue'),
    meta: { title: '分层架构', icon: 'Grid' }
  },
  {
    path: '/services',
    name: 'Services',
    component: () => import('@/views/Services.vue'),
    meta: { title: '服务监控', icon: 'Service' }
  },
  {
    path: '/rabbitmq',
    name: 'RabbitMQ',
    component: () => import('@/views/RabbitMQ.vue'),
    meta: { title: '消息队列', icon: 'Message' }
  },
  {
    path: '/redis',
    name: 'Redis',
    component: () => import('@/views/Redis.vue'),
    meta: { title: '缓存中心', icon: 'Coin' }
  },
  {
    path: '/datacenter',
    name: 'DataCenter',
    component: () => import('@/views/DataCenter.vue'),
    meta: { title: '数据中心', icon: 'Database' }
  },
  {
    path: '/cicd',
    name: 'CICD',
    component: () => import('@/views/CICD.vue'),
    meta: { title: 'CI/CD', icon: 'Connection' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
