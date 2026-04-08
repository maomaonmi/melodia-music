<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>个人中心</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f0f2f5; margin: 0; padding: 20px; }
        .profile-container { max-width: 800px; margin: 0 auto; background: #fff; border-radius: 15px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
        .header-bg { background: linear-gradient(135deg, #ec4141, #ff7878); height: 150px; }
        .user-info { position: relative; padding: 0 30px 30px; text-align: center; }
        .avatar { width: 120px; height: 120px; border-radius: 50%; border: 4px solid #fff; margin-top: -60px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        .nickname { font-size: 24px; font-weight: bold; margin: 10px 0; color: #333; }
        .level-badge { background: #eee; color: #666; font-size: 12px; padding: 2px 8px; border-radius: 10px; }
        .stats-bar { display: flex; justify-content: center; gap: 40px; margin: 25px 0; border-top: 1px solid #f0f0f0; border-bottom: 1px solid #f0f0f0; padding: 15px 0; }
        .stat-item { text-align: center; }
        .stat-value { font-weight: bold; font-size: 18px; display: block; }
        .stat-label { font-size: 12px; color: #999; }
        .detail-list { padding: 20px 40px; text-align: left; }
        .detail-row { margin-bottom: 12px; font-size: 14px; color: #555; }
        .detail-row label { color: #999; width: 80px; display: inline-block; }
        .logout-btn { color: #999; font-size: 13px; cursor: pointer; text-decoration: underline; margin-top: 20px; }
    </style>
</head>
<body>

<div class="profile-container">
    <div class="header-bg"></div>
    <div class="user-info">
        <img id="u-avatar" src="" class="avatar">
        <div class="nickname" id="u-name">加载中...</div>
        <span class="level-badge" id="u-level">Lv.--</span>
        
        <div class="stats-bar">
            <div class="stat-item"><span class="stat-value" id="s-listen">--</span><span class="stat-label">累计听歌</span></div>
            <div class="stat-item"><span class="stat-value" id="s-follow">--</span><span class="stat-label">关注</span></div>
            <div class="stat-item"><span class="stat-value" id="s-fans">--</span><span class="stat-label">粉丝</span></div>
        </div>

        <div class="detail-list">
            <div class="detail-row"><label>个人简介：</label><span id="d-sig">加载中...</span></div>
            <div class="detail-row"><label>账号ID：</label><span id="d-id">--</span></div>
            <div class="logout-btn" onclick="logout()">退出登录</div>
        </div>
    </div>
</div>

<script>
    // 1. 强力清洗 Cookie 函数
    function cleanCookie(raw) {
        if (!raw) return "";
        const parts = raw.split(/[;]\s*/);
        const essentialCookiesMap = new Map();
        const whiteList = ['MUSIC_U', '__csrf', 'NMTID', 'MUSIC_A_T', 'MUSIC_R_T', 'UAID', 'NUID'];
        
        parts.forEach(part => {
            if (part.includes('=')) {
                const [key, ...valueParts] = part.split('=');
                const trimmedKey = key.trim();
                const trimmedValue = valueParts.join('=').trim();
                if (whiteList.includes(trimmedKey) && trimmedValue) {
                    if (!essentialCookiesMap.has(trimmedKey) || trimmedValue.length > essentialCookiesMap.get(trimmedKey).length) {
                        essentialCookiesMap.set(trimmedKey, trimmedValue);
                    }
                }
            }
        });
        return Array.from(essentialCookiesMap).map(([k, v]) => `\${k}=\${v}`).join('; ');
    }

    // 2. 渲染 UI 函数 (增加极致容错)
    function renderUI(p) {
        console.log("执行最终渲染，使用的对象:", p);
        if (!p) return;

        // 头像兜底
        const defaultAvatar = 'https://p1.music.126.net/SUeqMM8HOIpHv9Nhl9qt9w==/109951165647004069.jpg';
        document.getElementById('u-avatar').src = p.avatarUrl || defaultAvatar;
        
        // 昵称逻辑：Profile昵称 > 账号名 > 默认昵称
        let name = p.nickname || p.userName || p.name || ("用户_" + (p.userId || p.id || ""));
        if (name.includes("1000_") || name === "undefined") name = "新用户";
        document.getElementById('u-name').innerText = name;
        
        // 等级和统计
        document.getElementById('u-level').innerText = "Lv." + (p.level || 0);
        document.getElementById('s-listen').innerText = p.listenSongs || 0;
        document.getElementById('s-follow').innerText = p.follows || p.followCount || 0;
        document.getElementById('s-fans').innerText = p.followeds || p.fansCount || 0;
        
        // 签名和ID
        document.getElementById('d-sig').innerText = p.signature || '该用户很懒，还没设置签名';
        document.getElementById('d-id').innerText = p.userId || p.id || '--';
    }

    // 3. 核心加载函数
    async function loadDetail() {
        const rawCookie = localStorage.getItem('netease_cookie');
        const userInfoCache = JSON.parse(localStorage.getItem('netease_user_info') || '{}');

        if (!rawCookie) {
            alert("请先登录");
            window.location.href = 'login.jsp';
            return;
        }

        // 默认显示缓存 ID
        const uid = userInfoCache.userId || userInfoCache.id || "17375608698";
        
        // 如果缓存里有旧昵称先展示
        if (userInfoCache.nickname) renderUI(userInfoCache);

        console.log("=== 个人中心：发起详情请求 ===");

        try {
            const cookie = cleanCookie(rawCookie);
            const url = `/api/netease/user/detail?uid=\${uid}&cookie=\${encodeURIComponent(cookie)}&t=\${Date.now()}`;
            const res = await fetch(url);
            const result = await res.json();
            
            console.log("API 响应原始 payload:", result);

            // 深度融合逻辑：你的后端 data 就是一切
            let combinedData = {};

            // 这里的逻辑兼容了你后端“拍平”的数据结构
            if (result.data) {
                // 如果后端把 profile 藏在 data 里面
                if (result.data.profile) {
                    combinedData = { ...result.data.profile, ...result.data };
                } 
                // 如果后端直接把资料写在 data 根部 (你的情况)
                else {
                    combinedData = result.data;
                }
            } else if (result.profile) {
                combinedData = { ...result, ...result.profile };
            }

            // 强行补全 ID，防止渲染失败
            if (!combinedData.userId && !combinedData.id) combinedData.userId = uid;

            if (Object.keys(combinedData).length > 2) { // 简单判断是否有有效内容
                renderUI(combinedData);
                // 更新缓存
                localStorage.setItem('netease_user_info', JSON.stringify(combinedData));
            } else {
                console.warn("未能获取到有效资料，可能账号太新或Cookie受限");
            }

        } catch (e) {
            console.error("加载失败:", e);
        }
    }

    function logout() {
        if(confirm("退出登录？")) {
            localStorage.clear();
            window.location.href = 'login.jsp';
        }
    }

    window.onload = loadDetail;
</script>
</body>
</html>