package com.vibemusic.entity;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.PrePersist;
import javax.persistence.PreUpdate;
import javax.persistence.Table;

@Entity
@Table(name = "playlists")
public class Playlist {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "playlist_id", unique = true, nullable = false)
    private Long playlistId;
    
    @Column(name = "name", nullable = false)
    private String name;
    
    @Column(name = "cover_url")
    private String coverUrl;
    
    @Column(name = "creator_id", nullable = false)
    private Long creatorId;
    
    @Column(name = "creator_name")
    private String creatorName;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @Column(name = "tags")
    private String tags;
    
    @Column(name = "play_count")
    private Long playCount = 0L;
    
    @Column(name = "track_count")
    private Integer trackCount = 0;
    
    @Column(name = "subscribed_count")
    private Long subscribedCount = 0L;
    
    @Column(name = "comment_count")
    private Long commentCount = 0L;
    
    @Column(name = "share_count")
    private Long shareCount = 0L;
    
    @Column(name = "subscribed")
    private Boolean subscribed = false;
    
    @Column(name = "privacy")
    private Integer privacy = 0;
    
    @Column(name = "create_time", nullable = false)
    private Long createTime;
    
    @Column(name = "update_time", nullable = false)
    private Long updateTime;
    
    @Column(name = "status")
    private Integer status = 1;
    
    @Column(name = "source")
    private String source = "local";
    
    public Playlist() {
    }
    
    public Playlist(Long playlistId, String name, String coverUrl, Long creatorId, String creatorName) {
        this.playlistId = playlistId;
        this.name = name;
        this.coverUrl = coverUrl;
        this.creatorId = creatorId;
        this.creatorName = creatorName;
        this.createTime = System.currentTimeMillis();
        this.updateTime = System.currentTimeMillis();
    }
    
    @PrePersist
    protected void onCreate() {
        createTime = System.currentTimeMillis();
        updateTime = System.currentTimeMillis();
    }
    
    @PreUpdate
    protected void onUpdate() {
        updateTime = System.currentTimeMillis();
    }
    
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public Long getPlaylistId() {
        return playlistId;
    }
    
    public void setPlaylistId(Long playlistId) {
        this.playlistId = playlistId;
    }
    
    public String getName() {
        return name;
    }
    
    public void setName(String name) {
        this.name = name;
    }
    
    public String getCoverUrl() {
        return coverUrl;
    }
    
    public void setCoverUrl(String coverUrl) {
        this.coverUrl = coverUrl;
    }
    
    public Long getCreatorId() {
        return creatorId;
    }
    
    public void setCreatorId(Long creatorId) {
        this.creatorId = creatorId;
    }
    
    public String getCreatorName() {
        return creatorName;
    }
    
    public void setCreatorName(String creatorName) {
        this.creatorName = creatorName;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getTags() {
        return tags;
    }
    
    public void setTags(String tags) {
        this.tags = tags;
    }
    
    public Long getPlayCount() {
        return playCount;
    }
    
    public void setPlayCount(Long playCount) {
        this.playCount = playCount;
    }
    
    public Integer getTrackCount() {
        return trackCount;
    }
    
    public void setTrackCount(Integer trackCount) {
        this.trackCount = trackCount;
    }
    
    public Long getSubscribedCount() {
        return subscribedCount;
    }
    
    public void setSubscribedCount(Long subscribedCount) {
        this.subscribedCount = subscribedCount;
    }
    
    public Long getCommentCount() {
        return commentCount;
    }
    
    public void setCommentCount(Long commentCount) {
        this.commentCount = commentCount;
    }
    
    public Long getShareCount() {
        return shareCount;
    }
    
    public void setShareCount(Long shareCount) {
        this.shareCount = shareCount;
    }
    
    public Boolean getSubscribed() {
        return subscribed;
    }
    
    public void setSubscribed(Boolean subscribed) {
        this.subscribed = subscribed;
    }
    
    public Integer getPrivacy() {
        return privacy;
    }
    
    public void setPrivacy(Integer privacy) {
        this.privacy = privacy;
    }
    
    public Long getCreateTime() {
        return createTime;
    }
    
    public void setCreateTime(Long createTime) {
        this.createTime = createTime;
    }
    
    public Long getUpdateTime() {
        return updateTime;
    }
    
    public void setUpdateTime(Long updateTime) {
        this.updateTime = updateTime;
    }
    
    public Integer getStatus() {
        return status;
    }
    
    public void setStatus(Integer status) {
        this.status = status;
    }
    
    public String getSource() {
        return source;
    }
    
    public void setSource(String source) {
        this.source = source;
    }
}
