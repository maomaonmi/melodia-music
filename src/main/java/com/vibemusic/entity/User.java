package com.vibemusic.entity;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id", unique = true, nullable = false)
    private Long userId;
    
    @Column(name = "nickname", nullable = false, length = 100)
    private String nickname;
    
    @Column(name = "avatar_url", length = 500)
    private String avatarUrl;
    
    @Column(name = "phone", length = 20)
    private String phone;
    
    @Column(name = "email", length = 100)
    private String email;
    
    @Column(name = "password_hash", length = 255)
    private String passwordHash;
    
    @Column(name = "vip_type")
    private Integer vipType = 0;
    
    @Column(name = "vip_status")
    private Integer vipStatus = 0;
    
    @Column(name = "create_time", nullable = false)
    private Long createTime;
    
    @Column(name = "update_time", nullable = false)
    private Long updateTime;
    
    @Column(name = "last_login_time")
    private Long lastLoginTime;
    
    @Column(name = "status")
    private Integer status = 1;
    
    // 构造函数
    public User() {
        long currentTime = System.currentTimeMillis();
        this.createTime = currentTime;
        this.updateTime = currentTime;
    }
    
    public User(Long userId, String nickname) {
        this();
        this.userId = userId;
        this.nickname = nickname;
    }
    
    // Getter和Setter方法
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
    
    public String getNickname() {
        return nickname;
    }
    
    public void setNickname(String nickname) {
        this.nickname = nickname;
        this.updateTime = System.currentTimeMillis();
    }
    
    public String getAvatarUrl() {
        return avatarUrl;
    }
    
    public void setAvatarUrl(String avatarUrl) {
        this.avatarUrl = avatarUrl;
        this.updateTime = System.currentTimeMillis();
    }
    
    public String getPhone() {
        return phone;
    }
    
    public void setPhone(String phone) {
        this.phone = phone;
        this.updateTime = System.currentTimeMillis();
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        this.email = email;
        this.updateTime = System.currentTimeMillis();
    }
    
    public String getPasswordHash() {
        return passwordHash;
    }
    
    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
        this.updateTime = System.currentTimeMillis();
    }
    
    public Integer getVipType() {
        return vipType;
    }
    
    public void setVipType(Integer vipType) {
        this.vipType = vipType;
        this.updateTime = System.currentTimeMillis();
    }
    
    public Integer getVipStatus() {
        return vipStatus;
    }
    
    public void setVipStatus(Integer vipStatus) {
        this.vipStatus = vipStatus;
        this.updateTime = System.currentTimeMillis();
    }
    
    public Long getCreateTime() {
        return createTime;
    }
    
    public void setCreateTime(Long createTime) {
        this.createTime = createTime;
    }
    
    public Long getUpdateTime() {
        return updateTime;
    }
    
    public void setUpdateTime(Long updateTime) {
        this.updateTime = updateTime;
    }
    
    public Long getLastLoginTime() {
        return lastLoginTime;
    }
    
    public void setLastLoginTime(Long lastLoginTime) {
        this.lastLoginTime = lastLoginTime;
        this.updateTime = System.currentTimeMillis();
    }
    
    public Integer getStatus() {
        return status;
    }
    
    public void setStatus(Integer status) {
        this.status = status;
        this.updateTime = System.currentTimeMillis();
    }
    
    // 工具方法
    public void updateLoginTime() {
        this.lastLoginTime = System.currentTimeMillis();
        this.updateTime = this.lastLoginTime;
    }
    
    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", userId=" + userId +
                ", nickname='" + nickname + '\'' +
                ", avatarUrl='" + avatarUrl + '\'' +
                ", phone='" + phone + '\'' +
                ", email='" + email + '\'' +
                ", vipType=" + vipType +
                ", vipStatus=" + vipStatus +
                ", createTime=" + createTime +
                ", updateTime=" + updateTime +
                ", lastLoginTime=" + lastLoginTime +
                ", status=" + status +
                '}';
    }
}