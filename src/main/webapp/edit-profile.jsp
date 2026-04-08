<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑个人资料 - Vibe Music</title>
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <!-- 编辑资料页面特定样式 -->
    <style type="text/css">
        .edit-profile-container {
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
        
        .edit-profile-container::before {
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
        
        .edit-profile-box {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            box-shadow: 
                0 8px 32px rgba(0, 0, 0, 0.1),
                0 0 0 1px rgba(255, 255, 255, 0.2);
            width: 100%;
            max-width: 600px;
            padding: 40px;
            position: relative;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .edit-profile-header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .edit-profile-title {
            font-size: 24px;
            color: #333;
            font-weight: 500;
            margin-bottom: 8px;
        }
        
        .edit-profile-subtitle {
            color: #666;
            font-size: 14px;
        }
        
        .avatar-upload-section {
            display: flex;
            flex-direction: column;
            align-items: center;
            margin-bottom: 30px;
            padding: 30px;
            background: rgba(102, 126, 234, 0.05);
            border-radius: 16px;
            border: 2px dashed rgba(102, 126, 234, 0.2);
        }
        
        .current-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid rgba(24, 144, 255, 0.2);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
            margin-bottom: 20px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .current-avatar:hover {
            transform: scale(1.05);
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
        }
        
        .upload-btn {
            padding: 10px 24px;
            background: linear-gradient(45deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .upload-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.4);
        }
        
        .form-section {
            margin-bottom: 24px;
        }
        
        .form-section-title {
            font-size: 16px;
            font-weight: 500;
            color: #333;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 2px solid rgba(102, 126, 234, 0.1);
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 16px;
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
            border-color: #667eea;
            background-color: white;
            box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.1);
        }
        
        .form-select {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s;
            background-color: #fafafa;
            cursor: pointer;
        }
        
        .form-select:focus {
            outline: none;
            border-color: #667eea;
            background-color: white;
            box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.1);
        }
        
        .form-textarea {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s;
            background-color: #fafafa;
            resize: vertical;
            min-height: 100px;
        }
        
        .form-textarea:focus {
            outline: none;
            border-color: #667eea;
            background-color: white;
            box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.1);
        }
        
        .save-btn {
            width: 100%;
            padding: 14px;
            background: linear-gradient(45deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 20px;
        }
        
        .save-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.4);
        }
        
        .save-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
            transform: none;
        }
        
        .cancel-btn {
            width: 100%;
            padding: 14px;
            background: transparent;
            color: #666;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 12px;
        }
        
        .cancel-btn:hover {
            background: #f5f5f5;
            border-color: #d0d0d0;
        }
        
        .error-message {
            color: #ff4d4f;
            font-size: 12px;
            margin-top: 5px;
            display: none;
        }
        
        .success-message {
            color: #52c41a;
            font-size: 12px;
            margin-top: 5px;
            display: none;
        }
        
        .loading {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 2px solid #f3f3f3;
            border-top: 2px solid #667eea;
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
    <div class="edit-profile-container">
        <div class="edit-profile-box">
            <div class="edit-profile-header">
                <h1 class="edit-profile-title">编辑个人资料</h1>
                <p class="edit-profile-subtitle">更新您的头像和个人信息</p>
            </div>
            
            <!-- 头像上传区域 -->
            <div class="avatar-upload-section">
                <img id="current-avatar" class="current-avatar" src="https://picsum.photos/120/120?random=1" alt="当前头像" onclick="document.getElementById('avatar-file').click()">
                <input type="file" id="avatar-file" accept="image/*" style="display: none;" onchange="handleAvatarSelect(event)">
                <button type="button" class="upload-btn" onclick="document.getElementById('avatar-file').click()">
                    <span>📷</span>
                    <span>更换头像</span>
                </button>
                <div id="avatar-error" class="error-message"></div>
                <div id="avatar-success" class="success-message"></div>
            </div>
            
            <!-- 用户信息表单 -->
            <form id="edit-profile-form">
                <!-- 基本信息 -->
                <div class="form-section">
                    <h3 class="form-section-title">基本信息</h3>
                    <div class="form-grid">
                        <div class="form-group">
                            <label class="form-label">昵称</label>
                            <input type="text" class="form-input" id="nickname" placeholder="请输入昵称" maxlength="30">
                            <div id="nickname-error" class="error-message"></div>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">性别</label>
                            <select class="form-select" id="gender">
                                <option value="">请选择</option>
                                <option value="0">保密</option>
                                <option value="1">男性</option>
                                <option value="2">女性</option>
                            </select>
                        </div>
                    </div>
                </div>
                
                <!-- 生日和地区 -->
                <div class="form-section">
                    <h3 class="form-section-title">生日和地区</h3>
                    <div class="form-grid">
                        <div class="form-group">
                            <label class="form-label">出生日期</label>
                            <input type="date" class="form-input" id="birthday">
                            <div id="birthday-error" class="error-message"></div>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">省份</label>
                            <select class="form-select" id="province" onchange="loadCities()">
                                <option value="">请选择</option>
                                <option value="110000">北京市</option>
                                <option value="310000">上海市</option>
                                <option value="440000">广东省</option>
                                <option value="330000">浙江省</option>
                                <option value="320000">江苏省</option>
                                <option value="420000">湖北省</option>
                                <option value="430000">湖南省</option>
                                <option value="410000">河南省</option>
                                <option value="370000">山东省</option>
                                <option value="410000">安徽省</option>
                                <option value="340000">江西省</option>
                                <option value="350000">福建省</option>
                                <option value="500000">重庆市</option>
                                <option value="510000">四川省</option>
                                <option value="520000">贵州省</option>
                                <option value="530000">云南省</option>
                                <option value="540000">西藏自治区</option>
                                <option value="610000">陕西省</option>
                                <option value="620000">甘肃省</option>
                                <option value="630000">青海省</option>
                                <option value="640000">宁夏回族自治区</option>
                                <option value="650000">新疆维吾尔自治区</option>
                                <option value="210000">辽宁省</option>
                                <option value="220000">吉林省</option>
                                <option value="230000">黑龙江省</option>
                                <option value="140000">山西省</option>
                                <option value="150000">内蒙古自治区</option>
                                <option value="360000">江西省</option>
                                <option value="450000">广西壮族自治区</option>
                                <option value="460000">海南省</option>
                                <option value="810000">香港特别行政区</option>
                                <option value="820000">澳门特别行政区</option>
                                <option value="710000">台湾省</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">城市</label>
                            <select class="form-select" id="city">
                                <option value="">请先选择省份</option>
                            </select>
                        </div>
                    </div>
                </div>
                
                <!-- 个人签名 -->
                <div class="form-section">
                    <h3 class="form-section-title">个人签名</h3>
                    <div class="form-group">
                        <label class="form-label">签名</label>
                        <textarea class="form-textarea" id="signature" placeholder="介绍一下你自己..." maxlength="200"></textarea>
                        <div id="signature-error" class="error-message"></div>
                    </div>
                </div>
                
                <!-- 操作按钮 -->
                <button type="submit" class="save-btn" id="save-btn">保存修改</button>
                <button type="button" class="cancel-btn" onclick="window.location.href='profile.jsp'">取消</button>
            </form>
        </div>
    </div>
    
    <!-- 引入编辑资料相关JavaScript -->
    <script src="static/js/edit-profile.js"></script>
</body>
</html>