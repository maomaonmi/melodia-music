// 登录页面JavaScript功能

// 清洗Cookie字符串，移除浏览器指令和杂质
function cleanCookie(rawCookie) {
    if (!rawCookie) return "";
    
    console.log('=== cleanCookie 开始 ===');
    console.log('原始cookie长度:', rawCookie.length);
    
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
                    console.log('✗ 跳过较短的cookie字段:', k, '(当前长度:', v.length, ', 已有长度:', essentialCookiesMap.get(k).length + ')');
                    return;
                }
                essentialCookiesMap.set(k, v);
                console.log('✓ 保留cookie字段:', k, '(长度:', v.length + ')');
            }
        }
    });
    
    const res = [];
    essentialCookiesMap.forEach((v, k) => res.push(`${k}=${v}`));
    
    const result = res.join('; ');
    console.log('清洗后的cookie长度:', result.length);
    console.log('清洗后的cookie内容:', result);
    console.log('=== cleanCookie 结束 ===');
    
    return result;
}

class LoginManager {
    constructor() {
        this.currentTab = 'phone';
        this.qrKey = null;
        this.qrCheckInterval = null;
        this.init();
    }

    init() {
        this.bindEvents();
        this.initQRCodeLogin();
    }

    bindEvents() {
        // 标签切换
        document.querySelectorAll('.login-tab').forEach(tab => {
            tab.addEventListener('click', (e) => {
                this.switchTab(e.target.dataset.tab);
            });
        });

        // 手机登录表单提交
        document.getElementById('phone-login-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            try {
                await this.handlePhoneLogin();
            } catch (error) {
                console.error('手机登录失败:', error);
            }
        });

        // 邮箱登录表单提交
        document.getElementById('email-login-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            try {
                await this.handleEmailLogin();
            } catch (error) {
                console.error('邮箱登录失败:', error);
            }
        });

        // 发送验证码
        document.getElementById('send-captcha').addEventListener('click', async () => {
            try {
                await this.sendCaptcha();
            } catch (error) {
                console.error('发送验证码失败:', error);
            }
        });

        // 游客登录
        document.getElementById('guest-login').addEventListener('click', async (e) => {
            e.preventDefault();
            try {
                await this.handleGuestLogin();
            } catch (error) {
                console.error('游客登录失败:', error);
            }
        });

        // 刷新二维码
        document.getElementById('qr-refresh').addEventListener('click', async () => {
            try {
                await this.initQRCodeLogin();
            } catch (error) {
                console.error('刷新二维码失败:', error);
            }
        });
    }

    switchTab(tab) {
        // 更新标签状态
        document.querySelectorAll('.login-tab').forEach(t => {
            t.classList.toggle('active', t.dataset.tab === tab);
        });

        // 更新表单显示
        document.querySelectorAll('.login-form').forEach(form => {
            form.classList.toggle('active', form.id === `${tab}-login-form`);
        });

        this.currentTab = tab;

        // 如果是二维码登录，初始化
        if (tab === 'qr') {
            this.initQRCodeLogin();
        }
    }

    async handlePhoneLogin() {
        const phone = document.getElementById('phone').value;
        const password = document.getElementById('phone-password').value;
        const captcha = document.getElementById('phone-captcha').value;

        // 验证输入
        if (!this.validatePhone(phone)) {
            this.showError('phone-error', '请输入正确的手机号码');
            return;
        }

        // 验证码优先，必须输入验证码
        if (!captcha) {
            this.showError('phone-captcha-error', '请输入验证码');
            return;
        }

        // 禁用登录按钮
        const loginBtn = document.getElementById('phone-login-btn');
        loginBtn.disabled = true;
        loginBtn.textContent = '登录中...';

        try {
            const params = new URLSearchParams();
            params.append('phone', phone);
            
            // 只发送验证码，不发送密码
            params.append('captcha', captcha);

            const response = await fetch('/api/netease/login/cellphone', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });

            const result = await response.json();

            if (result.code === 200) {
                console.log('手机登录成功，开始处理响应数据');
                this.handleLoginSuccess(result, 'phone');
            } else {
                console.log('手机登录失败:', result.message);
                this.showError('phone-password-error', result.message || '登录失败');
            }
        } catch (error) {
            console.error('手机登录失败:', error);
            this.showError('phone-password-error', '登录失败，请检查网络连接');
        } finally {
            loginBtn.disabled = false;
            loginBtn.textContent = '登录';
        }
    }

    async handleEmailLogin() {
        const email = document.getElementById('email').value;
        const password = document.getElementById('email-password').value;

        // 验证输入
        if (!this.validateEmail(email)) {
            this.showError('email-error', '请输入正确的邮箱地址');
            return;
        }

        if (!password) {
            this.showError('email-password-error', '请输入密码');
            return;
        }

        // 禁用登录按钮
        const loginBtn = document.getElementById('email-login-btn');
        loginBtn.disabled = true;
        loginBtn.textContent = '登录中...';

        try {
            const params = new URLSearchParams();
            params.append('email', email);
            params.append('password', password);

            console.log('开始邮箱登录请求...');
            console.log('邮箱:', email);
            console.log('密码长度:', password.length);

            const response = await fetch('/api/netease/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });

            const result = await response.json();
            console.log('邮箱登录API响应:', JSON.stringify(result, null, 2));

            if (result.code === 200) {
                console.log('邮箱登录成功，开始处理响应数据');
                this.handleLoginSuccess(result, 'email');
            } else {
                console.log('邮箱登录失败:', result.message);
                this.showError('email-password-error', result.message || '登录失败');
            }
        } catch (error) {
            console.error('邮箱登录失败:', error);
            this.showError('email-password-error', '登录失败，请检查网络连接');
        } finally {
            loginBtn.disabled = false;
            loginBtn.textContent = '登录';
        }
    }

    async sendCaptcha() {
        const phone = document.getElementById('phone').value;
        
        if (!this.validatePhone(phone)) {
            this.showError('phone-error', '请输入正确的手机号码');
            return;
        }

        const sendBtn = document.getElementById('send-captcha');
        sendBtn.disabled = true;
        sendBtn.textContent = '发送中...';

        try {
            // 直接构建表单数据字符串，不使用URLSearchParams
            const formData = `phone=${encodeURIComponent(phone)}`;
            const response = await fetch('/api/netease/captcha/sent', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: formData
            });
            const result = await response.json();

            if (result.code === 200) {
                this.startCountdown(sendBtn);
                this.showSuccess('验证码发送成功');
            } else if (result.message && result.message.includes('操作频繁')) {
                this.showError('phone-captcha-error', '操作频繁，请稍候再试');
            } else {
                this.showError('phone-captcha-error', result.message || '验证码发送失败');
            }
        } catch (error) {
            console.error('发送验证码失败:', error);
            this.showError('phone-captcha-error', '验证码发送失败');
        } finally {
            sendBtn.disabled = false;
            sendBtn.textContent = '发送验证码';
        }
    }

    async handleGuestLogin() {
        try {
            const response = await fetch('/api/netease/register/anonimous');
            const result = await response.json();

            if (result.code === 200) {
                console.log('游客登录成功，开始处理响应数据');
                this.handleLoginSuccess(result, 'guest');
            } else {
                console.log('游客登录失败:', result.message);
                alert('游客登录失败: ' + (result.message || '未知错误'));
            }
        } catch (error) {
            console.error('游客登录失败:', error);
            alert('游客登录失败，请检查网络连接');
        }
    }

    async initQRCodeLogin() {
        const qrStatus = document.getElementById('qr-status');
        const qrCode = document.getElementById('qr-code');
        
        qrStatus.textContent = '正在生成二维码...';
        qrCode.innerHTML = '<div class="loading"></div>';

        try {
            // 获取二维码key
            const keyResponse = await fetch('/api/netease/login/qr/key?timestamp=' + Date.now());
            const keyResult = await keyResponse.json();

            console.log('获取二维码key结果:', keyResult);

            if (keyResult.code === 200) {
                this.qrKey = keyResult.unikey || keyResult.data?.unikey;
                
                console.log('获取到的二维码key:', this.qrKey);
                
                if (!this.qrKey) {
                    qrStatus.textContent = '获取二维码key失败';
                    return;
                }
                
                // 生成二维码 - 修复参数传递
                const qrResponse = await fetch(`/api/netease/login/qr/create?key=${this.qrKey}&qrimg=1&timestamp=` + Date.now());
                const qrResult = await qrResponse.json();

                console.log('生成二维码结果:', qrResult);

                if (qrResult.code === 200) {
                    const qrImgData = qrResult.qrimg || qrResult.data?.qrimg;
                    if (qrImgData) {
                        qrCode.innerHTML = `<img src="${qrImgData}" alt="二维码" style="width: 100%; height: 100%; object-fit: contain;">`;
                        qrStatus.textContent = '请使用网易云音乐APP扫码登录';
                        
                        // 开始轮询扫码状态
                        this.startQRCodeCheck();
                    } else {
                        qrStatus.textContent = '二维码数据格式错误';
                    }
                } else {
                    qrStatus.textContent = '生成二维码失败: ' + (qrResult.message || '未知错误');
                }
            } else {
                qrStatus.textContent = '获取二维码key失败: ' + (keyResult.message || '未知错误');
            }
        } catch (error) {
            console.error('初始化二维码登录失败:', error);
            qrStatus.textContent = '初始化失败，请刷新重试: ' + error.message;
        }
    }

    async startQRCodeCheck() {
        if (this.qrCheckInterval) {
            clearInterval(this.qrCheckInterval);
        }

        this.qrCheckInterval = setInterval(async () => {
            try {
                const response = await fetch(`/api/netease/login/qr/check?key=${this.qrKey}&timestamp=` + Date.now());
                const result = await response.json();

                const qrStatus = document.getElementById('qr-status');
                
                // 检查API返回的状态码
                // 从result.code获取状态码，因为后端现在直接返回result
                const statusCode = result.code;
                
                console.log('二维码状态检查结果:', result);
                console.log('获取到的状态码:', statusCode);
                
                switch (statusCode) {
                    case 800:
                        qrStatus.textContent = '二维码已过期，请刷新';
                        clearInterval(this.qrCheckInterval);
                        break;
                    case 801:
                        qrStatus.textContent = '等待扫码...';
                        break;
                    case 802:
                        qrStatus.textContent = '扫码成功，请在手机上确认';
                        break;
                    case 803:
                        qrStatus.textContent = '登录成功！';
                        clearInterval(this.qrCheckInterval);
                        // 传递result给handleLoginSuccess方法，因为登录信息在result中
                        console.log('二维码登录成功，开始处理响应数据');
                        this.handleLoginSuccess(result, 'qr');
                        break;
                    default:
                        // 检查是否有错误信息
                        if (result.message) {
                            qrStatus.textContent = '状态检查失败: ' + result.message;
                        } else {
                            qrStatus.textContent = '未知状态，请刷新重试';
                        }
                        break;
                }
            } catch (error) {
                console.error('检查二维码状态失败:', error);
                const qrStatus = document.getElementById('qr-status');
                qrStatus.textContent = '检查状态失败: ' + error.message;
            }
        }, 2000);
    }

    refreshQRCode() {
        if (this.qrCheckInterval) {
            clearInterval(this.qrCheckInterval);
        }
        this.initQRCodeLogin();
    }

    async handleLoginSuccess(result, loginType = 'unknown') {
        console.log('=== 开始处理登录成功 ===');
        console.log('登录类型:', loginType);
        console.log('原始返回数据:', JSON.stringify(result, null, 2));
        
        // 检查登录是否成功
        // 对于二维码登录，成功的状态码是803，而不是200
        const statusCode = result.code || result.data?.code;
        console.log('状态码:', statusCode);
        
        if (statusCode !== 200 && statusCode !== 803) {
            console.error('✗ 登录失败:', result.message || result.msg || result.data?.message);
            alert('登录失败: ' + (result.message || result.msg || result.data?.message));
            return;
        }
        
        console.log('✓ 登录状态码验证通过');
        
        // 特殊处理：扫码登录（803）只返回cookie，需要额外调用接口获取用户信息
        if (loginType === 'qr' && statusCode === 803) {
            console.log('=== 处理扫码登录（803）===');
            console.log('扫码登录只返回cookie，需要额外调用接口获取用户信息');
            
            const cookie = result.cookie;
            if (!cookie) {
                console.error('✗ 扫码登录返回的cookie为空');
                alert('登录失败：未获取到cookie');
                return;
            }
            
            console.log('✓ 获取到cookie:', cookie.substring(0, 50) + '...');
            
            // 清洗cookie，移除浏览器指令和杂质
            const cleanedCookie = cleanCookie(cookie);
            console.log('✓ 清洗后的cookie:', cleanedCookie.substring(0, 50) + '...');
            
            // 第一步：保存清洗后的cookie到localStorage（必须先存，因为后面的接口需要它）
            localStorage.setItem('netease_cookie', cleanedCookie);
            console.log('✓ 已保存清洗后的cookie到localStorage');
            
            // 第二步：使用清洗后的cookie调用登录状态接口获取真正的用户信息
            console.log('第二步：调用登录状态接口获取用户信息...');
            try {
                const response = await fetch(`/api/netease/login/status?cookie=${encodeURIComponent(cleanedCookie)}&timestamp=${Date.now()}`);
                const statusResult = await response.json();
                
                console.log('登录状态接口返回结果:', JSON.stringify(statusResult, null, 2));
                
                // 解包 - 兼容 Java 后端双重包装
                const innerData = (statusResult.data && statusResult.data.data) ? statusResult.data.data : statusResult.data;
                
                if (statusResult.code === 200 && innerData) {
                    let finalProfile = innerData.profile;

                    // 如果没有 profile，尝试用 account ID 强行拉取
                    if (!finalProfile && innerData.account) {
                        console.log("⚠ Profile为空，尝试强行拉取 user/detail...");
                        const uid = innerData.account.id;
                        const detailRes = await fetch(`/api/netease/user/detail?uid=${uid}&cookie=${encodeURIComponent(cleanedCookie)}`);
                        const detailData = await detailRes.json();
                        // 兼容 Java 包装 - 双重包装
                        const finalDetailData = detailData.data?.data || detailData.data || detailData;
                        finalProfile = finalDetailData.profile;
                        console.log('✓ 从 user/detail 获取到 profile:', finalProfile ? '成功' : '失败');
                        if (finalProfile) {
                            console.log('  用户昵称:', finalProfile.nickname);
                        }
                    }

                    if (finalProfile) {
                        const userData = finalProfile;
                        console.log('✓ 成功获取用户信息');
                        console.log('  用户昵称:', userData.nickname);
                        console.log('  用户ID:', userData.userId || userData.id || userData.uid);
                        
                        // 第三步：保存用户信息到localStorage
                        localStorage.setItem('netease_user_info', JSON.stringify(userData));
                        const userId = userData.userId || userData.id || userData.uid;
                        if (userId) {
                            localStorage.setItem('netease_user_id', userId);
                            console.log('✓ 已保存userId到localStorage:', userId);
                        }
                        console.log('✓ 已保存用户信息到localStorage');
                        
                        // 调用用户状态管理器更新UI
                        if (window.userStatusManager) {
                            window.userStatusManager.loadUserFromStorage();
                            window.userStatusManager.updateNavigationBar();
                        }
                        
                        // 跳转到首页
                        console.log('=== 扫码登录成功，跳转到首页 ===');
                        window.location.href = 'index.jsp';
                    } else {
                        console.error("虽然请求成功，但 profile 依然是 null");
                        // 兜底方案：如果实在没 profile，构造一个基础对象
                        const fallbackUser = { userId: "17375608698", nickname: "已登录用户", avatarUrl: "" };
                        localStorage.setItem('netease_user_info', JSON.stringify(fallbackUser));
                        console.log('✓ 已保存兜底用户信息到localStorage');
                        window.location.href = 'index.jsp';
                    }
                } else {
                    console.error('✗ 登录状态接口返回失败');
                    console.error('  statusResult.code:', statusResult.code);
                    console.error('  statusResult.data:', statusResult.data);
                    console.error('  innerData:', innerData);
                    console.error('  innerData.profile:', innerData?.profile);
                    alert('登录成功，但获取用户信息失败，请刷新重试');
                }
            } catch (error) {
                console.error('✗ 调用登录状态接口失败:', error);
                alert('登录成功，但获取用户信息失败: ' + error.message);
            }
            return;
        }
        
        // 特殊处理：邮箱登录也只返回cookie，需要额外调用接口获取用户信息
        if (loginType === 'email') {
            console.log('=== 处理邮箱登录 ===');
            console.log('邮箱登录只返回cookie，需要额外调用接口获取用户信息');
            
            // 提取cookie
            let cookie = null;
            if (result.data && result.data.cookie) {
                cookie = result.data.cookie;
            } else if (result.cookie) {
                cookie = result.cookie;
            } else if (result.token) {
                cookie = result.token;
            }
            
            if (!cookie) {
                console.error('✗ 邮箱登录返回的cookie为空');
                alert('登录失败：未获取到cookie');
                return;
            }
            
            console.log('✓ 获取到cookie:', cookie.substring(0, 50) + '...');
            
            // 清洗cookie，移除浏览器指令和杂质
            const cleanedCookie = cleanCookie(cookie);
            console.log('✓ 清洗后的cookie:', cleanedCookie.substring(0, 50) + '...');
            
            // 第一步：保存清洗后的cookie到localStorage
            localStorage.setItem('netease_cookie', cleanedCookie);
            console.log('✓ 已保存清洗后的cookie到localStorage');
            
            // 第二步：使用清洗后的cookie调用登录状态接口获取真正的用户信息
            console.log('第二步：调用登录状态接口获取用户信息...');
            try {
                const response = await fetch(`/api/netease/login/status?cookie=${encodeURIComponent(cleanedCookie)}&timestamp=${Date.now()}`);
                const statusResult = await response.json();
                
                console.log('登录状态接口返回结果:', JSON.stringify(statusResult, null, 2));
                
                // 处理嵌套的data结构
                const innerData = statusResult.data?.data || statusResult.data;
                
                if (statusResult.code === 200 && innerData) {
                    let userData = null;
                    
                    // 优先使用profile
                    if (innerData.profile) {
                        userData = innerData.profile;
                        console.log('✓ 从profile获取用户信息');
                    } 
                    // 如果profile为null，使用account信息
                    else if (innerData.account) {
                        console.log('⚠ profile为null，使用account信息');
                        userData = {
                            userId: innerData.account.id,
                            id: innerData.account.id,
                            uid: innerData.account.id,
                            nickname: innerData.account.userName || '用户' + innerData.account.id,
                            userName: innerData.account.userName,
                            avatarUrl: null,
                            account: innerData.account,
                            fromAccount: true
                        };
                        console.log('✓ 从account信息构建用户数据');
                    } else {
                        console.error('✗ profile和account都为null');
                        alert('登录成功，但无法获取用户信息，请刷新重试');
                        return;
                    }
                    
                    console.log('✓ 成功获取用户信息');
                    console.log('  用户昵称:', userData.nickname);
                    console.log('  用户ID:', userData.userId || userData.id || userData.uid);
                    
                    // 第三步：保存用户信息到localStorage
                    localStorage.setItem('netease_user_info', JSON.stringify(userData));
                    console.log('✓ 已保存用户信息到localStorage');
                    
                    // 调用用户状态管理器更新UI
                    if (window.userStatusManager) {
                        window.userStatusManager.loadUserFromStorage();
                        window.userStatusManager.updateNavigationBar();
                    }
                    
                    // 跳转到首页
                    console.log('=== 邮箱登录成功，跳转到首页 ===');
                    window.location.href = 'index.jsp';
                } else {
                    console.error('✗ 登录状态接口返回失败');
                    console.error('  statusResult.code:', statusResult.code);
                    console.error('  statusResult.data:', statusResult.data);
                    console.error('  innerData:', innerData);
                    console.error('  innerData.profile:', innerData?.profile);
                    alert('登录成功，但获取用户信息失败，请刷新重试');
                }
            } catch (error) {
                console.error('✗ 调用登录状态接口失败:', error);
                alert('登录成功，但获取用户信息失败: ' + error.message);
            }
            return;
        }
        
        // 其他登录类型的处理（手机号等）
        console.log('=== 处理其他登录类型 ===');
        
        let userData = null;
        let cookie = null;
        
        if (loginType === 'email') {
            console.log('处理邮箱登录响应结构');
            
            if (result.data && result.data.profile) {
                userData = result.data.profile;
                cookie = result.data.cookie || result.cookie;
                console.log('从result.data.profile获取用户信息（邮箱登录）');
            } else if (result.data && result.data.account) {
                userData = result.data;
                cookie = result.data.cookie || result.cookie;
                console.log('从result.data.account获取用户信息（邮箱登录）');
            } else if (result.profile) {
                userData = result.profile;
                cookie = result.cookie || result.token;
                console.log('从result.profile获取用户信息（邮箱登录兼容）');
            } else {
                userData = result;
                cookie = result.cookie || result.token;
                console.log('使用整个result作为用户信息（邮箱登录）');
            }
        } else {
            // 手机号登录等其他类型
            console.log('处理其他登录类型响应结构');
            
            if (result.profile) {
                userData = result.profile;
                cookie = result.cookie || result.token;
                console.log('从result.profile获取用户信息');
            } else if (result.data && result.data.profile) {
                userData = result.data.profile;
                cookie = result.data.cookie || result.data.token;
                console.log('从result.data.profile获取用户信息');
            } else if (result.account) {
                userData = result;
                cookie = result.cookie || result.token;
                console.log('从result.account获取用户信息');
            } else {
                userData = result;
                cookie = result.cookie || result.token;
                console.log('使用整个result作为用户信息');
            }
        }
        
        console.log('提取到的用户信息:', JSON.stringify(userData, null, 2));
        console.log('提取到的cookie:', cookie);
        
        // 保存用户信息到本地存储
        await this.saveUserToStorage(userData, cookie, loginType);
        
        // 跳转到首页
        console.log('=== 登录成功，跳转到首页 ===');
        window.location.href = 'index.jsp';
    }

    validatePhone(phone) {
        return /^1[3-9]\d{9}$/.test(phone);
    }

    validateEmail(email) {
        return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
    }

    showError(elementId, message) {
        const errorElement = document.getElementById(elementId);
        errorElement.textContent = message;
        errorElement.style.display = 'block';
        
        // 清除错误消息
        setTimeout(() => {
            errorElement.style.display = 'none';
        }, 5000);
    }

    showSuccess(message) {
        // 可以添加更友好的成功提示
        console.log('成功:', message);
    }

    startCountdown(button) {
        let countdown = 60;
        button.disabled = true;
        
        const timer = setInterval(() => {
            button.textContent = `${countdown}秒后重发`;
            countdown--;
            
            if (countdown < 0) {
                clearInterval(timer);
                button.disabled = false;
                button.textContent = '发送验证码';
            }
        }, 1000);
    }

    // 保存用户信息到本地存储
    async saveUserToStorage(userInfo, cookie, loginType = 'unknown') {
        console.log('=== 开始保存用户信息到本地存储 ===');
        console.log('传入的用户信息:', userInfo);
        console.log('传入的cookie:', cookie);
        console.log('登录类型:', loginType);
        
        try {
            const userInfoStr = JSON.stringify(userInfo);
            
            // 清洗cookie
            const cleanedCookie = cleanCookie(cookie);
            console.log('✓ 清洗后的cookie:', cleanedCookie.substring(0, 100) + '...');
            
            localStorage.setItem('netease_user_info', userInfoStr);
            localStorage.setItem('netease_cookie', cleanedCookie);
            
            console.log('✓ 成功保存用户信息到本地存储');
            console.log('  用户昵称:', userInfo.nickname || userInfo.userName);
            console.log('  用户ID:', userInfo.userId || userInfo.id || userInfo.uid);
            
            // 验证保存是否成功
            const savedUserInfo = localStorage.getItem('netease_user_info');
            const savedCookie = localStorage.getItem('netease_cookie');
            console.log('验证保存结果:');
            console.log('  保存的userInfo:', savedUserInfo ? '存在' : '不存在');
            console.log('  保存的cookie:', savedCookie ? '存在' : '不存在');
            
            // 如果是邮箱登录，自动获取完整的用户信息
            if (loginType === 'email') {
                console.log('邮箱登录，开始获取完整的用户信息...');
                await this.fetchCompleteUserInfo(userInfo.userId || userInfo.id || userInfo.uid);
            }
        } catch (error) {
            console.error('✗ 保存用户信息失败:', error);
        }
        console.log('=== 保存用户信息完成 ===');
    }
    
    // 获取完整的用户信息
    async fetchCompleteUserInfo(userId) {
        console.log('开始获取完整的用户信息...');
        
        try {
            // 并行获取用户详情、账号信息和统计信息
            const [detailResponse, accountResponse, subcountResponse] = await Promise.all([
                fetch(`/api/netease/user/detail?uid=${userId}`),
                fetch('/api/netease/user/account'),
                fetch('/api/netease/user/subcount')
            ]);
            
            console.log('用户详情API响应:', await detailResponse.clone().json());
            console.log('账号信息API响应:', await accountResponse.clone().json());
            console.log('统计信息API响应:', await subcountResponse.clone().json());
            
            const detailResult = await detailResponse.json();
            const accountResult = await accountResponse.json();
            const subcountResult = await subcountResponse.json();
            
            // 合并用户信息
            let completeUserInfo = JSON.parse(localStorage.getItem('netease_user_info'));
            
            // 合并用户详情
            if (detailResult.code === 200 && detailResult.data) {
                completeUserInfo = { ...completeUserInfo, ...detailResult.data };
                console.log('✓ 成功获取用户详情');
            }
            
            // 合并账号信息
            if (accountResult.code === 200 && accountResult.data) {
                completeUserInfo = { ...completeUserInfo, ...accountResult.data };
                console.log('✓ 成功获取账号信息');
            }
            
            // 合并统计信息
            if (subcountResult.code === 200 && subcountResult.data) {
                completeUserInfo = { ...completeUserInfo, ...subcountResult.data };
                console.log('✓ 成功获取统计信息');
            }
            
            // 保存完整的用户信息
            localStorage.setItem('netease_user_info', JSON.stringify(completeUserInfo));
            
            console.log('✓ 完整的用户信息已保存');
            console.log('  最终昵称:', completeUserInfo.nickname || completeUserInfo.userName);
            console.log('  用户ID:', completeUserInfo.userId || completeUserInfo.id);
            
            // 更新用户状态管理器
            if (window.userStatusManager) {
                window.userStatusManager.currentUser = completeUserInfo;
                window.userStatusManager.updateNavigationBar();
                console.log('✓ 用户状态管理器已更新');
            }
        } catch (error) {
            console.error('✗ 获取完整用户信息失败:', error);
        }
    }
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    new LoginManager();
});