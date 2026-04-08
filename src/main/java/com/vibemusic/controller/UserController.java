package com.vibemusic.controller;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.vibemusic.entity.User;
import com.vibemusic.service.UserService;

/**
 * 用户管理控制器
 * 处理用户注册、登录、信息管理等
 */
@RestController
@RequestMapping("/api/user")
@CrossOrigin(origins = "*")
public class UserController {
    
    @Autowired
    private UserService userService;
    
    /**
     * 统一响应格式
     */
    private Map<String, Object> buildResponse(int code, String message, Object data) {
        Map<String, Object> response = new HashMap<>();
        response.put("code", code);
        response.put("message", message);
        response.put("data", data);
        response.put("timestamp", System.currentTimeMillis());
        return response;
    }
    
    /**
     * 获取当前请求的用户
     */
    private User getCurrentUser(HttpServletRequest request) {
        // 由于我们使用网易云API认证，暂时禁用本地用户认证
        // String token = request.getHeader("Authorization");
        // if (token != null && token.startsWith("Bearer ")) {
        //     token = token.substring(7);
        //     return userService.validateToken(token);
        // }
        return null;
    }
    
    /**
     * 用户注册
     * POST /api/user/register
     */
    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String email,
            @RequestParam String password,
            @RequestParam(required = false) String nickname) {
        
        try {
            if ((phone == null || phone.trim().isEmpty()) && 
                (email == null || email.trim().isEmpty())) {
                return ResponseEntity.ok(buildResponse(400, "手机号或邮箱不能为空", null));
            }
            
            if (password == null || password.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "密码不能为空", null));
            }
            
            // User user = userService.register(phone, email, password, nickname);
            // 暂时禁用本地用户注册，使用网易云API注册
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行注册", null));
            
            // Map<String, Object> userInfo = new HashMap<>();
            // userInfo.put("userId", user.getUserId());
            // userInfo.put("nickname", user.getNickname());
            // userInfo.put("avatarUrl", user.getAvatarUrl());
            // 
            // return ResponseEntity.ok(buildResponse(200, "注册成功", userInfo));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 用户登录
     * POST /api/user/login
     */
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String email,
            @RequestParam String password) {
        
        try {
            if ((phone == null || phone.trim().isEmpty()) && 
                (email == null || email.trim().isEmpty())) {
                return ResponseEntity.ok(buildResponse(400, "手机号或邮箱不能为空", null));
            }
            
            if (password == null || password.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "密码不能为空", null));
            }
            
            // String token = userService.login(phone, email, password);
            // User user = userService.validateToken(token);
            // 暂时禁用本地用户登录，使用网易云API登录
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行登录", null));
            
            // Map<String, Object> loginInfo = new HashMap<>();
            // loginInfo.put("token", token);
            // loginInfo.put("userId", user.getUserId());
            // loginInfo.put("nickname", user.getNickname());
            // loginInfo.put("avatarUrl", user.getAvatarUrl());
            // loginInfo.put("vipType", user.getVipType());
            // loginInfo.put("vipStatus", user.getVipStatus());
            // 
            // return ResponseEntity.ok(buildResponse(200, "登录成功", loginInfo));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 用户登出
     * POST /api/user/logout
     */
    @PostMapping("/logout")
    public ResponseEntity<Map<String, Object>> logout(HttpServletRequest request) {
        try {
            String token = request.getHeader("Authorization");
            if (token != null && token.startsWith("Bearer ")) {
                token = token.substring(7);
                // userService.logout(token);
                // 暂时禁用本地用户退出登录
                return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行退出登录", null));
            }
            
            return ResponseEntity.ok(buildResponse(200, "登出成功", null));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 获取当前用户信息
     * GET /api/user/info
     */
    @GetMapping("/info")
    public ResponseEntity<Map<String, Object>> getUserInfo(HttpServletRequest request) {
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "未登录", null));
            }
            
            Map<String, Object> userInfo = new HashMap<>();
            userInfo.put("userId", user.getUserId());
            userInfo.put("nickname", user.getNickname());
            userInfo.put("avatarUrl", user.getAvatarUrl());
            userInfo.put("phone", user.getPhone());
            userInfo.put("email", user.getEmail());
            userInfo.put("vipType", user.getVipType());
            userInfo.put("vipStatus", user.getVipStatus());
            userInfo.put("createTime", user.getCreateTime());
            userInfo.put("lastLoginTime", user.getLastLoginTime());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", userInfo));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 更新用户信息
     * POST /api/user/update
     */
    @PostMapping("/update")
    public ResponseEntity<Map<String, Object>> updateUserInfo(
            HttpServletRequest request,
            @RequestParam(required = false) String nickname,
            @RequestParam(required = false) String avatarUrl) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "未登录", null));
            }
            
            // User updatedUser = userService.updateUser(user.getUserId(), nickname, avatarUrl);
            // 暂时禁用本地用户信息更新
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行用户信息更新", null));
            
            // Map<String, Object> userInfo = new HashMap<>();
            // userInfo.put("userId", updatedUser.getUserId());
            // userInfo.put("nickname", updatedUser.getNickname());
            // userInfo.put("avatarUrl", updatedUser.getAvatarUrl());
            // 
            // return ResponseEntity.ok(buildResponse(200, "更新成功", userInfo));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 修改密码
     * POST /api/user/change-password
     */
    @PostMapping("/change-password")
    public ResponseEntity<Map<String, Object>> changePassword(
            HttpServletRequest request,
            @RequestParam String oldPassword,
            @RequestParam String newPassword) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "未登录", null));
            }
            
            if (newPassword == null || newPassword.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "新密码不能为空", null));
            }
            
            // userService.changePassword(user.getUserId(), oldPassword, newPassword);
            // 暂时禁用本地用户密码修改
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行密码修改", null));
            
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 检查用户权限
     * GET /api/user/check-permission
     */
    @GetMapping("/check-permission")
    public ResponseEntity<Map<String, Object>> checkPermission(
            HttpServletRequest request,
            @RequestParam String permission) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "未登录", null));
            }
            
            // boolean hasPermission = userService.checkPermission(user.getUserId(), permission);
            // 暂时禁用本地权限检查
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行权限检查", null));
            
            // Map<String, Object> result = new HashMap<>();
            // result.put("hasPermission", hasPermission);
            // result.put("permission", permission);
            // 
            // return ResponseEntity.ok(buildResponse(200, "检查完成", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
    
    /**
     * 健康检查
     * GET /api/user/health
     */
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> healthCheck() {
        return ResponseEntity.ok(buildResponse(200, "用户服务正常", null));
    }
    
    /**
     * 初始化测试用户（仅开发环境使用）
     * POST /api/user/init-test
     */
    @PostMapping("/init-test")
    public ResponseEntity<Map<String, Object>> initTestUsers() {
        try {
            // userService.initTestUsers();
            // 暂时禁用测试用户初始化
            return ResponseEntity.ok(buildResponse(501, "请使用网易云API进行用户管理", null));
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
}