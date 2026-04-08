// 用户状态管理模块
if (typeof UserStatusManager === 'undefined') {
    
    // 清洗Cookie字符串，移除浏览器指令和杂质
    function cleanCookieForStatus(rawCookie) {
        if (!rawCookie) return "";
        
        // 先将双分号替换为单分号，统一分隔符
        let normalizedCookie = rawCookie.replace(/;;/g, ';');
        
        const parts = normalizedCookie.split(/[;]\s*/);
        const essentialCookiesMap = new Map();
        
        parts.forEach(part => {
            if (part.includes('=')) {
                const [key, ...value] = part.split('=');
                const k = key.trim();
                const v = value.join('=').trim();
                
                // 跳过浏览器指令属性
                if (['Max-Age', 'Expires', 'Path', 'Domain', 'Secure', 'HttpOnly', 'SameSite'].includes(k)) {
                    return;
                }
                
                if (['MUSIC_U', 'MUSIC_A_T', 'MUSIC_R_T', 'MUSIC_R_U', '__csrf', '__remember_me'].includes(k) && v) {
                    if (essentialCookiesMap.has(k) && v.length < essentialCookiesMap.get(k).length) {
                        return;
                    }
                    essentialCookiesMap.set(k, v);
                }
            }
        });
        
        const res = [];
        essentialCookiesMap.forEach((v, k) => res.push(`${k}=${v}`));
        
        return res.join('; ');
    }
    
    class UserStatusManager {
        constructor() {
            this.currentUser = null;
            this.isLoggedIn = false;
            this.init();
        }

        init() {
            this.loadUserFromStorage();
            this.updateNavigationBar();
            this.setupAutoRefresh();
        }

        // 从本地存储加载用户信息
        loadUserFromStorage() {
            console.log('=== 开始从本地存储加载用户信息 ===');
            try {
                const userInfo = localStorage.getItem('netease_user_info');
                const cookie = localStorage.getItem('netease_cookie');
                const userId = localStorage.getItem('netease_user_id');
                
                console.log('localStorage中的原始数据:');
                console.log('  netease_user_info:', userInfo);
                console.log('  netease_cookie:', cookie ? '存在(长度:' + cookie.length + ')' : '不存在');
                console.log('  netease_user_id:', userId);
                
                if (userInfo && userInfo.trim() !== '') {
                    this.currentUser = JSON.parse(userInfo);
                    this.isLoggedIn = true;
                    console.log('✓ 成功从本地存储加载用户信息:');
                    console.log('  用户昵称:', this.currentUser.nickname);
                    console.log('  用户ID:', this.currentUser.userId || this.currentUser.id || this.currentUser.uid);
                    console.log('  isLoggedIn:', this.isLoggedIn);
                } else if (userId && !cookie) {
                    console.log('>>> localStorage中有userId但没有cookie，尝试从Redis恢复...');
                    this.restoreFromRedis(userId);
                } else {
                    console.log('✗ localStorage中没有用户信息或为空');
                    this.currentUser = null;
                    this.isLoggedIn = false;
                    console.log('  已重置isLoggedIn为false');
                }
            } catch (error) {
                console.error('✗ 加载用户信息失败:', error);
                this.clearUserData();
            }
            console.log('=== 加载用户信息完成，最终isLoggedIn状态:', this.isLoggedIn, '===');
        }
        
        async restoreFromRedis(userId) {
            try {
                console.log('>>> 正在从Redis恢复登录状态, userId:', userId);
                const response = await fetch(`/api/netease/login/status?userId=${userId}&timestamp=${Date.now()}`);
                const result = await response.json();
                
                console.log('Redis恢复结果:', result);
                
                if (result.code === 200 && result.data) {
                    const innerData = result.data.data || result.data;
                    const profile = innerData.profile;
                    
                    if (profile) {
                        this.currentUser = profile;
                        this.isLoggedIn = true;
                        localStorage.setItem('netease_user_info', JSON.stringify(profile));
                        console.log('✓ 从Redis恢复登录成功:', profile.nickname);
                        this.updateNavigationBar();
                    } else {
                        console.log('✗ Redis中没有找到用户数据');
                        this.clearUserData();
                    }
                } else {
                    console.log('✗ Redis恢复失败');
                    this.clearUserData();
                }
            } catch (error) {
                console.error('从Redis恢复登录状态失败:', error);
                this.clearUserData();
            }
        }

        // 保存用户信息到本地存储
        saveUserToStorage(userInfo, cookie) {
            console.log('=== 开始保存用户信息到本地存储 ===');
            console.log('传入的用户信息:', userInfo);
            console.log('传入的cookie:', cookie);
            try {
                const userInfoStr = JSON.stringify(userInfo);
                
                // 清洗cookie，移除浏览器指令和杂质
                let processedCookie = cookie;
                if (cookie) {
                    // 如果cookie是一个对象，转换为字符串
                    if (typeof cookie === 'object') {
                        processedCookie = cookie.cookie || cookie.toString();
                    }
                    // 清洗cookie
                    processedCookie = cleanCookieForStatus(processedCookie);
                    console.log('✓ 清洗后的cookie:', processedCookie.substring(0, 100) + '...');
                }
                
                localStorage.setItem('netease_user_info', userInfoStr);
                localStorage.setItem('netease_cookie', processedCookie);
                this.currentUser = userInfo;
                this.isLoggedIn = true;
                console.log('✓ 成功保存用户信息到本地存储');
                console.log('  用户昵称:', userInfo.nickname);
                console.log('  用户ID:', userInfo.userId || userInfo.id || userInfo.uid);
                console.log('  isLoggedIn:', this.isLoggedIn);
                console.log('  保存的cookie长度:', processedCookie ? processedCookie.length : 0);
                
                // 验证保存是否成功
                const savedUserInfo = localStorage.getItem('netease_user_info');
                const savedCookie = localStorage.getItem('netease_cookie');
                console.log('验证保存结果:');
                console.log('  保存的userInfo:', savedUserInfo ? '存在' : '不存在');
                console.log('  保存的cookie:', savedCookie ? '存在' : '不存在');
            } catch (error) {
                console.error('✗ 保存用户信息失败:', error);
            }
            console.log('=== 保存用户信息完成 ===');
        }

        // 清除用户数据
        clearUserData() {
            localStorage.removeItem('netease_user_info');
            localStorage.removeItem('netease_cookie');
            this.currentUser = null;
            this.isLoggedIn = false;
            console.log('用户数据已清除');
        }

        // 检查登录状态
        async checkLoginStatus() {
            try {
                const response = await fetch('/api/netease/login/status');
                const result = await response.json();
                
                console.log('检查登录状态API响应:', JSON.stringify(result, null, 2));
                
                // 处理不同的数据结构
                let profile = null;
                let account = null;
                let cookie = null;
                
                if (result.code === 200 && result.data) {
                    // 情况1: result.data.profile (手机号登录)
                    if (result.data.profile) {
                        profile = result.data.profile;
                        cookie = result.data.cookie;
                        console.log('从result.data.profile获取用户信息（手机登录）');
                    }
                    // 情况2: result.data.data.profile (邮箱登录)
                    else if (result.data.data && result.data.data.profile) {
                        profile = result.data.data.profile;
                        cookie = result.data.data.cookie;
                        console.log('从result.data.data.profile获取用户信息（邮箱登录）');
                    }
                    // 情况3: result.data.data.account (邮箱登录备用方案)
                    else if (result.data.data && result.data.data.account) {
                        account = result.data.data.account;
                        cookie = result.data.data.cookie;
                        console.log('从result.data.data.account获取用户信息（邮箱登录）');
                    }
                    // 情况4: result.data.account (手机登录备用方案)
                    else if (result.data.account) {
                        account = result.data.account;
                        cookie = result.data.cookie;
                        console.log('从result.data.account获取用户信息（手机登录）');
                    }
                    // 情况5: 如果profile为null，但account存在，构建用户信息
                    else if (result.data.profile === null && result.data.account) {
                        console.log('⚠ profile为null，但account存在，构建用户信息');
                        account = result.data.account;
                        cookie = result.data.cookie;
                    }
                    // 情况6: 如果profile为null，但account存在，构建用户信息
                    else if (result.data.profile === null && result.data.account) {
                        console.log('profile为null，但account存在，构建用户信息');
                        account = result.data.account;
                        cookie = result.data.cookie;
                    }
                }
                
                if (profile || account) {
                    // 用户已登录
                    const userData = profile || account;
                    this.currentUser = userData;
                    this.isLoggedIn = true;
                    this.saveUserToStorage(this.currentUser, cookie || '');
                    console.log('✓ 用户已登录，昵称:', userData.nickname);
                    return true;
                } else {
                    // 用户未登录
                    this.clearUserData();
                    console.log('✗ 用户未登录');
                    return false;
                }
            } catch (error) {
                console.error('检查登录状态失败:', error);
                return false;
            }
        }

        // 更新导航栏显示
        updateNavigationBar() {
            const userActions = document.querySelector('.user-actions');
            if (!userActions) return;

            if (this.isLoggedIn && this.currentUser) {
                // 显示已登录状态
                userActions.innerHTML = this.createLoggedInHTML();
                this.setupUserDropdown();
            } else {
                // 显示未登录状态
                userActions.innerHTML = this.createLoggedOutHTML();
            }
        }

        // 创建已登录状态的HTML
        createLoggedInHTML() {
            // 优先使用nickname，如果没有则使用userName，最后使用默认值
            const nickname = this.currentUser.nickname || this.currentUser.userName || '用户';
            
            // 网易云音乐API返回的头像URL格式，需要处理
            let avatarUrl = 'https://picsum.photos/40/40?random=1'; // 默认头像
            
            if (this.currentUser.avatarUrl) {
                avatarUrl = this.currentUser.avatarUrl;
            } else if (this.currentUser.avatarImgIdStr) {
                // 网易云音乐头像格式：https://p3.music.126.net/{avatarImgIdStr}/{avatarImgIdStr}.jpg
                avatarUrl = `https://p3.music.126.net/${this.currentUser.avatarImgIdStr}/${this.currentUser.avatarImgIdStr}.jpg`;
            } else if (this.currentUser.avatarImgId) {
                avatarUrl = `https://p3.music.126.net/${this.currentUser.avatarImgId}/${this.currentUser.avatarImgId}.jpg`;
            }
            
            return `
                <div class="user-profile">
                    <div class="user-avatar">
                        <img src="${avatarUrl}" alt="${nickname}" onerror="this.src='https://picsum.photos/40/40?random=1'">
                    </div>
                    <div class="user-info">
                        <span class="user-name">${nickname}</span>
                        <div class="user-dropdown">
                            <a href="#" class="dropdown-item" onclick="userStatusManager.viewProfile()">个人中心</a>
                            <a href="#" class="dropdown-item" onclick="userStatusManager.logout()">退出登录</a>
                        </div>
                    </div>
                </div>
            `;
        }

        // 创建未登录状态的HTML
        createLoggedOutHTML() {
            return `
                <a href="login.jsp" class="login-btn">登录</a>
                <a href="register.jsp" class="register-btn">注册</a>
            `;
        }

        // 设置用户下拉菜单
        setupUserDropdown() {
            const userInfo = document.querySelector('.user-info');
            const dropdown = document.querySelector('.user-dropdown');
            
            if (userInfo && dropdown) {
                userInfo.addEventListener('click', (e) => {
                    e.stopPropagation();
                    dropdown.style.display = dropdown.style.display === 'block' ? 'none' : 'block';
                });

                // 点击其他地方关闭下拉菜单
                document.addEventListener('click', () => {
                    dropdown.style.display = 'none';
                });
            }
        }

        // 查看个人中心
        viewProfile() {
            if (this.currentUser && (this.currentUser.userId || this.currentUser.id || this.currentUser.uid)) {
                window.location.href = 'profile.jsp';
            } else {
                alert('请先登录！');
                window.location.href = 'login.jsp';
            }
        }

        // 退出登录
        async logout() {
            try {
                const userId = localStorage.getItem('netease_user_id');
                let url = '/api/netease/logout';
                if (userId) {
                    url += `?userId=${userId}`;
                }
                
                const response = await fetch(url);
                const result = await response.json();
                
                if (result.code === 200) {
                    this.clearUserData();
                    localStorage.removeItem('netease_user_id');
                    this.updateNavigationBar();
                    alert('退出登录成功！');
                    
                    // 如果当前在登录页面，跳转到首页
                    if (window.location.pathname.includes('login.jsp') || 
                        window.location.pathname.includes('register.jsp')) {
                        window.location.href = 'index.jsp';
                    }
                } else {
                    alert('退出登录失败: ' + result.message);
                }
            } catch (error) {
                console.error('退出登录失败:', error);
                alert('退出登录失败，请检查网络连接');
            }
        }

        // 设置自动刷新登录状态
        setupAutoRefresh() {
            // 每5分钟检查一次登录状态
            setInterval(() => {
                if (this.isLoggedIn) {
                    this.checkLoginStatus();
                }
            }, 5 * 60 * 1000);
        }

        // 重试获取完整的用户profile
        async retryGetProfile() {
            const maxRetries = 10;
            const retryDelay = 3000; // 3秒
            
            for (let i = 0; i < maxRetries; i++) {
                try {
                    console.log(`尝试获取完整profile (${i + 1}/${maxRetries})...`);
                    
                    const response = await fetch('/api/netease/login/status');
                    const result = await response.json();
                    
                    console.log('登录状态API响应:', JSON.stringify(result, null, 2));
                    
                    // 处理不同的数据结构
                    let profile = null;
                    let account = null;
                    let cookie = null;
                    
                    // 尝试从不同的路径获取profile信息
                    if (result.data) {
                        // 情况1: result.data.profile (手机号登录)
                        if (result.data.profile) {
                            profile = result.data.profile;
                            cookie = result.data.cookie;
                            console.log('从result.data.profile获取用户信息（手机登录）');
                        }
                        // 情况2: result.data.data.profile (邮箱登录)
                        else if (result.data.data && result.data.data.profile) {
                            profile = result.data.data.profile;
                            cookie = result.data.data.cookie;
                            console.log('从result.data.data.profile获取用户信息（邮箱登录）');
                        }
                        // 情况3: result.data.data.account (邮箱登录备用方案)
                        else if (result.data.data && result.data.data.account) {
                            account = result.data.data.account;
                            cookie = result.data.data.cookie;
                            console.log('从result.data.data.account获取用户信息（邮箱登录）');
                        }
                        // 情况4: result.data.account (手机登录备用方案)
                        else if (result.data.account) {
                            account = result.data.account;
                            cookie = result.data.cookie;
                            console.log('从result.data.account获取用户信息（手机登录）');
                        }
                        // 情况5: 检查是否有匿名用户标记
                        else if (result.data.data && result.data.data.profile && 
                                 result.data.data.profile.anonimousUser === true) {
                            console.log('⚠ 检测到匿名用户，跳过保存');
                            continue;
                        }
                        // 情况6: 如果profile为null，但account存在，构建用户信息
                        else if (result.data.profile === null && result.data.account) {
                            console.log('⚠ profile为null，但account存在，构建用户信息');
                            account = result.data.account;
                            cookie = result.data.cookie;
                        }
                    }
                    
                    // 如果获取到profile或account信息
                    if (profile || account) {
                        console.log('✓ 获取到用户信息，更新用户信息');
                        
                        // 优先使用profile，如果没有profile则使用account
                        const newUserData = profile || account;
                        const finalCookie = cookie || localStorage.getItem('netease_cookie');
                        
                        // 确保用户ID正确设置
                        if (newUserData) {
                            newUserData.userId = newUserData.userId || newUserData.id || this.currentUser?.userId;
                            newUserData.id = newUserData.id || this.currentUser?.id;
                            
                            // 如果profile没有昵称，尝试从account获取
                            if (!newUserData.nickname && account) {
                                newUserData.nickname = account.nickname;
                            }
                            
                            // 更新用户信息
                            this.saveUserToStorage(newUserData, finalCookie);
                            this.updateNavigationBar();
                            
                            console.log('✓ 用户信息已更新');
                            console.log('  昵称:', newUserData.nickname);
                            console.log('  用户ID:', newUserData.userId || newUserData.id);
                            break;
                        }
                    } else {
                        console.log(`⚠ 用户信息仍为null，等待后重试 (${i + 1}/${maxRetries})`);
                        console.log('  当前响应结构:', JSON.stringify(result, null, 2));
                        await new Promise(resolve => setTimeout(resolve, retryDelay));
                    }
                } catch (error) {
                    console.error('获取profile失败:', error);
                    await new Promise(resolve => setTimeout(resolve, retryDelay));
                }
            }
        }

        // 获取当前用户信息
        getCurrentUser() {
            return this.currentUser;
        }

        // 检查是否已登录
        isUserLoggedIn() {
            return this.isLoggedIn;
        }

        // 调试函数：检查localStorage状态
        debugLocalStorage() {
            console.log('=== localStorage调试信息 ===');
            const userInfo = localStorage.getItem('netease_user_info');
            const cookie = localStorage.getItem('netease_cookie');
            console.log('netease_user_info存在:', !!userInfo);
            console.log('netease_user_info内容:', userInfo);
            console.log('netease_cookie存在:', !!cookie);
            console.log('netease_cookie内容:', cookie);
            console.log('currentUser:', this.currentUser);
            console.log('isLoggedIn:', this.isLoggedIn);
            console.log('=== localStorage调试信息结束 ===');
        }
    }

    // 创建全局用户状态管理器实例
    if (typeof window.userStatusManager === 'undefined') {
        console.log('=== 创建全局userStatusManager实例 ===');
        window.userStatusManager = new UserStatusManager();
    } else {
        console.log('=== userStatusManager已存在，跳过创建 ===');
    }
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    console.log('=== DOMContentLoaded事件触发 ===');
    console.log('检查userStatusManager状态:', !!window.userStatusManager);
    
    // 如果用户状态管理器已存在，重新初始化
    if (window.userStatusManager) {
        console.log('✓ userStatusManager存在，执行初始化');
        // 尝试从本地存储加载用户信息
        window.userStatusManager.loadUserFromStorage();
        // 更新导航栏显示
        window.userStatusManager.updateNavigationBar();
    } else {
        console.log('✗ userStatusManager不存在，等待脚本加载');
    }
});