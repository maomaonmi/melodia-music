package com.vibemusic.service;

import com.vibemusic.entity.User;
import com.vibemusic.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

@Service
@Transactional
public class UserService {
    
    @Autowired
    private UserRepository userRepository;
    
    /**
     * 注册新用户
     */
    public User registerUser(Long userId, String nickname, String phone, String email, String passwordHash) {
        // 检查用户是否已存在
        if (userId != null && userRepository.findByUserId(userId).isPresent()) {
            throw new RuntimeException("用户ID已存在");
        }
        
        // 检查手机号是否已存在
        if (phone != null && !phone.isEmpty() && userRepository.existsByPhone(phone)) {
            throw new RuntimeException("手机号已存在");
        }
        
        // 检查邮箱是否已存在
        if (email != null && !email.isEmpty() && userRepository.existsByEmail(email)) {
            throw new RuntimeException("邮箱已存在");
        }
        
        // 检查昵称是否已存在
        if (nickname != null && !nickname.isEmpty() && userRepository.existsByNickname(nickname)) {
            throw new RuntimeException("昵称已存在");
        }
        
        // 创建新用户
        User user = new User(userId, nickname);
        user.setPhone(phone);
        user.setEmail(email);
        user.setPasswordHash(passwordHash);
        
        return userRepository.save(user);
    }
    
    /**
     * 根据网易云用户信息注册或更新用户
     */
    public User registerOrUpdateFromNetease(Long neteaseUserId, String nickname, String avatarUrl, 
                                           String phone, String email) {
        Optional<User> existingUser = userRepository.findByUserId(neteaseUserId);
        
        if (existingUser.isPresent()) {
            // 更新现有用户信息
            User user = existingUser.get();
            user.setNickname(nickname);
            user.setAvatarUrl(avatarUrl);
            user.setPhone(phone);
            user.setEmail(email);
            user.updateLoginTime();
            return userRepository.save(user);
        } else {
            // 创建新用户
            User user = new User(neteaseUserId, nickname);
            user.setAvatarUrl(avatarUrl);
            user.setPhone(phone);
            user.setEmail(email);
            return userRepository.save(user);
        }
    }
    
    /**
     * 根据用户ID查找用户
     */
    public Optional<User> findUserById(Long userId) {
        return userRepository.findByUserId(userId);
    }
    
    /**
     * 根据手机号查找用户
     */
    public Optional<User> findUserByPhone(String phone) {
        return userRepository.findByPhone(phone);
    }
    
    /**
     * 根据邮箱查找用户
     */
    public Optional<User> findUserByEmail(String email) {
        return userRepository.findByEmail(email);
    }
    
    /**
     * 更新用户登录时间
     */
    public void updateUserLoginTime(Long userId) {
        Optional<User> userOpt = userRepository.findByUserId(userId);
        if (userOpt.isPresent()) {
            User user = userOpt.get();
            user.updateLoginTime();
            userRepository.save(user);
        }
    }
    
    /**
     * 更新用户信息
     */
    public User updateUserInfo(Long userId, String nickname, String avatarUrl, String phone, String email) {
        Optional<User> userOpt = userRepository.findByUserId(userId);
        if (userOpt.isPresent()) {
            User user = userOpt.get();
            if (nickname != null) user.setNickname(nickname);
            if (avatarUrl != null) user.setAvatarUrl(avatarUrl);
            if (phone != null) user.setPhone(phone);
            if (email != null) user.setEmail(email);
            return userRepository.save(user);
        }
        throw new RuntimeException("用户不存在");
    }
    
    /**
     * 检查用户是否存在
     */
    public boolean userExists(Long userId) {
        return userRepository.findByUserId(userId).isPresent();
    }
    
    /**
     * 删除用户（软删除）
     */
    public void deleteUser(Long userId) {
        Optional<User> userOpt = userRepository.findByUserId(userId);
        if (userOpt.isPresent()) {
            User user = userOpt.get();
            user.setStatus(0); // 设置为禁用状态
            userRepository.save(user);
        }
    }
    
    /**
     * 统计活跃用户数量
     */
    public long countActiveUsers() {
        return userRepository.countActiveUsers();
    }
}