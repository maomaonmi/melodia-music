<template>
  <div class="ai-chat-decoration" :class="{ expanded: isExpanded }">
    <!-- 聊天窗口 -->
    <div v-if="isExpanded" class="chat-window">
      <div class="chat-header">
        <div class="ai-info">
          <div class="ai-avatar-small">
            <div class="avatar-face-mini">
              <div class="eyes-mini">
                <div class="eye-mini"></div>
                <div class="eye-mini"></div>
              </div>
            </div>
          </div>
          <div class="ai-name">
            <span>DeepSeek AI</span>
            <span class="status">在线</span>
          </div>
        </div>
        <button class="close-btn" @click="toggleChat">×</button>
      </div>

      <div class="chat-messages" ref="messagesContainer">
        <div 
          v-for="(msg, index) in messages" 
          :key="index"
          class="message"
          :class="{ 'user-message': msg.isUser, 'ai-message': !msg.isUser }"
        >
          <div class="message-content">
            <p>{{ msg.content }}</p>
            <span class="message-time">{{ msg.time }}</span>
          </div>
        </div>
        
        <!-- AI 正在输入 -->
        <div v-if="isTyping" class="message ai-message typing">
          <div class="typing-indicator">
            <span></span>
            <span></span>
            <span></span>
          </div>
        </div>
      </div>

      <div class="chat-input">
        <input 
          v-model="inputMessage"
          type="text"
          placeholder="问问我关于AI音乐的问题..."
          @keyup.enter="sendMessage"
        />
        <button 
          class="send-btn"
          :disabled="!inputMessage.trim() || isTyping"
          @click="sendMessage"
        >
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z" stroke-linecap="round" stroke-linejoin="round"/>
          </svg>
        </button>
      </div>
    </div>

    <!-- 悬浮按钮 -->
    <button 
      v-else
      class="chat-float-btn"
      @click="toggleChat"
    >
      <div class="btn-avatar">
        <div class="avatar-face-tiny">
          <div class="eyes-tiny">
            <div class="eye-tiny"></div>
            <div class="eye-tiny"></div>
          </div>
        </div>
      </div>
      <span class="btn-text">AI助手</span>
      <div v-if="unreadCount > 0" class="unread-badge">{{ unreadCount }}</div>
    </button>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, nextTick, watch } from 'vue'

const isExpanded = ref(false)
const inputMessage = ref('')
const isTyping = ref(false)
const unreadCount = ref(0)
const messagesContainer = ref<HTMLElement>()

const messages = reactive([
  {
    content: '你好！我是 DeepSeek AI 助手。在设置过程中有任何问题都可以问我哦～',
    isUser: false,
    time: getCurrentTime()
  }
])

// 预定义的 AI 回复
const aiResponses: Record<string, string> = {
  '曲风': '我们支持100+种曲风，包括流行、摇滚、爵士、古典、电子等。您可以在第3步选择喜欢的曲风！',
  '版权': '我们的版权服务可以帮助您一键办理音乐版权证书，支持上架到各大音乐平台，让您的作品获得保护和收益。',
  '声音克隆': '声音克隆功能可以让您用自己的声音演唱AI生成的歌曲，打造独一无二的音乐作品！',
  '年龄': '年龄信息帮助我们为您推荐更适合的音乐风格和功能。',
  '性别': '性别信息有助于我们优化AI模型的推荐效果。',
  '帮助': '我可以帮您了解：\n1. 曲风选择\n2. 版权服务\n3. 声音克隆\n4. 其他功能\n\n请问您想了解哪个方面？',
  '跳过': '您可以随时点击"跳过"按钮直接进入网站，之后也可以在设置中重新配置。',
}

function getCurrentTime(): string {
  const now = new Date()
  return `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`
}

const toggleChat = () => {
  isExpanded.value = !isExpanded.value
  if (isExpanded.value) {
    unreadCount.value = 0
    nextTick(() => {
      scrollToBottom()
    })
  }
}

const sendMessage = async () => {
  const message = inputMessage.value.trim()
  if (!message || isTyping.value) return

  // 添加用户消息
  messages.push({
    content: message,
    isUser: true,
    time: getCurrentTime()
  })

  inputMessage.value = ''
  nextTick(() => scrollToBottom())

  // AI 正在输入
  isTyping.value = true
  nextTick(() => scrollToBottom())

  // 模拟 AI 思考时间
  await new Promise(resolve => setTimeout(resolve, 1000 + Math.random() * 1000))

  // 生成 AI 回复
  const response = generateResponse(message)
  
  messages.push({
    content: response,
    isUser: false,
    time: getCurrentTime()
  })

  isTyping.value = false
  nextTick(() => scrollToBottom())
}

const generateResponse = (userMessage: string): string => {
  const lowerMessage = userMessage.toLowerCase()
  
  // 检查关键词匹配
  for (const [keyword, response] of Object.entries(aiResponses)) {
    if (lowerMessage.includes(keyword)) {
      return response
    }
  }

  // 默认回复
  const defaultResponses = [
    '这是一个很好的问题！我们的AI音乐平台提供了丰富的功能，包括曲风选择、版权服务和声音克隆等。',
    '我理解您的疑问。您可以继续完成设置，所有功能都可以在之后的使用中体验到。',
    '感谢您的提问！如果您想了解更多详情，可以随时查看我们的帮助文档或联系客服。',
    '没问题！请继续完成设置，我会在这里随时为您解答问题。'
  ]
  
  return defaultResponses[Math.floor(Math.random() * defaultResponses.length)]
}

const scrollToBottom = () => {
  if (messagesContainer.value) {
    messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
  }
}

// 监听新消息，更新未读计数
watch(() => messages.length, (newLength, oldLength) => {
  if (!isExpanded.value && newLength > oldLength) {
    const lastMessage = messages[messages.length - 1]
    if (!lastMessage.isUser) {
      unreadCount.value++
    }
  }
})
</script>

<style scoped>
.ai-chat-decoration {
  position: fixed;
  bottom: 24px;
  right: 24px;
  z-index: 10000;
}

/* 悬浮按钮 */
.chat-float-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px 20px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border: none;
  border-radius: 28px;
  color: #fff;
  cursor: pointer;
  box-shadow: 0 4px 20px rgba(6, 182, 212, 0.4);
  transition: all 0.3s ease;
}

.chat-float-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 30px rgba(6, 182, 212, 0.5);
}

.btn-avatar {
  width: 32px;
  height: 32px;
  background: #fff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.avatar-face-tiny {
  width: 20px;
  height: 14px;
  background: #06b6d4;
  border-radius: 7px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.eyes-tiny {
  display: flex;
  gap: 4px;
}

.eye-tiny {
  width: 3px;
  height: 3px;
  background: #fff;
  border-radius: 50%;
}

.btn-text {
  font-size: 14px;
  font-weight: 500;
}

.unread-badge {
  position: absolute;
  top: -4px;
  right: -4px;
  width: 20px;
  height: 20px;
  background: #ef4444;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: 600;
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.1); }
}

/* 聊天窗口 */
.chat-window {
  width: 360px;
  height: 500px;
  background: linear-gradient(135deg, #1a1a3e 0%, #0d1b2a 100%);
  border-radius: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  animation: slideUp 0.3s ease-out;
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.chat-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  background: rgba(255, 255, 255, 0.05);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.ai-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.ai-avatar-small {
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.avatar-face-mini {
  width: 24px;
  height: 16px;
  background: #fff;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.eyes-mini {
  display: flex;
  gap: 6px;
}

.eye-mini {
  width: 4px;
  height: 4px;
  background: #333;
  border-radius: 50%;
}

.ai-name {
  display: flex;
  flex-direction: column;
}

.ai-name span:first-child {
  color: #fff;
  font-size: 14px;
  font-weight: 600;
}

.status {
  color: #10b981;
  font-size: 11px;
  display: flex;
  align-items: center;
  gap: 4px;
}

.status::before {
  content: '';
  width: 6px;
  height: 6px;
  background: #10b981;
  border-radius: 50%;
}

.close-btn {
  width: 32px;
  height: 32px;
  border: none;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  font-size: 20px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.close-btn:hover {
  background: rgba(255, 255, 255, 0.2);
}

.chat-messages {
  flex: 1;
  overflow-y: auto;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.message {
  display: flex;
  max-width: 80%;
}

.user-message {
  align-self: flex-end;
}

.ai-message {
  align-self: flex-start;
}

.message-content {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 12px 16px;
  position: relative;
}

.user-message .message-content {
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
}

.message-content p {
  color: #fff;
  font-size: 14px;
  line-height: 1.5;
  margin: 0;
  white-space: pre-line;
}

.message-time {
  display: block;
  color: rgba(255, 255, 255, 0.4);
  font-size: 11px;
  margin-top: 4px;
}

/* 正在输入动画 */
.typing-indicator {
  display: flex;
  gap: 4px;
  padding: 12px 16px;
}

.typing-indicator span {
  width: 8px;
  height: 8px;
  background: rgba(255, 255, 255, 0.5);
  border-radius: 50%;
  animation: typing 1.4s infinite;
}

.typing-indicator span:nth-child(2) {
  animation-delay: 0.2s;
}

.typing-indicator span:nth-child(3) {
  animation-delay: 0.4s;
}

@keyframes typing {
  0%, 60%, 100% { transform: translateY(0); }
  30% { transform: translateY(-10px); }
}

.chat-input {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px 20px;
  background: rgba(255, 255, 255, 0.05);
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.chat-input input {
  flex: 1;
  height: 44px;
  padding: 0 16px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 22px;
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  font-size: 14px;
  outline: none;
  transition: all 0.3s ease;
}

.chat-input input::placeholder {
  color: rgba(255, 255, 255, 0.4);
}

.chat-input input:focus {
  border-color: rgba(6, 182, 212, 0.5);
  background: rgba(255, 255, 255, 0.15);
}

.send-btn {
  width: 44px;
  height: 44px;
  border: none;
  border-radius: 50%;
  background: linear-gradient(135deg, #06b6d4 0%, #3b82f6 50%, #8b5cf6 100%);
  color: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.send-btn:hover:not(:disabled) {
  transform: scale(1.1);
  box-shadow: 0 4px 15px rgba(6, 182, 212, 0.4);
}

.send-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.send-btn svg {
  width: 20px;
  height: 20px;
}
</style>
