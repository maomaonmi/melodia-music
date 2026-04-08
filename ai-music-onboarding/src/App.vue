<template>
  <OnboardingView>
    <!-- 这里可以放置主网站内容，引导完成后会显示 -->
    <div class="placeholder-content">
      <h1>欢迎来到音乐网站</h1>
      <p>主网站内容将在这里显示</p>
    </div>
  </OnboardingView>
</template>

<script setup lang="ts">
import OnboardingView from './views/OnboardingView.vue'
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

.placeholder-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  background: linear-gradient(135deg, #0a0a1a 0%, #1a1a3e 100%);
  color: #fff;
}

.placeholder-content h1 {
  font-size: 32px;
  margin-bottom: 16px;
}

.placeholder-content p {
  font-size: 16px;
  opacity: 0.7;
}
</style>
