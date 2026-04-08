// 确保代码在全局作用域执行
const contextPath = window.contextPath || '';

// ============================================
// 昼夜模式切换功能 - 全局主题管理
// ============================================

/**
 * 获取当前用户ID
 * @returns {string|null} 用户ID
 */
function getCurrentUserId() {
    const userInfoStr = localStorage.getItem('netease_user_info');
    if (userInfoStr) {
        try {
            const userInfo = JSON.parse(userInfoStr);
            return userInfo.userId || userInfo.id || userInfo.uid;
        } catch (e) {
            console.error('>>> [主题] 解析用户信息失败:', e);
        }
    }
    return null;
}

/**
 * 初始化主题模式
 * 页面加载时调用，恢复用户上次选择的主题，并从Redis获取最新主题
 */
async function initTheme() {
    // 1. 先恢复本地主题（快速显示）
    const savedBackground = localStorage.getItem('user_background');
    if (savedBackground) {
        applyBackgroundImage(savedBackground);
        console.log('>>> [主题] 恢复本地背景图片:', savedBackground);
    }

    const savedDressingTheme = localStorage.getItem('user_dressing_theme');
    if (savedDressingTheme && themeColors[savedDressingTheme]) {
        applyThemeToPage(savedDressingTheme, savedBackground);
        console.log('>>> [主题] 恢复本地主题:', savedDressingTheme, savedBackground ? '背景:' + savedBackground : '');
    } else {
        const savedTheme = localStorage.getItem('theme_mode');
        const isDarkMode = savedTheme === 'dark';
        if (isDarkMode) {
            document.body.classList.add('dark-mode');
            applyThemeToPage('dark', savedBackground);
            updateThemeButton(true);
        } else {
            document.body.classList.remove('dark-mode');
            applyThemeToPage('default', savedBackground);
            updateThemeButton(false);
        }
    }

    // 2. 异步从 Redis 获取最新主题
    const uid = getCurrentUserId();
    if (uid) {
        console.log('>>> [主题] 异步从 Redis 获取最新主题，uid:', uid);
        try {
            await applyTheme(uid);
        } catch (err) {
            console.error('>>> [主题] 从 Redis 获取主题失败:', err);
        }
    } else {
        console.log('>>> [主题] 用户未登录，跳过从 Redis 获取主题');
    }
}

/**
 * 切换昼夜模式
 */
function toggleTheme() {
    const isDarkMode = document.body.classList.toggle('dark-mode');
    
    // 保存用户选择
    localStorage.setItem('theme_mode', isDarkMode ? 'dark' : 'light');
    
    // 更新按钮显示
    updateThemeButton(isDarkMode);
    
    console.log('>>> [主题] 切换到', isDarkMode ? '夜间模式' : '日间模式');
}

/**
 * 更新主题切换按钮的显示
 */
function updateThemeButton(isDarkMode) {
    // 更新快捷栏按钮
    const btn = document.getElementById('themeToggleBtn');
    const icon = document.getElementById('themeIcon');
    const text = document.getElementById('themeText');
    
    if (btn && icon && text) {
        if (isDarkMode) {
            icon.textContent = '☀️';
            text.textContent = '日间模式';
            btn.classList.add('light-mode');
        } else {
            icon.textContent = '🌙';
            text.textContent = '夜间模式';
            btn.classList.remove('light-mode');
        }
    }
    
    // 更新顶部栏按钮
    const btnTop = document.getElementById('themeToggleBtnTop');
    const iconTop = document.getElementById('themeIconTop');
    if (btnTop && iconTop) {
        if (isDarkMode) {
            iconTop.textContent = '☀️';
            btnTop.classList.add('light-mode');
        } else {
            iconTop.textContent = '🌙';
            btnTop.classList.remove('light-mode');
        }
    }
}

// 将函数暴露到全局
window.toggleTheme = toggleTheme;
window.initTheme = initTheme;

// ============================================
// 积分中心功能 - 独立模块，在第二台电脑上实现
// 放在文件最前面确保全局可用
// ============================================

/**
 * 打开积分中心
 * 跳转到第二台电脑的积分系统 (192.168.2.185:8084)
 * 与现有功能完全独立，用于区分其他功能链接
 */
function openPointsCenter() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');
    
    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);
        
        // 3. 提取 UID (注意：网易云返回的可能是 userId 或 id)
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PC-B 的积分中心地址
            window.location.href = 'http://192.168.2.185:8084/integral/index.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

// 将函数暴露到全局，供 HTML 调用
window.openPointsCenter = openPointsCenter;

/**
 * 打开积分商城
 * 跳转到第二台电脑的积分商城系统 (192.168.2.185:8084)
 * 与现有功能完全独立，用于区分其他功能链接
 */
function openPointsShop() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');
    
    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);
        
        // 3. 提取 UID (注意：网易云返回的可能是 userId 或 id)
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PC-B 的积分商城地址
            window.location.href = 'http://192.168.2.185:8084/integral/mall.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

// 将函数暴露到全局，供 HTML 调用
window.openPointsShop = openPointsShop;

// ============================================
// 个性化装扮功能 - 跳转到 PC-B 的装扮页面
// ============================================

/**
 * 打开个性化装扮页面
 * 跳转到第二台电脑的装扮系统 (192.168.2.185:8084)
 * 与现有功能完全独立，用于区分其他功能链接
 */
function openDecoration() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');

    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);

        // 3. 提取 UID (注意：网易云返回的可能是 userId 或 id)
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PC-B 的个性化装扮地址
            window.location.href = 'http://192.168.2.185:8084/integral/decoration.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

// 将函数暴露到全局，供 HTML 调用
window.openDecoration = openDecoration;

// ============================================
// 音效设置功能 - 跳转到 PC-B 的音效设置页面
// ============================================

/**
 * 打开音效设置页面
 * 跳转到第二台电脑的音效设置系统 (192.168.2.185:8084)
 */
function openAudioEffect() {
    const userInfoStr = localStorage.getItem('netease_user_info');

    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        const userInfo = JSON.parse(userInfoStr);
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            window.location.href = 'http://192.168.2.185:8084/integral/audio.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

window.openAudioEffect = openAudioEffect;

// ============================================
// AI 音乐工厂功能 - 跳转到 PC-B 的 AI 音乐工厂页面
// ============================================
function openAIMusicFactory() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');

    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);

        // 3. 提取 UID (注意：网易云返回的可能是 userId 或 id)
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PC-B 的 AI 音乐工厂地址
            window.location.href = 'http://192.168.2.185:8084/integral/ai-music-factory.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

window.openAIMusicFactory = openAIMusicFactory;

// ============================================
// PCB 模型商城功能 - 跳转到 PCB 的模型商城页面
// ============================================
function openPCBModelMall() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');

    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);

        // 3. 提取 UID
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PCB 的模型商城地址
            window.location.href = 'http://192.168.2.185:8084/integral/model-mall.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

window.openPCBModelMall = openPCBModelMall;

// ============================================
// AI 聊天功能 - 跳转到 PC-B 的 AI 聊天页面
// ============================================
function openAIChat() {
    // 1. 获取完整的用户信息字符串
    const userInfoStr = localStorage.getItem('netease_user_info');

    if (!userInfoStr) {
        alert("请先登录网易云账号！");
        window.location.href = 'login.jsp';
        return;
    }

    try {
        // 2. 解析 JSON 对象
        const userInfo = JSON.parse(userInfoStr);

        // 3. 提取 UID (注意：网易云返回的可能是 userId 或 id)
        const uid = userInfo.userId || userInfo.id || userInfo.uid;

        if (uid) {
            // 4. 跳转到 PC-B 的 AI 聊天页面地址
            window.location.href = 'http://192.168.2.185:8084/integral/ai-chat.html?uid=' + uid;
        } else {
            console.error("无法在用户信息中找到有效的 ID", userInfo);
            alert("用户信息异常，请重新登录");
        }
    } catch (e) {
        console.error("解析用户信息失败", e);
        alert("系统错误，请重新登录");
    }
}

window.openAIChat = openAIChat;

// ============================================
// 主题皮肤功能 - 从 PC-B 获取用户主题设置
// ============================================

// 主题颜色映射 - 与 PC-B 兼容
const themeColors = {
    default: { primary: '#e03b3b', primaryDark: '#c20c0c', bg: '#f5f5f5' },
    dark: { primary: '#8b5cf6', primaryDark: '#7c3aed', bg: '#1a1a2e' },
    ocean: { primary: '#0ea5e9', primaryDark: '#0284c7', bg: '#e0f2fe' },
    forest: { primary: '#22c55e', primaryDark: '#16a34a', bg: '#f0fdf4' },
    sunset: { primary: '#f97316', primaryDark: '#ea580c', bg: '#fff7ed' },
    starry: { primary: '#6366f1', primaryDark: '#4f46e5', bg: '#eef2ff' }
};

/**
 * 应用主题到页面 - 使用 data-theme 属性
 * @param {string} themeName - 主题名称
 * @param {string} backgroundUrl - 背景图片URL（可选）
 */
function applyThemeToPage(themeName, backgroundUrl) {
    const theme = themeName || 'default';

    // 设置 data-theme 属性到 documentElement
    document.documentElement.setAttribute('data-theme', theme);

    // 应用背景图片
    if (backgroundUrl) {
        applyBackgroundImage(backgroundUrl);
    }

    console.log('>>> [主题] 应用主题:', theme, backgroundUrl ? '背景:' + backgroundUrl : '');
}

/**
 * 应用全屏背景图片
 * @param {string} imageUrl - 背景图片URL
 */
function applyBackgroundImage(imageUrl) {
    if (!imageUrl || imageUrl.trim() === '') {
        console.log('>>> [背景] 背景图片URL为空，跳过');
        return;
    }

    // 查找或创建背景元素
    let bgElement = document.getElementById('fullscreen-bg');
    if (!bgElement) {
        bgElement = document.createElement('div');
        bgElement.id = 'fullscreen-bg';
        bgElement.className = 'fullscreen-bg';

        // 插入到 body 的最开头（第一个子元素）
        if (document.body.firstChild) {
            document.body.insertBefore(bgElement, document.body.firstChild);
        } else {
            document.body.appendChild(bgElement);
        }

        console.log('>>> [背景] 创建背景元素并插入到 body 开头');
    }

    // 设置背景图片
    bgElement.style.backgroundImage = 'url(' + imageUrl + ')';

    // 确保 body 有 content-layer 类
    if (!document.body.classList.contains('content-layer')) {
        document.body.classList.add('content-layer');
    }

    // 保存到 localStorage
    localStorage.setItem('user_background', imageUrl);

    console.log('>>> [背景] 应用背景图片:', imageUrl);
}

/**
 * 清除背景图片
 */
function clearBackgroundImage() {
    const bgElement = document.getElementById('fullscreen-bg');
    if (bgElement) {
        bgElement.style.backgroundImage = '';
        // 可选：完全移除背景元素
        // bgElement.remove();
    }
    localStorage.removeItem('user_background');
    console.log('>>> [背景] 清除背景图片');
}

/**
 * 从 Redis（通过 PC-A 后端）获取并应用用户主题皮肤
 * 在页面加载时调用
 * @param {string} uid - 用户ID
 */
async function applyTheme(uid) {
    if (!uid) {
        console.log('>>> [主题] 用户ID为空，跳过主题加载');
        return;
    }

    try {
        console.log('>>> [主题] 正在从 Redis 获取用户主题和背景，uid:', uid);

        // 并行获取主题和背景
        const [themeRes, bgRes] = await Promise.all([
            fetch(contextPath + '/api/netease/user/theme?uid=' + uid),
            fetch(contextPath + '/api/netease/user/background?uid=' + uid)
        ]);

        let theme = 'default';
        let background = '';

        // 处理主题
        if (themeRes.ok) {
            const themeData = await themeRes.json();
            if (themeData.code === 200 && themeData.data) {
                theme = themeData.data;
                console.log('>>> [主题] 从 Redis 获取到主题:', theme);
                localStorage.setItem('user_dressing_theme', theme);
            }
        }

        // 处理背景
        if (bgRes.ok) {
            const bgData = await bgRes.json();
            console.log('>>> [主题] 背景接口返回:', bgData);
            if (bgData.code === 200 && bgData.data) {
                background = bgData.data;
                console.log('>>> [主题] 从 Redis 获取到背景:', background, '类型:', typeof background);
                // 确保背景是字符串
                if (typeof background === 'string' && background.trim() !== '') {
                    // 保存到 localStorage 以便其他页面使用
                    localStorage.setItem('user_background', background);
                    console.log('>>> [主题] 背景已保存到 localStorage');
                } else {
                    console.log('>>> [主题] 背景数据无效');
                    background = '';
                }
            } else {
                console.log('>>> [主题] Redis 中没有背景数据, code:', bgData.code, 'data:', bgData.data);
            }
        } else {
            console.log('>>> [主题] 背景接口请求失败:', bgRes.status);
        }

        // 应用主题和背景
        console.log('>>> [主题] 应用主题和背景 - theme:', theme, 'background:', background);
        applyThemeToPage(theme, background);

    } catch (err) {
        console.error('>>> [主题] 获取主题失败:', err, '- 使用本地主题');
        const localTheme = localStorage.getItem('user_dressing_theme') || 'default';
        const localBackground = localStorage.getItem('user_background');
        applyThemeToPage(localTheme, localBackground);
    }
}

// 将函数暴露到全局
window.applyTheme = applyTheme;
window.applyThemeToPage = applyThemeToPage;
window.applyBackgroundImage = applyBackgroundImage;
window.clearBackgroundImage = clearBackgroundImage;
window.themeColors = themeColors;

/**
 * 保存背景到 Redis（供测试使用）
 * @param {string} uid - 用户ID
 * @param {string} backgroundUrl - 背景图片URL
 */
async function saveBackgroundToRedis(uid, backgroundUrl) {
    try {
        const response = await fetch(contextPath + '/api/netease/user/background?uid=' + uid + '&backgroundUrl=' + encodeURIComponent(backgroundUrl), {
            method: 'POST'
        });
        const data = await response.json();
        console.log('>>> [背景] 保存到 Redis 结果:', data);
        return data;
    } catch (err) {
        console.error('>>> [背景] 保存到 Redis 失败:', err);
    }
}
window.saveBackgroundToRedis = saveBackgroundToRedis;

// ============================================
// 用户装扮功能 - 从 PC-B 获取完整装扮配置
// ============================================

/**
 * 从 PC-B 获取并应用用户完整装扮配置
 * 包括主题颜色、头像框等
 * 
 * @param {string} uid - 用户ID
 */
async function applyUserDressing(uid) {
    if (!uid) {
        console.log('>>> [装扮] 用户ID为空，跳过装扮加载');
        return;
    }

    try {
        console.log('>>> [装扮] 正在从 Redis 获取用户装扮，uid:', uid);

        // 1. 从 PC-A 后端获取当前装扮配置（从 Redis 读取）
        const res = await fetch(contextPath + '/api/netease/user/dressing?uid=' + uid);

        if (!res.ok) {
            console.log('>>> [装扮] 后端返回错误，状态码:', res.status);
            applyCachedDressing();
            return;
        }

        const data = await res.json();

        if (data.code !== 200 || !data.data) {
            console.log('>>> [装扮] 返回数据为空，使用本地缓存');
            applyCachedDressing();
            return;
        }

        const dressing = data.data;
        console.log('>>> [装扮] 获取到装扮配置:', dressing);

        // 2. 应用主题颜色 - 使用新的主题系统
        if (dressing.theme) {
            console.log('>>> [装扮] 应用主题:', dressing.theme);
            // 获取背景URL（可能存在于不同字段）
            const bgUrl = dressing.background || dressing.customBackground || dressing.bg || dressing.backgroundUrl;
            // 使用新的 applyThemeToPage 函数，同时传递主题和背景
            applyThemeToPage(dressing.theme, bgUrl);

            // 保存到 localStorage
            localStorage.setItem('user_dressing_theme', dressing.theme);
        }

        // 3. 应用头像框
        if (dressing.frame) {
            console.log('>>> [装扮] 应用头像框:', dressing.frame);
            const navAvatar = document.getElementById('nav-avatar');
            if (navAvatar) {
                // 清除旧的头像框类
                navAvatar.className = navAvatar.className.replace(/avatar-frame-\w+/g, '');
                // 添加新的头像框类
                navAvatar.classList.add('avatar-frame-' + dressing.frame);
            }

            // 保存到 localStorage
            localStorage.setItem('user_dressing_frame', dressing.frame);
        }

        // 4. 应用其他装扮（如聊天气泡、背景等）
        if (dressing.bubble) {
            console.log('>>> [装扮] 应用聊天气泡:', dressing.bubble);
            localStorage.setItem('user_dressing_bubble', dressing.bubble);
        }

        // 5. 应用背景图片 - 使用新的全屏背景系统
        const bgUrl = dressing.background || dressing.customBackground || dressing.bg || dressing.backgroundUrl;
        if (bgUrl) {
            console.log('>>> [装扮] 应用背景:', bgUrl);
            applyBackgroundImage(bgUrl);
            localStorage.setItem('user_background', bgUrl);
        }

        // 保存完整装扮配置
        localStorage.setItem('user_dressing', JSON.stringify(dressing));

    } catch (err) {
        console.error('>>> [装扮] 获取装扮失败:', err);

        // 如果获取失败，尝试使用本地缓存的装扮
        applyCachedDressing();
    }
}

/**
 * 应用本地缓存的装扮配置
 */
function applyCachedDressing() {
    const cachedDressing = localStorage.getItem('user_dressing');
    if (cachedDressing) {
        try {
            const dressing = JSON.parse(cachedDressing);
            console.log('>>> [装扮] 使用本地缓存的装扮:', dressing);

            // 应用主题 - 使用新的主题系统
            if (dressing.theme) {
                const bgUrl = dressing.background || dressing.bg || dressing.backgroundUrl;
                applyThemeToPage(dressing.theme, bgUrl);
            }

            // 应用头像框
            if (dressing.frame) {
                const navAvatar = document.getElementById('nav-avatar');
                if (navAvatar) {
                    navAvatar.classList.add('avatar-frame-' + dressing.frame);
                }
            }

            // 应用背景 - 使用新的全屏背景系统
            const bgUrl = dressing.background || dressing.customBackground || dressing.bg || dressing.backgroundUrl;
            if (bgUrl) {
                applyBackgroundImage(bgUrl);
            }
        } catch (e) {
            console.error('>>> [装扮] 解析本地缓存装扮失败:', e);
        }
    }
}

// 将函数暴露到全局
window.applyUserDressing = applyUserDressing;
window.applyCachedDressing = applyCachedDressing;

// 测试全局变量
window.testCommonJsLoaded = true;

// 播放器状态 - 使用 window. 暴露到全局
window.playerState = {
        currentSong: null,
        isPlaying: false,
        currentTime: 0,
        duration: 0,
        audioElement: null,
        isLocked: true,
        playlist: [],
        currentIndex: 0,
        playMode: 'list', // 'list': 列表循环, 'single': 单曲循环, 'random': 随机播放
        previousIndex: -1,
        onPlayStateChange: []
    };
    // 本地引用
    const playerState = window.playerState;

    // ============================================
    // PCB 音频同步上报功能
    // ============================================

    // PCB 服务器地址
    const PCB_SERVER_URL = 'http://192.168.2.185:8084';

    /**
     * 上报当前播放信息到 PCB
     * @param {Object} song - 歌曲信息
     * @param {string} audioUrl - 音频URL
     * @param {boolean} isPlaying - 是否正在播放
     */
    async function reportToPCB(song, audioUrl, isPlaying) {
        // 优先从 URL 参数获取用户ID（适用于嵌入页面）
        const urlParams = new URLSearchParams(window.location.search);
        let userId = urlParams.get('uid') || urlParams.get('userId');

        // 如果 URL 中没有，从 localStorage 获取
        if (!userId) {
            userId = getCurrentUserId();
        }

        if (!userId) {
            return;
        }

        // 使用 GET 请求上报，与 PCB 接口匹配
        const params = new URLSearchParams({
            userId: userId,
            songId: song ? String(song.id) : '',
            songName: song ? (song.name || song.title || '') : '',
            audioUrl: audioUrl || '',
            coverUrl: song && song.al ? (song.al.picUrl || '') : '',
            isPlaying: String(isPlaying),
            timestamp: Date.now().toString()
        });

        try {
            const response = await fetch(PCB_SERVER_URL + '/api/audio/pca-now-playing?' + params.toString(), {
                method: 'GET'
            });

            if (response.ok) {
                // 上报成功
            }
        } catch (error) {
            // 上报失败，静默处理
        }
    }

    // 将上报函数暴露到全局
    window.reportToPCB = reportToPCB;

    // 播放器初始化标志
    let playerInitialized = false;

    function initPlayer() {
        // 防止重复初始化
        if (playerInitialized) {
            return;
        }
        playerInitialized = true;

        playerState.audioElement = new Audio();
        // 【关键】设置 CORS 属性，允许音频处理引擎访问音频数据
        playerState.audioElement.crossOrigin = 'anonymous';
        playerState.audioElement.addEventListener('timeupdate', updateProgress);
        playerState.audioElement.addEventListener('ended', handleSongEnd);
        playerState.audioElement.addEventListener('loadedmetadata', function() {
            playerState.duration = this.duration;
            const totalTimeElement = document.getElementById('totalTime');
            if (totalTimeElement) {
                totalTimeElement.textContent = formatTime(this.duration * 1000);
            }
        });

        const playerPlayBtn = document.getElementById('playerPlayBtn');
        const prevBtn = document.getElementById('prevBtn');
        const nextBtn = document.getElementById('nextBtn');
        const playModeBtn = document.getElementById('playModeBtn');
        const progressBar = document.getElementById('progressBar');
        const playerToggleBtn = document.getElementById('playerToggleBtn');
        const playerBar = document.getElementById('playerBar');
        const volumeBtn = document.getElementById('volumeBtn');
        const volumeBar = document.getElementById('volumeBar');

        if (playModeBtn) {
            playModeBtn.addEventListener('click', togglePlayMode);
        }

        if (playerPlayBtn) {
            playerPlayBtn.addEventListener('click', togglePlay);
        }
        if (prevBtn) {
            prevBtn.addEventListener('click', playPrevious);
        }
        if (nextBtn) {
            nextBtn.addEventListener('click', playNext);
        }

        // 歌曲标题点击跳转到歌曲详情
        const playerSongTitle = document.getElementById('playerSongTitle');
        if (playerSongTitle) {
            playerSongTitle.addEventListener('click', function() {
                if (playerState.currentSong && playerState.currentSong.id) {
                    window.location.href = contextPath + '/song-detail.jsp?id=' + playerState.currentSong.id;
                }
            });
        }
        if (progressBar) {
            progressBar.addEventListener('click', seek);
            progressBar.addEventListener('mousedown', startDragProgress);
            document.addEventListener('mousemove', dragProgress);
            document.addEventListener('mouseup', endDragProgress);
            console.log('进度条事件已绑定');
        }
        if (playerToggleBtn) {
            playerToggleBtn.addEventListener('click', togglePlayerLock);
            playerToggleBtn.textContent = '🎵';
        }
        
        if (volumeBtn) {
            volumeBtn.addEventListener('click', toggleMute);
            console.log('音量按钮事件已绑定');
        }
        
        if (volumeBar) {
            volumeBar.addEventListener('click', setVolume);
            volumeBar.addEventListener('mousedown', startDragVolume);
            document.addEventListener('mousemove', dragVolume);
            document.addEventListener('mouseup', endDragVolume);
            console.log('音量条事件已绑定');
        }
        
        // 播放列表按钮事件
        const playlistToggleBtn = document.getElementById('playlistToggleBtn');
        const playlistCloseBtn = document.getElementById('playlistCloseBtn');
        const playlistClearBtn = document.getElementById('playlistClearBtn');
        const playlistPanel = document.getElementById('playlistPanel');
        
        if (playlistToggleBtn) {
            playlistToggleBtn.addEventListener('click', togglePlaylistPanel);
            console.log('播放列表按钮事件已绑定');
        }
        
        if (playlistCloseBtn) {
            playlistCloseBtn.addEventListener('click', togglePlaylistPanel);
        }
        
        if (playlistClearBtn) {
            playlistClearBtn.addEventListener('click', function(e) {
                e.stopPropagation();
                if (confirm('确定要清空播放列表吗？')) {
                    clearPlaylist();
                }
            });
            console.log('清空列表按钮事件已绑定');
        }
        
        // 播放列表调整大小事件
        initPlaylistResize();
        initPlaylistDrag();
        initResizer();
        
        if (playerBar) {
            playerBar.style.bottom = '0';
        }
        
        console.log('播放器初始化完成');
        
        initPlayerActionButtons();
        
        // 测试按钮是否可点击
        setTimeout(function() {
            const testPlayBtn = document.getElementById('playerPlayBtn');
            const testPlaylistBtn = document.getElementById('playlistToggleBtn');
            
            if (testPlayBtn) {
                console.log('测试播放按钮:', {
                    存在: true,
                    display: window.getComputedStyle(testPlayBtn).display,
                    visibility: window.getComputedStyle(testPlayBtn).visibility,
                    pointerEvents: window.getComputedStyle(testPlayBtn).pointerEvents,
                    zIndex: window.getComputedStyle(testPlayBtn).zIndex
                });
            }
            
            if (testPlaylistBtn) {
                console.log('测试播放列表按钮:', {
                    存在: true,
                    display: window.getComputedStyle(testPlaylistBtn).display,
                    visibility: window.getComputedStyle(testPlaylistBtn).visibility,
                    pointerEvents: window.getComputedStyle(testPlaylistBtn).pointerEvents,
                    zIndex: window.getComputedStyle(testPlaylistBtn).zIndex
                });
            } else {
                console.error('播放列表按钮不存在！');
            }
        }, 1000);
    }
    
    function setPlaylist(playlist, startIndex = 0) {
        playerState.playlist = playlist;
        playerState.currentIndex = startIndex;
    }
    
    function onPlayStateChange(callback) {
        playerState.onPlayStateChange.push(callback);
    }
    
    function notifyPlayStateChange() {
        playerState.onPlayStateChange.forEach(callback => {
            if (typeof callback === 'function') {
                callback(playerState.currentSong, playerState.isPlaying);
            }
        });
    }
    
    async function playSongInPlayer(song) {
        console.log('开始播放歌曲:', song);
        
        // 确保播放器已初始化
        if (!playerState.audioElement) {
            console.log('播放器未初始化，正在初始化...');
            playerState.audioElement = new Audio();
            // 【关键】设置 CORS 属性，允许音频处理引擎访问音频数据
            playerState.audioElement.crossOrigin = 'anonymous';
            playerState.audioElement.addEventListener('timeupdate', updateProgress);
            playerState.audioElement.addEventListener('ended', handleSongEnd);
            playerState.audioElement.addEventListener('loadedmetadata', function() {
                playerState.duration = this.duration;
                const totalTimeElement = document.getElementById('totalTime');
                if (totalTimeElement) {
                    totalTimeElement.textContent = formatTime(this.duration * 1000);
                }
            });
        }
        
        // 如果正在播放，先暂停
        if (playerState.isPlaying) {
            playerState.audioElement.pause();
            playerState.isPlaying = false;
        }
        
        playerState.currentSong = song;
        
        // 将歌曲添加到播放列表（如果不存在）
        if (song && song.id) {
            const exists = userPlaylist.some(item => item.id === song.id);
            if (!exists) {
                userPlaylist.push(song);
                savePlaylistToStorage();
                console.log('[Common] 播放时自动添加歌曲到播放列表:', song.name);
            }
            // 更新当前索引为这首歌曲
            const songIndex = userPlaylist.findIndex(item => item.id === song.id);
            if (songIndex !== -1) {
                playerState.currentIndex = songIndex;
            }
        }
        
        updatePlayerUI();
        
        // 获取歌词
        if (song.id) {
            fetchLyric(song.id);
        }
        
        try {
            // 【VIP修复】使用 /song/url/v1 接口并传递Cookie
            // 从localStorage获取Cookie
            const neteaseCookie = localStorage.getItem('netease_cookie') || '';

            // 【关键修复】Cookie通过URL参数传递，因为浏览器禁止在fetch中设置Cookie请求头
            let urlEndpoint = contextPath + '/api/netease/song/url/v1?id=' + song.id + '&level=exhigh';
            if (neteaseCookie) {
                urlEndpoint += '&cookie=' + encodeURIComponent(neteaseCookie);
            }

            const response = await fetch(urlEndpoint);
            const data = await response.json();

            if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
                const audioUrl = data.data.data[0].url;

                if (audioUrl) {
                    playerState.audioElement.src = audioUrl;
                    try {
                        await playerState.audioElement.play();
                        playerState.isPlaying = true;
                        savePlayerStateToStorage();
                        updatePlayButton();
                        notifyPlayStateChange();
                        renderPlaylist();
                        // 【PCB 同步】上报播放信息到 PCB
                        reportToPCB(song, audioUrl, true);
                        // 【Redis 同步】同步当前歌曲到 Redis
                        if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.updateCurrentSong === 'function') {
                            window.PlaylistSyncRedis.updateCurrentSong();
                        }
                        // 【AI 同步】同步播放状态到 AI 聊天窗口
                        setTimeout(() => {
                            if (typeof window.updateAIPlayerStatus === 'function') {
                                console.log('[Common] 发送播放状态到 AI:', song.name, true);
                                window.updateAIPlayerStatus(song, true);
                            } else {
                                console.log('[Common] updateAIPlayerStatus 未定义');
                            }
                        }, 500);
                        // 【Music Visio 同步】发送歌曲切换到可视化页面
                        if (window.PlaylistSync && typeof window.PlaylistSync.sendSong === 'function') {
                            window.PlaylistSync.sendSong({
                                name: song.name,
                                url: audioUrl
                            }, true);
                        }
                    } catch (playError) {
                        // 播放被中断
                    }
                } else {
                    playerState.isPlaying = true;
                    savePlayerStateToStorage();
                    updatePlayButton();
                    notifyPlayStateChange();
                    renderPlaylist();
                }
            } else {
                playerState.isPlaying = true;
                savePlayerStateToStorage();
                updatePlayButton();
                notifyPlayStateChange();
                renderPlaylist();
            }
        } catch (error) {
            console.error('播放失败:', error);
            playerState.isPlaying = true;
            savePlayerStateToStorage();
            updatePlayButton();
            notifyPlayStateChange();
            renderPlaylist();
        }
    }
    
    function updatePlayerUI() {
        if (!playerState.currentSong) {
            return;
        }
        
        const song = playerState.currentSong;
        const playerSongTitle = document.getElementById('playerSongTitle');
        const playerSongArtist = document.getElementById('playerSongArtist');
        const playerCoverImg = document.getElementById('playerCoverImg');
        const playerBar = document.getElementById('playerBar');
        
        if (playerSongTitle) {
            playerSongTitle.textContent = song.name || '未知歌曲';
        }
        if (playerSongArtist) {
            const artists = song.artists || (song.ar && song.ar.map(a => a.name).join(' / ')) || '未知歌手';
            playerSongArtist.textContent = artists;
        }
        
        if (playerCoverImg) {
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
                playerCoverImg.src = coverUrl;
            } else {
                playerCoverImg.src = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=' + encodeURIComponent(song.name + ' album cover') + '&image_size=square';
            }
        }
        
        updatePlayerFavoriteButton();
        
        if (playerBar) {
            playerBar.classList.remove('hidden');
        }
    }
    
    function togglePlay() {
        console.log('[Common] togglePlay 被调用, isPlaying:', playerState.isPlaying);
        console.log('[Common] currentSong:', playerState.currentSong ? playerState.currentSong.name : 'null');
        console.log('[Common] audioElement:', playerState.audioElement ? '存在' : 'null');
        
        if (playerState.isPlaying) {
            console.log('[Common] 正在暂停播放');
            playerState.audioElement.pause();
            playerState.isPlaying = false;
            updatePlayButton();
            notifyPlayStateChange();
            // 【PCB同步】上报暂停状态
            reportToPCB(playerState.currentSong, playerState.audioElement.src, false);
            // 【AI同步】同步暂停状态到 AI 聊天窗口
            setTimeout(() => {
                if (typeof window.updateAIPlayerStatus === 'function') {
                    console.log('[Common] 发送暂停状态到 AI');
                    window.updateAIPlayerStatus(playerState.currentSong, false);
                }
            }, 100);
        } else {
            console.log('[Common] 尝试恢复播放');
            if (playerState.currentSong && playerState.audioElement) {
                // 如果 audioElement.src 为空，需要重新获取音频 URL
                if (!playerState.audioElement.src) {
                    console.log('[Common] audioElement.src 为空，重新获取音频');
                    playSongInPlayer(playerState.currentSong);
                    return;
                }

                playerState.audioElement.play().then(function() {
                    console.log('[Common] 播放成功');
                    playerState.isPlaying = true;
                    updatePlayButton();
                    notifyPlayStateChange();
                    // 【PCB 同步】上报播放状态
                    reportToPCB(playerState.currentSong, playerState.audioElement.src, true);
                    // 【AI 同步】同步播放状态到 AI 聊天窗口
                    setTimeout(() => {
                        if (typeof window.updateAIPlayerStatus === 'function') {
                            console.log('[Common] 发送恢复播放状态到 AI');
                            window.updateAIPlayerStatus(playerState.currentSong, true);
                        }
                    }, 100);
                    // 【Music Visio 同步】发送歌曲切换到可视化页面
                    if (window.PlaylistSync && typeof window.PlaylistSync.sendSong === 'function') {
                        window.PlaylistSync.sendSong({
                            name: playerState.currentSong.name,
                            url: playerState.audioElement.src
                        }, true);
                    }
                }).catch(function(error) {
                    console.error('[Common] 播放失败:', error);
                    // 播放失败，保持当前状态
                });
            } else {
                console.log('[Common] 无法播放: currentSong 或 audioElement 为空');
            }
        }
    }
    
    function playPrevious() {
        if (playerState.playlist.length === 0) {
            console.log('没有播放列表');
            return;
        }
        
        if (playerState.playMode === 'random') {
            let randomIndex;
            do {
                randomIndex = Math.floor(Math.random() * playerState.playlist.length);
            } while (randomIndex === playerState.currentIndex && playerState.playlist.length > 1);
            playerState.previousIndex = playerState.currentIndex;
            playerState.currentIndex = randomIndex;
        } else {
            playerState.currentIndex = (playerState.currentIndex - 1 + playerState.playlist.length) % playerState.playlist.length;
        }
        
        savePlayerStateToStorage();
        const song = playerState.playlist[playerState.currentIndex];
        playSongInPlayer(song);
    }
    
    function playNext() {
        if (playerState.playlist.length === 0) {
            console.log('没有播放列表');
            return;
        }
        
        if (playerState.playMode === 'random') {
            let randomIndex;
            do {
                randomIndex = Math.floor(Math.random() * playerState.playlist.length);
            } while (randomIndex === playerState.currentIndex && playerState.playlist.length > 1);
            playerState.previousIndex = playerState.currentIndex;
            playerState.currentIndex = randomIndex;
        } else {
            playerState.currentIndex = (playerState.currentIndex + 1) % playerState.playlist.length;
        }
        
        savePlayerStateToStorage();
        const song = playerState.playlist[playerState.currentIndex];
        playSongInPlayer(song);
    }
    
    function updatePlayButton() {
        const playBtn = document.getElementById('playerPlayBtn');
        if (playBtn) {
            playBtn.textContent = playerState.isPlaying ? '⏸' : '▶';
        }

        // 更新歌词面板播放按钮状态（如果函数存在）
        if (typeof updateLyricPlayButton === 'function') {
            updateLyricPlayButton(playerState.isPlaying);
        }
    }
    
    function updateProgress() {
        if (!playerState.audioElement) return;
        
        playerState.currentTime = playerState.audioElement.currentTime;
        const progress = (playerState.currentTime / playerState.duration) * 100;
        
        const progressFill = document.getElementById('progressFill');
        const currentTimeElement = document.getElementById('currentTime');
        
        if (progressFill) {
            progressFill.style.width = progress + '%';
        }
        if (currentTimeElement) {
            currentTimeElement.textContent = formatTime(playerState.currentTime * 1000);
        }
        
        // 更新歌词同步
        updateLyricSync();
        
        // 更新歌词面板进度（如果函数存在）
        if (typeof updateLyricPanelProgress === 'function') {
            updateLyricPanelProgress(playerState.currentTime, playerState.duration);
        }
    }
    
    // 歌词相关状态 - 使用 window. 暴露到全局
    window.lyricState = {
        currentLyric: null,
        currentLines: [],
        currentIndex: -1
    };
    // 本地引用
    const lyricState = window.lyricState;
    
    // 获取歌词
    async function fetchLyric(songId) {
        try {
            const response = await fetch(contextPath + '/api/netease/lyric?id=' + songId);
            const data = await response.json();

            // 【修复】处理多种可能的响应结构
            let lyricText = '';
            if (data.code === 200) {
                if (data.data && data.data.lrc && data.data.lrc.lyric) {
                    lyricText = data.data.lrc.lyric;
                } else if (data.lrc && data.lrc.lyric) {
                    lyricText = data.lrc.lyric;
                } else if (data.lyric) {
                    lyricText = data.lyric;
                }
            }

            if (lyricText) {
                // 解析歌词
                const parsedLyric = parseLyric(lyricText);
                
                lyricState.currentLyric = parsedLyric;
                lyricState.currentLines = parsedLyric;
                lyricState.currentIndex = -1;

                // 渲染歌词
                renderLyric();
                return parsedLyric;
            }
        } catch (error) {
            console.error('获取歌词失败:', error);
        }

        // 清空歌词
        lyricState.currentLyric = null;
        lyricState.currentLines = [];
        lyricState.currentIndex = -1;
        renderLyric();
        return [];
    }
    
    // 解析歌词
    function parseLyric(lyricText) {
        if (!lyricText || typeof lyricText !== 'string') {
            return [];
        }
        
        const lines = [];
        // 【修复】支持更多歌词格式，包括 [mm:ss.xx] 和 [mm:ss:xx]
        const lyricRegex = /\[(\d{2}):(\d{2})[:\.](\d{2,3})\](.*)/g;
        let match;
        
        while ((match = lyricRegex.exec(lyricText)) !== null) {
            const minutes = parseInt(match[1]);
            const seconds = parseInt(match[2]);
            const msPart = match[3];
            const milliseconds = msPart.length === 2 ? parseInt(msPart) * 10 : parseInt(msPart);
            const time = minutes * 60 * 1000 + seconds * 1000 + milliseconds;
            const text = match[4] ? match[4].trim() : '';
            
            if (text) {
                lines.push({ time: time, text: text });
            }
        }
        
        // 按时间排序
        lines.sort((a, b) => a.time - b.time);
        
        return lines;
    }
    
    // 渲染歌词
    function renderLyric() {
        const lyricBody = document.getElementById('lyricBody');
        if (!lyricBody) return;

        if (!lyricState.currentLines || lyricState.currentLines.length === 0) {
            lyricBody.innerHTML = '<div class="lyric-empty"><div>暂无歌词</div></div>';
            return;
        }

        const lyricElements = lyricState.currentLines.map((line, index) => {
            const isActive = index === lyricState.currentIndex;
            // 【修复】处理 text 和 time 为 undefined 的情况
            const text = (line && line.text) || '';
            const time = (line && line.time) || 0;
            return '<div class="lyric-line ' + (isActive ? 'active' : '') + '" data-index="' + index + '" data-time="' + time + '">' + text + '</div>';
        });

        lyricBody.innerHTML = lyricElements.join('');

        // 为每行歌词添加点击事件
        const lyricLines = lyricBody.querySelectorAll('.lyric-line');
        lyricLines.forEach(function(line) {
            line.addEventListener('click', function(e) {
                const index = parseInt(this.getAttribute('data-index'));
                const time = parseInt(this.getAttribute('data-time'));
                seekToLyric(index, time);
            });
        });
    }
    
    // 更新歌词同步
    function updateLyricSync() {
        if (!lyricState.currentLines || lyricState.currentLines.length === 0) {
            return;
        }
        
        const currentTime = playerState.currentTime * 1000;
        let newIndex = -1;
        
        // 找到当前时间对应的歌词行
        for (let i = 0; i < lyricState.currentLines.length; i++) {
            if (lyricState.currentLines[i].time <= currentTime) {
                newIndex = i;
            } else {
                break;
            }
        }
        
        if (newIndex !== lyricState.currentIndex) {
            lyricState.currentIndex = newIndex;
            renderLyric();
            scrollToActiveLyric();
        }
        
        // 同步到桌面歌词窗口（Electron）
        syncToDesktopLyrics(currentTime);
    }
    
    // 同步歌词到桌面歌词窗口
    function syncToDesktopLyrics(currentTime) {
        // 检测是否在 Electron 环境中
        if (typeof require !== 'undefined' && window.require) {
            try {
                const { ipcRenderer } = require('electron');
                // 修复：检查 currentLines 而不是 currentLyric
                if (ipcRenderer && lyricState.currentLines && lyricState.currentLines.length > 0) {
                    // 将歌词转换为 LRC 格式
                    const lrcText = lyricState.currentLines.map(line => {
                        const minutes = Math.floor(line.time / 60000);
                        const seconds = Math.floor((line.time % 60000) / 1000);
                        const milliseconds = Math.floor((line.time % 1000) / 10);
                        const timeStr = `[${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}.${String(milliseconds).padStart(2, '0')}]`;
                        return `${timeStr}${line.text}`;
                    }).join('\n');
                    
                    ipcRenderer.send('lyrics-data', {
                        lyrics: lrcText,
                        currentTime: currentTime / 1000
                    });
                }
            } catch (err) {
                // Electron 环境检测失败
            }
        }
    }
    
    // 发送当前歌词到桌面歌词窗口（供外部调用）
    window.sendCurrentLyricsToDesktop = function() {
        if (lyricState.currentLines && lyricState.currentLines.length > 0) {
            const currentTime = playerState.currentTime * 1000;
            syncToDesktopLyrics(currentTime);
        }
    };
    // 本地引用
    const sendCurrentLyricsToDesktop = window.sendCurrentLyricsToDesktop;
    
    // 滚动到当前歌词行
    function scrollToActiveLyric() {
        const lyricBody = document.getElementById('lyricBody');
        if (!lyricBody) return;
        
        const activeLine = lyricBody.querySelector('.lyric-line.active');
        if (activeLine) {
            const lyricBodyHeight = lyricBody.clientHeight;
            const activeLineTop = activeLine.offsetTop;
            const activeLineHeight = activeLine.clientHeight;
            
            // 滚动到歌词行位于中间位置
            lyricBody.scrollTop = activeLineTop - lyricBodyHeight / 2 + activeLineHeight / 2;
        }
    }
    
    // 点击歌词跳转到对应时间位置
    function seekToLyric(index, time) {
        if (!playerState.audioElement) return;
        
        const targetTime = time / 1000;
        
        // 立即设置音频播放进度，确保时间定位精度在±0.2秒范围内
        playerState.audioElement.currentTime = targetTime;
        playerState.currentTime = targetTime;
        
        // 更新歌词状态
        lyricState.currentIndex = index;
        
        // 更新UI显示
        updateProgress();
        renderLyric();
        
        // 滚动到被点击的歌词行
        setTimeout(function() {
            const lyricBody = document.getElementById('lyricBody');
            if (!lyricBody) return;
            
            const clickedLine = lyricBody.querySelector('.lyric-line[data-index="' + index + '"]');
            if (clickedLine) {
                const lyricBodyHeight = lyricBody.clientHeight;
                const clickedLineTop = clickedLine.offsetTop;
                const clickedLineHeight = clickedLine.clientHeight;
                
                lyricBody.scrollTop = clickedLineTop - lyricBodyHeight / 2 + clickedLineHeight / 2;
            }
        }, 10);
        
        console.log('跳转到歌词行:', index, '时间:', targetTime + 's');
    }
    
    let isDraggingProgress = false;
    
    function seek(e) {
        const progressBar = document.getElementById('progressBar');
        if (!progressBar) return;
        
        const rect = progressBar.getBoundingClientRect();
        const pos = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
        
        playerState.audioElement.currentTime = pos * playerState.duration;
        playerState.currentTime = pos * playerState.duration;
        updateProgress();
    }
    
    function startDragProgress(e) {
        isDraggingProgress = true;
        seek(e);
    }
    
    function dragProgress(e) {
        if (!isDraggingProgress) return;
        seek(e);
    }
    
    function endDragProgress() {
        isDraggingProgress = false;
    }
    
    function handleSongEnd() {
        playerState.isPlaying = false;
        updatePlayButton();
        
        // ============================================
        // 分布式任务同步 - 上报听歌任务到 PC-A 后端
        // ============================================
        reportListenTask();
        
        if (playerState.playMode === 'single') {
            // 单曲循环：重新播放当前歌曲
            if (playerState.audioElement) {
                playerState.audioElement.currentTime = 0;
                playerState.audioElement.play();
                playerState.isPlaying = true;
                savePlayerStateToStorage();
                updatePlayButton();
                // 【PCB同步】单曲循环重新播放时上报
                reportToPCB(playerState.currentSong, playerState.audioElement.src, true);
            }
        } else {
            // 列表循环或随机播放：播放下一首
            playNext();
        }
    }
    
    /**
     * 上报听歌任务进度
     * 调用 PC-A 后端接口，由后端转发到 PC-B 业务中心
     */
    function reportListenTask() {
        const userInfoStr = localStorage.getItem('netease_user_info');
        if (!userInfoStr) {
            console.log('>>> [任务上报] 用户未登录，跳过上报');
            return;
        }
        
        try {
            const userInfo = JSON.parse(userInfoStr);
            const uid = userInfo.userId || userInfo.id || userInfo.uid;
            
            if (!uid) {
                console.log('>>> [任务上报] 无法获取用户ID，跳过上报');
                return;
            }
            
            console.log('>>> [任务上报] 歌曲播放结束，正在同步任务进度...');
            
            // 调用 PC-A 后端的任务上报接口
            fetch(contextPath + '/api/netease/task/report-listen?uid=' + uid)
                .then(res => res.json())
                .then(data => {
                    console.log('>>> [任务上报] 结果:', data);
                    if (data.success) {
                        showToast('听歌任务进度已同步', 'success');
                    }
                })
                .catch(err => {
                    console.error('>>> [任务上报] 失败:', err);
                });
        } catch (e) {
            console.error('>>> [任务上报] 解析用户信息失败:', e);
        }
    }
    
    function toggleMute() {
        if (!playerState.audioElement) return;
        
        playerState.audioElement.muted = !playerState.audioElement.muted;
        const volumeBtn = document.querySelector('.player-volume .player-btn');
        const volumeFill = document.querySelector('.volume-fill');
        
        if (playerState.audioElement.muted) {
            volumeBtn.textContent = '🔇';
            volumeFill.style.width = '0%';
        } else {
            volumeBtn.textContent = '🔊';
            volumeFill.style.width = (playerState.audioElement.volume * 100) + '%';
        }
    }
    
    function togglePlayMode() {
        const modes = ['list', 'single', 'random'];
        const currentIndex = modes.indexOf(playerState.playMode);
        const nextIndex = (currentIndex + 1) % modes.length;
        playerState.playMode = modes[nextIndex];
        
        const modeBtn = document.getElementById('playModeBtn');
        const modeTexts = {
            'list': '🔁',
            'single': '🔂',
            'random': '🔀'
        };
        
        if (modeBtn) {
            modeBtn.textContent = modeTexts[playerState.playMode];
            modeBtn.title = playerState.playMode === 'list' ? '列表循环' : (playerState.playMode === 'single' ? '单曲循环' : '随机播放');
        }
        
        savePlayerStateToStorage();
        console.log('播放模式切换为:', playerState.playMode);
    }
    
    // 播放列表功能
    let userPlaylist = [];
    // 暴露为全局变量，供其他模块访问
    window.userPlaylist = userPlaylist;

    // 从localStorage加载播放列表
    function loadPlaylistFromStorage() {
        try {
            const savedPlaylist = localStorage.getItem('userPlaylist');
            if (savedPlaylist) {
                const parsed = JSON.parse(savedPlaylist);
                // 清空并重新填充数组，保持引用不变
                userPlaylist.length = 0;
                userPlaylist.push(...parsed);
                console.log('从localStorage加载播放列表，共', userPlaylist.length, '首歌曲');
            }
        } catch (error) {
            console.error('加载播放列表失败:', error);
            userPlaylist.length = 0;
        }
    }
    
    // 保存播放列表到localStorage
    function savePlaylistToStorage() {
        try {
            localStorage.setItem('userPlaylist', JSON.stringify(userPlaylist));
            console.log('>>> [Common] 播放列表已保存到 localStorage, 歌曲数:', userPlaylist.length);

            // 【跨页面同步】调用同步模块广播更新
            if (window.PlaylistSync && typeof window.PlaylistSync.broadcast === 'function') {
                window.PlaylistSync.broadcast();
                console.log('>>> [Common] 已调用 PlaylistSync.broadcast');
            } else {
                console.log('>>> [Common] PlaylistSync 未就绪');
            }

            // 【Redis 同步】同步到 Redis
            if (window.PlaylistSyncRedis && typeof window.PlaylistSyncRedis.syncToRedis === 'function') {
                console.log('>>> [Common] 准备调用 PlaylistSyncRedis.syncToRedis');
                window.PlaylistSyncRedis.syncToRedis();
                
                // 【额外同步】使用 BroadcastChannel 通知其他页面立即从 Redis 获取
                if (typeof BroadcastChannel !== 'undefined') {
                    const channel = new BroadcastChannel('music-playlist-sync');
                    channel.postMessage({ 
                        type: 'playlistUpdated', 
                        timestamp: Date.now(),
                        userId: window.PlaylistSyncRedis.getUserId ? window.PlaylistSyncRedis.getUserId() : null
                    });
                    channel.close();
                    console.log('>>> [Common] 已发送 BroadcastChannel 通知');
                }
            } else {
                console.log('>>> [Common] PlaylistSyncRedis 未就绪');
            }
        } catch (error) {
            console.error('保存播放列表失败:', error);
        }
    }
    
    // 从localStorage加载播放器状态
    function loadPlayerStateFromStorage() {
        try {
            const savedState = localStorage.getItem('playerState');
            if (savedState) {
                const state = JSON.parse(savedState);
                playerState.currentIndex = state.currentIndex || 0;
                playerState.playMode = state.playMode || 'list';
                playerState.currentTime = state.currentTime || 0;
                playerState.isPlaying = state.isPlaying || false;
                console.log('从localStorage加载播放器状态:', { 
                    currentIndex: playerState.currentIndex, 
                    playMode: playerState.playMode,
                    currentTime: playerState.currentTime,
                    isPlaying: playerState.isPlaying
                });
                
                if (userPlaylist.length > 0 && playerState.currentIndex < userPlaylist.length) {
                    const song = userPlaylist[playerState.currentIndex];
                    if (song) {
                        playerState.currentSong = song;
                        updatePlayerUI();
                        if (playerState.audioElement) {
                            playerState.audioElement.currentTime = playerState.currentTime;
                            if (playerState.isPlaying) {
                                playerState.audioElement.play().catch(e => console.log('自动播放失败:', e));
                            }
                        }
                    }
                }
            }
        } catch (error) {
            console.error('加载播放器状态失败:', error);
        }
    }
    
    // 保存播放器状态到localStorage
    function savePlayerStateToStorage() {
        try {
            const state = {
                currentIndex: playerState.currentIndex,
                playMode: playerState.playMode,
                currentTime: playerState.audioElement ? playerState.audioElement.currentTime : 0,
                isPlaying: playerState.isPlaying
            };
            localStorage.setItem('playerState', JSON.stringify(state));
        } catch (error) {
            console.error('保存播放器状态失败:', error);
        }
    }
    
    // 初始化时加载播放列表和播放器状态
    loadPlaylistFromStorage();
    loadPlayerStateFromStorage();
    
    // 在页面加载完成后重新渲染播放列表
    window.addEventListener('DOMContentLoaded', function() {
        renderPlaylist();
        if (playerState.currentSong) {
            updatePlayerUI();
        }
        
        // ============================================
        // 加载用户主题皮肤（从 PC-B 获取）
        // ============================================
        const userInfoStr = localStorage.getItem('netease_user_info');
        if (userInfoStr) {
            try {
                const userInfo = JSON.parse(userInfoStr);
                const uid = userInfo.userId || userInfo.id || userInfo.uid;
                if (uid) {
                    applyTheme(uid);
                    // 加载完整装扮配置（主题、头像框、背景等）
                    applyUserDressing(uid);
                }
            } catch (e) {
                console.error('>>> [主题] 解析用户信息失败:', e);
            }
        }
    });
    
    function togglePlaylistPanel() {
        const playlistPanel = document.getElementById('playlistPanel');
        if (playlistPanel) {
            playlistPanel.classList.toggle('show');

            // 【修复】如果面板打开且有歌词，重新渲染歌词
            if (playlistPanel.classList.contains('show')) {
                setTimeout(function() {
                    renderLyric();
                }, 100);
            }
        }
    }
    
    // 播放列表调整大小功能
    let resizeState = {
        isResizing: false,
        direction: null,
        startX: 0,
        startY: 0,
        startWidth: 0,
        startHeight: 0,
        startLeft: 0,
        startTop: 0
    };
    
    function initPlaylistResize() {
        const resizeHandles = document.querySelectorAll('.resize-handle');
        const playlistPanel = document.getElementById('playlistPanel');
        
        if (!playlistPanel) return;
        
        resizeHandles.forEach(function(handle) {
            handle.addEventListener('mousedown', function(e) {
                e.preventDefault();
                const direction = handle.getAttribute('data-direction');
                const rect = playlistPanel.getBoundingClientRect();
                const style = window.getComputedStyle(playlistPanel);
                
                resizeState = {
                    isResizing: true,
                    direction: direction,
                    startX: e.clientX,
                    startY: e.clientY,
                    startWidth: rect.width,
                    startHeight: rect.height,
                    startLeft: rect.left,
                    startTop: rect.top
                };
                
                document.addEventListener('mousemove', handleResize);
                document.addEventListener('mouseup', endResize);
            });
        });
    }
    
    function handleResize(e) {
        if (!resizeState.isResizing) return;
        
        const playlistPanel = document.getElementById('playlistPanel');
        if (!playlistPanel) return;
        
        const deltaX = e.clientX - resizeState.startX;
        const deltaY = e.clientY - resizeState.startY;
        
        let newWidth = resizeState.startWidth;
        let newHeight = resizeState.startHeight;
        let newLeft = resizeState.startLeft;
        let newTop = resizeState.startTop;
        
        const minWidth = 300;
        const minHeight = 300;
        const maxWidth = 900;
        const maxHeight = 700;
        
        switch (resizeState.direction) {
            case 'se':
                newWidth = Math.min(maxWidth, Math.max(minWidth, resizeState.startWidth + deltaX));
                newHeight = Math.min(maxHeight, Math.max(minHeight, resizeState.startHeight + deltaY));
                break;
            case 'sw':
                newWidth = Math.min(maxWidth, Math.max(minWidth, resizeState.startWidth - deltaX));
                newHeight = Math.min(maxHeight, Math.max(minHeight, resizeState.startHeight + deltaY));
                newLeft = resizeState.startLeft + (resizeState.startWidth - newWidth);
                break;
            case 'ne':
                newWidth = Math.min(maxWidth, Math.max(minWidth, resizeState.startWidth + deltaX));
                newHeight = Math.min(maxHeight, Math.max(minHeight, resizeState.startHeight - deltaY));
                newTop = resizeState.startTop + (resizeState.startHeight - newHeight);
                break;
            case 'nw':
                newWidth = Math.min(maxWidth, Math.max(minWidth, resizeState.startWidth - deltaX));
                newHeight = Math.min(maxHeight, Math.max(minHeight, resizeState.startHeight - deltaY));
                newLeft = resizeState.startLeft + (resizeState.startWidth - newWidth);
                newTop = resizeState.startTop + (resizeState.startHeight - newHeight);
                break;
        }
        
        playlistPanel.style.width = newWidth + 'px';
        playlistPanel.style.height = newHeight + 'px';
        playlistPanel.style.left = newLeft + 'px';
        playlistPanel.style.top = newTop + 'px';
        playlistPanel.style.transform = 'none';
    }
    
    function endResize() {
        resizeState.isResizing = false;
        document.removeEventListener('mousemove', handleResize);
        document.removeEventListener('mouseup', endResize);
    }
    
    // 播放列表拖动功能
    let dragState = {
        isDragging: false,
        startX: 0,
        startY: 0,
        startLeft: 0,
        startTop: 0
    };
    
    function initPlaylistDrag() {
        const playlistPanel = document.getElementById('playlistPanel');
        const playlistHeader = playlistPanel ? playlistPanel.querySelector('.playlist-header') : null;
        
        if (!playlistPanel || !playlistHeader) return;
        
        playlistHeader.addEventListener('mousedown', function(e) {
            if (e.target.closest('.playlist-close-btn')) return;
            
            e.preventDefault();
            const rect = playlistPanel.getBoundingClientRect();
            
            dragState = {
                isDragging: true,
                startX: e.clientX,
                startY: e.clientY,
                startLeft: rect.left,
                startTop: rect.top
            };
            
            document.addEventListener('mousemove', handleDrag);
            document.addEventListener('mouseup', endDrag);
        });
    }
    
    function handleDrag(e) {
        if (!dragState.isDragging) return;
        
        const playlistPanel = document.getElementById('playlistPanel');
        if (!playlistPanel) return;
        
        const deltaX = e.clientX - dragState.startX;
        const deltaY = e.clientY - dragState.startY;
        
        let newLeft = dragState.startLeft + deltaX;
        let newTop = dragState.startTop + deltaY;
        
        // 确保面板不会拖出屏幕
        const windowWidth = window.innerWidth;
        const windowHeight = window.innerHeight;
        const panelWidth = playlistPanel.offsetWidth;
        const panelHeight = playlistPanel.offsetHeight;
        
        newLeft = Math.max(0, Math.min(windowWidth - panelWidth, newLeft));
        newTop = Math.max(0, Math.min(windowHeight - panelHeight, newTop));
        
        playlistPanel.style.left = newLeft + 'px';
        playlistPanel.style.top = newTop + 'px';
        playlistPanel.style.transform = 'none';
    }
    
    function endDrag() {
        dragState.isDragging = false;
        document.removeEventListener('mousemove', handleDrag);
        document.removeEventListener('mouseup', endDrag);
    }
    
    // 分割条拖动功能
    let resizerState = {
        isResizing: false,
        startX: 0,
        startWidth: 0
    };
    
    function initResizer() {
        const resizer = document.getElementById('resizer');
        const playlistContainer = document.querySelector('.playlist-container');
        const playlistContent = document.getElementById('playlistContent');
        const lyricContent = document.getElementById('lyricContent');
        
        if (!resizer || !playlistContainer || !playlistContent || !lyricContent) return;
        
        resizer.addEventListener('mousedown', function(e) {
            e.preventDefault();
            const containerRect = playlistContainer.getBoundingClientRect();
            
            resizerState = {
                isResizing: true,
                startX: e.clientX,
                startWidth: playlistContent.offsetWidth
            };
            
            document.addEventListener('mousemove', handleResizerMove);
            document.addEventListener('mouseup', endResizerMove);
        });
    }
    
    function handleResizerMove(e) {
        if (!resizerState.isResizing) return;
        
        const playlistContainer = document.querySelector('.playlist-container');
        const playlistContent = document.getElementById('playlistContent');
        const lyricContent = document.getElementById('lyricContent');
        
        if (!playlistContainer || !playlistContent || !lyricContent) return;
        
        const containerWidth = playlistContainer.offsetWidth;
        const deltaX = e.clientX - resizerState.startX;
        let newPlaylistWidth = resizerState.startWidth + deltaX;
        
        // 确保两个区域都有最小宽度
        const minWidth = 200;
        const maxWidth = containerWidth - minWidth;
        
        newPlaylistWidth = Math.max(minWidth, Math.min(maxWidth, newPlaylistWidth));
        
        playlistContent.style.width = newPlaylistWidth + 'px';
        lyricContent.style.width = (containerWidth - newPlaylistWidth - 6) + 'px';
    }
    
    function endResizerMove() {
        resizerState.isResizing = false;
        document.removeEventListener('mousemove', handleResizerMove);
        document.removeEventListener('mouseup', endResizerMove);
    }
    
    function addToPlaylist(song) {
        if (!song || !song.id) return;
        
        // 检查是否已存在
        const exists = userPlaylist.some(item => item.id === song.id);
        if (exists) {
            console.log('歌曲已在播放列表中:', song.name);
            return false;
        }
        
        userPlaylist.push(song);
        savePlaylistToStorage();
        renderPlaylist();
        console.log('添加歌曲到播放列表:', song.name);
        return true;
    }
    
    function addMultipleToPlaylist(songs) {
        if (!Array.isArray(songs)) return;

        let addedCount = 0;
        songs.forEach(function(song) {
            if (song && song.id) {
                const exists = userPlaylist.some(item => item.id === song.id);
                if (!exists) {
                    userPlaylist.push(song);
                    addedCount++;
                }
            }
        });

        if (addedCount > 0) {
            savePlaylistToStorage();
            renderPlaylist();
            console.log('批量添加', addedCount, '首歌曲到播放列表，当前共', userPlaylist.length, '首');
        }
    }
    
    function removeFromPlaylist(index) {
        if (index < 0 || index >= userPlaylist.length) return;
        
        const removedSong = userPlaylist[index];
        userPlaylist.splice(index, 1);
        
        // 如果删除的是当前播放的歌曲，需要调整索引
        if (playerState.currentSong && playerState.currentSong.id === removedSong.id) {
            playerState.currentSong = null;
        }
        
        savePlaylistToStorage();
        renderPlaylist();
        console.log('从播放列表移除歌曲:', removedSong.name);
    }
    
    function playFromPlaylist(index) {
        if (index < 0 || index >= userPlaylist.length) return;
        
        const song = userPlaylist[index];
        playerState.playlist = userPlaylist;
        playerState.currentIndex = index;
        
        savePlayerStateToStorage();
        playSongInPlayer(song);
        renderPlaylist();
    }
    
    function clearPlaylist() {
        userPlaylist.length = 0;
        playerState.playlist = [];
        playerState.currentIndex = 0;
        
        if (playerState.audioElement) {
            playerState.audioElement.pause();
            playerState.isPlaying = false;
            playerState.currentSong = null;
            updatePlayButton();
        }
        
        const playerSongTitle = document.getElementById('playerSongTitle');
        const playerSongArtist = document.getElementById('playerSongArtist');
        const playerCoverImg = document.getElementById('playerCoverImg');
        
        if (playerSongTitle) {
            playerSongTitle.textContent = '未播放';
        }
        if (playerSongArtist) {
            playerSongArtist.textContent = '-';
        }
        if (playerCoverImg) {
            playerCoverImg.src = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20player%20default&image_size=square';
        }
        
        savePlaylistToStorage();
        renderPlaylist();
        console.log('清空播放列表');
    }
    
    // 收藏功能
    let selectedPlaylistId = null;
    let selectedPlaylistSource = null;
    let currentFavoriteSong = null;
    
    function toggleFavorite(index) {
        if (index < 0 || index >= userPlaylist.length) return;
        
        const song = userPlaylist[index];
        currentFavoriteSong = song;
        openFavoriteModal();
    }
    
    function openFavoriteModal() {
        const modal = document.getElementById('favoriteModal');
        modal.classList.add('active');
        loadUserPlaylists();
    }
    
    function closeFavoriteModal() {
        const modal = document.getElementById('favoriteModal');
        modal.classList.remove('active');
        selectedPlaylistId = null;
        selectedPlaylistSource = null;
        currentFavoriteSong = null;
    }
    
    async function loadUserPlaylists() {
        try {
            console.log('=== 开始加载用户歌单 ===');
            const cookie = localStorage.getItem('netease_cookie');
            console.log('Cookie存在:', !!cookie);
            console.log('Cookie长度:', cookie ? cookie.length : 0);
            console.log('contextPath:', contextPath);
            
            // 先获取用户ID
            let userId = null;
            if (cookie) {
                try {
                    const statusUrl = contextPath + '/api/netease/login/status?cookie=' + encodeURIComponent(cookie);
                    console.log('请求登录状态URL:', statusUrl);
                    
                    const statusResponse = await fetch(statusUrl);
                    console.log('登录状态响应状态:', statusResponse.status);
                    
                    const statusData = await statusResponse.json();
                    console.log('登录状态响应数据:', statusData);
                    
                    if (statusData.code === 200 && statusData.data && statusData.data.data) {
                        userId = statusData.data.data.account ? statusData.data.data.account.id : 
                                 statusData.data.data.profile ? statusData.data.data.profile.userId : null;
                        console.log('获取到的用户ID:', userId);
                    }
                } catch (error) {
                    console.error('获取用户ID失败:', error);
                }
            }
            
            // 同时获取本地数据库歌单和网易云歌单
            let allPlaylists = [];
            
            // 获取本地数据库歌单（不需要登录）
            try {
                const localUrl = contextPath + '/api/playlist/all';
                console.log('请求本地歌单URL:', localUrl);
                
                const localResponse = await fetch(localUrl);
                console.log('本地歌单响应状态:', localResponse.status);
                
                const localData = await localResponse.json();
                console.log('本地歌单响应数据:', JSON.stringify(localData, null, 2));
                
                if (localData.code === 200 && localData.data && localData.data.playlists) {
                    const localPlaylists = localData.data.playlists.map(playlist => ({
                        id: playlist.playlistId || playlist.id,
                        name: playlist.name,
                        coverImgUrl: playlist.coverUrl || playlist.coverImgUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square',
                        trackCount: playlist.trackCount || 0,
                        source: 'local'
                    }));
                    allPlaylists = allPlaylists.concat(localPlaylists);
                    console.log('本地歌单数量:', localPlaylists.length);
                }
            } catch (error) {
                console.error('加载本地歌单失败:', error);
            }
            
            // 如果登录了，再获取网易云歌单
            if (userId) {
                const neteaseResponse = await fetch(contextPath + '/api/netease/user/playlist?uid=' + userId);
                console.log('网易云歌单响应状态:', neteaseResponse.status);
                
                const neteaseData = await neteaseResponse.json();
                console.log('网易云歌单响应数据:', JSON.stringify(neteaseData, null, 2));
                let neteasePlaylists = [];
                
                console.log('neteaseData.data:', neteaseData.data);
                console.log('neteaseData.playlist:', neteaseData.playlist);
                
                if (neteaseData.data && neteaseData.data.playlist && neteaseData.data.playlist.length > 0) {
                    neteasePlaylists = neteaseData.data.playlist;
                    console.log('从 neteaseData.data.playlist 获取到歌单:', neteasePlaylists.length);
                } else if (neteaseData.playlist && neteaseData.playlist.length > 0) {
                    neteasePlaylists = neteaseData.playlist;
                    console.log('从 neteaseData.playlist 获取到歌单:', neteasePlaylists.length);
                } else {
                    console.log('网易云歌单数据结构不符合预期');
                }
                
                // 过滤出用户自己创建的歌单（排除"我喜欢的音乐"等系统歌单）
                const filteredNeteasePlaylists = neteasePlaylists.filter(playlist => {
                    if (playlist.name === '我喜欢的音乐' || playlist.specialType === 5) {
                        return false;
                    }
                    if (playlist.userId && playlist.creator && playlist.userId === playlist.creator.userId) {
                        return true;
                    }
                    return false;
                }).map(playlist => ({
                    id: playlist.id,
                    name: playlist.name,
                    coverImgUrl: playlist.coverImgUrl || playlist.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square',
                    trackCount: playlist.trackCount || 0,
                    source: 'netease'
                }));
                
                allPlaylists = allPlaylists.concat(filteredNeteasePlaylists);
                console.log('网易云歌单数量:', filteredNeteasePlaylists.length);
            }
            
            // 去重（根据歌单ID）
            const uniquePlaylists = [];
            const seenIds = new Set();
            
            allPlaylists.forEach(playlist => {
                if (!seenIds.has(playlist.id)) {
                    seenIds.add(playlist.id);
                    uniquePlaylists.push(playlist);
                }
            });
            
            console.log('合并后的歌单数量:', uniquePlaylists.length);
            console.log('合并后的歌单列表:', uniquePlaylists);
            
            if (uniquePlaylists.length > 0) {
                const container = document.getElementById('playlistList');
                container.innerHTML = uniquePlaylists.map(playlist => {
                    const coverUrl = playlist.coverImgUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover&image_size=square';
                    const trackCount = playlist.trackCount || 0;
                    const sourceBadge = playlist.source === 'local' ? '<span style="font-size: 10px; background: #52c41a; color: white; padding: 2px 6px; border-radius: 4px; margin-left:4px;">本地</span>' : '';
                    
                    return '<div class="playlist-option" data-id="' + playlist.id + '" data-source="' + playlist.source + '" onclick="selectPlaylist(\'' + playlist.id + '\', \'' + playlist.source + '\')">' +
                           '<div class="playlist-option-cover">' +
                           '<img src="' + coverUrl + '" alt="' + playlist.name + '">' +
                           '</div>' +
                           '<div class="playlist-option-info">' +
                           '<div class="playlist-option-name">' + playlist.name + sourceBadge + '</div>' +
                           '<div class="playlist-option-count">' + trackCount + ' 首</div>' +
                           '</div>' +
                           '<div class="playlist-option-check"></div>' +
                           '</div>';
                }).join('');
            } else {
                document.getElementById('playlistList').innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">暂无创建的歌单</div>';
            }
        } catch (error) {
            console.error('加载歌单失败:', error);
            document.getElementById('playlistList').innerHTML = '<div style="text-align: center; padding: 20px; color: #999;">加载失败</div>';
        }
    }
    
    function selectPlaylist(playlistId, source) {
        selectedPlaylistId = playlistId;
        selectedPlaylistSource = source;
        document.querySelectorAll('.playlist-option').forEach(option => {
            option.classList.remove('selected');
            if (option.getAttribute('data-id') === playlistId) {
                option.classList.add('selected');
            }
        });
    }
    
    async function confirmFavorite() {
        if (!selectedPlaylistId) {
            alert('请选择一个歌单');
            return;
        }
        
        if (!currentFavoriteSong) {
            alert('请先选择歌曲');
            return;
        }
        
        const songId = currentFavoriteSong.id;
        
        try {
            if (selectedPlaylistSource === 'local') {
                // 本地数据库歌单，调用本地API
                const trackName = currentFavoriteSong.name || currentFavoriteSong.title;
                const trackArtists = currentFavoriteSong.ar || currentFavoriteSong.artists;
                const trackAlbum = currentFavoriteSong.al || currentFavoriteSong.album;
                const trackCoverUrl = currentFavoriteSong.al?.picUrl || currentFavoriteSong.coverUrl || currentFavoriteSong.picUrl;
                const trackDuration = currentFavoriteSong.dt || currentFavoriteSong.duration;
                
                const requestBody = {
                    playlistId: selectedPlaylistId,
                    trackId: songId
                };
                
                if (trackName) requestBody.trackName = trackName;
                if (trackArtists) requestBody.trackArtists = trackArtists;
                if (trackAlbum) requestBody.trackAlbum = trackAlbum;
                if (trackCoverUrl) requestBody.trackCoverUrl = trackCoverUrl;
                if (trackDuration) requestBody.trackDuration = trackDuration;
                
                const response = await fetch(contextPath + '/api/playlist/tracks/add', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });
                
                const data = await response.json();
                
                if (data.code === 200) {
                    addFavorite(currentFavoriteSong);
                    alert('添加成功！');
                    closeFavoriteModal();
                    updatePlayerFavoriteButton();
                    renderPlaylist();
                } else {
                    alert('添加失败：' + (data.message || '未知错误'));
                }
            } else {
                // 网易云歌单，调用网易云API
                const op = 'add';
                const timestamp = Date.now();
                const cookie = localStorage.getItem('netease_cookie');
                
                let url = contextPath + '/api/netease/playlist/tracks?op=' + op + '&pid=' + selectedPlaylistId + '&tracks=' + songId + '&timestamp=' + timestamp;
                if (cookie) {
                    url += '&cookie=' + encodeURIComponent(cookie);
                }
                
                const response = await fetch(url, {
                    method: 'POST'
                });
                const data = await response.json();
                
                if (data.code === 200) {
                    addFavorite(currentFavoriteSong);
                    alert('添加成功！');
                    closeFavoriteModal();
                    updatePlayerFavoriteButton();
                    renderPlaylist();
                } else {
                    alert('添加失败：' + (data.message || '未知错误'));
                }
            }
        } catch (error) {
            console.error('添加到歌单失败:', error);
            alert('添加失败，请重试');
        }
    }
    
    function getFavorites() {
        try {
            const savedFavorites = localStorage.getItem('favorites');
            return savedFavorites ? JSON.parse(savedFavorites) : [];
        } catch (error) {
            console.error('获取收藏列表失败:', error);
            return [];
        }
    }
    
    function addFavorite(song) {
        const favorites = getFavorites();
        favorites.push(song);
        localStorage.setItem('favorites', JSON.stringify(favorites));
        console.log('已添加到收藏:', song, '当前收藏列表:', favorites);
    }
    
    function removeFavorite(songId) {
        const favorites = getFavorites();
        const filteredFavorites = favorites.filter(fav => fav.id !== songId);
        localStorage.setItem('favorites', JSON.stringify(filteredFavorites));
    }
    
    // 下载功能
    async function downloadSong(index) {
        if (index < 0 || index >= userPlaylist.length) return;
        
        const song = userPlaylist[index];
        console.log('下载歌曲:', song.name);
        
        try {
            const response = await fetch(contextPath + '/api/netease/song/url?id=' + song.id);
            const data = await response.json();
            
            if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
                const audioUrl = data.data.data[0].url;
                
                if (audioUrl) {
                    const link = document.createElement('a');
                    link.href = audioUrl;
                    link.download = song.name + '.mp3';
                    link.target = '_blank';
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                    console.log('下载开始:', song.name);
                } else {
                    alert('该歌曲暂不支持下载');
                }
            } else {
                alert('获取下载链接失败');
            }
        } catch (error) {
            console.error('下载失败:', error);
            alert('下载失败，请稍后重试');
        }
    }
    
    // 分享功能
    function shareSong(index) {
        if (index < 0 || index >= userPlaylist.length) return;
        
        const song = userPlaylist[index];
        const artists = song.artists || (song.ar && song.ar.map(a => a.name).join(' / ')) || '未知歌手';
        const shareText = '🎵 ' + song.name + ' - ' + artists + '\n\n来自音乐网站';
        
        if (navigator.share) {
            navigator.share({
                title: song.name,
                text: shareText,
                url: window.location.href
            }).then(() => {
                console.log('分享成功');
            }).catch((error) => {
                console.log('分享取消:', error);
                fallbackShare(shareText);
            });
        } else {
            fallbackShare(shareText);
        }
    }
    
    function fallbackShare(text) {
        const textarea = document.createElement('textarea');
        textarea.value = text;
        textarea.style.position = 'fixed';
        textarea.style.opacity = '0';
        document.body.appendChild(textarea);
        textarea.select();
        
        try {
            document.execCommand('copy');
            alert('歌曲信息已复制到剪贴板，可以分享给朋友了！');
        } catch (error) {
            console.error('复制失败:', error);
            alert('复制失败，请手动复制歌曲信息');
        }
        
        document.body.removeChild(textarea);
    }
    
    function renderPlaylist() {
        const playlistContent = document.getElementById('playlistContent');
        const playlistCount = document.getElementById('playlistCount');
        
        if (!playlistContent) return;
        
        // 更新播放列表数量
        if (playlistCount) {
            playlistCount.textContent = '(' + userPlaylist.length + ')';
        }
        
        if (userPlaylist.length === 0) {
            playlistContent.innerHTML = '<div class="playlist-empty">' +
                                   '<div class="playlist-empty-icon">🎵</div>' +
                                   '<div class="playlist-empty-text">播放列表为空</div>' +
                                   '</div>';
            return;
        }
        
        const playlistItems = userPlaylist.map(function(song, index) {
            const isActive = playerState.currentSong && playerState.currentSong.id === song.id;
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
                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=' + encodeURIComponent(song.name + ' album cover') + '&image_size=square';
            }
            
            const favorites = JSON.parse(localStorage.getItem('favorites') || '[]');
            const isFavorited = favorites.some(fav => String(fav.id) === String(song.id));
            const favoriteIcon = isFavorited ? '♥' : '♡';
            const favoriteClass = isFavorited ? 'favorited' : '';
            
            return '<div class="playlist-item ' + (isActive ? 'active' : '') + '" onclick="playFromPlaylist(' + index + ')">' +
                   '<div class="playlist-item-cover">' +
                   '<img src="' + coverUrl + '" alt="' + song.name + '">' +
                   '</div>' +
                   '<div class="playlist-item-info">' +
                   '<div class="playlist-item-name">' + song.name + '</div>' +
                   '<div class="playlist-item-artist">' + artists + '</div>' +
                   '</div>' +
                   '<div class="playlist-item-actions">' +
                   '<button class="playlist-item-btn ' + favoriteClass + '" onclick="event.stopPropagation(); toggleFavorite(' + index + ')" title="收藏">' + favoriteIcon + '</button>' +
                   '<button class="playlist-item-btn" onclick="event.stopPropagation(); downloadSong(' + index + ')" title="下载">⬇</button>' +
                   '<button class="playlist-item-btn" onclick="event.stopPropagation(); shareSong(' + index + ')" title="分享">🔗</button>' +
                   '<button class="playlist-item-btn" onclick="event.stopPropagation(); removeFromPlaylist(' + index + ')" title="移除">✕</button>' +
                   '</div>' +
                   '</div>';
        });
        
        playlistContent.innerHTML = playlistItems.join('');
    }
    
    let isDraggingVolume = false;
    
    function setVolume(e) {
        if (!playerState.audioElement) return;
        
        const volumeBar = e.currentTarget;
        const rect = volumeBar.getBoundingClientRect();
        const pos = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
        const volume = pos;
        
        playerState.audioElement.volume = volume;
        playerState.audioElement.muted = false;
        
        const volumeBtn = document.querySelector('.player-volume .player-btn');
        const volumeFill = document.querySelector('.volume-fill');
        
        if (volumeFill) {
            volumeFill.style.width = (volume * 100) + '%';
        }
        
        if (volumeBtn) {
            if (volume === 0) {
                volumeBtn.textContent = '🔇';
            } else if (volume < 0.5) {
                volumeBtn.textContent = '🔉';
            } else {
                volumeBtn.textContent = '🔊';
            }
        }
    }
    
    function startDragVolume(e) {
        isDraggingVolume = true;
        setVolume(e);
    }
    
    function dragVolume(e) {
        if (!isDraggingVolume) return;
        setVolume(e);
    }
    
    function endDragVolume() {
        isDraggingVolume = false;
    }
    
    function formatTime(milliseconds) {
        const totalSeconds = Math.floor(milliseconds / 1000);
        const minutes = Math.floor(totalSeconds / 60);
        const remainingSeconds = totalSeconds % 60;
        return minutes + ':' + (remainingSeconds < 10 ? '0' + remainingSeconds : remainingSeconds);
    }
    
    function togglePlayerLock() {
        console.log('togglePlayerLock 被调用，当前 isLocked:', playerState.isLocked);
        playerState.isLocked = !playerState.isLocked;
        const playerBar = document.getElementById('playerBar');
        const playerToggleBtn = document.getElementById('playerToggleBtn');
        
        if (playerBar && playerToggleBtn) {
            if (playerState.isLocked) {
                playerBar.style.display = 'flex';
                playerToggleBtn.textContent = '🎵';
                playerToggleBtn.style.bottom = '100px';
                console.log('显示播放器');
            } else {
                playerBar.style.display = 'none';
                playerToggleBtn.textContent = '🔒';
                playerToggleBtn.style.bottom = '20px';
                console.log('隐藏播放器');
            }
        } else {
            console.error('找不到播放器或按钮元素');
        }
    }
    
    function initPlayerActionButtons() {
        const favoriteBtn = document.getElementById('playerFavoriteBtn');
        const downloadBtn = document.getElementById('playerDownloadBtn');
        const shareBtn = document.getElementById('playerShareBtn');
        
        if (favoriteBtn) {
            favoriteBtn.addEventListener('click', function() {
                if (!playerState.currentSong) {
                    alert('请先播放一首歌曲');
                    return;
                }
                currentFavoriteSong = playerState.currentSong;
                openFavoriteModal();
            });
        }
        
        if (downloadBtn) {
            downloadBtn.addEventListener('click', async function() {
                if (!playerState.currentSong) {
                    alert('请先播放一首歌曲');
                    return;
                }
                
                const song = playerState.currentSong;
                console.log('下载当前歌曲:', song.name);
                
                try {
                    const response = await fetch(contextPath + '/api/netease/song/url?id=' + song.id);
                    const data = await response.json();
                    
                    if (data.code === 200 && data.data && data.data.data && data.data.data.length > 0) {
                        const audioUrl = data.data.data[0].url;
                        
                        if (audioUrl) {
                            const link = document.createElement('a');
                            link.href = audioUrl;
                            link.download = song.name + '.mp3';
                            link.target = '_blank';
                            document.body.appendChild(link);
                            link.click();
                            document.body.removeChild(link);
                            console.log('下载开始:', song.name);
                        } else {
                            alert('该歌曲暂不支持下载');
                        }
                    } else {
                        alert('获取下载链接失败');
                    }
                } catch (error) {
                    console.error('下载失败:', error);
                    alert('下载失败，请稍后重试');
                }
            });
        }
        
        if (shareBtn) {
            shareBtn.addEventListener('click', function() {
                if (!playerState.currentSong) {
                    alert('请先播放一首歌曲');
                    return;
                }
                
                const song = playerState.currentSong;
                const artists = song.artists || (song.ar && song.ar.map(a => a.name).join(' / ')) || '未知歌手';
                const shareText = '🎵 ' + song.name + ' - ' + artists + '\n\n来自音乐网站';
                
                if (navigator.share) {
                    navigator.share({
                        title: song.name,
                        text: shareText,
                        url: window.location.href
                    }).then(() => {
                        console.log('分享成功');
                    }).catch((error) => {
                        console.log('分享取消:', error);
                        fallbackShare(shareText);
                    });
                } else {
                    fallbackShare(shareText);
                }
            });
        }
    }
    
    function updatePlayerFavoriteButton() {
        const favoriteBtn = document.getElementById('playerFavoriteBtn');
        if (!favoriteBtn) {
            console.log('收藏按钮未找到');
            return;
        }
        if (!playerState.currentSong) {
            console.log('当前没有播放歌曲');
            return;
        }
        
        const songId = String(playerState.currentSong.id);
        const favorites = JSON.parse(localStorage.getItem('favorites') || '[]');
        console.log('检查收藏状态 - songId:', songId, '收藏列表:', favorites);
        const isFavorited = favorites.some(fav => String(fav.id) === songId);
        console.log('是否已收藏:', isFavorited);
        
        if (isFavorited) {
            favoriteBtn.textContent = '♥';
            favoriteBtn.classList.add('active');
        } else {
            favoriteBtn.textContent = '♡';
            favoriteBtn.classList.remove('active');
        }
    }
    
    window.playSongInPlayer = playSongInPlayer;
    window.onPlayStateChange = onPlayStateChange;
    window.togglePlay = togglePlay;
    window.playNext = playNext;
    window.playPrevious = playPrevious;
    window.initPlayerActionButtons = initPlayerActionButtons;
    window.updatePlayerFavoriteButton = updatePlayerFavoriteButton;
    window.addToPlaylist = addToPlaylist;
    window.addMultipleToPlaylist = addMultipleToPlaylist;
    window.clearPlaylist = clearPlaylist;
    window.togglePlaylistPanel = togglePlaylistPanel;
    window.showToast = showToast;

    // Toast 提示函数
    function showToast(message, type) {
        type = type || 'info';

        // 创建 toast 元素
        const toast = document.createElement('div');
        toast.style.cssText = `
            position: fixed;
            top: 20px;
            left: 50%;
            transform: translateX(-50%);
            padding: 12px 24px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            z-index: 99999;
            animation: slideDown 0.3s ease;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        `;

        // 根据类型设置颜色
        const colors = {
            success: { bg: '#52c41a', color: '#fff' },
            error: { bg: '#ff4d4f', color: '#fff' },
            warning: { bg: '#faad14', color: '#fff' },
            info: { bg: '#1890ff', color: '#fff' }
        };

        const color = colors[type] || colors.info;
        toast.style.backgroundColor = color.bg;
        toast.style.color = color.color;
        toast.textContent = message;

        // 添加动画样式
        if (!document.getElementById('toast-style')) {
            const style = document.createElement('style');
            style.id = 'toast-style';
            style.textContent = `
                @keyframes slideDown {
                    from { transform: translateX(-50%) translateY(-100%); opacity: 0; }
                    to { transform: translateX(-50%) translateY(0); opacity: 1; }
                }
                @keyframes fadeOut {
                    from { opacity: 1; }
                    to { opacity: 0; }
                }
            `;
            document.head.appendChild(style);
        }

        document.body.appendChild(toast);

        // 3秒后自动移除
        setTimeout(function() {
            toast.style.animation = 'fadeOut 0.3s ease';
            setTimeout(function() {
                if (toast.parentNode) {
                    toast.parentNode.removeChild(toast);
                }
            }, 300);
        }, 3000);
    }

    window.addEventListener('load', initPlayer);

// -- 搜索建议功能 --
    // 搜索建议功能
    let searchSuggestionTimeout = null;
    
    // 初始化搜索建议
    function initSearchSuggestions() {
        const searchInputs = document.querySelectorAll('.search-input');
        
        searchInputs.forEach(function(searchInput) {
            // 输入事件
            searchInput.addEventListener('input', function() {
                const keyword = this.value.trim();
                
                // 清除之前的定时器
                if (searchSuggestionTimeout) {
                    clearTimeout(searchSuggestionTimeout);
                }
                
                // 延迟300ms后再请求，避免频繁请求
                searchSuggestionTimeout = setTimeout(function() {
                    if (keyword) {
                        showSearchSuggestions(searchInput, keyword);
                    } else {
                        hideSearchSuggestions(searchInput);
                    }
                }, 300);
            });
            
            // 按键事件
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    const form = this.closest('form');
                    if (form) {
                        hideSearchSuggestions(this);
                        form.submit();
                    }
                }
            });
            
            // 失去焦点事件
            searchInput.addEventListener('blur', function() {
                // 延迟隐藏，让用户有时间点击建议项
                setTimeout(function() {
                    hideSearchSuggestions(searchInput);
                }, 200);
            });
            
            // 获得焦点事件
            searchInput.addEventListener('focus', function() {
                const keyword = this.value.trim();
                if (keyword) {
                    showSearchSuggestions(this, keyword);
                }
            });
        });
        
        // 点击页面其他地方隐藏搜索建议
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.search-container')) {
                hideAllSearchSuggestions();
            }
        });
    }
    
    // 显示搜索建议
    async function showSearchSuggestions(inputElement, keyword) {
        const container = inputElement.closest('.search-container');
        if (!container) {
            console.error('找不到 search-container');
            return;
        }
        
        let suggestionsContainer = container.querySelector('.search-suggestions');
        if (!suggestionsContainer) {
            suggestionsContainer = document.createElement('div');
            suggestionsContainer.className = 'search-suggestions';
            container.appendChild(suggestionsContainer);
            console.log('创建搜索建议容器');
        }
        
        try {
            console.log('请求搜索建议:', keyword);
            const response = await fetch('http://localhost:3000/search/suggest?keywords=' + encodeURIComponent(keyword));
            const data = await response.json();
            
            console.log('搜索建议响应:', data);
            
            if (data.code === 200) {
                const suggestions = [];
                
                console.log('API返回的数据:', data);
                
                // 添加单曲建议
                if (data.result && data.result.songs && Array.isArray(data.result.songs) && data.result.songs.length > 0) {
                    data.result.songs.slice(0, 3).forEach(function(song) {
                        if (song.artists && Array.isArray(song.artists)) {
                            const artists = song.artists.map(ar => ar.name).join('/');
                            suggestions.push({
                                type: 'song',
                                name: song.name,
                                artists: artists,
                                id: song.id
                            });
                        }
                    });
                }
                
                // 添加歌手建议
                if (data.result && data.result.artists && Array.isArray(data.result.artists) && data.result.artists.length > 0) {
                    data.result.artists.slice(0, 2).forEach(function(artist) {
                        suggestions.push({
                            type: 'artist',
                            name: artist.name,
                            id: artist.id
                        });
                    });
                }
                
                // 添加专辑建议
                if (data.result && data.result.albums && Array.isArray(data.result.albums) && data.result.albums.length > 0) {
                    data.result.albums.slice(0, 2).forEach(function(album) {
                        if (album.artists && Array.isArray(album.artists)) {
                            const artists = album.artists.map(ar => ar.name).join('/');
                            suggestions.push({
                                type: 'album',
                                name: album.name,
                                artists: artists,
                                id: album.id
                            });
                        }
                    });
                }
                
                // 添加歌单建议
                if (data.result && data.result.playlists && Array.isArray(data.result.playlists) && data.result.playlists.length > 0) {
                    data.result.playlists.slice(0, 2).forEach(function(playlist) {
                        suggestions.push({
                            type: 'playlist',
                            name: playlist.name,
                            id: playlist.id
                        });
                    });
                }
                
                console.log('生成的建议数量:', suggestions.length);
                
                if (suggestions.length > 0) {
                    const suggestionElements = suggestions.map(function(item) {
                        if (item.type === 'song') {
                            return '<div class="suggestion-item" onclick="selectSearchSuggestion(\'' + item.name.replace(/'/g, "\\'") + '\')">' +
                                   '<span class="suggestion-type">🎵</span>' +
                                   '<span class="suggestion-name">' + item.name + '</span>' +
                                   '<span class="suggestion-artists">' + item.artists + '</span>' +
                                   '</div>';
                        } else if (item.type === 'artist') {
                            return '<div class="suggestion-item" onclick="selectSearchSuggestion(\'' + item.name.replace(/'/g, "\\'") + '\')">' +
                                   '<span class="suggestion-type">🎤</span>' +
                                   '<span class="suggestion-name">' + item.name + '</span>' +
                                   '<span class="suggestion-artists">歌手</span>' +
                                   '</div>';
                        } else if (item.type === 'album') {
                            return '<div class="suggestion-item" onclick="selectSearchSuggestion(\'' + item.name.replace(/'/g, "\\'") + '\')">' +
                                   '<span class="suggestion-type">💿</span>' +
                                   '<span class="suggestion-name">' + item.name + '</span>' +
                                   '<span class="suggestion-artists">' + item.artists + '</span>' +
                                   '</div>';
                        } else if (item.type === 'playlist') {
                            return '<div class="suggestion-item" onclick="selectSearchSuggestion(\'' + item.name.replace(/'/g, "\\'") + '\')">' +
                                   '<span class="suggestion-type">📋</span>' +
                                   '<span class="suggestion-name">' + item.name + '</span>' +
                                   '</div>';
                        }
                    });
                    
                    suggestionsContainer.innerHTML = suggestionElements.join('');
                    suggestionsContainer.style.display = 'block';
                    console.log('显示搜索建议');
                } else {
                    hideSearchSuggestions(inputElement);
                }
            }
        } catch (error) {
            console.error('获取搜索建议失败:', error);
            hideSearchSuggestions(inputElement);
        }
    }
    
    // 隐藏搜索建议
    function hideSearchSuggestions(inputElement) {
        const container = inputElement.closest('.search-container');
        if (!container) return;
        
        const suggestionsContainer = container.querySelector('.search-suggestions');
        if (suggestionsContainer) {
            suggestionsContainer.style.display = 'none';
        }
    }
    
    // 隐藏所有搜索建议
    function hideAllSearchSuggestions() {
        const allSuggestions = document.querySelectorAll('.search-suggestions');
        allSuggestions.forEach(function(suggestionsContainer) {
            suggestionsContainer.style.display = 'none';
        });
    }
    
    // 选择搜索建议
    function selectSearchSuggestion(keyword) {
        const searchInput = document.querySelector('.search-input');
        if (searchInput) {
            searchInput.value = keyword;
            hideAllSearchSuggestions();
            
            // 提交表单
            const form = searchInput.closest('form');
            if (form) {
                form.submit();
            }
        }
    }
    
    // 页面加载完成后初始化搜索建议
    window.addEventListener('load', initSearchSuggestions);


    // 激活当前页面的导航链接
    function activateNavLink() {
        const path = window.location.pathname;
        const navLinks = {
            '/index.jsp': 'nav-home',
            '/playlist.jsp': 'nav-playlist',
            '/artist.jsp': 'nav-artist',
            '/album.jsp': 'nav-album',
            '/mv.jsp': 'nav-mv',
            '/toplist.jsp': 'nav-toplist',
            '/profile.jsp': 'nav-profile',
            '/search-results.jsp': 'nav-home'
        };
        
        const quickNavLinks = {
            '/video.jsp': 'quick-nav-video',
            '/genre.jsp': 'quick-nav-genre',
            '/podcast.jsp': 'quick-nav-podcast',
            '/podcast-detail.jsp': 'quick-nav-podcast'
        };
        
        const currentPath = path.substring(path.lastIndexOf('/'));
        const navId = navLinks[currentPath];
        const quickNavId = quickNavLinks[currentPath];
        
        document.querySelectorAll('.nav-link').forEach(link => {
            link.classList.remove('active');
        });
        document.querySelectorAll('.quick-nav-item').forEach(link => {
            link.classList.remove('active');
        });
        
        if (navId) {
            const currentNav = document.getElementById(navId);
            if (currentNav) {
                currentNav.classList.add('active');
            }
        }
        
        if (quickNavId) {
            const currentQuickNav = document.getElementById(quickNavId);
            if (currentQuickNav) {
                currentQuickNav.classList.add('active');
            }
        }
    }

    window.addEventListener('load', activateNavLink);

    // ========== 热门话题功能 ==========
    
    const hotTopicsState = {
        topics: [],
        cachedTopics: [],
        isLoading: false,
        currentPageType: null,
        currentPageId: null
    };
    
    // 页面类型配置 - 定义哪些页面显示热门话题
    const pageTopicConfig = {
        'song-detail.jsp': { type: 'song', idParam: 'id', name: '歌曲' },
        'playlist-detail.jsp': { type: 'playlist', idParam: 'id', name: '歌单' },
        'album-detail.jsp': { type: 'album', idParam: 'id', name: '专辑' },
        'artist-detail.jsp': { type: 'artist', idParam: 'id', name: '歌手' },
        'mv-detail.jsp': { type: 'mv', idParam: 'id', name: 'MV' },
        'topic-detail.jsp': { type: 'topic', idParam: 'actid', name: '话题' }
    };
    
    // 检测当前页面类型
    function detectCurrentPage() {
        const path = window.location.pathname;
        const filename = path.substring(path.lastIndexOf('/') + 1);
        
        const config = pageTopicConfig[filename];
        if (config) {
            const urlParams = new URLSearchParams(window.location.search);
            const pageId = urlParams.get(config.idParam);
            return {
                type: config.type,
                id: pageId,
                name: config.name,
                filename: filename
            };
        }
        
        return null;
    }
    
    // 获取热门话题
    async function getHotTopics() {
        try {
            // 尝试不同的参数组合
            let response = await fetch('http://localhost:3000/hot/topic?limit=50');
            let data = await response.json();
            
            console.log('热门话题API返回数据:', data);
            console.log('热门话题数据字段:', Object.keys(data));
            
            if (data.code === 200) {
                // 尝试多种可能的数据字段
                let topics = data.hot || data.topics || data.data || [];
                
                console.log('获取到话题数量:', topics.length);
                
                // 如果只返回了一个话题，尝试获取更多话题
                if (topics.length <= 1) {
                    console.log('热门话题数量不足，尝试获取更多...');
                    
                    // 尝试获取不同类型的话题
                    const allTopics = [...topics];
                    
                    // 尝试获取更多话题（通过不同的 offset）
                    for (let offset = 1; offset <= 3; offset++) {
                        try {
                            const moreResponse = await fetch('http://localhost:3000/hot/topic?limit=20&offset=' + (offset * 20));
                            const moreData = await moreResponse.json();
                            if (moreData.code === 200) {
                                const moreTopics = moreData.hot || moreData.topics || moreData.data || [];
                                console.log('offset=' + offset + ' 获取到话题数量:', moreTopics.length);
                                allTopics.push(...moreTopics);
                            }
                        } catch (e) {
                            console.log('获取更多话题失败:', e);
                        }
                    }
                    
                    // 去重
                    const uniqueTopics = [];
                    const seenIds = new Set();
                    for (const topic of allTopics) {
                        const id = topic.actId || topic.id;
                        if (id && !seenIds.has(id)) {
                            seenIds.add(id);
                            uniqueTopics.push(topic);
                        }
                    }
                    
                    topics = uniqueTopics;
                    console.log('去重后话题数量:', topics.length);
                }
                
                // 打印前3个话题的完整结构
                for (let i = 0; i < Math.min(3, topics.length); i++) {
                    console.log('话题' + (i+1) + '结构:', topics[i]);
                }
                
                // 缓存话题到全局
                hotTopicsState.cachedTopics = topics;
                
                return topics;
            } else {
                console.error('获取热门话题失败:', data);
                return [];
            }
        } catch (error) {
            console.error('网络错误:', error);
            return [];
        }
    }
    
    // 从评论区提取话题
    async function getTopicsFromComments(pageInfo) {
        if (!pageInfo || !pageInfo.id) {
            return [];
        }
        
        try {
            let apiUrl = '';
            let id = pageInfo.id;
            
            // 根据页面类型构建不同的评论 API
            switch (pageInfo.type) {
                case 'song':
                    apiUrl = 'http://localhost:3000/comment/new?type=0&id=' + id + '&limit=30';
                    break;
                case 'album':
                    apiUrl = 'http://localhost:3000/comment/new?type=3&id=' + id + '&limit=30';
                    break;
                case 'playlist':
                    apiUrl = 'http://localhost:3000/comment/new?type=2&id=' + id + '&limit=30';
                    break;
                case 'artist':
                    // 歌手没有评论，跳过
                    return [];
                default:
                    return [];
            }
            
            console.log('获取评论话题，API:', apiUrl);
            const response = await fetch(apiUrl);
            const data = await response.json();
            
            if (data.code === 200) {
                const comments = data.data?.comments || data.comments || [];
                const topics = [];
                const seenTopics = new Set();
                
                // 从评论中提取话题
                for (const comment of comments) {
                    const content = comment.content || '';
                    // 匹配 #话题# 格式
                    const matches = content.match(/#[^#\s]+#/g);
                    if (matches) {
                        for (const match of matches) {
                            const topicName = match.replace(/#/g, '').trim();
                            if (topicName && !seenTopics.has(topicName) && topicName.length > 1) {
                                seenTopics.add(topicName);
                                topics.push({
                                    title: topicName,
                                    actId: null,
                                    participateCount: 0,
                                    source: 'comment'
                                });
                            }
                        }
                    }
                }
                
                console.log('从评论中提取到话题数量:', topics.length);
                return topics;
            }
        } catch (error) {
            console.log('获取评论话题失败:', error);
        }
        
        return [];
    }
    
    // 获取页面相关话题（根据页面类型）
    async function getPageRelatedTopics(pageInfo) {
        // 获取全局热门话题
        const hotTopics = await getHotTopics();
        
        // 获取评论中的话题
        const commentTopics = await getTopicsFromComments(pageInfo);
        
        // 合并话题，评论话题优先
        let allTopics = [...commentTopics, ...hotTopics];
        
        if (!pageInfo || allTopics.length === 0) {
            return allTopics;
        }
        
        // 使用页面信息作为种子，实现伪随机选择
        // 同一页面每次刷新显示相同话题，不同页面显示不同话题
        const pageSeed = pageInfo.type.charCodeAt(0) * 1000 + (pageInfo.id ? parseInt(pageInfo.id) % 10000 : 0);
        
        // 选择5个话题
        const selectedTopics = [];
        const usedIndices = new Set();
        const targetCount = Math.min(5, allTopics.length);
        
        // 使用种子生成伪随机序列
        const seededRandom = function(seed) {
            const x = Math.sin(seed) * 10000;
            return x - Math.floor(x);
        };
        
        for (let i = 0; i < targetCount; i++) {
            let index;
            let attempts = 0;
            do {
                // 使用不同的种子值确保随机性
                index = Math.floor(seededRandom(pageSeed + i * 17 + attempts * 31) * allTopics.length);
                attempts++;
            } while (usedIndices.has(index) && attempts < 100);
            
            if (!usedIndices.has(index) && index < allTopics.length) {
                usedIndices.add(index);
                selectedTopics.push(allTopics[index]);
            }
        }
        
        // 如果选择的话题不够，从剩余话题中补充
        if (selectedTopics.length < 5 && allTopics.length > selectedTopics.length) {
            for (let i = 0; i < allTopics.length && selectedTopics.length < 5; i++) {
                if (!usedIndices.has(i)) {
                    selectedTopics.push(allTopics[i]);
                    usedIndices.add(i);
                }
            }
        }
        
        // 根据页面类型添加标签
        const topicsWithType = selectedTopics.map(function(topic) {
            topic.pageType = pageInfo.type;
            return topic;
        });
        
        console.log('最终选择的话题:', topicsWithType.map(t => t.title || t.name));
        
        return topicsWithType;
    }
    
    // 渲染热门话题
    async function renderHotTopics() {
        const track = document.getElementById('hotTopicsTrack');
        const topicsBar = document.getElementById('hotTopicsBar');
        
        if (!track || !topicsBar) return;
        
        // 检测当前页面
        const pageInfo = detectCurrentPage();
        
        // 如果不是详情页，隐藏热门话题栏
        if (!pageInfo) {
            topicsBar.style.display = 'none';
            // 恢复内容区底部间距
            const mainContent = document.querySelector('.main-content');
            if (mainContent) {
                mainContent.style.paddingBottom = '100px';
            }
            return;
        }
        
        hotTopicsState.currentPageType = pageInfo.type;
        hotTopicsState.currentPageId = pageInfo.id;
        
        // 显示热门话题栏
        topicsBar.style.display = 'flex';
        
        // 增加内容区底部间距
        const mainContent = document.querySelector('.main-content');
        if (mainContent) {
            mainContent.style.paddingBottom = '140px';
        }
        
        // 获取话题
        hotTopicsState.topics = await getPageRelatedTopics(pageInfo);
        
        if (hotTopicsState.topics.length === 0) {
            track.innerHTML = '<div class="topic-item"><span class="topic-name">暂无热门话题</span></div>';
            return;
        }
        
        // 更新标题显示当前页面类型
        const titleEl = topicsBar.querySelector('.hot-topics-title');
        if (titleEl) {
            titleEl.textContent = pageInfo.name + '热门话题';
        }
        
        // 复制一份用于无缝滚动
        const topicElements = hotTopicsState.topics.map(function(topic, index) {
            // 尝试多种可能的字段名
            const topicId = topic.actId || topic.id || topic.actid || '';
            const topicName = topic.title || topic.name || topic.topicName || '未知话题';
            const topicCount = topic.participateCount || topic.participate_count || topic.count || topic.memberCount || 0;
            const source = topic.source || 'hot';
            
            console.log('渲染话题' + index + ':', topicName, 'ID:', topicId, '参与数:', topicCount, '来源:', source);
            
            const count = formatTopicCount(topicCount);
            
            // 如果有话题ID，跳转到话题详情；否则搜索该话题
            let clickAction = '';
            if (topicId) {
                clickAction = 'onclick="goToTopicDetail(\'' + topicId + '\')"';
            } else {
                clickAction = 'onclick="searchTopic(\'' + topicName.replace(/'/g, "\\'") + '\')"';
            }
            
            return '<div class="topic-item" ' + clickAction + '>' +
                   '<span class="topic-name">#' + topicName + '</span>' +
                   '<span class="topic-count">' + (topicCount > 0 ? count + '参与' : '讨论中') + '</span>' +
                   '</div>';
        });
        
        // 复制一份实现无缝滚动
        track.innerHTML = topicElements.join('') + topicElements.join('');
    }
    
    // 格式化话题参与数
    function formatTopicCount(count) {
        if (count >= 100000000) {
            return (count / 100000000).toFixed(1) + '亿';
        } else if (count >= 10000) {
            return (count / 10000).toFixed(1) + '万';
        }
        return count.toString();
    }
    
    // 跳转到话题详情页
    function goToTopicDetail(actId) {
        if (!actId) {
            console.error('话题ID为空');
            return;
        }
        window.location.href = 'topic-detail.jsp?actid=' + actId;
    }
    
    // 搜索话题
    function searchTopic(topicName) {
        if (!topicName) {
            console.error('话题名称为空');
            return;
        }
        // 跳转到搜索页面搜索该话题
        window.location.href = 'search-results.jsp?keywords=' + encodeURIComponent('#' + topicName);
    }
    
    // 页面加载完成后渲染热门话题
    window.addEventListener('DOMContentLoaded', renderHotTopics);
    
    // ========== 画中画功能 ==========
    
    const pipState = {
        isOpen: false,
        isPinned: false,
        isDragging: false,
        isResizing: false,
        dragStartX: 0,
        dragStartY: 0,
        windowStartX: 0,
        windowStartY: 0,
        resizeStartX: 0,
        resizeStartY: 0,
        windowStartWidth: 0,
        windowStartHeight: 0,
        windowStartLeft: 0,
        windowStartTop: 0,
        resizeDirection: '',
        currentLyricIndex: -1,
        currentLyricProgress: 0,
        lyrics: [],
        pipWindow: null
    };
    
    // 初始化画中画功能
    function initPIP() {
        const pipBtn = document.getElementById('pipBtn');
        const pipWindow = document.getElementById('pipWindow');
        const pipCloseBtn = document.getElementById('pipCloseBtn');
        const pipPinBtn = document.getElementById('pipPinBtn');
        const pipHeader = document.getElementById('pipHeader');
        const pipResizeHandle = document.getElementById('pipResizeHandle');
        const pipResizeOverlay = document.getElementById('pipResizeOverlay');
        
        if (!pipBtn || !pipWindow) {
            console.log('画中画元素未找到');
            return;
        }
        
        // 打开/关闭画中画
        pipBtn.addEventListener('click', togglePIP);
        
        // 关闭按钮
        if (pipCloseBtn) {
            pipCloseBtn.addEventListener('click', closePIP);
        }
        
        // 置顶按钮
        if (pipPinBtn) {
            pipPinBtn.addEventListener('click', togglePin);
        }
        
        // 拖拽移动
        if (pipHeader) {
            pipHeader.addEventListener('mousedown', startDragPIP);
        }
        
        // 四边框和四角调整大小
        const resizeHandles = pipWindow.querySelectorAll('.pip-resize-handle, .pip-border');
        resizeHandles.forEach(handle => {
            handle.addEventListener('mousedown', function(e) {
                e.preventDefault();
                e.stopPropagation();
                startResizePIP(e, this.dataset.direction);
            });
        });
        
        // 播放控制按钮
        const pipPlayBtn = document.getElementById('pipPlayBtn');
        const pipPrevBtn = document.getElementById('pipPrevBtn');
        const pipNextBtn = document.getElementById('pipNextBtn');
        
        if (pipPlayBtn) {
            pipPlayBtn.addEventListener('click', function() {
                togglePlay();
                updatePIPPlayButton();
            });
        }
        
        if (pipPrevBtn) {
            pipPrevBtn.addEventListener('click', playPrevious);
        }
        
        if (pipNextBtn) {
            pipNextBtn.addEventListener('click', playNext);
        }
        
        // 全局鼠标事件
        document.addEventListener('mousemove', handlePIPDrag);
        document.addEventListener('mouseup', endPIPDrag);
        document.addEventListener('mousemove', handlePIPResize);
        document.addEventListener('mouseup', endPIPResize);
        
        // 初始化画中画事件监听
        initPictureInPictureEvents();
        
        console.log('画中画功能初始化完成');
    }
    
    // 打开/关闭画中画
    function togglePIP() {
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        if (pipState.isOpen) {
            closePIP();
        } else {
            openPIP();
        }
    }
    
    // 打开画中画
    function openPIP() {
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        pipState.isOpen = true;
        pipWindow.classList.add('active');
        
        // 设置初始位置（右下角）
        const windowWidth = window.innerWidth;
        const windowHeight = window.innerHeight;
        const pipWidth = pipWindow.offsetWidth || 400;
        const pipHeight = pipWindow.offsetHeight || 300;
        
        pipWindow.style.left = (windowWidth - pipWidth - 20) + 'px';
        pipWindow.style.top = (windowHeight - pipHeight - 100) + 'px';
        
        // 更新内容
        updatePIPContent();
        
        // 加载歌词
        loadPIPLyrics();
        
        // 如果正在播放，启动歌词动画
        if (playerState.isPlaying) {
            startPIPLyricAnimation();
        }
        
        console.log('画中画已打开');
    }
    
    // 关闭画中画
    function closePIP() {
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        pipState.isOpen = false;
        pipWindow.classList.remove('active');
        
        // 停止歌词动画
        stopPIPLyricAnimation();
        
        console.log('画中画已关闭');
    }
    
    // 切换置顶状态 - 使用Document Picture-in-Picture API
    async function togglePin() {
        const pipWindow = document.getElementById('pipWindow');
        const pipPinBtn = document.getElementById('pipPinBtn');
        if (!pipWindow || !pipPinBtn) return;
        
        // 检查浏览器是否支持Document Picture-in-Picture API (Chrome 106+)
        if ('documentPictureInPicture' in window) {
            try {
                if (pipState.pipWindow && !pipState.pipWindow.closed) {
                    // 关闭画中画窗口
                    pipState.pipWindow.close();
                    pipState.pipWindow = null;
                    pipState.isPinned = false;
                    pipPinBtn.style.color = '#fff';
                    pipPinBtn.title = '置顶';
                    console.log('已关闭Document PiP窗口');
                } else {
                    // 打开画中画窗口
                    await openDocumentPictureInPicture();
                }
                return;
            } catch (error) {
                console.error('Document PiP失败:', error);
                // 降级到CSS方案
            }
        }
        
        // 降级方案：使用CSS模拟置顶
        console.log('使用CSS模拟置顶');
        pipState.isPinned = !pipState.isPinned;
        if (pipState.isPinned) {
            pipWindow.classList.add('always-on-top');
            pipPinBtn.style.color = '#667eea';
            pipPinBtn.title = '取消置顶';
        } else {
            pipWindow.classList.remove('always-on-top');
            pipPinBtn.style.color = '#fff';
            pipPinBtn.title = '置顶';
        }
        console.log('画中画置顶状态:', pipState.isPinned);
    }
    
    // 打开Document Picture-in-Picture窗口
    async function openDocumentPictureInPicture() {
        const pipPinBtn = document.getElementById('pipPinBtn');
        
        try {
            // 请求打开画中画窗口
            const pipWindow = await documentPictureInPicture.requestWindow({
                width: 400,
                height: 500,
                disallowReturnToOpener: false
            });
            
            pipState.pipWindow = pipWindow;
            pipState.isPinned = true;
            
            if (pipPinBtn) {
                pipPinBtn.style.color = '#667eea';
                pipPinBtn.title = '取消置顶';
            }
            
            // 复制样式到画中画窗口
            copyStylesToPIPWindow(pipWindow);
            
            // 复制内容到画中画窗口
            const pipContent = document.getElementById('pipWindow').cloneNode(true);
            pipWindow.document.body.appendChild(pipContent);
            
            // 在画中画窗口中重新初始化事件
            initPIPWindowEvents(pipWindow);
            
            // 监听窗口关闭
            pipWindow.addEventListener('pagehide', function() {
                pipState.pipWindow = null;
                pipState.isPinned = false;
                if (pipPinBtn) {
                    pipPinBtn.style.color = '#fff';
                    pipPinBtn.title = '置顶';
                }
                console.log('画中画窗口已关闭');
            });
            
            console.log('Document PiP窗口已打开');
        } catch (error) {
            console.error('打开Document PiP失败:', error);
            throw error;
        }
    }
    
    // 复制样式到画中画窗口
    function copyStylesToPIPWindow(pipWindow) {
        // 复制所有样式表
        const styles = document.querySelectorAll('style, link[rel="stylesheet"]');
        styles.forEach(style => {
            if (style.tagName === 'STYLE') {
                const newStyle = pipWindow.document.createElement('style');
                newStyle.textContent = style.textContent;
                pipWindow.document.head.appendChild(newStyle);
            } else if (style.tagName === 'LINK') {
                const newLink = pipWindow.document.createElement('link');
                newLink.rel = 'stylesheet';
                newLink.href = style.href;
                pipWindow.document.head.appendChild(newLink);
            }
        });
        
        // 添加基础样式 - 隐藏浏览器默认边框和标题栏
        const baseStyle = pipWindow.document.createElement('style');
        baseStyle.textContent = `
            body {
                margin: 0;
                padding: 0;
                background: linear-gradient(0deg, rgba(25, 25, 30, 0.98) 0%, rgba(120, 120, 120, 0.92) 100%);
                min-height: 100vh;
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                overflow: hidden;
            }
            .pip-window {
                position: fixed !important;
                top: 0 !important;
                left: 0 !important;
                width: 100% !important;
                height: 100% !important;
                display: flex !important;
                border-radius: 0 !important;
                box-shadow: none !important;
                border: none !important;
            }
            /* 隐藏浏览器默认的标题栏区域 */
            .pip-header {
                -webkit-app-region: drag;
                app-region: drag;
            }
            /* 确保内容紧贴边缘 */
            .pip-content {
                padding-top: 10px;
            }
        `;
        pipWindow.document.head.appendChild(baseStyle);
        
        // 尝试移除窗口的默认边框（如果浏览器支持）
        try {
            if (pipWindow.document.documentElement) {
                pipWindow.document.documentElement.style.margin = '0';
                pipWindow.document.documentElement.style.padding = '0';
            }
        } catch (e) {
            console.log('无法修改documentElement样式');
        }
    }
    
    // 初始化画中画窗口内的事件
    function initPIPWindowEvents(pipWindow) {
        const pipContent = pipWindow.document.querySelector('.pip-window');
        if (!pipContent) return;
        
        // 播放控制按钮
        const pipPlayBtn = pipWindow.document.getElementById('pipPlayBtn');
        const pipPrevBtn = pipWindow.document.getElementById('pipPrevBtn');
        const pipNextBtn = pipWindow.document.getElementById('pipNextBtn');
        
        if (pipPlayBtn) {
            pipPlayBtn.addEventListener('click', function() {
                togglePlay();
                updatePIPPlayButton();
            });
        }
        
        if (pipPrevBtn) {
            pipPrevBtn.addEventListener('click', playPrevious);
        }
        
        if (pipNextBtn) {
            pipNextBtn.addEventListener('click', playNext);
        }
        
        // 关闭按钮
        const pipCloseBtn = pipWindow.document.getElementById('pipCloseBtn');
        if (pipCloseBtn) {
            pipCloseBtn.addEventListener('click', function() {
                pipWindow.close();
            });
        }
        
        // 在画中画窗口中启动歌词同步
        startPIPWindowLyricSync(pipWindow);
    }
    
    // 画中画窗口歌词同步
    function startPIPWindowLyricSync(pipWindow) {
        if (!pipWindow || pipWindow.closed) return;
        
        const pipLyricsList = pipWindow.document.getElementById('pipLyricsList');
        if (!pipLyricsList) return;
        
        let animationId = null;
        
        function syncLyrics() {
            if (pipWindow.closed) {
                if (animationId) cancelAnimationFrame(animationId);
                return;
            }
            
            if (playerState.audioElement && playerState.isPlaying) {
                const currentTime = playerState.audioElement.currentTime * 1000;
                updatePIPWindowLyricHighlight(pipWindow, currentTime);
            }
            
            animationId = requestAnimationFrame(syncLyrics);
        }
        
        // 启动同步
        syncLyrics();
        
        // 监听播放状态变化
        const originalTogglePlay = togglePlay;
        togglePlay = function() {
            originalTogglePlay();
            setTimeout(function() {
                if (!playerState.isPlaying && animationId) {
                    cancelAnimationFrame(animationId);
                    animationId = null;
                } else if (playerState.isPlaying && !animationId) {
                    syncLyrics();
                }
            }, 50);
        };
    }
    
    // 更新画中画窗口的歌词高亮
    function updatePIPWindowLyricHighlight(pipWindow, currentTime) {
        if (!pipWindow || pipWindow.closed || pipState.lyrics.length === 0) return;
        
        const currentTimeMs = currentTime;
        
        // 找到当前播放的歌词行
        let currentIndex = -1;
        for (let i = 0; i < pipState.lyrics.length; i++) {
            if (currentTimeMs >= pipState.lyrics[i].time) {
                currentIndex = i;
            } else {
                break;
            }
        }
        
        // 更新画中画窗口中的歌词样式
        const pipLyricsList = pipWindow.document.getElementById('pipLyricsList');
        if (!pipLyricsList) return;
        
        const lines = pipLyricsList.querySelectorAll('.pip-lyric-line');
        lines.forEach((line, index) => {
            line.classList.remove('active');
            const textSpan = line.querySelector('.pip-lyric-text');
            if (textSpan) {
                textSpan.style.setProperty('--progress', '0%');
            }
            
            if (index === currentIndex) {
                line.classList.add('active');
                // 计算进度
                const currentLine = pipState.lyrics[index];
                const nextLine = pipState.lyrics[index + 1];
                const lineStartTime = currentLine.time;
                const lineEndTime = nextLine ? nextLine.time : (currentTimeMs + 5000);
                const lineDuration = lineEndTime - lineStartTime;
                const progress = Math.min(100, Math.max(0, ((currentTimeMs - lineStartTime) / lineDuration) * 100));
                
                if (textSpan) {
                    textSpan.style.setProperty('--progress', progress + '%');
                }
                
                // 滚动到当前行
                line.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        });
    }
    
    // 监听画中画状态变化（兼容性）
    function initPictureInPictureEvents() {
        // Document Picture-in-Picture不需要额外的事件监听
        // 状态在openDocumentPictureInPicture中处理
    }
    
    // 开始拖拽
    function startDragPIP(e) {
        if (pipState.isResizing) return;
        
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        pipState.isDragging = true;
        pipState.dragStartX = e.clientX;
        pipState.dragStartY = e.clientY;
        pipState.windowStartX = pipWindow.offsetLeft;
        pipState.windowStartY = pipWindow.offsetTop;
        
        e.preventDefault();
    }
    
    // 处理拖拽
    function handlePIPDrag(e) {
        if (!pipState.isDragging) return;
        
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        const deltaX = e.clientX - pipState.dragStartX;
        const deltaY = e.clientY - pipState.dragStartY;
        
        let newLeft = pipState.windowStartX + deltaX;
        let newTop = pipState.windowStartY + deltaY;
        
        // 限制在屏幕内
        const windowWidth = window.innerWidth;
        const windowHeight = window.innerHeight;
        const pipWidth = pipWindow.offsetWidth;
        const pipHeight = pipWindow.offsetHeight;
        
        newLeft = Math.max(0, Math.min(windowWidth - pipWidth, newLeft));
        newTop = Math.max(0, Math.min(windowHeight - pipHeight, newTop));
        
        pipWindow.style.left = newLeft + 'px';
        pipWindow.style.top = newTop + 'px';
    }
    
    // 结束拖拽
    function endPIPDrag() {
        pipState.isDragging = false;
    }
    
    // 开始调整大小
    function startResizePIP(e, direction) {
        if (pipState.isDragging) return;
        
        const pipWindow = document.getElementById('pipWindow');
        const pipResizeOverlay = document.getElementById('pipResizeOverlay');
        if (!pipWindow) return;
        
        pipState.isResizing = true;
        pipState.resizeDirection = direction;
        pipState.resizeStartX = e.clientX;
        pipState.resizeStartY = e.clientY;
        pipState.windowStartWidth = pipWindow.offsetWidth;
        pipState.windowStartHeight = pipWindow.offsetHeight;
        pipState.windowStartLeft = pipWindow.offsetLeft;
        pipState.windowStartTop = pipWindow.offsetTop;
        
        // 设置遮罩的鼠标样式
        if (pipResizeOverlay) {
            pipResizeOverlay.classList.add('active');
            const cursorMap = {
                'n': 'ns-resize', 's': 'ns-resize',
                'e': 'ew-resize', 'w': 'ew-resize',
                'nw': 'nwse-resize', 'se': 'nwse-resize',
                'ne': 'nesw-resize', 'sw': 'nesw-resize'
            };
            pipResizeOverlay.style.cursor = cursorMap[direction] || 'default';
        }
        
        e.preventDefault();
        e.stopPropagation();
    }
    
    // 处理调整大小
    function handlePIPResize(e) {
        if (!pipState.isResizing) return;
        
        const pipWindow = document.getElementById('pipWindow');
        if (!pipWindow) return;
        
        const deltaX = e.clientX - pipState.resizeStartX;
        const deltaY = e.clientY - pipState.resizeStartY;
        const direction = pipState.resizeDirection;
        
        let newWidth = pipState.windowStartWidth;
        let newHeight = pipState.windowStartHeight;
        let newLeft = pipState.windowStartLeft;
        let newTop = pipState.windowStartTop;
        
        // 根据调整方向计算新的尺寸和位置
        if (direction.includes('e')) {
            newWidth = pipState.windowStartWidth + deltaX;
        }
        if (direction.includes('w')) {
            newWidth = pipState.windowStartWidth - deltaX;
            newLeft = pipState.windowStartLeft + deltaX;
        }
        if (direction.includes('s')) {
            newHeight = pipState.windowStartHeight + deltaY;
        }
        if (direction.includes('n')) {
            newHeight = pipState.windowStartHeight - deltaY;
            newTop = pipState.windowStartTop + deltaY;
        }
        
        // 限制最小和最大尺寸
        const minWidth = 300;
        const minHeight = 300;
        const maxWidth = 800;
        const maxHeight = 900;
        
        // 确保不小于最小尺寸
        if (newWidth < minWidth) {
            newWidth = minWidth;
            if (direction.includes('w')) {
                newLeft = pipState.windowStartLeft + pipState.windowStartWidth - minWidth;
            }
        }
        if (newHeight < minHeight) {
            newHeight = minHeight;
            if (direction.includes('n')) {
                newTop = pipState.windowStartTop + pipState.windowStartHeight - minHeight;
            }
        }
        
        // 确保不大于最大尺寸
        if (newWidth > maxWidth) {
            newWidth = maxWidth;
            if (direction.includes('w')) {
                newLeft = pipState.windowStartLeft + pipState.windowStartWidth - maxWidth;
            }
        }
        if (newHeight > maxHeight) {
            newHeight = maxHeight;
            if (direction.includes('n')) {
                newTop = pipState.windowStartTop + pipState.windowStartHeight - maxHeight;
            }
        }
        
        // 应用新的尺寸和位置
        pipWindow.style.width = newWidth + 'px';
        pipWindow.style.height = newHeight + 'px';
        pipWindow.style.left = newLeft + 'px';
        pipWindow.style.top = newTop + 'px';
    }
    
    // 结束调整大小
    function endPIPResize() {
        const pipResizeOverlay = document.getElementById('pipResizeOverlay');
        if (pipResizeOverlay) {
            pipResizeOverlay.classList.remove('active');
        }
        pipState.isResizing = false;
    }
    
    // 更新画中画内容
    function updatePIPContent() {
        if (!pipState.isOpen) return;
        
        const pipCoverImg = document.getElementById('pipCoverImg');
        const pipSongName = document.getElementById('pipSongName');
        const pipSongArtist = document.getElementById('pipSongArtist');
        
        if (playerState.currentSong) {
            const song = playerState.currentSong;
            const artists = song.artists || (song.ar && song.ar.map(a => a.name).join(' / ')) || '未知歌手';
            const coverUrl = song.al?.picUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square';
            
            if (pipCoverImg) pipCoverImg.src = coverUrl;
            if (pipSongName) pipSongName.textContent = song.name || '未知歌曲';
            if (pipSongArtist) pipSongArtist.textContent = artists;
        } else {
            if (pipCoverImg) pipCoverImg.src = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square';
            if (pipSongName) pipSongName.textContent = '未播放';
            if (pipSongArtist) pipSongArtist.textContent = '-';
        }
        
        updatePIPPlayButton();
    }
    
    // 更新播放按钮状态
    function updatePIPPlayButton() {
        const pipPlayBtn = document.getElementById('pipPlayBtn');
        if (pipPlayBtn) {
            pipPlayBtn.textContent = playerState.isPlaying ? '⏸' : '▶';
        }
    }
    
    // 加载歌词
    async function loadPIPLyrics() {
        if (!playerState.currentSong) {
            renderPIPLyrics([]);
            return;
        }
        
        try {
            const response = await fetch('http://localhost:3000/lyric?id=' + playerState.currentSong.id);
            const data = await response.json();
            
            if (data.lrc && data.lrc.lyric) {
                pipState.lyrics = parseLyrics(data.lrc.lyric);
                renderPIPLyrics(pipState.lyrics);
            } else {
                pipState.lyrics = [];
                renderPIPLyrics([]);
            }
        } catch (error) {
            console.error('加载歌词失败:', error);
            pipState.lyrics = [];
            renderPIPLyrics([]);
        }
    }
    
    // 解析歌词
    function parseLyrics(lyricText) {
        if (!lyricText) return [];
        
        const lines = lyricText.split('\n');
        const lyrics = [];
        
        const timeRegex = /\[(\d{2}):(\d{2})\.(\d{2,3})\]/;
        
        for (const line of lines) {
            const match = line.match(timeRegex);
            if (match) {
                const minutes = parseInt(match[1]);
                const seconds = parseInt(match[2]);
                const milliseconds = parseInt(match[3].padEnd(3, '0'));
                const time = minutes * 60 * 1000 + seconds * 1000 + milliseconds;
                const text = line.replace(timeRegex, '').trim();
                
                if (text) {
                    lyrics.push({ time, text });
                }
            }
        }
        
        return lyrics.sort((a, b) => a.time - b.time);
    }
    
    // 渲染歌词
    function renderPIPLyrics(lyrics) {
        const pipLyricsList = document.getElementById('pipLyricsList');
        if (!pipLyricsList) return;
        
        if (lyrics.length === 0) {
            pipLyricsList.innerHTML = '<div class="pip-lyric-line"><span class="pip-lyric-text">暂无歌词</span></div>';
            return;
        }
        
        const html = lyrics.map((lyric, index) => {
            const isActive = index === pipState.currentLyricIndex;
            const progress = isActive ? (pipState.currentLyricProgress || 0) : 0;
            return '<div class="pip-lyric-line ' + (isActive ? 'active' : '') + '" data-index="' + index + '" data-time="' + lyric.time + '">' +
                '<span class="pip-lyric-text" style="--progress: ' + progress + '%">' + lyric.text + '</span>' +
                '</div>';
        }).join('');
        
        pipLyricsList.innerHTML = html;
        
        // 为每行歌词添加点击事件
        const lyricLines = pipLyricsList.querySelectorAll('.pip-lyric-line');
        lyricLines.forEach(line => {
            line.addEventListener('click', function() {
                const time = parseInt(this.dataset.time);
                if (!isNaN(time) && playerState.audioElement) {
                    // 跳转到对应时间（毫秒转秒）
                    playerState.audioElement.currentTime = time / 1000;
                    // 如果暂停则自动播放
                    if (!playerState.isPlaying) {
                        togglePlay();
                    }
                }
            });
        });
    }
    
    // 更新歌词高亮和进度
    function updatePIPLyricHighlight(currentTime) {
        if (!pipState.isOpen || pipState.lyrics.length === 0) return;
        
        const currentTimeMs = currentTime;
        
        // 找到当前播放的歌词行
        let currentIndex = -1;
        for (let i = 0; i < pipState.lyrics.length; i++) {
            if (currentTimeMs >= pipState.lyrics[i].time) {
                currentIndex = i;
            } else {
                break;
            }
        }
        
        // 歌词行切换时重新渲染
        if (currentIndex !== pipState.currentLyricIndex) {
            pipState.currentLyricIndex = currentIndex;
            renderPIPLyrics(pipState.lyrics);
            // 滚动到当前行
            const activeLine = document.querySelector('.pip-lyric-line.active');
            if (activeLine) {
                activeLine.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        }
        
        // 更新当前行的进度高亮
        if (currentIndex >= 0 && currentIndex < pipState.lyrics.length) {
            const currentLine = pipState.lyrics[currentIndex];
            const nextLine = pipState.lyrics[currentIndex + 1];
            
            const lineStartTime = currentLine.time;
            const lineEndTime = nextLine ? nextLine.time : (currentTimeMs + 5000);
            const lineDuration = lineEndTime - lineStartTime;
            
            const progress = Math.min(100, Math.max(0, ((currentTimeMs - lineStartTime) / lineDuration) * 100));
            pipState.currentLyricProgress = progress;
            
            // 直接更新CSS变量，不重新渲染DOM
            const activeText = document.querySelector('.pip-lyric-line.active .pip-lyric-text');
            if (activeText) {
                activeText.style.setProperty('--progress', progress + '%');
            }
        }
    }
    
    // 使用 requestAnimationFrame 实现平滑的歌词动画
    let pipLyricAnimationId = null;
    let lastPipLyricUpdateTime = 0;
    
    function startPIPLyricAnimation() {
        if (pipLyricAnimationId) return;
        
        function animate() {
            if (!pipState.isOpen || !playerState.audioElement) {
                pipLyricAnimationId = null;
                return;
            }
            
            const currentTime = playerState.audioElement.currentTime * 1000;
            updatePIPLyricHighlight(currentTime);
            
            pipLyricAnimationId = requestAnimationFrame(animate);
        }
        
        pipLyricAnimationId = requestAnimationFrame(animate);
    }
    
    function stopPIPLyricAnimation() {
        if (pipLyricAnimationId) {
            cancelAnimationFrame(pipLyricAnimationId);
            pipLyricAnimationId = null;
        }
    }
    
    // 在播放器时间更新时同步更新画中画歌词
    const originalUpdateProgress = updateProgress;
    updateProgress = function() {
        originalUpdateProgress();
        
        // 画中画歌词动画由 requestAnimationFrame 处理
        if (playerState.isPlaying && pipState.isOpen && !pipLyricAnimationId) {
            startPIPLyricAnimation();
        }
    };
    
    // 播放状态改变时控制动画
    const originalTogglePlay = togglePlay;
    togglePlay = function() {
        originalTogglePlay();
        
        // 延迟检查播放状态
        setTimeout(function() {
            if (playerState.isPlaying && pipState.isOpen) {
                startPIPLyricAnimation();
            } else {
                stopPIPLyricAnimation();
            }
        }, 50);
    };
    
    // 在歌曲切换时更新画中画内容
    const originalUpdatePlayerUI = updatePlayerUI;
    updatePlayerUI = function() {
        originalUpdatePlayerUI();
        updatePIPContent();
        loadPIPLyrics();
    };
    
    // 页面加载完成后初始化画中画
    window.addEventListener('DOMContentLoaded', initPIP);
    
    // 初始化音质选择器
    window.addEventListener('DOMContentLoaded', initQualitySelector);
    
    // 音质选择器初始化
    function initQualitySelector() {
        const qualityBtn = document.getElementById('qualityBtn');
        const qualityDropdown = document.getElementById('qualityDropdown');
        
        if (!qualityBtn || !qualityDropdown) {
            console.log('音质选择器元素未找到');
            return;
        }
        
        // 点击按钮显示/隐藏下拉菜单
        qualityBtn.addEventListener('click', function(e) {
            e.stopPropagation();
            qualityDropdown.classList.toggle('show');
        });
        
        // 点击选项选择音质
        const qualityOptions = qualityDropdown.querySelectorAll('.quality-option');
        qualityOptions.forEach(option => {
            option.addEventListener('click', function(e) {
                e.stopPropagation();
                
                // 移除所有active类
                qualityOptions.forEach(opt => opt.classList.remove('active'));
                // 添加active类到当前选项
                this.classList.add('active');
                
                const quality = this.dataset.quality;
                const qualityText = this.textContent;
                
                console.log('选择音质:', quality, qualityText);
                
                // 这里可以添加切换音质的逻辑
                // 例如：重新加载当前歌曲的不同音质版本
                switchQuality(quality);
                
                // 隐藏下拉菜单
                qualityDropdown.classList.remove('show');
            });
        });
        
        // 点击其他地方关闭下拉菜单
        document.addEventListener('click', function() {
            qualityDropdown.classList.remove('show');
        });
        
        console.log('音质选择器初始化完成');
    }
    
    // 切换音质
    function switchQuality(quality) {
        // 保存当前选择的音质
        localStorage.setItem('preferred_quality', quality);
        
        // 如果正在播放，可以在这里重新加载歌曲的不同音质版本
        if (playerState.currentSong) {
            console.log('切换音质为:', quality, '当前歌曲:', playerState.currentSong.name);
            // 实际切换音质的逻辑需要根据API支持来实现
            // 例如：重新获取歌曲URL并切换
        }
    }


