package com.vibemusic.model;

import java.io.Serializable;

/**
 * 音乐元数据实体类
 */
public class Music implements Serializable {
    private static final long serialVersionUID = 1L;

    /**
     * 音乐ID
     */
    private String id;

    /**
     * 音乐标题
     */
    private String title;

    /**
     * 艺术家
     */
    private String artist;

    /**
     * 专辑
     */
    private String album;

    /**
     * 时长（秒）
     */
    private int duration;

    /**
     * 音频URL
     */
    private String audioUrl;

    /**
     * 封面URL
     */
    private String coverUrl;

    /**
     * 音乐类型
     */
    private String genre;

    /**
     * 播放次数
     */
    private int playCount;

    /**
     * 创建时间
     */
    private long createTime;

    /**
     * 更新时间
     */
    private long updateTime;
    
    /**
     * 歌曲来源（netease、jam等）
     */
    private String source;
    
    /**
     * 是否为测试歌曲（0-否，1-是）
     */
    private boolean isTest;
    
    // getter和setter方法
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getArtist() {
        return artist;
    }

    public void setArtist(String artist) {
        this.artist = artist;
    }

    public String getAlbum() {
        return album;
    }

    public void setAlbum(String album) {
        this.album = album;
    }

    public int getDuration() {
        return duration;
    }

    public void setDuration(int duration) {
        this.duration = duration;
    }

    public String getAudioUrl() {
        return audioUrl;
    }

    public void setAudioUrl(String audioUrl) {
        this.audioUrl = audioUrl;
    }

    public String getCoverUrl() {
        return coverUrl;
    }

    public void setCoverUrl(String coverUrl) {
        this.coverUrl = coverUrl;
    }

    public String getGenre() {
        return genre;
    }

    public void setGenre(String genre) {
        this.genre = genre;
    }

    public int getPlayCount() {
        return playCount;
    }

    public void setPlayCount(int playCount) {
        this.playCount = playCount;
    }

    public long getCreateTime() {
        return createTime;
    }

    public void setCreateTime(long createTime) {
        this.createTime = createTime;
    }

    public long getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(long updateTime) {
        this.updateTime = updateTime;
    }
    
    public String getSource() {
        return source;
    }
    
    public void setSource(String source) {
        this.source = source;
    }
    
    public boolean isTest() {
        return isTest;
    }
    
    public void setTest(boolean test) {
        isTest = test;
    }
    
    @Override
    public String toString() {
        return "Music{" +
                "id='" + id + '\'' +
                ", title='" + title + '\'' +
                ", artist='" + artist + '\'' +
                ", album='" + album + '\'' +
                ", duration=" + duration +
                ", audioUrl='" + audioUrl + '\'' +
                ", coverUrl='" + coverUrl + '\'' +
                ", genre='" + genre + '\'' +
                ", playCount=" + playCount +
                ", createTime=" + createTime +
                ", updateTime=" + updateTime +
                ", source='" + source + '\'' +
                ", isTest=" + isTest +
                '}';
    }
}