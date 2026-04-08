<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>歌曲详情 - Vibe Music</title>
    
    <!-- 定义全局变量 -->
    <script>
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    
    <!-- 引入公共组件 -->
    <%@ include file="common.jsp" %>
    
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/song-detail.css">

    <!-- 引入音频引擎和可视化脚本 -->
    <script src="${pageContext.request.contextPath}/static/js/audio-engine.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/visualizer.js"></script>
</head>
<body>
    <div class="container">
        <!-- 主内容区 -->
        <main class="main-content">
            
    <!-- 页面特定内容 -->
<div class="content-area">
    <div class="song-detail-container">
        <!-- 左侧歌曲信息 -->
        <div class="song-info">
            <div class="song-header">
                <!-- 黑胶唱片播放器 -->
                <div class="vinyl-player">
                    <div class="vinyl-record">
                        <div class="vinyl-grooves"></div>
                        <div class="album-cover" id="songCover">
                            <img src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square" alt="歌曲封面">
                        </div>
                    </div>
                </div>
                
                <!-- 歌曲信息 -->
                <div class="song-meta">
                    <div class="song-title-container">
                        <h1 class="song-title" id="songTitle">加载中...</h1>
                        <span id="vipBadge" class="vip-badge" style="display: none;">VIP</span>
                        <span id="qualityBadge" class="quality-badge" style="display: none;"></span>
                    </div>
                    <div class="song-subtitle" id="songSubtitle"></div>
                    <div class="song-artists" id="songArtists"></div>
                    <div class="song-stats" id="songStats"></div>
                    <div class="detail-item" style="margin-bottom: 20px;">
                        <span class="detail-label">发布时间</span>
                        <span class="detail-value" id="publishTime"></span>
                    </div>
                    <div class="song-actions">
                        <button class="action-btn primary" id="playBtn">
                            <i class="icon-play"></i> 播放
                        </button>
                        <button class="action-btn icon-btn" id="favoriteBtn">
                            <i class="icon-heart"></i>💖
                        </button>
                        <button class="action-btn icon-btn" id="shareBtn">
                            <i class="icon-share"></i>🔗
                        </button>
                        <button class="action-btn icon-btn" id="downloadBtn">
                            <i class="icon-download"><svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="currentColor" aria-label="分享">
                                <circle cx="18" cy="5" r="3"></circle>
                                <circle cx="6" cy="12" r="3"></circle>
                                <circle cx="18" cy="19" r="3"></circle>
                                <path d="M8 12h8" fill="none" stroke="white" stroke-width="2"></path>
                                <path d="M13 5l-4 7" fill="none" stroke="white" stroke-width="2"></path>
                                <path d="M7 19l6-7" fill="none" stroke="white" stroke-width="2"></path>
                                </svg>
                            </i>
                        </button>
                        <button class="action-btn icon-btn" id="cloudUploadBtn">
                            <i class="icon-cloud"></i> ☁️
                        </button>
                        <button class="action-btn icon-btn" id="addToPlaylistBtn" title="添加到播放列表">
                            📋
                        </button>
                        <button class="action-btn icon-btn" id="detailInfoBtn" title="详细信息" onclick="toggleDetailPanel()">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="12" y1="16" x2="12" y2="12"></line>
                                <line x1="12" y1="8" x2="12.01" y2="8"></line>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <!-- ============================================
                 音效控制面板
                 ============================================ -->
            <div class="audio-effect-panel" id="audioEffectPanel">
                <div class="audio-effect-header">
                    <div class="audio-effect-title">音效控制</div>
                    <div class="audio-effect-toggle">
                        <button class="effect-toggle-btn active" id="effectOnBtn" onclick="toggleAudioEffect(true)">开启</button>
                        <button class="effect-toggle-btn" id="effectOffBtn" onclick="toggleAudioEffect(false)">关闭</button>
                    </div>
                </div>

                <!-- 频谱可视化 -->
                <div class="visualizer-container">
                    <canvas id="visualizerCanvas" class="visualizer-canvas"></canvas>
                </div>
                <div class="visualizer-modes">
                    <button class="viz-mode-btn active" onclick="setVisualizerMode('bars')">条形</button>
                    <button class="viz-mode-btn" onclick="setVisualizerMode('wave')">波形</button>
                    <button class="viz-mode-btn" onclick="setVisualizerMode('circle')">圆形</button>
                    <button class="viz-mode-btn" onclick="setVisualizerMode('particles')">粒子</button>
                </div>

                <!-- 均衡器控制 -->
                <div class="equalizer-controls">
                    <div class="eq-slider-group">
                        <span class="eq-slider-label">低音</span>
                        <input type="range" class="eq-slider" id="lowSlider" min="-12" max="12" value="0" oninput="updateEQ('low', this.value)">
                        <span class="eq-slider-value" id="lowValue">0 dB</span>
                    </div>
                    <div class="eq-slider-group">
                        <span class="eq-slider-label">中音</span>
                        <input type="range" class="eq-slider" id="midSlider" min="-12" max="12" value="0" oninput="updateEQ('mid', this.value)">
                        <span class="eq-slider-value" id="midValue">0 dB</span>
                    </div>
                    <div class="eq-slider-group">
                        <span class="eq-slider-label">高音</span>
                        <input type="range" class="eq-slider" id="highSlider" min="-12" max="12" value="0" oninput="updateEQ('high', this.value)">
                        <span class="eq-slider-value" id="highValue">0 dB</span>
                    </div>
                </div>

                <!-- 预设按钮 -->
                <div class="preset-buttons">
                    <button class="preset-btn active" onclick="applyPreset('default')">默认</button>
                    <button class="preset-btn" onclick="applyPreset('pop')">流行</button>
                    <button class="preset-btn" onclick="applyPreset('rock')">摇滚</button>
                    <button class="preset-btn" onclick="applyPreset('electronic')">电音</button>
                    <button class="preset-btn" onclick="applyPreset('classical')">古典</button>
                    <button class="preset-btn" onclick="applyPreset('jazz')">爵士</button>
                    <button class="preset-btn" onclick="applyPreset('hiphop')">嘻哈</button>
                </div>

                <!-- 3D 环绕开关 -->
                <div class="surround-toggle">
                    <span class="surround-label">3D 环绕音效</span>
                    <label class="surround-switch">
                        <input type="checkbox" id="surroundToggle" onchange="toggleSurround(this.checked)">
                        <span class="surround-slider"></span>
                    </label>
                </div>

                <!-- 总音量控制 -->
                <div class="volume-control">
                    <span class="volume-label">总音量</span>
                    <input type="range" class="volume-slider" id="masterVolumeSlider" min="0" max="100" value="100" oninput="updateMasterVolume(this.value)">
                    <span class="volume-value" id="masterVolumeValue">100%</span>
                </div>

                <!-- 混响效果 -->
                <div class="reverb-control">
                    <span class="reverb-label">混响效果</span>
                    <input type="range" class="reverb-slider" id="reverbSlider" min="0" max="100" value="0" oninput="updateReverb(this.value)">
                    <span class="reverb-value" id="reverbValue">0%</span>
                </div>

                <!-- 播放速度 -->
                <div class="speed-control">
                    <span class="speed-label">播放速度</span>
                    <div class="speed-buttons">
                        <button class="speed-btn" onclick="setPlaybackSpeed(0.5)">0.5x</button>
                        <button class="speed-btn active" onclick="setPlaybackSpeed(1.0)">1.0x</button>
                        <button class="speed-btn" onclick="setPlaybackSpeed(1.25)">1.25x</button>
                        <button class="speed-btn" onclick="setPlaybackSpeed(1.5)">1.5x</button>
                        <button class="speed-btn" onclick="setPlaybackSpeed(2.0)">2.0x</button>
                    </div>
                </div>

                <!-- 高级设置按钮 -->
                <div class="advanced-toggle">
                    <button class="advanced-toggle-btn" onclick="toggleAdvancedSettings()">
                        <span>高级设置</span>
                        <span class="advanced-toggle-icon" id="advancedToggleIcon">▼</span>
                    </button>
                </div>

                <!-- 高级设置区域 -->
                <div class="advanced-settings" id="advancedSettings" style="display: none;">
                    <!-- 压缩器 -->
                    <div class="compressor-control">
                        <div class="compressor-header">
                            <span class="compressor-label">动态压缩</span>
                            <label class="compressor-switch">
                                <input type="checkbox" id="compressorToggle" onchange="toggleCompressor(this.checked)">
                                <span class="compressor-slider"></span>
                            </label>
                        </div>
                        <div class="compressor-params" id="compressorParams" style="display: none;">
                            <div class="param-row">
                                <span class="param-label">阈值</span>
                                <input type="range" class="param-slider" id="thresholdSlider" min="-60" max="0" value="-24" oninput="updateCompressor('threshold', this.value)">
                                <span class="param-value" id="thresholdValue">-24 dB</span>
                            </div>
                            <div class="param-row">
                                <span class="param-label">压缩比</span>
                                <input type="range" class="param-slider" id="ratioSlider" min="1" max="20" value="12" oninput="updateCompressor('ratio', this.value)">
                                <span class="param-value" id="ratioValue">12:1</span>
                            </div>
                        </div>
                    </div>

                    <!-- 立体声宽度 -->
                    <div class="stereo-width-control">
                        <span class="stereo-width-label">立体声宽度</span>
                        <input type="range" class="stereo-width-slider" id="stereoWidthSlider" min="0" max="200" value="100" oninput="updateStereoWidth(this.value)">
                        <span class="stereo-width-value" id="stereoWidthValue">100%</span>
                    </div>

                    <!-- 音调调节 -->
                    <div class="pitch-control">
                        <span class="pitch-label">音调调节</span>
                        <input type="range" class="pitch-slider" id="pitchSlider" min="-12" max="12" value="0" oninput="updatePitch(this.value)">
                        <span class="pitch-value" id="pitchValue">0 semitones</span>
                    </div>

                    <!-- 噪声门 -->
                    <div class="noise-gate-control">
                        <div class="noise-gate-header">
                            <span class="noise-gate-label">噪声门</span>
                            <label class="noise-gate-switch">
                                <input type="checkbox" id="noiseGateToggle" onchange="toggleNoiseGate(this.checked)">
                                <span class="noise-gate-slider"></span>
                            </label>
                        </div>
                    </div>

                    <!-- 失真效果 -->
                    <div class="distortion-control">
                        <span class="distortion-label">失真效果</span>
                        <input type="range" class="distortion-slider" id="distortionSlider" min="0" max="100" value="0" oninput="updateDistortion(this.value)">
                        <span class="distortion-value" id="distortionValue">0%</span>
                    </div>

                    <!-- 延迟/回声效果 -->
                    <div class="delay-control">
                        <div class="delay-header">
                            <span class="delay-label">延迟/回声</span>
                            <label class="delay-switch">
                                <input type="checkbox" id="delayToggle" onchange="toggleDelay(this.checked)">
                                <span class="delay-slider"></span>
                            </label>
                        </div>
                        <div class="delay-params" id="delayParams" style="display: none;">
                            <div class="param-row">
                                <span class="param-label">延迟时间</span>
                                <input type="range" class="param-slider" id="delayTimeSlider" min="50" max="1000" value="300" oninput="updateDelay('time', this.value)">
                                <span class="param-value" id="delayTimeValue">300 ms</span>
                            </div>
                            <div class="param-row">
                                <span class="param-label">反馈量</span>
                                <input type="range" class="param-slider" id="feedbackSlider" min="0" max="90" value="30" oninput="updateDelay('feedback', this.value)">
                                <span class="param-value" id="feedbackValue">30%</span>
                            </div>
                            <div class="param-row">
                                <span class="param-label">混合比</span>
                                <input type="range" class="param-slider" id="delayMixSlider" min="0" max="100" value="30" oninput="updateDelay('mix', this.value)">
                                <span class="param-value" id="delayMixValue">30%</span>
                            </div>
                        </div>
                    </div>

                    <!-- 声道平衡 -->
                    <div class="balance-control">
                        <span class="balance-label">声道平衡</span>
                        <div class="balance-slider-container">
                            <span class="balance-side">L</span>
                            <input type="range" class="balance-slider" id="balanceSlider" min="-100" max="100" value="0" oninput="updateBalance(this.value)">
                            <span class="balance-side">R</span>
                        </div>
                        <span class="balance-value" id="balanceValue">C</span>
                    </div>

                    <!-- 高通滤波器 -->
                    <div class="hpf-control">
                        <div class="hpf-header">
                            <span class="hpf-label">高通滤波器</span>
                            <label class="hpf-switch">
                                <input type="checkbox" id="hpfToggle" onchange="toggleHPF(this.checked)">
                                <span class="hpf-slider"></span>
                            </label>
                        </div>
                        <div class="hpf-params" id="hpfParams" style="display: none;">
                            <div class="param-row">
                                <span class="param-label">截止频率</span>
                                <input type="range" class="param-slider" id="hpfFreqSlider" min="20" max="1000" value="80" oninput="updateHPF(this.value)">
                                <span class="param-value" id="hpfFreqValue">80 Hz</span>
                            </div>
                        </div>
                    </div>

                    <!-- 低通滤波器 -->
                    <div class="lpf-control">
                        <div class="lpf-header">
                            <span class="lpf-label">低通滤波器</span>
                            <label class="lpf-switch">
                                <input type="checkbox" id="lpfToggle" onchange="toggleLPF(this.checked)">
                                <span class="lpf-slider"></span>
                            </label>
                        </div>
                        <div class="lpf-params" id="lpfParams" style="display: none;">
                            <div class="param-row">
                                <span class="param-label">截止频率</span>
                                <input type="range" class="param-slider" id="lpfFreqSlider" min="1000" max="20000" value="15000" oninput="updateLPF(this.value)">
                                <span class="param-value" id="lpfFreqValue">15000 Hz</span>
                            </div>
                        </div>
                    </div>

                    <!-- 颤音效果 -->
                    <div class="tremolo-control">
                        <div class="tremolo-header">
                            <span class="tremolo-label">颤音效果</span>
                            <label class="tremolo-switch">
                                <input type="checkbox" id="tremoloToggle" onchange="toggleTremolo(this.checked)">
                                <span class="tremolo-slider"></span>
                            </label>
                        </div>
                        <div class="tremolo-params" id="tremoloParams" style="display: none;">
                            <div class="param-row">
                                <span class="param-label">速率</span>
                                <input type="range" class="param-slider" id="tremoloRateSlider" min="1" max="20" value="5" oninput="updateTremolo('rate', this.value)">
                                <span class="param-value" id="tremoloRateValue">5 Hz</span>
                            </div>
                            <div class="param-row">
                                <span class="param-label">深度</span>
                                <input type="range" class="param-slider" id="tremoloDepthSlider" min="0" max="100" value="50" oninput="updateTremolo('depth', this.value)">
                                <span class="param-value" id="tremoloDepthValue">50%</span>
                            </div>
                        </div>
                    </div>

                    <!-- 自动增益控制 -->
                    <div class="agc-control">
                        <div class="agc-header">
                            <span class="agc-label">自动增益控制</span>
                            <label class="agc-switch">
                                <input type="checkbox" id="agcToggle" onchange="toggleAGC(this.checked)">
                                <span class="agc-slider"></span>
                            </label>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- 相关视频和MV -->
            <div class="related-videos-section" id="relatedVideosSection">
                <h3 class="section-title">相关视频</h3>
                <div class="videos-grid" id="videosGrid">
                    <!-- 视频列表将通过JavaScript动态生成 -->
                </div>
            </div>
            
            <!-- 乐谱区域 -->
            <div class="sheet-music-section" id="sheetMusicSection">
                <h3 class="section-title">
                    <span style="display: inline-flex; align-items: center; gap: 8px;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M9 18V5l12-2v13"></path>
                            <circle cx="6" cy="18" r="3"></circle>
                            <circle cx="18" cy="16" r="3"></circle>
                        </svg>
                        乐谱
                    </span>
                </h3>
                <div class="sheet-list" id="sheetList">
                    <!-- 乐谱列表将通过JavaScript动态生成 -->
                </div>
                <div class="sheet-preview" id="sheetPreview" style="display: none;">
                    <div class="sheet-preview-header">
                        <h4 id="sheetPreviewTitle">乐谱预览</h4>
                        <button class="sheet-back-btn" onclick="showSheetList()">返回列表</button>
                    </div>
                    <div class="sheet-images" id="sheetImages">
                        <!-- 乐谱图片将通过JavaScript动态生成 -->
                    </div>
                </div>
            </div>
            
            <!-- 评论区 -->
            <div class="comment-section">
                <!-- 热门评论 -->
                <div class="hot-comments-section">
                    <h3 class="hot-comments-title">热门评论</h3>
                    <div class="comments-list" id="hot-comments-list">
                        <!-- 热门评论将通过JavaScript动态生成 -->
                    </div>
                </div>
                
                <!-- 最新评论 -->
                <div class="new-comments-section">
                    <h3 class="new-comments-title">最新评论 <span id="comment-total-count" style="font-size: 14px; color: #999; font-weight: normal;"></span></h3>
                    
                    <!-- 发送评论 -->
                    <div class="comment-input-section">
                        <textarea class="comment-textarea" id="comment-textarea" placeholder="写下你的评论..."></textarea>
                        <div class="comment-input-actions">
                            <button class="comment-submit-btn" onclick="submitComment()">发送评论</button>
                        </div>
                    </div>
                    
                    <!-- 评论列表 -->
                    <div class="comments-list" id="comments-list">
                        <!-- 评论列表将通过JavaScript动态生成 -->
                    </div>
                    
                    <!-- 分页控件 -->
                    <div class="pagination-container" id="pagination-container" style="display: none;">
                        <div class="pagination">
                            <button class="pagination-btn" id="prev-page" onclick="changePage(-1)">上一页</button>
                            <span class="pagination-info">第 <span id="current-page">1</span> / <span id="total-pages">1</span> 页</span>
                            <button class="pagination-btn" id="next-page" onclick="changePage(1)">下一页</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- 右侧边栏 -->
        <div class="right-sidebar">
            <!-- 最近活跃听众 -->
            <div class="sidebar-section">
                <h3 class="sidebar-title">最近活跃听众</h3>
                <div class="recent-users" id="recentUsers">
                    <!-- 最近用户列表将通过JS动态生成 -->
                </div>
            </div>
            
            <!-- 相似歌曲 -->
            <div class="sidebar-section">
                <h3 class="sidebar-title">相似歌曲</h3>
                <div class="similar-songs" id="similarSongs">
                    <!-- 相似歌曲列表将通过JS动态生成 -->
                </div>
            </div>
            
            <!-- 包含这首歌的歌单 -->
            <div class="sidebar-section">
                <h3 class="sidebar-title">包含这首歌的歌单</h3>
                <div class="playlists-containing" id="playlistsContaining">
                    <!-- 歌单列表将通过JS动态生成 -->
                </div>
            </div>
        </div>
    </div>
</div>


            </div>
        </main>
    </div>
    
    <!-- 下载弹窗 -->
    <div class="modal-overlay" id="downloadModal">
        <div class="modal-container">
            <div class="modal-header">
                <h3 class="modal-title">下载歌曲</h3>
                <button class="modal-close" onclick="closeDownloadModal()">×</button>
            </div>
            <div class="quality-options" id="qualityOptions">
                <!-- 音质选项将通过JavaScript动态生成 -->
            </div>
            <div class="modal-footer">
                <button class="modal-btn modal-btn-cancel" onclick="closeDownloadModal()">取消</button>
                <button class="modal-btn modal-btn-confirm" id="downloadConfirmBtn" onclick="confirmDownload()">下载</button>
            </div>
        </div>
    </div>
    
    <!-- 分享弹窗 -->
    <div class="modal-overlay" id="shareModal">
        <div class="modal-container">
            <div class="modal-header">
                <h3 class="modal-title">分享歌曲</h3>
                <button class="modal-close" onclick="closeShareModal()">×</button>
            </div>
            <div class="share-link-container">
                <input type="text" class="share-link-input" id="shareLinkInput" readonly>
                <button class="share-copy-btn" onclick="copyShareLink()">复制链接</button>
            </div>
            <div class="share-options">
                <div class="share-option" onclick="shareToWechat()">
                    <span class="share-option-icon">💬</span>
                    <span class="share-option-name">分享到微信</span>
                </div>
                <div class="share-option" onclick="shareToWeibo()">
                    <span class="share-option-icon">📱</span>
                    <span class="share-option-name">分享到微博</span>
                </div>
                <div class="share-option" onclick="shareToQQ()">
                    <span class="share-option-icon">🐧</span>
                    <span class="share-option-name">分享到QQ</span>
                </div>
            </div>
            <div class="modal-footer">
                <button class="modal-btn modal-btn-cancel" onclick="closeShareModal()">关闭</button>
            </div>
        </div>
    </div>
    
    <!-- 收藏弹窗 -->
    <div class="modal-overlay" id="favoriteModal">
        <div class="modal-container">
            <div class="modal-header">
                <h3 class="modal-title">添加到歌单</h3>
                <button class="modal-close" onclick="closeFavoriteModal()">×</button>
            </div>
            <div class="playlist-list" id="playlistList">
                <!-- 歌单列表将通过JavaScript动态生成 -->
            </div>
            <div class="modal-footer">
                <button class="modal-btn modal-btn-cancel" onclick="closeFavoriteModal()">取消</button>
                <button class="modal-btn modal-btn-confirm" onclick="confirmFavorite()">确定</button>
            </div>
        </div>
    </div>
    
    <!-- 云盘上传弹窗 -->
    <div class="modal-overlay" id="cloudUploadModal">
        <div class="modal-container">
            <div class="modal-header">
                <h3 class="modal-title">上传到云盘</h3>
                <button class="modal-close" onclick="closeCloudUploadModal()">×</button>
            </div>
            <div style="margin-bottom: 20px;">
                <label style="display: block; margin-bottom: 8px; font-size: 14px; color: #333; font-weight: 500;">选择文件</label>
                <input type="file" id="cloudUploadInput" accept="audio/*" style="width: 100%; padding: 10px; border: 1px solid #d9d9d9; border-radius: 6px;">
            </div>
            <div style="margin-bottom: 20px;">
                <label style="display: block; margin-bottom: 8px; font-size: 14px; color: #333; font-weight: 500;">歌曲名称</label>
                <input type="text" id="cloudUploadName" placeholder="输入歌曲名称" style="width: 100%; padding: 10px; border: 1px solid #d9d9d9; border-radius: 6px; outline: none;">
            </div>
            <div style="margin-bottom: 20px;">
                <label style="display: block; margin-bottom: 8px; font-size: 14px; color: #333; font-weight: 500;">歌手</label>
                <input type="text" id="cloudUploadArtist" placeholder="输入歌手名称" style="width: 100%; padding: 10px; border: 1px solid #d9d9d9; border-radius: 6px; outline: none;">
            </div>
            <div style="margin-bottom: 20px;">
                <label style="display: block; margin-bottom: 8px; font-size: 14px; color: #333; font-weight: 500;">专辑</label>
                <input type="text" id="cloudUploadAlbum" placeholder="输入专辑名称" style="width: 100%; padding: 10px; border: 1px solid #d9d9d9; border-radius: 6px; outline: none;">
            </div>
            <div class="modal-footer">
                <button class="modal-btn modal-btn-cancel" onclick="closeCloudUploadModal()">取消</button>
                <button class="modal-btn modal-btn-confirm" onclick="confirmCloudUpload()">上传</button>
            </div>
        </div>
    </div>
    
    <!-- 歌词面板 -->
    <div class="lyric-panel" id="lyricPanel">
        <!-- 拖动调整大小的手柄 -->
        <div class="lyric-resize-handle" id="lyricResizeHandle"></div>
        <div class="lyric-panel-header">
            <div class="lyric-panel-title">
                <span>🎵</span>
                <span>歌词</span>
            </div>
            <button class="lyric-panel-close" onclick="toggleLyricPanel()">×</button>
        </div>
        <div class="lyric-panel-song-info">
            <div class="lyric-panel-song-name" id="lyricSongName">未播放歌曲</div>
            <div class="lyric-panel-artist" id="lyricArtistName">未知歌手</div>
        </div>
        <div class="lyric-panel-body" id="lyricPanelBody">
            <div class="lyric-panel-empty">
                <div>暂无歌词</div>
            </div>
        </div>
        <div class="lyric-panel-progress">
            <div class="lyric-progress-bar" id="lyricProgressBar" onclick="seekLyricProgress(event)">
                <div class="lyric-progress-fill" id="lyricProgressFill" style="width: 0%;"></div>
            </div>
            <div class="lyric-progress-time">
                <span id="lyricCurrentTime">0:00</span>
                <span id="lyricTotalTime">0:00</span>
            </div>
        </div>
        <div class="lyric-panel-controls">
            <button class="lyric-control-btn" onclick="lyricPrevSong()" title="上一首">⏮</button>
            <button class="lyric-control-btn play-btn" id="lyricPlayBtn" onclick="lyricTogglePlay()" title="播放/暂停">▶</button>
            <button class="lyric-control-btn" onclick="lyricNextSong()" title="下一首">⏭</button>
        </div>
    </div>
    
    <!-- 歌词面板切换按钮 -->
    <button class="lyric-toggle-btn" id="lyricToggleBtn" onclick="toggleLyricPanel()" title="显示歌词">
        🎵
    </button>
    
    <!-- 视频播放弹窗 -->
    <div class="video-modal" id="videoModal" style="display: none;">
        <div class="video-modal-overlay" onclick="closeVideoModal()"></div>
        <div class="video-modal-content">
            <button class="video-modal-close" onclick="closeVideoModal()">×</button>
            <div class="video-modal-player">
                <video id="videoPlayer" controls autoplay style="width: 100%; height: 100%;"></video>
            </div>
            <div class="video-modal-info" id="videoModalInfo">
                <!-- 视频信息 -->
            </div>
        </div>
    </div>
    
    <!-- 歌曲详细信息面板 -->
    <div class="detail-panel" id="detailPanel">
        <div class="detail-panel-overlay" onclick="toggleDetailPanel()"></div>
        <div class="detail-panel-content">
            <div class="detail-panel-header">
                <button class="detail-panel-close" onclick="toggleDetailPanel()">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                </button>
                <h3>歌曲详情</h3>
            </div>
            <div class="detail-panel-body" id="detailPanelBody">
                <!-- 详细信息将通过JavaScript动态生成 -->
            </div>
        </div>
    </div>
    
    <!-- 引入外部 JS 文件 -->
    <script src="${pageContext.request.contextPath}/static/js/song-detail.js"></script>
</body>
</html>
