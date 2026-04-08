(function() {
  'use strict';

  const CHANNEL_NAME = 'music-visio-sync';
  const STORAGE_KEY = 'music-visio-sync';
  const AUDIO_SYNC_KEY = 'music-visio-audio-sync';

  let channel = null;
  let currentAudioUrl = '';
  let isPlaying = false;
  let userInteracted = false;

  // 暴露到 window 供 React 应用使用
  window.stellarPlaylistSync = {
    isConnected: function() { return !!channel; },
    getAudioUrl: function() { return currentAudioUrl; },
    isPlaying: function() { return isPlaying; },
    markUserInteracted: markUserInteracted
  };

  function log(...args) {
    // 调试信息已禁用
    // console.log('[Stellar-Playlist-Sync]', ...args);
  }

  function initBroadcastChannel() {
    try {
      channel = new BroadcastChannel(CHANNEL_NAME);
      channel.onmessage = handleChannelMessage;
      log('BroadcastChannel 初始化成功');
    } catch (e) {
      log('BroadcastChannel 不支持，使用 localStorage 备用');
    }
  }

  function handleChannelMessage(event) {
    if (!event.data) return;
    const data = event.data;

    switch (data.type) {
      case 'syncResponse':
        if (data.playlist && data.playlist.length > 0) {
          log('收到同步响应，播放列表:', data.playlist.length, '首');
        }
        break;
      case 'audioSync':
        if (data.audioUrl && data.audioUrl !== currentAudioUrl) {
          currentAudioUrl = data.audioUrl;
          isPlaying = data.isPlaying || false;
          log('收到音频同步:', currentAudioUrl);
          updateMirrorAudio();
          dispatchStellarEvent('audioUrlChanged', { audioUrl: currentAudioUrl, isPlaying });
        }
        break;
      case 'songChanged':
        if (data.audioUrl) {
          currentAudioUrl = data.audioUrl;
          isPlaying = data.isPlaying || false;
          log('歌曲已切换:', data.song?.name);
          updateMirrorAudio();
          dispatchStellarEvent('songChanged', { audioUrl: currentAudioUrl, song: data.song, isPlaying });
        }
        break;
    }
  }

  function updateMirrorAudio() {
    if (!currentAudioUrl) return;

    // 创建或更新镜像音频
    if (!window.stellarMirrorAudio) {
      window.stellarMirrorAudio = new Audio();
      window.stellarMirrorAudio.crossOrigin = 'anonymous';
      window.stellarMirrorAudio.volume = 0.5;
      window.stellarMirrorAudio.muted = false;
      log('创建镜像音频元素');
    }

    if (window.stellarMirrorAudio.src !== currentAudioUrl) {
      window.stellarMirrorAudio.src = currentAudioUrl;
      window.stellarMirrorAudio.load();
      log('镜像音频源已更新');
    }

    // 用户交互后才能播放
    if (userInteracted && isPlaying) {
      window.stellarMirrorAudio.play().catch(err => {
        log('镜像音频播放失败:', err.message);
      });
    }
  }

  function markUserInteracted() {
    if (!userInteracted) {
      userInteracted = true;
      log('用户已交互');
      // 尝试恢复音频上下文
      if (window.stellarAudioContext && window.stellarAudioContext.state === 'suspended') {
        window.stellarAudioContext.resume().catch(() => {});
      }
      // 如果正在播放，尝试播放镜像音频
      if (isPlaying && window.stellarMirrorAudio) {
        window.stellarMirrorAudio.play().catch(() => {});
      }
    }
  }

  function dispatchStellarEvent(type, detail) {
    window.dispatchEvent(new CustomEvent('stellarPlaylistSync', {
      detail: { type, ...detail }
    }));
  }

  function requestSync() {
    if (channel) {
      channel.postMessage({ type: 'requestSync' });
    }
    // 同时尝试从 localStorage 获取
    try {
      const data = localStorage.getItem(AUDIO_SYNC_KEY);
      if (data) {
        const parsed = JSON.parse(data);
        if (parsed.audioUrl && parsed.audioUrl !== currentAudioUrl) {
          currentAudioUrl = parsed.audioUrl;
          isPlaying = parsed.isPlaying || false;
          updateMirrorAudio();
          dispatchStellarEvent('audioUrlChanged', { audioUrl: currentAudioUrl, isPlaying });
        }
      }
    } catch (e) {}
  }

  function init() {
    initBroadcastChannel();
    requestSync();

    // 监听页面点击，标记用户交互
    document.addEventListener('click', markUserInteracted, { once: true });

    // 定期同步
    setInterval(requestSync, 1000);
  }

  // 页面加载完成后初始化
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
