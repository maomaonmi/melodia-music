<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>上传声音 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    <style>
        .upload-page {
            padding: 20px;
            max-width: 800px;
            margin: 0 auto;
        }
        
        .upload-header {
            margin-bottom: 24px;
        }
        
        .upload-header h1 {
            font-size: 28px;
            color: #333;
            margin-bottom: 8px;
        }
        
        .upload-header p {
            color: #666;
            font-size: 14px;
        }
        
        .upload-form {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 500;
            color: #333;
            margin-bottom: 8px;
        }
        
        .form-label .required {
            color: #ec4141;
            margin-left: 4px;
        }
        
        .form-input {
            width: 100%;
            padding: 10px 14px;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            font-size: 14px;
            outline: none;
            transition: all 0.2s ease;
            box-sizing: border-box;
        }
        
        .form-input:focus {
            border-color: #ec4141;
            box-shadow: 0 0 0 2px rgba(236, 65, 65, 0.1);
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
        }
        
        .form-select {
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 12 12'%3E%3Cpath fill='%23666' d='M6 8L1 3h10z'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 12px center;
            padding-right: 36px;
        }
        
        .file-upload {
            border: 2px dashed #e5e7eb;
            border-radius: 12px;
            padding: 40px 20px;
            text-align: center;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        
        .file-upload:hover {
            border-color: #ec4141;
            background: #fafafa;
        }
        
        .file-upload.dragover {
            border-color: #ec4141;
            background: #fff5f5;
        }
        
        .file-upload-icon {
            font-size: 48px;
            margin-bottom: 12px;
        }
        
        .file-upload-text {
            color: #666;
            font-size: 14px;
        }
        
        .file-upload-hint {
            color: #999;
            font-size: 12px;
            margin-top: 8px;
        }
        
        .file-selected {
            display: none;
            align-items: center;
            gap: 12px;
            padding: 16px;
            background: #f5f5f5;
            border-radius: 8px;
            margin-top: 12px;
        }
        
        .file-selected.show {
            display: flex;
        }
        
        .file-selected-icon {
            font-size: 24px;
        }
        
        .file-selected-info {
            flex: 1;
        }
        
        .file-selected-name {
            font-size: 14px;
            color: #333;
        }
        
        .file-selected-size {
            font-size: 12px;
            color: #999;
        }
        
        .file-selected-remove {
            color: #999;
            cursor: pointer;
            font-size: 18px;
        }
        
        .file-selected-remove:hover {
            color: #ec4141;
        }
        
        .cover-preview {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .cover-preview-img {
            width: 100px;
            height: 100px;
            border-radius: 8px;
            object-fit: cover;
            background: #f5f5f5;
        }
        
        .cover-preview-btn {
            padding: 8px 16px;
            background: #f5f5f5;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        
        .cover-preview-btn:hover {
            background: #eee;
        }
        
        .form-row {
            display: flex;
            gap: 16px;
        }
        
        .form-row .form-group {
            flex: 1;
        }
        
        .form-checkbox {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .form-checkbox input {
            width: 18px;
            height: 18px;
            accent-color: #ec4141;
        }
        
        .form-checkbox label {
            font-size: 14px;
            color: #333;
            cursor: pointer;
        }
        
        .submit-btn {
            width: 100%;
            padding: 14px;
            background: #ec4141;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.2s ease;
        }
        
        .submit-btn:hover {
            background: #d63636;
        }
        
        .submit-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
        }
        
        .login-tip {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .login-tip i {
            font-size: 48px;
            margin-bottom: 16px;
            display: block;
        }
        
        .login-tip a {
            color: #ec4141;
        }
        
        .upload-progress {
            display: none;
            margin-top: 20px;
        }
        
        .upload-progress.show {
            display: block;
        }
        
        .progress-bar {
            height: 8px;
            background: #f5f5f5;
            border-radius: 4px;
            overflow: hidden;
        }
        
        .progress-bar-fill {
            height: 100%;
            background: #ec4141;
            width: 0%;
            transition: width 0.3s ease;
        }
        
        .progress-text {
            text-align: center;
            margin-top: 8px;
            font-size: 13px;
            color: #666;
        }
        
        .my-podcasts {
            margin-top: 30px;
        }
        
        .my-podcasts-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        
        .my-podcast-item {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            background: white;
            border-radius: 8px;
            margin-bottom: 8px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
        }
        
        .my-podcast-cover {
            width: 48px;
            height: 48px;
            border-radius: 6px;
            object-fit: cover;
            margin-right: 12px;
        }
        
        .my-podcast-info {
            flex: 1;
        }
        
        .my-podcast-name {
            font-size: 14px;
            font-weight: 500;
            color: #333;
        }
        
        .my-podcast-count {
            font-size: 12px;
            color: #999;
        }
        
        .my-podcast-select {
            padding: 6px 12px;
            background: #ec4141;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="main-content">
            <div class="content-area">
                <div class="upload-page">
                    <div class="upload-header">
                        <h1>🎙️ 上传声音</h1>
                        <p>上传您的声音文件到播客</p>
                    </div>
                    
                    <div id="loginTip" class="login-tip" style="display: none;">
                        <i>🔒</i>
                        <p>请先<a href="login.jsp">登录</a>后上传声音</p>
                    </div>
                    
                    <div id="uploadForm" class="upload-form">
                        <div class="form-group">
                            <label class="form-label">选择播客<span class="required">*</span></label>
                            <select class="form-input form-select" id="voiceListId">
                                <option value="">加载中...</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">声音文件<span class="required">*</span></label>
                            <div class="file-upload" id="fileUpload">
                                <div class="file-upload-icon">📁</div>
                                <div class="file-upload-text">点击或拖拽文件到此处上传</div>
                                <div class="file-upload-hint">支持 MP3、WAV、M4A 等音频格式</div>
                            </div>
                            <input type="file" id="audioFile" accept="audio/*" style="display: none;">
                            <div class="file-selected" id="fileSelected">
                                <span class="file-selected-icon">🎵</span>
                                <div class="file-selected-info">
                                    <div class="file-selected-name" id="fileName"></div>
                                    <div class="file-selected-size" id="fileSize"></div>
                                </div>
                                <span class="file-selected-remove" onclick="removeFile()">✕</span>
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">声音名称<span class="required">*</span></label>
                            <input type="text" class="form-input" id="songName" placeholder="请输入声音名称">
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">声音介绍<span class="required">*</span></label>
                            <textarea class="form-input form-textarea" id="description" placeholder="请输入声音介绍"></textarea>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-label">分类<span class="required">*</span></label>
                                <select class="form-input form-select" id="categoryId">
                                    <option value="">请选择分类</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label">次级分类</label>
                                <select class="form-input form-select" id="secondCategoryId">
                                    <option value="">请选择次级分类</option>
                                </select>
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">封面</label>
                            <div class="cover-preview">
                                <img class="cover-preview-img" id="coverPreview" src="https://via.placeholder.com/100x100?text=🎙️">
                                <button type="button" class="cover-preview-btn" onclick="selectCover()">选择图片</button>
                            </div>
                            <input type="file" id="coverFile" accept="image/*" style="display: none;">
                        </div>
                        
                        <div class="form-group">
                            <div class="form-checkbox">
                                <input type="checkbox" id="privacy">
                                <label for="privacy">设为隐私声音</label>
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <div class="form-checkbox">
                                <input type="checkbox" id="autoPublish">
                                <label for="autoPublish">发布动态</label>
                            </div>
                        </div>
                        
                        <div class="form-group" id="autoPublishTextGroup" style="display: none;">
                            <label class="form-label">动态文案</label>
                            <input type="text" class="form-input" id="autoPublishText" placeholder="请输入动态文案">
                        </div>
                        
                        <div class="upload-progress" id="uploadProgress">
                            <div class="progress-bar">
                                <div class="progress-bar-fill" id="progressFill"></div>
                            </div>
                            <div class="progress-text" id="progressText">上传中... 0%</div>
                        </div>
                        
                        <button type="button" class="submit-btn" id="submitBtn" onclick="uploadVoice()">上传声音</button>
                    </div>
                    
                    <div class="my-podcasts" id="myPodcasts">
                        <div class="my-podcasts-title">我的播客</div>
                        <div id="myPodcastsList"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let selectedFile = null;
        let selectedCover = null;
        let coverImgId = null;
        
        document.addEventListener('DOMContentLoaded', function() {
            checkLogin();
            loadMyPodcasts();
            loadCategories();
            initFileUpload();
            
            document.getElementById('autoPublish').addEventListener('change', function() {
                document.getElementById('autoPublishTextGroup').style.display = this.checked ? 'block' : 'none';
            });
        });
        
        function checkLogin() {
            const userData = localStorage.getItem('netease_user_info');
            if (!userData) {
                document.getElementById('loginTip').style.display = 'block';
                document.getElementById('uploadForm').style.display = 'none';
                document.getElementById('myPodcasts').style.display = 'none';
            }
        }
        
        async function loadMyPodcasts() {
            try {
                const response = await fetch('http://localhost:3000/voicelist/search?limit=50');
                const data = await response.json();
                
                console.log('我的播客响应:', data);
                
                const select = document.getElementById('voiceListId');
                const list = document.getElementById('myPodcastsList');
                
                if (data.code === 200 && data.data && data.data.list) {
                    const podcasts = data.data.list;
                    
                    if (podcasts.length === 0) {
                        select.innerHTML = '<option value="">暂无播客，请先创建播客</option>';
                        list.innerHTML = '<p style="color: #999; font-size: 14px;">暂无播客</p>';
                        return;
                    }
                    
                    select.innerHTML = podcasts.map(p => 
                        `<option value="${p.id}">${p.name}</option>`
                    ).join('');
                    
                    list.innerHTML = podcasts.map(p => `
                        <div class="my-podcast-item">
                            <img class="my-podcast-cover" src="${p.picUrl || 'https://via.placeholder.com/48x48?text=🎙️'}" alt="${p.name}">
                            <div class="my-podcast-info">
                                <div class="my-podcast-name">${p.name}</div>
                                <div class="my-podcast-count">${p.voiceCount || 0} 个声音</div>
                            </div>
                            <button class="my-podcast-select" onclick="selectPodcast(${p.id})">选择</button>
                        </div>
                    `).join('');
                }
            } catch (error) {
                console.error('加载播客列表失败:', error);
            }
        }
        
        function selectPodcast(id) {
            document.getElementById('voiceListId').value = id;
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }
        
        async function loadCategories() {
            try {
                const response = await fetch('http://localhost:3000/dj/catelist');
                const data = await response.json();
                
                console.log('分类列表响应:', data);
                
                if (data.code === 200 && data.categories) {
                    const select = document.getElementById('categoryId');
                    select.innerHTML = '<option value="">请选择分类</option>' + 
                        data.categories.map(c => 
                            `<option value="${c.id}">${c.name}</option>`
                        ).join('');
                    
                    select.addEventListener('change', function() {
                        const category = data.categories.find(c => c.id == this.value);
                        const secondSelect = document.getElementById('secondCategoryId');
                        
                        if (category && category.subcategories) {
                            secondSelect.innerHTML = '<option value="">请选择次级分类</option>' +
                                category.subcategories.map(sc => 
                                    `<option value="${sc.id}">${sc.name}</option>`
                                ).join('');
                        } else {
                            secondSelect.innerHTML = '<option value="">请选择次级分类</option>';
                        }
                    });
                }
            } catch (error) {
                console.error('加载分类失败:', error);
            }
        }
        
        function initFileUpload() {
            const fileUpload = document.getElementById('fileUpload');
            const audioFile = document.getElementById('audioFile');
            
            fileUpload.addEventListener('click', () => audioFile.click());
            
            fileUpload.addEventListener('dragover', (e) => {
                e.preventDefault();
                fileUpload.classList.add('dragover');
            });
            
            fileUpload.addEventListener('dragleave', () => {
                fileUpload.classList.remove('dragover');
            });
            
            fileUpload.addEventListener('drop', (e) => {
                e.preventDefault();
                fileUpload.classList.remove('dragover');
                const files = e.dataTransfer.files;
                if (files.length > 0) {
                    handleFile(files[0]);
                }
            });
            
            audioFile.addEventListener('change', (e) => {
                if (e.target.files.length > 0) {
                    handleFile(e.target.files[0]);
                }
            });
        }
        
        function handleFile(file) {
            if (!file.type.startsWith('audio/')) {
                alert('请选择音频文件');
                return;
            }
            
            selectedFile = file;
            document.getElementById('fileName').textContent = file.name;
            document.getElementById('fileSize').textContent = formatFileSize(file.size);
            document.getElementById('fileSelected').classList.add('show');
            document.getElementById('fileUpload').style.display = 'none';
            
            const nameWithoutExt = file.name.replace(/\.[^/.]+$/, '');
            if (!document.getElementById('songName').value) {
                document.getElementById('songName').value = nameWithoutExt;
            }
        }
        
        function removeFile() {
            selectedFile = null;
            document.getElementById('audioFile').value = '';
            document.getElementById('fileSelected').classList.remove('show');
            document.getElementById('fileUpload').style.display = 'block';
        }
        
        function selectCover() {
            document.getElementById('coverFile').click();
        }
        
        document.getElementById('coverFile').addEventListener('change', function(e) {
            if (e.target.files.length > 0) {
                selectedCover = e.target.files[0];
                const reader = new FileReader();
                reader.onload = function(e) {
                    document.getElementById('coverPreview').src = e.target.result;
                };
                reader.readAsDataURL(selectedCover);
            }
        });
        
        async function uploadVoice() {
            const voiceListId = document.getElementById('voiceListId').value;
            const songName = document.getElementById('songName').value;
            const description = document.getElementById('description').value;
            const categoryId = document.getElementById('categoryId').value;
            const secondCategoryId = document.getElementById('secondCategoryId').value;
            const privacy = document.getElementById('privacy').checked ? 1 : 0;
            const autoPublish = document.getElementById('autoPublish').checked ? 1 : 0;
            const autoPublishText = document.getElementById('autoPublishText').value;
            
            if (!voiceListId) {
                alert('请选择播客');
                return;
            }
            if (!selectedFile) {
                alert('请选择声音文件');
                return;
            }
            if (!songName) {
                alert('请输入声音名称');
                return;
            }
            if (!description) {
                alert('请输入声音介绍');
                return;
            }
            if (!categoryId) {
                alert('请选择分类');
                return;
            }
            
            const submitBtn = document.getElementById('submitBtn');
            const progressDiv = document.getElementById('uploadProgress');
            const progressFill = document.getElementById('progressFill');
            const progressText = document.getElementById('progressText');
            
            submitBtn.disabled = true;
            progressDiv.classList.add('show');
            
            try {
                const formData = new FormData();
                formData.append('voiceListId', voiceListId);
                formData.append('songName', songName);
                formData.append('description', description);
                formData.append('categoryId', categoryId);
                formData.append('secondCategoryId', secondCategoryId);
                formData.append('privacy', privacy);
                formData.append('autoPublish', autoPublish);
                formData.append('autoPublishText', autoPublishText);
                formData.append('audioFile', selectedFile);
                
                if (selectedCover) {
                    formData.append('coverFile', selectedCover);
                }
                
                const xhr = new XMLHttpRequest();
                
                xhr.upload.addEventListener('progress', (e) => {
                    if (e.lengthComputable) {
                        const percent = Math.round((e.loaded / e.total) * 100);
                        progressFill.style.width = percent + '%';
                        progressText.textContent = `上传中... ${percent}%`;
                    }
                });
                
                xhr.addEventListener('load', () => {
                    if (xhr.status === 200) {
                        const response = JSON.parse(xhr.responseText);
                        console.log('上传响应:', response);
                        
                        if (response.code === 200) {
                            progressText.textContent = '上传成功！';
                            setTimeout(() => {
                                alert('上传成功！');
                                location.reload();
                            }, 1000);
                        } else {
                            alert('上传失败: ' + (response.msg || response.message || '未知错误'));
                            submitBtn.disabled = false;
                            progressDiv.classList.remove('show');
                        }
                    } else {
                        alert('上传失败，请重试');
                        submitBtn.disabled = false;
                        progressDiv.classList.remove('show');
                    }
                });
                
                xhr.addEventListener('error', () => {
                    alert('网络错误，请重试');
                    submitBtn.disabled = false;
                    progressDiv.classList.remove('show');
                });
                
                xhr.open('POST', 'http://localhost:3000/voice/upload');
                xhr.send(formData);
                
            } catch (error) {
                console.error('上传失败:', error);
                alert('上传失败: ' + error.message);
                submitBtn.disabled = false;
                progressDiv.classList.remove('show');
            }
        }
        
        function formatFileSize(bytes) {
            if (bytes === 0) return '0 B';
            const k = 1024;
            const sizes = ['B', 'KB', 'MB', 'GB'];
            const i = Math.floor(Math.log(bytes) / Math.log(k));
            return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
        }
    </script>
</body>
</html>
