package com.vibemusic.entity;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.PrePersist;
import javax.persistence.Table;

@Entity
@Table(name = "playlist_tracks")
public class PlaylistTrack {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "playlist_id", nullable = false)
    private Long playlistId;
    
    @Column(name = "track_id", nullable = false)
    private Long trackId;
    
    @Column(name = "track_name")
    private String trackName;
    
    @Column(name = "track_artists")
    private String trackArtists;
    
    @Column(name = "track_album")
    private String trackAlbum;
    
    @Column(name = "track_cover_url")
    private String trackCoverUrl;
    
    @Column(name = "track_duration")
    private Long trackDuration;
    
    @Column(name = "create_time", nullable = false)
    private Long createTime;
    
    @Column(name = "sort_order")
    private Integer sortOrder = 0;
    
    public PlaylistTrack() {
    }
    
    public PlaylistTrack(Long playlistId, Long trackId, String trackName, String trackArtists, 
                      String trackAlbum, String trackCoverUrl, Long trackDuration) {
        this.playlistId = playlistId;
        this.trackId = trackId;
        this.trackName = trackName;
        this.trackArtists = trackArtists;
        this.trackAlbum = trackAlbum;
        this.trackCoverUrl = trackCoverUrl;
        this.trackDuration = trackDuration;
        this.createTime = System.currentTimeMillis();
    }
    
    @PrePersist
    protected void onCreate() {
        createTime = System.currentTimeMillis();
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
    
    public Long getTrackId() {
        return trackId;
    }
    
    public void setTrackId(Long trackId) {
        this.trackId = trackId;
    }
    
    public String getTrackName() {
        return trackName;
    }
    
    public void setTrackName(String trackName) {
        this.trackName = trackName;
    }
    
    public String getTrackArtists() {
        return trackArtists;
    }
    
    public void setTrackArtists(String trackArtists) {
        this.trackArtists = trackArtists;
    }
    
    public String getTrackAlbum() {
        return trackAlbum;
    }
    
    public void setTrackAlbum(String trackAlbum) {
        this.trackAlbum = trackAlbum;
    }
    
    public String getTrackCoverUrl() {
        return trackCoverUrl;
    }
    
    public void setTrackCoverUrl(String trackCoverUrl) {
        this.trackCoverUrl = trackCoverUrl;
    }
    
    public Long getTrackDuration() {
        return trackDuration;
    }
    
    public void setTrackDuration(Long trackDuration) {
        this.trackDuration = trackDuration;
    }
    
    public Long getCreateTime() {
        return createTime;
    }
    
    public void setCreateTime(Long createTime) {
        this.createTime = createTime;
    }
    
    public Integer getSortOrder() {
        return sortOrder;
    }
    
    public void setSortOrder(Integer sortOrder) {
        this.sortOrder = sortOrder;
    }
}
