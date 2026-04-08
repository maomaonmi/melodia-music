// MV页面JavaScript逻辑

let currentTab = 'all';
let currentPage = 1;
let currentArea = '全部';
let currentType = '全部';
let currentOrder = '上升最快';
let currentLimit = 30;
let totalMvs = 0;
let currentRankArea = '';

const API_BASE_URL = 'http://localhost:3000';

document.addEventListener('DOMContentLoaded', function() {
    initTabs();
    initRankTabs();
    initFilters();
    loadMVs();
    loadRankMVs();
});

function initTabs() {
    const tabs = document.querySelectorAll('.mv-tab');
    tabs.forEach(tab => {
        tab.addEventListener('click', function() {
            tabs.forEach(t => t.classList.remove('active'));
            this.classList.add('active');
            currentTab = this.dataset.tab;
            currentPage = 1;
            
            updateFilterVisibility();
            loadMVs();
        });
    });
}

function updateFilterVisibility() {
    const typeGroup = document.getElementById('type-group');
    const orderGroup = document.getElementById('order-group');
    
    if (currentTab === 'all') {
        typeGroup.style.display = 'flex';
        orderGroup.style.display = 'flex';
    } else {
        typeGroup.style.display = 'none';
        orderGroup.style.display = 'none';
    }
}

function initFilters() {
    document.getElementById('area-select').addEventListener('change', function() {
        currentArea = this.value;
        currentPage = 1;
        loadMVs();
    });
    
    document.getElementById('type-select').addEventListener('change', function() {
        currentType = this.value;
        currentPage = 1;
        loadMVs();
    });
    
    document.getElementById('order-select').addEventListener('change', function() {
        currentOrder = this.value;
        currentPage = 1;
        loadMVs();
    });
    
    document.getElementById('limit-select').addEventListener('change', function() {
        currentLimit = parseInt(this.value);
        currentPage = 1;
        loadMVs();
    });
}

async function loadMVs() {
    const mvGrid = document.getElementById('mv-grid');
    mvGrid.innerHTML = '<div class="loading">加载中...</div>';
    
    try {
        let url = '';
        let params = {};
        
        switch (currentTab) {
            case 'all':
                url = `${API_BASE_URL}/mv/all`;
                params = {
                    area: currentArea === '全部' ? '' : currentArea,
                    type: currentType === '全部' ? '' : currentType,
                    order: currentOrder === '上升最快' ? '' : currentOrder,
                    limit: currentLimit,
                    offset: (currentPage - 1) * currentLimit
                };
                break;
            case 'first':
                url = `${API_BASE_URL}/mv/first`;
                params = {
                    area: currentArea === '全部' ? '' : currentArea,
                    limit: currentLimit
                };
                break;
            case 'exclusive':
                url = `${API_BASE_URL}/mv/exclusive/rcmd`;
                params = {
                    limit: currentLimit,
                    offset: (currentPage - 1) * currentLimit
                };
                break;
            case 'personalized':
                url = `${API_BASE_URL}/personalized/mv`;
                break;
        }
        
        const queryString = Object.entries(params)
            .filter(([_, value]) => value !== '' && value !== undefined)
            .map(([key, value]) => `${key}=${encodeURIComponent(value)}`)
            .join('&');
        
        const fullUrl = queryString ? `${url}?${queryString}` : url;
        
        const response = await fetch(fullUrl);
        const data = await response.json();
        
        if (data.code === 200) {
            let mvs = [];
            if (currentTab === 'all') {
                mvs = data.data || [];
                totalMvs = data.count || mvs.length;
            } else if (currentTab === 'first') {
                mvs = data.data || [];
            } else if (currentTab === 'exclusive') {
                mvs = data.data || [];
            } else if (currentTab === 'personalized') {
                mvs = data.result || [];
            }
            
            renderMVs(mvs);
            renderPagination();
        } else {
            mvGrid.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
        }
    } catch (error) {
        console.error('加载MV失败:', error);
        mvGrid.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
    }
}

function renderMVs(mvs) {
    const mvGrid = document.getElementById('mv-grid');
    
    if (!mvs || mvs.length === 0) {
        mvGrid.innerHTML = '<div class="no-results"><h3>暂无MV</h3><p>换个筛选条件试试</p></div>';
        return;
    }
    
    const mvElements = mvs.map(mv => {
        const coverUrl = mv.cover || mv.picUrl || '';
        const playCount = formatPlayCount(mv.playCount || mv.playcount || 0);
        const artistName = mv.artistName || (mv.artists && mv.artists[0] ? mv.artists[0].name : '未知歌手');
        const artistId = mv.artistId || (mv.artists && mv.artists[0] ? mv.artists[0].id : '');
        const mvId = mv.id || mv.mvid;
        
        return `
            <div class="mv-card" onclick="goToMvDetail(${mvId})">
                <div class="mv-cover">
                    <img src="${coverUrl}" alt="${mv.name}" onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=landscape_16_9'">
                    <div class="mv-play-overlay">
                        <button class="mv-play-btn">▶</button>
                    </div>
                    <div class="mv-play-count">
                        <span>▶</span>
                        <span>${playCount}</span>
                    </div>
                </div>
                <div class="mv-info">
                    <div class="mv-title">${mv.name}</div>
                    <div class="mv-artist">${artistName}</div>
                    <div class="mv-meta">
                        <div class="mv-tags">
                            ${mv.copywriter ? `<span class="mv-tag">${mv.copywriter}</span>` : ''}
                        </div>
                    </div>
                </div>
            </div>
        `;
    });
    
    mvGrid.innerHTML = mvElements.join('');
}

function formatPlayCount(count) {
    if (count >= 100000000) {
        return (count / 100000000).toFixed(1) + '亿';
    } else if (count >= 10000) {
        return (count / 10000).toFixed(1) + '万';
    }
    return count.toString();
}

function renderPagination() {
    const pagination = document.getElementById('pagination');
    const totalPages = Math.ceil(totalMvs / currentLimit);
    
    if (totalPages <= 1) {
        pagination.innerHTML = '';
        return;
    }
    
    let html = `
        <button class="pagination-btn" ${currentPage === 1 ? 'disabled' : ''} onclick="changePage(${currentPage - 1})">
            上一页
        </button>
    `;
    
    const maxVisiblePages = 5;
    let startPage = Math.max(1, currentPage - Math.floor(maxVisiblePages / 2));
    let endPage = Math.min(totalPages, startPage + maxVisiblePages - 1);
    
    if (endPage - startPage + 1 < maxVisiblePages) {
        startPage = Math.max(1, endPage - maxVisiblePages + 1);
    }
    
    if (startPage > 1) {
        html += `<button class="pagination-btn" onclick="changePage(1)">1</button>`;
        if (startPage > 2) {
            html += `<span class="pagination-info">...</span>`;
        }
    }
    
    for (let i = startPage; i <= endPage; i++) {
        html += `
            <button class="pagination-btn ${i === currentPage ? 'active' : ''}" onclick="changePage(${i})">
                ${i}
            </button>
        `;
    }
    
    if (endPage < totalPages) {
        if (endPage < totalPages - 1) {
            html += `<span class="pagination-info">...</span>`;
        }
        html += `<button class="pagination-btn" onclick="changePage(${totalPages})">${totalPages}</button>`;
    }
    
    html += `
        <button class="pagination-btn" ${currentPage === totalPages ? 'disabled' : ''} onclick="changePage(${currentPage + 1})">
            下一页
        </button>
    `;
    
    html += `<span class="pagination-info">共 ${totalPages} 页</span>`;
    
    pagination.innerHTML = html;
}

function changePage(page) {
    currentPage = page;
    loadMVs();
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function goToMvDetail(mvId) {
    window.location.href = `mv-detail.jsp?id=${mvId}`;
}

function initRankTabs() {
    const rankTabs = document.querySelectorAll('.mv-rank-tab');
    rankTabs.forEach(tab => {
        tab.addEventListener('click', function() {
            rankTabs.forEach(t => t.classList.remove('active'));
            this.classList.add('active');
            currentRankArea = this.dataset.area;
            loadRankMVs();
        });
    });
}

async function loadRankMVs() {
    const rankGrid = document.getElementById('mv-rank-grid');
    rankGrid.innerHTML = '<div class="loading">加载中...</div>';
    
    try {
        const params = {
            limit: 10
        };
        
        if (currentRankArea && currentRankArea !== '') {
            params.area = currentRankArea;
        }
        
        const queryString = Object.entries(params)
            .filter(([_, value]) => value !== '' && value !== undefined)
            .map(([key, value]) => `${key}=${encodeURIComponent(value)}`)
            .join('&');
        
        const url = `${API_BASE_URL}/top/mv${queryString ? '?' + queryString : ''}`;
        
        const response = await fetch(url);
        const data = await response.json();
        
        if (data.code === 200) {
            const mvs = data.data || [];
            renderRankMVs(mvs);
        } else {
            rankGrid.innerHTML = '<div class="no-results"><h3>加载失败</h3><p>请稍后重试</p></div>';
        }
    } catch (error) {
        console.error('加载MV排行榜失败:', error);
        rankGrid.innerHTML = '<div class="no-results"><h3>网络错误</h3><p>请检查网络连接</p></div>';
    }
}

function renderRankMVs(mvs) {
    const rankGrid = document.getElementById('mv-rank-grid');
    
    if (!mvs || mvs.length === 0) {
        rankGrid.innerHTML = '<div class="no-results"><h3>暂无MV</h3></div>';
        return;
    }
    
    const mvElements = mvs.map((mv, index) => {
        const coverUrl = mv.cover || mv.picUrl || '';
        const playCount = formatPlayCount(mv.playCount || mv.playcount || 0);
        const artistName = mv.artistName || (mv.artists && mv.artists[0] ? mv.artists[0].name : '未知歌手');
        const mvId = mv.id || mv.mvid;
        
        return `
            <div class="mv-rank-item" onclick="goToMvDetail(${mvId})">
                <div class="mv-rank-number">${index + 1}</div>
                <div class="mv-rank-cover">
                    <img src="${coverUrl}" alt="${mv.name}" onerror="this.src='https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20video%20cover%2C%20high%20quality&image_size=landscape_16_9'">
                </div>
                <div class="mv-rank-info">
                    <div class="mv-rank-title">${mv.name}</div>
                    <div class="mv-rank-artist">${artistName}</div>
                    <div class="mv-rank-play-count">
                        <span>▶</span>
                        <span>${playCount}</span>
                    </div>
                </div>
            </div>
        `;
    });
    
    rankGrid.innerHTML = mvElements.join('');
}
