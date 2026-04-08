package com.vibemusic.model;

import java.io.Serializable;
import java.util.List;

/**
 * 播放状态实体类
 */
public class PlayState implements Serializable {
    private static final long serialVersionUID = 1L;

    /**
     * 播放状态：播放
     */
    public static final int STATE_PLAYING = 1;

    /**
     * 播放状态：暂停
     */
    public static final int STATE_PAUSED = 2;

    /**
     * 播放状态：停止
     */
    public static final int STATE_STOPPED = 3;

    /**
     * 循环模式：列表循环
     */
    public static final int LOOP_MODE_LIST = 1;

    /**
     * 循环模式：单曲循环
     */
    public static final int LOOP_MODE_SINGLE = 2;

    /**
     * 循环模式：随机播放
     */
    public static final int LOOP_MODE_RANDOM = 3;

    /**
     * 当前播放的音乐ID
     */
    private String currentMusicId;

    /**
     * 播放状态
     */
    private int state;

    /**
     * 播放进度（秒）
     */
    private int progress;

    /**
     * 音量（0-100）
     */
    private int volume;

    /**
     * 循环模式
     */
    private int loopMode;

    /**
     * 播放队列
     */
    private List<String> playQueue;

    /**
     * 当前队列索引
     */
    private int currentQueueIndex;

    /**
     * 更新时间
     */
    private long updateTime;

    // getter和setter方法
    public String getCurrentMusicId() {
        return currentMusicId;
    }

    public void setCurrentMusicId(String currentMusicId) {
        this.currentMusicId = currentMusicId;
    }

    public int getState() {
        return state;
    }

    public void setState(int state) {
        this.state = state;
    }

    public int getProgress() {
        return progress;
    }

    public void setProgress(int progress) {
        this.progress = progress;
    }

    public int getVolume() {
        return volume;
    }

    public void setVolume(int volume) {
        this.volume = volume;
    }

    public int getLoopMode() {
        return loopMode;
    }

    public void setLoopMode(int loopMode) {
        this.loopMode = loopMode;
    }

    public List<String> getPlayQueue() {
        return playQueue;
    }

    public void setPlayQueue(List<String> playQueue) {
        this.playQueue = playQueue;
    }

    public int getCurrentQueueIndex() {
        return currentQueueIndex;
    }

    public void setCurrentQueueIndex(int currentQueueIndex) {
        this.currentQueueIndex = currentQueueIndex;
    }

    public long getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(long updateTime) {
        this.updateTime = updateTime;
    }

    @Override
    public String toString() {
        return "PlayState{" +
                "currentMusicId='" + currentMusicId + '\'' +
                ", state=" + state +
                ", progress=" + progress +
                ", volume=" + volume +
                ", loopMode=" + loopMode +
                ", playQueue=" + playQueue +
                ", currentQueueIndex=" + currentQueueIndex +
                ", updateTime=" + updateTime +
                '}';
    }
}