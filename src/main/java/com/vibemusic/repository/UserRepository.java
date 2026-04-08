package com.vibemusic.repository;

import com.vibemusic.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    
    // 根据网易云用户ID查找用户
    Optional<User> findByUserId(Long userId);
    
    // 根据手机号查找用户
    Optional<User> findByPhone(String phone);
    
    // 根据邮箱查找用户
    Optional<User> findByEmail(String email);
    
    // 根据昵称查找用户（模糊查询）
    List<User> findByNicknameContaining(String nickname);
    
    // 检查手机号是否已存在
    boolean existsByPhone(String phone);
    
    // 检查邮箱是否已存在
    boolean existsByEmail(String email);
    
    // 检查昵称是否已存在
    boolean existsByNickname(String nickname);
    
    // 根据状态查找用户
    List<User> findByStatus(Integer status);
    
    // 根据VIP类型查找用户
    List<User> findByVipType(Integer vipType);
    
    // 统计用户数量
    @Query("SELECT COUNT(u) FROM User u WHERE u.status = 1")
    long countActiveUsers();
    
    // 根据创建时间范围查找用户
    @Query("SELECT u FROM User u WHERE u.createTime BETWEEN :startTime AND :endTime AND u.status = 1")
    List<User> findUsersByCreateTimeRange(@Param("startTime") Long startTime, @Param("endTime") Long endTime);
    
    // 更新用户最后登录时间
    @Modifying
    @Transactional
    @Query("UPDATE User u SET u.lastLoginTime = :loginTime, u.updateTime = :loginTime WHERE u.userId = :userId")
    void updateLoginTime(@Param("userId") Long userId, @Param("loginTime") Long loginTime);
}