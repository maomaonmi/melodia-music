package com.vibemusic.controller;

import java.util.HashMap;
import java.util.List;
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

import com.vibemusic.model.Music;
import com.vibemusic.model.User;
import com.vibemusic.service.MusicService;
import com.vibemusic.service.UserService;

/**
 * 音乐资源管理控制器
 * 处理音乐搜索、播放、收藏等核心功能
 */
@RestController
@RequestMapping("/api/music")
@CrossOrigin(origins = "*")
public class MusicController {
    
    @Autowired
    private MusicService musicService;
    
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
     * 搜索音乐
     * GET /api/music/search
     */
    @GetMapping("/search")
    public ResponseEntity<Map<String, Object>> searchMusic(
            @RequestParam String keyword,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        try {
            if (keyword == null || keyword.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "搜索关键词不能为空", null));
            }
            
            List<Music> songs = musicService.searchMusic(keyword, limit, offset);
            
            Map<String, Object> result = new HashMap<>();
            result.put("songs", songs);
            result.put("total", songs.size());
            result.put("keyword", keyword);
            
            return ResponseEntity.ok(buildResponse(200, "搜索成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "搜索失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取音乐详情
     * GET /api/music/detail
     */
    @GetMapping("/detail")
    public ResponseEntity<Map<String, Object>> getMusicDetail(@RequestParam String musicId) {
        try {
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            Music music = musicService.getMusicDetail(musicId);
            if (music == null) {
                return ResponseEntity.ok(buildResponse(404, "音乐不存在", null));
            }
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", music));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取音乐详情失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取音乐播放URL
     * GET /api/music/url
     */
    @GetMapping("/url")
    public ResponseEntity<Map<String, Object>> getMusicUrl(
            @RequestParam String musicId,
            @RequestParam(required = false) String level,
            HttpServletRequest request) {
        
        try {
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            String url = musicService.getMusicUrl(musicId, level);
            if (url == null) {
                return ResponseEntity.ok(buildResponse(404, "无法获取播放链接", null));
            }
            
            // 记录播放历史
            User user = getCurrentUser(request);
            if (user != null) {
                musicService.addPlayHistory(user.getUserId(), musicId);
            }
            
            Map<String, Object> result = new HashMap<>();
            result.put("url", url);
            result.put("musicId", musicId);
            result.put("level", level != null ? level : "exhigh");
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取播放链接失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取歌词
     * GET /api/music/lyric
     */
    @GetMapping("/lyric")
    public ResponseEntity<Map<String, Object>> getLyric(@RequestParam String musicId) {
        try {
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            String lyric = musicService.getLyric(musicId);
            if (lyric == null) {
                return ResponseEntity.ok(buildResponse(404, "歌词不存在", null));
            }
            
            Map<String, Object> result = new HashMap<>();
            result.put("lyric", lyric);
            result.put("musicId", musicId);
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取歌词失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 添加收藏
     * POST /api/music/favorite/add
     */
    @PostMapping("/favorite/add")
    public ResponseEntity<Map<String, Object>> addFavorite(
            HttpServletRequest request,
            @RequestParam String musicId) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "请先登录", null));
            }
            
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            boolean success = musicService.addFavorite(user.getUserId(), musicId);
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "收藏成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "已收藏过该音乐", null));
            }
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "收藏失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 移除收藏
     * POST /api/music/favorite/remove
     */
    @PostMapping("/favorite/remove")
    public ResponseEntity<Map<String, Object>> removeFavorite(
            HttpServletRequest request,
            @RequestParam String musicId) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "请先登录", null));
            }
            
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            boolean success = musicService.removeFavorite(user.getUserId(), musicId);
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "取消收藏成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "未收藏该音乐", null));
            }
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "取消收藏失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取用户收藏列表
     * GET /api/music/favorites
     */
    @GetMapping("/favorites")
    public ResponseEntity<Map<String, Object>> getFavorites(HttpServletRequest request) {
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "请先登录", null));
            }
            
            List<Music> favorites = musicService.getUserFavorites(user.getUserId());
            
            Map<String, Object> result = new HashMap<>();
            result.put("favorites", favorites);
            result.put("total", favorites.size());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取收藏列表失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 检查是否已收藏
     * GET /api/music/favorite/check
     */
    @GetMapping("/favorite/check")
    public ResponseEntity<Map<String, Object>> checkFavorite(
            HttpServletRequest request,
            @RequestParam String musicId) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "请先登录", null));
            }
            
            if (musicId == null || musicId.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "音乐ID不能为空", null));
            }
            
            boolean isFavorite = musicService.isFavorite(user.getUserId(), musicId);
            
            Map<String, Object> result = new HashMap<>();
            result.put("isFavorite", isFavorite);
            result.put("musicId", musicId);
            
            return ResponseEntity.ok(buildResponse(200, "检查完成", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "检查收藏状态失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取播放历史
     * GET /api/music/history
     */
    @GetMapping("/history")
    public ResponseEntity<Map<String, Object>> getPlayHistory(
            HttpServletRequest request,
            @RequestParam(required = false) Integer limit) {
        
        try {
            User user = getCurrentUser(request);
            if (user == null) {
                return ResponseEntity.ok(buildResponse(401, "请先登录", null));
            }
            
            List<Music> history = musicService.getPlayHistory(user.getUserId(), limit);
            
            Map<String, Object> result = new HashMap<>();
            result.put("history", history);
            result.put("total", history.size());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取播放历史失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取推荐歌单
     * GET /api/music/recommend/playlists
     */
    @GetMapping("/recommend/playlists")
    public ResponseEntity<Map<String, Object>> getRecommendPlaylists(
            @RequestParam(required = false) Integer limit) {
        
        try {
            List<Map<String, Object>> playlists = musicService.getRecommendPlaylists(limit);
            
            Map<String, Object> result = new HashMap<>();
            result.put("playlists", playlists);
            result.put("total", playlists.size());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取推荐歌单失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取新歌速递
     * GET /api/music/new
     */
    @GetMapping("/new")
    public ResponseEntity<Map<String, Object>> getNewSongs(@RequestParam(required = false) String type) {
        try {
            List<Music> newSongs = musicService.getNewSongs(type);
            
            Map<String, Object> result = new HashMap<>();
            result.put("songs", newSongs);
            result.put("total", newSongs.size());
            result.put("type", type != null ? type : "全部");
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取新歌失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取排行榜
     * GET /api/music/top
     */
    @GetMapping("/top")
    public ResponseEntity<Map<String, Object>> getTopList(@RequestParam(required = false) String idx) {
        try {
            List<Music> topSongs = musicService.getTopList(idx);
            
            Map<String, Object> result = new HashMap<>();
            result.put("songs", topSongs);
            result.put("total", topSongs.size());
            result.put("idx", idx != null ? idx : "飙升榜");
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取排行榜失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 获取热门搜索
     * GET /api/music/hot-search
     */
    @GetMapping("/hot-search")
    public ResponseEntity<Map<String, Object>> getHotSearch() {
        try {
            List<Map<String, Object>> hotSearches = musicService.getHotSearch();
            
            Map<String, Object> result = new HashMap<>();
            result.put("hotSearches", hotSearches);
            result.put("total", hotSearches.size());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", result));
            
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, "获取热门搜索失败: " + e.getMessage(), null));
        }
    }
    
    /**
     * 健康检查
     * GET /api/music/health
     */
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> healthCheck() {
        return ResponseEntity.ok(buildResponse(200, "音乐服务正常", null));
    }
    
    /**
     * 初始化测试数据（仅开发环境使用）
     * POST /api/music/init-test
     */
    @PostMapping("/init-test")
    public ResponseEntity<Map<String, Object>> initTestData() {
        try {
            musicService.initTestData();
            return ResponseEntity.ok(buildResponse(200, "测试数据初始化完成", null));
        } catch (Exception e) {
            return ResponseEntity.ok(buildResponse(500, e.getMessage(), null));
        }
    }
}