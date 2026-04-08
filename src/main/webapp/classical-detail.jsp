<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>世界级古典钢琴曲音乐珍藏 - Vibe Music</title>
    <link rel="stylesheet" href="/static/css/main.css">
</head>
<body>
    <!-- 主容器 -->
    <div class="app-container">

        <!-- 主内容区 -->
        <main class="main-content detail-page">
            <!-- 顶部搜索栏 -->
            <header class="top-header">
                <div class="search-container">
                    <div class="search-box">
                        <i class="search-icon">🔍</i>
                        <input type="text" placeholder="搜索..." class="search-input">
                    </div>
                    <div class="theme-toggle">
                        <i class="theme-icon">🌙</i>
                    </div>
                </div>
                <div class="user-container">
                    <button class="login-btn">登录</button>
                </div>
            </header>

            <!-- 详情页内容区 -->
            <section class="detail-section">
                <!-- 专辑头部信息 -->
                <div class="album-header">
                    <div class="album-cover">
                        <img src="https://picsum.photos/400/400?random=12" alt="世界级古典钢琴曲音乐珍藏">
                    </div>
                    <div class="album-info">
                        <h1 class="album-title">世界级古典钢琴曲音乐珍藏</h1>
                        <p class="album-desc">钢琴，乐器之王，钢琴文化发展至今，已经有不计其数的脍炙人口的钢琴曲流传下来，其中一些流传至今，仍是社会上流人士的...</p>
                        <div class="album-meta">
                            <span class="album-creator">Vibe Music</span>
                            <span class="album-separator">•</span>
                            <span class="album-tracks">43首歌曲</span>
                        </div>
                        <div class="album-actions">
                            <button class="primary-btn play-all-btn">▶️ 播放全部</button>
                            <button class="secondary-btn like-btn">❤️</button>
                        </div>
                    </div>
                </div>

                <!-- 专辑内容切换 -->
                <div class="album-tabs">
                    <button class="tab-btn active">歌曲</button>
                    <button class="tab-btn">评论</button>
                </div>

                <!-- 歌曲列表 -->
                <div class="album-songs">
                    <div class="song-list">
                        <div class="song-item active">
                            <div class="song-index">1</div>
                            <div class="song-info">
                                <img src="https://picsum.photos/100/100?random=13" alt="月光" class="song-cover">
                                <div class="song-detail">
                                    <h3 class="song-title">月光</h3>
                                    <p class="song-artist">Claude Debussy</p>
                                    <p class="song-album">世界著名交响乐团演奏的古典音乐系列之三 世界著名钢琴曲</p>
                                </div>
                            </div>
                            <div class="song-likes">❤️</div>
                            <div class="song-time">05:06</div>
                            <button class="play-btn">▶️</button>
                        </div>
                        <div class="song-item">
                            <div class="song-index">2</div>
                            <div class="song-info">
                                <img src="https://picsum.photos/100/100?random=14" alt="Mozart: The Magic Flute, Queen of the Night" class="song-cover">
                                <div class="song-detail">
                                    <h3 class="song-title">Mozart: The Magic Flute, Queen of the Night</h3>
                                    <p class="song-artist">Edda Moser</p>
                                    <p class="song-album">Murmurs of Earth</p>
                                </div>
                            </div>
                            <div class="song-likes">🤍</div>
                            <div class="song-time">02:38</div>
                            <button class="play-btn">▶️</button>
                        </div>
                        <div class="song-item">
                            <div class="song-index">3</div>
                            <div class="song-info">
                                <img src="https://picsum.photos/100/100?random=15" alt="The Golden Harp" class="song-cover">
                                <div class="song-detail">
                                    <h3 class="song-title">The Golden Harp</h3>
                                    <p class="song-artist">Ethno Music Project</p>
                                    <p class="song-album">Emerald Valley</p>
                                </div>
                            </div>
                            <div class="song-likes">🤍</div>
                            <div class="song-time">04:12</div>
                            <button class="play-btn">▶️</button>
                        </div>
                        <div class="song-item">
                            <div class="song-index">4</div>
                            <div class="song-info">
                                <img src="https://picsum.photos/100/100?random=16" alt="《费加罗的婚礼》序曲" class="song-cover">
                                <div class="song-detail">
                                    <h3 class="song-title">《费加罗的婚礼》序曲</h3>
                                    <p class="song-artist">George Szell</p>
                                    <p class="song-album">世界著名交响乐团演奏的古典音乐系列之五 世界著名序曲</p>
                                </div>
                            </div>
                            <div class="song-likes">🤍</div>
                            <div class="song-time">04:01</div>
                            <button class="play-btn">▶️</button>
                        </div>
                        <div class="song-item">
                            <div class="song-index">5</div>
                            <div class="song-info">
                                <img src="https://picsum.photos/100/100?random=17" alt="D小调托卡塔与赋格 作品565" class="song-cover">
                                <div class="song-detail">
                                    <h3 class="song-title">D小调托卡塔与赋格 作品565</h3>
                                    <p class="song-artist">Gewandhausorchester Leipzig</p>
                                    <p class="song-album">Swinging Bach</p>
                                </div>
                            </div>
                            <div class="song-likes">🤍</div>
                            <div class="song-time">05:58</div>
                            <button class="play-btn">▶️</button>
                        </div>
                    </div>
                </div>
            </section>
        </main>
    </div>

    <!-- HTML5 Audio元素 -->
    <audio id="audioPlayer" preload="auto"></audio>

    <!-- 悬浮播放列表 -->
    <div class="playlist-overlay" id="playlistOverlay" style="display: none;">
        <aside class="sidebar-right floating-playlist">
            <div class="playlist-container">
                <div class="playlist-header">
                    <h3>播放列表</h3>
                    <div class="playlist-actions">
                        <button class="action-btn">🔀</button>
                        <button class="action-btn close-btn" id="closePlaylist">✕</button>
                    </div>
                </div>
                <div class="playlist-content">
                    <ul class="playlist-list">
                        <li class="playlist-item active">
                            <img src="https://picsum.photos/80/80?random=6" alt="I Know Places" class="playlist-cover">
                            <div class="playlist-info">
                                <h4 class="playlist-title">I Know Places</h4>
                                <p class="playlist-artist">Taylor Swift</p>
                            </div>
                            <div class="playlist-time">03:35</div>
                        </li>
                        <li class="playlist-item">
                            <img src="https://picsum.photos/80/80?random=7" alt="Style" class="playlist-cover">
                            <div class="playlist-info">
                                <h4 class="playlist-title">Style</h4>
                                <p class="playlist-artist">Taylor Swift</p>
                            </div>
                            <div class="playlist-time">03:51</div>
                        </li>
                        <li class="playlist-item">
                            <img src="https://picsum.photos/80/80?random=8" alt="All We Know" class="playlist-cover">
                            <div class="playlist-info">
                                <h4 class="playlist-title">All We Know</h4>
                                <p class="playlist-artist">The Chainsmokers, Phoebe Ryan</p>
                            </div>
                            <div class="playlist-time">02:41</div>
                        </li>
                        <li class="playlist-item">
                            <img src="https://picsum.photos/80/80?random=9" alt="Gasoline" class="playlist-cover">
                            <div class="playlist-info">
                                <h4 class="playlist-title">Gasoline</h4>
                                <p class="playlist-artist">Halsey</p>
                            </div>
                            <div class="playlist-time">03:19</div>
                        </li>
                        <li class="playlist-item">
                            <img src="https://picsum.photos/80/80?random=10" alt="my hair" class="playlist-cover">
                            <div class="playlist-info">
                                <h4 class="playlist-title">my hair</h4>
                                <p class="playlist-artist">Ariana Grande</p>
                            </div>
                            <div class="playlist-time">03:20</div>
                        </li>
                    </ul>
                </div>
            </div>
        </aside>
    </div>

    <!-- 底部播放器 -->
    <footer class="bottom-player">
        <div class="player-left">
            <img src="https://picsum.photos/120/120?random=12" alt="当前播放" class="player-cover">
            <div class="player-info">
                <h4 class="player-title">I Know Places</h4>
                <p class="player-artist">Taylor Swift</p>
            </div>
            <div class="player-actions">
                <button class="player-btn">❤️</button>
                <button class="player-btn">•••</button>
            </div>
        </div>
        <div class="player-center">
            <div class="player-controls">
                <button class="control-btn">🔀</button>
                <button class="control-btn">⏮️</button>
                <button class="control-btn play-btn">⏸️</button>
                <button class="control-btn">⏭️</button>
                <button class="control-btn">🔁</button>
            </div>
            <div class="player-progress">
                <span class="progress-time current-time">00:03</span>
                <div class="progress-bar">
                    <div class="progress-current"></div>
                    <div class="progress-handle"></div>
                </div>
                <span class="progress-time total-time">04:08</span>
            </div>
        </div>
        <div class="player-right">
            <div class="volume-control">
                <button class="volume-btn">🔊</button>
                <div class="volume-bar">
                    <div class="volume-current"></div>
                    <div class="volume-handle"></div>
                </div>
            </div>
            <div class="player-settings">
                <button class="settings-btn">📱</button>
                <button class="settings-btn playlist-btn" id="playlistToggleBtn">📋</button>
                <button class="settings-btn">•••</button>
            </div>
        </div>
    </footer>

    <!-- JavaScript -->
    <script src="/static/js/main.js?v=20260125"></script>
</body>
</html>