<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>登录 - 云音乐项目</title>
    <style>
        body { font-family: 'Microsoft YaHei', sans-serif; background: #f5f5f7; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .login-card { background: #fff; padding: 40px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); text-align: center; width: 320px; }
        h2 { color: #333; margin-bottom: 20px; }
        #qr-container { width: 200px; height: 200px; margin: 0 auto; background: #eee; border-radius: 8px; position: relative; display: flex; align-items: center; justify-content: center; }
        #qr-container img { width: 100%; height: 100%; border-radius: 8px; }
        .status-text { margin-top: 20px; color: #666; font-size: 14px; }
        .refresh-btn { margin-top: 15px; color: #ec4141; cursor: pointer; display: none; font-size: 13px; }
        .loading-spinner { border: 3px solid #f3f3f3; border-top: 3px solid #ec4141; border-radius: 50%; width: 30px; height: 30px; animation: spin 1s linear infinite; }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
    </style>
</head>
<body>

<div class="login-card">
    <h2>扫码登录</h2>
    <div id="qr-container">
        <div class="loading-spinner"></div>
    </div>
    <div class="status-text" id="status-msg">正在初始化...</div>
    <div class="refresh-btn" id="refresh-btn" onclick="initLogin()">二维码已过期，点击刷新</div>
</div>

<script>
    let checkTimer = null;

    // 1. 强力清洗 Cookie 函数
    function cleanCookie(raw) {
        if (!raw) return "";
        const parts = raw.split(/[;]\s*/);
        const whiteList = ['MUSIC_U', '__csrf', 'NMTID', 'MUSIC_A_T', 'MUSIC_R_T'];
        const map = new Map();
        parts.forEach(p => {
            if (p.includes('=')) {
                const [k, v] = p.split('=');
                if (whiteList.includes(k.trim())) map.set(k.trim(), v.trim());
            }
        });
        return Array.from(map).map(([k,v]) => `\${k}=\${v}`).join('; ');
    }

    // 2. 初始化登录流程
    async function initLogin() {
        document.getElementById('refresh-btn').style.display = 'none';
        document.getElementById('status-msg').innerText = "获取二维码中...";
        
        try {
            // 获取 Key
            const resKey = await fetch('/api/netease/login/qr/key?t=' + Date.now());
            const dataKey = await resKey.json();
            const unikey = dataKey.data?.unikey || dataKey.unikey;

            // 生成二维码
            const resImg = await fetch(`/api/netease/login/qr/create?key=\${unikey}&qrimg=1&t=\${Date.now()}`);
            const dataImg = await resImg.json();
            const qrimg = dataImg.data?.qrimg || dataImg.qrimg;

            document.getElementById('qr-container').innerHTML = `<img src="\${qrimg}">`;
            startCheck(unikey);
        } catch (e) {
            document.getElementById('status-msg').innerText = "初始化失败";
        }
    }

    // 3. 轮询状态
    function startCheck(key) {
        if(checkTimer) clearInterval(checkTimer);
        checkTimer = setInterval(async () => {
            const res = await fetch(`/api/netease/login/qr/check?key=\${key}&t=\${Date.now()}`);
            const result = await res.json();
            
            const msg = document.getElementById('status-msg');
            if (result.code === 800) {
                msg.innerText = "二维码已失效";
                document.getElementById('refresh-btn').style.display = 'block';
                clearInterval(checkTimer);
            } else if (result.code === 802) {
                msg.innerText = "扫码成功，请在手机确认";
            } else if (result.code === 803) {
                msg.innerText = "授权成功，正在同步资料...";
                clearInterval(checkTimer);
                handleSuccess(result.cookie);
            }
        }, 2000);
    }

    // 4. 登录成功后的处理
    async function handleSuccess(rawCookie) {
        const cookie = cleanCookie(rawCookie);
        localStorage.setItem('netease_cookie', cookie);

        try {
            // 补全资料逻辑
            const res = await fetch(`/api/netease/login/status?cookie=\${encodeURIComponent(cookie)}&t=\${Date.now()}`);
            const status = await res.json();
            const data = status.data?.data || status.data || status;
            
            if (data.profile) {
                localStorage.setItem('netease_user_info', JSON.stringify(data.profile));
            } else {
                // 如果 profile 还是 null，用 account ID 强行请求一次 detail
                const uid = data.account?.id;
                const detailRes = await fetch(`/api/netease/user/detail?uid=\${uid}&cookie=\${encodeURIComponent(cookie)}`);
                const detailData = await detailRes.json();
                const profile = detailData.data?.profile || detailData.profile;
                localStorage.setItem('netease_user_info', JSON.stringify(profile || {nickname: '新用户', userId: uid}));
            }
            window.location.href = 'test-profile.jsp';
        } catch (e) {
            window.location.href = 'test-profile.jsp'; // 即使失败也跳转，让详情页重试
        }
    }

    window.onload = initLogin;
</script>
</body>
</html>