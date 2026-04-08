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
@Table(name = "artist_collections", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"user_id", "artist_id"})
})
public class ArtistCollection {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id", nullable = false)
    private Long userId;
    
    @Column(name = "artist_id", nullable = false)
    private Long artistId;
    
    @Column(name = "artist_name")
    private String artistName;
    
    @Column(name = "avatar_url", columnDefinition = "TEXT")
    private String avatarUrl;
    
    @Column(name = "album_size")
    private Integer albumSize;
    
    @Column(name = "music_size")
    private Integer musicSize;
    
    @Column(name = "mv_size")
    private Integer mvSize;
    
    @Column(name = "create_time", nullable = false)
    private Long createTime;
    
    public ArtistCollection() {
    }
    
    public ArtistCollection(Long userId, Long artistId, String artistName, 
                            String avatarUrl, Integer albumSize, Integer musicSize, Integer mvSize) {
        this.userId = userId;
        this.artistId = artistId;
        this.artistName = artistName;
        this.avatarUrl = avatarUrl;
        this.albumSize = albumSize;
        this.musicSize = musicSize;
        this.mvSize = mvSize;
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
    
    public Long getArtistId() {
        return artistId;
    }
    
    public void setArtistId(Long artistId) {
        this.artistId = artistId;
    }
    
    public String getArtistName() {
        return artistName;
    }
    
    public void setArtistName(String artistName) {
        this.artistName = artistName;
    }
    
    public String getAvatarUrl() {
        return avatarUrl;
    }
    
    public void setAvatarUrl(String avatarUrl) {
        this.avatarUrl = avatarUrl;
    }
    
    public Integer getAlbumSize() {
        return albumSize;
    }
    
    public void setAlbumSize(Integer albumSize) {
        this.albumSize = albumSize;
    }
    
    public Integer getMusicSize() {
        return musicSize;
    }
    
    public void setMusicSize(Integer musicSize) {
        this.musicSize = musicSize;
    }
    
    public Integer getMvSize() {
        return mvSize;
    }
    
    public void setMvSize(Integer mvSize) {
        this.mvSize = mvSize;
    }
    
    public Long getCreateTime() {
        return createTime;
    }
    
    public void setCreateTime(Long createTime) {
        this.createTime = createTime;
    }
}
