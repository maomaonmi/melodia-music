package com.vibemusic.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.vibemusic.entity.PlaylistTrack;

@Repository
public interface PlaylistTrackRepository extends JpaRepository<PlaylistTrack, Long> {
    
    List<PlaylistTrack> findByPlaylistIdOrderBySortOrderAscCreateTimeAsc(Long playlistId);
    
    void deleteByPlaylistIdAndTrackId(Long playlistId, Long trackId);
    
    Optional<PlaylistTrack> findByPlaylistIdAndTrackId(Long playlistId, Long trackId);
}
