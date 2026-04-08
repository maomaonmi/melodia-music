// 个人中心功能模块

// 清洗Cookie字符串，移除浏览器指令和杂质
function cleanCookie(rawCookie) {
    if (!rawCookie) return "";
    
    const parts = rawCookie.split(/[;]\s*/);
    const essentialCookiesMap = new Map();
    
    parts.forEach(part => {
        if (part.includes('=')) {
            const [key, ...value] = part.split('=');
            const trimmedKey = key.trim();
            const trimmedValue = value.join('=').trim();
            
            // 跳过Max-Age、Expires、Path等浏览器指令
            if (['Max-Age', 'Expires', 'Path', 'Domain', 'Secure', 'HttpOnly', 'SameSite'].includes(trimmedKey)) {
                return;
            }
            
            // 保留所有必要的cookie字段，与后端extractEssentialCookie保持一致
            // 使用Map去重，每个字段只保留最后一个值
            if ((trimmedKey === 'MUSIC_R_T' || trimmedKey === 'MUSIC_A_T' || 
                 trimmedKey === 'MUSIC_U' || trimmedKey === 'MUSIC_R_U' || trimmedKey === '__csrf') && trimmedValue) {
                essentialCookiesMap.set(trimmedKey, trimmedValue);
            }
        }
    });
    
    console.log('cleanCookie - Map中的键值对:');
    essentialCookiesMap.forEach((value, key) => {
        console.log(`  ${key}: ${value.substring(0, 50)}${value.length > 50 ? '...' : ''}`);
    });
    
    // 将Map转换为字符串
    const essentialCookies = [];
    essentialCookiesMap.forEach((value, key) => {
        essentialCookies.push(`${key}=${value}`);
    });
    
    // 返回所有必要的cookie字段
    return essentialCookies.join('; ');
}

class ProfileManager {
    constructor() {
        this.currentUser = null;
        this.userDetails = null;
        this.userLevel = null;
        this.userSubcount = null;
        this.init();
    }

    init() {
        console.log('=== 开始初始化个人中心 ===');
        
        // 检查用户状态管理器是否存在
        console.log('检查userStatusManager状态:');
        console.log('  window.userStatusManager存在:', !!window.userStatusManager);
        console.log('  UserStatusManager类存在:', typeof UserStatusManager !== 'undefined');
        
        if (!window.userStatusManager) {
            console.error('✗ 用户状态管理器未初始化');
            this.showLoginPrompt();
            return;
        }

        console.log('✓ userStatusManager存在');
        console.log('  当前isLoggedIn状态:', window.userStatusManager.isLoggedIn);
        console.log('  当前currentUser:', window.userStatusManager.currentUser);

        // 尝试从本地存储加载用户信息，即使isLoggedIn为false
        console.log('尝试从本地存储加载用户信息');
        window.userStatusManager.loadUserFromStorage();
        
        // 重新检查用户是否登录
        console.log('重新检查登录状态:');
        console.log('  加载后的isLoggedIn:', window.userStatusManager.isLoggedIn);
        console.log('  加载后的currentUser:', window.userStatusManager.currentUser);
        
        if (!window.userStatusManager.isLoggedIn) {
            console.log('✗ 用户未登录，显示登录提示');
            this.showLoginPrompt();
            return;
        }

        this.currentUser = window.userStatusManager.currentUser;
        console.log('✓ 用户已登录');
        console.log('  用户昵称:', this.currentUser.nickname);
        console.log('  用户ID:', this.currentUser.userId || this.currentUser.id || this.currentUser.uid);
        
        if (!this.currentUser) {
            console.log('⚠ 用户信息为空，尝试通过登录状态接口获取');
            try {
                // 尝试通过登录状态接口获取用户信息
                fetch('/api/netease/login/status')
                    .then(response => response.json())
                    .then(statusResult => {
                        console.log('登录状态接口返回结果:', JSON.stringify(statusResult, null, 2));
                        
                        if (statusResult.code === 200 && statusResult.data && statusResult.data.profile) {
                            // 更新用户信息
                            window.userStatusManager.saveUserToStorage(statusResult.data.profile, statusResult.data.cookie || '');
                            // 重新初始化个人中心
                            console.log('✓ 从登录状态接口获取到用户信息，重新初始化');
                            this.init();
                        } else {
                            console.log('✗ 登录状态接口返回失败，显示登录提示');
                            this.showLoginPrompt();
                        }
                    })
                    .catch(error => {
                        console.error('✗ 获取登录状态失败:', error);
                        this.showLoginPrompt();
                    });
            } catch (error) {
                console.error('✗ 获取登录状态失败:', error);
                this.showLoginPrompt();
            }
            return;
        }

        // 更新导航栏显示
        console.log('更新导航栏显示');
        window.userStatusManager.updateNavigationBar();

        console.log('开始加载用户数据');
        this.loadProfileData();
        this.setupEventListeners();
        
        console.log('=== 个人中心初始化完成 ===');
    }

    showLoginPrompt() {
        // 创建友好的登录提示界面
        const profileContent = document.querySelector('.profile-content');
        if (profileContent) {
            profileContent.innerHTML = `
                <div style="text-align: center; padding: 80px 20px; color: #666;">
                    <div style="font-size: 48px; margin-bottom: 16px;">🔐</div>
                    <h2 style="margin-bottom: 16px; color: #333;">请先登录</h2>
                    <p style="margin-bottom: 24px;">登录后即可查看个人中心信息</p>
                    <div style="display: flex; gap: 16px; justify-content: center;">
                        <a href="login.jsp" class="login-btn" style="padding: 12px 24px; background: #1890ff; color: white; text-decoration: none; border-radius: 6px;">立即登录</a>
                        <a href="index.jsp" class="home-btn" style="padding: 12px 24px; background: #f0f0f0; color: #666; text-decoration: none; border-radius: 6px;">返回首页</a>
                    </div>
                </div>
            `;
        } else {
            alert('请先登录！');
            window.location.href = 'login.jsp';
        }
    }

    setupEventListeners() {
        // 标签页切换事件
        document.querySelectorAll('.tab-button').forEach(button => {
            button.addEventListener('click', (e) => {
                const buttonText = e.target.textContent.trim();
                const tabMap = {
                    '个人资料': 'profile',
                    '动态': 'events',
                    '历史评论': 'comments',
                    '关注': 'follows',
                    '粉丝': 'followers',
                    '收藏歌手': 'artists',
                    '消息中心': 'messages'
                };
                const tabName = tabMap[buttonText] || 'profile';
                this.switchTab(tabName);
            });
        });
    }

    switchTab(tabName) {
        const tabNames = {
            'profile': '个人资料',
            'events': '动态',
            'comments': '历史评论',
            'follows': '关注',
            'followers': '粉丝',
            'artists': '收藏歌手',
            'messages': '消息中心'
        };

        // 更新按钮状态
        document.querySelectorAll('.tab-button').forEach(button => {
            button.classList.remove('active');
        });
        
        document.querySelectorAll('.tab-content').forEach(content => {
            content.classList.remove('active');
        });

        // 激活选中的标签页
        const activeButton = Array.from(document.querySelectorAll('.tab-button'))
            .find(button => button.textContent === tabNames[tabName]);
        
        if (activeButton) {
            activeButton.classList.add('active');
        }

        const activeContent = document.getElementById(`${tabName}-tab`);
        if (activeContent) {
            activeContent.classList.add('active');
        }

        // 加载对应标签页的数据
        switch (tabName) {
            case 'profile':
                this.loadProfileData();
                break;
            case 'events':
                this.loadUserEvents();
                break;
            case 'comments':
                this.loadUserComments();
                break;
            case 'follows':
                this.loadUserFollows();
                break;
            case 'followers':
                this.loadUserFollowers();
                break;
            case 'artists':
                this.loadSubscribedArtists();
                break;
            case 'messages':
                this.loadMessages();
                break;
        }
    }

    // 加载个人资料数据
    async loadProfileData() {
        console.log('开始加载个人资料数据');
        try {
            // 重新加载用户详情数据
            await this.loadUserDetail();
            
            // 更新个人资料UI
            this.updateProfileUI();
            
            // 加载播放记录
            await this.loadPlayRecord('all');
            
            // 加载听歌足迹数据
            await this.loadListeningData();
            
            console.log('个人资料数据加载完成');
        } catch (error) {
            console.error('加载个人资料数据失败:', error);
            this.showError('加载个人资料失败，请刷新页面重试');
        }
    }

    async loadUserData() {
        try {
            // 并行加载所有用户数据
            await Promise.all([
                this.loadUserDetail(),
                this.loadUserAccount(),
                this.loadUserSubcount(),
                this.loadUserLevel()
            ]);
            
            this.updateProfileUI();
        } catch (error) {
            console.error('加载用户数据失败:', error);
            this.showError('加载用户数据失败，请刷新页面重试');
        }
    }

    async loadUserDetail() {
        if (!this.currentUser) {
            console.warn('用户信息为空，跳过加载用户详情');
            return;
        }

        // 尝试从不同位置获取用户ID
        let userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid || this.currentUser.account?.id || this.currentUser.account?.userId;
        
        // 如果没有获取到用户ID，尝试通过登录状态接口获取
        if (!userId) {
            console.log('尝试通过登录状态接口获取用户信息');
            try {
                const response = await fetch('/api/netease/login/status');
                const statusResult = await response.json();
                
                console.log('登录状态接口返回结果:', statusResult);
                
                if (statusResult.code === 200 && statusResult.data && statusResult.data.profile) {
                    // 更新当前用户信息
                    this.currentUser = statusResult.data.profile;
                    // 更新用户状态管理器中的用户信息
                    if (window.userStatusManager) {
                        window.userStatusManager.saveUserToStorage(this.currentUser, statusResult.data.cookie || '');
                    }
                    // 重新尝试获取用户ID
                    userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid;
                    console.log('从登录状态接口获取到的用户信息:', this.currentUser);
                }
            } catch (error) {
                console.error('获取登录状态失败:', error);
            }
        }
        
        if (!userId) {
            console.warn('无法获取用户ID，跳过加载用户详情');
            console.log('当前用户信息:', this.currentUser);
            return;
        }

        try {
            // 从localStorage获取cookie
            const rawCookie = localStorage.getItem('netease_cookie');
            
            if (!rawCookie) {
                console.log('未找到cookie，跳过加载用户详情');
                return;
            }
            
            // 清洗cookie
            const cleanedCookie = cleanCookie(rawCookie);
            console.log('使用清洗后的cookie获取用户详情');
            
            // 构建请求URL
            const url = `/api/netease/user/detail?uid=${userId}&cookie=${encodeURIComponent(cleanedCookie)}&timestamp=${Date.now()}`;
            
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('获取用户详情结果:', result);
            
            if (result.code === 200) {
                // 网易云 API 返回的数据结构是扁平的，data 对象直接包含用户信息字段
                // 而不是嵌套在 data.profile 中
                const realProfile = result.data;
                
                if (realProfile && (realProfile.nickname || realProfile.userId || realProfile.id)) {
                    console.log("✓ 正在用真实资料覆盖本地缓存:", realProfile.nickname);
                    
                    // 2. 更新本地存储
                    localStorage.setItem('netease_user_info', JSON.stringify(realProfile));
                    
                    // 3. 同步到全局管理器并刷新 UI
                    if (window.userStatusManager) {
                        window.userStatusManager.currentUser = realProfile;
                        window.userStatusManager.updateNavigationBar();
                    }
                    
                    // 4. 更新当前用户对象并渲染页面
                    this.currentUser = realProfile;
                    this.userDetails = result.data;
                    console.log('✓ 成功获取用户详情');
                } else {
                    this.userDetails = result.data;
                    console.log('✓ 成功获取用户详情，但没有有效的 profile 数据');
                }
            } else if (result.code === 404) {
                console.warn('⚠ 用户社交资料不存在（404），使用已有用户信息');
                // 404说明社交资料不存在，但用户已登录，使用已有的用户信息
                this.userDetails = {
                    profile: this.currentUser
                };
                console.log('✓ 使用已有用户信息作为详情');
            } else {
                console.warn('获取用户详情失败:', result.message);
                // 其他错误也使用已有用户信息
                this.userDetails = {
                    profile: this.currentUser
                };
                console.log('✓ 使用已有用户信息作为详情（fallback）');
            }
        } catch (error) {
            console.error('加载用户详情失败:', error);
            // 发生异常时，使用已有用户信息
            this.userDetails = {
                profile: this.currentUser
            };
            console.log('✓ 使用已有用户信息作为详情（异常fallback）');
        }
    }

    async loadUserAccount() {
        try {
            const response = await fetch('/api/netease/user/account');
            const result = await response.json();
            
            if (result.code === 200) {
                // 合并账户信息到当前用户数据
                if (result.data.profile) {
                    this.currentUser = { ...this.currentUser, ...result.data.profile };
                }
            } else {
                console.warn('获取账户信息失败:', result.message);
            }
        } catch (error) {
            console.error('加载账户信息失败:', error);
        }
    }

    async loadUserSubcount() {
        try {
            const response = await fetch('/api/netease/user/subcount');
            const result = await response.json();
            
            if (result.code === 200) {
                this.userSubcount = result.data;
            } else {
                console.warn('获取用户统计信息失败:', result.message);
            }
        } catch (error) {
            console.error('加载用户统计信息失败:', error);
        }
    }

    async loadUserLevel() {
        try {
            const response = await fetch('/api/netease/user/level');
            const result = await response.json();
            
            if (result.code === 200) {
                this.userLevel = result.data;
            } else {
                console.warn('获取用户等级信息失败:', result.message);
            }
        } catch (error) {
            console.error('加载用户等级信息失败:', error);
        }
    }

    updateProfileUI() {
        // 更新头像
        const avatar = document.getElementById('user-avatar');
        if (this.currentUser.avatarUrl) {
            avatar.src = this.currentUser.avatarUrl;
        } else if (this.currentUser.avatarImgIdStr) {
            avatar.src = `https://p3.music.126.net/${this.currentUser.avatarImgIdStr}/${this.currentUser.avatarImgIdStr}.jpg`;
        }

        // 更新昵称
        const nickname = document.getElementById('user-nickname');
        if (this.currentUser.nickname) {
            nickname.textContent = this.currentUser.nickname;
        }

        // 更新等级
        const level = document.getElementById('user-level');
        if (this.userLevel) {
            level.textContent = `Lv.${this.userLevel.level || 0}`;
        }

        // 更新统计数据
        this.updateStats();
        
        // 更新详细信息
        this.updateUserDetails();
    }

    updateStats() {
        // 播放次数
        const playCount = document.getElementById('play-count');
        if (this.userLevel && this.userLevel.listenSongs) {
            playCount.textContent = this.formatNumber(this.userLevel.listenSongs);
        }

        // 关注数
        const followCount = document.getElementById('follow-count');
        if (this.userSubcount) {
            followCount.textContent = this.formatNumber(this.userSubcount.followCount || 0);
        }

        // 粉丝数
        const fansCount = document.getElementById('fans-count');
        if (this.userDetails && this.userDetails.profile) {
            fansCount.textContent = this.formatNumber(this.userDetails.profile.followeds || 0);
        }

        // 动态数
        const eventCount = document.getElementById('event-count');
        if (this.userSubcount) {
            eventCount.textContent = this.formatNumber(this.userSubcount.eventCount || 0);
        }

        // 歌单数
        const playlistCount = document.getElementById('playlist-count');
        if (this.userSubcount) {
            playlistCount.textContent = this.formatNumber(this.userSubcount.playlistCount || 0);
        }

        // 收藏专辑数
        const albumCount = document.getElementById('album-count');
        if (this.userSubcount) {
            albumCount.textContent = this.formatNumber(this.userSubcount.albumCount || 0);
        }

        // 收藏MV数
        const mvCount = document.getElementById('mv-count');
        if (this.userSubcount) {
            mvCount.textContent = this.formatNumber(this.userSubcount.mvCount || 0);
        }

        // 收藏DJ数
        const djCount = document.getElementById('dj-count');
        if (this.userSubcount) {
            djCount.textContent = this.formatNumber(this.userSubcount.djRadioCount || 0);
        }
    }

    updateUserDetails() {
        const detailsContainer = document.getElementById('user-details');
        if (!detailsContainer) return;

        let detailsHTML = '<h3 style="margin-bottom: 16px; color: #333;">详细信息</h3>';
        
        if (this.userDetails && this.userDetails.profile) {
            const profile = this.userDetails.profile;
            
            detailsHTML += `
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 16px;">
                    <div class="detail-item">
                        <label>性别:</label>
                        <span>${this.getGenderText(profile.gender)}</span>
                    </div>
                    <div class="detail-item">
                        <label>生日:</label>
                        <span>${profile.birthday ? this.formatDate(profile.birthday) : '未设置'}</span>
                    </div>
                    <div class="detail-item">
                        <label>地区:</label>
                        <span>${profile.city ? `${profile.province} ${profile.city}` : '未设置'}</span>
                    </div>
                    <div class="detail-item">
                        <label>签名:</label>
                        <span>${profile.signature || '这个人很懒，什么都没有写'}</span>
                    </div>
                </div>
            `;
        } else {
            detailsHTML += '<p style="color: #999; text-align: center;">无法获取详细信息</p>';
        }

        detailsContainer.innerHTML = detailsHTML;
    }

    async loadMessages() {
        const messagesList = document.getElementById('messages-list');
        if (!messagesList) return;

        messagesList.innerHTML = '<div class="no-messages">加载中...</div>';

        try {
            // 加载私信和通知数量
            const response = await fetch('/api/netease/pl/count');
            const result = await response.json();
            
            if (result.code === 200) {
                this.displayMessages(result.data);
            } else {
                messagesList.innerHTML = '<div class="no-messages">暂无消息</div>';
            }
        } catch (error) {
            console.error('加载消息失败:', error);
            messagesList.innerHTML = '<div class="no-messages">加载消息失败</div>';
        }
    }

    displayMessages(data) {
        const messagesList = document.getElementById('messages-list');
        if (!messagesList) return;

        if (!data || Object.keys(data).length === 0) {
            messagesList.innerHTML = '<div class="no-messages">暂无消息</div>';
            return;
        }

        let messagesHTML = '';
        
        // 私信数量
        if (data.msgCount > 0) {
            messagesHTML += `
                <div class="message-item">
                    <div class="message-avatar">💌</div>
                    <div class="message-content">
                        <div class="message-title">私信</div>
                        <div class="message-preview">您有 ${data.msgCount} 条未读私信</div>
                    </div>
                    <div class="message-time">刚刚</div>
                </div>
            `;
        }

        // 通知数量
        if (data.noticeCount > 0) {
            messagesHTML += `
                <div class="message-item">
                    <div class="message-avatar">🔔</div>
                    <div class="message-content">
                        <div class="message-title">系统通知</div>
                        <div class="message-preview">您有 ${data.noticeCount} 条未读通知</div>
                    </div>
                    <div class="message-time">刚刚</div>
                </div>
            `;
        }

        if (messagesHTML === '') {
            messagesHTML = '<div class="no-messages">暂无新消息</div>';
        }

        messagesList.innerHTML = messagesHTML;
    }

    // 加载用户动态
    async loadUserEvents() {
        if (!this.currentUser) {
            console.warn('用户信息为空，跳过加载动态');
            return;
        }

        let userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid || this.currentUser.account?.id || this.currentUser.account?.userId;
        
        if (!userId) {
            console.warn('无法获取用户ID，跳过加载动态');
            return;
        }

        const eventList = document.getElementById('event-list');
        if (!eventList) return;

        eventList.innerHTML = '<div class="loading">加载中...</div>';

        try {
            const response = await fetch(`/api/netease/user/event?uid=${userId}&limit=30`);
            const data = await response.json();

            console.log('用户动态数据:', data);

            // 处理后端响应结构：{ code: 200, message: "success", data: { events: [...], more: true, size: 30 } }
            const eventData = data.data || data;
            const events = eventData.events || eventData.event || [];
            
            if (data.code === 200 && events.length > 0) {
                const userAvatar = this.currentUser.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                const userName = this.currentUser.nickname || '未知用户';

                const eventListHtml = await Promise.all(events.map(async (event) => {
                    return await this.renderEvent(event, userAvatar, userName);
                }));

                eventList.innerHTML = eventListHtml.join('');
            } else {
                eventList.innerHTML = '<div class="empty-state">暂无动态</div>';
            }
        } catch (error) {
            console.error('加载动态失败:', error);
            eventList.innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
        }
    }

    async renderEvent(event, userAvatar, userName) {
        let eventJson = event.json;
        if (typeof eventJson === 'string') {
            try {
                eventJson = JSON.parse(eventJson);
            } catch (e) {
                eventJson = {};
            }
        }

        let typeLabel = '';
        let typeClass = '';
        let title = '';
        let coverUrl = '';
        let threadId = event.threadId || '';

        const resourceInfo = event.info?.commentThread?.resourceInfo;
        const eventType = resourceInfo?.eventType || event.type;

        if (event.pics && event.pics.length > 0) {
            coverUrl = event.pics[0].originUrl || event.pics[0].pcSquareUrl || event.pics[0].squareUrl || event.pics[0].pcRectangleUrl || event.pics[0].rectangleUrl;
        }

        switch (eventType) {
            case 18:
                typeLabel = '分享单曲';
                typeClass = 'event-type-18';
                title = resourceInfo?.name || eventJson?.song?.name || eventJson?.msg || '分享了一首单曲';
                if (!coverUrl) {
                    coverUrl = resourceInfo?.imgUrl || resourceInfo?.picUrl || resourceInfo?.coverUrl ||
                               eventJson?.song?.album?.picUrl || eventJson?.song?.al?.picUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 19:
                typeLabel = '分享专辑';
                typeClass = 'event-type-19';
                title = resourceInfo?.name || eventJson?.album?.name || eventJson?.msg || '分享了一张专辑';
                if (!coverUrl) {
                    coverUrl = eventJson?.album?.picUrl || eventJson?.album?.blurPicUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 17:
            case 28:
                typeLabel = '分享电台节目';
                typeClass = 'event-type-17';
                title = resourceInfo?.name || eventJson?.program?.name || eventJson?.msg || '分享了一个电台节目';
                if (!coverUrl) {
                    coverUrl = eventJson?.program?.coverUrl || eventJson?.program?.blurCoverUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=radio%20program%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 22:
                typeLabel = '转发';
                typeClass = 'event-type-22';
                title = resourceInfo?.name || eventJson?.msg || event.info?.comment?.content || eventJson?.event?.json?.msg || '转发了一条动态';
                if (!coverUrl) {
                    coverUrl = eventJson?.event?.json?.song?.album?.picUrl || eventJson?.event?.json?.album?.picUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 39:
                typeLabel = '发布视频';
                typeClass = 'event-type-39';
                title = resourceInfo?.name || eventJson?.msg || eventJson?.video?.title || '发布了一个视频';
                if (!coverUrl) {
                    coverUrl = eventJson?.video?.coverUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 35:
            case 13:
                typeLabel = '分享歌单';
                typeClass = 'event-type-35';
                title = resourceInfo?.name || eventJson?.playlist?.name || eventJson?.msg || '分享了一个歌单';
                if (!coverUrl) {
                    coverUrl = eventJson?.playlist?.coverImgUrl || eventJson?.playlist?.coverUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=playlist%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 24:
                typeLabel = '分享专栏文章';
                typeClass = 'event-type-24';
                title = resourceInfo?.name || eventJson?.topic?.title || eventJson?.msg || '分享了一篇专栏文章';
                if (!coverUrl) {
                    coverUrl = eventJson?.topic?.coverUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=article%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            case 41:
            case 21:
                typeLabel = '分享视频';
                typeClass = 'event-type-41';
                title = resourceInfo?.name || eventJson?.msg || eventJson?.video?.title || '分享了一个视频';
                if (!coverUrl) {
                    coverUrl = eventJson?.video?.coverUrl ||
                               'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&image_size=square';
                }
                break;
            default:
                typeLabel = '未知类型';
                typeClass = '';
                title = resourceInfo?.name || eventJson?.msg || event.info?.comment?.content || '无内容';
                coverUrl = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20cover%2C%20high%20quality&image_size=square';
        }

        const time = new Date(event.eventTime).toLocaleString();

        let description = '';
        if (eventJson?.msg) {
            const msg = eventJson.msg;
            const pureMsg = msg.replace(/#[^#\s]+#/g, '').trim();
            if (pureMsg) {
                description = `<div class="event-description">${pureMsg}</div>`;
            }
        }

        let songInfo = '';
        if (eventType === 18 && eventJson?.song) {
            const song = eventJson.song;
            const songName = song.name || '未知歌曲';
            const artists = song.artists || song.ar || [];
            const artistName = artists.length > 0 ? artists.map(a => a.name || a.artistName).join('/') : '未知歌手';

            songInfo = `<div class="song-info">
                <div class="song-item">
                    <div class="song-cover-small">
                        <img src="${coverUrl}" alt="${songName}">
                        <button class="song-play-btn" onclick="window.profileManager.playSong(${song.id || 0})">
                            <i class="fas fa-play"></i>
                        </button>
                    </div>
                    <div class="song-details">
                        <div class="song-name">${songName}</div>
                        <div class="song-artist">${artistName}</div>
                    </div>
                </div>
            </div>`;
        }

        let topics = '';
        if (eventJson?.msg) {
            const msg = eventJson.msg;
            const topicMatches = msg.match(/#[^#\s]+#/g) || [];
            if (topicMatches.length > 0) {
                topics = `<div class="event-topics">${topicMatches.map(topic => `<a href="#" class="topic-tag">${topic}</a>`).join(' ')}</div>`;
            }
        }

        let commentsHtml = '';
        if (threadId) {
            commentsHtml = await this.loadEventComments(threadId);
        }

        const shouldShowImage = coverUrl && !coverUrl.includes('trae-api-cn.mchost.guru');

        return `<div class="event-item">
            <div class="event-header">
                <div class="event-user-info">
                    <div class="event-user-avatar">
                        <img src="${userAvatar}" alt="${userName}">
                    </div>
                    <div class="event-user-details">
                        <div class="event-user-name">${userName}</div>
                        <div class="event-action">${typeLabel}</div>
                    </div>
                </div>
                <div class="event-time">${time}</div>
            </div>
            <div class="event-content">
                ${description}
                ${topics}
                ${songInfo}
                ${shouldShowImage ? `<div class="event-cover-large"><img src="${coverUrl}" alt="${title}"></div>` : ''}
                <div class="event-interactions">
                    <button class="interaction-btn like-btn">
                        <i class="fas fa-heart"></i> <span>${event.info?.commentThread?.likedCount || 0}</span>
                    </button>
                    <button class="interaction-btn repost-btn">
                        <i class="fas fa-retweet"></i> <span>${event.info?.commentThread?.shareCount || 0}</span>
                    </button>
                    <button class="interaction-btn comment-btn" onclick="window.profileManager.toggleComments(this, '${threadId}')">
                        <i class="fas fa-comment"></i> <span>${event.info?.commentThread?.commentCount || 0}</span>
                    </button>
                </div>
                <div class="event-comments-container" id="comments-${threadId}" style="display: none;">
                    ${commentsHtml}
                </div>
            </div>
        </div>`;
    }

    async loadEventComments(threadId) {
        try {
            const response = await fetch(`/api/netease/comment/event?threadId=${threadId}`);
            const data = await response.json();

            if (data.code === 200 && data.comments && data.comments.length > 0) {
                const comments = data.comments;

                const commentsHtml = comments.map(comment => {
                    const avatarUrl = comment.user?.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                    const userName = comment.user?.nickname || comment.user?.name || '未知用户';
                    const content = comment.content || '';
                    const time = new Date(comment.time).toLocaleString();

                    return `<div class="event-comment-item">
                        <div class="event-comment-avatar">
                            <img src="${avatarUrl}" alt="${userName}">
                        </div>
                        <div class="event-comment-content">
                            <div class="event-comment-user">${userName}</div>
                            <div class="event-comment-text">${content}</div>
                            <div class="event-comment-time">${time}</div>
                        </div>
                    </div>`;
                }).join('');

                return `<div class="event-comments">
                    <div class="event-comments-title">评论 (${comments.length})</div>
                    ${commentsHtml}
                </div>`;
            } else {
                return '';
            }
        } catch (error) {
            console.error('加载动态评论失败:', error);
            return '';
        }
    }

    // 加载用户历史评论
    async loadUserComments() {
        if (!this.currentUser) {
            console.warn('用户信息为空，跳过加载评论');
            return;
        }

        let userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid || this.currentUser.account?.id || this.currentUser.account?.userId;
        
        if (!userId) {
            console.warn('无法获取用户ID，跳过加载评论');
            return;
        }

        const commentList = document.getElementById('comment-list');
        if (!commentList) return;

        commentList.innerHTML = '<div class="loading">加载中...</div>';

        try {
            const response = await fetch(`/api/netease/user/comment/history?uid=${userId}&limit=20`);
            const data = await response.json();

            if (data.code === 200 && data.more && data.data) {
                const comments = data.data;

                if (comments.length === 0) {
                    commentList.innerHTML = '<div class="empty-state">暂无评论</div>';
                    return;
                }

                const commentListHtml = comments.map(comment => {
                    const content = comment.content || '无内容';
                    const resourceTitle = comment.resourceTitle || '未知资源';
                    const time = new Date(comment.time).toLocaleString();

                    return `<div class="comment-item">
                        <div class="comment-content">${content}</div>
                        <div class="comment-meta">${resourceTitle} - ${time}</div>
                    </div>`;
                }).join('');

                commentList.innerHTML = commentListHtml;
            } else {
                commentList.innerHTML = '<div class="empty-state">暂无评论</div>';
            }
        } catch (error) {
            console.error('加载评论失败:', error);
            commentList.innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
        }
    }

    // 加载用户关注列表
    async loadUserFollows() {
        if (!this.currentUser) {
            console.warn('用户信息为空，跳过加载关注');
            return;
        }

        let userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid || this.currentUser.account?.id || this.currentUser.account?.userId;
        
        if (!userId) {
            console.warn('无法获取用户ID，跳过加载关注');
            return;
        }

        const followList = document.getElementById('follow-list');
        if (!followList) return;

        followList.innerHTML = '<div class="loading">加载中...</div>';

        try {
            const response = await fetch(`/api/netease/user/follows?uid=${userId}&limit=50`);
            const data = await response.json();

            if (data.code === 200 && data.follow) {
                const follows = data.follow;

                if (follows.length === 0) {
                    followList.innerHTML = '<div class="empty-state">暂无关注</div>';
                    return;
                }

                const followListHtml = follows.map(user => {
                    const avatarUrl = user.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                    const name = user.nickname || user.name || '未知用户';
                    const followeds = user.followeds || 0;

                    return `<div class="user-list-card" onclick="window.profileManager.openUserDetail(${user.userId})">
                        <div class="user-list-avatar">
                            <img src="${avatarUrl}" alt="${name}">
                        </div>
                        <div class="user-list-name">${name}</div>
                        <div class="user-list-meta">${this.formatNumber(followeds)} 粉丝</div>
                    </div>`;
                }).join('');

                followList.innerHTML = followListHtml;
            } else {
                followList.innerHTML = '<div class="empty-state">暂无关注</div>';
            }
        } catch (error) {
            console.error('加载关注失败:', error);
            followList.innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
        }
    }

    // 加载用户粉丝列表
    async loadUserFollowers() {
        if (!this.currentUser) {
            console.warn('用户信息为空，跳过加载粉丝');
            return;
        }

        let userId = this.currentUser.userId || this.currentUser.id || this.currentUser.uid || this.currentUser.account?.id || this.currentUser.account?.userId;
        
        if (!userId) {
            console.warn('无法获取用户ID，跳过加载粉丝');
            return;
        }

        const followerList = document.getElementById('follower-list');
        if (!followerList) return;

        followerList.innerHTML = '<div class="loading">加载中...</div>';

        try {
            const response = await fetch(`/api/netease/user/followeds?uid=${userId}&limit=50`);
            const data = await response.json();

            if (data.code === 200 && data.followeds) {
                const followers = data.followeds;

                if (followers.length === 0) {
                    followerList.innerHTML = '<div class="empty-state">暂无粉丝</div>';
                    return;
                }

                const followerListHtml = followers.map(user => {
                    const avatarUrl = user.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20high%20quality&image_size=square';
                    const name = user.nickname || user.name || '未知用户';
                    const followeds = user.followeds || 0;

                    return `<div class="user-list-card" onclick="window.profileManager.openUserDetail(${user.userId})">
                        <div class="user-list-avatar">
                            <img src="${avatarUrl}" alt="${name}">
                        </div>
                        <div class="user-list-name">${name}</div>
                        <div class="user-list-meta">${this.formatNumber(followeds)} 粉丝</div>
                    </div>`;
                }).join('');

                followerList.innerHTML = followerListHtml;
            } else {
                followerList.innerHTML = '<div class="empty-state">暂无粉丝</div>';
            }
        } catch (error) {
            console.error('加载粉丝失败:', error);
            followerList.innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
        }
    }

    // 加载收藏的歌手列表
    async loadSubscribedArtists() {
        const artistList = document.getElementById('artist-list');
        if (!artistList) return;

        artistList.innerHTML = '<div class="loading">加载中...</div>';

        try {
            const response = await fetch('http://localhost:3000/artist/sublist?limit=50');
            const data = await response.json();

            if (data.code === 200 && data.data) {
                const artists = data.data;

                if (artists.length === 0) {
                    artistList.innerHTML = '<div class="empty-state">暂无收藏的歌手</div>';
                    return;
                }

                const artistListHtml = artists.map(artist => {
                    const avatarUrl = artist.picUrl || artist.img1v1Url || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20artist%2C%20high%20quality&image_size=square';
                    const name = artist.name || '未知歌手';
                    const albumSize = artist.albumSize || 0;
                    const musicSize = artist.musicSize || 0;

                    return `<div class="user-list-card" onclick="window.profileManager.openArtistDetail(${artist.id})">
                        <div class="user-list-avatar">
                            <img src="${avatarUrl}" alt="${name}">
                        </div>
                        <div class="user-list-name">${name}</div>
                        <div class="user-list-meta">${musicSize} 首歌曲 · ${albumSize} 张专辑</div>
                    </div>`;
                }).join('');

                artistList.innerHTML = artistListHtml;
            } else {
                artistList.innerHTML = '<div class="empty-state">暂无收藏的歌手</div>';
            }
        } catch (error) {
            console.error('加载收藏歌手失败:', error);
            artistList.innerHTML = '<div class="empty-state">加载失败，请稍后重试</div>';
        }
    }

    // 播放歌曲
    playSong(songId) {
        console.log('播放歌曲:', songId);
        alert('播放歌曲功能待实现，歌曲ID: ' + songId);
    }

    // 打开用户详情
    openUserDetail(userId) {
        console.log('打开用户详情:', userId);
        window.location.href = 'user-detail.jsp?id=' + userId;
    }

    // 打开歌手详情
    openArtistDetail(artistId) {
        console.log('打开歌手详情:', artistId);
        window.location.href = 'artist-detail.jsp?id=' + artistId;
    }

    // 切换评论显示/隐藏
    toggleComments(btn, threadId) {
        const commentsContainer = document.getElementById('comments-' + threadId);
        if (commentsContainer) {
            if (commentsContainer.style.display === 'none') {
                commentsContainer.style.display = 'block';
            } else {
                commentsContainer.style.display = 'none';
            }
        }
    }

    // 工具函数
    formatNumber(num) {
        if (num >= 1000000) {
            return (num / 1000000).toFixed(1) + 'M';
        } else if (num >= 1000) {
            return (num / 1000).toFixed(1) + 'K';
        }
        return num.toString();
    }

    getGenderText(gender) {
        switch (gender) {
            case 1: return '男';
            case 2: return '女';
            default: return '保密';
        }
    }

    formatDate(timestamp) {
        if (!timestamp) return '未设置';
        const date = new Date(timestamp);
        return date.toLocaleDateString('zh-CN');
    }

    showError(message) {
        alert(message);
    }

    async loadPlayRecord(type) {
        console.log('=== 开始加载播放记录 ===', 'type:', type);
        
        const rawCookie = localStorage.getItem('netease_cookie');
        const cleanedCookie = cleanCookie(rawCookie);
        
        if (!this.currentUser || !this.currentUser.userId) {
            console.error('用户ID不存在，无法加载播放记录');
            return;
        }
        
        try {
            const url = `/api/netease/user/record?uid=${this.currentUser.userId}&type=${type === 'week' ? '1' : '0'}&cookie=${encodeURIComponent(cleanedCookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('播放记录完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    const allData = result.data.allData || [];
                    const weekData = result.data.weekData || [];
                    const records = type === 'week' ? weekData : allData;
                    
                    console.log('解析出的播放记录数量:', records.length);
                    this.renderPlayRecord(records);
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('record-list').innerHTML = '<div class="loading">需登录</div>';
                } else {
                    console.error('播放记录返回未知错误:', result);
                    document.getElementById('record-list').innerHTML = '<div class="loading">加载失败</div>';
                }
            } else {
                console.error('播放记录返回错误:', result);
                document.getElementById('record-list').innerHTML = '<div class="loading">加载失败</div>';
            }
        } catch (error) {
            console.error('加载播放记录失败:', error);
            document.getElementById('record-list').innerHTML = '<div class="loading">加载失败</div>';
        }
    }

    renderPlayRecord(records) {
        const recordList = document.getElementById('record-list');
        
        if (!records || records.length === 0) {
            recordList.innerHTML = '<div class="loading">暂无播放记录</div>';
            return;
        }
        
        recordList.innerHTML = records.map(record => {
            const song = record.song || record;
            const cover = song.al?.picUrl || song.album?.picUrl || song.cover || 'https://via.placeholder.com/48';
            const name = song.name || '未知歌曲';
            const artist = song.ar?.map(a => a.name).join(', ') || song.artists?.map(a => a.name).join(', ') || '未知歌手';
            const playCount = record.playCount || record.score || 0;
            
            return `
                <div class="record-item" onclick="playSong('${song.id}')">
                    <img src="${cover}" alt="${name}" class="record-cover" onerror="this.src='https://via.placeholder.com/48'">
                    <div class="record-info">
                        <div class="record-name">${name}</div>
                        <div class="record-artist">${artist}</div>
                    </div>
                    <div class="record-time">${playCount}次</div>
                </div>
            `;
        }).join('');
    }

    async loadListeningData() {
        console.log('=== 开始加载听歌足迹数据 ===');
        
        const rawCookie = localStorage.getItem('netease_cookie');
        console.log('原始cookie:', rawCookie);
        
        const cleanedCookie = cleanCookie(rawCookie);
        console.log('清洗后的cookie:', cleanedCookie);
        console.log('cookie长度:', cleanedCookie.length);
        
        if (!cleanedCookie || cleanedCookie.length === 0) {
            console.error('Cookie为空，无法加载听歌足迹');
            document.getElementById('yearly-count').textContent = '未登录';
            document.getElementById('today-count').textContent = '未登录';
            document.getElementById('total-duration').textContent = '未登录';
            document.getElementById('week-duration').textContent = '未登录';
            document.getElementById('month-duration').textContent = '未登录';
            return;
        }
        
        try {
            await Promise.all([
                this.loadYearlyReport(cleanedCookie),
                this.loadTodayListening(cleanedCookie),
                this.loadTotalListening(cleanedCookie),
                this.loadWeekListening(cleanedCookie),
                this.loadMonthListening(cleanedCookie)
            ]);
            
            this.loadListeningReport('week', cleanedCookie);
        } catch (error) {
            console.error('加载听歌足迹数据失败:', error);
        }
    }

    async loadYearlyReport(cookie) {
        try {
            const url = `/api/netease/listen/data/year/report?cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('年度听歌足迹完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    let count = 0;
                    if (typeof result.data.data === 'number') {
                        count = result.data.data;
                    } else if (result.data.data && result.data.data.songCount !== undefined) {
                        count = result.data.data.songCount;
                    } else if (result.data.data && result.data.data.count !== undefined) {
                        count = result.data.data.count;
                    } else if (Array.isArray(result.data.data)) {
                        count = result.data.data.length;
                    }
                    console.log('解析出的年度听歌数量:', count);
                    document.getElementById('yearly-count').textContent = count;
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('yearly-count').textContent = '需登录';
                } else {
                    console.error('年度听歌足迹返回未知错误:', result);
                    document.getElementById('yearly-count').textContent = '--';
                }
            } else {
                console.error('年度听歌足迹返回错误:', result);
                document.getElementById('yearly-count').textContent = '--';
            }
        } catch (error) {
            console.error('加载年度听歌足迹失败:', error);
            document.getElementById('yearly-count').textContent = '--';
        }
    }

    async loadTodayListening(cookie) {
        try {
            const url = `/api/netease/listen/data/today/song?cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('今日收听完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    let count = 0;
                    if (typeof result.data.data === 'number') {
                        count = result.data.data;
                    } else if (result.data.data && result.data.data.songCount !== undefined) {
                        count = result.data.data.songCount;
                    } else if (result.data.data && result.data.data.count !== undefined) {
                        count = result.data.data.count;
                    } else if (Array.isArray(result.data.data)) {
                        count = result.data.data.length;
                    }
                    console.log('解析出的今日收听数量:', count);
                    document.getElementById('today-count').textContent = count;
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('today-count').textContent = '需登录';
                } else {
                    console.error('今日收听返回未知错误:', result);
                    document.getElementById('today-count').textContent = '--';
                }
            } else {
                console.error('今日收听返回错误:', result);
                document.getElementById('today-count').textContent = '--';
            }
        } catch (error) {
            console.error('加载今日收听失败:', error);
            document.getElementById('today-count').textContent = '--';
        }
    }

    async loadTotalListening(cookie) {
        try {
            const url = `/api/netease/listen/data/total?cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('总收听时长完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    let duration = 0;
                    if (typeof result.data.data === 'number') {
                        duration = result.data.data;
                    } else if (result.data.data && result.data.data.duration !== undefined) {
                        duration = result.data.data.duration;
                    } else if (result.data.data && result.data.data.total !== undefined) {
                        duration = result.data.data.total;
                    }
                    console.log('解析出的总收听时长(毫秒):', duration);
                    const minutes = Math.round(duration / 1000 / 60);
                    console.log('转换后的分钟数:', minutes);
                    document.getElementById('total-duration').textContent = minutes;
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('total-duration').textContent = '需登录';
                } else {
                    console.error('总收听时长返回未知错误:', result);
                    document.getElementById('total-duration').textContent = '--';
                }
            } else {
                console.error('总收听时长返回错误:', result);
                document.getElementById('total-duration').textContent = '--';
            }
        } catch (error) {
            console.error('加载总收听时长失败:', error);
            document.getElementById('total-duration').textContent = '--';
        }
    }

    async loadWeekListening(cookie) {
        try {
            const url = `/api/netease/listen/data/realtime/report?type=week&cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('本周收听完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    let duration = 0;
                    if (typeof result.data.data === 'number') {
                        duration = result.data.data;
                    } else if (result.data.data && result.data.data.duration !== undefined) {
                        duration = result.data.data.duration;
                    } else if (result.data.data && result.data.data.total !== undefined) {
                        duration = result.data.data.total;
                    }
                    console.log('解析出的本周收听时长(毫秒):', duration);
                    const minutes = Math.round(duration / 1000 / 60);
                    console.log('转换后的分钟数:', minutes);
                    document.getElementById('week-duration').textContent = minutes;
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('week-duration').textContent = '需登录';
                } else {
                    console.error('本周收听返回未知错误:', result);
                    document.getElementById('week-duration').textContent = '--';
                }
            } else {
                console.error('本周收听返回错误:', result);
                document.getElementById('week-duration').textContent = '--';
            }
        } catch (error) {
            console.error('加载本周收听失败:', error);
            document.getElementById('week-duration').textContent = '--';
        }
    }

    async loadMonthListening(cookie) {
        try {
            const url = `/api/netease/listen/data/realtime/report?type=month&cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log('本月收听完整响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                if (result.data && result.data.code === 200) {
                    let duration = 0;
                    if (typeof result.data.data === 'number') {
                        duration = result.data.data;
                    } else if (result.data.data && result.data.data.duration !== undefined) {
                        duration = result.data.data.duration;
                    } else if (result.data.data && result.data.data.total !== undefined) {
                        duration = result.data.data.total;
                    }
                    console.log('解析出的本月收听时长(毫秒):', duration);
                    const minutes = Math.round(duration / 1000 / 60);
                    console.log('转换后的分钟数:', minutes);
                    document.getElementById('month-duration').textContent = minutes;
                } else if (result.data && result.data.code === 302) {
                    console.error('网易云API返回错误:', result.data.message);
                    document.getElementById('month-duration').textContent = '需登录';
                } else {
                    console.error('本月收听返回未知错误:', result);
                    document.getElementById('month-duration').textContent = '--';
                }
            } else {
                console.error('本月收听返回错误:', result);
                document.getElementById('month-duration').textContent = '--';
            }
        } catch (error) {
            console.error('加载本月收听失败:', error);
            document.getElementById('month-duration').textContent = '--';
        }
    }

    async loadListeningReport(type, cookie) {
        const container = document.getElementById('report-content');
        container.innerHTML = '<div class="loading">加载中...</div>';
        
        try {
            const url = `/api/netease/listen/data/report?type=${type}&cookie=${encodeURIComponent(cookie)}`;
            const response = await fetch(url);
            const result = await response.json();
            
            console.log(`${type}听歌报告响应:`, result);
            
            if (result.code === 200 && result.data) {
                this.renderListeningReport(result.data);
            } else {
                container.innerHTML = '<div class="empty-state">暂无数据</div>';
            }
        } catch (error) {
            console.error(`加载${type}听歌报告失败:`, error);
            container.innerHTML = '<div class="empty-state">加载失败</div>';
        }
    }

    renderListeningReport(data) {
        const container = document.getElementById('report-content');
        
        if (!data || !data.list || data.list.length === 0) {
            container.innerHTML = '<div class="empty-state">暂无数据</div>';
            return;
        }
        
        const html = data.list.map(item => {
            const date = new Date(item.date || item.timestamp);
            const dateStr = date.toLocaleDateString('zh-CN');
            
            const songs = (item.songs || []).map(song => {
                const songName = song.name || song.songName || '未知歌曲';
                const artistName = song.artistName || song.artists?.[0]?.name || '未知歌手';
                const coverUrl = song.picUrl || song.coverUrl || 'https://via.placeholder.com/32';
                
                return `
                    <div class="report-song">
                        <img src="${coverUrl}" alt="${songName}" class="report-song-cover">
                        <div class="report-song-info">
                            <div class="report-song-title">${songName}</div>
                            <div class="report-song-artist">${artistName}</div>
                        </div>
                    </div>
                `;
            }).join('');
            
            return `
                <div class="report-item">
                    <div class="report-date">${dateStr}</div>
                    <div class="report-songs">${songs}</div>
                </div>
            `;
        }).join('');
        
        container.innerHTML = html;
    }
}

// 全局函数，供HTML调用
function switchTab(tabName) {
    if (window.profileManager) {
        window.profileManager.switchTab(tabName);
    }
}

function switchReportTab(type) {
    document.querySelectorAll('.report-tab-btn').forEach(button => {
        button.classList.remove('active');
    });
    
    const activeButton = Array.from(document.querySelectorAll('.report-tab-btn'))
        .find(button => button.textContent === (type === 'week' ? '本周' : type === 'month' ? '本月' : '年度'));
    
    if (activeButton) {
        activeButton.classList.add('active');
    }
    
    if (window.profileManager) {
        const rawCookie = localStorage.getItem('netease_cookie');
        const cleanedCookie = cleanCookie(rawCookie);
        window.profileManager.loadListeningReport(type, cleanedCookie);
    }
}

function switchRecordTab(type) {
    document.querySelectorAll('.record-tab-btn').forEach(button => {
        button.classList.remove('active');
    });
    
    const activeButton = Array.from(document.querySelectorAll('.record-tab-btn'))
        .find(button => button.textContent === (type === 'week' ? '最近一周' : '全部'));
    
    if (activeButton) {
        activeButton.classList.add('active');
    }
    
    if (window.profileManager) {
        window.profileManager.loadPlayRecord(type);
    }
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', function() {
    console.log('=== profile.js DOMContentLoaded事件触发 ===');
    console.log('检查userStatusManager状态:', !!window.userStatusManager);
    
    // 等待userStatusManager初始化完成
    function initProfileManager() {
        if (window.userStatusManager) {
            console.log('✓ userStatusManager已准备好，初始化ProfileManager');
            window.profileManager = new ProfileManager();
        } else {
            console.log('⚠ userStatusManager未准备好，等待100ms后重试');
            setTimeout(initProfileManager, 100);
        }
    }
    
    // 开始等待userStatusManager
    initProfileManager();
});