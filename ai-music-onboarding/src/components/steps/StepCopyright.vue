<template>
  <div class="step-container">
    <!-- 作品列表示意图 -->
    <div class="works-preview">
      <div class="works-list">
        <div class="work-item">
          <div class="work-cover">
            <div class="play-icon">▶</div>
          </div>
          <div class="work-info">
            <h4>那片山野 <span class="vip-badge">VIP</span></h4>
            <p>流行音乐、治愈、夜晚</p>
            <span class="date">2025-07-23 03:21</span>
          </div>
          <div class="work-actions">
            <button class="action-btn primary">去发行</button>
          </div>
        </div>
        <div class="work-item">
          <div class="work-cover paused">
            <div class="pause-icon">❚❚</div>
          </div>
          <div class="work-info">
            <h4>下雨天</h4>
            <p>欢乐、说唱、萨克斯、跳跃</p>
            <span class="date">2025-07-23 03:20</span>
          </div>
          <div class="work-actions">
            <button class="action-btn secondary">获取版权</button>
          </div>
        </div>
      </div>

      <!-- 版权证书弹窗示意 -->
      <div class="certificate-popup">
        <div class="certificate">
          <div class="cert-header">
            <span class="cert-title">音乐版权注册证书</span>
          </div>
          <div class="cert-content">
            <div class="cert-row">
              <span class="label">作品名称：</span>
              <span class="value">那片山野</span>
            </div>
            <div class="cert-row">
              <span class="label">登记号：</span>
              <span class="value">2025SR1234567</span>
            </div>
            <div class="cert-row">
              <span class="label">登记日期：</span>
              <span class="value">2025-07-23</span>
            </div>
          </div>
          <div class="cert-stamp">✓ 已认证</div>
        </div>
        <div class="cert-arrow">→</div>
        <div class="cert-actions">
          <button class="cert-btn">获取版权</button>
          <button class="cert-btn secondary">去售卖</button>
        </div>
      </div>
    </div>

    <!-- 功能介绍 -->
    <div class="feature-intro">
      <h3>是否使用</h3>
      <h2>版权证书一键办理</h2>
      <p class="subtitle">支持上架第三方音乐平台</p>
      <p class="description">用灵感，制作爆款。让创意，赚取收益</p>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <button class="secondary-btn" @click="selectNo">
        我不需要
      </button>
      <button class="primary-btn" @click="selectYes">
        使用
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
defineProps<{
  useCopyright: boolean | null
}>()

const emit = defineEmits<{
  'update:useCopyright': [value: boolean]
  'next': []
  'back': []
}>()

const selectYes = () => {
  emit('update:useCopyright', true)
  emit('next')
}

const selectNo = () => {
  emit('update:useCopyright', false)
  emit('next')
}
</script>

<style scoped>
.step-container {
  width: 100%;
  max-width: 420px;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.works-preview {
  width: 100%;
  margin-bottom: 32px;
  position: relative;
}

.works-list {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 16px;
  padding: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.work-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.work-item:last-child {
  border-bottom: none;
}

.work-cover {
  width: 48px;
  height: 48px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.work-cover.paused {
  background: linear-gradient(135deg, #4a5568 0%, #2d3748 100%);
}

.play-icon, .pause-icon {
  color: #fff;
  font-size: 14px;
}

.work-info {
  flex: 1;
}

.work-info h4 {
  color: #fff;
  font-size: 14px;
  margin: 0 0 4px 0;
  display: flex;
  align-items: center;
  gap: 6px;
}

.vip-badge {
  background: linear-gradient(135deg, #f59e0b 0%, #fbbf24 100%);
  color: #000;
  font-size: 10px;
  padding: 2px 6px;
  border-radius: 4px;
  font-weight: 600;
}

.work-info p {
  color: rgba(255, 255, 255, 0.5);
  font-size: 11px;
  margin: 0 0 4px 0;
}

.date {
  color: rgba(255, 255, 255, 0.3);
  font-size: 10px;
}

.work-actions {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.action-btn {
  padding: 6px 12px;
  border-radius: 12px;
  font-size: 11px;
  border: none;
  cursor: pointer;
  white-space: nowrap;
}

.action-btn.primary {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
}

.action-btn.secondary {
  background: rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.7);
}

.certificate-popup {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  display: flex;
  align-items: center;
  gap: 12px;
  background: rgba(0, 0, 0, 0.8);
  backdrop-filter: blur(10px);
  padding: 20px;
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
}

.certificate {
  width: 180px;
  background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
  border-radius: 8px;
  padding: 16px;
  position: relative;
}

.cert-header {
  text-align: center;
  margin-bottom: 12px;
  padding-bottom: 8px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.1);
}

.cert-title {
  color: #92400e;
  font-size: 14px;
  font-weight: 600;
}

.cert-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 6px;
  font-size: 11px;
}

.cert-row .label {
  color: #92400e;
  opacity: 0.7;
}

.cert-row .value {
  color: #92400e;
  font-weight: 500;
}

.cert-stamp {
  position: absolute;
  bottom: -8px;
  right: -8px;
  background: #10b981;
  color: #fff;
  font-size: 10px;
  padding: 4px 8px;
  border-radius: 4px;
  transform: rotate(-5deg);
}

.cert-arrow {
  color: rgba(255, 255, 255, 0.5);
  font-size: 20px;
}

.cert-actions {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.cert-btn {
  padding: 8px 16px;
  border-radius: 12px;
  font-size: 12px;
  border: none;
  cursor: pointer;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
}

.cert-btn.secondary {
  background: rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.7);
}

.feature-intro {
  text-align: center;
  margin-bottom: 32px;
}

.feature-intro h3 {
  color: rgba(255, 255, 255, 0.6);
  font-size: 14px;
  font-weight: normal;
  margin-bottom: 8px;
}

.feature-intro h2 {
  color: #fff;
  font-size: 22px;
  font-weight: 600;
  margin-bottom: 8px;
}

.subtitle {
  color: rgba(255, 255, 255, 0.5);
  font-size: 13px;
  margin-bottom: 12px;
}

.description {
  color: rgba(255, 255, 255, 0.4);
  font-size: 12px;
}

.action-buttons {
  width: 100%;
  display: flex;
  gap: 16px;
  margin-top: auto;
}

.secondary-btn, .primary-btn {
  flex: 1;
  height: 48px;
  border-radius: 24px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.secondary-btn {
  border: 1px solid rgba(255, 255, 255, 0.3);
  background: transparent;
  color: rgba(255, 255, 255, 0.7);
}

.secondary-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
}

.primary-btn {
  border: none;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}
</style>
