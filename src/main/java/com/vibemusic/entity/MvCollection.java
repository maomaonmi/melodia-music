package com.vibemusic.entity;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.PrePersist;
import javax.persistence.Table;
import javax.persistence.UniqueConstraint;

@Entity
@Table(name = "mv_collections", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"user_id", "mv_id"})
})
public class MvCollection {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id", nullable = false)
    private Long userId;
    
    @Column(name = "mv_id", nullable = false)
    private Long mvId;
    
    @Column(name = "mv_name")
    private String mvName;
    
    @Column(name = "artist_name")
    private String artistName;
    
    @Column(name = "cover_url", columnDefinition = "TEXT")
    private String coverUrl;
    
    @Column(name = "play_count")
    private Long playCount;
    
    @Column(name = "duration")
    private Integer duration;
    
    @Column(name = "create_time", nullable = false)
    private Long createTime;
    
    public MvCollection() {
    }
    
    public MvCollection(Long userId, Long mvId, String mvName, String artistName, 
                        String coverUrl, Long playCount, Integer duration) {
        this.userId = userId;
        this.mvId = mvId;
        this.mvName = mvName;
        this.artistName = artistName;
        this.coverUrl = coverUrl;
        this.playCount = playCount;
        this.duration = duration;
        this.createTime = System.currentTimeMillis();
    }
    
    @PrePersist
    protected void onCreate() {
        if (createTime == null) {
            createTime = System.currentTimeMillis();
        }
    }
    
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public Long getUserId() {
        return userId;
    }
    
    public void setUserId(Long userId) {
        this.userId = userId;
    }
    
    public Long getMvId() {
        return mvId;
    }
    
    public void setMvId(Long mvId) {
        this.mvId = mvId;
    }
    
    public String getMvName() {
        return mvName;
    }
    
    public void setMvName(String mvName) {
        this.mvName = mvName;
    }
    
    public String getArtistName() {
        return artistName;
    }
    
    public void setArtistName(String artistName) {
        this.artistName = artistName;
    }
    
    public String getCoverUrl() {
        return coverUrl;
    }
    
    public void setCoverUrl(String coverUrl) {
        this.coverUrl = coverUrl;
    }
    
    public Long getPlayCount() {
        return playCount;
    }
    
    public void setPlayCount(Long playCount) {
        this.playCount = playCount;
    }
    
    public Integer getDuration() {
        return duration;
    }
    
    public void setDuration(Integer duration) {
        this.duration = duration;
    }
    
    public Long getCreateTime() {
        return createTime;
    }
    
    public void setCreateTime(Long createTime) {
        this.createTime = createTime;
    }
}
