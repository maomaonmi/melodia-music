package com.vibemusic.repository;

import com.vibemusic.entity.ArtistCollection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ArtistCollectionRepository extends JpaRepository<ArtistCollection, Long> {
    
    Optional<ArtistCollection> findByUserIdAndArtistId(Long userId, Long artistId);
    
    List<ArtistCollection> findByUserId(Long userId);
    
    @Query("SELECT ac FROM ArtistCollection ac WHERE ac.userId = :userId ORDER BY ac.createTime DESC")
    List<ArtistCollection> findByUserIdOrderByCreateTimeDesc(@Param("userId") Long userId);
    
    boolean existsByUserIdAndArtistId(Long userId, Long artistId);
    
    void deleteByUserIdAndArtistId(Long userId, Long artistId);
    
    long countByUserId(Long userId);
    
    @Query("SELECT DISTINCT ac FROM ArtistCollection ac ORDER BY ac.createTime DESC")
    List<ArtistCollection> findAllOrderByCreateTimeDesc();
}
