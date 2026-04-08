package com.vibemusic.repository;

import com.vibemusic.entity.Playlist;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PlaylistRepository extends JpaRepository<Playlist, Long> {
    
    Optional<Playlist> findByPlaylistId(Long playlistId);
    
    List<Playlist> findByCreatorId(Long creatorId);
    
    List<Playlist> findByCreatorIdOrderByCreateTimeDesc(Long creatorId);
    
    @Query("SELECT p FROM Playlist p WHERE p.playlistId IN " +
           "(SELECT uf.targetId FROM UserFavorite uf WHERE uf.userId = :userId AND uf.targetType = 2)")
    List<Playlist> findUserSubscribedPlaylists(@Param("userId") Long userId);
    
    @Query("SELECT p FROM Playlist p WHERE p.playlistId IN " +
           "(SELECT uf.targetId FROM UserFavorite uf WHERE uf.userId = :userId AND uf.targetType = 2) " +
           "ORDER BY p.createTime DESC")
    List<Playlist> findUserSubscribedPlaylistsOrderByCreateTimeDesc(@Param("userId") Long userId);
    
    boolean existsByPlaylistId(Long playlistId);
}
