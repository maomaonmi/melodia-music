const { app, BrowserWindow, ipcMain, screen, desktopCapturer, globalShortcut } = require('electron');
const path = require('path');

// 设置控制台编码为 UTF-8 (Windows)
if (process.platform === 'win32') {
    const { exec } = require('child_process');
    exec('chcp 65001', (err) => {
        if (err) console.log('Failed to set UTF-8 encoding');
    });
}

// Windows API 常量
const WS_THICKFRAME = 0x00040000;
const WS_BORDER = 0x00800000;
const WS_CAPTION = 0x00C00000;
const GWL_STYLE = -16;

// 启用 Windows 窗口调整大小边框
function enableResizeBorder(window) {
    if (process.platform === 'win32') {
        try {
            const hwnd = window.getNativeWindowHandle();
            // 使用 node-ffi 或 electron 内置方法修改窗口样式
            // 这里使用 electron 的 setResizable 确保生效
            window.setResizable(true);
            window.setMinimumSize(800, 600);
            console.log('[Electron] 已启用窗口调整大小边框');
            // 发送日志到渲染进程
            if (mainWindow) {
                mainWindow.webContents.send('main-process-log', '[Electron] 已启用窗口调整大小边框');
            }
        } catch (err) {
            console.error('[Electron] 启用调整大小边框失败:', err);
            if (mainWindow) {
                mainWindow.webContents.send('main-process-log', '[Electron] 启用调整大小边框失败: ' + err.message);
            }
        }
    }
}

let mainWindow;
let floatWindow; // 悬浮球窗口
let lyricsWindow; // 桌面歌词窗口
let isRecording = false;

function createWindows() {
    // 1. 创建主程序窗口（四边四角可调整大小）
    mainWindow = new BrowserWindow({
        width: 1200,
        height: 800,
        minWidth: 800,
        minHeight: 600,
        show: true, // 初始显示
        frame: true, // 显示边框
        resizable: true, // 可调整大小
        thickFrame: true, // 启用 Windows 的厚边框
        titleBarStyle: 'default', // 使用默认标题栏
        webPreferences: {
            nodeIntegration: true,
            contextIsolation: false
        },
        icon: path.join(__dirname, 'icon.png')
    });
    
    // 确保窗口可以调整大小（Windows 特定）
    if (process.platform === 'win32') {
        mainWindow.setResizable(true);
    }
    
    // 窗口加载完成后启用调整大小边框
    mainWindow.webContents.on('did-finish-load', () => {
        console.log('[Electron] 主窗口加载完成');
        // 延迟一点确保页面 IPC 已初始化
        setTimeout(() => {
            enableResizeBorder(mainWindow);
        }, 1000);
    });

    // 加载你现有的 JSP 项目
    mainWindow.loadURL('http://localhost:8083/index.jsp');

    // 主窗口关闭时退出应用
    mainWindow.on('closed', () => {
        mainWindow = null;
        if (floatWindow) {
            floatWindow.close();
        }
    });

    // 2. 创建悬浮球窗口（可调整大小）
    floatWindow = new BrowserWindow({
        width: 320,
        height: 500,
        minWidth: 280,
        minHeight: 400,
        type: 'toolbar',
        frame: false,
        transparent: true,
        alwaysOnTop: true,
        resizable: true,
        skipTaskbar: true,
        webPreferences: {
            nodeIntegration: true,
            contextIsolation: false
        }
    });

    // 加载悬浮球页面
    floatWindow.loadFile('float.html');

    // 设置悬浮球初始位置（屏幕右下角）
    const { width, height } = screen.getPrimaryDisplay().workAreaSize;
    floatWindow.setPosition(width - 320, height - 450);

    // 悬浮球窗口关闭处理
    floatWindow.on('closed', () => {
        floatWindow = null;
    });
    
    // 监听窗口隐藏/显示，确保点击穿透正确
    floatWindow.on('hide', () => {
        if (floatWindow && !floatWindow.isDestroyed()) {
            floatWindow.setIgnoreMouseEvents(true);
        }
    });
    
    floatWindow.on('show', () => {
        if (floatWindow && !floatWindow.isDestroyed()) {
            floatWindow.setIgnoreMouseEvents(false);
        }
    });
}

// 创建桌面歌词窗口（四边四角可调整大小）
function createLyricsWindow() {
    const { width, height } = screen.getPrimaryDisplay().workAreaSize;
    
    lyricsWindow = new BrowserWindow({
        width: 900,
        height: 420, // 增加高度确保7行歌词完整显示
        minWidth: 600,
        minHeight: 300,
        x: Math.round((width - 900) / 2),
        y: Math.round((height - 420) / 2), // 居中显示
        frame: false,
        transparent: true,
        alwaysOnTop: true,
        skipTaskbar: true,
        resizable: true,
        thickFrame: true, // 启用 Windows 的厚边框
        minimizable: false,
        maximizable: false,
        show: false, // 初始隐藏
        webPreferences: {
            nodeIntegration: true,
            contextIsolation: false
        }
    });
    
    lyricsWindow.loadFile('lyrics.html');
    
    // 默认设置点击穿透（解锁状态下可以拖动）
    lyricsWindow.setIgnoreMouseEvents(false);
    
    // 确保窗口可以调整大小（Windows 特定）
    if (process.platform === 'win32') {
        lyricsWindow.setResizable(true);
    }
    
    // 窗口加载完成后启用调整大小边框
    lyricsWindow.webContents.on('did-finish-load', () => {
        if (process.platform === 'win32') {
            lyricsWindow.setResizable(true);
            lyricsWindow.setMinimumSize(400, 120);
            console.log('[Electron] 歌词窗口已启用调整大小');
        }
    });
    
    // 打开开发者工具以便调试（取消注释以调试）
    lyricsWindow.webContents.openDevTools({ mode: 'detach' });
    
    lyricsWindow.on('closed', () => {
        lyricsWindow = null;
    });
}

// 应用启动时创建窗口
app.whenReady().then(() => {
    createWindows();
    createLyricsWindow();
    
    // 延迟创建 AI 悬浮球
    setTimeout(() => {
        createAIFloatBallWindow();
    }, 3000);
    
    // 注册全局热键 Ctrl+Alt+S 触发识曲
    const ret = globalShortcut.register('CommandOrControl+Alt+S', () => {
        console.log('[Electron] 全局热键触发：开始识曲');
        
        if (isRecording) {
            console.log('[Electron] 已经在录音中，停止识曲');
            // 停止识曲
            isRecording = false;
            if (mainWindow) {
                mainWindow.webContents.send('stop-audio-match');
            }
            if (floatWindow) {
                floatWindow.webContents.send('match-finished');
            }
        } else {
            console.log('[Electron] 开始识曲');
            // 开始识曲
            isRecording = true;
            if (mainWindow) {
                mainWindow.webContents.send('do-audio-match');
            }
            if (floatWindow) {
                floatWindow.webContents.send('match-started');
            }
        }
    });
    
    if (!ret) {
        console.error('[Electron] 全局热键注册失败');
    } else {
        console.log('[Electron] 全局热键 Ctrl+Alt+S 已注册');
    }
});

// macOS: 点击 dock 图标时重新创建窗口
app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) {
        createWindows();
        createLyricsWindow();
    }
});

// 所有窗口关闭时退出应用（Windows/Linux）
app.on('window-all-closed', () => {
    // 注销全局热键
    globalShortcut.unregisterAll();
    
    if (process.platform !== 'darwin') {
        app.quit();
    }
});

// 监听悬浮球传来的指令：开始识曲
ipcMain.on('start-match', () => {
    console.log('[Electron] 收到悬浮球指令：开始识曲');
    
    if (isRecording) {
        console.log('[Electron] 已经在录音中，忽略重复指令');
        return;
    }
    
    isRecording = true;
    
    // 通知主窗口开始识曲
    if (mainWindow) {
        mainWindow.webContents.send('do-audio-match');
    }
    
    // 通知悬浮球录音已开始
    if (floatWindow) {
        floatWindow.webContents.send('match-started');
    }
});

// 监听悬浮球传来的指令：停止识曲
ipcMain.on('stop-match', () => {
    console.log('[Electron] 收到悬浮球指令：停止识曲');
    
    if (!isRecording) {
        console.log('[Electron] 未在录音中，忽略停止指令');
        return;
    }
    
    isRecording = false;
    
    // 通知主窗口停止识曲
    if (mainWindow) {
        mainWindow.webContents.send('stop-audio-match');
    }
});

// 监听来自主窗口的消息：识曲成功
ipcMain.on('match-success', (event, songInfo) => {
    console.log('[Electron] 识曲成功:', songInfo);
    
    isRecording = false;
    
    // 通知悬浮球显示结果
    if (floatWindow) {
        floatWindow.webContents.send('match-completed', songInfo);
    }
});

// 监听来自主窗口的消息：识曲失败
ipcMain.on('match-failed', () => {
    console.log('[Electron] 识曲失败');
    
    isRecording = false;
    
    // 通知悬浮球识曲失败
    if (floatWindow) {
        floatWindow.webContents.send('match-failed');
    }
});

// 监听来自主窗口的消息：识曲停止/完成
ipcMain.on('match-finished', () => {
    console.log('[Electron] 识曲完成/停止');
    
    isRecording = false;
    
    // 通知悬浮球停止动画
    if (floatWindow) {
        floatWindow.webContents.send('match-finished');
    }
});

// 监听悬浮球传来的指令：文件识别
ipcMain.on('file-match', (event, fileData) => {
    console.log('[Electron] 收到悬浮球指令：文件识别', fileData.name);
    
    // 通知主窗口进行文件识别
    if (mainWindow) {
        mainWindow.webContents.send('do-file-match', fileData);
    }
});

// 监听悬浮球传来的指令：播放歌曲
ipcMain.on('play-song', (event, songInfo) => {
    console.log('[Electron] 收到悬浮球指令：播放歌曲', songInfo);
    
    // 通知主窗口播放歌曲
    if (mainWindow) {
        mainWindow.webContents.send('play-song-in-main', songInfo);
    }
    
    // 显示主窗口并聚焦
    if (mainWindow) {
        if (mainWindow.isMinimized()) {
            mainWindow.restore();
        }
        mainWindow.show();
        mainWindow.focus();
    }
});

// 监听悬浮球传来的指令：显示主窗口
ipcMain.on('show-main-window', () => {
    if (mainWindow) {
        if (mainWindow.isMinimized()) {
            mainWindow.restore();
        }
        mainWindow.show();
        mainWindow.focus();
    }
});

// ==================== 窗口缩放功能 ====================
// 存储正在缩放的窗口信息
let resizingWindow = null;
let resizingDirection = null;
let resizingStartBounds = null;
let resizingStartPoint = null;

ipcMain.on('start-resize', (event, direction) => {
    const win = BrowserWindow.fromWebContents(event.sender);
    if (win) {
        console.log('[Electron] 开始缩放:', direction);
        
        resizingWindow = win;
        resizingDirection = direction;
        resizingStartBounds = win.getBounds();
        resizingStartPoint = screen.getCursorScreenPoint();
        
        // 开始监听鼠标移动
        startResizeTracking();
    }
});

function startResizeTracking() {
    if (!resizingWindow) return;
    
    const trackResize = () => {
        if (!resizingWindow || resizingWindow.isDestroyed()) {
            stopResizeTracking();
            return;
        }
        
        const currentPoint = screen.getCursorScreenPoint();
        const deltaX = currentPoint.x - resizingStartPoint.x;
        const deltaY = currentPoint.y - resizingStartPoint.y;
        
        const newBounds = { ...resizingStartBounds };
        const minWidth = 280;
        const minHeight = 400;
        
        // 根据方向调整大小和位置
        switch (resizingDirection) {
            case 'e': // 右边
                newBounds.width = Math.max(minWidth, resizingStartBounds.width + deltaX);
                break;
            case 'w': // 左边
                newBounds.width = Math.max(minWidth, resizingStartBounds.width - deltaX);
                newBounds.x = resizingStartBounds.x + (resizingStartBounds.width - newBounds.width);
                break;
            case 's': // 下边
                newBounds.height = Math.max(minHeight, resizingStartBounds.height + deltaY);
                break;
            case 'n': // 上边
                newBounds.height = Math.max(minHeight, resizingStartBounds.height - deltaY);
                newBounds.y = resizingStartBounds.y + (resizingStartBounds.height - newBounds.height);
                break;
            case 'se': // 右下
                newBounds.width = Math.max(minWidth, resizingStartBounds.width + deltaX);
                newBounds.height = Math.max(minHeight, resizingStartBounds.height + deltaY);
                break;
            case 'sw': // 左下
                newBounds.width = Math.max(minWidth, resizingStartBounds.width - deltaX);
                newBounds.x = resizingStartBounds.x + (resizingStartBounds.width - newBounds.width);
                newBounds.height = Math.max(minHeight, resizingStartBounds.height + deltaY);
                break;
            case 'ne': // 右上
                newBounds.width = Math.max(minWidth, resizingStartBounds.width + deltaX);
                newBounds.height = Math.max(minHeight, resizingStartBounds.height - deltaY);
                newBounds.y = resizingStartBounds.y + (resizingStartBounds.height - newBounds.height);
                break;
            case 'nw': // 左上
                newBounds.width = Math.max(minWidth, resizingStartBounds.width - deltaX);
                newBounds.x = resizingStartBounds.x + (resizingStartBounds.width - newBounds.width);
                newBounds.height = Math.max(minHeight, resizingStartBounds.height - deltaY);
                newBounds.y = resizingStartBounds.y + (resizingStartBounds.height - newBounds.height);
                break;
        }
        
        resizingWindow.setBounds(newBounds);
    };
    
    // 使用 setInterval 持续跟踪（Node.js 环境没有 requestAnimationFrame）
    const resizeInterval = setInterval(() => {
        if (!resizingWindow) {
            clearInterval(resizeInterval);
            return;
        }
        trackResize();
    }, 16); // 约 60fps
}

function stopResizeTracking() {
    resizingWindow = null;
    resizingDirection = null;
    resizingStartBounds = null;
    resizingStartPoint = null;
}

// 监听鼠标释放事件来停止缩放
ipcMain.on('stop-resize', () => {
    stopResizeTracking();
});

// 获取系统音频源 ID（用于内录）
ipcMain.handle('get-system-audio-id', async () => {
    try {
        console.log('[Electron] 获取系统音频源...');
        const sources = await desktopCapturer.getSources({ types: ['screen'] });
        if (sources && sources.length > 0) {
            console.log('[Electron] 获取到系统音频源:', sources[0].id);
            return sources[0].id;
        }
        throw new Error('未找到系统音频源');
    } catch (err) {
        console.error('[Electron] 获取系统音频源失败:', err);
        throw err;
    }
});

// ==================== 桌面歌词功能 ====================

// 显示/隐藏桌面歌词窗口
ipcMain.on('toggle-lyrics-window', () => {
    console.log('[Electron] 收到 toggle-lyrics-window 消息');
    console.log('[Electron] lyricsWindow 存在:', !!lyricsWindow);
    if (lyricsWindow) {
        console.log('[Electron] 歌词窗口当前可见:', lyricsWindow.isVisible());
        if (lyricsWindow.isVisible()) {
            console.log('[Electron] 隐藏歌词窗口');
            lyricsWindow.hide();
        } else {
            console.log('[Electron] 显示歌词窗口');
            // 获取窗口位置和大小
            const bounds = lyricsWindow.getBounds();
            console.log('[Electron] 歌词窗口位置:', bounds);
            
            // 确保窗口在屏幕内
            const { width: screenWidth, height: screenHeight } = screen.getPrimaryDisplay().workAreaSize;
            if (bounds.x < 0 || bounds.x > screenWidth || bounds.y < 0 || bounds.y > screenHeight) {
                console.log('[Electron] 窗口位置在屏幕外，重置位置');
                lyricsWindow.setPosition(Math.round((screenWidth - 800) / 2), screenHeight - 200);
            }
            
            lyricsWindow.show();
            lyricsWindow.focus();
            
            console.log('[Electron] 歌词窗口已显示并聚焦');
            
            // 通知主窗口发送当前歌词
            if (mainWindow) {
                console.log('[Electron] 主窗口存在，发送 request-current-lyrics');
                mainWindow.webContents.send('request-current-lyrics');
            } else {
                console.log('[Electron] 主窗口不存在！');
            }
        }
    } else {
        console.log('[Electron] 歌词窗口不存在，无法切换');
    }
});

// 隐藏桌面歌词窗口
ipcMain.on('hide-lyrics-window', () => {
    if (lyricsWindow) {
        lyricsWindow.hide();
    }
});

// 设置歌词窗口点击穿透
ipcMain.on('set-lyrics-ignore-mouse', (event, ignore) => {
    if (lyricsWindow) {
        lyricsWindow.setIgnoreMouseEvents(ignore, { forward: true });
    }
});

// 更新歌词内容
ipcMain.on('update-lyrics', (event, data) => {
    if (lyricsWindow && lyricsWindow.isVisible()) {
        lyricsWindow.webContents.send('update-lyrics', data);
    }
});

// 监听来自主窗口的歌词更新
ipcMain.on('lyrics-data', (event, data) => {
    console.log('[Electron] ==== 收到歌词数据 ====');
    console.log('[Electron] 数据内容:', JSON.stringify(data, null, 2));
    console.log('[Electron] 是否有歌词:', !!data.lyrics);
    console.log('[Electron] 歌词长度:', data.lyrics ? data.lyrics.length : 0);
    console.log('[Electron] 当前时间:', data.currentTime);
    console.log('[Electron] lyricsWindow 存在:', !!lyricsWindow);
    
    if (lyricsWindow) {
        console.log('[Electron] 歌词窗口可见:', lyricsWindow.isVisible());
        if (!lyricsWindow.isVisible()) {
            console.log('[Electron] 歌词窗口未显示，自动显示');
            lyricsWindow.show();
        }
        console.log('[Electron] 发送 update-lyrics 到歌词窗口');
        lyricsWindow.webContents.send('update-lyrics', data);
        console.log('[Electron] update-lyrics 已发送');
    } else {
        console.log('[Electron] 歌词窗口不存在，无法发送');
    }
});

// 监听来自悬浮球窗口的歌词
ipcMain.on('float-window-lyrics', (event, data) => {
    console.log('[Electron] 收到悬浮球歌词数据:', data.lyrics ? '有歌词' : '无歌词');
    console.log('[Electron] 歌词长度:', data.lyrics ? data.lyrics.length : 0);
    
    // 转发给歌词窗口
    if (lyricsWindow) {
        console.log('[Electron] 转发歌词到歌词窗口');
        lyricsWindow.webContents.send('update-lyrics', data);
    } else {
        console.log('[Electron] 歌词窗口不存在，无法转发');
    }
});

// 监听来自悬浮球窗口的歌词时间同步
ipcMain.on('float-window-lyrics-time', (event, data) => {
    // 转发给歌词窗口
    if (lyricsWindow && lyricsWindow.isVisible()) {
        lyricsWindow.webContents.send('update-lyrics-time', data);
    }
});

// ==================== Redis 缓存 IPC 处理 ====================

const redis = require('redis');
let redisClient = null;

// 初始化 Redis 连接
async function initRedis() {
    try {
        redisClient = redis.createClient({
            host: 'localhost',
            port: 6379,
            retry_strategy: (options) => {
                if (options.error && options.error.code === 'ECONNREFUSED') {
                    console.error('[Redis] 连接被拒绝，Redis 服务器未启动');
                    return new Error('Redis 服务器未启动');
                }
                if (options.total_retry_time > 1000 * 60 * 60) {
                    return new Error('重试时间超过1小时');
                }
                if (options.attempt > 10) {
                    return undefined;
                }
                return Math.min(options.attempt * 100, 3000);
            }
        });

        redisClient.on('error', (err) => {
            console.error('[Redis] 错误:', err);
        });

        redisClient.on('connect', () => {
            console.log('[Redis] 连接成功');
        });

        await redisClient.connect();
    } catch (err) {
        console.error('[Redis] 初始化失败:', err);
        redisClient = null;
    }
}

// Redis GET 操作
ipcMain.handle('redis-get', async (event, key) => {
    try {
        if (!redisClient) {
            console.log('[Redis] 客户端未初始化');
            return null;
        }
        const value = await redisClient.get(key);
        console.log('[Redis] GET', key, value ? '命中' : '未命中');
        return value;
    } catch (err) {
        console.error('[Redis] GET 失败:', err);
        return null;
    }
});

// Redis SETEX 操作（带过期时间）
ipcMain.handle('redis-setex', async (event, key, seconds, value) => {
    try {
        if (!redisClient) {
            console.log('[Redis] 客户端未初始化');
            return false;
        }
        await redisClient.setEx(key, seconds, value);
        console.log('[Redis] SETEX', key, seconds + 's');
        return true;
    } catch (err) {
        console.error('[Redis] SETEX 失败:', err);
        return false;
    }
});

// Redis SET 操作
ipcMain.handle('redis-set', async (event, key, value) => {
    try {
        if (!redisClient) {
            console.log('[Redis] 客户端未初始化');
            return false;
        }
        await redisClient.set(key, value);
        console.log('[Redis] SET', key);
        return true;
    } catch (err) {
        console.error('[Redis] SET 失败:', err);
        return false;
    }
});

// Redis DEL 操作
ipcMain.handle('redis-del', async (event, key) => {
    try {
        if (!redisClient) {
            console.log('[Redis] 客户端未初始化');
            return false;
        }
        await redisClient.del(key);
        console.log('[Redis] DEL', key);
        return true;
    } catch (err) {
        console.error('[Redis] DEL 失败:', err);
        return false;
    }
});

// 获取歌曲详情缓存
ipcMain.handle('get-song-detail', async (event, songId) => {
    const detail = await getCachedSongDetail(songId);
    return detail;
});

// 音频识别 API 调用 - 调用网易云音乐API
ipcMain.handle('recognize-audio', async (event, audioPayload) => {
    try {
        console.log('[Electron] 收到音频识别请求');
        console.log('[Electron] 音频数据:', { 
            duration: audioPayload.duration,
            audioFPLength: audioPayload.audioFP?.length,
            callCount: audioPayload.callCount
        });
        
        // 获取 AFP 生成的指纹
        const audioFP = audioPayload.audioFP;
        
        if (!audioFP || typeof audioFP !== 'string') {
            console.error('[Electron] 无效的指纹数据');
            return getMockResult(audioPayload.callCount || 0);
        }
        
        console.log('[Electron] AFP指纹长度:', audioFP.length);
        console.log('[Electron] 指纹前100字符:', audioFP.substring(0, 100));
        
        // 调用网易云音乐API
        const requestBody = {
            duration: String(audioPayload.duration || 4),
            audioFP: audioFP,
            cookie: null
        };
        
        console.log('[Electron] 发送请求到网易云API...');
        
        const response = await fetch('http://localhost:8083/api/netease/audio/match', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(requestBody)
        });
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        console.log('[Electron] 网易云API返回:', JSON.stringify(data, null, 2));
        
        // 解析结果
        if (data.code === 200 && data.data) {
            const actualData = data.data.data || data.data;
            
            if (actualData.result && actualData.result.length > 0) {
                const matchResult = actualData.result[0];
                const song = matchResult.song;
                
                const result = {
                    confidence: 0.9, // 网易云返回的结果置信度较高
                    title: song.name,
                    artist: song.artists ? song.artists.map(a => a.name).join('/') : (song.ar ? song.ar.map(a => a.name).join('/') : '未知歌手'),
                    album: song.album ? song.album.name : (song.al ? song.al.name : ''),
                    cover: song.album ? song.album.picUrl : (song.al ? song.al.picUrl : ''),
                    id: song.id,
                    startTime: matchResult.startTime || 0,
                    message: '识别成功!'
                };
                
                // 缓存歌曲详情
                await cacheSongDetail(result.id, result);
                console.log('[Electron] 歌曲详情已缓存:', result.id, result.title);
                
                return result;
            }
        }
        
        // 未识别到歌曲，返回渐进式结果
        console.log('[Electron] 未识别到歌曲，返回渐进式结果');
        return getMockResult(audioPayload.callCount || 0);
        
    } catch (err) {
        console.error('[Electron] 音频识别失败:', err);
        // 出错时返回模拟数据用于测试
        return getMockResult(audioPayload.callCount || 0);
    }
});

// 获取模拟结果（用于测试）
// 【重要】模拟数据标记 isMock: true，用于区分真实识别结果
function getMockResult(callCount) {
    const mockResults = [
        { confidence: 0.5, title: '识别中...', message: '识别中...', isMock: true },
        {
            confidence: 0.75,
            title: '识别中...',
            message: '正在识别，请稍候...',
            isMock: true
        },
        {
            confidence: 0.85,
            title: '识别中...',
            message: '即将完成...',
            isMock: true
        }
    ];

    const resultIndex = Math.min(callCount, mockResults.length - 1);
    return mockResults[resultIndex];
}

/**
 * 缓存歌曲详情 - 方案B：语义化缓存
 * Key: music:detail:[songId]
 * Value: 歌曲完整信息
 */
async function cacheSongDetail(songId, songDetail) {
    try {
        if (!redisClient) {
            console.log('[Redis] 客户端未初始化，无法缓存歌曲详情');
            return;
        }
        
        const key = `music:detail:${songId}`;
        const value = JSON.stringify(songDetail);
        
        // 缓存7天（歌曲信息不会频繁变化）
        await redisClient.setEx(key, 7 * 24 * 60 * 60, value);
        console.log('[Redis] 歌曲详情已缓存:', key, songDetail.title);
    } catch (err) {
        console.error('[Redis] 缓存歌曲详情失败:', err);
    }
}

/**
 * 获取缓存的歌曲详情
 */
async function getCachedSongDetail(songId) {
    try {
        if (!redisClient) return null;
        
        const key = `music:detail:${songId}`;
        const result = await redisClient.get(key);
        
        if (result) {
            console.log('[Redis] 歌曲详情缓存命中:', key);
            return JSON.parse(result);
        }
        return null;
    } catch (err) {
        console.error('[Redis] 获取歌曲详情缓存失败:', err);
        return null;
    }
}

// 监听流式识别成功
ipcMain.on('streaming-match-success', (event, result) => {
    console.log('[Electron] 流式识别成功:', result);
    
    // 通知主窗口
    if (mainWindow) {
        mainWindow.webContents.send('streaming-match-success', result);
    }
    
    // 通知悬浮球
    if (floatWindow) {
        floatWindow.webContents.send('match-completed', result);
    }
});

// 应用启动时初始化 Redis
app.whenReady().then(() => {
    initRedis();
});

// ==================== AI 助手窗口管理 ====================
let aiFloatBallWindow = null;  // AI 悬浮球窗口
let aiChatWindow = null;       // AI 聊天窗口
let isAiThinking = false;      // AI 是否正在思考

/**
 * 设置悬浮球拖拽和磁吸效果
 */
function setupFloatBallDragAndMagnet(floatWindow) {
    let isDragging = false;
    let dragOffset = { x: 0, y: 0 };
    const magnetDistance = 30; // 磁吸距离（像素）
    
    // 监听鼠标按下（通过 IPC 从渲染进程发送）
    ipcMain.on('float-ball-drag-start', (event, { x, y }) => {
        if (!floatWindow || floatWindow.isDestroyed()) return;
        isDragging = true;
        const bounds = floatWindow.getBounds();
        dragOffset.x = x - bounds.x;
        dragOffset.y = y - bounds.y;
        console.log('[Electron] 开始拖拽，偏移:', dragOffset);
    });
    
    // 监听鼠标移动（通过 IPC 从渲染进程发送）
    ipcMain.on('float-ball-drag', (event, { x, y }) => {
        if (!isDragging || !floatWindow || floatWindow.isDestroyed()) return;
        
        // 移动窗口
        floatWindow.setPosition(x - dragOffset.x, y - dragOffset.y);
    });
    
    // 鼠标释放，执行磁吸
    ipcMain.on('float-ball-drag-end', () => {
        if (!isDragging || !floatWindow || floatWindow.isDestroyed()) return;
        isDragging = false;
        
        // 获取当前窗口位置和屏幕尺寸
        const bounds = floatWindow.getBounds();
        const display = screen.getDisplayNearestPoint({ x: bounds.x, y: bounds.y });
        const workArea = display.workArea;
        
        // 计算到各边缘的距离
        const distLeft = bounds.x - workArea.x;
        const distRight = workArea.x + workArea.width - (bounds.x + bounds.width);
        const distTop = bounds.y - workArea.y;
        const distBottom = workArea.y + workArea.height - (bounds.y + bounds.height);
        
        let targetX = bounds.x;
        let targetY = bounds.y;
        
        // 判断最近的边缘并磁吸
        const minDist = Math.min(distLeft, distRight, distTop, distBottom);
        
        if (minDist <= magnetDistance) {
            if (minDist === distLeft) {
                // 吸附到左边
                targetX = workArea.x + 10;
            } else if (minDist === distRight) {
                // 吸附到右边
                targetX = workArea.x + workArea.width - bounds.width - 10;
            } else if (minDist === distTop) {
                // 吸附到顶部
                targetY = workArea.y + 10;
            } else if (minDist === distBottom) {
                // 吸附到底部
                targetY = workArea.y + workArea.height - bounds.height - 10;
            }
            
            // 动画移动到目标位置
            animateFloatBall(floatWindow, targetX, targetY);
        }
        
        console.log('[Electron] 结束拖拽，磁吸到:', targetX, targetY);
    });
}

/**
 * 悬浮球磁吸动画
 */
function animateFloatBall(floatWindow, targetX, targetY) {
    if (!floatWindow || floatWindow.isDestroyed()) return;
    
    const startBounds = floatWindow.getBounds();
    const startX = startBounds.x;
    const startY = startBounds.y;
    const duration = 300; // 动画持续时间（毫秒）
    const startTime = Date.now();
    
    function animate() {
        if (!floatWindow || floatWindow.isDestroyed()) return;
        
        const elapsed = Date.now() - startTime;
        const progress = Math.min(elapsed / duration, 1);
        
        // 使用缓动函数
        const easeProgress = 1 - Math.pow(1 - progress, 3);
        
        const currentX = startX + (targetX - startX) * easeProgress;
        const currentY = startY + (targetY - startY) * easeProgress;
        
        floatWindow.setPosition(Math.round(currentX), Math.round(currentY));
        
        if (progress < 1) {
            setTimeout(animate, 16);
        }
    }
    
    animate();
}

/**
 * 设置聊天窗口调整大小功能
 */
function setupChatWindowResize(chatWindow) {
    const resizeBorderSize = 8; // 调整区域大小（像素）
    let isResizing = false;
    let resizeDirection = '';
    let startBounds = null;
    let startPoint = null;
    
    // 监听鼠标移动事件
    ipcMain.on('chat-window-mouse-move', (event, { x, y, windowWidth, windowHeight }) => {
        if (isResizing || !chatWindow || chatWindow.isDestroyed()) return;
        
        // 判断鼠标位置，设置光标样式
        let cursor = 'default';
        
        if (x < resizeBorderSize && y < resizeBorderSize) {
            cursor = 'nwse-resize'; // 左上角
        } else if (x > windowWidth - resizeBorderSize && y < resizeBorderSize) {
            cursor = 'nesw-resize'; // 右上角
        } else if (x > windowWidth - resizeBorderSize && y > windowHeight - resizeBorderSize) {
            cursor = 'nwse-resize'; // 右下角
        } else if (x < resizeBorderSize && y > windowHeight - resizeBorderSize) {
            cursor = 'nesw-resize'; // 左下角
        } else if (x < resizeBorderSize) {
            cursor = 'ew-resize'; // 左边
        } else if (x > windowWidth - resizeBorderSize) {
            cursor = 'ew-resize'; // 右边
        } else if (y < resizeBorderSize) {
            cursor = 'ns-resize'; // 顶部
        } else if (y > windowHeight - resizeBorderSize) {
            cursor = 'ns-resize'; // 底部
        }
        
        // 发送光标样式到渲染进程
        chatWindow.webContents.send('set-resize-cursor', cursor);
    });
    
    // 开始调整大小
    ipcMain.on('chat-window-resize-start', (event, { direction, x, y }) => {
        if (!chatWindow || chatWindow.isDestroyed()) return;
        
        isResizing = true;
        resizeDirection = direction;
        startBounds = chatWindow.getBounds();
        startPoint = { x, y };
        
        console.log('[Electron] 开始调整大小:', direction);
    });
    
    // 调整大小中
    ipcMain.on('chat-window-resize', (event, { x, y }) => {
        if (!isResizing || !chatWindow || chatWindow.isDestroyed()) return;
        
        const dx = x - startPoint.x;
        const dy = y - startPoint.y;
        
        let newX = startBounds.x;
        let newY = startBounds.y;
        let newWidth = startBounds.width;
        let newHeight = startBounds.height;
        
        // 根据调整方向计算新的大小和位置
        if (resizeDirection.includes('right')) {
            newWidth = Math.max(300, startBounds.width + dx);
        }
        if (resizeDirection.includes('left')) {
            newWidth = Math.max(300, startBounds.width - dx);
            newX = startBounds.x + (startBounds.width - newWidth);
        }
        if (resizeDirection.includes('bottom')) {
            newHeight = Math.max(400, startBounds.height + dy);
        }
        if (resizeDirection.includes('top')) {
            newHeight = Math.max(400, startBounds.height - dy);
            newY = startBounds.y + (startBounds.height - newHeight);
        }
        
        chatWindow.setBounds({ x: newX, y: newY, width: newWidth, height: newHeight });
    });
    
    // 结束调整大小
    ipcMain.on('chat-window-resize-end', () => {
        isResizing = false;
        resizeDirection = '';
        startBounds = null;
        startPoint = null;
        console.log('[Electron] 结束调整大小');
    });
}

/**
 * 创建 AI 助手悬浮球窗口
 */
function createAIFloatBallWindow() {
    console.log('[Electron] 开始创建 AI 悬浮球窗口...');
    
    if (aiFloatBallWindow) {
        console.log('[Electron] AI 悬浮球窗口已存在，显示窗口');
        aiFloatBallWindow.show();
        return;
    }

    try {
        const { width, height } = screen.getPrimaryDisplay().workAreaSize;
        console.log('[Electron] 屏幕尺寸:', width, 'x', height);

        aiFloatBallWindow = new BrowserWindow({
            width: 80,
            height: 80,
            x: 20,
            y: height - 200,
            type: 'toolbar',
            frame: false,
            transparent: true,
            alwaysOnTop: true,
            skipTaskbar: true,
            resizable: false,
            show: false,  // 先不显示，等加载完成后再显示
            webPreferences: {
                nodeIntegration: true,
                contextIsolation: false,
                devTools: true
            }
        });

        // 加载页面
        aiFloatBallWindow.loadFile('ai-float-ball.html');

        // 页面加载完成后显示窗口
        aiFloatBallWindow.once('ready-to-show', () => {
            console.log('[Electron] AI 悬浮球窗口准备显示');
            aiFloatBallWindow.show();
        });

        // 窗口关闭处理
        aiFloatBallWindow.on('closed', () => {
            console.log('[Electron] AI 悬浮球窗口已关闭');
            aiFloatBallWindow = null;
        });

        // 加载失败处理
        aiFloatBallWindow.webContents.on('did-fail-load', (event, errorCode, errorDescription) => {
            console.error('[Electron] AI 悬浮球窗口加载失败:', errorCode, errorDescription);
        });

        // 添加拖拽和磁吸效果
        setupFloatBallDragAndMagnet(aiFloatBallWindow);

        console.log('[Electron] AI 悬浮球窗口创建完成');
        
    } catch (error) {
        console.error('[Electron] 创建 AI 悬浮球窗口失败:', error);
    }
}

/**
 * 创建 AI 聊天窗口
 */
function createAIChatWindow() {
    console.log('[Electron] 开始创建 AI 聊天窗口...');
    
    if (aiChatWindow) {
        console.log('[Electron] AI 聊天窗口已存在，显示窗口');
        aiChatWindow.show();
        aiChatWindow.focus();
        return;
    }

    try {
        const { width, height } = screen.getPrimaryDisplay().workAreaSize;
        console.log('[Electron] 屏幕尺寸:', width, 'x', height);

        aiChatWindow = new BrowserWindow({
            width: 420,
            height: 600,
            x: 100,  // 临时改为固定位置便于调试
            y: 100,
            frame: false,
            transparent: true,
            alwaysOnTop: true,
            skipTaskbar: true,
            resizable: true,
            minimizable: false,
            maximizable: false,
            show: false,  // 先不显示，等加载完成后再显示
            webPreferences: {
                nodeIntegration: true,
                contextIsolation: false,
                devTools: true
            }
        });

        // 加载页面
        aiChatWindow.loadFile('ai-chat-window.html');

        // 页面加载完成后显示窗口
        aiChatWindow.once('ready-to-show', () => {
            console.log('[Electron] AI 聊天窗口准备显示');
            aiChatWindow.show();
            aiChatWindow.focus();
        });

        // 窗口关闭处理
        aiChatWindow.on('closed', () => {
            console.log('[Electron] AI 聊天窗口已关闭');
            aiChatWindow = null;
        });

        // 加载失败处理
        aiChatWindow.webContents.on('did-fail-load', (event, errorCode, errorDescription) => {
            console.error('[Electron] AI 聊天窗口加载失败:', errorCode, errorDescription);
        });

        // 添加自定义调整大小功能
        setupChatWindowResize(aiChatWindow);

        // 当窗口准备好后，请求当前播放状态
        aiChatWindow.webContents.on('did-finish-load', () => {
            console.log('[Electron] AI 聊天窗口加载完成，请求播放状态');
            // 向主窗口请求当前播放状态
            if (mainWindow) {
                mainWindow.webContents.send('request-player-status');
            }
        });

        console.log('[Electron] AI 聊天窗口创建完成');
        
        // 打开开发者工具用于调试（可以注释掉）
        // aiChatWindow.webContents.openDevTools();
        
    } catch (error) {
        console.error('[Electron] 创建 AI 聊天窗口失败:', error);
    }
}

// 监听打开 AI 聊天窗口
ipcMain.on('open-ai-chat', () => {
    console.log('[Electron] 打开 AI 聊天窗口');
    createAIChatWindow();
});

// 监听关闭 AI 聊天窗口
ipcMain.on('close-ai-chat', () => {
    console.log('[Electron] 关闭 AI 聊天窗口');
    if (aiChatWindow) {
        aiChatWindow.close();
        aiChatWindow = null;
    }
});

// 监听最小化 AI 聊天窗口
ipcMain.on('minimize-ai-chat', () => {
    console.log('[Electron] 最小化 AI 聊天窗口');
    if (aiChatWindow) {
        aiChatWindow.minimize();
    }
});

// 监听 AI 思考状态
ipcMain.on('ai-thinking', (event, isThinking) => {
    console.log('[Electron] AI 思考状态:', isThinking);
    isAiThinking = isThinking;
    if (aiFloatBallWindow && !aiFloatBallWindow.isDestroyed()) {
        aiFloatBallWindow.webContents.send('ai-thinking', isThinking);
    }
});

// 监听新消息
ipcMain.on('ai-new-message', (event, count) => {
    console.log('[Electron] AI 新消息:', count);
    if (aiFloatBallWindow && !aiFloatBallWindow.isDestroyed()) {
        aiFloatBallWindow.webContents.send('new-message', count);
    }
});

// 监听 AI 控制指令
ipcMain.on('ai-control-command', (event, command) => {
    console.log('[Electron] 收到 AI 控制指令:', command);

    // 转发到主窗口执行
    if (mainWindow) {
        mainWindow.webContents.send('ai-control-command', command);
    }

    // 执行相应的控制
    switch (command.action) {
        case 'PLAY':
            console.log('[Electron] AI 指令: 播放歌曲', command.songId);
            break;
        case 'PAUSE':
            console.log('[Electron] AI 指令: 暂停播放');
            break;
        case 'NEXT':
            console.log('[Electron] AI 指令: 下一首');
            break;
        case 'PREV':
            console.log('[Electron] AI 指令: 上一首');
            break;
        case 'SEARCH':
            console.log('[Electron] AI 指令: 搜索', command.keyword);
            break;
    }
});

// 监听 AI 播放器控制指令（从聊天窗口到主窗口）
ipcMain.on('ai-player-control', (event, control) => {
    console.log('[Electron] 收到 AI 播放器控制:', control);
    
    // 转发到主窗口
    if (mainWindow) {
        mainWindow.webContents.send('ai-player-control', control);
    }
});

// 监听播放状态更新（从主窗口到 AI 聊天窗口）
ipcMain.on('player-status-update', (event, status) => {
    console.log('[Electron] 收到播放状态更新:', status);
    
    // 转发到 AI 聊天窗口
    if (aiChatWindow) {
        console.log('[Electron] 转发到 AI 聊天窗口');
        aiChatWindow.webContents.send('player-status-update', status);
    } else {
        console.log('[Electron] AI 聊天窗口未打开，无法转发');
    }
});

// 监听播放状态请求（从 AI 聊天窗口到主窗口）
ipcMain.on('request-player-status', (event) => {
    console.log('[Electron] 收到播放状态请求');
    
    // 转发到主窗口
    if (mainWindow) {
        console.log('[Electron] 转发到主窗口');
        mainWindow.webContents.send('request-player-status');
    }
});

// 监听悬浮球右键菜单
ipcMain.on('float-ball-context-menu', () => {
    console.log('[Electron] 显示悬浮球右键菜单');
    // 可以在这里添加右键菜单逻辑
});

// 监听调整听歌识曲悬浮球窗口大小
ipcMain.on('resize-float-window', (event, width, height) => {
    if (floatWindow && !floatWindow.isDestroyed()) {
        const bounds = floatWindow.getBounds();
        floatWindow.setBounds({
            x: bounds.x,
            y: bounds.y,
            width: width,
            height: height
        });
        console.log('[Electron] 调整悬浮球窗口大小:', width, 'x', height);
    }
});

// AI 悬浮球已在上面创建
