/**
 * AI 助手前端逻辑
 * 处理聊天交互、打字机效果、流式输出、控制指令
 */

const { ipcRenderer } = require('electron');

// ==================== 状态管理 ====================
const state = {
    currentMode: 'normal',      // 当前模式：normal, think, online
    messages: [],               // 当前会话的消息列表
    isStreaming: false,         // 是否正在流式输出
    currentMessageDiv: null,    // 当前正在显示的消息元素
    currentReasoningDiv: null,  // 当前正在显示的思考内容元素
    abortController: null,      // 用于取消请求
    sessions: [],               // 所有会话列表
    currentSessionId: null,     // 当前会话ID
    inCommandMode: false,       // 是否在指令模式中（用于隐藏指令代码）
    // 播放器状态
    currentSong: null,          // 当前播放的歌曲
    isPlaying: false            // 是否正在播放
};

// ==================== 消息操作按钮 ====================
function addMessageActions(messageDiv, index) {
    const actionsContainer = document.createElement('div');
    actionsContainer.className = 'message-actions';
    
    // 获取消息内容
    const message = state.messages[index];
    if (!message) return;
    
    if (messageDiv.classList.contains('ai')) {
        // AI 消息按钮：复制、重新生成、点赞、点踩
        
        // 复制按钮
        const copyBtn = document.createElement('button');
        copyBtn.className = 'action-btn action-icon-btn';
        copyBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M16 1H4c-1.1 0-2 .9-2 2v14h2V3h12V1zm3 4H8c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h11c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2zm0 16H8V7h11v14z"/></svg>';
        copyBtn.title = '复制内容';
        copyBtn.onclick = () => copyMessage(message.content);
        actionsContainer.appendChild(copyBtn);
        
        // 重新生成按钮
        const regenBtn = document.createElement('button');
        regenBtn.className = 'action-btn action-icon-btn';
        regenBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M17.65 6.35C16.2 4.9 14.21 4 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.99 8c3.73 0 6.84-2.55 7.73-6h-2.08c-.82 2.33-3.04 4-5.65 4-3.31 0-6-2.69-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z"/></svg>';
        regenBtn.title = '重新生成';
        regenBtn.onclick = () => backtrackMessage(index);
        actionsContainer.appendChild(regenBtn);
        
        // 点赞按钮
        const likeBtn = document.createElement('button');
        likeBtn.className = 'action-btn action-icon-btn like-btn';
        likeBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z"/></svg>';
        likeBtn.title = '点赞';
        likeBtn.onclick = () => likeMessage(index, likeBtn);
        actionsContainer.appendChild(likeBtn);
        
        // 点踩按钮
        const dislikeBtn = document.createElement('button');
        dislikeBtn.className = 'action-btn action-icon-btn dislike-btn';
        dislikeBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M15 3H6c-.83 0-1.54.5-1.84 1.22l-3.02 7.05c-.09.23-.14.47-.14.73v2c0 1.1.9 2 2 2h6.31l-.95 4.57-.03.32c0 .41.17.79.44 1.06L9.83 23l6.59-6.59c.36-.36.58-.86.58-1.41V5c0-1.1-.9-2-2-2zm4 0v12h4V3h-4z"/></svg>';
        dislikeBtn.title = '点踩';
        dislikeBtn.onclick = () => dislikeMessage(index, dislikeBtn);
        actionsContainer.appendChild(dislikeBtn);
        
    } else if (messageDiv.classList.contains('user')) {
        // 用户消息按钮：复制、修改
        
        // 复制按钮
        const copyBtn = document.createElement('button');
        copyBtn.className = 'action-btn action-icon-btn';
        copyBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M16 1H4c-1.1 0-2 .9-2 2v14h2V3h12V1zm3 4H8c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h11c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2zm0 16H8V7h11v14z"/></svg>';
        copyBtn.title = '复制内容';
        copyBtn.onclick = () => copyMessage(message.content);
        actionsContainer.appendChild(copyBtn);
        
        // 修改按钮
        const editBtn = document.createElement('button');
        editBtn.className = 'action-btn action-icon-btn';
        editBtn.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16"><path fill="currentColor" d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>';
        editBtn.title = '修改消息';
        editBtn.onclick = () => editMessage(index);
        actionsContainer.appendChild(editBtn);
    }
    
    // 将操作按钮插入到 message-time 之前
    const contentWrapper = messageDiv.querySelector('.content-wrapper');
    const timeDiv = messageDiv.querySelector('.message-time');
    if (contentWrapper && timeDiv) {
        contentWrapper.insertBefore(actionsContainer, timeDiv);
    } else if (contentWrapper) {
        contentWrapper.appendChild(actionsContainer);
    } else {
        messageDiv.appendChild(actionsContainer);
    }
}

// 复制消息内容
async function copyMessage(content) {
    try {
        await navigator.clipboard.writeText(content);
        showToast('已复制到剪贴板');
    } catch (err) {
        console.error('复制失败:', err);
        showToast('复制失败');
    }
}

// 显示提示
function showToast(message) {
    const toast = document.createElement('div');
    toast.className = 'toast-message';
    toast.textContent = message;
    toast.style.cssText = `
        position: fixed;
        bottom: 100px;
        left: 50%;
        transform: translateX(-50%);
        background: rgba(0, 0, 0, 0.8);
        color: white;
        padding: 10px 20px;
        border-radius: 20px;
        font-size: 13px;
        z-index: 10000;
        animation: fadeInOut 2s ease;
    `;
    document.body.appendChild(toast);
    setTimeout(() => toast.remove(), 2000);
}

// 点赞消息
function likeMessage(index, btn) {
    const messageDiv = elements.messagesArea.querySelector(`[data-index="${index}"]`);
    if (!messageDiv) return;
    
    const likeBtn = btn;
    const dislikeBtn = messageDiv.querySelector('.dislike-btn');
    
    // 如果已经点赞，则取消点赞
    if (likeBtn.classList.contains('active')) {
        likeBtn.classList.remove('active');
        likeBtn.style.color = '';
        console.log('>>> [AI] 取消点赞:', index);
        return;
    }
    
    // 取消点踩（如果有）
    if (dislikeBtn && dislikeBtn.classList.contains('active')) {
        dislikeBtn.classList.remove('active');
        dislikeBtn.style.color = '';
    }
    
    // 设置点赞状态
    likeBtn.classList.add('active');
    likeBtn.style.color = '#ff2442';
    
    // 这里可以发送反馈到后端
    console.log('>>> [AI] 点赞消息:', index);
    showToast('感谢反馈！');
}

// 点踩消息
function dislikeMessage(index, btn) {
    const messageDiv = elements.messagesArea.querySelector(`[data-index="${index}"]`);
    if (!messageDiv) return;
    
    const dislikeBtn = btn;
    const likeBtn = messageDiv.querySelector('.like-btn');
    
    // 如果已经点踩，则取消点踩
    if (dislikeBtn.classList.contains('active')) {
        dislikeBtn.classList.remove('active');
        dislikeBtn.style.color = '';
        console.log('>>> [AI] 取消点踩:', index);
        return;
    }
    
    // 取消点赞（如果有）
    if (likeBtn && likeBtn.classList.contains('active')) {
        likeBtn.classList.remove('active');
        likeBtn.style.color = '';
    }
    
    // 设置点踩状态
    dislikeBtn.classList.add('active');
    dislikeBtn.style.color = '#ff2442';
    
    // 这里可以发送反馈到后端
    console.log('>>> [AI] 点踩消息:', index);
    showToast('我们会继续改进');
}

// 修改消息
function editMessage(index) {
    const message = state.messages[index];
    if (!message || message.role !== 'user') return;
    
    // 将消息内容放入输入框
    elements.messageInput.value = message.content;
    elements.messageInput.focus();
    autoResizeTextarea();
    
    // 删除该消息及其之后的所有消息
    state.messages.splice(index, state.messages.length - index);
    
    // 重新渲染
    renderMessages();
    saveCurrentSession();
    
    console.log('>>> [AI] 编辑消息:', index);
}

// 撤回消息
function recallMessage(index) {
    if (index < 0 || index >= state.messages.length) return;
    
    // 获取要撤回的消息
    const recalledMessage = state.messages[index];
    
    // 删除该消息及其之后的所有消息
    state.messages.splice(index, state.messages.length - index);
    
    // 重新渲染消息列表
    renderMessages();
    
    // 将撤回的消息放入输入框
    elements.messageInput.value = recalledMessage.content;
    elements.messageInput.focus();
    autoResizeTextarea();
    
    console.log('>>> [AI] 撤回消息:', index);
}

// 回溯并重新生成
function backtrackMessage(index) {
    if (index < 0 || index >= state.messages.length) return;
    
    // 找到当前 AI 消息对应的用户消息（上一条消息）
    let userMessageIndex = -1;
    for (let i = index - 1; i >= 0; i--) {
        if (state.messages[i].role === 'user') {
            userMessageIndex = i;
            break;
        }
    }
    
    if (userMessageIndex === -1) {
        console.log('>>> [AI] 未找到对应的用户消息');
        return;
    }
    
    const userMessage = state.messages[userMessageIndex];
    
    // 删除该消息及其之后的所有消息
    state.messages.splice(index, state.messages.length - index);
    
    // 保存会话
    saveCurrentSession();
    
    // 重新渲染消息列表
    renderMessages();
    
    // 重新发送该消息
    sendToAI(userMessage.content);
    
    console.log('>>> [AI] 回溯消息:', index, '重新生成回复');
}

// ==================== DOM 元素 ====================
const elements = {
    messagesArea: document.getElementById('messagesArea'),
    messageInput: document.getElementById('messageInput'),
    sendBtn: document.getElementById('sendBtn'),
    welcomeMessage: document.getElementById('welcomeMessage'),
    minimizeBtn: document.getElementById('minimizeBtn'),
    closeBtn: document.getElementById('closeBtn'),
    themeToggle: document.getElementById('themeToggle'),
    themeIcon: document.getElementById('themeIcon'),
    modeBtns: document.querySelectorAll('.mode-btn'),
    chips: document.querySelectorAll('.chip'),
    // 播放器控制元素
    nowPlayingBar: document.getElementById('nowPlayingBar'),
    nowPlayingCover: document.getElementById('nowPlayingCover'),
    nowPlayingTitle: document.getElementById('nowPlayingTitle'),
    nowPlayingArtist: document.getElementById('nowPlayingArtist'),
    playPauseBtn: document.getElementById('playPauseBtn'),
    playIcon: document.getElementById('playIcon'),
    pauseIcon: document.getElementById('pauseIcon'),
    prevBtn: document.getElementById('prevBtn'),
    nextBtn: document.getElementById('nextBtn')
};

// ==================== 初始化 ====================
function init() {
    console.log('>>> [AI Assistant] 初始化');
    
    // 先加载主题（在渲染消息之前）
    loadTheme();
    
    bindEvents();
    
    // 加载会话（替代旧的 loadHistory）
    loadSessions();
    
    // 设置对话历史导航条
    setupConversationNavScrollListener();
    renderConversationNav();
    
    // 聚焦输入框
    elements.messageInput.focus();
    
    // 设置窗口调整大小功能
    setupWindowResize();
}

// ==================== 窗口调整大小 ====================
function setupWindowResize() {
    const resizeBorderSize = 8;
    let isResizing = false;
    let resizeDirection = '';
    
    // 监听鼠标移动，检测是否在调整区域
    document.addEventListener('mousemove', (e) => {
        if (isResizing) {
            // 正在调整大小，发送位置到主进程
            ipcRenderer.send('chat-window-resize', { x: e.screenX, y: e.screenY });
            return;
        }
        
        const width = window.innerWidth;
        const height = window.innerHeight;
        const x = e.clientX;
        const y = e.clientY;
        
        // 发送鼠标位置到主进程，用于设置光标样式
        ipcRenderer.send('chat-window-mouse-move', { 
            x, y, windowWidth: width, windowHeight: height 
        });
    });
    
    // 监听鼠标按下，开始调整大小
    document.addEventListener('mousedown', (e) => {
        if (e.button !== 0) return;
        
        const width = window.innerWidth;
        const height = window.innerHeight;
        const x = e.clientX;
        const y = e.clientY;
        
        // 判断是否在调整区域
        let direction = '';
        
        if (x < resizeBorderSize && y < resizeBorderSize) {
            direction = 'top-left';
        } else if (x > width - resizeBorderSize && y < resizeBorderSize) {
            direction = 'top-right';
        } else if (x > width - resizeBorderSize && y > height - resizeBorderSize) {
            direction = 'bottom-right';
        } else if (x < resizeBorderSize && y > height - resizeBorderSize) {
            direction = 'bottom-left';
        } else if (x < resizeBorderSize) {
            direction = 'left';
        } else if (x > width - resizeBorderSize) {
            direction = 'right';
        } else if (y < resizeBorderSize) {
            direction = 'top';
        } else if (y > height - resizeBorderSize) {
            direction = 'bottom';
        }
        
        if (direction) {
            isResizing = true;
            resizeDirection = direction;
            ipcRenderer.send('chat-window-resize-start', { 
                direction, x: e.screenX, y: e.screenY 
            });
            e.preventDefault();
        }
    });
    
    // 监听鼠标释放，结束调整大小
    document.addEventListener('mouseup', () => {
        if (isResizing) {
            isResizing = false;
            resizeDirection = '';
            ipcRenderer.send('chat-window-resize-end');
        }
    });
    
    // 监听主进程发送的光标样式
    ipcRenderer.on('set-resize-cursor', (event, cursor) => {
        document.body.style.cursor = cursor;
    });
}

// ==================== 事件绑定 ====================
function bindEvents() {
    // 发送按钮
    elements.sendBtn.addEventListener('click', sendMessage);
    
    // 输入框回车发送
    elements.messageInput.addEventListener('keydown', (e) => {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            sendMessage();
        }
    });
    
    // 输入框自动调整高度
    elements.messageInput.addEventListener('input', autoResizeTextarea);
    
    // 模式切换
    elements.modeBtns.forEach(btn => {
        btn.addEventListener('click', () => switchMode(btn.dataset.mode));
    });
    
    // 快捷话题
    elements.chips.forEach(chip => {
        chip.addEventListener('click', () => {
            elements.messageInput.value = chip.dataset.text;
            sendMessage();
        });
    });
    
    // 窗口控制
    elements.minimizeBtn.addEventListener('click', () => {
        ipcRenderer.send('minimize-ai-chat');
    });
    
    elements.closeBtn.addEventListener('click', () => {
        ipcRenderer.send('close-ai-chat');
    });
    
    // 历史按钮
    const historyBtn = document.getElementById('historyBtn');
    if (historyBtn) {
        historyBtn.addEventListener('click', toggleHistorySidebar);
    }
    
    // 主题切换按钮
    if (elements.themeToggle) {
        elements.themeToggle.addEventListener('click', toggleTheme);
    }
    
    // 播放器控制按钮
    if (elements.playPauseBtn) {
        elements.playPauseBtn.addEventListener('click', togglePlayPause);
    }
    if (elements.prevBtn) {
        elements.prevBtn.addEventListener('click', playPrevious);
    }
    if (elements.nextBtn) {
        elements.nextBtn.addEventListener('click', playNext);
    }
    
    // 监听主窗口发送的播放状态更新
    ipcRenderer.on('player-status-update', (event, status) => {
        updatePlayerStatus(status);
    });
}

// ==================== 播放器控制 ====================
function updatePlayerStatus(status) {
    console.log('>>> [AI Assistant] 收到播放状态更新:', status);
    
    if (!status) {
        console.log('>>> [AI Assistant] 状态为空，跳过更新');
        return;
    }
    
    // 更新播放状态（无论是否有歌曲信息）
    if (typeof status.isPlaying !== 'undefined') {
        state.isPlaying = status.isPlaying;
        console.log('>>> [AI Assistant] 更新播放状态:', state.isPlaying);
        // 更新播放/暂停图标
        updatePlayPauseIcon(state.isPlaying);
    }
    
    // 更新当前歌曲信息
    if (status.song) {
        console.log('>>> [AI Assistant] 更新歌曲信息:', status.song.title || status.song.name);
        state.currentSong = status.song;
        
        // 显示播放器栏
        if (elements.nowPlayingBar) {
            elements.nowPlayingBar.style.display = 'flex';
            console.log('>>> [AI Assistant] 显示播放器栏');
        } else {
            console.log('>>> [AI Assistant] 播放器栏元素未找到');
        }
        
        // 更新歌曲信息
        if (elements.nowPlayingTitle) {
            // 支持 title 和 name 两种字段
            elements.nowPlayingTitle.textContent = status.song.title || status.song.name || '未知歌曲';
        }
        if (elements.nowPlayingArtist) {
            // 支持多种格式：artist 字符串、ar 数组、artists 数组
            let artistText = '未知歌手';
            if (status.song.artist) {
                // 字符串格式
                artistText = status.song.artist;
            } else if (status.song.ar && Array.isArray(status.song.ar)) {
                // ar 数组格式
                artistText = status.song.ar.map(a => a.name).join(' / ');
            } else if (status.song.artists && Array.isArray(status.song.artists)) {
                // artists 数组格式
                artistText = status.song.artists.map(a => a.name).join(' / ');
            }
            elements.nowPlayingArtist.textContent = artistText;
        }
        if (elements.nowPlayingCover) {
            // 参考 song-detail.js 的写法获取封面URL
            let coverUrl = '';
            if (status.song.al && status.song.al.picUrl) {
                coverUrl = status.song.al.picUrl;
            } else if (status.song.coverUrl) {
                coverUrl = status.song.coverUrl;
            } else if (status.song.picUrl) {
                coverUrl = status.song.picUrl;
            }
            
            // 如果没有封面，使用默认图片
            if (!coverUrl) {
                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square';
            }
            
            console.log('>>> [AI Assistant] 封面URL:', coverUrl);
            
            // 确保使用 https
            if (coverUrl.startsWith('http://')) {
                coverUrl = coverUrl.replace('http://', 'https://');
            }
            
            elements.nowPlayingCover.src = coverUrl;
            elements.nowPlayingCover.style.display = 'block';
        }
        
        // 如果有待更新的搜索消息，更新它
        if (state.lastSearchMessageDiv && status.isPlaying) {
            console.log('>>> [AI Assistant] 更新搜索消息');
            const contentDiv = state.lastSearchMessageDiv.querySelector('.message-content');
            if (contentDiv) {
                const artists = status.song.ar || status.song.artists || [];
                const artistText = artists.map(a => a.name).join(' / ') || '未知歌手';
                // 更新歌曲标题（支持 title 和 name 两种字段）
                const songTitle = status.song.title || status.song.name || '未知歌曲';
                const newText = '🎵 正在播放：' + songTitle + ' - ' + artistText;
                contentDiv.innerHTML = newText; // 使用 innerHTML 因为原内容可能是 HTML
                // 更新存储的原始内容
                if (messageContentMap && messageContentMap.has(contentDiv)) {
                    messageContentMap.set(contentDiv, newText);
                }
            }
            // 清除引用
            state.lastSearchMessageDiv = null;
            state.lastSearchKeyword = null;
        }
    } else {
        console.log('>>> [AI Assistant] 没有歌曲信息');
        // 如果没有歌曲信息，隐藏播放器栏或显示默认状态
        if (elements.nowPlayingBar && !state.currentSong) {
            elements.nowPlayingBar.style.display = 'none';
        }
    }
}

function updatePlayPauseIcon(isPlaying) {
    if (!elements.playIcon || !elements.pauseIcon) return;
    
    if (isPlaying) {
        elements.playIcon.style.display = 'none';
        elements.pauseIcon.style.display = 'block';
    } else {
        elements.playIcon.style.display = 'block';
        elements.pauseIcon.style.display = 'none';
    }
}

function togglePlayPause() {
    ipcRenderer.send('ai-player-control', { action: 'TOGGLE_PLAY' });
}

function playPrevious() {
    ipcRenderer.send('ai-player-control', { action: 'PREV' });
}

function playNext() {
    ipcRenderer.send('ai-player-control', { action: 'NEXT' });
}

// ==================== 主题切换 ====================
function toggleTheme() {
    const body = document.body;
    const isLight = body.classList.toggle('light-theme');
    
    // 更新图标
    updateThemeIcon(isLight);
    
    // 保存主题设置
    localStorage.setItem('ai-theme', isLight ? 'light' : 'dark');
    
    console.log('>>> [AI Assistant] 切换主题:', isLight ? '浅色' : '深色');
}

function loadTheme() {
    const savedTheme = localStorage.getItem('ai-theme');
    if (savedTheme === 'light') {
        document.body.classList.add('light-theme');
        updateThemeIcon(true);
    }
}

function updateThemeIcon(isLight) {
    if (!elements.themeIcon) return;
    
    if (isLight) {
        // 月亮图标（切换到深色）
        elements.themeIcon.innerHTML = '<path d="M9 2c-1.05 0-2.05.16-3 .46 1.69 1.2 2.86 3.06 2.86 5.21 0 3.61-2.93 6.54-6.54 6.54-.71 0-1.4-.12-2.05-.33.59 2.91 3.06 5.12 6.05 5.91 2.99.79 6.14-.13 8.29-2.28 2.15-2.15 3.07-5.3 2.28-8.29-.79-2.99-3-5.46-5.91-6.05-.65.21-1.34.33-2.05.33z"/>';
    } else {
        // 太阳图标（切换到浅色）
        elements.themeIcon.innerHTML = '<path d="M12 7c-2.76 0-5 2.24-5 5s2.24 5 5 5 5-2.24 5-5-2.24-5-5-5zM2 13h2c.55 0 1-.45 1-1s-.45-1-1-1H2c-.55 0-1 .45-1 1s.45 1 1 1zm18 0h2c.55 0 1-.45 1-1s-.45-1-1-1h-2c-.55 0-1 .45-1 1s.45 1 1 1zM11 2v2c0 .55.45 1 1 1s1-.45 1-1V2c0-.55-.45-1-1-1s-1 .45-1 1zm0 18v2c0 .55.45 1 1 1s1-.45 1-1v-2c0-.55-.45-1-1-1s-1 .45-1 1zM5.99 4.58a.996.996 0 00-1.41 0 .996.996 0 000 1.41l1.06 1.06c.39.39 1.03.39 1.41 0s.39-1.03 0-1.41L5.99 4.58zm12.37 12.37a.996.996 0 00-1.41 0 .996.996 0 000 1.41l1.06 1.06c.39.39 1.03.39 1.41 0 .39-.39.39-1.03 0-1.41l-1.06-1.06zm1.06-10.96a.996.996 0 000-1.41.996.996 0 00-1.41 0l-1.06 1.06c-.39.39-.39 1.03 0 1.41s1.03.39 1.41 0l1.06-1.06zM7.05 18.36a.996.996 0 000 1.41.996.996 0 001.41 0l1.06-1.06c.39-.39.39-1.03 0-1.41s-1.03-.39-1.41 0l-1.06 1.06z"/>';
    }
}

// ==================== 模式切换 ====================
function switchMode(mode) {
    state.currentMode = mode;
    
    elements.modeBtns.forEach(btn => {
        btn.classList.toggle('active', btn.dataset.mode === mode);
    });
    
    console.log('>>> [AI Assistant] 切换到模式:', mode);
}

// ==================== 发送消息 ====================
async function sendMessage() {
    const message = elements.messageInput.value.trim();
    if (!message || state.isStreaming) return;
    
    // 隐藏欢迎消息
    elements.welcomeMessage.style.display = 'none';
    
    // 先添加到历史（带时间戳）
    const userMessage = { 
        role: 'user', 
        content: message,
        time: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
    };
    state.messages.push(userMessage);
    const messageIndex = state.messages.length - 1;
    
    // 添加用户消息到界面
    addMessage('user', message, false, messageIndex);
    
    // 清空输入框
    elements.messageInput.value = '';
    elements.messageInput.style.height = 'auto';
    
    // 发送给 AI
    await sendToAI(message);
}

// ==================== 发送到 AI ====================
async function sendToAI(message) {
    state.isStreaming = true;
    state.inCommandMode = false;  // 重置指令模式状态
    updateSendButton();
    
    // 通知主进程 AI 开始思考
    ipcRenderer.send('ai-thinking', true);
    
    // 创建 AI 消息容器
    const { messageDiv, contentDiv } = addMessage('ai', '', true);
    state.currentMessageDiv = contentDiv;
    
    try {
        // 构建请求体
        const requestBody = {
            message: message,
            mode: state.currentMode,
            history: state.messages.slice(-10) // 保留最近10条历史
        };
        
        // 使用流式接口
        await streamChat(requestBody, messageDiv, contentDiv);
        
    } catch (error) {
        console.error('>>> [AI Assistant] 请求失败:', error);
        appendToMessage(contentDiv, '\n\n[连接失败，请检查网络或稍后重试]');
    } finally {
        state.isStreaming = false;
        updateSendButton();
        ipcRenderer.send('ai-thinking', false);
        state.currentMessageDiv = null;
    }
}

// ==================== 流式对话 ====================
async function streamChat(requestBody, messageDiv, contentDiv) {
    // 重置思考状态
    state.currentReasoningDiv = null;
    
    const response = await fetch('http://localhost:8083/api/ai/chat/stream', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json;charset=UTF-8',
            'Accept': 'text/event-stream;charset=UTF-8'
        },
        body: JSON.stringify(requestBody)
    });
    
    if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
    }
    
    const reader = response.body.getReader();
    const decoder = new TextDecoder('utf-8');
    let fullMessage = '';
    let actionCommand = null;
    
    try {
        while (true) {
            const { done, value } = await reader.read();
            
            if (done) break;
            
            const chunk = decoder.decode(value, { stream: true });
            const lines = chunk.split('\n');
            
            for (const line of lines) {
                if (line.trim() === '') continue;
                
                // 解析 SSE 事件
                if (line.startsWith('event:')) {
                    const eventType = line.substring(6).trim();
                    continue;
                }
                
                if (line.startsWith('data:')) {
                    const data = line.substring(5).trim();
                    
                    console.log('>>> [AI] 收到 SSE 数据:', data);
                    
                    if (data === '[DONE]') {
                        continue;
                    }
                    
                    try {
                        const eventData = JSON.parse(data);
                        console.log('>>> [AI] 解析后的数据:', eventData);
                        
                        if (eventData.type === 'reasoning') {
                            const content = eventData.content || '';
                            console.log('>>> [AI] 思考内容:', content);
                            if (!state.currentReasoningDiv) {
                                state.currentReasoningDiv = addReasoningBlock(messageDiv);
                            }
                            appendToMessage(state.currentReasoningDiv, content);
                        } else if (eventData.type === 'message') {
                            // 收到消息内容
                            let content = eventData.content || '';
                            console.log('>>> [AI] 消息内容:', content);
                            
                            // 检查是否包含指令开始标记，如果包含则隐藏后续内容直到指令结束
                            if (content.includes('[[')) {
                                state.inCommandMode = true;
                            }
                            
                            // 如果在指令模式中，不显示内容但继续累积
                            if (state.inCommandMode) {
                                fullMessage += content;
                                // 检查指令是否结束
                                if (content.includes(']]')) {
                                    state.inCommandMode = false;
                                }
                                continue; // 跳过显示
                            }
                            
                            // 检查内容是否与上一条完全相同（防止后端重复推送）
                            const lastContent = messageContentMap.get(contentDiv) || '';
                            const trimmedContent = content.trim();
                            if (lastContent === trimmedContent || lastContent.endsWith(trimmedContent + trimmedContent)) {
                                console.log('>>> [AI] 检测到重复内容，跳过:', trimmedContent);
                                continue;
                            }
                            
                            fullMessage += content;
                            appendToMessage(contentDiv, content);
                            
                            // 第一次收到正式回复时，停止思考计时器
                            if (state.currentReasoningDiv && content) {
                                stopReasoningTimer(messageDiv);
                                state.currentReasoningDiv = null;
                            }
                            
                        } else if (eventData.type === 'action') {
                            // 收到控制指令
                            actionCommand = eventData.data;
                            
                        } else if (eventData.type === 'done') {
                            // 流结束
                            console.log('>>> [AI Assistant] 流式输出完成');
                            
                        } else if (eventData.type === 'error') {
                            // 错误
                            appendToMessage(contentDiv, '\n\n[错误: ' + eventData.message + ']');
                        }
                    } catch (e) {
                        // 不是 JSON，直接显示
                        appendToMessage(contentDiv, data);
                    }
                }
            }
        }
    } finally {
        reader.releaseLock();
    }
    
    // 从完整消息中提取并执行控制指令
    // 支持两种格式：1. 新格式 [[指令:参数]]  2. 旧格式 JSON
    let cleanMessage = fullMessage;
    
    // 尝试匹配新格式 [[指令:参数]]
    const newFormatMatch = fullMessage.match(/\[\[(\w+):?([^\]]*)\]\]/);
    if (newFormatMatch) {
        const commandType = newFormatMatch[1];
        const commandParam = newFormatMatch[2];
        actionCommand = { action: commandType };
        
        switch (commandType) {
            case 'PLAY':
                actionCommand.songId = commandParam;
                break;
            case 'SEARCH':
                actionCommand.keyword = commandParam;
                break;
        }
        
        // 移除新格式指令
        cleanMessage = cleanMessage.replace(/\[\[\w+:?[^\]]*\]\]/g, '');
        console.log('>>> [AI] 检测到新格式控制指令:', actionCommand);
    }
    
    // 尝试匹配旧格式 JSON {"action":"PLAY",...}
    const jsonMatch = fullMessage.match(/\{["']action["']\s*:\s*["'](\w+)["'][^}]*\}/);
    if (jsonMatch && !actionCommand) {
        try {
            actionCommand = JSON.parse(jsonMatch[0]);
            console.log('>>> [AI] 检测到旧格式 JSON 控制指令:', actionCommand);
        } catch (e) {
            console.error('>>> [AI] 解析 JSON 指令失败:', e);
        }
    }
    
    // 移除所有格式的指令代码
    cleanMessage = removeControlCommand(cleanMessage);
    cleanMessage = removeControlCommandJSON(cleanMessage);
    
    // 更新最后一条消息的内容（移除指令后的干净内容）
    const lastMessage = state.messages[state.messages.length - 1];
    if (lastMessage && lastMessage.role === 'assistant') {
        lastMessage.content = cleanMessage;
    } else {
        state.messages.push({ 
            role: 'assistant', 
            content: cleanMessage,
            time: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
        });
    }
    
    // 更新界面上的消息内容（移除光标并重新渲染）
    const cursor = contentDiv.querySelector('.typing-cursor');
    if (cursor) cursor.remove();
    contentDiv.innerHTML = formatMessage(cleanMessage);
    
    // 保存当前会话
    saveCurrentSession();
    
    // 添加操作按钮到 AI 消息
    const index = state.messages.length - 1;
    addMessageActions(messageDiv, index);
    
    // 执行控制指令
    if (actionCommand) {
        executeControlCommand(actionCommand);
    }
    
    // 通知新消息
    ipcRenderer.send('ai-new-message', 1);
}

// ==================== 添加消息到界面 ====================
function addMessage(role, content, isStreaming = false, messageIndex = null) {
    const index = messageIndex !== null ? messageIndex : state.messages.length - 1;
    const messageDiv = document.createElement('div');
    messageDiv.className = `message ${role}`;
    messageDiv.dataset.index = index;
    
    const avatar = document.createElement('div');
    avatar.className = 'message-avatar';
    
    if (role === 'ai') {
        avatar.innerHTML = '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8zm-1-13h2v6h-2zm0 8h2v2h-2z"/></svg>';
    } else {
        avatar.innerHTML = '<svg viewBox="0 0 24 24"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>';
    }
    
    const contentWrapper = document.createElement('div');
    contentWrapper.className = 'content-wrapper';
    
    const contentDiv = document.createElement('div');
    contentDiv.className = 'message-content';
    contentDiv.innerHTML = formatMessage(content);
    
    // 存储原始内容
    messageContentMap.set(contentDiv, content);
    
    if (isStreaming) {
        // 添加打字机光标
        const cursor = document.createElement('span');
        cursor.className = 'typing-cursor';
        contentDiv.appendChild(cursor);
    }
    
    const timeDiv = document.createElement('div');
    timeDiv.className = 'message-time';
    timeDiv.textContent = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    
    contentWrapper.appendChild(contentDiv);
    contentWrapper.appendChild(timeDiv);
    
    messageDiv.appendChild(avatar);
    messageDiv.appendChild(contentWrapper);
    
    // 添加操作按钮（非流式时）
    if (!isStreaming) {
        addMessageActions(messageDiv, index);
    }
    
    elements.messagesArea.appendChild(messageDiv);
    scrollToBottom();
    
    // 返回消息容器和内容区域
    return { messageDiv, contentDiv };
}

// ==================== 重新渲染所有消息 ====================
function renderMessages() {
    // 清空消息区域，但保留 welcomeMessage
    const children = Array.from(elements.messagesArea.children);
    children.forEach(child => {
        if (child.id !== 'welcomeMessage') {
            child.remove();
        }
    });
    
    // 隐藏欢迎消息
    if (elements.welcomeMessage) {
        elements.welcomeMessage.style.display = 'none';
    }
    
    // 重新渲染所有消息
    state.messages.forEach((msg, index) => {
        const messageDiv = document.createElement('div');
        messageDiv.className = `message ${msg.role}`;
        messageDiv.dataset.index = index;
        
        const avatar = document.createElement('div');
        avatar.className = 'message-avatar';
        
        if (msg.role === 'ai') {
            avatar.innerHTML = '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8zm-1-13h2v6h-2zm0 8h2v2h-2z"/></svg>';
        } else {
            avatar.innerHTML = '<svg viewBox="0 0 24 24"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>';
        }
        
        const contentWrapper = document.createElement('div');
        contentWrapper.className = 'content-wrapper';
        
        const contentDiv = document.createElement('div');
        contentDiv.className = 'message-content';
        contentDiv.innerHTML = formatMessage(msg.content);
        
        const timeDiv = document.createElement('div');
        timeDiv.className = 'message-time';
        timeDiv.textContent = msg.time || new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
        
        contentWrapper.appendChild(contentDiv);
        contentWrapper.appendChild(timeDiv);
        
        messageDiv.appendChild(avatar);
        messageDiv.appendChild(contentWrapper);
        
        // 添加操作按钮
        addMessageActions(messageDiv, index);
        
        elements.messagesArea.appendChild(messageDiv);
    });
    
    scrollToBottom();
    
    // 更新对话历史导航条
    renderConversationNav();
}

// ==================== 添加思考内容区块 ====================
function addReasoningBlock(parentMessageDiv) {
    const startTime = Date.now();
    
    const reasoningContainer = document.createElement('div');
    reasoningContainer.className = 'reasoning-container';
    
    const reasoningHeader = document.createElement('div');
    reasoningHeader.className = 'reasoning-header';
    reasoningHeader.innerHTML = `
        <span class="reasoning-icon">💭</span>
        <span class="reasoning-text">已思考</span>
        <span class="reasoning-timer">0.0s</span>
        <span class="reasoning-arrow">▼</span>
    `;
    
    const reasoningContent = document.createElement('div');
    reasoningContent.className = 'reasoning-content';
    reasoningContent.style.display = 'none';
    
    reasoningContainer.appendChild(reasoningHeader);
    reasoningContainer.appendChild(reasoningContent);
    
    // 更新计时器
    const timerInterval = setInterval(() => {
        const elapsed = ((Date.now() - startTime) / 1000).toFixed(1);
        const timerSpan = reasoningHeader.querySelector('.reasoning-timer');
        if (timerSpan) {
            timerSpan.textContent = `（用时 ${elapsed} 秒）`;
        }
    }, 100);
    
    // 存储计时器引用以便后续清除
    reasoningContainer.dataset.timerInterval = timerInterval;
    
    // 点击展开/收起
    reasoningHeader.addEventListener('click', () => {
        const isHidden = reasoningContent.style.display === 'none';
        reasoningContent.style.display = isHidden ? 'block' : 'none';
        const arrow = reasoningHeader.querySelector('.reasoning-arrow');
        if (arrow) {
            arrow.textContent = isHidden ? '▲' : '▼';
        }
        const text = reasoningHeader.querySelector('.reasoning-text');
        if (text) {
            text.textContent = isHidden ? '思考过程' : '已思考';
        }
    });
    
    // 插入到消息内容之前
    const contentWrapper = parentMessageDiv.querySelector('.content-wrapper');
    if (contentWrapper) {
        contentWrapper.insertBefore(reasoningContainer, contentWrapper.firstChild);
    }
    
    return reasoningContent;
}

// ==================== 停止思考计时器 ====================
function stopReasoningTimer(messageDiv) {
    const reasoningContainer = messageDiv.querySelector('.reasoning-container');
    if (reasoningContainer && reasoningContainer.dataset.timerInterval) {
        clearInterval(parseInt(reasoningContainer.dataset.timerInterval));
        delete reasoningContainer.dataset.timerInterval;
        
        // 更新最终状态
        const reasoningHeader = reasoningContainer.querySelector('.reasoning-header');
        const text = reasoningHeader.querySelector('.reasoning-text');
        if (text) {
            text.textContent = '思考过程';
        }
    }
}

// 存储原始文本内容，避免重复转义
const messageContentMap = new WeakMap();

// ==================== 追加内容到消息 ====================
function appendToMessage(messageDiv, content) {
    // 如果是思考内容区块（有 reasoning-content 类），直接追加文本
    if (messageDiv.classList.contains('reasoning-content')) {
        // 直接追加文本节点，避免重新渲染
        const textNode = document.createTextNode(content);
        messageDiv.appendChild(textNode);
        scrollToBottom();
        return;
    }
    
    // 移除打字机光标
    const cursor = messageDiv.querySelector('.typing-cursor');
    if (cursor) {
        cursor.remove();
    }
    
    // 获取或初始化原始内容
    let originalContent = messageContentMap.get(messageDiv) || '';
    originalContent += content;
    messageContentMap.set(messageDiv, originalContent);
    
    // 重新渲染整个内容（使用 formatMessage 处理格式）
    messageDiv.innerHTML = formatMessage(originalContent) + '<span class="typing-cursor"></span>';
    
    scrollToBottom();
}

// ==================== 格式化消息内容 ====================
function removeControlCommandJSON(content) {
    // 移除嵌入的 JSON 控制指令（旧格式）
    return content.replace(/\{"action":"[^"]*"(,"[^"]*")*\}/g, '').trim();
}

function removeControlCommand(content) {
    // 移除新的指令格式 [[指令:参数]]
    return content.replace(/\[\[\w+:?[^\]]*\]\]/g, '').trim();
}

function formatMessage(content) {
    // 移除所有格式的控制指令
    content = removeControlCommand(content);
    content = removeControlCommandJSON(content);
    
    // 转义 HTML
    content = content
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;');
    
    // 转换换行符
    content = content.replace(/\n/g, '<br>');
    
    // 转换代码块
    content = content.replace(/```([\s\S]*?)```/g, '<pre><code>$1</code></pre>');
    
    // 转换行内代码
    content = content.replace(/`([^`]+)`/g, '<code>$1</code>');
    
    // 转换粗体
    content = content.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
    
    // 转换斜体
    content = content.replace(/\*([^*]+)\*/g, '<em>$1</em>');
    
    // 转换链接
    content = content.replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" target="_blank">$1</a>');
    
    return content;
}

// ==================== 执行控制指令 ====================
function executeControlCommand(command) {
    console.log('>>> [AI Assistant] 执行控制指令:', command);

    // 发送给主进程
    ipcRenderer.send('ai-control-command', command);

    // 显示执行提示
    const actionText = {
        'PLAY': '正在播放歌曲...',
        'PAUSE': '已暂停播放',
        'NEXT': '切换到下一首',
        'PREV': '切换到上一首',
        'SEARCH': '🔔 正在搜索: ' + command.keyword
    };

    if (actionText[command.action]) {
        const messageResult = addMessage('ai', actionText[command.action]);
        // 保存搜索消息的引用，以便后续更新
        if (command.action === 'SEARCH') {
            state.lastSearchMessageDiv = messageResult.messageDiv;
            state.lastSearchKeyword = command.keyword;
        }
    }

    // 如果是搜索指令，等待搜索结果后更新播放器状态
    if (command.action === 'SEARCH' && command.keyword) {
        // 显示播放器栏（如果有歌曲在播放）
        if (elements.nowPlayingBar) {
            elements.nowPlayingBar.style.display = 'flex';
        }
    }
}

// ==================== 自动调整输入框高度 ====================
function autoResizeTextarea() {
    const textarea = elements.messageInput;
    textarea.style.height = 'auto';
    textarea.style.height = Math.min(textarea.scrollHeight, 120) + 'px';
}

// ==================== 滚动到底部 ====================
function scrollToBottom() {
    elements.messagesArea.scrollTop = elements.messagesArea.scrollHeight;
}

// ==================== 更新发送按钮状态 ====================
function updateSendButton() {
    elements.sendBtn.disabled = state.isStreaming;
    if (state.isStreaming) {
        elements.sendBtn.innerHTML = '<div class="loading-dots"><span></span><span></span><span></span></div>';
    } else {
        elements.sendBtn.innerHTML = '<svg viewBox="0 0 24 24"><path d="M2.01 21L23 12 2.01 3 2 10l15 2-15 2z"/></svg>';
    }
}

// ==================== 历史记录管理 ====================
function saveHistory() {
    try {
        // 为最后一条消息添加时间戳
        if (state.messages.length > 0) {
            const lastMsg = state.messages[state.messages.length - 1];
            if (!lastMsg.time) {
                lastMsg.time = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
            }
        }
        localStorage.setItem('ai_chat_history', JSON.stringify(state.messages));
    } catch (e) {
        console.error('>>> [AI Assistant] 保存历史失败:', e);
    }
}

function loadHistory() {
    try {
        const history = localStorage.getItem('ai_chat_history');
        if (history) {
            state.messages = JSON.parse(history);
            
            // 如果历史不为空，隐藏欢迎消息并显示历史
            if (state.messages.length > 0) {
                elements.welcomeMessage.style.display = 'none';
                renderMessages();
            }
        }
    } catch (e) {
        console.error('>>> [AI Assistant] 加载历史失败:', e);
    }
}

function clearHistory() {
    state.messages = [];
    localStorage.removeItem('ai_chat_history');
    elements.messagesArea.innerHTML = '';
    elements.messagesArea.appendChild(elements.welcomeMessage);
    elements.welcomeMessage.style.display = 'block';
    
    // 清除右侧对话历史导航条
    const nav = document.getElementById('conversationNav');
    if (nav) {
        nav.innerHTML = '';
    }
}

// ==================== 会话管理 ====================
function generateSessionId() {
    return 'session_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
}

function createSession(title = null) {
    // 先保存当前会话
    if (state.currentSessionId && state.messages.length > 0) {
        saveCurrentSession();
    }
    
    const sessionId = generateSessionId();
    const session = {
        id: sessionId,
        title: title || '新对话',
        messages: [],
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
    };
    
    state.sessions.unshift(session);
    state.currentSessionId = sessionId;
    state.messages = [];
    
    // 清空当前显示，但保留 welcomeMessage
    const children = Array.from(elements.messagesArea.children);
    children.forEach(child => {
        if (child.id !== 'welcomeMessage') {
            child.remove();
        }
    });
    
    // 显示欢迎消息
    if (elements.welcomeMessage) {
        elements.welcomeMessage.style.display = 'block';
    }
    
    // 更新会话列表显示
    renderSessionList();
    
    // 保存到本地存储
    saveSessions();
    
    console.log('>>> [AI] 创建新会话:', sessionId);
    return sessionId;
}

function switchSession(sessionId) {
    // 保存当前会话
    if (state.currentSessionId) {
        saveCurrentSession();
    }
    
    // 切换到新会话
    const session = state.sessions.find(s => s.id === sessionId);
    if (!session) return;
    
    state.currentSessionId = sessionId;
    state.messages = [...session.messages];
    
    // 重新渲染消息，但保留 welcomeMessage
    const children = Array.from(elements.messagesArea.children);
    children.forEach(child => {
        if (child.id !== 'welcomeMessage') {
            child.remove();
        }
    });
    
    if (state.messages.length > 0) {
        if (elements.welcomeMessage) {
            elements.welcomeMessage.style.display = 'none';
        }
        renderMessages();
    } else {
        if (elements.welcomeMessage) {
            elements.welcomeMessage.style.display = 'block';
        }
    }
    
    // 更新会话列表显示
    renderSessionList();
    
    console.log('>>> [AI] 切换会话:', sessionId);
}

function deleteSession(sessionId) {
    const index = state.sessions.findIndex(s => s.id === sessionId);
    if (index === -1) return;
    
    state.sessions.splice(index, 1);
    
    // 如果删除的是当前会话
    if (state.currentSessionId === sessionId) {
        if (state.sessions.length > 0) {
            // 切换到最新的会话
            switchSession(state.sessions[0].id);
        } else {
            // 创建新会话
            createSession();
        }
    } else {
        // 只更新列表
        renderSessionList();
        saveSessions();
    }
    
    console.log('>>> [AI] 删除会话:', sessionId);
}

function saveCurrentSession() {
    if (!state.currentSessionId) return;
    
    const session = state.sessions.find(s => s.id === state.currentSessionId);
    if (session) {
        session.messages = [...state.messages];
        session.updatedAt = new Date().toISOString();
        
        // 自动更新标题（取第一条用户消息）
        const firstUserMessage = state.messages.find(m => m.role === 'user');
        if (firstUserMessage && session.title === '新对话') {
            session.title = firstUserMessage.content.substring(0, 20) + 
                (firstUserMessage.content.length > 20 ? '...' : '');
        }
        
        // 移到最前面
        const index = state.sessions.indexOf(session);
        if (index > 0) {
            state.sessions.splice(index, 1);
            state.sessions.unshift(session);
        }
        
        saveSessions();
    }
}

function saveSessions() {
    try {
        localStorage.setItem('ai_chat_sessions', JSON.stringify(state.sessions));
    } catch (e) {
        console.error('>>> [AI] 保存会话失败:', e);
    }
}

function loadSessions() {
    try {
        const sessions = localStorage.getItem('ai_chat_sessions');
        if (sessions) {
            state.sessions = JSON.parse(sessions);
            
            // 如果有会话，加载最新的一个
            if (state.sessions.length > 0) {
                const latestSession = state.sessions[0];
                state.currentSessionId = latestSession.id;
                state.messages = [...latestSession.messages];
                
                // 渲染消息
                if (state.messages.length > 0) {
                    elements.welcomeMessage.style.display = 'none';
                    renderMessages();
                }
            } else {
                createSession();
            }
        } else {
            // 没有会话，创建一个新会话
            createSession();
        }
        
        renderSessionList();
    } catch (e) {
        console.error('>>> [AI] 加载会话失败:', e);
        createSession();
    }
}

function renderSessionList() {
    const sessionList = document.getElementById('sessionList');
    if (!sessionList) return;
    
    sessionList.innerHTML = '';
    
    state.sessions.forEach(session => {
        const item = document.createElement('div');
        item.className = 'session-item' + (session.id === state.currentSessionId ? ' active' : '');
        
        const date = new Date(session.updatedAt);
        const timeStr = date.toLocaleDateString() + ' ' + date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
        
        item.innerHTML = `
            <div class="session-title">${escapeHtml(session.title)}</div>
            <div class="session-meta">${timeStr} · ${session.messages.length / 2} 轮对话</div>
            <button class="session-delete-btn" title="删除会话">×</button>
        `;
        
        // 点击切换会话
        item.onclick = (e) => {
            if (e.target.classList.contains('session-delete-btn')) {
                e.stopPropagation();
                if (confirm('确定要删除这个会话吗？')) {
                    deleteSession(session.id);
                }
            } else {
                switchSession(session.id);
            }
        };
        
        sessionList.appendChild(item);
    });
}

function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// ==================== 对话历史侧边栏 ====================
function toggleHistorySidebar() {
    const sidebar = document.getElementById('historySidebar');
    if (sidebar) {
        sidebar.classList.toggle('open');
        if (sidebar.classList.contains('open')) {
            renderHistoryList();
        }
    }
}

function renderHistoryList() {
    const historyList = document.getElementById('historyList');
    if (!historyList) return;
    
    historyList.innerHTML = '';
    
    // 按日期分组
    const groupedByDate = {};
    state.messages.forEach((msg, index) => {
        const date = msg.time ? msg.time.split(' ')[0] : '今天';
        if (!groupedByDate[date]) {
            groupedByDate[date] = [];
        }
        groupedByDate[date].push({ ...msg, index });
    });
    
    // 渲染分组
    Object.keys(groupedByDate).forEach(date => {
        const dateHeader = document.createElement('div');
        dateHeader.className = 'history-date-header';
        dateHeader.textContent = date;
        historyList.appendChild(dateHeader);
        
        groupedByDate[date].forEach(msg => {
            if (msg.role === 'user') {
                const item = document.createElement('div');
                item.className = 'history-item';
                item.innerHTML = `
                    <div class="history-item-content">${msg.content.substring(0, 50)}${msg.content.length > 50 ? '...' : ''}</div>
                    <div class="history-item-time">${msg.time || ''}</div>
                `;
                item.onclick = () => jumpToMessage(msg.index);
                historyList.appendChild(item);
            }
        });
    });
}

function jumpToMessage(index) {
    const messageDiv = elements.messagesArea.querySelector(`[data-index="${index}"]`);
    if (messageDiv) {
        messageDiv.scrollIntoView({ behavior: 'smooth', block: 'center' });
        messageDiv.classList.add('highlight');
        setTimeout(() => messageDiv.classList.remove('highlight'), 2000);
    }
    // 关闭侧边栏
    const sidebar = document.getElementById('historySidebar');
    if (sidebar) {
        sidebar.classList.remove('open');
    }
    // 更新导航条高亮
    updateConversationNavHighlight();
}

// ==================== 右侧对话历史导航条 ====================
function renderConversationNav() {
    const nav = document.getElementById('conversationNav');
    if (!nav) return;
    
    nav.innerHTML = '';
    
    // 只显示用户消息作为导航点
    state.messages.forEach((msg, index) => {
        if (msg.role === 'user') {
            const item = document.createElement('div');
            item.className = 'conversation-nav-item';
            item.dataset.index = index;
            // 显示消息预览（前10个字符）
            const preview = msg.content.substring(0, 10) + (msg.content.length > 10 ? '...' : '');
            item.dataset.preview = preview;
            
            item.onclick = () => jumpToMessage(index);
            
            nav.appendChild(item);
        }
    });
    
    updateConversationNavHighlight();
}

function updateConversationNavHighlight() {
    const nav = document.getElementById('conversationNav');
    if (!nav) return;
    
    // 获取当前可见的消息
    const messageDivs = elements.messagesArea.querySelectorAll('.message');
    let currentIndex = -1;
    
    // 找到最接近视口中心的消息
    const viewportCenter = elements.messagesArea.scrollTop + elements.messagesArea.clientHeight / 2;
    let minDistance = Infinity;
    
    messageDivs.forEach(div => {
        const rect = div.getBoundingClientRect();
        const messageCenter = rect.top + rect.height / 2;
        const containerRect = elements.messagesArea.getBoundingClientRect();
        const relativeCenter = messageCenter - containerRect.top + elements.messagesArea.scrollTop;
        const distance = Math.abs(relativeCenter - viewportCenter);
        
        if (distance < minDistance) {
            minDistance = distance;
            currentIndex = parseInt(div.dataset.index);
        }
    });
    
    // 更新导航条高亮
    const navItems = nav.querySelectorAll('.conversation-nav-item');
    navItems.forEach(item => {
        const itemIndex = parseInt(item.dataset.index);
        item.classList.toggle('active', itemIndex === currentIndex);
    });
}

// 监听滚动事件更新高亮
function setupConversationNavScrollListener() {
    if (elements.messagesArea) {
        elements.messagesArea.addEventListener('scroll', debounce(updateConversationNavHighlight, 100));
    }
}

// 防抖函数
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

// ==================== 监听主进程消息 ====================
// 监听控制指令执行结果
ipcRenderer.on('ai-control-result', (event, result) => {
    console.log('>>> [AI Assistant] 控制指令执行结果:', result);
    
    if (result.success) {
        addMessage('ai', '✅ 操作成功: ' + result.message);
    } else {
        addMessage('ai', '❌ 操作失败: ' + result.message);
    }
});

// 监听来自主窗口的歌曲信息
ipcRenderer.on('current-song-info', (event, songInfo) => {
    console.log('>>> [AI Assistant] 收到当前歌曲信息:', songInfo);
    // 可以在这里更新 UI 显示当前播放的歌曲
});

// ==================== 启动 ====================
document.addEventListener('DOMContentLoaded', init);

// 暴露全局方法供调试
window.aiAssistant = {
    clearHistory,
    switchMode,
    getState: () => state
};

console.log('>>> [AI Assistant] 脚本已加载');
