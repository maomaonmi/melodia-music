/**
 * ============================================
 * 播放列表跨页面同步模块
 * 用于 PCA 主页面和嵌入页面之间的播放列表同步
 * ============================================
 */

(function() {
    'use strict';

    // 同步配置
    const SYNC_CONFIG = {
        debug: true,
        syncInterval: 1000, // 定期同步间隔（毫秒）
    };

    // 调试日志
    function log(...args) {
        if (SYNC_CONFIG.debug) {
            console.log('>>> [Playlist Sync]', ...args);
        }
    }

    // 检查是否在 iframe 中
    const isInIframe = window.parent !== window;

    // 检查是否有父页面（PCA 主页面）
    const hasParent = isInIframe;

    log('模块加载，环境:', isInIframe ? '嵌入页面(iframe)' : '主页面');

    /**
     * 广播播放列表更新
     */
    function broadcastPlaylistUpdate() {
        // 获取当前播放列表数据
        const playlist = window.userPlaylist || [];
        const playerState = window.playerState || {};

        const message = {
            type: 'playlistUpdate',
            playlist: playlist,
            currentIndex: playerState.currentIndex || 0,
            currentSong: playerState.currentSong || null,
            isPlaying: playerState.isPlaying || false,
            timestamp: Date.now(),
            source: isInIframe ? 'embed' : 'parent'
        };

        log('广播播放列表:', playlist.length, '首歌曲，来源:', message.source);

        // 如果在 iframe 中，向父页面发送
        if (isInIframe) {
            try {
                window.parent.postMessage(message, '*');
                log('已向父页面发送');
            } catch (e) {
                log('向父页面发送失败:', e.message);
            }
        } else {
            // 如果在主页面，向所有 iframe 发送
            const iframes = document.querySelectorAll('iframe');
            log('发现 iframe 数量:', iframes.length);

            iframes.forEach((iframe, index) => {
                try {
                    if (iframe.contentWindow) {
                        iframe.contentWindow.postMessage(message, '*');
                        log('已向 iframe', index, '发送');
                    }
                } catch (e) {
                    log('向 iframe', index, '发送失败:', e.message);
                }
            });
        }
    }

    /**
     * 发送歌曲切换到 iframe
     */
    function sendSongToIframe(song, isPlaying) {
        if (isInIframe) {
            log('嵌入页面不需要发送歌曲到 iframe');
            return;
        }

        const iframes = document.querySelectorAll('iframe');
        log('发送歌曲到 iframe:', song?.name, '数量:', iframes.length);

        iframes.forEach((iframe, index) => {
            try {
                if (iframe.contentWindow) {
                    iframe.contentWindow.postMessage({
                        type: 'songChanged',
                        song: song,
                        isPlaying: isPlaying,
                        currentIndex: window.playerState?.currentIndex || 0
                    }, '*');
                    log('已向 iframe', index, '发送歌曲');
                }
            } catch (e) {
                log('向 iframe', index, '发送歌曲失败:', e.message);
            }
        });
    }

    /**
     * 请求同步播放列表
     */
    function requestPlaylistSync() {
        if (!isInIframe) {
            log('主页面不需要请求同步');
            return;
        }

        const message = {
            type: 'requestPlaylist',
            timestamp: Date.now()
        };

        try {
            window.parent.postMessage(message, '*');
            log('已向父页面请求播放列表');
        } catch (e) {
            log('请求同步失败:', e.message);
        }
    }

    /**
     * 带重试的请求同步
     */
    function requestPlaylistSyncWithRetry(maxRetries = 3, delay = 1000) {
        if (!isInIframe) return;

        let attempts = 0;
        const tryRequest = () => {
            attempts++;
            log('请求播放列表，尝试', attempts, '/', maxRetries);
            requestPlaylistSync();

            if (attempts < maxRetries) {
                setTimeout(tryRequest, delay);
            }
        };

        tryRequest();
    }

    /**
     * 应用接收到的播放列表
     */
    function applyPlaylistUpdate(data) {
        log('应用播放列表更新:', data.playlist?.length || 0, '首歌曲');

        if (!data.playlist || !Array.isArray(data.playlist)) {
            log('无效的播放列表数据');
            return;
        }

        // 更新 userPlaylist
        if (typeof window.userPlaylist !== 'undefined') {
            window.userPlaylist.length = 0;
            window.userPlaylist.push(...data.playlist);
            log('userPlaylist 已更新');
        }

        // 更新 playerState
        if (typeof window.playerState !== 'undefined') {
            window.playerState.playlist = data.playlist;

            if (data.currentIndex !== undefined) {
                window.playerState.currentIndex = data.currentIndex;
            }
            if (data.currentSong) {
                window.playerState.currentSong = data.currentSong;
            }
            if (data.isPlaying !== undefined) {
                window.playerState.isPlaying = data.isPlaying;
            }
            log('playerState 已更新');
        }

        // 保存到 localStorage
        try {
            localStorage.setItem('userPlaylist', JSON.stringify(data.playlist));
            if (data.currentSong) {
                localStorage.setItem('currentSong', JSON.stringify(data.currentSong));
            }
            log('已保存到 localStorage');
        } catch (e) {
            log('保存到 localStorage 失败:', e.message);
        }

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
    }

    /**
     * 处理接收到的消息
     */
    function handleMessage(event) {
        const data = event.data;
        if (!data || !data.type) return;

        // 只处理 playlist 相关的消息
        if (data.type !== 'playlistUpdate' && data.type !== 'requestPlaylist') {
            return; // 忽略其他类型的消息（如 iframe-pos）
        }

        log('收到消息:', data.type, '来自:', event.origin || 'unknown', '当前环境:', isInIframe ? 'iframe' : 'parent');

        switch (data.type) {
            case 'playlistUpdate':
                // 避免循环同步：如果消息来自同一环境则忽略
                if (data.source === (isInIframe ? 'embed' : 'parent')) {
                    log('忽略来自同一环境的消息');
                    return;
                }
                applyPlaylistUpdate(data);
                break;

            case 'requestPlaylist':
                // 收到播放列表请求，发送当前播放列表
                // 只有主页面响应请求
                if (isInIframe) {
                    log('嵌入页面忽略请求');
                    return;
                }
                log('主页面收到请求，准备发送播放列表');
                // 延迟发送，确保数据已准备好
                setTimeout(() => {
                    broadcastPlaylistUpdate();
                }, 100);
                break;

            case 'requestUserId':
                // 收到用户ID请求，发送用户ID给嵌入页面
                if (isInIframe) {
                    log('嵌入页面忽略 userId 请求');
                    return; // 嵌入页面不响应
                }
                log('主页面收到 userId 请求');
                // 获取用户ID
                let uid = null;
                try {
                    const userInfoStr = localStorage.getItem('netease_user_info');
                    if (userInfoStr) {
                        const userInfo = JSON.parse(userInfoStr);
                        uid = userInfo.userId || userInfo.id || userInfo.uid;
                        log('从 localStorage 获取到用户ID:', uid);
                    } else {
                        log('localStorage 中没有 netease_user_info');
                    }
                } catch (e) {
                    log('获取用户ID失败:', e.message);
                }

                if (uid && event.source) {
                    log('发送用户ID给嵌入页面:', uid);
                    event.source.postMessage({ type: 'userId', userId: uid }, '*');
                } else {
                    log('无法发送用户ID，uid=', uid, 'event.source=', event.source);
                }
                break;

            default:
                log('未知消息类型:', data.type);
        }
    }

    /**
     * 初始化同步模块
     */
    function init() {
        log('初始化同步模块');

        // 监听消息
        window.addEventListener('message', handleMessage);
        log('消息监听器已注册');

        // 如果是嵌入页面，请求同步
        if (isInIframe) {
            // 延迟请求，确保父页面已加载
            setTimeout(() => {
                requestPlaylistSyncWithRetry(3, 1000);
            }, 500);
        }

        // 暴露全局接口
        window.PlaylistSync = {
            broadcast: broadcastPlaylistUpdate,
            request: requestPlaylistSync,
            sendSong: sendSongToIframe,
            isInIframe: isInIframe
        };

        log('同步模块初始化完成');
    }

    // 页面加载完成后初始化
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }

})();
