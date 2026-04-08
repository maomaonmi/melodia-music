<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="../common.jsp" %>

<style>
    /* 覆盖 common.jsp 的样式，让可视化器填满主内容区域 */
    .main-content {
        position: fixed;
        top: 0;
        left: 200px; /* 侧边栏宽度 */
        right: 0;
        bottom: 80px; /* 播放器高度 */
        margin-left: 0 !important; /* 侧边栏宽度 */
        overflow: hidden;
        background: #020205;
    }
    
    /* 隐藏原来的内容区域 */
    .content-wrapper {
        display: none;
    }
    
    /* 可视化器容器 */
    #stellar-visualizer {
        width: 100%;
        height: 100%;
        border: none;
    }
    
    /* 显示/隐藏按钮 */
    .toggle-common-btn {
        position: fixed;
        top: 20px;
        right: 20px;
        z-index: 10000;
        background: rgba(0, 0, 0, 0.8);
        border: 1px solid rgba(255, 255, 255, 0.2);
        color: #00ffff;
        padding: 10px 20px;
        border-radius: 8px;
        cursor: pointer;
        font-size: 14px;
        transition: all 0.3s ease;
        backdrop-filter: blur(10px);
    }
    
    .toggle-common-btn:hover {
        background: rgba(0, 255, 255, 0.2);
        border-color: #00ffff;
    }
    
    /* 隐藏状态 */
    body.common-hidden .sidebar,
    body.common-hidden .player-bar,
    body.common-hidden .quick-nav-bar,
    body.common-hidden .top-bar {
        display: none !important;
    }
    
    body.common-hidden .main-content {
        left: 0;
        top: 0;
        bottom: 0;
    }
</style>

<!-- 显示/隐藏按钮 -->
<button class="toggle-common-btn" id="toggleCommonBtn" onclick="toggleCommonComponents()">隐藏播放器</button>

<!-- 主内容区域 - 放置可视化器 -->
<div class="main-content">
    <iframe src="./dist/index.html" id="stellar-visualizer"></iframe>
</div>

<script>
    let isCommonVisible = true;
    
    function toggleCommonComponents() {
        const btn = document.getElementById('toggleCommonBtn');
        isCommonVisible = !isCommonVisible;
        
        if (isCommonVisible) {
            document.body.classList.remove('common-hidden');
            btn.textContent = '隐藏播放器';
        } else {
            document.body.classList.add('common-hidden');
            btn.textContent = '显示播放器';
        }
    }
    
    // 高亮当前导航项
    document.addEventListener('DOMContentLoaded', function() {
        const navStellar = document.getElementById('nav-stellar');
        if (navStellar) {
            navStellar.classList.add('active');
        }
    });
</script>
