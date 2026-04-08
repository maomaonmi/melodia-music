<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!-- Onboarding 检查模块（必须放在最前面） -->
<script src="/static/js/onboarding-check.js"></script>
<!-- 先加载 common.js，确保全局变量可用 -->
<script src="/static/js/common.js?v=2"></script>
<!-- 加载播放列表同步模块（postMessage 方式） -->
<script src="/static/js/playlist-sync.js?v=2"></script>
<!-- 加载播放列表 Redis 同步模块 -->
<script src="/static/js/playlist-sync-redis.js?v=2"></script>
<!-- 加载可视化页面同步模块 -->
<script src="/static/js/common-visio-sync.js?v=2"></script>
<script src="/static/js/Global.js"></script>

<link rel="stylesheet" type="text/css" href="/static/css/common.css">

<script src="/static/js/audio-match.js"></script>
<script src="/static/js/user-status.js"></script>
<!-- 音频指纹提取模块 -->
<script src="static/js/afp/afp.wasm.js"></script>
<script src="static/js/afp/afp.js"></script>
<script src="static/js/afp/afp-browser.js"></script>

    <!-- 听歌识曲弹窗 -->
    <!-- 听歌识曲弹窗 -->
    <div class="audio-match-modal" id="audioMatchModal">
        <div class="audio-match-content">
            <button class="audio-match-close" id="audioMatchClose">×</button>
            <h3 class="audio-match-title">听歌识曲</h3>
            <p class="audio-match-subtitle">点击开始录制，识别周围播放的歌曲</p>
            <p style="color: #999; font-size: 12px; margin-top: 5px;">注：建议在安静环境下使用，录制 5-10 秒效果更佳</p>
            
            <div class="audio-visualizer" id="audioVisualizer">
                <span class="audio-visualizer-icon">🎵</span>
            </div>
            
            <div class="audio-match-status" id="audioMatchStatus">准备就绪</div>
            
            <div class="audio-match-controls">
                <button class="audio-match-control-btn audio-match-start" id="audioMatchStart">🎤 麦克风识别</button>
                <button class="audio-match-control-btn audio-match-stop" id="audioMatchStop" style="display: none;">停止录制</button>
            </div>
            
            <!-- 识别历史按钮 -->
            <div class="audio-match-history-btn-section" style="margin-top: 15px; text-align: center;">
                <button class="audio-match-history-btn" id="audioMatchHistoryBtn">📋 识别历史</button>
            </div>
            
            <!-- 【测试功能】文件识曲 -->
            <div class="audio-match-file-section" style="margin-top: 15px; padding-top: 15px; border-top: 1px solid #eee;">
                <p style="color: #666; font-size: 13px; margin-bottom: 10px;">📁 或使用本地音频文件测试（用于排查麦克风问题）</p>
                <input type="file" id="audioFileInput" accept="audio/*" style="display: none;">
                <button class="audio-match-control-btn" id="audioFileBtn" style="background: #f0f0f0; color: #333;">选择音频文件</button>
                <span id="audioFileName" style="color: #999; font-size: 12px; margin-left: 10px;"></span>
            </div>
            
            <!-- 【Demo方式】使用AudioWorklet录制 -->
            <div class="audio-match-demo-section" style="margin-top: 15px; padding-top: 15px; border-top: 1px solid #eee;">
                <p style="color: #666; font-size: 13px; margin-bottom: 10px;">🎵 使用Demo方式（AudioWorklet录制）</p>
                <input type="file" id="demoAudioInput" accept="audio/*" style="display: none;">
                <button class="audio-match-control-btn" id="demoAudioBtn" style="background: #e6f7ff; color: #1890ff;">Demo方式识别</button>
                <span id="demoAudioName" style="color: #999; font-size: 12px; margin-left: 10px;"></span>
                <audio id="demoAudioPlayer" controls style="width: 100%; margin-top: 10px; display: none;"></audio>
            </div>
        </div>
    </div>
    
    <!-- 识别结果弹窗 -->
    <div class="audio-match-result-modal" id="audioMatchResultModal">
        <div class="audio-match-result-content">
            <button class="audio-match-result-close" id="audioMatchResultClose">×</button>
            <h3 class="audio-match-result-title">识别结果</h3>
            
            <!-- 主要识别结果 -->
            <div class="audio-match-main-result" id="audioMatchMainResult">
                <div class="audio-match-cover-container">
                    <img class="audio-match-main-cover" id="matchMainCover" src="" alt="">
                    <div class="audio-match-vinyl"></div>
                </div>
                <div class="audio-match-main-info">
                    <div class="audio-match-main-name" id="matchMainName">--</div>
                    <div class="audio-match-main-artist" id="matchMainArtist">--</div>
                    <div class="audio-match-main-actions">
                        <button class="audio-match-love-btn" id="matchLoveBtn">♡</button>
                        <button class="audio-match-play-btn-large" id="matchPlayBtnLarge">▶</button>
                    </div>
                </div>
            </div>
            
            <!-- 其他匹配结果 -->
            <div class="audio-match-other-results" id="audioMatchOtherResults" style="display: none;">
                <div class="audio-match-other-title">其他识曲结果</div>
                <div class="audio-match-other-list" id="audioMatchOtherList"></div>
            </div>
        </div>
    </div>
    
    <!-- 识别历史弹窗 -->
    <div class="audio-match-history-modal" id="audioMatchHistoryModal">
        <div class="audio-match-history-content">
            <button class="audio-match-history-close" id="audioMatchHistoryClose">×</button>
            <h3 class="audio-match-history-title">识别历史</h3>
            <div class="audio-match-history-list" id="audioMatchHistoryList"></div>
            <div class="audio-match-history-empty" id="audioMatchHistoryEmpty" style="display: none;">
                <p>暂无识别历史</p>
            </div>
            <button class="audio-match-clear-history" id="matchClearHistory">清空历史</button>
        </div>
    </div>

    <!-- 顶部栏 -->
    <header class="top-bar">
                <div class="logo-mobile">音乐网站</div>
                <div class="search-container">
                    <form action="search-results.jsp" method="get" style="display: flex; align-items: center; gap: 10px;">
                        <input type="text" class="search-input" name="keywords" placeholder="搜索歌曲、歌手、专辑...">
                        <button type="button" class="audio-match-btn" id="audioMatchBtn" title="听歌识曲">
                            <span class="audio-match-icon">🎤</span>
                        </button>
                    </form>
                </div>
                <!-- AI 聊天 - 顶部栏快捷入口 -->
                <button type="button" class="ai-chat-top-btn" id="aiChatTopBtn" onclick="openAIChat()" title="AI 聊天">
                    <span>💬</span>
                    <span>AI聊天</span>
                </button>
                <!-- 昼夜模式切换按钮 - 顶部栏 -->
                <button type="button" class="theme-toggle-btn-top" id="themeToggleBtnTop" onclick="toggleTheme()" title="切换昼夜模式">
                    <span id="themeIconTop">🌙</span>
                </button>
                <div class="user-actions">
                    <a href="login.jsp" class="login-btn">登录</a>
                    <a href="register.jsp" class="register-btn">注册</a>
                </div>
    </header>

<!-- 顶部快捷栏 -->
<nav class="quick-nav-bar" id="quickNavBar">
    <div class="quick-nav-title">发现</div>
    <div class="quick-nav-items">
        <a href="video.jsp" class="quick-nav-item" id="quick-nav-video">
            <span class="quick-nav-item-icon">📺</span>
            <span class="quick-nav-item-text">视频</span>
        </a>
        <a href="genre.jsp" class="quick-nav-item" id="quick-nav-genre">
            <span class="quick-nav-item-icon">🎸</span>
            <span class="quick-nav-item-text">曲风</span>
        </a>
        <a href="podcast.jsp" class="quick-nav-item" id="quick-nav-podcast">
            <span class="quick-nav-item-icon">🎙️</span>
            <span class="quick-nav-item-text">播客</span>
        </a>
        <!-- 积分中心 - 独立功能按钮，与其他功能区分 -->
        <button type="button" class="quick-nav-item points-center-btn" id="quick-nav-points" onclick="openPointsCenter()">
            <span class="quick-nav-item-icon">💎</span>
            <span class="quick-nav-item-text">积分中心</span>
        </button>
        <!-- 积分商城 - 独立功能按钮 -->
        <button type="button" class="quick-nav-item points-shop-btn" id="quick-nav-shop" onclick="openPointsShop()">
            <span class="quick-nav-item-icon">🛒</span>
            <span class="quick-nav-item-text">积分商城</span>
        </button>
        <!-- 音效设置 - 独立功能按钮 -->
        <button type="button" class="quick-nav-item audio-effect-btn" id="quick-nav-audio" onclick="openAudioEffect()">
            <span class="quick-nav-item-icon">🎛️</span>
            <span class="quick-nav-item-text">音效设置</span>
        </button>
        <!-- 音准挑战 - 快捷按钮 -->
        <a href="karaoke.jsp" class="quick-nav-item karaoke-btn" id="quick-nav-karaoke">
            <span class="quick-nav-item-icon">🎤</span>
            <span class="quick-nav-item-text">音准挑战</span>
        </a>
        <!-- 个性化装扮 - 快捷按钮 -->
        <button type="button" class="quick-nav-item decoration-btn" id="quick-nav-decoration" onclick="openDecoration()">
            <span class="quick-nav-item-icon">🎨</span>
            <span class="quick-nav-item-text">个性化装扮</span>
        </button>
        <!-- AI 声音克隆 - 快捷按钮 -->
        <a href="voice-clone.jsp" class="quick-nav-item voice-clone-btn" id="quick-nav-voice-clone">
            <span class="quick-nav-item-icon">🎭</span>
            <span class="quick-nav-item-text">AI声音克隆</span>
        </a>
        <!-- AI 音乐工厂 - 快捷按钮 -->
        <button type="button" class="quick-nav-item ai-music-factory-btn" id="quick-nav-ai-music-factory" onclick="openAIMusicFactory()">
            <span class="quick-nav-item-icon">🏭</span>
            <span class="quick-nav-item-text">AI 音乐工厂</span>
        </button>
        <!-- PCB 模型商城 - 快捷按钮 -->
        <button type="button" class="quick-nav-item pcb-model-mall-btn" id="quick-nav-pcb-model-mall" onclick="openPCBModelMall()">
            <span class="quick-nav-item-icon">🎹</span>
            <span class="quick-nav-item-text">模型商城</span>
        </button>
    </div>
</nav>

<!-- 左侧导航栏 -->
        <aside class="sidebar">
            <div class="logo">
                音乐网站
            </div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="index.jsp" class="nav-link" id="nav-home">
                        <span class="nav-icon">🏠</span>
                        首页
                    </a>
                </li>
                <li class="nav-item">
                    <a href="playlist.jsp" class="nav-link" id="nav-playlist">
                        <span class="nav-icon">📋</span>
                        歌单
                    </a>
                </li>
                <li class="nav-item">
                    <a href="artist.jsp" class="nav-link" id="nav-artist">
                        <span class="nav-icon">🎤</span>
                        歌手
                    </a>
                </li>
                <li class="nav-item">
                    <a href="album.jsp" class="nav-link" id="nav-album">
                        <span class="nav-icon">💿</span>
                        专辑
                    </a>
                </li>
                <li class="nav-item">
                    <a href="radio.jsp" class="nav-link" id="nav-radio">
                        <span class="nav-icon">💿</span>
                        电台
                    </a>
                </li>
                <li class="nav-item">
                    <a href="mv.jsp" class="nav-link" id="nav-mv">
                        <span class="nav-icon">🎬</span>
                        MV
                    </a>
                </li>
                <li class="nav-item">
                    <a href="toplist.jsp" class="nav-link" id="nav-toplist">
                        <span class="nav-icon">🏆</span>
                        排行榜
                    </a>
                </li>
                <li class="nav-item">
                    <a href="my-music.jsp" class="nav-link" id="nav-my-music">
                        <span class="nav-icon">🎵</span>
                        我的音乐
                    </a>
                </li>
                <li class="nav-item">
                    <a href="profile.jsp" class="nav-link" id="nav-profile">
                        <span class="nav-icon">👤</span>
                        个人中心
                    </a>
                </li>
                <li class="nav-item">
                    <a href="./music-visio/index.jsp" class="nav-link" id="nav-visio">
                        <span class="nav-icon">🌈</span>
                        音乐可视化
                    </a>
                </li>
                <li class="nav-item">
                    <a href="./stellar-music-visualizer/index.jsp" class="nav-link" id="nav-stellar">
                        <span class="nav-icon">✨</span>
                        Stellar可视化
                    </a>
                </li>
            </ul>
            <div class="sidebar-footer">
                <a href="http://localhost:5173" class="nav-link" id="nav-admin" target="_blank">
                    <span class="nav-icon">⚙️</span>
                    管理员控制台
                </a>
            </div>
        </aside>


<!-- 播放控制栏 -->
<footer class="player-bar" id="playerBar">
    <!-- 热门话题栏 -->
    <div class="hot-topics-bar" id="hotTopicsBar">
        <div class="hot-topics-title">热门话题</div>
        <div class="hot-topics-scroll">
            <div class="hot-topics-track" id="hotTopicsTrack">
                <!-- 话题将通过JavaScript动态生成 -->
            </div>
        </div>
    </div>
    <div class="player-info">
        <div class="player-cover">
            <img id="playerCoverImg" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square" alt="当前播放">
        </div>
        <div class="player-song">
            <div class="player-song-title" id="playerSongTitle" style="cursor: pointer;" title="点击查看歌曲详情">未播放</div>
            <div class="player-song-artist" id="playerSongArtist">-</div>
        </div>
    </div>
    <div class="player-controls">
        <div class="player-main-controls">
            <button class="player-btn" id="playModeBtn" title="列表循环">🔁</button>
            <button class="player-btn" id="prevBtn">⏮</button>
            <button class="player-btn play-btn" id="playerPlayBtn">▶</button>
            <button class="player-btn" id="nextBtn">⏭</button>
            <button class="playlist-toggle-btn" id="playlistToggleBtn" title="播放列表">📋</button>
            <div class="player-actions">
                <button class="player-action-btn" id="playerFavoriteBtn" title="收藏">♡</button>
                <button class="player-action-btn" id="playerDownloadBtn" title="下载">⬇</button>
                <button class="player-action-btn" id="playerShareBtn" title="分享">🔗</button>
                <button class="player-action-btn" id="pipBtn" title="画中画">🖼️</button>
                <div class="quality-selector">
                    <button class="player-action-btn" id="qualityBtn" title="音质选择">🎧</button>
                    <div class="quality-dropdown" id="qualityDropdown">
                        <div class="quality-option active" data-quality="standard">标准音质</div>
                        <div class="quality-option" data-quality="higher">较高音质</div>
                        <div class="quality-option" data-quality="exhigh">极高音质</div>
                        <div class="quality-option" data-quality="lossless">无损音质</div>
                        <div class="quality-option" data-quality="hires">Hi-Res音质</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="player-progress">
            <span class="player-time" id="currentTime">00:00</span>
            <div class="progress-bar" id="progressBar">
                <div class="progress-fill" id="progressFill"></div>
            </div>
            <span class="player-time" id="totalTime">00:00</span>
        </div>
    </div>
    <div class="player-volume">
        <button class="player-btn" id="volumeBtn">🔊</button>
        <div class="volume-bar" id="volumeBar">
            <div class="volume-fill" id="volumeFill"></div>
        </div>
    </div>
    <!-- 播放列表面板 -->
    <div class="playlist-panel" id="playlistPanel">
        <div class="resize-handle nw" data-direction="nw"></div>
        <div class="resize-handle ne" data-direction="ne"></div>
        <div class="resize-handle sw" data-direction="sw"></div>
        <div class="resize-handle se" data-direction="se"></div>
        <div class="playlist-header">
            <div>
                <span class="playlist-title">播放列表</span>
                <span class="playlist-count" id="playlistCount">(0)</span>
            </div>
            <div class="playlist-header-actions">
                <button class="playlist-clear-btn" id="playlistClearBtn" title="清空列表">🗑</button>
                <button class="playlist-close-btn" id="playlistCloseBtn">✕</button>
            </div>
        </div>
        <div class="playlist-container">
            <div class="playlist-content" id="playlistContent">
                <div class="playlist-empty">
                    <div class="playlist-empty-icon">🎵</div>
                    <div class="playlist-empty-text">播放列表为空</div>
                </div>
            </div>
            <div class="resizer" id="resizer"></div>
            <div class="lyric-content" id="lyricContent">
                <div class="lyric-header">
                    <h3>歌词</h3>
                </div>
                <div class="lyric-body" id="lyricBody">
                    <div class="lyric-empty">
                        <div>暂无歌词</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</footer>

<!-- 收藏弹窗 -->
<div class="modal-overlay" id="favoriteModal">
    <div class="modal-content favorite-modal">
        <div class="modal-header">
            <h3>添加到歌单</h3>
            <button class="modal-close" onclick="closeFavoriteModal()">✕</button>
        </div>
        <div class="modal-body">
            <div id="playlistList" class="playlist-list">
                <div class="loading">加载中...</div>
            </div>
        </div>
        <div class="modal-footer">
            <button class="btn btn-secondary" onclick="closeFavoriteModal()">取消</button>
            <button class="btn btn-primary" onclick="confirmFavorite()">确定</button>
        </div>
    </div>
</div>

<link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/common.css">

<!-- 画中画弹窗 -->
<div class="pip-window" id="pipWindow">
    <!-- 四边框调整 -->
    <div class="pip-border pip-border-top" data-direction="n"></div>
    <div class="pip-border pip-border-bottom" data-direction="s"></div>
    <div class="pip-border pip-border-left" data-direction="w"></div>
    <div class="pip-border pip-border-right" data-direction="e"></div>
    
    <!-- 四角调整手柄 -->
    <div class="pip-resize-handle nw" data-direction="nw"></div>
    <div class="pip-resize-handle ne" data-direction="ne"></div>
    <div class="pip-resize-handle sw" data-direction="sw"></div>
    <div class="pip-resize-handle se" data-direction="se"></div>
    
    <div class="pip-header" id="pipHeader">
        <span class="pip-title">🎵 画中画模式</span>
        <div class="pip-controls">
            <button class="pip-btn" id="pipPinBtn" title="置顶">📌</button>
            <button class="pip-btn" id="pipCloseBtn" title="关闭">✕</button>
        </div>
    </div>
    <div class="pip-content">
        <div class="pip-cover">
            <img id="pipCoverImg" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%2C%20person%20singing%2C%20high%20quality&image_size=square" alt="专辑封面">
        </div>
        <div class="pip-song-info">
            <div class="pip-song-name" id="pipSongName">未播放</div>
            <div class="pip-song-artist" id="pipSongArtist">-</div>
        </div>
        <div class="pip-lyrics" id="pipLyrics">
            <div class="pip-lyrics-list" id="pipLyricsList">
                <div class="pip-lyric-line"><span class="pip-lyric-text">暂无歌词</span></div>
            </div>
        </div>
    </div>
    <div class="pip-player-controls">
        <button class="pip-control-btn" id="pipPrevBtn">⏮</button>
        <button class="pip-control-btn play" id="pipPlayBtn">▶</button>
        <button class="pip-control-btn" id="pipNextBtn">⏭</button>
    </div>
</div>

<!-- 调整大小遮罩 -->
<div class="pip-resize-overlay" id="pipResizeOverlay"></div>

<!-- 浮动播放器切换按钮 -->
<button class="player-toggle-btn" id="playerToggleBtn" title="显示/隐藏播放器">🎵</button>

<!-- 听歌识曲悬浮球 -->
<div class="audio-match-float-btn" id="audioMatchFloatBtn" title="听歌识曲">
    <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
        <path d="M12 3v10.55c-.59-.34-1.27-.55-2-.55-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4V7h4V3h-6z"/>
    </svg>
</div>
<div class="audio-match-float-tooltip" id="audioMatchFloatTooltip">听歌识曲</div>

<!-- 悬浮球录音状态面板 -->
<div class="audio-match-float-recording" id="audioMatchFloatRecording">
    <div class="audio-match-float-recording-header">
        <span class="audio-match-float-recording-title">正在识别...</span>
        <button class="audio-match-float-recording-close" id="audioMatchFloatRecordingClose">×</button>
    </div>
    <div class="audio-match-float-recording-visualizer">
        <div class="audio-match-float-recording-waves">
            <div class="audio-match-float-recording-wave"></div>
            <div class="audio-match-float-recording-wave"></div>
            <div class="audio-match-float-recording-wave"></div>
            <div class="audio-match-float-recording-wave"></div>
            <div class="audio-match-float-recording-wave"></div>
        </div>
    </div>
    <div class="audio-match-float-recording-status" id="audioMatchFloatRecordingStatus">正在聆听... (建议录制副歌部分)</div>
</div>
