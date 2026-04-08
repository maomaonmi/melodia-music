package com.vibemusic.service.impl;

import java.util.List;
import java.util.Set;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

import com.vibemusic.model.Music;
import com.vibemusic.service.MusicCleanupService;
import com.vibemusic.service.MusicService;

/**
 * 音乐库动态更新服务
 * 负责定期从外部平台爬取音乐资源并更新本地音乐库
 */
public class MusicLibraryUpdateService {
    
    // 依赖注入
    private final MusicService musicService;
    private final MusicCrawlerService musicCrawlerService;
    private final LocalMusicService localMusicService;
    private final MusicCleanupService musicCleanupService;
    
    // 定时任务执行器
    private final ScheduledExecutorService scheduler;
    
    // 更新间隔（毫秒），默认6小时
    private long updateInterval = 6 * 60 * 60 * 1000;
    
    // 更新任务
    private ScheduledFuture<?> updateTask;
    
    // 最后更新时间
    private long lastUpdateTime = 0;
    
    // 更新状态
    private UpdateStatus updateStatus = UpdateStatus.IDLE;
    
    // 更新状态枚举
    public enum UpdateStatus {
        IDLE,         // 空闲
        UPDATING,     // 更新中
        SUCCESS,      // 更新成功
        FAILED        // 更新失败
    }
    
    /**
     * 构造函数
     * @param musicService 音乐服务
     */
    public MusicLibraryUpdateService(MusicService musicService) {
        this.musicService = musicService;
        this.musicCrawlerService = new MusicCrawlerService();
        this.localMusicService = new LocalMusicService();
        this.musicCleanupService = new MusicCleanupService();
        // 不再需要设置MusicDAO，因为MusicService已经处理了数据存储
        this.scheduler = Executors.newSingleThreadScheduledExecutor();
    }
    
    /**
     * 启动自动更新服务
     */
    public void startAutoUpdate() {
        if (updateTask == null || updateTask.isDone()) {
            // 创建定时任务，延迟0秒开始，每隔指定间隔执行一次
            updateTask = scheduler.scheduleAtFixedRate(
                    this::updateMusicLibrary,
                    0,  // 初始延迟
                    updateInterval,  // 间隔时间
                    TimeUnit.MILLISECONDS  // 时间单位
            );
        }
    }
    
    /**
     * 停止自动更新服务
     */
    public void stopAutoUpdate() {
        if (updateTask != null && !updateTask.isDone()) {
            updateTask.cancel(true);
            updateTask = null;
        }
    }
    
    /**
     * 手动触发音乐库更新
     * @return 更新结果
     */
    public boolean manualUpdate() {
        if (updateStatus == UpdateStatus.UPDATING) {
            return false;  // 正在更新中，不允许重复触发
        }
        
        return updateMusicLibrary();
    }
    
    /**
     * 更新音乐库（包含清理操作）
     * @return 更新结果
     */
    private boolean updateMusicLibrary() {
        updateStatus = UpdateStatus.UPDATING;
        
        try {
            // 执行数据清理
            System.out.println("正在执行音乐数据清理...");
            musicCleanupService.cleanupMusicData();
            
            System.out.println("开始更新音乐库...");
            
            // 1. 获取当前音乐库中的音乐信息
            List<Music> currentMusicList = musicService.getAllMusic();
            Set<String> existingMusicIds = currentMusicList.stream()
                    .map(Music::getId)
                    .collect(Collectors.toSet());
            
            // 创建一个集合来存储已存在的歌曲标识（标题+艺术家），避免添加重复歌曲
            Set<String> existingSongIdentifiers = currentMusicList.stream()
                    .map(music -> music.getTitle() + "_" + music.getArtist())
                    .collect(Collectors.toSet());
            
            // 2. 从外部平台爬取新音乐
            // 只获取网易云热门音乐，取消Jamendo API的歌曲爬取
            String neteaseHotGenre = "netease-hot";
            int musicLimit = 15;
            
            int newMusicCount = 0;
            List<Music> crawledMusicList = musicCrawlerService.crawlMusic(neteaseHotGenre, musicLimit);
            
            // 3. 增量更新：只添加新的音乐
            for (Music music : crawledMusicList) {
                // 生成歌曲标识（标题+艺术家）
                String songIdentifier = music.getTitle() + "_" + music.getArtist();
                
                // 检查歌曲是否已存在（通过ID或标题+艺术家）
                if (!existingMusicIds.contains(music.getId()) && !existingSongIdentifiers.contains(songIdentifier)) {
                    boolean added = musicService.addMusic(music);
                    if (added) {
                        newMusicCount++;
                        existingMusicIds.add(music.getId());
                        existingSongIdentifiers.add(songIdentifier);
                        System.out.println("新增音乐: " + music.getTitle() + " - " + music.getArtist());
                    }
                }
            }
            
            // 4. 扫描本地音乐目录，添加本地音乐到音乐库
            List<Music> localMusicList = localMusicService.scanLocalMusic();
            for (Music localMusic : localMusicList) {
                // 生成歌曲标识（标题+艺术家）
                String songIdentifier = localMusic.getTitle() + "_" + localMusic.getArtist();
                
                // 检查歌曲是否已存在（通过ID或标题+艺术家）
                if (!existingMusicIds.contains(localMusic.getId()) && !existingSongIdentifiers.contains(songIdentifier)) {
                    boolean added = musicService.addMusic(localMusic);
                    if (added) {
                        newMusicCount++;
                        existingMusicIds.add(localMusic.getId());
                        existingSongIdentifiers.add(songIdentifier);
                        System.out.println("添加本地音乐: " + localMusic.getTitle() + " - " + localMusic.getArtist());
                    }
                }
            }
            
            // 5. 更新成功
            lastUpdateTime = System.currentTimeMillis();
            updateStatus = UpdateStatus.SUCCESS;
            System.out.println("音乐库更新完成，新增音乐 " + newMusicCount + " 首");
            
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            updateStatus = UpdateStatus.FAILED;
            System.err.println("音乐库更新失败: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 设置更新间隔
     * @param updateInterval 更新间隔（毫秒）
     */
    public void setUpdateInterval(long updateInterval) {
        this.updateInterval = updateInterval;
        // 如果已经启动了自动更新，重新启动以应用新的间隔
        if (updateTask != null) {
            stopAutoUpdate();
            startAutoUpdate();
        }
    }
    
    /**
     * 获取最后更新时间
     * @return 最后更新时间
     */
    public long getLastUpdateTime() {
        return lastUpdateTime;
    }
    
    /**
     * 获取更新状态
     * @return 更新状态
     */
    public UpdateStatus getUpdateStatus() {
        return updateStatus;
    }
    
    /**
     * 获取更新间隔
     * @return 更新间隔（毫秒）
     */
    public long getUpdateInterval() {
        return updateInterval;
    }
    
    /**
     * 关闭更新服务
     */
    public void shutdown() {
        stopAutoUpdate();
        scheduler.shutdown();
        try {
            if (!scheduler.awaitTermination(1, TimeUnit.SECONDS)) {
                scheduler.shutdownNow();
            }
        } catch (InterruptedException e) {
            scheduler.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }
    
    /**
     * 获取更新统计信息
     * @return 更新统计信息
     */
    public UpdateStats getUpdateStats() {
        UpdateStats stats = new UpdateStats();
        stats.setLastUpdateTime(lastUpdateTime);
        stats.setUpdateStatus(updateStatus);
        stats.setUpdateInterval(updateInterval);
        stats.setTotalMusicCount(musicService.getAllMusic().size());
        return stats;
    }
    
    /**
     * 更新统计信息类
     */
    public static class UpdateStats {
        private long lastUpdateTime;
        private UpdateStatus updateStatus;
        private long updateInterval;
        private int totalMusicCount;
        
        // getter和setter方法
        public long getLastUpdateTime() {
            return lastUpdateTime;
        }
        
        public void setLastUpdateTime(long lastUpdateTime) {
            this.lastUpdateTime = lastUpdateTime;
        }
        
        public UpdateStatus getUpdateStatus() {
            return updateStatus;
        }
        
        public void setUpdateStatus(UpdateStatus updateStatus) {
            this.updateStatus = updateStatus;
        }
        
        public long getUpdateInterval() {
            return updateInterval;
        }
        
        public void setUpdateInterval(long updateInterval) {
            this.updateInterval = updateInterval;
        }
        
        public int getTotalMusicCount() {
            return totalMusicCount;
        }
        
        public void setTotalMusicCount(int totalMusicCount) {
            this.totalMusicCount = totalMusicCount;
        }
        
        @Override
        public String toString() {
            return "UpdateStats{" +
                    "lastUpdateTime=" + lastUpdateTime +
                    ", updateStatus=" + updateStatus +
                    ", updateInterval=" + updateInterval +
                    ", totalMusicCount=" + totalMusicCount +
                    '}';
        }
    }
}