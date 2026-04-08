(function() {
  'use strict';

  const CHANNEL_NAME = 'music-visio-sync';
  const STORAGE_KEY = 'music-visio-sync';
  const SYNC_INTERVAL = 300;
  const AUDIO_SYNC_KEY = 'music-visio-audio-sync';

  let channel = null;
  let syncInterval = null;
  let audioSyncInterval = null;
  let isConnected = false;

  let visPlaylist = [];
  let currentIndex = -1;
  let currentSong = null;
  let isPlaying = false;
  let currentAudioUrl = '';
  let lastAudioUpdate = 0;

  window.visPlaylistState = {
    playlist: [],
    currentIndex: -1,
    currentSong: null,
    isPlaying: false,
    audioUrl: ''
  };

  window.mirrorAudio = null;

  function log(...args) {
    // 调试信息已禁用
    // console.log('[Vis-Playlist-Sync]', ...args);
  }

  function initBroadcastChannel() {
    try {
      channel = new BroadcastChannel(CHANNEL_NAME);
      channel.onmessage = handleChannelMessage;
      log('BroadcastChannel 初始化成功');
    } catch (e) {
      log('BroadcastChannel 不支持，使用 localStorage 轮询');
      channel = null;
    }
  }

  function handleChannelMessage(event) {
    const data = event.data;
    if (!data || !data.type) return;

    log('收到广播消息:', data.type);

    switch (data.type) {
      case 'playlistUpdate':
        applyPlaylistUpdate(data);
        break;
      case 'songChanged':
        applySongChange(data);
        break;
      case 'playbackStateChanged':
        applyPlaybackState(data);
        break;
      case 'requestSync':
        sendSyncResponse();
        break;
      case 'syncResponse':
        applySyncResponse(data);
        break;
      case 'controlCommand':
        handleControlCommand(data);
        break;
      case 'audioSync':
        applyAudioSync(data);
        break;
    }
  }

  function applyPlaylistUpdate(data) {
    visPlaylist = data.playlist || [];
    currentIndex = data.currentIndex || 0;
    currentSong = data.currentSong;
    isPlaying = data.isPlaying || false;

    updateVisState();
    renderPlaylist();
    updateCurrentSongInfo();
    log('播放列表已更新，共', visPlaylist.length, '首');
  }

  function applySongChange(data) {
    currentSong = data.song;
    currentIndex = data.index !== undefined ? data.index : 0;
    // 如果当前正在播放，不要覆盖 isPlaying
    if (!isPlaying) {
      isPlaying = data.isPlaying || false;
    }
    currentAudioUrl = data.audioUrl || '';

    updateVisState();
    renderPlaylist();
    updateCurrentSongInfo();

    if (currentAudioUrl) {
      syncMirrorAudio();
    } else if (currentSong && currentSong.id) {
      log('歌曲切换，尝试获取音频 URL');
      tryFetchAudioUrl(currentSong.id);
    }

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = isPlaying;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: isPlaying }
    }));

    log('歌曲已切换:', currentSong?.name);
  }

  function applyPlaybackState(data) {
    log('applyPlaybackState 被调用:', data.isPlaying, '当前 isPlaying:', isPlaying);
    isPlaying = data.isPlaying;
    updateVisState();
    updatePlayButton();
    syncMirrorAudio();

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = isPlaying;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: isPlaying }
    }));

    log('播放状态已更新:', isPlaying ? '播放中' : '已暂停');
  }

  function applySyncResponse(data) {
    visPlaylist = data.playlist || [];
    currentIndex = data.currentIndex || 0;
    currentSong = data.currentSong;
    isPlaying = data.isPlaying || false;
    currentAudioUrl = data.audioUrl || '';

    updateVisState();
    renderPlaylist();
    updateCurrentSongInfo();
    updateConnectionStatus(true);

    if (currentAudioUrl) {
      syncMirrorAudio();
    } else if (currentSong && currentSong.id) {
      log('音频 URL 为空，尝试通过歌曲 ID 获取');
      tryFetchAudioUrl(currentSong.id);
    }

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = isPlaying;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: isPlaying }
    }));

    log('同步完成，共', visPlaylist.length, '首');
  }

  function applyAudioSync(data) {
    let stateChanged = false;

    if (data.audioUrl && data.audioUrl !== currentAudioUrl) {
      currentAudioUrl = data.audioUrl;
      currentSong = data.currentSong || currentSong;
      isPlaying = data.isPlaying;
      lastAudioUpdate = Date.now();
      stateChanged = true;

      updateVisState();
      syncMirrorAudio();
    } else if (data.isPlaying !== undefined && data.isPlaying !== isPlaying) {
      isPlaying = data.isPlaying;
      lastAudioUpdate = Date.now();
      stateChanged = true;
      updateVisState();
      updatePlayButton();

      if (window.mirrorAudio) {
        if (isPlaying) {
          window.mirrorAudio.play().catch(() => {});
        } else {
          window.mirrorAudio.pause();
        }
      }
    }

    if (stateChanged) {
      window.visPlaylistState = window.visPlaylistState || {};
      window.visPlaylistState.isPlaying = isPlaying;
      window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
        detail: { isPlaying: isPlaying }
      }));
    }
  }

  function tryFetchAudioUrl(songId) {
    if (!songId) return;

    const contextPath = window.contextPath || '';
    const neteaseCookie = localStorage.getItem('netease_cookie') || '';
    let urlEndpoint = contextPath + '/api/netease/song/url/v1?id=' + songId + '&level=exhigh';
    if (neteaseCookie) {
      urlEndpoint += '&cookie=' + encodeURIComponent(neteaseCookie);
    }

    fetch(urlEndpoint)
      .then(response => response.json())
      .then(data => {
        if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
          const audioUrl = data.data.data[0].url;
          if (audioUrl) {
            currentAudioUrl = audioUrl;
            log('成功获取音频 URL');
            syncMirrorAudio();
            if (userInteracted && isPlaying && window.mirrorAudio) {
              window.mirrorAudio.play().catch(() => {});
            }
          } else {
            log('获取到的音频 URL 为空');
          }
        } else {
          log('获取音频 URL 失败:', data);
        }
      })
      .catch(err => {
        log('获取音频 URL 出错:', err.message);
      });
  }

  function handleControlCommand(data) {
    const command = data.command;
    log('收到控制命令:', command);

    switch (command) {
      case 'play':
        simulatePlay();
        requestMainPlayerControl('play');
        break;
      case 'pause':
        simulatePause();
        requestMainPlayerControl('pause');
        break;
      case 'next':
        requestMainPlayerControl('next');
        break;
      case 'prev':
        requestMainPlayerControl('prev');
        break;
      case 'playIndex':
        simulatePlayIndex(data.index);
        requestMainPlayerControl('playIndex', data.index);
        break;
    }
  }

  function sendSyncResponse() {
    if (!channel) return;

    const playlist = window.userPlaylist || [];
    const playerState = window.playerState || {};
    const currentSong = playerState.currentSong || null;
    const currentIndex = playerState.currentIndex || 0;
    const isPlaying = playerState.isPlaying || false;

    channel.postMessage({
      type: 'syncResponse',
      playlist: playlist,
      currentIndex: currentIndex,
      currentSong: currentSong,
      isPlaying: isPlaying
    });

    log('发送同步响应，播放列表:', playlist.length, '首');
  }

  function updateVisState() {
    window.visPlaylistState = {
      playlist: visPlaylist,
      currentIndex: currentIndex,
      currentSong: currentSong,
      isPlaying: isPlaying,
      audioUrl: currentAudioUrl
    };

    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({
        playlist: visPlaylist,
        currentIndex: currentIndex,
        currentSong: currentSong,
        isPlaying: isPlaying,
        audioUrl: currentAudioUrl,
        timestamp: Date.now()
      }));
    } catch (e) {}
  }

  function loadFromLocalStorage() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const data = JSON.parse(saved);
        if (Date.now() - data.timestamp < 30000) {
          visPlaylist = data.playlist || [];
          currentIndex = data.currentIndex || 0;
          currentSong = data.currentSong;
          isPlaying = data.isPlaying || false;
          currentAudioUrl = data.audioUrl || '';
          updateVisState();
          renderPlaylist();
          updateCurrentSongInfo();
          log('从 localStorage 恢复数据');
          return true;
        }
      }
    } catch (e) {
      log('从 localStorage 加载失败:', e);
    }
    return false;
  }

  let userInteracted = false;

  function syncMirrorAudio() {
    if (!currentAudioUrl) {
      log('没有音频 URL 可同步');
      return;
    }

    let isNewAudio = false;
    if (!window.mirrorAudio) {
      window.mirrorAudio = new Audio();
      window.mirrorAudio.crossOrigin = 'anonymous';
      window.mirrorAudio.volume = 0.5; // 设置音量，让分析器能获取到音频数据
      window.mirrorAudio.loop = false;
      window.mirrorAudio.muted = false; // 确保不是静音状态
      isNewAudio = true;
      log('创建新的镜像音频元素');
    }

    if (window.mirrorAudio.src !== currentAudioUrl) {
      window.mirrorAudio.src = currentAudioUrl;
      window.mirrorAudio.load();
      log('镜像音频源已更新:', currentAudioUrl);
    }

    if (isNewAudio) {
      setTimeout(() => {
        if (typeof window.onMirrorAudioCreated === 'function') {
          window.onMirrorAudioCreated();
        }
        window.dispatchEvent(new CustomEvent('mirrorAudioCreated'));
      }, 100);
    }

    log('syncMirrorAudio 播放检查:', { isPlaying, userInteracted, paused: window.mirrorAudio.paused });
    if (isPlaying && userInteracted) {
      log('尝试播放镜像音频...');
      const playPromise = window.mirrorAudio.play();
      if (playPromise) {
        playPromise.then(() => {
          log('镜像音频播放成功');
        }).catch(err => {
          if (err.name === 'NotAllowedError') {
            log('镜像音频播放需要用户交互');
          } else {
            log('镜像音频播放失败:', err.message);
          }
        });
      }
    } else if (!isPlaying) {
      log('暂停镜像音频');
      window.mirrorAudio.pause();
    }

    broadcastAudioSync();
  }

  function markUserInteracted() {
    if (!userInteracted) {
      userInteracted = true;
      log('用户已交互，可以播放音频');
      // 尝试恢复 audioContext
      if (window.audioContext && window.audioContext.state === 'suspended') {
        log('尝试恢复 audioContext...');
        window.audioContext.resume().then(() => {
          log('audioContext 已恢复');
        }).catch(err => {
          log('audioContext 恢复失败:', err);
        });
      }
      // 重新调用 syncMirrorAudio 来确保音频正确播放
      if (isPlaying) {
        log('用户交互后重新同步音频');
        syncMirrorAudio();
      }
    }
  }

  function broadcastAudioSync() {
    if (!channel) return;

    channel.postMessage({
      type: 'audioSync',
      audioUrl: currentAudioUrl,
      currentSong: currentSong,
      isPlaying: isPlaying
    });
  }

  function startAudioSyncPolling() {
    audioSyncInterval = setInterval(function() {
      try {
        const audioSyncStr = localStorage.getItem(AUDIO_SYNC_KEY);
        if (audioSyncStr) {
          const data = JSON.parse(audioSyncStr);
          if (Date.now() - data.timestamp < 1000) {
            if (data.audioUrl && data.audioUrl !== currentAudioUrl) {
              currentAudioUrl = data.audioUrl;
              currentSong = data.currentSong || currentSong;
              isPlaying = data.isPlaying || false;
              updateVisState();
              syncMirrorAudio();
            }
          }
        }
      } catch (e) {}
    }, SYNC_INTERVAL);
  }

  function renderPlaylist() {
    const container = document.getElementById('visPlaylistContent');
    if (!container) return;

    if (visPlaylist.length === 0) {
      container.innerHTML = `
        <div class="vis-playlist-empty">
          <div class="vis-playlist-empty-icon">🎵</div>
          <p>播放列表为空</p>
          <p style="font-size: 12px; margin-top: 10px;">请在主播放器中添加歌曲</p>
        </div>
      `;
      return;
    }

    let html = '';
    visPlaylist.forEach((song, index) => {
      const isActive = currentSong && currentSong.id === song.id;
      const artists = song.artists || (song.ar && song.ar.map(a => a.name).join(' / ')) || '未知歌手';

      let coverUrl = '';
      if (song.al && song.al.picUrl) {
        coverUrl = song.al.picUrl;
      } else if (song.al && song.al.pic_str) {
        coverUrl = 'https://p1.music.126.net/' + song.al.pic_str + '/' + song.al.pic + '.jpg';
      }

      if (coverUrl) {
        coverUrl = coverUrl.replace(/`/g, '').trim();
        if (coverUrl.startsWith('http://')) {
          coverUrl = coverUrl.replace('http://', 'https://');
        }
      } else {
        coverUrl = 'data:image/svg+xml,%3Csvg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"%3E%3Crect fill="%231a0a3e" width="100" height="100"/%3E%3Ctext x="50" y="55" text-anchor="middle" fill="%2300d4ff" font-size="40"%3E🎵%3C/text%3E%3C/svg%3E';
      }

      const playingHtml = isActive && isPlaying ? `
        <div class="vis-playlist-item-playing">
          <div class="vis-playing-bars">
            <div class="vis-playing-bar"></div>
            <div class="vis-playing-bar"></div>
            <div class="vis-playing-bar"></div>
            <div class="vis-playing-bar"></div>
          </div>
        </div>
      ` : (isActive ? '<i class="fas fa-volume-up"></i>' : '');

      html += `
        <div class="vis-playlist-item ${isActive ? 'active' : ''}" data-index="${index}">
          <div class="vis-playlist-item-cover">
            <img src="${coverUrl}" alt="${song.name}">
          </div>
          <div class="vis-playlist-item-info">
            <div class="vis-playlist-item-name">${song.name}</div>
            <div class="vis-playlist-item-artist">${artists}</div>
          </div>
          ${playingHtml}
        </div>
      `;
    });

    container.innerHTML = html;

    container.querySelectorAll('.vis-playlist-item').forEach(item => {
      item.addEventListener('click', function() {
        const index = parseInt(this.dataset.index);
        handlePlaylistItemClick(index);
      });
    });
  }

  function handlePlaylistItemClick(index) {
    log('点击播放列表项:', index);
    markUserInteracted();

    if (index >= 0 && index < visPlaylist.length) {
      currentIndex = index;
      currentSong = visPlaylist[index];
      isPlaying = true;

      updateVisState();
      renderPlaylist();
      updateCurrentSongInfo();
      updatePlayButton();

      window.visPlaylistState = window.visPlaylistState || {};
      window.visPlaylistState.isPlaying = true;
      window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
        detail: { isPlaying: true }
      }));

      requestMainPlayerControl('playIndex', index);

      if (currentSong && currentSong.id) {
        tryFetchAudioUrl(currentSong.id);
      }

      log('已切换到歌曲:', currentSong?.name);
    } else {
      log('无效的播放列表索引:', index);
    }
  }

  function updateCurrentSongInfo() {
    const titleEl = document.getElementById('currentSongTitle');
    const artistEl = document.getElementById('currentSongArtist');
    const coverEl = document.getElementById('currentSongCover');

    if (titleEl) {
      titleEl.textContent = currentSong ? currentSong.name : '未播放';
    }
    if (artistEl) {
      const artists = currentSong
        ? (currentSong.artists || (currentSong.ar && currentSong.ar.map(a => a.name).join(' / ')) || '-')
        : '-';
      artistEl.textContent = artists;
    }
    if (coverEl && currentSong) {
      let coverUrl = '';
      if (currentSong.al && currentSong.al.picUrl) {
        coverUrl = currentSong.al.picUrl;
      } else if (currentSong.al && currentSong.al.pic_str) {
        coverUrl = 'https://p1.music.126.net/' + currentSong.al.pic_str + '/' + currentSong.al.pic + '.jpg';
      }
      if (coverUrl) {
        coverUrl = coverUrl.replace(/`/g, '').trim();
        if (coverUrl.startsWith('http://')) {
          coverUrl = coverUrl.replace('http://', 'https://');
        }
        coverEl.src = coverUrl;
      }
    }
  }

  function updatePlayButton() {
    const btn = document.getElementById('visPlayBtn');
    if (btn) {
      btn.textContent = isPlaying ? '⏸' : '▶';
    }
  }

  function simulatePlay() {
    isPlaying = true;
    updateVisState();
    updatePlayButton();
    renderPlaylist();
    syncMirrorAudio();

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = true;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: true }
    }));
  }

  function simulatePause() {
    isPlaying = false;
    updateVisState();
    updatePlayButton();
    renderPlaylist();
    syncMirrorAudio();

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = false;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: false }
    }));
  }

  function simulatePlayIndex(index) {
    if (index < 0 || index >= visPlaylist.length) return;
    currentIndex = index;
    currentSong = visPlaylist[index];
    isPlaying = true;
    updateVisState();
    updatePlayButton();
    renderPlaylist();
    updateCurrentSongInfo();
    syncMirrorAudio();

    window.visPlaylistState = window.visPlaylistState || {};
    window.visPlaylistState.isPlaying = true;
    window.dispatchEvent(new CustomEvent('visPlaylistStateChanged', {
      detail: { isPlaying: true }
    }));
  }

  function requestMainPlayerControl(command, param) {
    try {
      localStorage.setItem('music-visio-control', JSON.stringify({
        command: command,
        param: param,
        timestamp: Date.now()
      }));
    } catch (e) {
      log('发送控制命令失败:', e);
    }
  }

  function updateConnectionStatus(connected) {
    isConnected = connected;
    const statusBar = document.getElementById('syncStatusBar');
    const statusText = document.getElementById('syncStatusText');
    const syncStatus = document.getElementById('syncStatus');

    if (statusBar) {
      if (connected) {
        statusBar.classList.remove('disconnected');
        statusText.textContent = '已同步';
      } else {
        statusBar.classList.add('disconnected');
        statusText.textContent = '未连接';
      }
    }
    if (syncStatus) {
      syncStatus.textContent = connected ? '已连接到主播放器' : '正在连接主播放器...';
    }
  }

  function setupUIHandlers() {
    const playlistBtn = document.getElementById('playlistBtn');
    const playlistSidebar = document.getElementById('playlistSidebar');
    const playlistSidebarClose = document.getElementById('playlistSidebarClose');
    const overlay = document.getElementById('overlay');
    const visPlayBtn = document.getElementById('visPlayBtn');
    const visPrevBtn = document.getElementById('visPrevBtn');
    const visNextBtn = document.getElementById('visNextBtn');
    const commonToggleBtn = document.getElementById('commonToggleBtn');

    if (playlistBtn && playlistSidebar) {
      playlistBtn.addEventListener('click', function() {
        markUserInteracted();
        playlistSidebar.classList.toggle('open');
        if (overlay) overlay.classList.toggle('active');
      });
    }

    if (playlistSidebarClose) {
      playlistSidebarClose.addEventListener('click', function() {
        markUserInteracted();
        playlistSidebar.classList.remove('open');
        if (overlay) overlay.classList.remove('active');
      });
    }

    if (overlay) {
      overlay.addEventListener('click', function() {
        markUserInteracted();
        playlistSidebar.classList.remove('open');
        overlay.classList.remove('active');
      });
    }

    if (visPlayBtn) {
      visPlayBtn.addEventListener('click', function() {
        markUserInteracted();
        if (visPlaylist.length === 0) {
          log('播放列表为空，无法播放');
          return;
        }
        if (isPlaying) {
          simulatePause();
          requestMainPlayerControl('pause');
        } else {
          if (currentIndex === -1 && visPlaylist.length > 0) {
            handlePlaylistItemClick(0);
          } else {
            simulatePlay();
            requestMainPlayerControl('play');
          }
        }
      });
    }

    if (visPrevBtn) {
      visPrevBtn.addEventListener('click', function() {
        markUserInteracted();
        if (visPlaylist.length === 0) {
          log('播放列表为空，无法切换');
          return;
        }
        const newIndex = (currentIndex - 1 + visPlaylist.length) % visPlaylist.length;
        handlePlaylistItemClick(newIndex);
      });
    }

    if (visNextBtn) {
      visNextBtn.addEventListener('click', function() {
        markUserInteracted();
        if (visPlaylist.length === 0) {
          log('播放列表为空，无法切换');
          return;
        }
        const newIndex = (currentIndex + 1) % visPlaylist.length;
        handlePlaylistItemClick(newIndex);
      });
    }

    if (commonToggleBtn) {
      commonToggleBtn.addEventListener('click', function() {
        markUserInteracted();
        try {
          localStorage.setItem('music-visio-toggle-player', JSON.stringify({
            timestamp: Date.now()
          }));
        } catch (e) {}
      });
    }

    document.addEventListener('click', function(e) {
      if (!e.target.closest('.controls') &&
          !e.target.closest('.playlist-sidebar') &&
          !e.target.closest('.sync-controls')) {
        markUserInteracted();
      }
    }, { once: true });
  }

  function startPolling() {
    let lastControlTimestamp = 0;

    syncInterval = setInterval(function() {
      try {
        const controlStr = localStorage.getItem('music-visio-control');
        if (controlStr) {
          const control = JSON.parse(controlStr);
          if (control.timestamp > lastControlTimestamp) {
            lastControlTimestamp = control.timestamp;
          }
        }

        if (!isConnected) {
          const saved = loadFromLocalStorage();
          if (saved) {
            updateConnectionStatus(true);
            syncMirrorAudio();
          }
        }
      } catch (e) {}
    }, SYNC_INTERVAL);
  }

  function init() {
    log('初始化播放列表同步模块');

    initBroadcastChannel();

    loadFromLocalStorage();

    setupUIHandlers();

    startPolling();

    startAudioSyncPolling();

    setTimeout(function() {
      requestSyncFromMain();
    }, 500);

    setTimeout(function() {
      requestSyncFromMain();
    }, 2000);

    window.visPlaylistSync = {
      getPlaylist: function() { return visPlaylist; },
      getCurrentSong: function() { return currentSong; },
      getCurrentIndex: function() { return currentIndex; },
      isPlaying: function() { return isPlaying; },
      isConnected: function() { return isConnected; },
      getMirrorAudio: function() { return window.mirrorAudio; },
      requestSync: requestSyncFromMain,
      broadcastControl: function(cmd, data) {
        if (channel) {
          channel.postMessage({
            type: 'controlCommand',
            command: cmd,
            ...data
          });
        }
      },
      syncAudio: syncMirrorAudio
    };

    // 触发事件通知 visualizer.js 可以初始化共享音频
    window.dispatchEvent(new CustomEvent('visPlaylistSyncReady'));
    log('visPlaylistSync 已创建，触发 visPlaylistSyncReady 事件');

    log('播放列表同步模块初始化完成');
  }

  function requestSyncFromMain() {
    log('请求同步数据...');

    if (channel) {
      channel.postMessage({ type: 'requestSync' });
      log('已发送 BroadcastChannel 同步请求');
    }

    try {
      localStorage.setItem('music-visio-request-sync', JSON.stringify({
        timestamp: Date.now(),
        source: 'visualizer'
      }));
      log('已发送 localStorage 同步请求');
    } catch (e) {}

    updateConnectionStatus(visPlaylist.length > 0);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }

})();