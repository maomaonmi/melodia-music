<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/../common.jsp" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>星星音乐 - 音频可视化</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }
    
    body {
      background: linear-gradient(135deg, #0a0e27 0%, #1a0a3e 100%);
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      overflow: hidden;
      color: #fff;
    }
    
    #canvas {
      display: block;
      width: 100%;
      height: 100vh;
    }
    
    .controls {
      position: fixed;
      bottom: 30px;
      left: 90px;
      display: flex;
      gap: 10px;
      z-index: 10;
      background: rgba(10, 14, 39, 0.8);
      padding: 10px 15px;
      border-radius: 30px;
      backdrop-filter: blur(10px);
      border: 1px solid rgba(100, 200, 255, 0.3);
    }
    
    .controls input[type="file"],
    .controls button {
      padding: 8px 15px;
      border: none;
      border-radius: 20px;
      background: linear-gradient(135deg, #00d4ff, #0099ff);
      color: white;
      cursor: pointer;
      font-weight: bold;
      font-size: 12px;
      transition: all 0.3s ease;
    }
    
    .controls button:hover {
      transform: scale(1.05);
      box-shadow: 0 0 20px rgba(0, 200, 255, 0.6);
    }
    
    .controls input[type="file"]::file-selector-button {
      padding: 8px 15px;
      background: linear-gradient(135deg, #00d4ff, #0099ff);
      color: white;
      border: none;
      border-radius: 20px;
      cursor: pointer;
      font-weight: bold;
      font-size: 12px;
    }
    
    .info {
      position: fixed;
      top: 20px;
      left: 20px;
      font-size: 14px;
      color: #00d4ff;
      text-shadow: 0 0 10px rgba(0, 212, 255, 0.5);
      z-index: 10;
    }
    
    .info h1 {
      font-size: 24px;
      margin-bottom: 10px;
      background: linear-gradient(90deg, #00d4ff, #9d4edd);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
    }
    
    /* 设置按钮 */
    .settings-btn {
      position: fixed;
      top: 20px;
      right: 20px;
      width: 45px;
      height: 45px;
      border-radius: 50%;
      background: linear-gradient(135deg, #00d4ff, #0099ff);
      border: none;
      color: white;
      font-size: 20px;
      cursor: pointer;
      z-index: 1000;
      transition: all 0.3s ease;
      box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
      display: flex;
      align-items: center;
      justify-content: center;
    }
    
    .settings-btn:hover {
      transform: scale(1.1);
      box-shadow: 0 0 30px rgba(0, 212, 255, 0.6);
    }
    
    .settings-btn.active {
      background: linear-gradient(135deg, #ff6b6b, #ee5a5a);
    }

    /* 切换 common.jsp 组件按钮 */
    .common-toggle-btn {
      position: fixed;
      top: 20px;
      right: 75px;
      width: 45px;
      height: 45px;
      border-radius: 50%;
      background: linear-gradient(135deg, #9d4edd, #7c3aed);
      border: none;
      color: white;
      font-size: 18px;
      cursor: pointer;
      z-index: 1000;
      transition: all 0.3s ease;
      box-shadow: 0 0 20px rgba(157, 78, 221, 0.4);
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .common-toggle-btn:hover {
      transform: scale(1.1);
      box-shadow: 0 0 30px rgba(157, 78, 221, 0.6);
    }

    .common-toggle-btn.hidden {
      background: linear-gradient(135deg, #666, #444);
    }

    /* 隐藏 common.jsp 组件的类 */
    .common-components-hidden .sidebar,
    .common-components-hidden .player-bar {
      display: none !important;
    }

    /* 可视化设置侧边栏 */
    .vis-settings-sidebar {
      position: fixed;
      top: 0;
      right: -350px;
      width: 350px;
      height: 100vh;
      background: rgba(10, 14, 39, 0.95);
      backdrop-filter: blur(20px);
      border-left: 1px solid rgba(100, 200, 255, 0.2);
      z-index: 999;
      transition: right 0.4s cubic-bezier(0.4, 0, 0.2, 1);
      overflow-y: auto;
      padding: 80px 20px 30px;
    }

    .vis-settings-sidebar.open {
      right: 0;
    }

    .vis-settings-sidebar-title {
      font-size: 18px;
      color: #00d4ff;
      margin-bottom: 25px;
      text-align: center;
      font-weight: bold;
    }
    
    /* 控制组 */
    .control-group {
      margin-bottom: 25px;
    }
    
    .control-label {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 10px;
      font-size: 13px;
      color: rgba(255, 255, 255, 0.8);
    }
    
    .control-value {
      color: #00d4ff;
      font-weight: bold;
      min-width: 40px;
      text-align: right;
    }
    
    /* 滑块样式 */
    input[type="range"] {
      width: 100%;
      height: 6px;
      border-radius: 3px;
      background: rgba(255, 255, 255, 0.1);
      outline: none;
      -webkit-appearance: none;
      margin-bottom: 15px;
    }
    
    input[type="range"]::-webkit-slider-thumb {
      -webkit-appearance: none;
      appearance: none;
      width: 16px;
      height: 16px;
      border-radius: 50%;
      background: linear-gradient(135deg, #00d4ff, #0099ff);
      cursor: pointer;
      box-shadow: 0 0 10px rgba(0, 212, 255, 0.5);
      transition: transform 0.2s;
    }
    
    input[type="range"]::-webkit-slider-thumb:hover {
      transform: scale(1.2);
    }
    
    /* 颜色选择器 */
    .color-picker-wrapper {
      display: flex;
      align-items: center;
      gap: 10px;
      margin-bottom: 15px;
    }
    
    input[type="color"] {
      width: 50px;
      height: 30px;
      border: none;
      border-radius: 5px;
      cursor: pointer;
      background: transparent;
    }
    
    /* 皮肤选择 */
    .skin-section {
      margin-top: 30px;
    }
    
    .skin-title {
      font-size: 16px;
      color: #00d4ff;
      margin-bottom: 15px;
      text-align: center;
    }
    
    .skin-options {
      display: flex;
      flex-direction: column;
      gap: 10px;
    }
    
    .skin-option {
      height: 50px;
      border-radius: 8px;
      border: 2px solid transparent;
      cursor: pointer;
      transition: all 0.3s ease;
      position: relative;
      overflow: hidden;
    }
    
    .skin-option:hover {
      transform: scale(1.02);
      border-color: rgba(0, 212, 255, 0.5);
    }
    
    .skin-option.active {
      border-color: #00d4ff;
      box-shadow: 0 0 15px rgba(0, 212, 255, 0.4);
    }
    
    .skin-option::after {
      content: '✓';
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      font-size: 20px;
      color: white;
      text-shadow: 0 0 10px rgba(0, 0, 0, 0.8);
      opacity: 0;
      transition: opacity 0.3s;
    }
    
    .skin-option.active::after {
      opacity: 1;
    }
    
    .skin-1 { background: linear-gradient(90deg, #0a0e27, #1a3a5c, #0a0e27); }
    .skin-2 { background: linear-gradient(90deg, #1a0a3e, #4a1a6c, #1a0a3e); }
    .skin-3 { background: linear-gradient(90deg, #2a0a1e, #6a1a3c, #2a0a1e); }
    .skin-4 { background: linear-gradient(90deg, #0a1a2e, #1a3a5e, #0a1a2e); }
    .skin-5 { background: linear-gradient(90deg, #1e1a0a, #5c3a1a, #1e1a0a); }
    
    /* 遮罩层 */
    .overlay {
      position: fixed;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      background: rgba(0, 0, 0, 0.5);
      z-index: 998;
      opacity: 0;
      visibility: hidden;
      transition: all 0.3s ease;
    }
    
    .overlay.active {
      opacity: 1;
      visibility: visible;
    }

    /* 播放列表侧边栏 */
    .playlist-sidebar {
      position: fixed;
      top: 0;
      right: -400px;
      width: 380px;
      height: 100vh;
      background: rgba(10, 14, 39, 0.97);
      backdrop-filter: blur(20px);
      border-left: 1px solid rgba(100, 200, 255, 0.2);
      z-index: 1001;
      transition: right 0.4s cubic-bezier(0.4, 0, 0.2, 1);
      display: flex;
      flex-direction: column;
    }

    .playlist-sidebar.open {
      right: 0;
    }

    .playlist-sidebar-header {
      padding: 20px;
      border-bottom: 1px solid rgba(100, 200, 255, 0.1);
      display: flex;
      justify-content: space-between;
      align-items: center;
    }

    .playlist-sidebar-title {
      font-size: 18px;
      color: #00d4ff;
      font-weight: bold;
    }

    .playlist-sidebar-close {
      background: none;
      border: none;
      color: rgba(255, 255, 255, 0.6);
      font-size: 24px;
      cursor: pointer;
      transition: color 0.3s;
    }

    .playlist-sidebar-close:hover {
      color: #fff;
    }

    .playlist-sidebar-content {
      flex: 1;
      overflow-y: auto;
      padding: 10px;
    }

    .vis-playlist-item {
      display: flex;
      align-items: center;
      padding: 12px 15px;
      margin-bottom: 8px;
      background: rgba(255, 255, 255, 0.05);
      border-radius: 10px;
      cursor: pointer;
      transition: all 0.3s ease;
      border: 1px solid transparent;
    }

    .vis-playlist-item:hover {
      background: rgba(0, 212, 255, 0.15);
      border-color: rgba(0, 212, 255, 0.3);
    }

    .vis-playlist-item.active {
      background: rgba(0, 212, 255, 0.2);
      border-color: rgba(0, 212, 255, 0.5);
    }

    .vis-playlist-item-cover {
      width: 45px;
      height: 45px;
      border-radius: 6px;
      overflow: hidden;
      flex-shrink: 0;
      margin-right: 12px;
    }

    .vis-playlist-item-cover img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }

    .vis-playlist-item-info {
      flex: 1;
      min-width: 0;
    }

    .vis-playlist-item-name {
      font-size: 14px;
      color: #fff;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .vis-playlist-item.active .vis-playlist-item-name {
      color: #00d4ff;
    }

    .vis-playlist-item-artist {
      font-size: 12px;
      color: rgba(255, 255, 255, 0.5);
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .vis-playlist-item-duration {
      font-size: 11px;
      color: rgba(255, 255, 255, 0.4);
      margin-left: 10px;
    }

    .vis-playlist-item-playing {
      margin-left: 10px;
    }

    .vis-playing-bars {
      display: flex;
      align-items: flex-end;
      gap: 2px;
      height: 16px;
    }

    .vis-playing-bar {
      width: 3px;
      background: linear-gradient(to top, #00d4ff, #9d4edd);
      border-radius: 1px;
      animation: playingBar 0.5s ease-in-out infinite alternate;
    }

    .vis-playing-bar:nth-child(1) { height: 8px; animation-delay: 0s; }
    .vis-playing-bar:nth-child(2) { height: 14px; animation-delay: 0.1s; }
    .vis-playing-bar:nth-child(3) { height: 10px; animation-delay: 0.2s; }
    .vis-playing-bar:nth-child(4) { height: 16px; animation-delay: 0.3s; }

    @keyframes playingBar {
      0% { transform: scaleY(0.3); }
      100% { transform: scaleY(1); }
    }

    .vis-playlist-empty {
      text-align: center;
      padding: 40px 20px;
      color: rgba(255, 255, 255, 0.5);
    }

    .vis-playlist-empty-icon {
      font-size: 48px;
      margin-bottom: 15px;
    }

    .vis-playlist-empty p {
      margin-bottom: 10px;
    }

    .current-song-info {
      position: fixed;
      top: 20px;
      left: 50%;
      transform: translateX(-50%);
      background: rgba(10, 14, 39, 0.9);
      padding: 10px 20px;
      border-radius: 12px;
      backdrop-filter: blur(10px);
      border: 1px solid rgba(100, 200, 255, 0.2);
      z-index: 100;
      max-width: 400px;
      display: none;
      align-items: center;
      gap: 12px;
    }

    .current-song-info.visible {
      display: flex;
    }

    .current-song-cover {
      width: 45px;
      height: 45px;
      border-radius: 6px;
      overflow: hidden;
      flex-shrink: 0;
    }

    .current-song-cover img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }

    .current-song-text {
      flex: 1;
      min-width: 0;
    }

    .current-song-title {
      font-size: 13px;
      font-weight: bold;
      color: #fff;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .current-song-artist {
      font-size: 11px;
      color: rgba(255, 255, 255, 0.6);
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .vis-player-bar {
      position: fixed;
      bottom: 30px;
      right: 180px;
      display: flex;
      gap: 10px;
      background: rgba(10, 14, 39, 0.9);
      padding: 8px 15px;
      border-radius: 25px;
      backdrop-filter: blur(10px);
      border: 1px solid rgba(157, 78, 221, 0.3);
      z-index: 100;
    }

    .vis-player-btn {
      width: 36px;
      height: 36px;
      border-radius: 50%;
      border: none;
      background: linear-gradient(135deg, #9d4edd, #7c3aed);
      color: white;
      font-size: 14px;
      cursor: pointer;
      transition: all 0.3s ease;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .vis-player-btn:hover {
      transform: scale(1.1);
      box-shadow: 0 0 15px rgba(157, 78, 221, 0.5);
    }

    .vis-player-btn.play-btn {
      width: 42px;
      height: 42px;
      font-size: 18px;
    }

    .vis-sync-status {
      position: fixed;
      bottom: 80px;
      right: 180px;
      background: rgba(10, 14, 39, 0.9);
      padding: 5px 12px;
      border-radius: 12px;
      backdrop-filter: blur(10px);
      border: 1px solid rgba(157, 78, 221, 0.2);
      font-size: 10px;
      color: rgba(255, 255, 255, 0.7);
      z-index: 100;
      display: flex;
      align-items: center;
      gap: 5px;
    }

    .vis-sync-status .dot {
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: #4ade80;
      animation: pulse 2s infinite;
    }

    .vis-sync-status.disconnected .dot {
      background: #ef4444;
      animation: none;
    }

    @keyframes pulse {
      0%, 100% { opacity: 1; }
      50% { opacity: 0.5; }
    }

    .vis-btn {
      position: fixed;
      bottom: 30px;
      left: 30px;
      width: 45px;
      height: 45px;
      border-radius: 50%;
      background: linear-gradient(135deg, #9d4edd, #7c3aed);
      border: none;
      color: white;
      font-size: 18px;
      cursor: pointer;
      z-index: 100;
      transition: all 0.3s ease;
      box-shadow: 0 0 20px rgba(157, 78, 221, 0.4);
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .vis-btn:hover {
      transform: scale(1.1);
      box-shadow: 0 0 30px rgba(157, 78, 221, 0.6);
    }

    .vis-common-toggle {
      position: fixed;
      bottom: 30px;
      right: 30px;
      padding: 10px 18px;
      border-radius: 25px;
      background: linear-gradient(135deg, #9d4edd, #7c3aed);
      border: none;
      color: white;
      cursor: pointer;
      font-weight: bold;
      font-size: 13px;
      z-index: 100;
      transition: all 0.3s ease;
      box-shadow: 0 0 20px rgba(157, 78, 221, 0.4);
      display: flex;
      align-items: center;
      gap: 8px;
    }

    .vis-common-toggle:hover {
      transform: scale(1.05);
      box-shadow: 0 0 30px rgba(157, 78, 221, 0.6);
    }

    ::-webkit-scrollbar {
      width: 6px;
    }

    ::-webkit-scrollbar-track {
      background: rgba(255, 255, 255, 0.1);
      border-radius: 3px;
    }

    ::-webkit-scrollbar-thumb {
      background: rgba(0, 212, 255, 0.5);
      border-radius: 3px;
    }

    ::-webkit-scrollbar-thumb:hover {
      background: rgba(0, 212, 255, 0.7);
    }
  </style>
</head>
<body>
  <canvas id="canvas"></canvas>
  
  <div class="info">
    <h1>🎵 星星音乐</h1>
    <p>选择音乐享受华丽特效</p>
  </div>
  
  <div class="controls">
    <input type="file" id="audioFile" accept="audio/*" title="选择音乐文件">
    <button id="playBtn">▶ 播放</button>
    <button id="pauseBtn">⏸ 暂停</button>
    <button id="cameraBtn">🎥 自由视角</button>
  </div>
  
  <!-- 设置按钮 -->
  <button class="common-toggle-btn" id="commonToggleBtn" title="显示/隐藏导航栏">📋</button>
  <button class="settings-btn" id="settingsBtn" title="高级设置">⚙️</button>
  
  <!-- 遮罩层 -->
  <div class="overlay" id="overlay"></div>

  <!-- 当前歌曲信息 -->
  <div class="current-song-info" id="currentSongInfo">
    <div class="current-song-cover">
      <img id="currentSongCover" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Crect fill='%231a0a3e' width='100' height='100'/%3E%3Ctext x='50' y='55' text-anchor='middle' fill='%2300d4ff' font-size='40'%3E🎵%3C/text%3E%3C/svg%3E" alt="">
    </div>
    <div class="current-song-text">
      <div class="current-song-title" id="currentSongTitle">未播放</div>
      <div class="current-song-artist" id="currentSongArtist">-</div>
    </div>
  </div>

  <!-- 播放列表按钮 -->
  <button class="vis-btn" id="playlistBtn" title="播放列表">📋</button>

  <!-- 同步状态 -->
  <div class="vis-sync-status" id="syncStatusBar">
    <span class="dot"></span>
    <span id="syncStatusText">等待同步...</span>
  </div>

  <!-- 播放控制栏 -->
  <div class="vis-player-bar" id="visPlayerBar">
    <button class="vis-player-btn" id="visPrevBtn" title="上一首">⏮</button>
    <button class="vis-player-btn play-btn" id="visPlayBtn" title="播放">▶</button>
    <button class="vis-player-btn" id="visNextBtn" title="下一首">⏭</button>
  </div>

  <!-- 控制主播放器按钮 -->
  <button class="vis-common-toggle" id="commonToggleBtn">
    <i class="fas fa-desktop"></i>
    <span>控制主播放器</span>
  </button>

  <!-- 播放列表侧边栏 -->
  <div class="playlist-sidebar" id="playlistSidebar">
    <div class="playlist-sidebar-header">
      <span class="playlist-sidebar-title">🎵 播放列表</span>
      <button class="playlist-sidebar-close" id="playlistSidebarClose">✕</button>
    </div>
    <div class="playlist-sidebar-content" id="visPlaylistContent">
      <div class="vis-playlist-empty">
        <div class="vis-playlist-empty-icon">🎵</div>
        <p>播放列表为空</p>
        <p style="font-size: 12px; margin-top: 10px;">请在主播放器中添加歌曲</p>
      </div>
    </div>
  </div>
  
  <!-- 可视化设置侧边栏 -->
  <div class="vis-settings-sidebar" id="sidebar">
    <div class="vis-settings-sidebar-title">高级选项</div>
    
    <!-- 数量 -->
    <div class="control-group">
      <div class="control-label">
        <span>数量</span>
        <span class="control-value" id="particleCountValue">3000</span>
      </div>
      <input type="range" id="particleCount" min="500" max="5000" value="3000" step="100">
    </div>
    
    <!-- 子数量 -->
    <div class="control-group">
      <div class="control-label">
        <span>子数量</span>
        <span class="control-value" id="subParticleCountValue">1500</span>
      </div>
      <input type="range" id="subParticleCount" min="200" max="3000" value="1500" step="50">
    </div>
    
    <!-- 最大速度 -->
    <div class="control-group">
      <div class="control-label">
        <span>最大速度</span>
        <span class="control-value" id="maxSpeedValue">5.0</span>
      </div>
      <input type="range" id="maxSpeed" min="1" max="10" value="5" step="0.1">
    </div>
    
    <!-- 初始速度 -->
    <div class="control-group">
      <div class="control-label">
        <span>初始速度</span>
        <span class="control-value" id="initSpeedValue">2.0</span>
      </div>
      <input type="range" id="initSpeed" min="0.5" max="5" value="2" step="0.1">
    </div>
    
    <!-- 颜色 -->
    <div class="control-group">
      <div class="control-label">
        <span>颜色</span>
      </div>
      <div class="color-picker-wrapper">
        <input type="color" id="themeColor" value="#00d4ff">
        <span style="font-size: 12px; color: rgba(255,255,255,0.6);">点击选择主题色</span>
      </div>
    </div>
    
    <!-- 触发值 -->
    <div class="control-group">
      <div class="control-label">
        <span>触发值</span>
        <span class="control-value" id="triggerValue">128</span>
      </div>
      <input type="range" id="triggerThreshold" min="0" max="255" value="128" step="1">
    </div>
    
    <!-- 脉冲环高级设置 -->
    <div class="control-group" style="margin-top: 20px; padding-top: 20px; border-top: 1px solid rgba(100, 200, 255, 0.1);">
      <div class="vis-settings-sidebar-title" style="font-size: 14px; margin-bottom: 15px;">脉冲环设置</div>
      
      <!-- 脉冲环密度 -->
      <div class="control-label">
        <span>脉冲环密度</span>
        <span class="control-value" id="ringDensityValue">50</span>
      </div>
      <input type="range" id="ringDensity" min="10" max="100" value="50" step="1">
      
      <!-- 脉冲环强度 -->
      <div class="control-label">
        <span>脉冲环强度</span>
        <span class="control-value" id="ringIntensityValue">1.0</span>
      </div>
      <input type="range" id="ringIntensity" min="0.1" max="3" value="1" step="0.1">
      
      <!-- 脉冲环紧凑度 -->
      <div class="control-label">
        <span>脉冲环紧凑度</span>
        <span class="control-value" id="ringCompactnessValue">1.0</span>
      </div>
      <input type="range" id="ringCompactness" min="0.1" max="3" value="1" step="0.1">
      
      <!-- 音乐对比度 -->
      <div class="control-label">
        <span>音乐对比度</span>
        <span class="control-value" id="musicContrastValue">1.0</span>
      </div>
      <input type="range" id="musicContrast" min="0.1" max="5" value="1" step="0.1">
    </div>
    
    <!-- 自定义背景图片 -->
    <div class="control-group" style="margin-top: 20px; padding-top: 20px; border-top: 1px solid rgba(100, 200, 255, 0.1);">
      <div class="vis-settings-sidebar-title" style="font-size: 14px; margin-bottom: 15px;">自定义背景</div>
      <div class="control-label">
        <span>上传背景图片</span>
      </div>
      <div style="margin-bottom: 10px;">
        <input type="file" id="bgImageUpload" accept="image/*" style="
          width: 100%;
          padding: 10px;
          border: 1px solid rgba(100, 200, 255, 0.3);
          border-radius: 8px;
          background: rgba(255, 255, 255, 0.1);
          color: white;
          font-size: 12px;
          cursor: pointer;
        ">
      </div>
      <div class="control-label">
        <span>背景透明度</span>
        <span class="control-value" id="bgOpacityValue">0.5</span>
      </div>
      <input type="range" id="bgOpacity" min="0" max="1" value="0.5" step="0.05">
      <div style="margin-top: 10px;">
        <button id="removeBgBtn" style="
          width: 100%;
          padding: 8px;
          border: 1px solid rgba(255, 100, 100, 0.5);
          border-radius: 8px;
          background: rgba(255, 100, 100, 0.2);
          color: #ff6b6b;
          font-size: 12px;
          cursor: pointer;
          transition: all 0.3s;
        " onmouseover="this.style.background='rgba(255,100,100,0.4)'" onmouseout="this.style.background='rgba(255,100,100,0.2)'">移除背景图片</button>
      </div>
    </div>
    
    <!-- WASD键盘控制设置 -->
    <div class="control-group" style="margin-top: 20px; padding-top: 20px; border-top: 1px solid rgba(100, 200, 255, 0.1);">
      <div class="vis-settings-sidebar-title" style="font-size: 14px; margin-bottom: 15px;">键盘控制 (WASD)</div>
      <div style="margin-bottom: 15px; font-size: 11px; color: rgba(255,255,255,0.6); line-height: 1.6;">
        W/S - 前后移动 | A/D - 左右移动<br>
        Shift - 加速 | 方向相对于相机视角
      </div>
      
      <!-- 控制开关 -->
      <button id="wasdToggleBtn" style="
        width: 100%;
        padding: 10px;
        margin-bottom: 15px;
        border: 1px solid rgba(100, 200, 255, 0.5);
        border-radius: 8px;
        background: rgba(100, 200, 255, 0.1);
        color: rgba(100, 200, 255, 0.7);
        font-size: 13px;
        cursor: pointer;
        transition: all 0.3s;
      " onmouseover="this.style.background='rgba(100,200,255,0.2)'" onmouseout="this.style.background='rgba(100,200,255,0.1)'">启用 WASD 控制</button>
      
      <!-- 控制灵敏度 -->
      <div class="control-label">
        <span>控制灵敏度</span>
        <span class="control-value" id="controlSensitivityValue">1.0</span>
      </div>
      <input type="range" id="controlSensitivity" min="0.1" max="5" value="1" step="0.1">
      
      <!-- 加速倍数 -->
      <div class="control-label">
        <span>加速倍数</span>
        <span class="control-value" id="boostMultiplierValue">2.0</span>
      </div>
      <input type="range" id="boostMultiplier" min="1.5" max="5" value="2" step="0.1">
      
      <!-- 加速度 -->
      <div class="control-label">
        <span>加速度</span>
        <span class="control-value" id="accelerationValue">0.05</span>
      </div>
      <input type="range" id="acceleration" min="0.01" max="0.2" value="0.05" step="0.01">
      
      <!-- 摩擦力 -->
      <div class="control-label">
        <span>摩擦力</span>
        <span class="control-value" id="frictionValue">0.92</span>
      </div>
      <input type="range" id="friction" min="0.8" max="0.99" value="0.92" step="0.01">
    </div>
    
    <!-- 可视皮肤 -->
    <div class="skin-section">
      <div class="skin-title">可视皮肤</div>
      <div class="skin-options">
        <div class="skin-option skin-1 active" data-skin="1" title="深蓝星空"></div>
        <div class="skin-option skin-2" data-skin="2" title="紫色星云"></div>
        <div class="skin-option skin-3" data-skin="3" title="红色银河"></div>
        <div class="skin-option skin-4" data-skin="4" title="青色宇宙"></div>
        <div class="skin-option skin-5" data-skin="5" title="金色星辰"></div>
      </div>
    </div>
    
    <!-- 曝光 -->
    <div class="control-group" style="margin-top: 25px;">
      <div class="control-label">
        <span>曝光</span>
        <span class="control-value" id="exposureValue">1.0</span>
      </div>
      <input type="range" id="exposure" min="0.1" max="3" value="1" step="0.1">
    </div>
    
    <!-- 对比 -->
    <div class="control-group">
      <div class="control-label">
        <span>对比</span>
        <span class="control-value" id="contrastValue">1.0</span>
      </div>
      <input type="range" id="contrast" min="0.1" max="3" value="1" step="0.1">
    </div>
  </div>

  <!-- Three.js 核心库 -->
  <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
  
  <!-- 后处理 -->
  <script src="https://unpkg.com/three@0.128.0/examples/js/postprocessing/EffectComposer.js"></script>
  <script src="https://unpkg.com/three@0.128.0/examples/js/postprocessing/RenderPass.js"></script>
  <script src="https://unpkg.com/three@0.128.0/examples/js/postprocessing/ShaderPass.js"></script>
  <script src="https://unpkg.com/three@0.128.0/examples/js/postprocessing/UnrealBloomPass.js"></script>
  <script src="https://unpkg.com/three@0.128.0/examples/js/shaders/CopyShader.js"></script>
  <script src="https://unpkg.com/three@0.128.0/examples/js/shaders/LuminosityHighPassShader.js"></script>
  
  <!-- 自定义 GPU 粒子系统 -->
  <script src="gpu-particles.js"></script>
  
  <!-- 主逻辑 -->
  <script src="visualizer.js"></script>

  <!-- 播放列表同步模块 -->
  <script src="visualizer-playlist-sync.js"></script>

  <!-- 切换 common.jsp 组件的脚本 -->
  <script>
    (function() {
      const commonToggleBtn = document.getElementById('commonToggleBtn');
      const body = document.body;
      let commonComponentsVisible = true;

      if (commonToggleBtn) {
        commonToggleBtn.addEventListener('click', function() {
          commonComponentsVisible = !commonComponentsVisible;

          if (commonComponentsVisible) {
            body.classList.remove('common-components-hidden');
            commonToggleBtn.classList.remove('hidden');
            commonToggleBtn.title = '隐藏导航栏';
            console.log('[Vis-UI] 显示 common.jsp 组件');
          } else {
            body.classList.add('common-components-hidden');
            commonToggleBtn.classList.add('hidden');
            commonToggleBtn.title = '显示导航栏';
            console.log('[Vis-UI] 隐藏 common.jsp 组件');
          }

          // 保存状态到 localStorage
          try {
            localStorage.setItem('vis-common-components-visible', JSON.stringify(commonComponentsVisible));
          } catch (e) {}
        });

        // 恢复之前的状态
        try {
          const saved = localStorage.getItem('vis-common-components-visible');
          if (saved !== null) {
            commonComponentsVisible = JSON.parse(saved);
            if (!commonComponentsVisible) {
              body.classList.add('common-components-hidden');
              commonToggleBtn.classList.add('hidden');
              commonToggleBtn.title = '显示导航栏';
            }
          }
        } catch (e) {}
      }
    })();
  </script>
</body>
</html>
