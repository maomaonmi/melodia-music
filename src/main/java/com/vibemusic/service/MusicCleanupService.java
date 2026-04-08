package com.vibemusic.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.vibemusic.model.Music;

/**
 * 音乐数据清理服务
 * 负责清理音乐数据存储中的无效数据
 */
@Service
public class MusicCleanupService {
    
    @Autowired
    private MusicService musicService;
    
    public MusicCleanupService() {
        // 使用自动注入的MusicService
    }
    
    /**
     * 执行数据清理流程
     * @return 清理统计信息
     */
    public CleanupResult cleanupMusicData() {
        System.out.println("========== 开始音乐数据清理 ==========");
        
        CleanupResult result = new CleanupResult();
        
        // 步骤1：获取所有音乐数据
        System.out.println("步骤1：获取音乐数据...");
        List<Music> allMusic = musicService.getAllMusic();
        
        // 步骤2：统计清理前的数据
        int originalCount = allMusic.size();
        result.setRemainingCount(originalCount);
        
        System.out.println("当前音乐库中有 " + originalCount + " 首歌曲");
        
        // 步骤3：简单的数据验证（在新的架构中，数据存储是临时的，不需要复杂清理）
        System.out.println("步骤2：数据验证...");
        
        // 检查是否有空数据
        long invalidCount = allMusic.stream()
                .filter(music -> music == null || music.getId() == null || music.getTitle() == null)
                .count();
        
        if (invalidCount > 0) {
            System.out.println("发现 " + invalidCount + " 条无效数据");
        } else {
            System.out.println("数据验证通过，没有发现无效数据");
        }
        
        // 步骤4：清理完成
        System.out.println("========== 音乐数据清理完成 ==========");
        System.out.println("清理结果：");
        System.out.println("  - 歌曲总数: " + originalCount);
        System.out.println("  - 无效数据: " + invalidCount);
        
        return result;
    }
    
    /**
     * 清理统计结果
     */
    public static class CleanupResult {
        private boolean backupSuccess;
        private int testMusicDeleted;
        private int duplicateRemoved;
        private int jamMusicDeleted;
        private int remainingCount;
        private int testMusicRemaining;
        private int jamMusicRemaining;
        
        public boolean isBackupSuccess() {
            return backupSuccess;
        }
        
        public void setBackupSuccess(boolean backupSuccess) {
            this.backupSuccess = backupSuccess;
        }
        
        public int getTestMusicDeleted() {
            return testMusicDeleted;
        }
        
        public void setTestMusicDeleted(int testMusicDeleted) {
            this.testMusicDeleted = testMusicDeleted;
        }
        
        public int getDuplicateRemoved() {
            return duplicateRemoved;
        }
        
        public void setDuplicateRemoved(int duplicateRemoved) {
            this.duplicateRemoved = duplicateRemoved;
        }
        
        public int getJamMusicDeleted() {
            return jamMusicDeleted;
        }
        
        public void setJamMusicDeleted(int jamMusicDeleted) {
            this.jamMusicDeleted = jamMusicDeleted;
        }
        
        public int getRemainingCount() {
            return remainingCount;
        }
        
        public void setRemainingCount(int remainingCount) {
            this.remainingCount = remainingCount;
        }
        
        public int getTestMusicRemaining() {
            return testMusicRemaining;
        }
        
        public void setTestMusicRemaining(int testMusicRemaining) {
            this.testMusicRemaining = testMusicRemaining;
        }
        
        public int getJamMusicRemaining() {
            return jamMusicRemaining;
        }
        
        public void setJamMusicRemaining(int jamMusicRemaining) {
            this.jamMusicRemaining = jamMusicRemaining;
        }
        
        @Override
        public String toString() {
            return "CleanupResult{" +
                    "backupSuccess=" + backupSuccess +
                    ", testMusicDeleted=" + testMusicDeleted +
                    ", duplicateRemoved=" + duplicateRemoved +
                    ", jamMusicDeleted=" + jamMusicDeleted +
                    ", remainingCount=" + remainingCount +
                    ", testMusicRemaining=" + testMusicRemaining +
                    ", jamMusicRemaining=" + jamMusicRemaining +
                    '}';
        }
    }
}