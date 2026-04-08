
    // 确保主题函数在全局可用
    if (typeof toggleTheme !== 'function') {
        console.warn('[Theme] toggleTheme 函数未加载，使用备用定义');
        window.toggleTheme = function() {
            const isDarkMode = document.body.classList.toggle('dark-mode');
            localStorage.setItem('theme_mode', isDarkMode ? 'dark' : 'light');
            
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
        };
    }
    if (typeof initTheme !== 'function') {
        window.initTheme = function() {
            const savedTheme = localStorage.getItem('theme_mode');
            const isDarkMode = savedTheme === 'dark';
            if (isDarkMode) {
                document.body.classList.add('dark-mode');
            }
            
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
        };
    }
    // 立即执行，检查是否在 Electron 环境中
    console.log('[Common.jsp] 文件开始加载');
    console.log('[Common.jsp] window.require:', typeof window.require);
    console.log('[Common.jsp] navigator.userAgent:', navigator.userAgent);
    console.log('[Common.jsp] common.js 已加载:', typeof window.playerState);

    // ============================================
    // 积分中心功能 - 独立模块，在第二台电脑上实现
    // 放在这里确保全局可用，不依赖 common.js 的加载
    // ============================================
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

    // ============================================
    // 积分商城功能 - 独立模块，在第二台电脑上实现
    // ============================================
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