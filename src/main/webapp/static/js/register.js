// 注册页面JavaScript功能

// 清洗Cookie字符串
function cleanRegisterCookie(rawCookie) {
    if (!rawCookie) return "";
    
    let normalizedCookie = rawCookie.replace(/;;/g, ';');
    const parts = normalizedCookie.split(/[;]\s*/);
    const essentialCookiesMap = new Map();
    
    parts.forEach(part => {
        if (part.includes('=')) {
            const [key, ...value] = part.split('=');
            const k = key.trim();
            const v = value.join('=').trim();
            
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

class RegisterManager {
    constructor() {
        this.currentTab = 'phone';
        this.init();
    }

    init() {
        this.bindEvents();
    }

    bindEvents() {
        // 标签切换
        document.querySelectorAll('.register-tab').forEach(tab => {
            tab.addEventListener('click', (e) => {
                this.switchTab(e.target.dataset.tab);
            });
        });

        // 手机注册表单提交
        document.getElementById('phone-register-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.handlePhoneRegister();
        });

        // 邮箱注册表单提交
        document.getElementById('email-register-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.handleEmailRegister();
        });

        // 检测手机号是否已注册
        document.getElementById('check-phone').addEventListener('click', () => {
            this.checkPhoneExistence();
        });

        // 发送手机验证码
        document.getElementById('send-phone-captcha').addEventListener('click', () => {
            this.sendPhoneCaptcha();
        });
    }

    switchTab(tab) {
        // 更新标签状态
        document.querySelectorAll('.register-tab').forEach(t => {
            t.classList.toggle('active', t.dataset.tab === tab);
        });

        // 更新表单显示
        document.querySelectorAll('.register-form').forEach(form => {
            form.classList.toggle('active', form.id === `${tab}-register-form`);
        });

        this.currentTab = tab;
    }

    async handlePhoneRegister() {
        const phone = document.getElementById('phone').value;
        const captcha = document.getElementById('phone-captcha').value;
        const password = document.getElementById('phone-password').value;
        const nickname = document.getElementById('phone-nickname').value;

        // 验证输入
        if (!this.validatePhone(phone)) {
            this.showError('phone-error', '请输入正确的手机号码');
            return;
        }

        if (!captcha) {
            this.showError('phone-captcha-error', '请输入验证码');
            return;
        }

        if (!this.validatePassword(password)) {
            this.showError('phone-password-error', '密码长度至少6位');
            return;
        }

        if (!nickname.trim()) {
            this.showError('phone-nickname-error', '请输入昵称');
            return;
        }

        // 禁用注册按钮
        const registerBtn = document.getElementById('phone-register-btn');
        registerBtn.disabled = true;
        registerBtn.textContent = '注册中...';

        try {
            const params = new URLSearchParams();
            params.append('phone', phone);
            params.append('captcha', captcha);
            params.append('password', password);
            params.append('nickname', nickname);

            const response = await fetch('/api/netease/register/cellphone', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });

            const result = await response.json();

            if (result.code === 200) {
                this.handleRegisterSuccess(result);
            } else {
                this.showError('phone-error', result.message || '注册失败');
            }
        } catch (error) {
            console.error('手机注册失败:', error);
            this.showError('phone-error', '注册失败，请检查网络连接');
        } finally {
            registerBtn.disabled = false;
            registerBtn.textContent = '注册';
        }
    }

    async handleEmailRegister() {
        console.log('=== 开始处理邮箱注册 ===');
        const email = document.getElementById('email').value;
        const password = document.getElementById('email-password').value;
        const nickname = document.getElementById('email-nickname').value;

        console.log('注册信息:');
        console.log('  邮箱:', email);
        console.log('  密码长度:', password ? password.length : 0);
        console.log('  昵称:', nickname);

        // 验证输入
        if (!this.validateEmail(email)) {
            console.log('✗ 邮箱格式验证失败');
            this.showError('email-error', '请输入正确的邮箱地址');
            return;
        }

        if (!this.validatePassword(password)) {
            console.log('✗ 密码验证失败');
            this.showError('email-password-error', '密码长度至少6位');
            return;
        }

        if (!nickname.trim()) {
            console.log('✗ 昵称验证失败');
            this.showError('email-nickname-error', '请输入昵称');
            return;
        }

        console.log('✓ 输入验证通过');

        // 禁用注册按钮
        const registerBtn = document.getElementById('email-register-btn');
        registerBtn.disabled = true;
        registerBtn.textContent = '注册中...';

        try {
            const params = new URLSearchParams();
            params.append('email', email);
            params.append('password', password);
            params.append('nickname', nickname);

            console.log('发送注册请求到: /api/netease/register');
            console.log('请求参数:', params.toString());

            const response = await fetch('/api/netease/register', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });

            console.log('收到响应，状态码:', response.status);
            const result = await response.json();
            console.log('响应数据:', JSON.stringify(result, null, 2));

            if (result.code === 200) {
                console.log('✓ 注册成功');
                this.handleRegisterSuccess(result);
            } else {
                console.log('✗ 注册失败');
                console.log('  错误码:', result.code);
                console.log('  错误信息:', result.message);
                this.showError('email-error', result.message || '注册失败');
            }
        } catch (error) {
            console.error('✗ 邮箱注册失败:', error);
            console.error('  错误详情:', error.message);
            this.showError('email-error', '注册失败，请检查网络连接');
        } finally {
            registerBtn.disabled = false;
            registerBtn.textContent = '注册';
        }
        console.log('=== 邮箱注册处理完成 ===');
    }

    async checkPhoneExistence() {
        const phone = document.getElementById('phone').value;
        
        if (!this.validatePhone(phone)) {
            this.showError('phone-error', '请输入正确的手机号码');
            return;
        }

        const checkBtn = document.getElementById('check-phone');
        checkBtn.disabled = true;
        checkBtn.textContent = '检测中...';

        try {
            const response = await fetch(`/api/netease/cellphone/existence/check?phone=${phone}`);
            const result = await response.json();

            if (result.code === 200) {
                if (result.data.exist === 1) {
                    this.showError('phone-error', '该手机号已注册');
                } else {
                    this.showSuccess('phone-success', '该手机号可以注册');
                }
            } else {
                this.showError('phone-error', result.message || '检测失败');
            }
        } catch (error) {
            console.error('检测手机号失败:', error);
            this.showError('phone-error', '检测失败，请检查网络连接');
        } finally {
            checkBtn.disabled = false;
            checkBtn.textContent = '检测是否已注册';
        }
    }

    async sendPhoneCaptcha() {
        const phone = document.getElementById('phone').value;
        
        if (!this.validatePhone(phone)) {
            this.showError('phone-error', '请输入正确的手机号码');
            return;
        }

        const sendBtn = document.getElementById('send-phone-captcha');
        sendBtn.disabled = true;
        sendBtn.textContent = '发送中...';

        try {
            // 使用POST请求发送验证码
            const params = new URLSearchParams();
            params.append('phone', phone);
            
            const response = await fetch('/api/netease/captcha/sent', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            });
            const result = await response.json();

            if (result.code === 200) {
                this.startCountdown(sendBtn);
                this.showSuccessMessage('验证码发送成功');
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

    handleRegisterSuccess(result) {
        // 保存登录信息到本地存储并更新导航栏
        if (result.data && result.data.cookie) {
            // 清洗cookie
            const cleanedCookie = cleanRegisterCookie(result.data.cookie);
            localStorage.setItem('netease_cookie', cleanedCookie);
            localStorage.setItem('netease_user_info', JSON.stringify(result.data));
            
            // 更新用户状态管理器
            if (window.userStatusManager) {
                window.userStatusManager.saveUserToStorage(result.data, cleanedCookie);
                window.userStatusManager.updateNavigationBar();
            }
        }

        // 显示注册成功消息
        alert('注册成功！正在跳转到首页...');
        
        // 跳转到首页
        window.location.href = 'index.jsp';
    }

    validatePhone(phone) {
        return /^1[3-9]\d{9}$/.test(phone);
    }

    validateEmail(email) {
        return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
    }

    validatePassword(password) {
        return password && password.length >= 6;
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

    showSuccess(elementId, message) {
        const successElement = document.getElementById(elementId);
        successElement.textContent = message;
        successElement.style.display = 'block';
        
        // 清除成功消息
        setTimeout(() => {
            successElement.style.display = 'none';
        }, 5000);
    }

    showSuccessMessage(message) {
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
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    new RegisterManager();
});