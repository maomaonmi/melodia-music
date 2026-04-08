// MV详情页面JavaScript逻辑

const API_BASE_URL = 'http://localhost:3000';
let mvId = null;
let mvData = null;

let commentPagination = {
    currentPage: 1,
    totalComments: 0,
    totalPages: 1
};

document.addEventListener('DOMContentLoaded', function() {
    const urlParams = new URLSearchParams(window.location.search);
    mvId = urlParams.get('id');
    
    if (mvId) {
        loadMvDetail();
        loadMvUrl();
        loadComments();
    } else {
        showError('MV ID不存在');
    }
});

async function loadMvDetail() {
    try {
        const response = await fetch(`${API_BASE_URL}/mv/detail?mvid=${mvId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.data) {
            mvData = data.data;
            renderMvInfo(data.data);
            loadRelatedMvs();
            checkMvCollectionStatus();
        } else {
            showError('加载MV信息失败');
        }
    } catch (error) {
        console.error('加载MV详情失败:', error);
        showError('网络错误，请稍后重试');
    }
}

async function loadMvUrl() {
    try {
        const response = await fetch(`${API_BASE_URL}/mv/url?id=${mvId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.data && data.data.url) {
            renderVideoPlayer(data.data.url);
        } else {
            showError('无法加载视频');
        }
    } catch (error) {
        console.error('加载MV URL失败:', error);
        showError('网络错误，请稍后重试');
    }
}

async function loadComments() {
    commentPagination.currentPage = 1;
    commentPagination.totalComments = 0;
    commentPagination.totalPages = 1;
    
    await renderHotComments();
    await renderNewComments();
}

async function renderHotComments() {
    try {
        const response = await fetch(`${API_BASE_URL}/comment/hot?id=${mvId}&type=1&limit=10`);
        const data = await response.json();
        
        if (data.code === 200 && data.hotComments) {
            const hotCommentsList = document.getElementById('hot-comments-list');
            if (hotCommentsList) {
                hotCommentsList.innerHTML = data.hotComments.length > 0 
                    ? data.hotComments.map(comment => renderCommentItem(comment)).join('')
                    : '<div style="text-align: center; padding: 20px; color: rgba(255,255,255,0.7);">暂无热门评论</div>';
            }
        }
    } catch (error) {
        console.error('加载热门评论失败:', error);
    }
}

async function renderNewComments() {
    try {
        const offset = (commentPagination.currentPage - 1) * 20;
        const response = await fetch(`${API_BASE_URL}/comment/mv?id=${mvId}&limit=20&offset=${offset}`);
        const data = await response.json();
        
        if (data.code === 200) {
            commentPagination.totalComments = data.total || 0;
            commentPagination.totalPages = Math.ceil(commentPagination.totalComments / 20);
            
            document.getElementById('comment-total-count').textContent = `${commentPagination.totalComments} 条评论`;
            
            const commentsList = document.getElementById('comments-list');
            if (commentsList) {
                commentsList.innerHTML = data.comments && data.comments.length > 0
                    ? data.comments.map(comment => renderCommentItem(comment)).join('')
                    : '<div style="text-align: center; padding: 20px; color: rgba(255,255,255,0.7);">暂无评论，快来抢沙发吧~</div>';
            }
            
            updatePaginationControls();
        }
    } catch (error) {
        console.error('加载评论失败:', error);
        const commentsList = document.getElementById('comments-list');
        if (commentsList) {
            commentsList.innerHTML = '<div style="text-align: center; padding: 20px; color: rgba(255,255,255,0.7);">加载评论失败</div>';
        }
    }
}

function renderCommentItem(comment) {
    const userAvatar = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : '';
    const userName = comment.user && comment.user.nickname ? comment.user.nickname : '匿名用户';
    const time = formatTime(comment.time);
    const likedCount = comment.likedCount || 0;
    const isLiked = comment.liked || false;
    const content = comment.content || '';
    const commentId = comment.id;
    const userId = comment.user && comment.user.userId ? comment.user.userId : '';
    const replyCount = comment.replyCount || 0;
    
    return `
        <div class="comment-item" data-comment-id="${commentId}">
            <div class="comment-avatar">
                <img src="${userAvatar}" alt="${userName}" 
                     onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%20icon%2C%20simple%20design&image_size=square'">
            </div>
            <div class="comment-content">
                <div class="comment-user">
                    <span class="comment-user-name">${userName}</span>
                    <span class="comment-time">${time}</span>
                </div>
                <div class="comment-text">${content}</div>
                <div class="comment-actions">
                    <span class="comment-action ${isLiked ? 'liked' : ''}" onclick="likeComment(${commentId}, ${isLiked})">
                        <span>👍</span>
                        <span class="like-count">${likedCount}</span>
                    </span>
                    <span class="comment-action" onclick="hugComment(${commentId}, ${userId})">
                        <span>🤗</span>
                        <span>抱一抱</span>
                    </span>
                    <span class="comment-action" onclick="showReplyInput(${commentId})">
                        <span>💬</span>
                        <span>回复</span>
                    </span>
                    <span class="comment-action" onclick="deleteComment(${commentId})">
                        <span>🗑️</span>
                        <span>删除</span>
                    </span>
                </div>
                
                <!-- 回复输入框 -->
                <div class="reply-input-container" id="reply-input-${commentId}">
                    <textarea class="reply-textarea" id="reply-textarea-${commentId}" placeholder="回复 ${userName}..."></textarea>
                    <div class="reply-buttons">
                        <button class="reply-cancel-btn" onclick="hideReplyInput(${commentId})">取消</button>
                        <button class="reply-submit-btn" onclick="submitReply(${commentId})">发送</button>
                    </div>
                </div>
                
                <!-- 楼层评论 -->
                ${replyCount > 0 ? `
                    <div class="show-floor-btn" onclick="toggleFloorComments(${commentId})">
                        <span>展开 ${replyCount} 条回复 ▼</span>
                    </div>
                ` : ''}
                <div class="floor-comments" id="floor-comments-${commentId}">
                    <!-- 楼层评论将通过JavaScript动态加载 -->
                </div>
            </div>
        </div>
    `;
}

async function submitComment() {
    const textarea = document.getElementById('comment-textarea');
    if (!textarea || !textarea.value.trim()) {
        alert('请输入评论内容');
        return;
    }
    
    try {
        const cookie = localStorage.getItem('netease_cookie');
        let url = `${API_BASE_URL}/comment?t=1&type=1&id=${mvId}&content=${encodeURIComponent(textarea.value)}`;
        if (cookie) {
            url += `&cookie=${encodeURIComponent(cookie)}`;
        }
        
        const response = await fetch(url, { method: 'POST' });
        const data = await response.json();
        
        if (data.code === 200) {
            alert('评论成功！');
            textarea.value = '';
            await renderNewComments();
        } else {
            alert('评论失败: ' + (data.message || '请先登录网易云音乐账号'));
        }
    } catch (error) {
        console.error('评论失败:', error);
        alert('评论失败，请重试');
    }
}

async function likeComment(commentId, isLiked) {
    try {
        const t = isLiked ? 0 : 1;
        const cookie = localStorage.getItem('netease_cookie');
        let url = `${API_BASE_URL}/comment/like?id=${mvId}&cid=${commentId}&t=${t}&type=1`;
        if (cookie) {
            url += `&cookie=${encodeURIComponent(cookie)}`;
        }
        
        const response = await fetch(url, { method: 'POST' });
        const data = await response.json();
        
        if (data.code === 200) {
            const commentItem = document.querySelector(`[data-comment-id="${commentId}"]`);
            if (commentItem) {
                const likeBtn = commentItem.querySelector('.comment-action:first-child');
                const likeCount = likeBtn.querySelector('.like-count');
                const currentCount = parseInt(likeCount.textContent);
                
                if (isLiked) {
                    likeBtn.classList.remove('liked');
                    likeCount.textContent = currentCount - 1;
                } else {
                    likeBtn.classList.add('liked');
                    likeCount.textContent = currentCount + 1;
                }
                
                likeBtn.onclick = function() {
                    likeComment(commentId, !isLiked);
                };
            }
        } else {
            alert('点赞失败: ' + (data.message || '请先登录网易云音乐账号'));
        }
    } catch (error) {
        console.error('点赞失败:', error);
        alert('点赞失败，请重试');
    }
}

async function hugComment(commentId, userId) {
    try {
        const cookie = localStorage.getItem('netease_cookie');
        let url = `${API_BASE_URL}/hug/comment?uid=${userId}&cid=${commentId}&sid=${mvId}`;
        if (cookie) {
            url += `&cookie=${encodeURIComponent(cookie)}`;
        }
        
        const response = await fetch(url, { method: 'POST' });
        const data = await response.json();
        
        if (data.code === 200) {
            alert('抱一抱成功！');
        } else {
            alert('抱一抱失败: ' + (data.message || '请先登录网易云音乐账号'));
        }
    } catch (error) {
        console.error('抱一抱失败:', error);
        alert('抱一抱失败，请重试');
    }
}

async function deleteComment(commentId) {
    if (!confirm('确定要删除这条评论吗？')) {
        return;
    }
    
    try {
        const cookie = localStorage.getItem('netease_cookie');
        let url = `${API_BASE_URL}/comment?t=0&type=1&id=${mvId}&commentId=${commentId}`;
        if (cookie) {
            url += `&cookie=${encodeURIComponent(cookie)}`;
        }
        
        const response = await fetch(url, { method: 'POST' });
        const data = await response.json();
        
        if (data.code === 200) {
            alert('删除成功！');
            await renderHotComments();
            await renderNewComments();
        } else {
            alert('删除失败: ' + (data.message || '请先登录网易云音乐账号'));
        }
    } catch (error) {
        console.error('删除评论失败:', error);
        alert('删除评论失败，请重试');
    }
}

function showReplyInput(commentId) {
    const replyInput = document.getElementById(`reply-input-${commentId}`);
    if (replyInput) {
        replyInput.style.display = 'block';
        const textarea = document.getElementById(`reply-textarea-${commentId}`);
        if (textarea) {
            textarea.focus();
        }
    }
}

function hideReplyInput(commentId) {
    const replyInput = document.getElementById(`reply-input-${commentId}`);
    if (replyInput) {
        replyInput.style.display = 'none';
        const textarea = document.getElementById(`reply-textarea-${commentId}`);
        if (textarea) {
            textarea.value = '';
        }
    }
}

async function submitReply(commentId) {
    const textarea = document.getElementById(`reply-textarea-${commentId}`);
    if (!textarea || !textarea.value.trim()) {
        alert('请输入回复内容');
        return;
    }
    
    try {
        const cookie = localStorage.getItem('netease_cookie');
        let url = `${API_BASE_URL}/comment?t=1&type=2&id=${mvId}&content=${encodeURIComponent(textarea.value)}&commentId=${commentId}`;
        if (cookie) {
            url += `&cookie=${encodeURIComponent(cookie)}`;
        }
        
        const response = await fetch(url, { method: 'POST' });
        const data = await response.json();
        
        if (data.code === 200) {
            alert('回复成功！');
            hideReplyInput(commentId);
            await toggleFloorComments(commentId);
        } else {
            alert('回复失败: ' + (data.message || '请先登录网易云音乐账号'));
        }
    } catch (error) {
        console.error('回复失败:', error);
        alert('回复失败，请重试');
    }
}

async function toggleFloorComments(commentId) {
    const floorContainer = document.getElementById(`floor-comments-${commentId}`);
    if (!floorContainer) return;
    
    const isVisible = floorContainer.style.display !== 'none';
    
    if (isVisible) {
        floorContainer.style.display = 'none';
    } else {
        floorContainer.style.display = 'block';
        const floorComments = await getFloorComments(commentId);
        if (floorComments.length > 0) {
            const floorElements = floorComments.map(floorComment => {
                const userAvatar = floorComment.user && floorComment.user.avatarUrl ? floorComment.user.avatarUrl : 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20default%20profile%20picture&image_size=square';
                const userName = floorComment.user && floorComment.user.nickname ? floorComment.user.nickname : '未知用户';
                const content = floorComment.content || '暂无内容';
                const time = formatTime(floorComment.time || Date.now());
                const likedCount = floorComment.likedCount || 0;
                
                return `
                    <div class="floor-comment-item">
                        <div class="floor-comment-avatar">
                            <img src="${userAvatar}" alt="${userName}">
                        </div>
                        <div class="floor-comment-content">
                            <div class="floor-comment-header">
                                <span class="floor-comment-user">${userName}</span>
                                <span class="floor-comment-time">${time}</span>
                            </div>
                            <div class="floor-comment-text">${content}</div>
                            <div class="floor-comment-actions">
                                <span class="floor-comment-likes">👍 ${likedCount}</span>
                            </div>
                        </div>
                    </div>
                `;
            });
            floorContainer.innerHTML = floorElements.join('');
        } else {
            floorContainer.innerHTML = '<div style="text-align: center; padding: 20px; color: rgba(255,255,255,0.7);">暂无回复</div>';
        }
    }
}

async function getFloorComments(commentId) {
    try {
        const response = await fetch(`${API_BASE_URL}/comment/floor?id=${commentId}&type=1`);
        const data = await response.json();
        
        if (data.code === 200 && data.comments) {
            return data.comments;
        }
        return [];
    } catch (error) {
        console.error('加载楼层评论失败:', error);
        return [];
    }
}

function updatePaginationControls() {
    const paginationContainer = document.getElementById('pagination-container');
    const currentPageEl = document.getElementById('current-page');
    const totalPagesEl = document.getElementById('total-pages');
    const prevBtn = document.getElementById('prev-page');
    const nextBtn = document.getElementById('next-page');
    
    if (!paginationContainer || !currentPageEl || !totalPagesEl || !prevBtn || !nextBtn) {
        return;
    }
    
    if (commentPagination.totalComments > 0) {
        paginationContainer.style.display = 'flex';
        
        currentPageEl.textContent = commentPagination.currentPage;
        totalPagesEl.textContent = commentPagination.totalPages;
        
        prevBtn.disabled = commentPagination.currentPage <= 1;
        nextBtn.disabled = commentPagination.currentPage >= commentPagination.totalPages;
    } else {
        paginationContainer.style.display = 'none';
    }
}

function changePage(delta) {
    const newPage = commentPagination.currentPage + delta;
    
    if (newPage < 1 || newPage > commentPagination.totalPages) {
        return;
    }
    
    commentPagination.currentPage = newPage;
    
    renderNewComments();
    
    const commentsSection = document.querySelector('.comment-section');
    if (commentsSection) {
        commentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
}

async function loadRelatedMvs() {
    try {
        if (!mvData || !mvData.artists || !mvData.artists[0]) {
            console.warn('无法获取歌手信息，跳过相关MV加载');
            document.getElementById('related-mvs').innerHTML = '<div class="no-results">暂无相关MV</div>';
            return;
        }
        
        const artistId = mvData.artists[0].id;
        console.log('加载歌手MV，歌手ID:', artistId);
        
        const response = await fetch(`${API_BASE_URL}/artist/mv?id=${artistId}&limit=10`);
        const data = await response.json();
        
        console.log('歌手MV响应:', data);
        
        if (data.code === 200 && data.mvs && data.mvs.length > 0) {
            renderRelatedMvs(data.mvs);
        } else {
            console.warn('歌手MV数据为空');
            document.getElementById('related-mvs').innerHTML = '<div class="no-results">暂无相关MV</div>';
        }
    } catch (error) {
        console.error('加载相关MV失败:', error);
        document.getElementById('related-mvs').innerHTML = '<div class="no-results">加载失败，请刷新重试</div>';
    }
}

function renderVideoPlayer(videoUrl) {
    const container = document.getElementById('mv-video-container');
    container.innerHTML = `
        <video controls autoplay>
            <source src="${videoUrl}" type="video/mp4">
            您的浏览器不支持视频播放
        </video>
    `;
}

function renderMvInfo(mv) {
    const container = document.getElementById('mv-info-card');
    
    const artistName = mv.artistName || (mv.artists && mv.artists[0] ? mv.artists[0].name : '未知歌手');
    const artistId = mv.artistId || (mv.artists && mv.artists[0] ? mv.artists[0].id : '');
    const playCount = formatPlayCount(mv.playCount || 0);
    const publishTime = mv.publishTime || '未知';
    const subCount = formatPlayCount(mv.subCount || 0);
    const shareCount = formatPlayCount(mv.shareCount || 0);
    const likeCount = formatPlayCount(mv.likeCount || 0);
    const desc = mv.desc || mv.briefDesc || '暂无描述';
    
    container.innerHTML = `
        <h1 class="mv-title">${mv.name}</h1>
        
        <div class="mv-meta">
            <div class="meta-item">
                <span class="meta-icon">▶</span>
                <span class="meta-value">${playCount}</span>
            </div>
            <div class="meta-item">
                <span class="meta-icon">📅</span>
                <span class="meta-value">${publishTime}</span>
            </div>
            <div class="meta-item">
                <span class="meta-icon">👥</span>
                <span class="meta-value">${subCount} 收藏</span>
            </div>
            <div class="meta-item">
                <span class="meta-icon">🔗</span>
                <span class="meta-value">${shareCount} 分享</span>
            </div>
            <div class="meta-item">
                <span class="meta-icon">❤️</span>
                <span class="meta-value">${likeCount} 喜欢</span>
            </div>
        </div>
        
        <div class="mv-artist-info">
            <div class="artist-avatar">
                <img src="${mv.artists && mv.artists[0] ? mv.artists[0].img1v1Url : ''}" 
                     alt="${artistName}"
                     onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=artist%20avatar%2C%20high%20quality&image_size=square'">
            </div>
            <div class="artist-details">
                <div class="artist-name">${artistName}</div>
                <div class="artist-followers">粉丝数: ${formatPlayCount(mv.artists && mv.artists[0] ? mv.artists[0].fansCount || 0 : 0)}</div>
            </div>
            <button class="follow-btn" onclick="goToArtistDetail(${artistId})">查看详情</button>
        </div>
        
        <div class="mv-actions">
            <button class="action-btn primary" onclick="likeMv()">
                <span>❤️</span>
                <span>喜欢</span>
            </button>
            <button class="action-btn" id="collect-btn" onclick="collectMv()">
                <span>🤍</span>
                <span>收藏</span>
            </button>
            <button class="action-btn" onclick="shareMv()">
                <span>🔗</span>
                <span>分享</span>
            </button>
            <button class="action-btn" onclick="downloadMv()">
                <span>⬇️</span>
                <span>下载</span>
            </button>
        </div>
        
        <div class="mv-description">
            <strong>简介：</strong>${desc}
        </div>
    `;
}

function renderRelatedMvs(mvs) {
    const container = document.getElementById('related-mvs');
    
    if (!mvs || mvs.length === 0) {
        container.innerHTML = '<div class="no-results">暂无相关MV</div>';
        return;
    }
    
    const mvElements = mvs.map(mv => {
        let coverUrl = mv.cover || mv.picUrl || mv.imgurl || mv.imgurl16v9 || mv.coverUrl || '';
        
        if (coverUrl && coverUrl.startsWith('http://')) {
            coverUrl = coverUrl.replace('http://', 'https://');
        }
        
        const playCount = formatPlayCount(mv.playCount || 0);
        const artistName = mv.artistName || (mv.artists && mv.artists[0] ? mv.artists[0].name : '未知歌手');
        const relatedMvId = mv.id || mv.mvid;
        
        return `
            <div class="related-mv-item" onclick="goToMvDetail(${relatedMvId})">
                <div class="related-mv-cover">
                    <img src="${coverUrl}" alt="${mv.name}" 
                         onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=landscape_16_9'">
                    <div class="related-mv-play-count">
                        <span>▶</span>
                        <span>${playCount}</span>
                    </div>
                </div>
                <div class="related-mv-info">
                    <div class="related-mv-title">${mv.name}</div>
                    <div class="related-mv-artist">${artistName}</div>
                </div>
            </div>
        `;
    });
    
    container.innerHTML = mvElements.join('');
}

function formatPlayCount(count) {
    if (!count) return '0';
    if (count >= 100000000) {
        return (count / 100000000).toFixed(1) + '亿';
    } else if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

function formatTime(timestamp) {
    if (!timestamp) return '';
    const date = new Date(timestamp);
    const now = new Date();
    const diff = now - date;
    
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);
    
    if (minutes < 1) return '刚刚';
    if (minutes < 60) return `${minutes}分钟前`;
    if (hours < 24) return `${hours}小时前`;
    if (days < 7) return `${days}天前`;
    
    return `${date.getMonth() + 1}月${date.getDate()}日`;
}

function showError(message) {
    document.getElementById('mv-video-container').innerHTML = `
        <div style="display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100%; color: #999;">
            <div style="font-size: 48px; margin-bottom: 16px;">⚠️</div>
            <div style="font-size: 16px;">${message}</div>
        </div>
    `;
}

function likeMv() {
    alert('喜欢功能开发中...');
}

let isMvCollected = false;

async function checkMvCollectionStatus() {
    try {
        const userData = localStorage.getItem('netease_user_info');
        if (!userData) {
            return false;
        }
        
        const user = JSON.parse(userData);
        const userId = user.userId || user.id || user.uid;
        
        if (!userId || !mvId) {
            return false;
        }
        
        const response = await fetch('/api/mv/check-collected?userId=' + userId + '&mvId=' + mvId);
        const result = await response.json();
        
        if (result.code === 200 && result.data) {
            isMvCollected = result.data.isCollected;
            updateCollectButton();
            return isMvCollected;
        }
        return false;
    } catch (error) {
        console.error('检查收藏状态失败:', error);
        return false;
    }
}

function updateCollectButton() {
    const collectBtn = document.getElementById('collect-btn');
    if (collectBtn) {
        if (isMvCollected) {
            collectBtn.innerHTML = '<span>❤️</span> 已收藏';
            collectBtn.classList.add('collected');
        } else {
            collectBtn.innerHTML = '<span>🤍</span> 收藏';
            collectBtn.classList.remove('collected');
        }
    }
}

async function collectMv() {
    const userData = localStorage.getItem('netease_user_info');
    if (!userData) {
        alert('请先登录');
        window.location.href = 'login.jsp';
        return;
    }
    
    const user = JSON.parse(userData);
    const userId = user.userId || user.id || user.uid;
    
    if (!userId) {
        alert('请先登录');
        window.location.href = 'login.jsp';
        return;
    }
    
    if (!mvData) {
        alert('MV数据未加载');
        return;
    }
    
    try {
        if (isMvCollected) {
            const response = await fetch('/api/mv/uncollect', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    userId: userId,
                    mvId: parseInt(mvId)
                })
            });
            
            const result = await response.json();
            
            if (result.code === 200) {
                isMvCollected = false;
                updateCollectButton();
                alert('取消收藏成功');
            } else {
                alert(result.message || '取消收藏失败');
            }
        } else {
            const artistName = mvData.artistName || (mvData.artists && mvData.artists[0] ? mvData.artists[0].name : '未知歌手');
            let coverUrl = mvData.cover || mvData.coverUrl || mvData.picUrl || mvData.imgurl || mvData.imgurl16v9 || '';
            if (!coverUrl && mvData.artists && mvData.artists[0]) {
                coverUrl = mvData.artists[0].img1v1Url || '';
            }
            if (coverUrl && coverUrl.startsWith('http://')) {
                coverUrl = coverUrl.replace('http://', 'https://');
            }
            const playCount = mvData.playCount || 0;
            const duration = mvData.duration || 0;
            
            console.log('收藏MV数据:', {
                mvId: mvId,
                mvName: mvData.name,
                artistName: artistName,
                coverUrl: coverUrl,
                playCount: playCount,
                duration: duration
            });
            
            const response = await fetch('/api/mv/collect', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    userId: userId,
                    mvId: parseInt(mvId),
                    mvName: mvData.name,
                    artistName: artistName,
                    coverUrl: coverUrl,
                    playCount: playCount,
                    duration: duration
                })
            });
            
            const result = await response.json();
            
            if (result.code === 200) {
                isMvCollected = true;
                updateCollectButton();
                alert('收藏成功');
            } else {
                alert(result.message || '收藏失败');
            }
        }
    } catch (error) {
        console.error('收藏操作失败:', error);
        alert('操作失败，请重试');
    }
}

function shareMv() {
    const url = window.location.href;
    if (navigator.share) {
        navigator.share({
            title: mvData ? mvData.name : 'MV',
            url: url
        });
    } else {
        navigator.clipboard.writeText(url).then(() => {
            alert('链接已复制到剪贴板');
        });
    }
}

function downloadMv() {
    alert('下载功能开发中...');
}

function goToMvDetail(mvId) {
    window.location.href = `mv-detail.jsp?id=${mvId}`;
}

function goToArtistDetail(artistId) {
    window.location.href = `artist-detail.jsp?id=${artistId}`;
}
