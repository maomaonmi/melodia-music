/**
 * Onboarding 检查模块
 * 在页面加载时检查用户是否完成 onboarding，如未完成则跳转
 */

(function() {
    // 获取用户 ID
    function getUserId() {
        // 从 URL 参数获取
        const urlParams = new URLSearchParams(window.location.search);
        const uid = urlParams.get('uid');
        if (uid) return uid;
        
        // 从 localStorage 获取
        return localStorage.getItem('userId');
    }
    
    // 检查是否应该显示 onboarding
    async function checkOnboarding() {
        const uid = getUserId();
        
        // 没有用户 ID，不检查
        if (!uid) {
            console.log('[Onboarding] 未登录用户，跳过检查');
            return;
        }
        
        // 检查 URL 参数，如果是 onboarding 页面，不跳转
        if (window.location.pathname.includes('onboarding')) {
            console.log('[Onboarding] 当前在 onboarding 页面');
            return;
        }
        
        // 检查 localStorage 中的完成状态
        const completed = localStorage.getItem('onboarding_completed_' + uid);
        
        if (completed === 'true') {
            console.log('[Onboarding] 用户已完成 onboarding');
            return;
        }
        
        // 检查 Vue 开发服务器是否可用
        try {
            const response = await fetch('http://localhost:5173/onboarding/', {
                method: 'HEAD',
                mode: 'no-cors'
            });
            console.log('[Onboarding] Vue 开发服务器可用');
        } catch (error) {
            console.warn('[Onboarding] Vue 开发服务器未启动，跳过跳转');
            console.warn('[Onboarding] 请运行：start-onboarding.bat');
            return;
        }
        
        // 未完成且服务器可用，跳转到 onboarding 页面
        console.log('[Onboarding] 用户未完成 onboarding，跳转...');
        
        // 保存当前页面，完成后返回
        localStorage.setItem('onboarding_return_url', window.location.href);
        
        // 跳转到 onboarding
        window.location.href = `/onboarding.jsp?uid=${uid}`;
    }
    
    // 页面加载时检查
    document.addEventListener('DOMContentLoaded', function() {
        // 延迟检查，确保其他脚本已加载
        setTimeout(checkOnboarding, 100);
    });
    
    // 导出全局函数，供其他页面调用
    window.OnboardingCheck = {
        check: checkOnboarding,
        getUserId: getUserId
    };
    
})();
