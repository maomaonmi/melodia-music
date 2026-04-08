<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 登录页面特定样式 -->
    <style type="text/css">
        .login-container {
            min-height: 100vh;
            background: 
                linear-gradient(135deg, rgba(102, 126, 234, 0.15) 0%, rgba(118, 75, 162, 0.15) 100%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%);
            background-size: 100% 100%, 30px 30px, 30px 30px;
            background-position: 0 0, 0 0, 15px 15px;
            backdrop-filter: blur(10px);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            position: relative;
            overflow: hidden;
        }
        
        .login-container::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: 
                radial-gradient(circle at 30% 30%, rgba(102, 126, 234, 0.3) 0%, transparent 50%),
                radial-gradient(circle at 70% 70%, rgba(118, 75, 162, 0.3) 0%, transparent 50%),
                radial-gradient(circle at 50% 20%, rgba(255, 255, 255, 0.1) 0%, transparent 50%);
            animation: float 20s ease-in-out infinite;
            z-index: -1;
        }
        
        @keyframes float {
            0%, 100% { transform: translate(0, 0) rotate(0deg); }
            25% { transform: translate(-10px, -10px) rotate(1deg); }
            50% { transform: translate(5px, 5px) rotate(-1deg); }
            75% { transform: translate(10px, -5px) rotate(1deg); }
        }
        
        .login-box {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            box-shadow: 
                0 8px 32px rgba(0, 0, 0, 0.1),
                0 0 0 1px rgba(255, 255, 255, 0.2);
            width: 100%;
            max-width: 400px;
            padding: 40px;
            position: relative;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .login-logo {
            font-size: 32px;
            color: #722ed1;
            font-weight: 600;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        .login-title {
            font-size: 24px;
            color: #333;
            font-weight: 500;
            margin-bottom: 5px;
        }
        
        .login-subtitle {
            color: #666;
            font-size: 14px;
        }
        
        .login-tabs {
            display: flex;
            margin-bottom: 20px;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .login-tab {
            flex: 1;
            text-align: center;
            padding: 12px;
            cursor: pointer;
            color: #666;
            font-size: 14px;
            border-bottom: 2px solid transparent;
            transition: all 0.3s;
        }
        
        .login-tab.active {
            color: #722ed1;
            border-bottom-color: #722ed1;
        }
        
        .login-form {
            display: none;
        }
        
        .login-form.active {
            display: block;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-size: 14px;
            font-weight: 500;
        }
        
        .form-input {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s;
            background-color: #fafafa;
        }
        
        .form-input:focus {
            outline: none;
            border-color: #722ed1;
            background-color: white;
            box-shadow: 0 0 0 2px rgba(114, 46, 209, 0.1);
        }
        
        .form-input.error {
            border-color: #ff4d4f;
        }
        
        .captcha-group {
            display: flex;
            gap: 10px;
        }
        
        .captcha-input {
            flex: 1;
        }
        
        .captcha-btn {
            padding: 0 16px;
            background: #f0f0f0;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            white-space: nowrap;
        }
        
        .captcha-btn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }
        
        .login-btn {
            width: 100%;
            padding: 12px;
            background: #722ed1;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .login-btn:hover {
            background: #5a25b3;
        }
        
        .login-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
        }
        
        .login-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 20px;
            font-size: 14px;
        }
        
        .guest-login {
            color: #722ed1;
            cursor: pointer;
            text-decoration: none;
        }
        
        .register-link {
            color: #666;
            text-decoration: none;
        }
        
        .register-link:hover {
            color: #722ed1;
        }
        
        .error-message {
            color: #ff4d4f;
            font-size: 12px;
            margin-top: 5px;
            display: none;
        }
        
        .qr-code-container {
            text-align: center;
            padding: 20px 0;
        }
        
        .qr-code {
            width: 200px;
            height: 200px;
            margin: 0 auto 20px;
            border: 1px solid #f0f0f0;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: white;
        }
        
        .qr-status {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .qr-refresh {
            color: #722ed1;
            cursor: pointer;
            font-size: 14px;
        }
        
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 2px solid #f3f3f3;
            border-top: 2px solid #722ed1;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .hidden {
            display: none;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-box">
            <div class="login-header">
                <div class="login-logo">
                    <span>🎵</span>
                    <span>Vibe Music</span>
                </div>
                <h2 class="login-title">欢迎回来</h2>
                <p class="login-subtitle">请选择登录方式</p>
            </div>
            
            <div class="login-tabs">
                <div class="login-tab active" data-tab="phone">手机登录</div>
                <div class="login-tab" data-tab="email">邮箱登录</div>
                <div class="login-tab" data-tab="qr">扫码登录</div>
            </div>
            
            <!-- 手机登录表单 -->
            <form id="phone-login-form" class="login-form active">
                <div class="form-group">
                    <label class="form-label">手机号码</label>
                    <input type="tel" class="form-input" id="phone" placeholder="请输入手机号码" required>
                    <div class="error-message" id="phone-error"></div>
                </div>
                
                <div class="form-group">
                    <label class="form-label">验证码登录（必须）</label>
                    <div class="captcha-group">
                        <input type="text" class="form-input captcha-input" id="phone-captcha" placeholder="请输入验证码" required>
                        <button type="button" class="captcha-btn" id="send-captcha">发送验证码</button>
                    </div>
                    <div class="error-message" id="phone-captcha-error"></div>
                </div>
                
                <div class="form-group">
                    <label class="form-label">密码（可选）</label>
                    <input type="password" class="form-input" id="phone-password" placeholder="请输入密码（可选）">
                    <div class="error-message" id="phone-password-error"></div>
                </div>
                
                <button type="submit" class="login-btn" id="phone-login-btn">登录</button>
            </form>
            
            <!-- 邮箱登录表单 -->
            <form id="email-login-form" class="login-form">
                <div class="form-group">
                    <label class="form-label">邮箱地址</label>
                    <input type="email" class="form-input" id="email" placeholder="请输入邮箱地址" required>
                    <div class="error-message" id="email-error"></div>
                </div>
                
                <div class="form-group">
                    <label class="form-label">密码</label>
                    <input type="password" class="form-input" id="email-password" placeholder="请输入密码" required>
                    <div class="error-message" id="email-password-error"></div>
                </div>
                
                <button type="submit" class="login-btn" id="email-login-btn">登录</button>
            </form>
            
            <!-- 二维码登录 -->
            <div id="qr-login-form" class="login-form">
                <div class="qr-code-container">
                    <div class="qr-status" id="qr-status">正在生成二维码...</div>
                    <div class="qr-code" id="qr-code">
                        <div class="loading"></div>
                    </div>
                    <div class="qr-refresh" id="qr-refresh">刷新二维码</div>
                </div>
            </div>
            
            <div class="login-options">
                <a href="#" class="guest-login" id="guest-login">游客登录</a>
                <a href="register.jsp" class="register-link">没有账号？立即注册</a>
            </div>
        </div>
    </div>
    
    <!-- 引入登录相关JavaScript -->
    <script src="static/js/login.js"></script>
</body>
</html>