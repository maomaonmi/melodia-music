// 视频详情页JavaScript逻辑

let videoId = null;
let videoData = null;
let currentCommentPage = 1;

const API_BASE_URL = 'http://localhost:3000';

document.addEventListener('DOMContentLoaded', function() {
    const urlParams = new URLSearchParams(window.location.search);
    videoId = urlParams.get('id');
    
    if (videoId) {
        loadVideoDetail();
        loadVideoUrl();
        loadVideoInfo();
        loadComments();
    } else {
        showError('视频ID不存在');
    }
});

async function loadVideoDetail() {
    try {
        const response = await fetch(`${API_BASE_URL}/video/detail?id=${videoId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.data) {
            videoData = data.data;
            renderVideoInfo();
            loadRelatedVideos();
        } else {
            showError('加载视频详情失败');
        }
    } catch (error) {
        console.error('加载视频详情失败:', error);
        showError('网络错误，请稍后重试');
    }
}

async function loadVideoUrl() {
    const player = document.getElementById('video-player');
    
    try {
        const response = await fetch(`${API_BASE_URL}/video/url?id=${videoId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.urls && data.urls.length > 0) {
            const videoUrl = data.urls[0].url;
            player.innerHTML = `
                <video controls autoplay>
                    <source src="${videoUrl}" type="video/mp4">
                    您的浏览器不支持视频播放
                </video>
            `;
        } else {
            player.innerHTML = '<div class="no-results">无法加载视频</div>';
        }
    } catch (error) {
        console.error('加载视频地址失败:', error);
        player.innerHTML = '<div class="no-results">加载视频地址失败</div>';
    }
}

async function loadVideoInfo() {
    try {
        const response = await fetch(`${API_BASE_URL}/video/detail/info?vid=${videoId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.likedCount !== undefined) {
            updateVideoStats(data);
        }
    } catch (error) {
        console.error('加载视频统计信息失败:', error);
    }
}

function renderVideoInfo() {
    const infoSection = document.getElementById('video-info');
    
    if (!videoData) {
        infoSection.innerHTML = '<div class="no-results">暂无视频信息</div>';
        return;
    }
    
    const title = videoData.title || '未知视频';
    const description = videoData.description || '暂无描述';
    const publishTime = videoData.publishTime ? new Date(videoData.publishTime).toLocaleDateString('zh-CN') : '未知时间';
    const playCount = formatPlayCount(videoData.playTime || 0);
    const duration = formatDuration(videoData.durationms || 0);
    const tags = videoData.videoGroup || [];
    
    infoSection.innerHTML = `
        <h2 class="video-title">${title}</h2>
        <div class="video-meta">
            <div class="video-meta-item">
                播放: <span>${playCount}</span>
            </div>
            <div class="video-meta-item">
                时长: <span>${duration}</span>
            </div>
            <div class="video-meta-item">
                发布: <span>${publishTime}</span>
            </div>
        </div>
        <div class="video-description">${description}</div>
        <div class="video-tags">
            ${tags.map(tag => `<span class="video-tag">${tag}</span>`).join('')}
        </div>
    `;
    
    renderCreatorInfo();
}

function renderCreatorInfo() {
    const creatorSection = document.getElementById('creator-info');
    
    if (!videoData || !videoData.creator) {
        creatorSection.innerHTML = '<div class="no-results">暂无创作者信息</div>';
        return;
    }
    
    const creator = videoData.creator;
    const avatarUrl = creator.avatarUrl || creator.avatar || '';
    const name = creator.nickname || creator.userName || '未知创作者';
    const signature = creator.signature || '这个人很懒，什么都没留下';
    const followeds = formatCount(creator.followeds || 0);
    const follows = formatCount(creator.follows || 0);
    
    creatorSection.innerHTML = `
        <div class="creator-avatar">
            <img src="${avatarUrl}" alt="${name}" onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20minimalist&image_size=square'">
        </div>
        <div class="creator-info">
            <div class="creator-name">${name}</div>
            <div class="creator-stats">
                <div>粉丝: <span>${followeds}</span></div>
                <div>关注: <span>${follows}</span></div>
            </div>
        </div>
    `;
}

function updateVideoStats(stats) {
    const infoSection = document.getElementById('video-info');
    
    const statsHtml = `
        <div class="video-meta">
            <div class="video-meta-item">
                点赞: <span>${formatCount(stats.likedCount || 0)}</span>
            </div>
            <div class="video-meta-item">
                分享: <span>${formatCount(stats.shareCount || 0)}</span>
            </div>
            <div class="video-meta-item">
                评论: <span>${formatCount(stats.commentCount || 0)}</span>
            </div>
        </div>
    `;
    
    const existingMeta = infoSection.querySelector('.video-meta');
    if (existingMeta) {
        existingMeta.insertAdjacentHTML('afterend', statsHtml);
    }
}

async function loadRelatedVideos() {
    try {
        const response = await fetch(`${API_BASE_URL}/related/allvideo?id=${videoId}`);
        const data = await response.json();
        
        if (data.code === 200 && data.data && data.data.length > 0) {
            renderRelatedVideos(data.data);
        } else {
            renderNoRelatedVideos();
        }
    } catch (error) {
        console.error('加载相关视频失败:', error);
        renderNoRelatedVideos();
    }
}

function renderNoRelatedVideos() {
    const relatedSection = document.createElement('div');
    relatedSection.className = 'related-videos-section';
    relatedSection.style.cssText = 'margin-top: 24px; background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%); border-radius: 12px; padding: 20px; border: 1px solid rgba(102, 126, 234, 0.2); text-align: center;';
    
    relatedSection.innerHTML = `
        <h3 style="font-size: 18px; font-weight: 600; color: #fff; margin-bottom: 16px;">相关视频</h3>
        <div style="color: rgba(255, 255, 255, 0.8); font-size: 14px; padding: 20px 0;">
            暂无相关视频
        </div>
    `;
    
    const commentSection = document.querySelector('.comment-section');
    
    if (commentSection) {
        console.log('找到评论区域，插入相关视频提示');
        commentSection.insertAdjacentElement('beforebegin', relatedSection);
    } else {
        console.error('未找到评论区域，无法插入相关视频');
    }
}

function renderRelatedVideos(videos) {
    const relatedSection = document.createElement('div');
    relatedSection.className = 'related-videos-section';
    relatedSection.style.cssText = 'margin-top: 24px;';
    
    const title = document.createElement('h3');
    title.textContent = '相关视频';
    title.style.cssText = 'font-size: 18px; font-weight: 600; color: #fff; margin-bottom: 16px;';
    relatedSection.appendChild(title);
    
    const grid = document.createElement('div');
    grid.className = 'video-grid';
    grid.style.cssText = 'display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 16px;';
    
    videos.forEach(video => {
        let coverUrl = '';
        
        if (video.coverUrl) {
            coverUrl = video.coverUrl;
        } else if (video.cover) {
            coverUrl = video.cover;
        } else if (video.picUrl) {
            coverUrl = video.picUrl;
        } else if (video.coverPic) {
            coverUrl = video.coverPic;
        } else if (video.imgurl) {
            coverUrl = video.imgurl;
        } else if (video.imgurl16v9) {
            coverUrl = video.imgurl16v9;
        } else if (video.data && video.data.coverUrl) {
            coverUrl = video.data.coverUrl;
        } else if (video.data && video.data.cover) {
            coverUrl = video.data.cover;
        } else if (video.data && video.data.picUrl) {
            coverUrl = video.data.picUrl;
        }
        
        if (coverUrl && coverUrl.startsWith('http://')) {
            coverUrl = coverUrl.replace('http://', 'https://');
        }
        
        const playCount = formatPlayCount(video.playTime || video.playCount || 0);
        const creatorName = video.creator && video.creator.nickname ? video.creator.nickname : '未知创作者';
        const videoTitle = video.title || '未知视频';
        const relatedVideoId = video.data ? video.data.vid : (video.vid || video.id);
        
        const card = document.createElement('div');
        card.className = 'video-card';
        card.style.cssText = 'background: white; border-radius: 8px; overflow: hidden; cursor: pointer; transition: all 0.3s ease;';
        card.onclick = () => window.location.href = `video-detail.jsp?id=${relatedVideoId}`;
        
        card.innerHTML = `
            <div style="position: relative; padding-bottom: 56.25%; overflow: hidden; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
                <img src="${coverUrl}" alt="${videoTitle}" style="position: absolute; top: 0; left: 0; width: 100%; height: 100%; object-fit: cover; transition: transform 0.3s ease;" onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=video%20cover%2C%20high%20quality&image_size=landscape_16_9'">
                <div style="position: absolute; top: 8px; right: 8px; background: rgba(0, 0, 0, 0.6); color: white; padding: 4px 8px; border-radius: 4px; font-size: 11px; display: flex; align-items: center; gap: 4px;">
                    <span>▶</span>
                    <span>${playCount}</span>
                </div>
            </div>
            <div style="padding: 12px;">
                <div style="font-size: 14px; font-weight: 600; color: #333; margin-bottom: 4px; line-height: 1.4; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">${videoTitle}</div>
                <div style="font-size: 12px; color: #999; margin-bottom: 8px; display: -webkit-box; -webkit-line-clamp: 1; -webkit-box-orient: vertical; overflow: hidden;">${creatorName}</div>
            </div>
        `;
        
        grid.appendChild(card);
    });
    
    relatedSection.appendChild(grid);
    
    const commentSection = document.querySelector('.comment-section');
    
    if (commentSection) {
        commentSection.insertAdjacentElement('beforebegin', relatedSection);
    } else {
        console.error('未找到评论区域，无法插入相关视频');
    }
}

async function loadComments() {
    const commentList = document.getElementById('comment-list');
    commentList.innerHTML = '<div class="loading">加载中...</div>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/comment/video?id=${videoId}&limit=20&offset=${(currentCommentPage - 1) * 20}`);
        const data = await response.json();
        
        if (data.code === 200) {
            const comments = data.comments || data.hotComments || [];
            const total = data.total || 0;
            
            document.getElementById('comment-count').textContent = `${total} 条评论`;
            renderComments(comments);
        } else {
            commentList.innerHTML = '<div class="no-results">加载评论失败</div>';
        }
    } catch (error) {
        console.error('加载评论失败:', error);
        commentList.innerHTML = '<div class="no-results">网络错误</div>';
    }
}

function renderComments(comments) {
    const commentList = document.getElementById('comment-list');
    
    if (!comments || comments.length === 0) {
        commentList.innerHTML = '<div class="no-results">暂无评论</div>';
        return;
    }
    
    const commentElements = comments.map(comment => {
        const avatarUrl = comment.user && comment.user.avatarUrl ? comment.user.avatarUrl : '';
        const userName = comment.user && comment.user.nickname ? comment.user.nickname : '匿名用户';
        const content = comment.content || '';
        const time = comment.time ? formatCommentTime(comment.time) : '刚刚';
        const likedCount = comment.likedCount || 0;
        const isLiked = comment.liked || false;
        
        return `
            <div class="comment-item">
                <div class="comment-avatar">
                    <img src="${avatarUrl}" alt="${userName}" onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20minimalist&image_size=square'">
                </div>
                <div class="comment-content">
                    <div class="comment-user">
                        <span class="comment-user-name">${userName}</span>
                        <span class="comment-time">${time}</span>
                    </div>
                    <div class="comment-text">${content}</div>
                    <div class="comment-actions">
                        <div class="comment-action ${isLiked ? 'liked' : ''}" onclick="likeComment(${comment.commentId})">
                            <span>👍</span>
                            <span>${likedCount}</span>
                        </div>
                        <div class="comment-action" onclick="replyComment(${comment.commentId})">
                            <span>💬</span>
                            <span>回复</span>
                        </div>
                    </div>
                </div>
            </div>
        `;
    });
    
    commentList.innerHTML = commentElements.join('');
}

async function submitComment() {
    const input = document.getElementById('comment-input');
    const content = input.value.trim();
    
    if (!content) {
        alert('请输入评论内容');
        return;
    }
    
    try {
        const response = await fetch(`${API_BASE_URL}/comment`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                t: 1,
                type: 5,
                id: videoId,
                content: content
            })
        });
        
        const data = await response.json();
        
        if (data.code === 200) {
            input.value = '';
            loadComments();
        } else {
            alert('发表评论失败');
        }
    } catch (error) {
        console.error('发表评论失败:', error);
        alert('网络错误，请稍后重试');
    }
}

async function likeComment(commentId) {
    try {
        const response = await fetch(`${API_BASE_URL}/comment/like`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                id: commentId,
                type: 5,
                t: 1
            })
        });
        
        const data = await response.json();
        
        if (data.code === 200) {
            loadComments();
        }
    } catch (error) {
        console.error('点赞失败:', error);
    }
}

function replyComment(commentId) {
    const input = document.getElementById('comment-input');
    input.focus();
    input.value = `回复 #${commentId}: `;
}

function formatPlayCount(count) {
    if (count >= 100000000) {
        return (count / 100000000).toFixed(1) + '亿';
    } else if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

function formatCount(count) {
    if (count >= 100000000) {
        return (count / 100000000).toFixed(1) + '亿';
    } else if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

function formatDuration(milliseconds) {
    const seconds = Math.floor(milliseconds / 1000);
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = seconds % 60;
    
    if (minutes >= 60) {
        const hours = Math.floor(minutes / 60);
        const remainingMinutes = minutes % 60;
        return `${hours}:${remainingMinutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
    }
    
    return `${minutes}:${remainingSeconds.toString().padStart(2, '0')}`;
}

function formatCommentTime(timestamp) {
    const now = Date.now();
    const diff = now - timestamp;
    
    const minute = 60 * 1000;
    const hour = 60 * minute;
    const day = 24 * hour;
    const month = 30 * day;
    
    if (diff < minute) {
        return '刚刚';
    } else if (diff < hour) {
        return Math.floor(diff / minute) + '分钟前';
    } else if (diff < day) {
        return Math.floor(diff / hour) + '小时前';
    } else if (diff < month) {
        return Math.floor(diff / day) + '天前';
    } else {
        return new Date(timestamp).toLocaleDateString('zh-CN');
    }
}

function showError(message) {
    document.getElementById('video-player').innerHTML = `<div class="no-results">${message}</div>`;
    document.getElementById('video-info').innerHTML = `<div class="no-results">${message}</div>`;
    document.getElementById('creator-info').innerHTML = `<div class="no-results">${message}</div>`;
}
