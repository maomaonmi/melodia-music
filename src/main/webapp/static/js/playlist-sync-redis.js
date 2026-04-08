/**
 * ============================================
 * 播放列表 Redis 同步模块
 * 使用 Redis 作为中间存储实现跨页面同步
 * ============================================
 */

(function() {
    'use strict';

    // 配置
    const CONFIG = {
        debug: true,
        syncInterval: 2000, // 定期同步间隔（毫秒）
        apiBase: '/api/playlist-sync'
    };

    // 调试日志
    function log(...args) {
        if (CONFIG.debug) {
            console.log('>>> [Playlist Sync Redis]', ...args);
        }
    }

    // 从 URL 参数获取用户ID
    function getUserIdFromUrl() {
        const urlParams = new URLSearchParams(window.location.search);
        // 只获取明确的用户ID参数，避免将歌曲ID(id)误认为是用户ID
        const uid = urlParams.get('uid') || urlParams.get('userId');
        if (uid) {
            log('从 URL 获取到用户ID:', uid);
            return uid;
        }
        return null;
    }

    // 获取用户ID
    function getUserId() {
        // 优先从 URL 参数获取（适用于 iframe 嵌入场景）
        const urlUserId = getUserIdFromUrl();
        if (urlUserId) {
            log('最终使用 URL 参数 userId:', urlUserId);
            return urlUserId;
        }

        // 尝试从全局变量获取
        if (typeof currentUserId !== 'undefined' && currentUserId) {
            log('最终使用全局变量 currentUserId:', currentUserId);
            return currentUserId;
        }
        if (typeof userId !== 'undefined' && userId) {
            log('最终使用全局变量 userId:', userId);
            return userId;
        }

        // 从 localStorage 获取 netease_user_info（项目使用的存储键）
        try {
            const userInfoStr = localStorage.getItem('netease_user_info');
            if (userInfoStr) {
                const userInfo = JSON.parse(userInfoStr);
                // 网易云返回的可能是 userId 或 id
                if (userInfo.userId) {
                    log('最终使用 localStorage netease_user_info.userId:', userInfo.userId);
                    return userInfo.userId;
                }
                if (userInfo.id) {
                    log('最终使用 localStorage netease_user_info.id:', userInfo.id);
                    return userInfo.id;
                }
                if (userInfo.uid) {
                    log('最终使用 localStorage netease_user_info.uid:', userInfo.uid);
                    return userInfo.uid;
                }
            }
        } catch (e) {}
        
        log('警告: 无法获取 userId');

        // 尝试其他可能的存储键
        try {
            const user = localStorage.getItem('user');
            if (user) {
                const userData = JSON.parse(user);
                if (userData.id) return userData.id;
                if (userData.userId) return userData.userId;
            }
        } catch (e) {}

        // 从 cookie 获取
        const cookies = document.cookie.split(';');
        for (let cookie of cookies) {
            const [name, value] = cookie.trim().split('=');
            if (name === 'userId' || name === 'uid') {
                return value;
            }
        }

        return null;
    }

    /**
     * 同步播放列表到 Redis
     */
    function syncToRedis() {
        const userId = getUserId();
        if (!userId) {
            log('无法获取用户ID，跳过同步');
            return;
        }

        const playlist = window.userPlaylist || [];
        const playerState = window.playerState || {};

        log('准备同步到 Redis, userId:', userId, '播放列表长度:', playlist.length);

        // 即使播放列表为空也要同步（清空 Redis 中的数据）
        // 但如果是初始化时的空列表，可以跳过
        // if (playlist.length === 0 && !playerState.currentSong) {
        //     log('播放列表为空且没有当前歌曲，跳过同步');
        //     return;
        // }

        const data = {
            userId: userId,
            playlistJson: JSON.stringify(playlist),
            currentSongJson: playerState.currentSong ? JSON.stringify(playerState.currentSong) : null,
            currentIndex: playerState.currentIndex || 0,
            isPlaying: playerState.isPlaying || false
        };

        const formData = new URLSearchParams();
        for (let key in data) {
            if (data[key] !== null && data[key] !== undefined) {
                formData.append(key, data[key]);
            }
        }

        fetch(CONFIG.apiBase + '/sync', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded'
            },
            body: formData.toString()
        })
        .then(response => response.json())
        .then(result => {
            // API 使用 code 字段判断成功（200 表示成功）
            if (result.code === 200) {
                log('播放列表已同步到 Redis, 歌曲数:', playlist.length);
            } else {
                log('同步失败:', result.message || '未知错误');
            }
        })
        .catch(error => {
            log('同步请求失败:', error.message);
        });
    }

    /**
     * 从 Redis 获取播放列表
     */
    function syncFromRedis() {
        const userId = getUserId();
        if (!userId) {
            log('无法获取用户ID，跳过获取');
            return;
        }

        log('准备从 Redis 获取, userId:', userId);

        fetch(CONFIG.apiBase + '/get?userId=' + encodeURIComponent(userId))
        .then(response => response.json())
        .then(result => {
            // API 使用 code 字段判断成功（200 表示成功）
            if (result.code === 200 && result.data) {
                const data = result.data;

                // 处理空播放列表的情况（清除操作）
                if (!data.playlistJson) {
                    log('Redis 中没有播放列表数据，清空本地播放列表');

                    // 清空本地播放列表
                    if (typeof window.userPlaylist !== 'undefined') {
                        window.userPlaylist.length = 0;
                    }

                    // 更新 playerState
                    if (typeof window.playerState !== 'undefined') {
                        window.playerState.playlist = [];
                        window.playerState.currentIndex = 0;
                        window.playerState.currentSong = null;
                        window.playerState.isPlaying = false;
                    }

                    // 清空 localStorage
                    try {
                        localStorage.removeItem('userPlaylist');
                        localStorage.removeItem('currentSong');
                    } catch (e) {}

                    // 重新渲染播放列表
                    if (typeof window.renderPlaylist === 'function') {
                        window.renderPlaylist();
                    }

                    return;
                }

                const playlist = JSON.parse(data.playlistJson);

                log('从 Redis 获取到播放列表:', playlist.length, '首歌曲');

                // 更新本地播放列表
                if (typeof window.userPlaylist !== 'undefined') {
                    window.userPlaylist.length = 0;
                    window.userPlaylist.push(...playlist);
                }

                // 更新 playerState
                if (typeof window.playerState !== 'undefined') {
                    window.playerState.playlist = playlist;
                    if (data.currentIndex !== undefined) {
                        window.playerState.currentIndex = data.currentIndex;
                    }
                    if (data.currentSongJson) {
                        window.playerState.currentSong = JSON.parse(data.currentSongJson);
                        log('设置当前歌曲:', window.playerState.currentSong.name);
                    }
                    if (data.isPlaying !== undefined) {
                        window.playerState.isPlaying = data.isPlaying;
                    }
                }

                // 保存到 localStorage
                try {
                    localStorage.setItem('userPlaylist', data.playlistJson);
                    if (data.currentSongJson) {
                        localStorage.setItem('currentSong', data.currentSongJson);
                    }
                } catch (e) {}

                // 重新渲染播放列表
                if (typeof window.renderPlaylist === 'function') {
                    window.renderPlaylist();
                    log('播放列表已重新渲染');
                }

                // 更新播放器 UI
                if (typeof window.updatePlayerUI === 'function') {
                    window.updatePlayerUI();
                }

                // 更新播放按钮
                if (typeof window.updatePlayButton === 'function') {
                    window.updatePlayButton();
                }
            } else {
                log('Redis 中没有播放列表数据');
            }
        })
        .catch(error => {
            log('获取请求失败:', error.message);
        });
    }

    /**
     * 更新当前播放歌曲到 Redis
     */
    function updateCurrentSongToRedis() {
        const userId = getUserId();
        if (!userId) return;

        const playerState = window.playerState || {};
        if (!playerState.currentSong) return;

        const formData = new URLSearchParams();
        formData.append('userId', userId);
        formData.append('currentSongJson', JSON.stringify(playerState.currentSong));
        formData.append('currentIndex', playerState.currentIndex || 0);
        formData.append('isPlaying', playerState.isPlaying || false);

        fetch(CONFIG.apiBase + '/current', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded'
            },
            body: formData.toString()
        })
        .then(response => response.json())
        .then(result => {
            // API 使用 code 字段判断成功（200 表示成功）
            if (result.code === 200) {
                log('当前歌曲已更新到 Redis');
            }
        })
        .catch(error => {
            log('更新当前歌曲失败:', error.message);
        });
    }

    // 定期同步定时器
    let syncIntervalId = null;

    /**
     * 启动定期同步
     */
    function startAutoSync() {
        if (syncIntervalId) {
            clearInterval(syncIntervalId);
        }

        // 立即同步一次
        syncFromRedis();

        // 定期同步
        syncIntervalId = setInterval(() => {
            syncFromRedis();
        }, CONFIG.syncInterval);

        log('自动同步已启动，间隔:', CONFIG.syncInterval, 'ms');
    }

    /**
     * 停止定期同步
     */
    function stopAutoSync() {
        if (syncIntervalId) {
            clearInterval(syncIntervalId);
            syncIntervalId = null;
            log('自动同步已停止');
        }
    }

    // 初始化标志
    let isInitialized = false;

    /**
     * 初始化
     */
    function init() {
        log('初始化 Redis 同步模块');

        const userId = getUserId();
        if (!userId) {
            log('未获取到用户ID，将在获取到后自动初始化');
            // 不再递归调用，等待用户ID通过消息传入
            // 暴露全局接口，以便外部调用
            window.PlaylistSyncRedis = {
                syncToRedis: syncToRedis,
                syncFromRedis: syncFromRedis,
                updateCurrentSong: updateCurrentSongToRedis,
                startAutoSync: startAutoSync,
                stopAutoSync: stopAutoSync,
                getUserId: getUserId,
                init: init // 暴露初始化函数，供外部调用
            };
            return;
        }

        if (isInitialized) {
            log('已经初始化过了，跳过');
            return;
        }

        isInitialized = true;
        log('用户ID:', userId);

        // 启动自动同步（从 Redis 获取）
        startAutoSync();

        // 暴露全局接口
        window.PlaylistSyncRedis = {
            syncToRedis: syncToRedis,
            syncFromRedis: syncFromRedis,
            updateCurrentSong: updateCurrentSongToRedis,
            startAutoSync: startAutoSync,
            stopAutoSync: stopAutoSync,
            getUserId: getUserId,
            init: init
        };

        log('Redis 同步模块初始化完成');
    }

    // 页面加载完成后初始化
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }

})();
