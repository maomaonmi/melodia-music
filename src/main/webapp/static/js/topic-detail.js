// 话题详情页逻辑

const topicDetailState = {
    actId: null,
    topicDetail: null,
    hotEvents: []
};

// 获取URL参数
function getUrlParam(param) {
    const urlParams = new URLSearchParams(window.location.search);
    return urlParams.get(param);
}

// 获取话题详情
async function getTopicDetail(actId) {
    try {
        const response = await fetch('http://localhost:3000/topic/detail?actid=' + actId);
        const data = await response.json();
        
        console.log('话题详情API返回数据:', data);
        console.log('话题详情数据字段:', Object.keys(data));
        
        if (data.code === 200) {
            // 尝试多种可能的数据结构
            let topic = null;
            if (data.topics && data.topics.length > 0) {
                topic = data.topics[0];
            } else if (data.topic) {
                topic = data.topic;
            } else if (data.data) {
                topic = data.data;
            } else if (data.act) {
                topic = data.act;
            }
            
            // 如果都没有，从热门动态中提取话题信息
            if (!topic && data.events && data.events.length > 0) {
                const firstEvent = data.events[0];
                topic = {
                    name: firstEvent.actName || '话题详情',
                    actId: firstEvent.actId || actId,
                    participateCount: 0,
                    viewCount: 0
                };
            }
            
            if (topic) {
                console.log('话题详情结构:', topic);
                console.log('话题详情字段:', Object.keys(topic));
            }
            
            return topic;
        } else {
            console.error('获取话题详情失败:', data);
            return null;
        }
    } catch (error) {
        console.error('网络错误:', error);
        return null;
    }
}

// 获取话题热门动态
async function getTopicHotEvents(actId) {
    try {
        // 增加 limit 参数获取更多动态
        const response = await fetch('http://localhost:3000/topic/detail/event/hot?actid=' + actId + '&limit=50');
        const data = await response.json();
        
        console.log('话题热门动态API返回数据:', data);
        console.log('话题热门动态数据字段:', Object.keys(data));
        
        if (data.code === 200) {
            // 尝试多种可能的数据结构 - events 而不是 hotEvents
            let events = data.events || data.hotEvents || data.data || [];
            
            if (events.length > 0) {
                console.log('第一个动态结构:', events[0]);
                console.log('动态字段:', Object.keys(events[0]));
                console.log('获取到动态数量:', events.length);
            }
            
            return events;
        } else {
            console.error('获取话题热门动态失败:', data);
            return [];
        }
    } catch (error) {
        console.error('网络错误:', error);
        return [];
    }
}

// 渲染话题详情头部
function renderTopicHeader(topic) {
    if (!topic) {
        document.getElementById('topicTitle').textContent = '话题不存在';
        return;
    }
    
    console.log('渲染话题头部，话题数据:', topic);
    
    // 尝试多种可能的字段名
    const topicName = topic.name || topic.title || topic.topicName || '未知话题';
    const participateCount = topic.participateCount || topic.participate_count || topic.memberCount || topic.count || 0;
    const viewCount = topic.viewCount || topic.view_count || topic.readCount || 0;
    const description = topic.text || topic.description || topic.intro || '暂无描述';
    const coverImgUrl = topic.coverImgUrl || topic.cover || topic.picUrl || topic.pic || '';
    
    document.getElementById('topicTitle').textContent = '#' + topicName;
    document.getElementById('topicParticipateCount').textContent = formatCount(participateCount);
    document.getElementById('topicViewCount').textContent = formatCount(viewCount);
    document.getElementById('topicDescription').textContent = description;
    
    const coverImg = document.getElementById('topicCoverImg');
    if (coverImgUrl) {
        coverImg.src = coverImgUrl;
        coverImg.onerror = function() {
            document.getElementById('topicCover').style.display = 'none';
        };
    } else {
        document.getElementById('topicCover').style.display = 'none';
    }
}

// 渲染热门动态
function renderHotEvents(events) {
    const container = document.getElementById('eventList');
    
    if (!events || events.length === 0) {
        container.innerHTML = '<div class="empty-state"><div class="empty-state-icon">📭</div><p>暂无热门动态</p></div>';
        return;
    }
    
    const eventElements = events.map(function(event) {
        return renderEventCard(event);
    });
    
    container.innerHTML = eventElements.join('');
}

// 渲染单个动态卡片
function renderEventCard(event) {
    console.log('渲染动态卡片:', event);
    
    // 用户信息 - 可能在 user 字段或直接在 event 中
    const user = event.user || {};
    
    // 尝试解析 json 字段，可能是字符串或对象
    let json = event.json || {};
    if (typeof json === 'string') {
        try {
            json = JSON.parse(json);
        } catch (e) {
            json = {};
        }
    }
    
    console.log('解析后的JSON:', json);
    
    // 内容 - 可能在 json.msg 或直接在 event 中
    const content = json.msg || json.content || event.content || '';
    
    // 图片 - 可能在 json.pics 或 event.pics
    const images = json.pics || json.images || event.pics || [];
    
    // 音乐 - 可能在 json.song 或 json.mv.song
    let song = json.song || event.song || null;
    const mv = json.mv || event.mv || null;
    
    // 如果有 MV 信息，提取歌曲信息
    if (mv && mv.song) {
        song = mv.song;
    }
    
    // 视频
    const video = json.video || event.video || mv || null;
    
    // 格式化时间
    const eventTime = formatEventTime(event.eventTime || event.time || event.createTime || event.showTime);
    
    // 图片网格类名
    let imageGridClass = 'event-images';
    if (images.length === 1) {
        imageGridClass += ' single';
    } else if (images.length === 2) {
        imageGridClass += ' double';
    }
    
    // 图片HTML
    let imagesHtml = '';
    if (images.length > 0) {
        const imageItems = images.map(function(img) {
            // 尝试多种可能的图片URL字段
            const imgUrl = img.pcSquareUrl || img.squareUrl || img.originUrl || img.url || img.picUrl || img;
            if (typeof imgUrl === 'object') {
                return '';
            }
            return '<div class="event-image"><img src="' + imgUrl + '" alt="动态图片" onerror="this.parentElement.style.display=\'none\'"></div>';
        }).filter(function(item) { return item; });
        if (imageItems.length > 0) {
            imagesHtml = '<div class="' + imageGridClass + '">' + imageItems.join('') + '</div>';
        }
    }
    
    // MV/视频 HTML
    let videoHtml = '';
    if (mv && mv.urlInfo && mv.urlInfo.url) {
        const mvCover = mv.imgurl || mv.cover || '';
        const mvName = mv.name || mv.songName || 'MV';
        const mvArtist = mv.artistName || (mv.song && mv.song.artists ? mv.song.artists.map(function(a) { return a.name; }).join('/') : '');
        const mvUrl = mv.urlInfo.url;
        
        videoHtml = '<div class="event-mv" onclick="playMv(\'' + mvUrl + '\')">' +
                    '<div class="event-mv-cover">' +
                    '<img src="' + mvCover + '" alt="MV封面" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover&image_size=square\'">' +
                    '<div class="mv-play-icon">▶</div>' +
                    '</div>' +
                    '<div class="event-mv-info">' +
                    '<div class="event-mv-name">' + mvName + '</div>' +
                    '<div class="event-mv-artist">' + mvArtist + '</div>' +
                    '</div>' +
                    '</div>';
    }
    
    // 音乐HTML
    let musicHtml = '';
    if (song && !mv) {
        const songCover = (song.album && song.album.picUrl) || song.picUrl || song.cover || '';
        const songName = song.name || song.title || '未知歌曲';
        const songArtist = song.artists ? song.artists.map(function(a) { return a.name || a; }).join('/') : (song.artistName || '-');
        
        musicHtml = '<div class="event-music">' +
                    '<div class="event-music-cover">' +
                    '<img src="' + songCover + '" alt="歌曲封面" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square\'">' +
                    '</div>' +
                    '<div class="event-music-info">' +
                    '<div class="event-music-name">' + songName + '</div>' +
                    '<div class="event-music-artist">' + songArtist + '</div>' +
                    '</div>' +
                    '<button class="event-music-play" onclick="playEventSong(' + (song.id || 0) + ', \'' + songName.replace(/'/g, "\\'") + '\', \'' + songArtist.replace(/'/g, "\\'") + '\', \'' + songCover + '\')">▶</button>' +
                    '</div>';
    }
    
    // 点赞、转发、评论数
    const info = event.info || event.insiteColumn || {};
    const likes = info.likedCount || info.likeCount || event.likedCount || 0;
    const shares = info.shareCount || event.shareCount || event.forwardCount || 0;
    const comments = info.commentCount || event.commentCount || 0;
    
    // 用户信息 - 可能在不同位置
    const userAvatar = user.avatarUrl || user.avatar || user.picUrl || event.avatarUrl || 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20simple&image_size=square';
    const userName = user.nickname || user.name || user.userName || event.nickname || event.userName || '音乐人';
    
    return '<div class="event-card">' +
           '<div class="event-header">' +
           '<div class="event-avatar">' +
           '<img src="' + userAvatar + '" alt="用户头像" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=user%20avatar%2C%20simple&image_size=square\'">' +
           '</div>' +
           '<div class="event-user-info">' +
           '<div class="event-username">' + userName + '</div>' +
           '<div class="event-time">' + eventTime + '</div>' +
           '</div>' +
           '</div>' +
           '<div class="event-content">' + content + '</div>' +
           imagesHtml +
           videoHtml +
           musicHtml +
           '<div class="event-actions">' +
           '<div class="event-action"><span class="event-action-icon">❤️</span><span>' + formatCount(likes) + '</span></div>' +
           '<div class="event-action"><span class="event-action-icon">💬</span><span>' + formatCount(comments) + '</span></div>' +
           '<div class="event-action"><span class="event-action-icon">🔄</span><span>' + formatCount(shares) + '</span></div>' +
           '</div>' +
           '</div>';
}

// 格式化数量
function formatCount(count) {
    if (count >= 100000000) {
        return (count / 100000000).toFixed(1) + '亿';
    } else if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

// 格式化动态时间
function formatEventTime(timestamp) {
    if (!timestamp) return '-';
    
    const date = new Date(timestamp);
    const now = new Date();
    const diff = now - date;
    
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);
    
    if (minutes < 1) return '刚刚';
    if (minutes < 60) return minutes + '分钟前';
    if (hours < 24) return hours + '小时前';
    if (days < 30) return days + '天前';
    
    return date.toLocaleDateString('zh-CN');
}

// 播放动态中的歌曲
function playEventSong(songId, songName, artistName, coverUrl) {
    if (typeof playSongInPlayer === 'function') {
        playSongInPlayer({
            id: songId,
            name: songName,
            artist: artistName,
            cover: coverUrl
        });
    }
}

// 播放 MV
function playMv(mvUrl) {
    // 创建模态框播放 MV
    let modal = document.getElementById('mvModal');
    if (!modal) {
        modal = document.createElement('div');
        modal.id = 'mvModal';
        modal.style.cssText = 'position:fixed;top:0;left:0;width:100%;height:100%;background:rgba(0,0,0,0.9);z-index:10000;display:flex;align-items:center;justify-content:center;';
        modal.innerHTML = '<video id="mvVideo" controls style="max-width:90%;max-height:90%;"></video><button onclick="closeMvModal()" style="position:absolute;top:20px;right:20px;background:none;border:none;color:white;font-size:30px;cursor:pointer;">✕</button>';
        document.body.appendChild(modal);
    }
    
    const video = document.getElementById('mvVideo');
    video.src = mvUrl;
    video.play();
    modal.style.display = 'flex';
}

// 关闭 MV 模态框
function closeMvModal() {
    const modal = document.getElementById('mvModal');
    const video = document.getElementById('mvVideo');
    if (video) {
        video.pause();
        video.src = '';
    }
    if (modal) {
        modal.style.display = 'none';
    }
}

// 初始化页面
async function initTopicDetail() {
    topicDetailState.actId = getUrlParam('actid');
    
    if (!topicDetailState.actId) {
        document.getElementById('topicTitle').textContent = '话题ID不存在';
        document.getElementById('eventList').innerHTML = '<div class="empty-state"><div class="empty-state-icon">❓</div><p>请提供话题ID</p></div>';
        return;
    }
    
    // 先获取热门动态（因为话题详情 API 可能没有返回话题信息）
    topicDetailState.hotEvents = await getTopicHotEvents(topicDetailState.actId);
    
    // 获取话题详情
    topicDetailState.topicDetail = await getTopicDetail(topicDetailState.actId);
    
    // 如果话题详情为空，从热门动态中提取话题信息
    if (!topicDetailState.topicDetail && topicDetailState.hotEvents.length > 0) {
        const firstEvent = topicDetailState.hotEvents[0];
        topicDetailState.topicDetail = {
            name: firstEvent.actName || '话题详情',
            actId: firstEvent.actId || topicDetailState.actId,
            participateCount: topicDetailState.hotEvents.length,
            viewCount: 0,
            text: '热门话题动态'
        };
    }
    
    renderTopicHeader(topicDetailState.topicDetail);
    renderHotEvents(topicDetailState.hotEvents);
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', initTopicDetail);
