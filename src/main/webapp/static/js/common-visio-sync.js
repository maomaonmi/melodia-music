(function() {
  'use strict';

  const CHANNEL_NAME = 'music-visio-sync';
  const CONTROL_KEY = 'music-visio-control';
  const TOGGLE_PLAYER_KEY = 'music-visio-toggle-player';
  const AUDIO_SYNC_KEY = 'music-visio-audio-sync';
  const SYNC_INTERVAL = 200;

  let channel = null;
  let syncInterval = null;
  let toggleInterval = null;
  let lastProcessedControl = 0;
  let lastProcessedToggle = 0;

  function log(...args) {
    // 调试信息已禁用
    // console.log('[Common-Visio-Sync]', ...args);
  }

  function initBroadcastChannel() {
    try {
      channel = new BroadcastChannel(CHANNEL_NAME);
      channel.onmessage = handleChannelMessage;
      log('BroadcastChannel 初始化成功');
      return true;
    } catch (e) {
      log('BroadcastChannel 不支持');
      return false;
    }
  }

  function handleChannelMessage(event) {
    const data = event.data;
    if (!data || !data.type) return;

    log('收到消息:', data.type);

    switch (data.type) {
      case 'requestSync':
        sendSyncResponse();
        break;
      case 'controlCommand':
        handleControlCommand(data);
        break;
      case 'audioSync':
        handleAudioSync(data);
        break;
    }
  }

  function sendSyncResponse() {
    const playlist = window.userPlaylist || [];
    const playerState = window.playerState || {};
    const currentSong = playerState.currentSong || null;
    const currentIndex = playerState.currentIndex || 0;
    const isPlaying = playerState.isPlaying || false;
    const audioUrl = playerState.audioElement?.src || '';

    log('准备发送同步响应，播放列表:', playlist.length, '首');

    const syncData = {
      type: 'syncResponse',
      playlist: playlist,
      currentIndex: currentIndex,
      currentSong: currentSong,
      isPlaying: isPlaying,
      audioUrl: audioUrl
    };

    if (channel) {
      channel.postMessage(syncData);
      log('已发送 BroadcastChannel 同步响应');
    }

    try {
      localStorage.setItem('music-visio-sync', JSON.stringify({
        ...syncData,
        timestamp: Date.now()
      }));
      log('已保存到 localStorage');
    } catch (e) {}
  }

  function broadcastPlaylistUpdate() {
    if (!channel) return;

    const playlist = window.userPlaylist || [];
    const playerState = window.playerState || {};
    const audioUrl = playerState.audioElement?.src || '';

    channel.postMessage({
      type: 'playlistUpdate',
      playlist: playlist,
      currentIndex: playerState.currentIndex || 0,
      currentSong: playerState.currentSong || null,
      isPlaying: playerState.isPlaying || false,
      audioUrl: audioUrl
    });

    log('广播播放列表更新');
  }

  function broadcastSongChange(song, audioUrl, isPlaying) {
    if (!channel) return;

    const playerState = window.playerState || {};

    channel.postMessage({
      type: 'songChanged',
      song: song,
      index: playerState.currentIndex || 0,
      isPlaying: isPlaying,
      audioUrl: audioUrl
    });

    log('广播歌曲切换:', song?.name);
  }

  function broadcastPlaybackState(isPlaying) {
    log('broadcastPlaybackState 被调用:', isPlaying, 'playerState.isPlaying:', window.playerState?.isPlaying);
    if (!channel) return;

    const playerState = window.playerState || {};
    const audioUrl = playerState.audioElement?.src || '';

    channel.postMessage({
      type: 'playbackStateChanged',
      isPlaying: isPlaying,
      audioUrl: audioUrl
    });
  }

  function broadcastAudioSync() {
    if (!channel) return;

    const playerState = window.playerState || {};
    const audioUrl = playerState.audioElement?.src || '';

    channel.postMessage({
      type: 'audioSync',
      audioUrl: audioUrl,
      currentSong: playerState.currentSong,
      isPlaying: playerState.isPlaying
    });

    try {
      localStorage.setItem(AUDIO_SYNC_KEY, JSON.stringify({
        audioUrl: audioUrl,
        currentSong: playerState.currentSong,
        isPlaying: playerState.isPlaying,
        timestamp: Date.now()
      }));
    } catch (e) {}
  }

  function handleControlCommand(data) {
    const command = data.command;
    log('处理控制命令:', command);

    switch (command) {
      case 'play':
        handlePlay();
        break;
      case 'pause':
        handlePause();
        break;
      case 'next':
        handleNext();
        break;
      case 'prev':
        handlePrev();
        break;
      case 'playIndex':
        handlePlayIndex(data.index);
        break;
    }
  }

  function handleAudioSync(data) {
    log('收到音频同步请求，忽略（主播放器端）');
  }

  function handlePlay() {
    if (typeof window.togglePlay === 'function') {
      const playerState = window.playerState || {};
      if (!playerState.isPlaying) {
        window.togglePlay();
      }
    }
  }

  function handlePause() {
    if (typeof window.togglePlay === 'function') {
      const playerState = window.playerState || {};
      if (playerState.isPlaying) {
        window.togglePlay();
      }
    }
  }

  function handleNext() {
    if (typeof window.playNext === 'function') {
      window.playNext();
    }
  }

  function handlePrev() {
    if (typeof window.playPrevious === 'function') {
      window.playPrevious();
    }
  }

  function handlePlayIndex(index) {
    if (typeof window.playFromPlaylist === 'function') {
      window.playFromPlaylist(index);
    }
  }

  function pollLocalStorageControl() {
    try {
      const controlStr = localStorage.getItem(CONTROL_KEY);
      if (controlStr) {
        const control = JSON.parse(controlStr);
        if (control.timestamp > lastProcessedControl) {
          lastProcessedControl = control.timestamp;
          log('从 localStorage 收到控制命令:', control.command);
          handleControlCommand({ command: control.command, index: control.param });
          localStorage.removeItem(CONTROL_KEY);
        }
      }
    } catch (e) {}
  }

  function pollTogglePlayer() {
    try {
      const toggleStr = localStorage.getItem(TOGGLE_PLAYER_KEY);
      if (toggleStr) {
        const toggle = JSON.parse(toggleStr);
        if (toggle.timestamp > lastProcessedToggle) {
          lastProcessedToggle = toggle.timestamp;
          log('收到切换播放器显示命令');
          togglePlayerVisibility();
          localStorage.removeItem(TOGGLE_PLAYER_KEY);
        }
      }

      const requestSyncStr = localStorage.getItem('music-visio-request-sync');
      if (requestSyncStr) {
        const requestSync = JSON.parse(requestSyncStr);
        if (requestSync.timestamp > Date.now() - 5000) {
          log('收到 localStorage 同步请求');
          sendSyncResponse();
        }
        localStorage.removeItem('music-visio-request-sync');
      }
    } catch (e) {}
  }

  function togglePlayerVisibility() {
    const playerBar = document.getElementById('playerBar');
    const playlistPanel = document.getElementById('playlistPanel');

    if (playerBar) {
      playerBar.classList.toggle('hidden');
    }
    if (playlistPanel) {
      if (playlistPanel.classList.contains('show')) {
        playlistPanel.classList.remove('show');
      } else {
        playlistPanel.classList.add('show');
      }
    }
  }

  function setupPlayerStateListeners() {
    if (typeof window.playerState === 'undefined') {
      window.playerState = {};
    }

    const originalPlaySong = window.playSongInPlayer;
    if (originalPlaySong) {
      window.playSongInPlayer = async function(song) {
        const result = await originalPlaySong.apply(this, arguments);
        // 等待音频实际开始播放后再广播
        setTimeout(() => {
          log('playSongInPlayer 完成，广播歌曲切换，isPlaying:', window.playerState?.isPlaying);
          broadcastSongChange(song, window.playerState.audioElement?.src, window.playerState.isPlaying);
          broadcastAudioSync();
        }, 500);
        return result;
      };
    }

    const originalTogglePlay = window.togglePlay;
    if (originalTogglePlay) {
      window.togglePlay = function() {
        const result = originalTogglePlay.apply(this, arguments);
        setTimeout(() => {
          broadcastPlaybackState(window.playerState.isPlaying);
          broadcastAudioSync();
        }, 100);
        return result;
      };
    }

    const originalPlayNext = window.playNext;
    if (originalPlayNext) {
      window.playNext = function() {
        const result = originalPlayNext.apply(this, arguments);
        setTimeout(() => {
          broadcastSongChange(window.playerState.currentSong, window.playerState.audioElement?.src, true);
          broadcastAudioSync();
        }, 100);
        return result;
      };
    }

    const originalPlayPrevious = window.playPrevious;
    if (originalPlayPrevious) {
      window.playPrevious = function() {
        const result = originalPlayPrevious.apply(this, arguments);
        setTimeout(() => {
          broadcastSongChange(window.playerState.currentSong, window.playerState.audioElement?.src, true);
          broadcastAudioSync();
        }, 100);
        return result;
      };
    }

    if (typeof window.onPlayStateChange === 'undefined') {
      window.onPlayStateChange = [];
    }
    if (Array.isArray(window.onPlayStateChange)) {
      window.onPlayStateChange.push(function(song, isPlaying) {
        setTimeout(() => {
          broadcastPlaybackState(isPlaying);
          broadcastAudioSync();
        }, 100);
      });
    } else {
      const originalCallback = window.onPlayStateChange;
      window.onPlayStateChange = [originalCallback, function(song, isPlaying) {
        setTimeout(() => {
          broadcastPlaybackState(isPlaying);
          broadcastAudioSync();
        }, 100);
      }];
    }
  }

  function startSync() {
    syncInterval = setInterval(function() {
      pollLocalStorageControl();
    }, SYNC_INTERVAL);

    toggleInterval = setInterval(function() {
      pollTogglePlayer();
    }, SYNC_INTERVAL);

    log('开始轮询 localStorage');
  }

  function init() {
    log('初始化 Common-Visio-Sync 模块');

    initBroadcastChannel();

    setupPlayerStateListeners();

    startSync();

    window.commonVisioSync = {
      broadcastUpdate: broadcastPlaylistUpdate,
      broadcastSongChange: broadcastSongChange,
      broadcastPlaybackState: broadcastPlaybackState,
      broadcastAudioSync: broadcastAudioSync,
      isChannelSupported: function() { return channel !== null; }
    };

    log('Common-Visio-Sync 模块初始化完成');

    setTimeout(function() {
      broadcastPlaylistUpdate();
      log('发送初始播放列表广播');
    }, 500);
  }

  function waitForCommonJS() {
    if (typeof window.playSongInPlayer === 'function') {
      log('common.js 已加载，开始初始化');
      init();
    } else {
      log('等待 common.js 加载...');
      setTimeout(waitForCommonJS, 100);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', waitForCommonJS);
  } else {
    waitForCommonJS();
  }

})();