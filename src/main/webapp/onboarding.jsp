<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI 音乐 onboarding</title>
    <link rel="icon" href="${pageContext.request.contextPath}/onboarding/favicon.ico">
    <style>
        /* 加载提示样式 */
        #loading {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
            color: #fff;
            font-size: 18px;
            z-index: 9999;
        }
        body, html {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            overflow: hidden;
        }
    </style>
</head>
<body>
    <div id="loading">
        <div style="text-align: center;">
            <div style="font-size: 24px; margin-bottom: 20px;">🎵</div>
            <div>正在加载 AI 音乐向导...</div>
            <div style="font-size: 12px; margin-top: 10px; opacity: 0.7;">
                如果长时间未加载，请检查 Vue 开发服务器是否启动
            </div>
        </div>
    </div>
    
    <!-- 使用 iframe 嵌入 Vue 开发服务器 -->
    <iframe 
        id="vue-frame"
        src="http://localhost:5173/onboarding/?uid=${param.uid}&embedded=true" 
        style="width: 100%; height: 100%; border: none; position: fixed; top: 0; left: 0; display: none;"
        onload="onFrameLoad()"
    ></iframe>
    
    <script>
        function onFrameLoad() {
            console.log('[Onboarding JSP] iframe 加载完成');
            document.getElementById('loading').style.display = 'none';
            document.getElementById('vue-frame').style.display = 'block';
        }
        
        // 超时处理：如果 5 秒还没加载完，显示提示
        setTimeout(function() {
            const frame = document.getElementById('vue-frame');
            if (frame.style.display === 'none') {
                document.getElementById('loading').innerHTML = 
                    '<div style="text-align: center; color: #ff6b6b;">' +
                    '<h3>⚠️ 加载超时</h3>' +
                    '<p style="margin: 20px 0;">Vue 开发服务器可能未启动</p>' +
                    '<p style="font-size: 14px; background: rgba(255,255,255,0.1); padding: 15px; border-radius: 8px;">' +
                    '请运行以下命令启动：<br>' +
                    '<code style="color: #4ecdc4;">start-onboarding.bat</code><br>' +
                    '或<br>' +
                    '<code style="color: #4ecdc4;">cd ai-music-onboarding && npm run dev:integration</code>' +
                    '</p>' +
                    '<p style="font-size: 12px; margin-top: 20px; opacity: 0.7;">' +
                    '然后刷新此页面' +
                    '</p>' +
                    '</div>';
            }
        }, 5000);
    </script>
</body>
</html>
