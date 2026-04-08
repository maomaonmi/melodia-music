package com.vibemusic.repository;

import com.vibemusic.entity.UserFavorite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserFavoriteRepository extends JpaRepository<UserFavorite, Long> {
    
    Optional<UserFavorite> findByUserIdAndTargetTypeAndTargetId(Long userId, Integer targetType, Long targetId);
    
    List<UserFavorite> findByUserId(Long userId);
    
    List<UserFavorite> findByUserIdAndTargetType(Long userId, Integer targetType);
    
    @Query("SELECT uf FROM UserFavorite uf WHERE uf.userId = :userId AND uf.targetType = :targetType ORDER BY uf.createTime DESC")
    List<UserFavorite> findByUserIdAndTargetTypeOrderByCreateTimeDesc(@Param("userId") Long userId, @Param("targetType") Integer targetType);
    
    boolean existsByUserIdAndTargetTypeAndTargetId(Long userId, Integer targetType, Long targetId);
    
    void deleteByUserIdAndTargetTypeAndTargetId(Long userId, Integer targetType, Long targetId);
}
