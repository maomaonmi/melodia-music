package com.vibemusic.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.vibemusic.entity.MvCollection;

@Repository
public interface MvCollectionRepository extends JpaRepository<MvCollection, Long> {
    
    Optional<MvCollection> findByUserIdAndMvId(Long userId, Long mvId);
    
    List<MvCollection> findByUserId(Long userId);
    
    @Query("SELECT mc FROM MvCollection mc WHERE mc.userId = :userId ORDER BY mc.createTime DESC")
    List<MvCollection> findByUserIdOrderByCreateTimeDesc(@Param("userId") Long userId);
    
    boolean existsByUserIdAndMvId(Long userId, Long mvId);
    
    void deleteByUserIdAndMvId(Long userId, Long mvId);
    
    long countByUserId(Long userId);
    
    @Query("SELECT DISTINCT mc FROM MvCollection mc ORDER BY mc.createTime DESC")
    List<MvCollection> findAllOrderByCreateTimeDesc();
}
