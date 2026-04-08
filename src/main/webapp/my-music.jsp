<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的音乐 - Vibe Music</title>
    <%@ include file="common.jsp" %>
    
    <style type="text/css">
        .my-music-container {
            padding: 32px;
            min-height: 100vh;
            background:
                linear-gradient(135deg, rgba(102, 126, 234, 0.15) 0%, rgba(118, 75, 162, 0.15) 100%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%),
                linear-gradient(45deg, rgba(255, 255, 255, 0.1) 25%, transparent 25%, transparent 75%, rgba(255, 255, 255, 0.1) 75%);
            background-size: 100% 100%, 30px 30px, 30px 30px;
            background-position: 0 0, 0 0, 15px 15px;
            backdrop-filter: blur(10px);
        }

        .my-music-content {
            max-width: 1200px;
            margin: 0 auto;
        }

        .my-music-header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 32px;
            margin-bottom: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .my-music-title {
            font-size: 28px;
            font-weight: 700;
            color: #333;
            margin-bottom: 8px;
        }

        .my-music-subtitle {
            font-size: 14px;
            color: #999;
        }

        .my-music-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 24px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 12px;
            padding: 4px;
            backdrop-filter: blur(10px);
        }

        .tab-button {
            flex: 1;
            padding: 12px 24px;
            border: none;
            background: transparent;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 500;
            color: #666;
        }

        .tab-button.active {
            background: #1890ff;
            color: white;
            box-shadow: 0 4px 12px rgba(24, 144, 255, 0.3);
        }

        .tab-button:hover:not(.active) {
            background: rgba(24, 144, 255, 0.1);
            color: #1890ff;
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .content-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 32px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .action-bar {
            display: flex;
            gap: 12px;
            margin-bottom: 24px;
            flex-wrap: wrap;
        }

        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }

        .btn-danger {
            background: #ff4d4f;
            color: white;
        }

        .btn-danger:hover {
            background: #ff7875;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(255, 77, 79, 0.4);
        }

        .btn-success {
            background: #52c41a;
            color: white;
        }

        .btn-success:hover {
            background: #73d13d;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(82, 196, 26, 0.4);
        }

        .btn-secondary {
            background: #f0f0f0;
            color: #666;
        }

        .btn-secondary:hover {
            background: #e0e0e0;
        }

        .playlist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }

        .playlist-item {
            display: flex;
            flex-direction: column;
            background: white;
            border-radius: 12px;
            overflow: hidden;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

        .playlist-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
        }

        .playlist-cover {
            width: 100%;
            aspect-ratio: 1;
            object-fit: cover;
            background: #f5f5f5;
        }

        .playlist-info {
            padding: 12px;
            width: 200px;
        }

        .playlist-name {
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .playlist-count {
            font-size: 12px;
            color: #999;
        }

        .playlist-actions {
            display: flex;
            gap: 8px;
            margin-top: 8px;
        }

        .playlist-actions .btn {
            padding: 4px 8px;
            font-size: 12px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #333;
        }

        .form-input {
            width: 100%;
            padding: 10px 16px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: white;
        }

        .form-input:focus {
            outline: none;
            border-color: #1890ff;
            box-shadow: 0 0 0 3px rgba(24, 144, 255, 0.1);
        }

        .form-select {
            width: 100%;
            padding: 10px 16px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: white;
            cursor: pointer;
        }

        .form-select:focus {
            outline: none;
            border-color: #1890ff;
            box-shadow: 0 0 0 3px rgba(24, 144, 255, 0.1);
        }

        .form-checkbox {
            display: flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }

        .form-checkbox input[type="checkbox"] {
            width: 18px;
            height: 18px;
            cursor: pointer;
        }

        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(4px);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }

        .modal.active {
            display: flex;
        }

        .modal-content {
            background: white;
            border-radius: 20px;
            padding: 32px;
            max-width: 500px;
            width: 90%;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
            animation: modalIn 0.3s ease;
        }

        @keyframes modalIn {
            from { opacity: 0; transform: scale(0.9); }
            to { opacity: 1; transform: scale(1); }
        }

        .modal-header {
            font-size: 20px;
            font-weight: 700;
            color: #333;
            margin-bottom: 24px;
        }

        .modal-actions {
            display: flex;
            gap: 12px;
            justify-content: flex-end;
            margin-top: 24px;
        }

        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }

        .artist-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }

        .artist-item {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            text-align: center;
        }

        .artist-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
        }

        .artist-avatar-wrapper {
            padding: 20px;
        }

        .artist-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            background: #f5f5f5;
        }

        .artist-item .artist-info {
            padding: 0 12px 12px;
        }

        .artist-item .artist-name {
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .artist-stats {
            font-size: 12px;
            color: #999;
            display: flex;
            justify-content: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .artist-stats span {
            background: #f5f5f5;
            padding: 2px 8px;
            border-radius: 10px;
        }

        .video-item {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

        .video-item:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
        }

        .video-cover {
            width: 100%;
            aspect-ratio: 16/9;
            object-fit: cover;
            background: #f5f5f5;
        }

        .video-info {
            padding: 12px;
        }

        .video-title {
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .video-artist {
            font-size: 12px;
            color: #999;
        }

        .loading {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 50%;
            border-top-color: white;
            animation: spin 0.8s linear infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }

        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
        }

        .error-message {
            color: #ff4d4f;
            font-size: 14px;
            margin-top: 8px;
        }

        .success-message {
            color: #52c41a;
            font-size: 14px;
            margin-top: 8px;
        }

        .song-list {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .song-item {
            display: flex;
            align-items: center;
            padding: 12px 16px;
            background: white;
            border-radius: 8px;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .song-item:hover {
            background: #f5f5f5;
            transform: translateX(4px);
        }

        .song-index {
            width: 32px;
            font-size: 14px;
            color: #999;
            text-align: center;
        }

        .song-cover {
            width: 48px;
            height: 48px;
            border-radius: 4px;
            object-fit: cover;
            margin-right: 12px;
        }

        .song-info {
            flex: 1;
            min-width: 0;
        }

        .song-title {
            font-weight: 500;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .song-artist {
            font-size: 12px;
            color: #999;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .song-album {
            font-size: 12px;
            color: #999;
            margin-left: 16px;
            min-width: 120px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .song-duration {
            font-size: 12px;
            color: #999;
            margin-left: 16px;
            min-width: 50px;
            text-align: right;
        }

        .song-actions {
            display: flex;
            gap: 8px;
            margin-left: 16px;
        }

        .song-actions .btn {
            padding: 4px 12px;
            font-size: 12px;
        }

        .recent-sub-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 16px;
            flex-wrap: wrap;
        }

        .recent-sub-tab {
            padding: 6px 16px;
            border: 1px solid #e0e0e0;
            background: white;
            border-radius: 16px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 13px;
            color: #666;
        }

        .recent-sub-tab.active {
            background: #1890ff;
            color: white;
            border-color: #1890ff;
        }

        .recent-sub-tab:hover:not(.active) {
            background: #f5f5f5;
            color: #1890ff;
        }

        .video-duration {
            padding: 4px 8px;
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- 主内容区 -->
        <main class="main-content">
            
            <!-- 页面特定内容 -->
            <div class="content-area">
        <div class="my-music-content">
            <div class="my-music-header">
                <h1 class="my-music-title">我的音乐</h1>
                <p class="my-music-subtitle">管理您的歌单和视频</p>
            </div>

            <div class="my-music-tabs">
                <button class="tab-button active" data-tab="playlists">我的歌单</button>
                <button class="tab-button" data-tab="create-playlist">新建歌单</button>
                <button class="tab-button" data-tab="sub-artist">收藏歌手</button>
                <button class="tab-button" data-tab="sub-mv">收藏MV</button>
                <button class="tab-button" data-tab="sub-video">收藏视频</button>
                <button class="tab-button" data-tab="sub-topic">收藏专栏</button>
            </div>

            <div class="tab-content active" id="playlists-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="showCreatePlaylistModal()">
                            <span>+</span> 新建歌单
                        </button>
                    </div>
                    <div id="playlists-container" class="playlist-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎵</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-content" id="create-playlist-tab">
                <div class="content-card">
                    <h2 style="margin-bottom: 24px;">新建歌单</h2>
                    <div class="form-group">
                        <label class="form-label">歌单名称 *</label>
                        <input type="text" class="form-input" id="playlist-name" placeholder="请输入歌单名称" maxlength="50">
                        <div id="playlist-name-error" class="error-message" style="display: none;"></div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">隐私设置</label>
                        <label class="form-checkbox">
                            <input type="checkbox" id="playlist-privacy">
                            设置为隐私歌单
                        </label>
                    </div>
                    <div class="form-group">
                        <label class="form-label">歌单类型</label>
                        <select class="form-select" id="playlist-type">
                            <option value="NORMAL">普通歌单</option>
                            <option value="VIDEO">视频歌单</option>
                            <option value="SHARED">共享歌单</option>
                        </select>
                    </div>
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="createPlaylist()">创建歌单</button>
                        <button class="btn btn-secondary" onclick="resetCreateForm()">重置</button>
                    </div>
                    <div id="create-result" style="margin-top: 16px;"></div>
                </div>
            </div>

            <div class="tab-content" id="sub-artist-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadSubscribedArtists()">
                            <span>↻</span> 刷新
                        </button>
                    </div>
                    <div id="sub-artist-container" class="artist-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎤</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-content" id="sub-mv-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadSubscribedMVs()">
                            <span>↻</span> 刷新
                        </button>
                    </div>
                    <div id="sub-mv-container" class="video-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎬</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-content" id="sub-video-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadSubscribedVideos()">
                            <span>↻</span> 刷新
                        </button>
                    </div>
                    <div id="sub-video-container" class="video-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎥</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-content" id="sub-topic-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadSubscribedTopics()">
                            <span>↻</span> 刷新
                        </button>
                    </div>
                    <div id="sub-topic-container" class="playlist-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">📚</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="my-music-content" style="margin-top: 32px;">
            <div class="my-music-header" style="padding: 20px 32px;">
                <h2 class="my-music-title" style="font-size: 22px;">最近播放</h2>
                <p class="my-music-subtitle">您的播放历史记录</p>
            </div>

            <div class="my-music-tabs">
                <button class="tab-button active" data-tab="recent">最近播放</button>
                <button class="tab-button" data-tab="videos">播放视频</button>
            </div>

            <div class="tab-content active" id="recent-tab">
                <div class="content-card">
                    <div class="recent-sub-tabs">
                        <button class="recent-sub-tab active" data-type="song">歌曲</button>
                        <button class="recent-sub-tab" data-type="video">视频</button>
                        <button class="recent-sub-tab" data-type="voice">声音</button>
                        <button class="recent-sub-tab" data-type="playlist">歌单</button>
                        <button class="recent-sub-tab" data-type="album">专辑</button>
                        <button class="recent-sub-tab" data-type="dj">播客</button>
                    </div>
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadRecentData()">
                            <span>↻</span> 刷新
                        </button>
                        <select class="form-select" id="recent-limit" style="width: auto;" onchange="loadRecentData()">
                            <option value="10">10条</option>
                            <option value="20">20条</option>
                            <option value="50" selected>50条</option>
                            <option value="100">100条</option>
                        </select>
                    </div>
                    <div id="recent-container" class="song-list">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎵</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-content" id="videos-tab">
                <div class="content-card">
                    <div class="action-bar">
                        <button class="btn btn-primary" onclick="loadRecentVideos()">
                            <span>↻</span> 刷新
                        </button>
                    </div>
                    <div id="videos-container" class="video-grid">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎬</div>
                            <p>加载中...</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal" id="create-playlist-modal">
        <div class="modal-content">
            <div class="modal-header">新建歌单</div>
            <div class="form-group">
                <label class="form-label">歌单名称 *</label>
                <input type="text" class="form-input" id="modal-playlist-name" placeholder="请输入歌单名称" maxlength="50">
            </div>
            <div class="form-group">
                <label class="form-label">隐私设置</label>
                <label class="form-checkbox">
                    <input type="checkbox" id="modal-playlist-privacy">
                    设置为隐私歌单
                </label>
            </div>
            <div class="form-group">
                <label class="form-label">歌单类型</label>
                <select class="form-select" id="modal-playlist-type">
                    <option value="NORMAL">普通歌单</option>
                    <option value="VIDEO">视频歌单</option>
                    <option value="SHARED">共享歌单</option>
                </select>
            </div>
            <div class="modal-actions">
                <button class="btn btn-secondary" onclick="closeModal('create-playlist-modal')">取消</button>
                <button class="btn btn-primary" onclick="createPlaylistFromModal()">创建</button>
            </div>
        </div>
    </div>

    <div class="modal" id="manage-playlist-modal">
        <div class="modal-content">
            <div class="modal-header">管理歌单</div>
            <input type="hidden" id="manage-playlist-id">
            <div class="form-group">
                <label class="form-label">歌单名称</label>
                <input type="text" class="form-input" id="manage-playlist-name" readonly>
            </div>
            <div class="form-group">
                <label class="form-label">添加歌曲ID</label>
                <input type="text" class="form-input" id="add-track-ids" placeholder="多个ID用逗号分隔">
            </div>
            <div class="action-bar">
                <button class="btn btn-success" onclick="addTracksToPlaylist()">添加歌曲</button>
            </div>
            <div class="form-group" style="margin-top: 20px;">
                <label class="form-label">删除歌曲ID</label>
                <input type="text" class="form-input" id="remove-track-ids" placeholder="多个ID用逗号分隔">
            </div>
            <div class="action-bar">
                <button class="btn btn-danger" onclick="removeTracksFromPlaylist()">删除歌曲</button>
            </div>
            <div class="modal-actions" style="margin-top: 24px;">
                <button class="btn btn-secondary" onclick="closeModal('manage-playlist-modal')">关闭</button>
            </div>
        </div>
    </div>

    <div class="modal" id="edit-playlist-modal">
        <div class="modal-content">
            <div class="modal-header">编辑歌单</div>
            <input type="hidden" id="edit-playlist-id">
            <div class="form-group">
                <label class="form-label">歌单名称 *</label>
                <input type="text" class="form-input" id="edit-playlist-name" placeholder="请输入歌单名称" maxlength="50">
            </div>
            <div class="form-group">
                <label class="form-label">歌单描述</label>
                <textarea class="form-input" id="edit-playlist-desc" placeholder="请输入歌单描述" rows="3" style="resize: vertical;"></textarea>
            </div>
            <div class="form-group">
                <label class="form-label">歌单标签</label>
                <input type="text" class="form-input" id="edit-playlist-tags" placeholder="多个标签用分号分隔，如：欧美;流行">
            </div>
            <div class="form-group">
                <label class="form-label">歌单封面</label>
                <input type="file" class="form-input" id="edit-playlist-cover" accept="image/*">
                <div style="margin-top: 8px; font-size: 12px; color: #999;">支持 JPG、PNG、GIF 格式，建议尺寸 300x300</div>
            </div>
            <div class="modal-actions">
                <button class="btn btn-secondary" onclick="closeModal('edit-playlist-modal')">取消</button>
                <button class="btn btn-primary" onclick="savePlaylistEdit()">保存</button>
            </div>
        </div>
    </div>

    <script src="static/js/my-music.js"></script>
            </div>
        </main>
    </div>
</body>
</html>