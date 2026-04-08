package com.vibemusic.model;

import java.io.Serializable;

/**
 * 播放历史记录实体类
 */
public class PlayHistory implements Serializable {
    private static final long serialVersionUID = 1L;

    /**
     * 历史记录ID
     */
    private String id;

    /**
     * 音乐ID
     */
    private String musicId;

    /**
     * 播放时间
     */
    private long playTime;

    /**
     * 播放进度（秒）
     */
    private int progress;

    /**
     * 用户ID
     */
    private String userId;

    /**
     * IP地址
     */
    private String ipAddress;

    /**
     * 设备信息
     */
    private String deviceInfo;

    // getter和setter方法
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getMusicId() {
        return musicId;
    }

    public void setMusicId(String musicId) {
        this.musicId = musicId;
    }

    public long getPlayTime() {
        return playTime;
    }

    public void setPlayTime(long playTime) {
        this.playTime = playTime;
    }

    public int getProgress() {
        return progress;
    }

    public void setProgress(int progress) {
        this.progress = progress;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public String getDeviceInfo() {
        return deviceInfo;
    }

    public void setDeviceInfo(String deviceInfo) {
        this.deviceInfo = deviceInfo;
    }

    @Override
    public String toString() {
        return "PlayHistory{" +
                "id='" + id + '\'' +
                ", musicId='" + musicId + '\'' +
                ", playTime=" + playTime +
                ", progress=" + progress +
                ", userId='" + userId + '\'' +
                ", ipAddress='" + ipAddress + '\'' +
                ", deviceInfo='" + deviceInfo + '\'' +
                '}';
    }
}