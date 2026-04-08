package com.vibemusic.controller;

import java.io.File;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.vibemusic.config.RabbitConfig;
import com.vibemusic.entity.Playlist;
import com.vibemusic.service.CookieManagerService;
import com.vibemusic.service.NeteaseApiService;
import com.vibemusic.service.PlaylistService;
import com.vibemusic.service.UserService;

/**
 * 网易云音乐API控制器
 * 提供完整的网易云音乐接口服务
 */
@RestController
@RequestMapping("/api/netease")
@CrossOrigin(origins = "*")
public class NeteaseApiController {
    
    @Autowired
    private NeteaseApiService neteaseApiService;

    @Autowired
    private UserService userService;

    @Autowired
    private CookieManagerService cookieManagerService;

    @Autowired
    private RabbitTemplate rabbitTemplate;

    @Autowired
    private StringRedisTemplate redisTemplate;
    
    private ObjectMapper objectMapper = new ObjectMapper()
            .configure(com.fasterxml.jackson.databind.DeserializationFeature.USE_BIG_DECIMAL_FOR_FLOATS, true);
    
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
    
    // 为登录等特殊接口构建直接响应
    private Map<String, Object> buildLoginResponse(JsonNode data) {
        try {
            return objectMapper.treeToValue(data, Map.class);
        } catch (Exception e) {
            e.printStackTrace();
            return new HashMap<>();
        }
    }

    // ==================== VIP Cookie 管理接口 ====================

    /**
     * 手动刷新 VIP Cookie
     * POST /api/netease/cookie/refresh
     */
    @PostMapping("/cookie/refresh")
    public ResponseEntity<Map<String, Object>> refreshVipCookie() {
        System.out.println("[Cookie API] 手动刷新 VIP Cookie");

        boolean success = cookieManagerService.refreshCookie();
        if (success) {
            return ResponseEntity.ok(buildResponse(200, "Cookie 刷新成功", null));
        } else {
            return ResponseEntity.ok(buildResponse(500, "Cookie 刷新失败，可能需要重新登录", null));
        }
    }

    /**
     * 获取 VIP Cookie 状态
     * GET /api/netease/cookie/status
     */
    @GetMapping("/cookie/status")
    public ResponseEntity<Map<String, Object>> getVipCookieStatus() {
        System.out.println("[Cookie API] 获取 VIP Cookie 状态");

        Map<String, Object> status = cookieManagerService.getCookieStatus();
        boolean hasCookie = cookieManagerService.hasValidVipCookie();

        Map<String, Object> result = new HashMap<>();
        result.put("hasValidCookie", hasCookie);
        result.put("status", status);

        return ResponseEntity.ok(buildResponse(200, "success", result));
    }

    /**
     * 清除 VIP Cookie
     * POST /api/netease/cookie/clear
     */
    @PostMapping("/cookie/clear")
    public ResponseEntity<Map<String, Object>> clearVipCookie() {
        System.out.println("[Cookie API] 清除 VIP Cookie");

        cookieManagerService.clearVipCookie();
        return ResponseEntity.ok(buildResponse(200, "Cookie 已清除", null));
    }

    // ==================== 搜索和音乐相关接口 ====================

    /**
     * 搜索音乐（统一搜索接口）
     * GET /api/netease/search
     * 支持类型：1=单曲, 10=专辑, 100=歌手, 1000=歌单, 1002=用户, 1004=MV, 1006=歌词, 1009=电台, 1014=视频, 1018=综合
     */
    @GetMapping("/search")
    public ResponseEntity<Map<String, Object>> searchMusic(
            @RequestParam String keywords,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset,
            @RequestParam(required = false) Integer type,
            @RequestHeader(value = "Cookie", required = false) String cookie) {

        // 默认搜索单曲
        int searchType = (type != null) ? type : 1;

        // 使用 /cloudsearch 接口，支持更多搜索类型（包括歌词搜索）
        JsonNode result = neteaseApiService.searchWithCloudsearch(keywords, limit, offset, searchType, cookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "搜索失败", null));
    }
    
    /**
     * 获取音乐详情
     * GET /api/netease/song/detail
     */
    @GetMapping("/song/detail")
    public ResponseEntity<Map<String, Object>> getSongDetail(@RequestParam String ids) {
        JsonNode result = neteaseApiService.getSongDetail(ids);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取音乐详情失败", null));
    }
    
    /**
     * 获取音乐URL
     * GET /api/netease/song/url
     */
    @GetMapping("/song/url")
    public ResponseEntity<Map<String, Object>> getSongUrl(
            @RequestParam String id,
            @RequestParam(required = false) Integer br) {
        
        JsonNode result = neteaseApiService.getSongUrl(id, br);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取音乐URL失败", null));
    }
    
    /**
     * 获取音乐URL - 新版
     * GET /api/netease/song/url/v1
     * 【修复】支持传递Cookie以获取VIP权限
     */
    @GetMapping("/song/url/v1")
    public ResponseEntity<Map<String, Object>> getSongUrlV1(
            @RequestParam String id,
            @RequestParam(required = false) String level,
            @RequestParam(value = "cookie", required = false) String cookieParam,
            @RequestHeader(value = "Cookie", required = false) String cookieHeader) {

        // 【关键修复】优先从URL参数获取Cookie，其次从请求头获取
        String cookie = (cookieParam != null && !cookieParam.isEmpty()) ? cookieParam : cookieHeader;

        System.out.println("[VIP] ========== 获取歌曲URL ==========");
        System.out.println("[VIP] 歌曲ID: " + id);
        System.out.println("[VIP] 音质等级: " + level);
        System.out.println("[VIP] URL参数Cookie长度: " + (cookieParam != null ? cookieParam.length() : 0));
        System.out.println("[VIP] 请求头Cookie长度: " + (cookieHeader != null ? cookieHeader.length() : 0));
        System.out.println("[VIP] 最终使用Cookie长度: " + (cookie != null ? cookie.length() : 0));

        // 【调试】打印Cookie的前100个字符
        if (cookie != null && !cookie.isEmpty()) {
            System.out.println("[VIP] Cookie前100字符: " + cookie.substring(0, Math.min(100, cookie.length())));

            // 检查是否包含关键字段
            boolean hasMusicU = cookie.contains("MUSIC_U");
            boolean hasMusicAT = cookie.contains("MUSIC_A_T");
            boolean hasMusicRT = cookie.contains("MUSIC_R_T");
            System.out.println("[VIP] Cookie字段检查 - MUSIC_U: " + hasMusicU + ", MUSIC_A_T: " + hasMusicAT + ", MUSIC_R_T: " + hasMusicRT);
        }

        JsonNode result = neteaseApiService.getSongUrlV1(id, level, cookie);

        if (result != null) {
            System.out.println("[VIP] API返回code: " + (result.has("code") ? result.get("code").asInt() : "unknown"));

            // 【调试】打印返回结果中的freeTrialInfo
            if (result.has("data") && result.get("data").isArray() && result.get("data").size() > 0) {
                JsonNode firstSong = result.get("data").get(0);
                System.out.println("[VIP] 歌曲fee类型: " + (firstSong.has("fee") ? firstSong.get("fee").asInt() : "unknown"));

                if (firstSong.has("freeTrialInfo")) {
                    System.out.println("[VIP] ⚠️ freeTrialInfo存在: " + firstSong.get("freeTrialInfo"));
                } else {
                    System.out.println("[VIP] ✅ freeTrialInfo为null，VIP权限正常");
                }
            }
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取音乐URL失败", null));
    }
    
    /**
     * 获取歌词
     * GET /api/netease/lyric
     */
    @GetMapping("/lyric")
    public ResponseEntity<Map<String, Object>> getLyric(@RequestParam String id) {
        JsonNode result = neteaseApiService.getLyric(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌词失败", null));
    }
    
    /**
     * 获取歌单详情
     * GET /api/netease/playlist/detail
     */
    @GetMapping("/playlist/detail")
    public ResponseEntity<Map<String, Object>> getPlaylistDetail(
            @RequestParam String id,
            @RequestParam(required = false) Integer s) {
        
        JsonNode result = neteaseApiService.getPlaylistDetail(id, s);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌单详情失败", null));
    }
    
    /**
     * 获取歌单所有歌曲
     * GET /api/netease/playlist/track/all
     */
    @GetMapping("/playlist/track/all")
    public ResponseEntity<Map<String, Object>> getPlaylistAllTracks(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getPlaylistAllTracks(id, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌单歌曲失败", null));
    }
    
    /**
     * 获取相关歌单推荐
     * GET /api/netease/playlist/detail/rcmd/get
     */
    @GetMapping("/playlist/detail/rcmd/get")
    public ResponseEntity<Map<String, Object>> getRelatedPlaylists(@RequestParam String id) {
        JsonNode result = neteaseApiService.getRelatedPlaylists(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相关歌单失败", null));
    }
    
    /**
     * 获取专辑详情
     * GET /api/netease/album
     */
    @GetMapping("/album")
    public ResponseEntity<Map<String, Object>> getAlbumDetail(@RequestParam String id) {
        JsonNode result = neteaseApiService.getAlbumDetail(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取专辑详情失败", null));
    }
    
    /**
     * 获取歌手详情
     * GET /api/netease/artist/detail
     */
    @GetMapping("/artist/detail")
    public ResponseEntity<Map<String, Object>> getArtistDetail(@RequestParam String id) {
        JsonNode result = neteaseApiService.getArtistDetail(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌手详情失败", null));
    }
    
    /**
     * 获取推荐歌单
     * GET /api/netease/personalized
     */
    @GetMapping("/personalized")
    public ResponseEntity<Map<String, Object>> getPersonalizedPlaylists(
            @RequestParam(required = false) Integer limit) {
        
        JsonNode result = neteaseApiService.getPersonalizedPlaylists(limit);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取推荐歌单失败", null));
    }
    
    /**
     * 获取新歌速递
     * GET /api/netease/top/song
     */
    @GetMapping("/top/song")
    public ResponseEntity<Map<String, Object>> getNewSongs(@RequestParam(required = false) String type) {
        JsonNode result = neteaseApiService.getNewSongs(type);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取新歌失败", null));
    }
    
    /**
     * 获取排行榜
     * GET /api/netease/top/list
     */
    @GetMapping("/top/list")
    public ResponseEntity<Map<String, Object>> getTopList(@RequestParam(required = false) String idx) {
        JsonNode result = neteaseApiService.getTopList(idx);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取排行榜失败", null));
    }
    
    /**
     * 获取热门搜索
     * GET /api/netease/search/hot/detail
     */
    @GetMapping("/search/hot/detail")
    public ResponseEntity<Map<String, Object>> getHotSearch() {
        JsonNode result = neteaseApiService.getHotSearchWithCache();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取热门搜索失败", null));
    }
    
    /**
     * 搜索建议
     * GET /api/netease/search/suggest
     */
    @GetMapping("/search/suggest")
    public ResponseEntity<Map<String, Object>> getSearchSuggest(@RequestParam String keywords) {
        JsonNode result = neteaseApiService.getSearchSuggestWithCache(keywords);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取搜索建议失败", null));
    }
    
    /**
     * 搜索多重匹配（包含歌词搜索）
     * GET /api/netease/search/multimatch
     */
    @GetMapping("/search/multimatch")
    public ResponseEntity<Map<String, Object>> searchMultimatch(@RequestParam String keywords) {
        JsonNode result = neteaseApiService.searchMultimatchWithCache(keywords);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取多重匹配结果失败", null));
    }

    /**
     * 歌词搜索（通过歌词内容搜索歌曲）
     * GET /api/netease/search/lyric
     */
    @GetMapping("/search/lyric")
    public ResponseEntity<Map<String, Object>> searchLyrics(
            @RequestParam String keywords,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset,
            @RequestHeader(value = "Cookie", required = false) String cookie) {
        // 如果没有提供 cookie，尝试从 Redis 获取一个已保存的 cookie
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            // 尝试从 Redis 获取任意一个用户的 cookie（简化处理）
            // 实际应用中应该根据当前登录用户获取
            finalCookie = getAnyAvailableCookie();
        }
        JsonNode result = neteaseApiService.searchLyricsWithCache(keywords, limit, offset, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "歌词搜索失败", null));
    }

    /**
     * 获取任意可用的 Cookie（用于歌词搜索等需要登录的接口）
     */
    private String getAnyAvailableCookie() {
        // 这里简化处理，实际应该根据业务逻辑获取
        // 可以尝试从 Redis 获取最近登录的用户 cookie
        return null; // 暂时返回 null，让接口使用默认行为
    }

    /**
     * 获取私人FM
     * GET /api/netease/personal_fm
     */
    @GetMapping("/personal_fm")
    public ResponseEntity<Map<String, Object>> getPersonalFM() {
        JsonNode result = neteaseApiService.getPersonalFM();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取私人FM失败", null));
    }
    
    /**
     * 获取每日推荐歌曲
     * GET /api/netease/recommend/songs
     */
    @GetMapping("/recommend/songs")
    public ResponseEntity<Map<String, Object>> getDailyRecommendSongs() {
        JsonNode result = neteaseApiService.getDailyRecommendSongs();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取每日推荐失败", null));
    }
    
    /**
     * 获取相似歌曲
     * GET /api/netease/simi/song
     */
    @GetMapping("/simi/song")
    public ResponseEntity<Map<String, Object>> getSimilarSongs(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSimilarSongs(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相似歌曲失败", null));
    }
    
    /**
     * 获取相似歌单
     * GET /api/netease/simi/playlist
     */
    @GetMapping("/simi/playlist")
    public ResponseEntity<Map<String, Object>> getSimilarPlaylists(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSimilarPlaylists(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相似歌单失败", null));
    }
    
    /**
     * 获取歌曲相关视频/Mlog
     * GET /api/netease/mlog/music/rcmd
     */
    @GetMapping("/mlog/music/rcmd")
    public ResponseEntity<Map<String, Object>> getMusicRelatedVideos(
            @RequestParam String songid,
            @RequestParam(required = false) String mvid,
            @RequestParam(required = false) Integer limit) {
        
        JsonNode result = neteaseApiService.getMusicRelatedVideos(songid, mvid, limit);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相关视频失败", null));
    }
    
    /**
     * 获取歌手MV
     * GET /api/netease/artist/mv
     */
    @GetMapping("/artist/mv")
    public ResponseEntity<Map<String, Object>> getArtistMV(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit) {
        
        JsonNode result = neteaseApiService.getArtistMV(id, limit);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌手MV失败", null));
    }
    
    /**
     * 获取相似MV
     * GET /api/netease/simi/mv
     */
    @GetMapping("/simi/mv")
    public ResponseEntity<Map<String, Object>> getSimiMV(@RequestParam String mvid) {
        JsonNode result = neteaseApiService.getSimiMV(mvid);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相似MV失败", null));
    }
    
    /**
     * 获取MV详情
     * GET /api/netease/mv/detail
     */
    @GetMapping("/mv/detail")
    public ResponseEntity<Map<String, Object>> getMvDetail(@RequestParam String mvid) {
        JsonNode result = neteaseApiService.getMvDetail(mvid);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取MV详情失败", null));
    }
    
    /**
     * 获取MV播放地址
     * GET /api/netease/mv/url
     */
    @GetMapping("/mv/url")
    public ResponseEntity<Map<String, Object>> getMvUrl(
            @RequestParam String id,
            @RequestParam(required = false) Integer r) {
        
        JsonNode result = neteaseApiService.getMvUrl(id, r);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取MV地址失败", null));
    }
    
    /**
     * 获取音乐评论
     * GET /api/netease/comment/music
     */
    @GetMapping("/comment/music")
    public ResponseEntity<Map<String, Object>> getMusicComments(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getMusicComments(id, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取评论失败", null));
    }
    
    /**
     * 获取歌单评论
     * GET /api/netease/comment/playlist
     */
    @GetMapping("/comment/playlist")
    public ResponseEntity<Map<String, Object>> getPlaylistComments(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getPlaylistComments(id, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌单评论失败", null));
    }
    
    /**
     * 获取热门评论
     * GET /api/netease/comment/hot
     */
    @GetMapping("/comment/hot")
    public ResponseEntity<Map<String, Object>> getHotComments(
            @RequestParam String id,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result = neteaseApiService.getHotComments(id, type, limit, offset, cookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取热门评论失败", null));
    }
    
    /**
     * 获取楼层评论
     * GET /api/netease/comment/floor
     */
    @GetMapping("/comment/floor")
    public ResponseEntity<Map<String, Object>> getFloorComments(
            @RequestParam String parentCommentId,
            @RequestParam String id,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) Integer limit) {
        
        JsonNode result = neteaseApiService.getFloorComments(parentCommentId, id, type, limit);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取楼层评论失败", null));
    }
    
    /**
     * 给评论点赞
     * POST /api/netease/comment/like
     */
    @PostMapping("/comment/like")
    public ResponseEntity<Map<String, Object>> likeComment(
            @RequestParam String id,
            @RequestParam String cid,
            @RequestParam Integer t,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) String cookie) {
        
        System.out.println("点赞请求 - id: " + id + ", cid: " + cid + ", t: " + t + ", type: " + type);
        System.out.println("点赞请求 - cookie: " + (cookie != null ? cookie.substring(0, Math.min(50, cookie.length())) + "..." : "null"));
        System.out.println("点赞请求 - cookie长度: " + (cookie != null ? cookie.length() : 0));
        
        JsonNode result = neteaseApiService.likeComment(id, cid, t, type, cookie);
        if (result != null) {
            int code = result.has("code") ? result.get("code").asInt() : 200;
            String message = result.has("message") ? result.get("message").asText() : "success";
            
            System.out.println("点赞响应 - code: " + code + ", message: " + message);
            
            if (code == 200) {
                return ResponseEntity.ok(buildResponse(200, "success", result));
            } else {
                return ResponseEntity.ok(buildResponse(code, message, result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "点赞失败", null));
    }
    
    /**
     * 抱一抱评论
     * POST /api/netease/hug/comment
     */
    @PostMapping("/hug/comment")
    public ResponseEntity<Map<String, Object>> hugComment(
            @RequestParam String uid,
            @RequestParam String cid,
            @RequestParam String sid,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result = neteaseApiService.hugComment(uid, cid, sid, cookie);
        if (result != null) {
            int code = result.has("code") ? result.get("code").asInt() : 200;
            String message = result.has("message") ? result.get("message").asText() : "success";
            
            if (code == 200) {
                return ResponseEntity.ok(buildResponse(200, "success", result));
            } else {
                return ResponseEntity.ok(buildResponse(code, message, result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "抱一抱失败", null));
    }
    
    /**
     * 获取评论抱一抱列表
     * GET /api/netease/comment/hug/list
     */
    @GetMapping("/comment/hug/list")
    public ResponseEntity<Map<String, Object>> getHugCommentList(
            @RequestParam String uid,
            @RequestParam String cid,
            @RequestParam String sid,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer pageSize,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result = neteaseApiService.getHugCommentList(uid, cid, sid, page, pageSize, cookie);
        if (result != null) {
            int code = result.has("code") ? result.get("code").asInt() : 200;
            String message = result.has("message") ? result.get("message").asText() : "success";
            
            if (code == 200) {
                return ResponseEntity.ok(buildResponse(200, "success", result));
            } else {
                return ResponseEntity.ok(buildResponse(code, message, result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "获取抱一抱列表失败", null));
    }
    
    /**
     * 发送/删除评论
     * POST /api/netease/comment
     */
    @PostMapping("/comment")
    public ResponseEntity<Map<String, Object>> comment(
            @RequestParam Integer t,
            @RequestParam Integer type,
            @RequestParam(required = false) String id,
            @RequestParam String content,
            @RequestParam(required = false) String commentId,
            @RequestParam(required = false) String threadId,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result;
        if (t == 0) {
            result = neteaseApiService.deleteComment(type, id, content, commentId, threadId, cookie);
        } else {
            result = neteaseApiService.sendComment(t, type, id, content, commentId, threadId, cookie);
        }
        
        if (result != null) {
            int code = result.has("code") ? result.get("code").asInt() : 200;
            String message = result.has("message") ? result.get("message").asText() : "success";
            
            if (code == 200) {
                return ResponseEntity.ok(buildResponse(200, "success", result));
            } else {
                return ResponseEntity.ok(buildResponse(code, message, result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "评论操作失败", null));
    }
    
    /**
     * 检查音乐是否可用
     * GET /api/netease/check/music
     */
    @GetMapping("/check/music")
    public ResponseEntity<Map<String, Object>> checkMusic(@RequestParam String id) {
        JsonNode result = neteaseApiService.checkMusic(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "检查音乐失败", null));
    }
    
    /**
     * 获取用户歌单
     * GET /api/netease/user/playlist
     */
    @GetMapping("/user/playlist")
    public ResponseEntity<Map<String, Object>> getUserPlaylists(
            @RequestParam String uid,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getUserPlaylists(uid, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取用户歌单失败", null));
    }
    
    /**
     * 获取用户听歌排行
     * GET /api/netease/user/record
     */
    @GetMapping("/user/record")
    public ResponseEntity<Map<String, Object>> getUserRecord(
            @RequestParam String uid,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        
        JsonNode result = neteaseApiService.getUserRecord(uid, type, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取听歌排行失败", null));
    }
    
    /**
     * 获取用户听歌足迹
     * GET /api/netease/listen/data/total
     */
    @GetMapping("/listen/data/total")
    public ResponseEntity<Map<String, Object>> getListenDataTotal() {
        JsonNode result = neteaseApiService.getListenDataTotal();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取听歌足迹失败", null));
    }
    
    /**
     * 获取年度听歌报告
     * GET /api/netease/summary/annual
     */
    @GetMapping("/summary/annual")
    public ResponseEntity<Map<String, Object>> getAnnualSummary(@RequestParam(required = false) Integer year) {
        JsonNode result = neteaseApiService.getAnnualSummary(year);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取年度报告失败", null));
    }
    
    /**
     * 健康检查
     * GET /api/netease/health
     */
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> healthCheck() {
        JsonNode result = neteaseApiService.getHotSearchWithCache();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "服务正常", null));
        }
        return ResponseEntity.ok(buildResponse(500, "服务异常", null));
    }
    
    // ==================== 登录注册相关接口 ====================
    
    /**
     * 手机登录
     * POST /api/netease/login/cellphone
     */
    @PostMapping("/login/cellphone")
    public ResponseEntity<Map<String, Object>> loginByPhone(
            @RequestParam String phone,
            @RequestParam(required = false) String password,
            @RequestParam(required = false) String captcha,
            @RequestParam(required = false) String countrycode,
            @RequestParam(required = false) String md5_password) {

        JsonNode result = neteaseApiService.loginByPhone(phone, password, captcha, countrycode, md5_password);
        if (result != null) {
            // 检查API返回的状态码
            int apiCode = result.has("code") ? result.get("code").asInt() : 500;
            if (apiCode == 200) {
                // 【VIP Cookie管理】保存 Cookie 到 Redis
                if (result.has("cookie")) {
                    String cookie = result.get("cookie").asText();
                    String userInfo = result.has("profile") ? result.get("profile").toString() : null;
                    cookieManagerService.saveVipCookie(cookie, userInfo);
                    System.out.println("[Login] VIP Cookie 已保存到 Redis");
                }
                // 保存用户信息到数据库
                saveUserToDatabase(result, phone, null);
                return ResponseEntity.ok(buildLoginResponse(result));
            } else {
                return ResponseEntity.ok(buildLoginResponse(result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "手机登录失败", null));
    }
    
    /**
     * 邮箱登录
     * POST /api/netease/login
     */
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> loginByEmail(
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam(required = false) String md5_password) {

        System.out.println("=== 邮箱登录请求 ===");
        System.out.println("邮箱: " + email);
        System.out.println("密码长度: " + (password != null ? password.length() : 0));
        System.out.println("MD5密码: " + (md5_password != null ? "已提供" : "未提供"));

        JsonNode result = neteaseApiService.loginByEmail(email, password, md5_password);

        System.out.println("API返回结果: " + (result != null ? result.toString() : "null"));

        if (result != null) {
            // 检查API返回的状态码
            int apiCode = result.has("code") ? result.get("code").asInt() : 500;
            System.out.println("API状态码: " + apiCode);

            if (apiCode == 200) {
                System.out.println("登录成功");
                // 【VIP Cookie管理】保存 Cookie 到 Redis
                if (result.has("cookie")) {
                    String cookie = result.get("cookie").asText();
                    String userInfo = result.has("profile") ? result.get("profile").toString() : null;
                    cookieManagerService.saveVipCookie(cookie, userInfo);
                    System.out.println("[Login] VIP Cookie 已保存到 Redis");
                }
                // 保存用户信息到数据库
                saveUserToDatabase(result, null, email);
                return ResponseEntity.ok(buildLoginResponse(result));
            } else {
                String errorMessage = result.has("message") ? result.get("message").asText() :
                                       result.has("msg") ? result.get("msg").asText() : "登录失败";
                System.out.println("登录失败: " + errorMessage);
                return ResponseEntity.ok(buildLoginResponse(result));
            }
        }
        System.out.println("API调用失败");
        return ResponseEntity.ok(buildResponse(500, "邮箱登录失败", null));
    }
    
    /**
     * 获取二维码key
     * GET /api/netease/login/qr/key
     */
    @GetMapping("/login/qr/key")
    public ResponseEntity<Map<String, Object>> getQRCodeKey() {
        JsonNode result = neteaseApiService.getQRCodeKey();
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取二维码key失败", null));
    }

    /**
     * 生成二维码
     * GET /api/netease/login/qr/create
     */
    @GetMapping("/login/qr/create")
    public ResponseEntity<Map<String, Object>> createQRCode(@RequestParam String key, @RequestParam(required = false) Boolean qrimg) {
        JsonNode result = neteaseApiService.createQRCode(key, qrimg);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "生成二维码失败", null));
    }
    
    /**
     * 检查二维码状态
     * GET /api/netease/login/qr/check
     */
    @GetMapping("/login/qr/check")
    public ResponseEntity<Map<String, Object>> checkQRCodeStatus(@RequestParam String key) {
        System.out.println("=== 检查二维码状态 ===");
        System.out.println("请求参数 key: " + key);
        
        JsonNode result = neteaseApiService.checkQRCodeStatus(key);
        System.out.println("网易云API返回结果: " + result);
        
        if (result != null) {
            if (result.has("code")) {
                int code = result.get("code").asInt();
                System.out.println("二维码状态码: " + code);
                System.out.println("状态说明: " + getQRCodeStatusDescription(code));
                
                if (code == 803) {
                    String cookie = null;
                    if (result.has("cookie")) {
                        cookie = result.get("cookie").asText();
                    }
                    
                    if (cookie != null && !cookie.isEmpty()) {
                        String userId = extractUserIdFromCookie(cookie);
                        if (userId != null) {
                            neteaseApiService.saveUserCookie(userId, cookie);
                            System.out.println(">>> [Redis] 登录成功，Cookie已保存: userId=" + userId);
                        }
                    }
                }
            }
            
            Map<String, Object> response = buildLoginResponse(result);
            System.out.println("返回给前端的数据: " + response);
            System.out.println("=== 二维码状态检查完成 ===");
            
            return ResponseEntity.ok(response);
        }
        System.out.println("✗ 检查二维码状态失败: result为null");
        return ResponseEntity.ok(buildResponse(500, "检查二维码状态失败", null));
    }
    
    private String extractUserIdFromCookie(String cookie) {
        if (cookie == null) return null;
        String[] parts = cookie.split(";");
        for (String part : parts) {
            part = part.trim();
            if (part.startsWith("MUSIC_U=")) {
                try {
                    String musicU = part.substring(8);
                    String decoded = new String(java.util.Base64.getDecoder().decode(musicU.split("\\.")[0]));
                    com.fasterxml.jackson.databind.JsonNode node = new com.fasterxml.jackson.databind.ObjectMapper().readTree(decoded);
                    if (node.has("userId")) {
                        return node.get("userId").asText();
                    }
                } catch (Exception e) {
                    System.err.println("解析userId失败: " + e.getMessage());
                }
            }
        }
        return null;
    }
    
    private String getQRCodeStatusDescription(int code) {
        switch (code) {
            case 800: return "二维码已过期";
            case 801: return "等待扫码";
            case 802: return "扫码成功，等待确认";
            case 803: return "登录成功";
            default: return "未知状态";
        }
    }
    
    /**
     * 游客登录
     * GET /api/netease/register/anonimous
     */
    @GetMapping("/register/anonimous")
    public ResponseEntity<Map<String, Object>> guestLogin() {
        JsonNode result = neteaseApiService.guestLogin();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "游客登录成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "游客登录失败", null));
    }
    
    /**
     * 刷新登录状态
     * GET /api/netease/login/refresh
     */
    @GetMapping("/login/refresh")
    public ResponseEntity<Map<String, Object>> refreshLogin() {
        JsonNode result = neteaseApiService.refreshLogin();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "刷新成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "刷新失败", null));
    }
    
    /**
     * 发送验证码
     * POST /api/netease/captcha/sent
     */
    @PostMapping("/captcha/sent")
    public ResponseEntity<Map<String, Object>> sendCaptcha(
            @RequestParam String phone,
            @RequestParam(required = false) String ctcode) {
        JsonNode result = neteaseApiService.sendCaptcha(phone, ctcode);
        
        if (result != null) {
            // 检查网易云音乐API是否返回了错误
            if (result.has("code") && result.get("code").asInt() != 200) {
                String errorMessage = result.has("message") ? result.get("message").asText() : result.has("msg") ? result.get("msg").asText() : "验证码发送失败";
                return ResponseEntity.ok(buildResponse(500, errorMessage, null));
            }
            return ResponseEntity.ok(buildResponse(200, "验证码发送成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "验证码发送失败", null));
    }
    
    /**
     * 验证验证码
     * POST /api/netease/captcha/verify
     */
    @PostMapping("/captcha/verify")
    public ResponseEntity<Map<String, Object>> verifyCaptcha(
            @RequestParam String phone,
            @RequestParam String captcha,
            @RequestParam(required = false) String ctcode) {
        
        JsonNode result = neteaseApiService.verifyCaptcha(phone, captcha, ctcode);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "验证码验证成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "验证码验证失败", null));
    }
    
    /**
     * 手机注册
     * POST /api/netease/register/cellphone
     */
    @PostMapping("/register/cellphone")
    public ResponseEntity<Map<String, Object>> registerByPhone(
            @RequestParam String phone,
            @RequestParam String password,
            @RequestParam String captcha,
            @RequestParam String nickname,
            @RequestParam(required = false) String countrycode) {
        
        JsonNode result = neteaseApiService.registerByPhone(phone, password, captcha, nickname, countrycode);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "注册成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "手机注册失败", null));
    }
    
    /**
     * 邮箱注册
     * POST /api/netease/register
     */
    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> registerByEmail(
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam String nickname) {
        
        System.out.println("=== 邮箱注册请求 ===");
        System.out.println("邮箱: " + email);
        System.out.println("密码长度: " + (password != null ? password.length() : 0));
        System.out.println("昵称: " + nickname);
        
        JsonNode result = neteaseApiService.registerByEmail(email, password, nickname);
        
        System.out.println("API返回结果: " + (result != null ? result.toString() : "null"));
        
        if (result != null) {
            // 检查网易云音乐API是否返回了错误
            if (result.has("code") && result.get("code").asInt() != 200) {
                String errorMessage = result.has("message") ? result.get("message").asText() : 
                                   result.has("msg") ? result.get("msg").asText() : "注册失败";
                System.out.println("注册失败: " + errorMessage);
                return ResponseEntity.ok(buildResponse(500, errorMessage, null));
            }
            System.out.println("注册成功");
            return ResponseEntity.ok(buildResponse(200, "注册成功", result));
        }
        System.out.println("API调用失败");
        return ResponseEntity.ok(buildResponse(500, "邮箱注册失败", null));
    }
    
    /**
     * 检测手机号是否已注册
     * GET /api/netease/cellphone/existence/check
     */
    @GetMapping("/cellphone/existence/check")
    public ResponseEntity<Map<String, Object>> checkPhoneExistence(
            @RequestParam String phone,
            @RequestParam(required = false) String countrycode) {
        
        JsonNode result = neteaseApiService.checkPhoneExistence(phone, countrycode);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "检测手机号失败", null));
    }
    
    /**
     * 初始化昵称
     * GET /api/netease/activate/init/profile
     */
    @GetMapping("/activate/init/profile")
    public ResponseEntity<Map<String, Object>> initProfile(@RequestParam String nickname) {
        JsonNode result = neteaseApiService.initProfile(nickname);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "昵称初始化成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "昵称初始化失败", null));
    }
    
    /**
     * 检测昵称是否重复
     * GET /api/netease/nickname/check
     */
    @GetMapping("/nickname/check")
    public ResponseEntity<Map<String, Object>> checkNickname(@RequestParam String nickname) {
        JsonNode result = neteaseApiService.checkNickname(nickname);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "检测昵称失败", null));
    }
    
    /**
     * 更换绑定手机
     * POST /api/netease/rebind
     */
    @PostMapping("/rebind")
    public ResponseEntity<Map<String, Object>> rebindPhone(
            @RequestParam String phone,
            @RequestParam String oldcaptcha,
            @RequestParam String captcha,
            @RequestParam(required = false) String ctcode) {
        
        JsonNode result = neteaseApiService.rebindPhone(phone, oldcaptcha, captcha, ctcode);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更换绑定成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更换绑定失败", null));
    }
    
    /**
     * 退出登录
     * GET /api/netease/logout
     */
    @GetMapping("/logout")
    public ResponseEntity<Map<String, Object>> logout(
            @RequestParam(required = false) String userId) {
        
        if (userId != null && !userId.isEmpty()) {
            neteaseApiService.deleteUserCookie(userId);
            System.out.println(">>> [Redis] 用户Cookie已删除: userId=" + userId);
        }
        
        JsonNode result = neteaseApiService.logout();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "退出成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "退出失败", null));
    }
    
    /**
     * 更新用户信息
     * POST /api/netease/user/update
     */
    @PostMapping("/user/update")
    public ResponseEntity<Map<String, Object>> updateUserInfo(
            @RequestParam(required = false) String gender,
            @RequestParam(required = false) String birthday,
            @RequestParam(required = false) String nickname,
            @RequestParam(required = false) String province,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String signature,
            @RequestParam(required = false) String cookie) {
        
        System.out.println("=== 更新用户信息请求 ===");
        System.out.println("性别: " + gender);
        System.out.println("生日: " + birthday);
        System.out.println("昵称: " + nickname);
        System.out.println("省份: " + province);
        System.out.println("城市: " + city);
        System.out.println("签名: " + signature);
        System.out.println("Cookie: " + (cookie != null ? cookie.substring(0, Math.min(50, cookie.length())) : "null"));
        
        JsonNode result = neteaseApiService.updateUserInfo(gender, birthday, nickname, province, city, signature, cookie);
        
        System.out.println("API返回结果: " + (result != null ? result.toString() : "null"));
        
        if (result != null) {
            // 检查API返回的状态码
            int apiCode = result.has("code") ? result.get("code").asInt() : 500;
            System.out.println("API状态码: " + apiCode);
            
            if (apiCode == 200) {
                System.out.println("更新成功");
                return ResponseEntity.ok(buildResponse(200, "更新成功", result));
            } else {
                String errorMessage = result.has("message") ? result.get("message").asText() : 
                                       result.has("msg") ? result.get("msg").asText() : "更新失败";
                System.out.println("更新失败: " + errorMessage);
                return ResponseEntity.ok(buildResponse(500, errorMessage, null));
            }
        }
        System.out.println("API调用失败");
        return ResponseEntity.ok(buildResponse(500, "更新用户信息失败", null));
    }
    
    /**
     * 上传头像
     * POST /api/netease/avatar/upload
     */
    @PostMapping("/avatar/upload")
    public ResponseEntity<Map<String, Object>> uploadAvatar(
            @RequestParam(required = false) String imgSize,
            @RequestParam(required = false) String imgX,
            @RequestParam(required = false) String imgY,
            @RequestParam("imgFile") MultipartFile imgFile,
            @RequestParam(required = false) String cookie) {
        
        System.out.println("=== 上传头像请求 ===");
        System.out.println("图片尺寸: " + imgSize);
        System.out.println("水平偏移: " + imgX);
        System.out.println("垂直偏移: " + imgY);
        System.out.println("文件名: " + (imgFile != null ? imgFile.getOriginalFilename() : "null"));
        System.out.println("文件大小: " + (imgFile != null ? imgFile.getSize() : 0));
        System.out.println("Cookie: " + (cookie != null ? cookie.substring(0, Math.min(50, cookie.length())) : "null"));
        
        JsonNode result = neteaseApiService.uploadAvatar(imgSize, imgX, imgY, imgFile, cookie);
        
        System.out.println("API返回结果: " + (result != null ? result.toString() : "null"));
        
        if (result != null) {
            // 检查API返回的状态码
            int apiCode = result.has("code") ? result.get("code").asInt() : 500;
            System.out.println("API状态码: " + apiCode);
            
            if (apiCode == 200) {
                System.out.println("上传成功");
                return ResponseEntity.ok(buildResponse(200, "上传成功", result));
            } else {
                String errorMessage = result.has("message") ? result.get("message").asText() : 
                                       result.has("msg") ? result.get("msg").asText() : "上传失败";
                System.out.println("上传失败: " + errorMessage);
                return ResponseEntity.ok(buildResponse(500, errorMessage, null));
            }
        }
        System.out.println("API调用失败");
        return ResponseEntity.ok(buildResponse(500, "上传头像失败", null));
    }
    
    /**
     * 获取登录状态
     * GET /api/netease/login/status
     */
    @GetMapping("/login/status")
    public ResponseEntity<Map<String, Object>> getLoginStatus(
            @RequestParam(required = false) String cookie,
            @RequestParam(required = false) String userId) {
        
        String finalCookie = cookie;
        
        if ((finalCookie == null || finalCookie.isEmpty()) && userId != null && !userId.isEmpty()) {
            finalCookie = neteaseApiService.getUserCookie(userId);
            if (finalCookie != null) {
                System.out.println(">>> [Redis] 从Redis恢复Cookie: userId=" + userId);
            }
        }
        
        JsonNode result = neteaseApiService.getLoginStatus(finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取登录状态失败", null));
    }

    /**
     * 获取用户详情
     * GET /api/netease/user/detail
     */
    @GetMapping("/user/detail")
    public ResponseEntity<Map<String, Object>> getUserDetail(
            @RequestParam String uid,
            @RequestParam(required = false) String cookie) {
        System.out.println("=== getUserDetail 开始 ===");
        System.out.println("请求参数 uid: " + uid);
        System.out.println("请求参数 cookie: " + (cookie != null ? cookie.substring(0, Math.min(50, cookie.length())) + "..." : "null"));
        
        JsonNode result = neteaseApiService.getUserDetail(uid, cookie);
        
        System.out.println("网易云API返回结果: " + result);
        
        if (result != null) {
            System.out.println("✓ 成功获取用户详情");
            System.out.println("=== getUserDetail 完成 ===");
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        System.out.println("✗ 获取用户详情失败: result为null");
        System.out.println("=== getUserDetail 完成 ===");
        return ResponseEntity.ok(buildResponse(500, "获取用户详情失败", null));
    }

    /**
     * 获取账号信息
     * GET /api/netease/user/account
     */
    @GetMapping("/user/account")
    public ResponseEntity<Map<String, Object>> getUserAccount() {
        JsonNode result = neteaseApiService.getUserAccount();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取账号信息失败", null));
    }

    /**
     * 获取用户信息统计
     * GET /api/netease/user/subcount
     */
    @GetMapping("/user/subcount")
    public ResponseEntity<Map<String, Object>> getUserSubcount() {
        JsonNode result = neteaseApiService.getUserSubcount();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取用户统计信息失败", null));
    }

    /**
     * 获取用户等级信息
     * GET /api/netease/user/level
     */
    @GetMapping("/user/level")
    public ResponseEntity<Map<String, Object>> getUserLevel() {
        JsonNode result = neteaseApiService.getUserLevel();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取用户等级信息失败", null));
    }

    /**
     * 获取用户动态
     * GET /api/netease/user/event
     */
    @GetMapping("/user/event")
    public ResponseEntity<Map<String, Object>> getUserEvents(
            @RequestParam String uid,
            @RequestParam(required = false, defaultValue = "30") Integer limit,
            @RequestParam(required = false, defaultValue = "0") Integer offset) {
        JsonNode result = neteaseApiService.getUserEvents(uid, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取用户动态失败", null));
    }

    /**
     * 从 Redis 获取用户主题
     * GET /api/netease/user/theme
     * Key: user:dressing:{userId}, Field: theme
     */
    @GetMapping("/user/theme")
    public ResponseEntity<Map<String, Object>> getUserTheme(@RequestParam String uid) {
        try {
            String key = "user:dressing:" + uid;
            Object themeObj = redisTemplate.opsForHash().get(key, "theme");
            String theme = themeObj != null ? themeObj.toString() : "default";

            System.out.println(">>> [主题] 从 Redis 获取用户主题, uid=" + uid + ", theme=" + theme);

            return ResponseEntity.ok(buildResponse(200, "success", theme));
        } catch (Exception e) {
            System.err.println(">>> [主题] 从 Redis 获取主题失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(200, "success", "default"));
        }
    }

    /**
     * 从 Redis 获取用户完整装扮
     * GET /api/netease/user/dressing
     * Key: user:dressing:{userId}
     */
    @GetMapping("/user/dressing")
    public ResponseEntity<Map<String, Object>> getUserDressing(@RequestParam String uid) {
        try {
            String key = "user:dressing:" + uid;
            Map<Object, Object> dressingMap = redisTemplate.opsForHash().entries(key);

            Map<String, Object> result = new HashMap<>();
            for (Map.Entry<Object, Object> entry : dressingMap.entrySet()) {
                result.put(entry.getKey().toString(), entry.getValue());
            }

            // 如果没有数据，返回默认值
            if (result.isEmpty()) {
                result.put("theme", "default");
                result.put("frame", "none");
                result.put("background", "");
            }

            // 兼容处理：如果 background 为空，尝试其他可能的 field 名称
            if (!result.containsKey("background") || result.get("background") == null || result.get("background").toString().trim().isEmpty()) {
                String[] possibleBgFields = {"customBackground", "bg", "backgroundUrl", "backgroundImage", "wallpaper"};
                for (String field : possibleBgFields) {
                    if (result.containsKey(field) && result.get(field) != null) {
                        result.put("background", result.get(field));
                        break;
                    }
                }
            }

            System.out.println(">>> [装扮] 从 Redis 获取用户装扮, uid=" + uid + ", data=" + result);

            return ResponseEntity.ok(buildResponse(200, "success", result));
        } catch (Exception e) {
            System.err.println(">>> [装扮] 从 Redis 获取装扮失败: " + e.getMessage());
            Map<String, Object> defaultResult = new HashMap<>();
            defaultResult.put("theme", "default");
            defaultResult.put("frame", "none");
            defaultResult.put("background", "");
            return ResponseEntity.ok(buildResponse(200, "success", defaultResult));
        }
    }

    /**
     * 从 Redis 获取用户背景图片
     * GET /api/netease/user/background
     * Key: user:dressing:{userId}, Field: background / bg / backgroundUrl
     */
    @GetMapping("/user/background")
    public ResponseEntity<Map<String, Object>> getUserBackground(@RequestParam String uid) {
        try {
            String key = "user:dressing:" + uid;

            // 尝试多个可能的 field 名称（兼容 PC-B 的不同实现）
            String background = "";
            String[] possibleFields = {"background", "customBackground", "bg", "backgroundUrl", "backgroundImage", "wallpaper"};

            for (String field : possibleFields) {
                Object bgObj = redisTemplate.opsForHash().get(key, field);
                if (bgObj != null && !bgObj.toString().trim().isEmpty()) {
                    background = bgObj.toString();
                    System.out.println(">>> [背景] 从 Redis 获取用户背景, uid=" + uid + ", field=" + field + ", background=" + background);
                    break;
                }
            }

            if (background.isEmpty()) {
                System.out.println(">>> [背景] Redis 中没有找到用户背景, uid=" + uid);
            }

            return ResponseEntity.ok(buildResponse(200, "success", background));
        } catch (Exception e) {
            System.err.println(">>> [背景] 从 Redis 获取背景失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(200, "success", ""));
        }
    }

    /**
     * 保存用户背景图片到 Redis
     * POST /api/netease/user/background
     * Key: user:dressing:{userId}, Field: background
     */
    @PostMapping("/user/background")
    public ResponseEntity<Map<String, Object>> saveUserBackground(
            @RequestParam String uid,
            @RequestParam String backgroundUrl) {
        try {
            String key = "user:dressing:" + uid;
            redisTemplate.opsForHash().put(key, "background", backgroundUrl);

            System.out.println(">>> [背景] 保存用户背景到 Redis, uid=" + uid + ", background=" + backgroundUrl);

            return ResponseEntity.ok(buildResponse(200, "success", "背景保存成功"));
        } catch (Exception e) {
            System.err.println(">>> [背景] 保存背景到 Redis 失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "error", "保存失败: " + e.getMessage()));
        }
    }

    /**
     * 获取私信和通知数量
     * GET /api/netease/pl/count
     */
    @GetMapping("/pl/count")
    public ResponseEntity<Map<String, Object>> getPrivateLetterCount() {
        JsonNode result = neteaseApiService.getPrivateLetterCount();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取私信数量失败", null));
    }
    
    /**
     * 保存用户信息到数据库
     */
    private void saveUserToDatabase(JsonNode result, String phone, String email) {
        try {
            System.out.println("=== 保存用户信息到数据库 ===");
            System.out.println("原始响应: " + result.toString());
            
            // 提取用户信息
            Long userId = null;
            String nickname = null;
            String avatarUrl = null;
            
            // 检查是否是匿名用户 - 针对邮箱登录的特殊处理
            boolean isAnonymous = false;
            
            // 情况1: 检查邮箱登录的匿名用户（数据在result.data中）
            if (result.has("data")) {
                JsonNode data = result.get("data");
                if (data.has("profile") && data.get("profile").has("anonimousUser")) {
                    isAnonymous = data.get("profile").get("anonimousUser").asBoolean();
                    System.out.println("检测到邮箱登录匿名用户: " + isAnonymous);
                }
            }
            
            // 情况2: 检查手机登录的匿名用户（数据直接在result中）
            if (!isAnonymous && result.has("profile") && result.get("profile").has("anonimousUser")) {
                isAnonymous = result.get("profile").get("anonimousUser").asBoolean();
                System.out.println("检测到手机登录匿名用户: " + isAnonymous);
            }
            
            if (isAnonymous) {
                System.out.println("⚠ 检测到匿名用户，跳过保存到数据库");
                return;
            }
            
            // 尝试从不同的路径提取用户信息
            // 情况1: 直接从result中提取（手机号登录）
            if (result.has("account")) {
                JsonNode account = result.get("account");
                if (account.has("id")) {
                    userId = account.get("id").asLong();
                    System.out.println("从account获取用户ID: " + userId);
                }
            }
            
            if (result.has("profile")) {
                JsonNode profile = result.get("profile");
                if (profile.has("nickname")) {
                    nickname = profile.get("nickname").asText();
                    System.out.println("从profile获取昵称: " + nickname);
                }
                if (profile.has("avatarUrl")) {
                    avatarUrl = profile.get("avatarUrl").asText();
                    System.out.println("从profile获取头像: " + avatarUrl);
                }
                if (userId == null && profile.has("userId")) {
                    userId = profile.get("userId").asLong();
                    System.out.println("从profile获取用户ID: " + userId);
                }
            }
            
            // 情况2: 从result.data中提取（邮箱登录）
            if (result.has("data")) {
                JsonNode data = result.get("data");
                if (data.has("account")) {
                    JsonNode account = data.get("account");
                    if (account.has("id") && userId == null) {
                        userId = account.get("id").asLong();
                        System.out.println("从data.account获取用户ID: " + userId);
                    }
                }
                if (data.has("profile")) {
                    JsonNode profile = data.get("profile");
                    if (profile.has("nickname") && nickname == null) {
                        nickname = profile.get("nickname").asText();
                        System.out.println("从data.profile获取昵称: " + nickname);
                    }
                    if (profile.has("avatarUrl") && avatarUrl == null) {
                        avatarUrl = profile.get("avatarUrl").asText();
                        System.out.println("从data.profile获取头像: " + avatarUrl);
                    }
                    if (userId == null && profile.has("userId")) {
                        userId = profile.get("userId").asLong();
                        System.out.println("从data.profile获取用户ID: " + userId);
                    }
                }
            }
            
            // 如果成功提取到用户信息，保存到数据库
            if (userId != null && nickname != null) {
                System.out.println("✓ 成功提取用户信息，保存到数据库");
                System.out.println("  用户ID: " + userId);
                System.out.println("  昵称: " + nickname);
                System.out.println("  邮箱: " + email);
                System.out.println("  手机号: " + phone);
                userService.registerOrUpdateFromNetease(userId, nickname, avatarUrl, phone, email);
            } else {
                System.out.println("✗ 无法提取完整的用户信息");
                System.out.println("  响应结构: " + result.toString());
                System.out.println("  userId: " + userId);
                System.out.println("  nickname: " + nickname);
            }
        } catch (Exception e) {
            System.out.println("✗ 保存用户信息到数据库失败: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * 新建歌单
     * POST /api/netease/playlist/create
     */
    @Autowired
    private PlaylistService playlistService;
    
    @PostMapping("/playlist/create")
    public ResponseEntity<Map<String, Object>> createPlaylist(
            @RequestParam String name,
            @RequestParam(required = false) String privacy,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) Long userId) {
        
        try {
            System.out.println("=== 创建歌单 ===");
            System.out.println("name: " + name);
            System.out.println("privacy: " + privacy);
            System.out.println("type: " + type);
            System.out.println("userId: " + userId);
            
            if (userId == null) {
                return ResponseEntity.ok(buildResponse(400, "请先登录", null));
            }
            
            Integer privacyValue = null;
            if (privacy != null) {
                privacyValue = Integer.parseInt(privacy);
            }
            
            Playlist playlist = playlistService.createPlaylist(userId, name, null, null, privacyValue);
            
            if (playlist != null) {
                return ResponseEntity.ok(buildResponse(200, "创建歌单成功", playlist));
            }
            
            return ResponseEntity.ok(buildResponse(500, "创建歌单失败", null));
        } catch (Exception e) {
            System.out.println("创建歌单异常");
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "创建歌单失败", null));
        }
    }
    
    /**
     * 删除歌单
     * POST /api/netease/playlist/delete
     */
    @PostMapping("/playlist/delete")
    public ResponseEntity<Map<String, Object>> deletePlaylist(@RequestParam String id) {
        JsonNode result = neteaseApiService.deletePlaylist(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "删除歌单成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "删除歌单失败", null));
    }
    
    /**
     * 添加/删除歌曲到歌单
     * POST /api/netease/playlist/tracks
     */
    @PostMapping("/playlist/tracks")
    public ResponseEntity<Map<String, Object>> updatePlaylistTracks(
            @RequestParam String op,
            @RequestParam String pid,
            @RequestParam String tracks,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result = neteaseApiService.updatePlaylistTracks(op, pid, tracks, cookie);
        if (result != null) {
            String message = "add".equals(op) ? "添加歌曲成功" : "删除歌曲成功";
            return ResponseEntity.ok(buildResponse(200, message, result));
        }
        return ResponseEntity.ok(buildResponse(500, "操作失败", null));
    }
    
    /**
     * 收藏/取消收藏歌单
     * POST /api/netease/playlist/subscribe
     */
    @PostMapping("/playlist/subscribe")
    public ResponseEntity<Map<String, Object>> subscribePlaylist(
            @RequestParam String t,
            @RequestParam String id,
            @RequestParam(required = false) String cookie) {
        
        JsonNode result = neteaseApiService.subscribePlaylist(t, id, cookie);
        if (result != null && result.has("code")) {
            int code = result.get("code").asInt();
            if (code == 200) {
                String message = "1".equals(t) ? "收藏歌单成功" : "取消收藏成功";
                return ResponseEntity.ok(buildResponse(200, message, result));
            } else {
                String errorMsg = result.has("message") ? result.get("message").asText() : "操作失败";
                return ResponseEntity.ok(buildResponse(code, errorMsg, result));
            }
        }
        return ResponseEntity.ok(buildResponse(500, "操作失败", null));
    }
    
    /**
     * 获取歌单收藏者
     * GET /api/netease/playlist/subscribers
     */
    @GetMapping("/playlist/subscribers")
    public ResponseEntity<Map<String, Object>> getPlaylistSubscribers(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getPlaylistSubscribers(id, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌单收藏者失败", null));
    }
    
    /**
     * 获取专辑收藏者
     * GET /api/netease/album/subscribers
     */
    @GetMapping("/album/subscribers")
    public ResponseEntity<Map<String, Object>> getAlbumSubscribers(
            @RequestParam String id,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Integer offset) {
        
        JsonNode result = neteaseApiService.getAlbumSubscribers(id, limit, offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取专辑收藏者失败", null));
    }
    
    /**
     * 对歌单添加或删除歌曲
     * POST /api/netease/playlist/tracks
     */
    /**
     * 收藏视频到视频歌单
     * POST /api/netease/playlist/track/add
     */
    @PostMapping("/playlist/track/add")
    public ResponseEntity<Map<String, Object>> addVideoToPlaylist(
            @RequestParam String pid,
            @RequestParam String ids) {
        
        JsonNode result = neteaseApiService.addVideoToPlaylist(pid, ids);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "收藏视频成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "收藏视频失败", null));
    }
    
    /**
     * 删除视频歌单里的视频
     * POST /api/netease/playlist/track/delete
     */
    @PostMapping("/playlist/track/delete")
    public ResponseEntity<Map<String, Object>> deleteVideoFromPlaylist(
            @RequestParam String pid,
            @RequestParam String ids) {
        
        JsonNode result = neteaseApiService.deleteVideoFromPlaylist(pid, ids);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "删除视频成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "删除视频失败", null));
    }
    
    /**
     * 获取最近播放的视频
     * GET /api/netease/playlist/video/recent
     */
    @GetMapping("/playlist/video/recent")
    public ResponseEntity<Map<String, Object>> getRecentVideos() {
        JsonNode result = neteaseApiService.getRecentVideos();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放视频失败", null));
    }
    
    /**
     * 更新歌单
     * POST /api/netease/playlist/update
     */
    @PostMapping("/playlist/update")
    public ResponseEntity<Map<String, Object>> updatePlaylist(
            @RequestParam String id,
            @RequestParam(required = false) String name,
            @RequestParam(required = false) String desc,
            @RequestParam(required = false) String tags) {
        
        JsonNode result = neteaseApiService.updatePlaylist(id, name, desc, tags);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更新歌单成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更新歌单失败", null));
    }
    
    /**
     * 更新歌单描述
     * POST /api/netease/playlist/desc/update
     */
    @PostMapping("/playlist/desc/update")
    public ResponseEntity<Map<String, Object>> updatePlaylistDesc(
            @RequestParam String id,
            @RequestParam String desc) {
        
        JsonNode result = neteaseApiService.updatePlaylistDesc(id, desc);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更新歌单描述成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更新歌单描述失败", null));
    }
    
    /**
     * 更新歌单名
     * POST /api/netease/playlist/name/update
     */
    @PostMapping("/playlist/name/update")
    public ResponseEntity<Map<String, Object>> updatePlaylistName(
            @RequestParam String id,
            @RequestParam String name) {
        
        JsonNode result = neteaseApiService.updatePlaylistName(id, name);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更新歌单名成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更新歌单名失败", null));
    }
    
    /**
     * 更新歌单标签
     * POST /api/netease/playlist/tags/update
     */
    @PostMapping("/playlist/tags/update")
    public ResponseEntity<Map<String, Object>> updatePlaylistTags(
            @RequestParam String id,
            @RequestParam String tags) {
        
        JsonNode result = neteaseApiService.updatePlaylistTags(id, tags);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更新歌单标签成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更新歌单标签失败", null));
    }
    
    /**
     * 歌单封面上传
     * POST /api/netease/playlist/cover/update
     */
    @PostMapping("/playlist/cover/update")
    public ResponseEntity<Map<String, Object>> updatePlaylistCover(
            @RequestParam String id,
            @RequestParam(required = false) String imgSize,
            @RequestParam(required = false) String imgX,
            @RequestParam(required = false) String imgY,
            @RequestParam(required = false) MultipartFile imgFile) {
        
        JsonNode result = neteaseApiService.updatePlaylistCover(id, imgSize, imgX, imgY, imgFile);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "更新歌单封面成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "更新歌单封面失败", null));
    }
    
    /**
     * 调整歌单顺序
     * POST /api/netease/playlist/order/update
     */
    @PostMapping("/playlist/order/update")
    public ResponseEntity<Map<String, Object>> updatePlaylistOrder(@RequestParam String ids) {
        JsonNode result = neteaseApiService.updatePlaylistOrder(ids);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "调整歌单顺序成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "调整歌单顺序失败", null));
    }
    
    /**
     * 调整歌曲顺序
     * POST /api/netease/song/order/update
     */
    @PostMapping("/song/order/update")
    public ResponseEntity<Map<String, Object>> updateSongOrder(
            @RequestParam String pid,
            @RequestParam String ids) {
        
        JsonNode result = neteaseApiService.updateSongOrder(pid, ids);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "调整歌曲顺序成功", result));
        }
        return ResponseEntity.ok(buildResponse(500, "调整歌曲顺序失败", null));
    }

    @GetMapping("/record/recent/song")
    public ResponseEntity<Map<String, Object>> getRecentSongs(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/song", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放歌曲失败", null));
    }

    @GetMapping("/record/recent/video")
    public ResponseEntity<Map<String, Object>> getRecentVideos(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/video", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放视频失败", null));
    }

    @GetMapping("/record/recent/voice")
    public ResponseEntity<Map<String, Object>> getRecentVoices(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/voice", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放声音失败", null));
    }

    @GetMapping("/record/recent/playlist")
    public ResponseEntity<Map<String, Object>> getRecentPlaylists(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/playlist", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放歌单失败", null));
    }

    @GetMapping("/record/recent/album")
    public ResponseEntity<Map<String, Object>> getRecentAlbums(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/album", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放专辑失败", null));
    }

    @GetMapping("/record/recent/dj")
    public ResponseEntity<Map<String, Object>> getRecentDjs(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/record/recent/dj", 
            limit != null ? Map.of("limit", limit) : null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取最近播放播客失败", null));
    }

    private String extractCookie(HttpServletRequest request) {
        String cookieHeader = request.getHeader("Cookie");
        if (cookieHeader == null || cookieHeader.isEmpty()) {
            return "";
        }
        
        StringBuilder essentialCookie = new StringBuilder();
        String[] cookieParts = cookieHeader.split(";");
        for (String part : cookieParts) {
            part = part.trim();
            if (part.startsWith("MUSIC_R_T=") || part.startsWith("MUSIC_A_T=") || 
                part.startsWith("MUSIC_U=") || part.startsWith("MUSIC_R_U=") || part.startsWith("__csrf=") ||
                part.startsWith("__remember_me=")) {
                if (essentialCookie.length() > 0) {
                    essentialCookie.append("; ");
                }
                essentialCookie.append(part);
            }
        }
        return essentialCookie.toString();
    }

    @GetMapping("/listen/data/year/report")
    public ResponseEntity<Map<String, Object>> getYearlyListeningReport(
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        System.out.println("[年度听歌足迹] 接收到的cookie长度: " + (finalCookie != null ? finalCookie.length() : 0));
        System.out.println("[年度听歌足迹] cookie内容: " + finalCookie);
        JsonNode result = neteaseApiService.callApiWithCookie("/listen/data/year/report", null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取年度听歌足迹失败", null));
    }

    @GetMapping("/listen/data/today/song")
    public ResponseEntity<Map<String, Object>> getTodayListening(
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        System.out.println("[今日收听] 接收到的cookie长度: " + (finalCookie != null ? finalCookie.length() : 0));
        System.out.println("[今日收听] cookie内容: " + finalCookie);
        JsonNode result = neteaseApiService.callApiWithCookie("/listen/data/today/song", null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取今日收听失败", null));
    }

    @GetMapping("/listen/data/realtime/report")
    public ResponseEntity<Map<String, Object>> getRealtimeListeningReport(
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        Map<String, Object> params = type != null ? Map.of("type", type) : null;
        JsonNode result = neteaseApiService.callApiWithCookie("/listen/data/realtime/report", params, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取实时收听报告失败", null));
    }

    @GetMapping("/listen/data/report")
    public ResponseEntity<Map<String, Object>> getListeningReport(
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String endTime,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        Map<String, Object> params = new HashMap<>();
        if (type != null) {
            params.put("type", type);
        }
        if (endTime != null) {
            params.put("endTime", endTime);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/listen/data/report", params.isEmpty() ? null : params, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取听歌报告失败", null));
    }

    @GetMapping("/mv/sublist")
    public ResponseEntity<Map<String, Object>> getSubscribedMVs(
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/mv/sublist", null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取收藏MV失败", null));
    }

    @GetMapping("/video/sublist")
    public ResponseEntity<Map<String, Object>> getSubscribedVideos(
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/video/sublist", null, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取收藏视频失败", null));
    }

    @GetMapping("/topic/sublist")
    public ResponseEntity<Map<String, Object>> getSubscribedTopics(
            @RequestParam(required = false) String limit,
            @RequestParam(required = false) String offset,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        if (offset != null) {
            params.put("offset", offset);
        }
        JsonNode result = neteaseApiService.callApiWithCookie("/topic/sublist", params.isEmpty() ? null : params, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取收藏专栏失败", null));
    }

    @GetMapping("/mv/sub")
    public ResponseEntity<Map<String, Object>> subscribeMV(
            @RequestParam String mvid,
            @RequestParam String t,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        Map<String, Object> params = new HashMap<>();
        params.put("mvid", mvid);
        params.put("t", t);
        JsonNode result = neteaseApiService.callApiWithCookie("/mv/sub", params, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "MV收藏操作失败", null));
    }

    @GetMapping("/video/sub")
    public ResponseEntity<Map<String, Object>> subscribeVideo(
            @RequestParam String id,
            @RequestParam String t,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("t", t);
        JsonNode result = neteaseApiService.callApiWithCookie("/video/sub", params, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildLoginResponse(result));
        }
        return ResponseEntity.ok(buildResponse(500, "视频收藏操作失败", null));
    }

    /**
     * 获取乐谱列表
     * GET /api/netease/sheet/list
     */
    @GetMapping("/sheet/list")
    public ResponseEntity<Map<String, Object>> getSheetList(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSheetList(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取乐谱列表失败", null));
    }

    /**
     * 获取乐谱预览
     * GET /api/netease/sheet/preview
     */
    @GetMapping("/sheet/preview")
    public ResponseEntity<Map<String, Object>> getSheetPreview(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSheetPreview(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取乐谱预览失败", null));
    }

    /**
     * 获取歌手描述
     * GET /api/netease/artist/desc
     */
    @GetMapping("/artist/desc")
    public ResponseEntity<Map<String, Object>> getArtistDesc(@RequestParam String id) {
        JsonNode result = neteaseApiService.getArtistDesc(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌手描述失败", null));
    }

    /**
     * 获取歌曲音乐百科简要信息
     * GET /api/netease/song/wiki/summary
     */
    @GetMapping("/song/wiki/summary")
    public ResponseEntity<Map<String, Object>> getSongWikiSummary(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSongWikiSummary(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取歌曲百科信息失败", null));
    }

    /**
     * 获取最近5个听了这首歌的用户
     * GET /api/netease/simi/user
     */
    @GetMapping("/simi/user")
    public ResponseEntity<Map<String, Object>> getSimiUser(@RequestParam String id) {
        JsonNode result = neteaseApiService.getSimiUser(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取相似用户失败", null));
    }

    /**
     * 获取用户历史评论
     * GET /api/netease/user/comment/history
     */
    @GetMapping("/user/comment/history")
    public ResponseEntity<Map<String, Object>> getUserCommentHistory(
            @RequestParam String uid,
            @RequestParam(required = false) Integer limit,
            @RequestParam(required = false) Long time,
            @RequestParam(required = false) String cookie) {
        JsonNode result = neteaseApiService.getUserCommentHistory(uid, limit, time, cookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取用户历史评论失败", null));
    }

    /**
     * 听歌识曲
     * POST /api/netease/audio/match
     * 【关键】使用 @RequestBody 接收 JSON，避免 URL 长度限制
     */
    @PostMapping("/audio/match")
    public ResponseEntity<Map<String, Object>> audioMatch(
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        String duration = body.get("duration").toString();
        String audioFP = body.get("audioFP").toString();
        String cookie = (String) body.get("cookie");
        
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        
        System.out.println(">>> [AudioMatch] 接收到的指纹长度: " + (audioFP != null ? audioFP.length() : 0));
        
        // 【调试】检查指纹是否包含空格（+号被误解的问题）
        if (audioFP != null) {
            System.out.println(">>> [AudioMatch] 指纹前100字符: " + audioFP.substring(0, Math.min(100, audioFP.length())));
            System.out.println(">>> [AudioMatch] 指纹是否包含空格: " + audioFP.contains(" "));
            System.out.println(">>> [AudioMatch] 指纹是否包含+号: " + audioFP.contains("+"));
        }
        
        JsonNode result = neteaseApiService.audioMatch(duration, audioFP, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "听歌识曲失败", null));
    }

    /**
     * 获取视频分类列表
     * GET /api/netease/video/category/list
     */
    @GetMapping("/video/category/list")
    public ResponseEntity<Map<String, Object>> getVideoCategoryList() {
        JsonNode result = neteaseApiService.getVideoCategoryListWithCache();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取视频分类失败", null));
    }

    /**
     * 获取视频分组列表
     * GET /api/netease/video/group/list
     */
    @GetMapping("/video/group/list")
    public ResponseEntity<Map<String, Object>> getVideoGroupList() {
        JsonNode result = neteaseApiService.getVideoGroupListWithCache();
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取视频分组失败", null));
    }

    /**
     * 获取视频标签下的视频
     * GET /api/netease/video/group
     */
    @GetMapping("/video/group")
    public ResponseEntity<Map<String, Object>> getVideoGroup(
            @RequestParam String id,
            @RequestParam(required = false) Integer offset,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.getVideoGroupWithCache(id, offset, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取视频列表失败", null));
    }

    /**
     * 获取推荐视频
     * GET /api/netease/video/timeline/recommend
     */
    @GetMapping("/video/timeline/recommend")
    public ResponseEntity<Map<String, Object>> getVideoTimelineRecommend(
            @RequestParam(required = false) Integer offset,
            @RequestParam(required = false) String cookie,
            HttpServletRequest request) {
        String finalCookie = cookie;
        if (finalCookie == null || finalCookie.isEmpty()) {
            finalCookie = extractCookie(request);
        }
        JsonNode result = neteaseApiService.getVideoTimelineRecommendWithCache(offset, finalCookie);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取推荐视频失败", null));
    }

    /**
     * 获取全部视频
     * GET /api/netease/video/timeline/all
     */
    @GetMapping("/video/timeline/all")
    public ResponseEntity<Map<String, Object>> getVideoTimelineAll(
            @RequestParam(required = false) Integer offset) {
        JsonNode result = neteaseApiService.getVideoTimelineAllWithCache(offset);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取全部视频失败", null));
    }

    /**
     * 获取视频详情
     * GET /api/netease/video/detail
     */
    @GetMapping("/video/detail")
    public ResponseEntity<Map<String, Object>> getVideoDetail(@RequestParam String id) {
        JsonNode result = neteaseApiService.getVideoDetailWithCache(id);
        if (result != null) {
            return ResponseEntity.ok(buildResponse(200, "success", result));
        }
        return ResponseEntity.ok(buildResponse(500, "获取视频详情失败", null));
    }

    // ============================================
    // 分布式任务同步 - 跨机通知 PC-B 业务中心
    // ============================================

    /**
     * 上报听歌任务
     * GET /api/netease/task/report-listen
     * 
     * 前端播放器在歌曲播放结束时调用此接口
     * PC-A 验证用户身份后，跨机通知 PC-B 增加任务进度
     */
    @GetMapping("/task/report-listen")
    public ResponseEntity<Map<String, Object>> reportListenTask(@RequestParam String uid) {
        System.out.println(">>> [任务上报] 收到听歌任务上报请求，用户ID: " + uid);
        
        // 1. 检查是否有有效的 VIP Cookie（验证登录状态）
        if (!cookieManagerService.hasValidVipCookie()) {
            System.out.println(">>> [任务上报] 用户未登录或 Cookie 已过期，uid: " + uid);
            return ResponseEntity.ok(buildResponse(401, "用户未登录", null));
        }
        
        try {
            // 2. 跨机通知 PC-B 增加任务进度
            JsonNode result = neteaseApiService.reportTaskProgressToPCB(uid, "LISTEN_SONG");
            
            if (result != null) {
                System.out.println(">>> [任务上报] 成功同步到 PC-B，用户: " + uid);
                return ResponseEntity.ok(buildResponse(200, "任务进度已同步", result));
            } else {
                System.out.println(">>> [任务上报] PC-B 返回空结果，用户: " + uid);
                return ResponseEntity.ok(buildResponse(500, "同步失败", null));
            }
        } catch (Exception e) {
            System.err.println(">>> [任务上报] 异常: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "同步异常: " + e.getMessage(), null));
        }
    }

    // ==================== 音准评分转发接口 ====================

    // PC-B 的基础地址
    private static final String PCB_BASE = "http://192.168.2.185:8084/api/karaoke";

    /**
     * 转发获取标准音轨（从 PC-B 获取）
     * GET /api/scoring/melody
     * 对应 PC-B: GET /api/karaoke/melody
     */
    @GetMapping("/scoring/melody")
    public ResponseEntity<?> proxyGetMelody(@RequestParam String songId) {
        System.out.println(">>> [转发] 请求标准音轨，歌曲ID: " + songId);

        try {
            String pcBUrl = PCB_BASE + "/melody?songId=" + songId;
            JsonNode result = neteaseApiService.forwardToPCB(pcBUrl);

            if (result != null) {
                return ResponseEntity.ok(result);
            } else {
                return ResponseEntity.ok(buildResponse(404, "未找到音轨数据", null));
            }
        } catch (Exception e) {
            System.err.println(">>> [转发] 获取音轨失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "获取音轨失败: " + e.getMessage(), null));
        }
    }

    /**
     * 触发音轨提取（使用 RabbitMQ 异步队列）
     * POST /api/scoring/extract
     * 不再直接调用 PC-B，而是将任务放入 MQ 队列
     */
    @PostMapping("/scoring/extract")
    public ResponseEntity<?> proxyTriggerExtract(@RequestParam String songId) {
        System.out.println(">>> [MQ] 触发音轨提取，歌曲ID: " + songId);

        try {
            // 1. 检查 Redis 中是否已有结果
            String resultKey = "melody:" + songId;
            String cachedResult = redisTemplate.opsForValue().get(resultKey);

            if (cachedResult != null) {
                System.out.println(">>> [MQ] 缓存命中，直接返回结果");
                JsonNode result = objectMapper.readTree(cachedResult);
                return ResponseEntity.ok(buildResponse(200, "音轨已存在", result));
            }

            // 2. 检查任务状态
            String statusKey = "task:status:" + songId;
            String status = redisTemplate.opsForValue().get(statusKey);

            if (status != null) {
                JsonNode statusNode = objectMapper.readTree(status);
                String taskStatus = statusNode.get("status").asText();

                if ("processing".equals(taskStatus)) {
                    System.out.println(">>> [MQ] 任务正在处理中");
                    return ResponseEntity.ok(buildResponse(202, "任务正在处理中", statusNode));
                }
            }

            // 3. 设置任务状态为 processing
            ObjectNode statusNode = objectMapper.createObjectNode();
            statusNode.put("status", "processing");
            statusNode.put("progress", 10);
            statusNode.put("message", "任务已进入队列，等待处理");
            statusNode.put("songId", songId);
            statusNode.put("timestamp", System.currentTimeMillis());

            redisTemplate.opsForValue().set(statusKey, statusNode.toString(), 1, TimeUnit.HOURS);

            // 4. 将任务投递到 RabbitMQ 队列
            System.out.println(">>> [MQ] 正在将识曲任务投递至队列: " + songId);
            rabbitTemplate.convertAndSend(RabbitConfig.AUDIO_TASK_QUEUE, songId);

            // 5. 立即返回响应给前端
            System.out.println(">>> [MQ] 任务已入队，立即返回");
            return ResponseEntity.ok(buildResponse(202, "任务已进入云端队列", statusNode));

        } catch (Exception e) {
            System.err.println(">>> [MQ] 触发提取失败: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "触发提取失败: " + e.getMessage(), null));
        }
    }

    /**
     * 查询任务状态（从本地 Redis 读取）
     * GET /api/scoring/extract/status/{songId}
     * 不再转发到 PC-B，直接从 Redis 读取状态
     */
    @GetMapping("/scoring/extract/status/{songId}")
    public ResponseEntity<?> proxyGetStatus(@PathVariable String songId) {
        System.out.println(">>> [Redis] 查询提取状态，歌曲ID: " + songId);

        try {
            // 1. 先检查是否已有结果
            String resultKey = "melody:" + songId;
            String cachedResult = redisTemplate.opsForValue().get(resultKey);

            if (cachedResult != null) {
                System.out.println(">>> [Redis] 缓存命中，音轨已就绪");
                JsonNode result = objectMapper.readTree(cachedResult);
                ObjectNode statusNode = objectMapper.createObjectNode();
                statusNode.put("status", "completed");
                statusNode.put("progress", 100);
                statusNode.put("message", "音轨提取完成");
                statusNode.put("songId", songId);
                statusNode.set("data", result);
                return ResponseEntity.ok(buildResponse(200, "音轨已就绪", statusNode));
            }

            // 2. 查询任务状态
            String statusKey = "task:status:" + songId;
            String status = redisTemplate.opsForValue().get(statusKey);

            if (status != null) {
                System.out.println(">>> [Redis] 返回任务状态");
                JsonNode statusNode = objectMapper.readTree(status);
                return ResponseEntity.ok(buildResponse(202, "任务状态", statusNode));
            }

            // 3. 未找到任务
            System.out.println(">>> [Redis] 未找到任务状态");
            ObjectNode notFoundNode = objectMapper.createObjectNode();
            notFoundNode.put("status", "not_found");
            notFoundNode.put("progress", 0);
            notFoundNode.put("message", "未找到该任务");
            notFoundNode.put("songId", songId);
            return ResponseEntity.ok(buildResponse(404, "未找到任务", notFoundNode));

        } catch (Exception e) {
            System.err.println(">>> [Redis] 查询状态失败: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "查询状态失败: " + e.getMessage(), null));
        }
    }

    /**
     * 转发提交评分（到 PC-B）
     * POST /api/scoring/submit
     * 对应 PC-B: POST /api/karaoke/submit
     */
    @PostMapping("/scoring/submit")
    public ResponseEntity<?> proxySubmitScore(@RequestBody Map<String, Object> requestData) {
        System.out.println(">>> [转发] 提交评分数据");

        try {
            String pcBUrl = PCB_BASE + "/submit";
            JsonNode result = neteaseApiService.forwardToPCBPost(pcBUrl, requestData);

            if (result != null) {
                return ResponseEntity.ok(result);
            } else {
                return ResponseEntity.ok(buildResponse(500, "评分提交失败", null));
            }
        } catch (Exception e) {
            System.err.println(">>> [转发] 提交评分失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "提交评分失败: " + e.getMessage(), null));
        }
    }

    /**
     * 直接从本地 Redis 读取排行榜（读操作，不经过 PC-B）
     * GET /api/netease/scoring/leaderboard
     */
    @GetMapping("/scoring/leaderboard")
    public ResponseEntity<?> getLeaderboard(@RequestParam String songId) {
        System.out.println(">>> [排行榜] 获取歌曲排行榜，歌曲ID: " + songId);

        try {
            java.util.List<java.util.Map<String, Object>> leaderboard =
                neteaseApiService.getLocalLeaderboard(songId);

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "获取成功");
            response.put("data", leaderboard);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            System.err.println(">>> [排行榜] 获取失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "获取排行榜失败: " + e.getMessage(), null));
        }
    }

    /**
     * 转发获取音效预设推荐（从 PC-B 获取）
     * GET /api/audio/recommend-preset
     * 对应 PC-B: GET /api/ai/recommend-preset
     */
    @GetMapping("/audio/recommend-preset")
    public ResponseEntity<?> proxyGetRecommendPreset(@RequestParam String genre, @RequestParam(required = false) Integer bpm) {
        System.out.println(">>> [转发] 请求音效预设推荐，类型: " + genre + ", BPM: " + bpm);

        try {
            String pcBUrl = PCB_BASE.replace("/api/karaoke", "/api/ai") + "/recommend-preset?genre=" + genre;
            if (bpm != null) {
                pcBUrl += "&bpm=" + bpm;
            }
            JsonNode result = neteaseApiService.forwardToPCB(pcBUrl);

            if (result != null) {
                return ResponseEntity.ok(result);
            } else {
                return ResponseEntity.ok(buildResponse(500, "获取音效预设失败", null));
            }
        } catch (Exception e) {
            System.err.println(">>> [转发] 获取音效预设失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "获取音效预设失败: " + e.getMessage(), null));
        }
    }

    /**
     * 内部接口：供 PC-B 调用以获取歌曲 MP3 下载地址
     * GET /api/internal/song-url
     * 
     * 这是分布式架构中的"反向调用"：PC-B 需要 MP3 来提取音轨，
     * 但只有 PC-A 有网易云 Cookie 和 API 访问权限
     */
    @GetMapping("/internal/song-url")
    public ResponseEntity<?> getSongUrlForPCB(@RequestParam String songId, HttpServletRequest request) {
        System.out.println(">>> [内部接口] PC-B 请求歌曲URL，歌曲ID: " + songId);

        try {
            // 获取 VIP Cookie（从 CookieManagerService）
            String cookie = cookieManagerService.getVipCookie();
            if (cookie == null || cookie.isEmpty()) {
                // 如果没有 VIP Cookie，尝试从请求头获取
                cookie = request.getHeader("Cookie");
            }

            // 调用网易云 API 获取歌曲 URL（使用带 Cookie 的版本）
            Map<String, Object> params = new HashMap<>();
            params.put("id", songId);
            params.put("br", 320000);
            
            JsonNode result;
            if (cookie != null && !cookie.isEmpty()) {
                result = neteaseApiService.callApiWithCookie("/song/url", params, cookie);
            } else {
                result = neteaseApiService.callApi("/song/url", params);
            }
            
            System.out.println(">>> [内部接口] 网易云返回: " + result);

            if (result != null && result.has("data") && result.get("data").isArray()) {
                JsonNode dataArray = result.get("data");
                if (dataArray.size() > 0) {
                    JsonNode songData = dataArray.get(0);
                    String url = songData.has("url") ? songData.get("url").asText() : null;

                    if (url != null && !url.isEmpty()) {
                        Map<String, Object> response = new HashMap<>();
                        response.put("success", true);
                        response.put("url", url);
                        response.put("songId", songId);
                        System.out.println(">>> [内部接口] 返回URL: " + url);
                        return ResponseEntity.ok(response);
                    }
                }
            }

            System.err.println(">>> [内部接口] 无法获取歌曲URL");
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "无法获取歌曲URL，可能是VIP歌曲或版权限制");
            return ResponseEntity.ok(errorResponse);

        } catch (Exception e) {
            System.err.println(">>> [内部接口] 获取歌曲URL失败: " + e.getMessage());
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "获取歌曲URL失败: " + e.getMessage());
            return ResponseEntity.ok(errorResponse);
        }
    }

    // ==================== AI 歌手化接口 ====================

    /**
     * AI 歌手化 - 提交声音克隆任务
     * POST /api/netease/voice/clone
     * 
     * @param file 用户录音文件
     * @param songId 歌曲ID
     * @param userId 用户ID
     * @return 任务提交结果
     */
    @PostMapping("/voice/clone")
    public ResponseEntity<Map<String, Object>> startVoiceClone(
            @RequestParam("file") MultipartFile file,
            @RequestParam String songId,
            @RequestParam String userId) {
        
        System.out.println(">>> [AI Voice Clone] 收到声音克隆请求，用户: " + userId + ", 歌曲: " + songId);
        
        try {
            // 1. 保存用户录音到本地
            String fileName = "voice_" + userId + "_" + System.currentTimeMillis() + ".wav";
            String uploadDir = System.getProperty("user.dir") + File.separator + "uploads" + File.separator + "voice" + File.separator;

            // 创建目录
            java.io.File dir = new java.io.File(uploadDir);
            if (!dir.exists()) {
                dir.mkdirs();
                System.out.println(">>> [AI Voice Clone] 创建目录: " + dir.getAbsolutePath());
            }

            // 保存文件
            java.io.File savedFile = new java.io.File(uploadDir + fileName);
            file.transferTo(savedFile);
            System.out.println(">>> [AI Voice Clone] 录音文件已保存: " + savedFile.getAbsolutePath());
            System.out.println(">>> [AI Voice Clone] 文件大小: " + savedFile.length() + " bytes");
            
            // 2. 生成任务ID
            String taskId = "VC_" + userId + "_" + songId + "_" + System.currentTimeMillis();
            
            // 3. 构造音频下载URL（PC-B 会从这个地址下载文件）
            String audioUrl = "http://192.168.2.128:8083/api/netease/voice/download/" + fileName;
            
            // 4. 构造任务消息
            Map<String, Object> task = new HashMap<>();
            task.put("type", "VOICE_CLONE");
            task.put("taskId", taskId);
            task.put("userId", userId);
            task.put("songId", songId);
            task.put("audioUrl", audioUrl);
            task.put("fileName", fileName);
            task.put("timestamp", System.currentTimeMillis());

            // 5. 将任务转换为 JSON 字符串并发送到 RVC 队列
            String taskJson = objectMapper.writeValueAsString(task);
            rabbitTemplate.convertAndSend(RabbitConfig.RVC_TASK_QUEUE, taskJson);
            System.out.println(">>> [AI Voice Clone] 任务已发送到 RVC 队列: " + taskId);
            System.out.println(">>> [AI Voice Clone] 消息内容: " + taskJson);
            
            // 6. 保存任务状态到 Redis（用于前端轮询）
            Map<String, Object> taskStatus = new HashMap<>();
            taskStatus.put("taskId", taskId);
            taskStatus.put("status", "pending");
            taskStatus.put("message", "任务已提交，等待处理");
            taskStatus.put("progress", 0);
            taskStatus.put("timestamp", System.currentTimeMillis());
            
            redisTemplate.opsForValue().set(
                "voice_clone:status:" + taskId,
                objectMapper.writeValueAsString(taskStatus),
                30, TimeUnit.MINUTES
            );
            
            // 7. 返回成功响应
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("taskId", taskId);
            response.put("message", "任务已提交，AI 正在建模中...");
            response.put("status", "pending");
            
            return ResponseEntity.ok(buildResponse(200, "任务提交成功", response));
            
        } catch (Exception e) {
            System.err.println(">>> [AI Voice Clone] 提交任务失败: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "提交任务失败: " + e.getMessage(), null));
        }
    }

    /**
     * 下载录音文件（供 PC-B 使用）
     * GET /api/netease/voice/download/{fileName}
     */
    @GetMapping("/voice/download/{fileName}")
    public void downloadVoiceFile(@PathVariable String fileName, HttpServletResponse response) {

        System.out.println(">>> [AI Voice Clone] 收到下载请求: " + fileName);

        try {
            String uploadDir = System.getProperty("user.dir") + File.separator + "uploads" + File.separator + "voice" + File.separator;
            java.io.File file = new java.io.File(uploadDir + fileName);

            System.out.println(">>> [AI Voice Clone] 查找文件: " + file.getAbsolutePath());
            System.out.println(">>> [AI Voice Clone] 文件是否存在: " + file.exists());

            if (!file.exists()) {
                System.err.println(">>> [AI Voice Clone] 文件不存在: " + file.getAbsolutePath());
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            System.out.println(">>> [AI Voice Clone] 文件大小: " + file.length() + " bytes");

            // 设置响应头
            response.setContentType("audio/wav");
            response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
            response.setContentLength((int) file.length());

            // 使用 FileUtils 或手动复制文件内容
            java.io.FileInputStream fis = new java.io.FileInputStream(file);
            java.io.OutputStream os = response.getOutputStream();

            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = fis.read(buffer)) != -1) {
                os.write(buffer, 0, bytesRead);
            }

            fis.close();
            os.flush();

            System.out.println(">>> [AI Voice Clone] 文件传输完成: " + fileName);

        } catch (Exception e) {
            System.err.println(">>> [AI Voice Clone] 下载文件失败: " + e.getMessage());
            e.printStackTrace();
            try {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            } catch (Exception ex) {
                // ignore
            }
        }
    }

    /**
     * 查询声音克隆任务状态
     * GET /api/netease/voice/clone/status
     */
    @GetMapping("/voice/clone/status")
    public ResponseEntity<Map<String, Object>> getVoiceCloneStatus(@RequestParam String taskId) {
        
        try {
            String key = "voice_clone:status:" + taskId;
            String statusJson = redisTemplate.opsForValue().get(key);
            
            if (statusJson == null) {
                return ResponseEntity.ok(buildResponse(404, "任务不存在或已过期", null));
            }
            
            JsonNode status = objectMapper.readTree(statusJson);
            return ResponseEntity.ok(buildResponse(200, "查询成功", status));
            
        } catch (Exception e) {
            System.err.println(">>> [AI Voice Clone] 查询状态失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "查询失败: " + e.getMessage(), null));
        }
    }

    /**
     * 更新声音克隆任务状态（供 PC-B 回调使用）
     * POST /api/netease/voice/clone/callback
     */
    @PostMapping("/voice/clone/callback")
    public ResponseEntity<Map<String, Object>> updateVoiceCloneStatus(
            @RequestBody Map<String, Object> callbackData) {
        
        try {
            String taskId = (String) callbackData.get("taskId");
            String status = (String) callbackData.get("status");
            
            System.out.println(">>> [AI Voice Clone] 收到回调，任务: " + taskId + ", 状态: " + status);
            
            // 更新 Redis 中的任务状态
            String key = "voice_clone:status:" + taskId;
            String existingJson = redisTemplate.opsForValue().get(key);
            
            if (existingJson != null) {
                JsonNode existing = objectMapper.readTree(existingJson);
                ((ObjectNode) existing).put("status", status);
                ((ObjectNode) existing).put("updateTime", System.currentTimeMillis());
                
                if (callbackData.containsKey("resultUrl")) {
                    ((ObjectNode) existing).put("resultUrl", (String) callbackData.get("resultUrl"));
                }
                if (callbackData.containsKey("message")) {
                    ((ObjectNode) existing).put("message", (String) callbackData.get("message"));
                }
                if (callbackData.containsKey("progress")) {
                    ((ObjectNode) existing).put("progress", (Integer) callbackData.get("progress"));
                }
                
                redisTemplate.opsForValue().set(key, existing.toString(), 30, TimeUnit.MINUTES);
            }
            
            return ResponseEntity.ok(buildResponse(200, "状态更新成功", null));

        } catch (Exception e) {
            System.err.println(">>> [AI Voice Clone] 更新状态失败: " + e.getMessage());
            return ResponseEntity.ok(buildResponse(500, "更新失败: " + e.getMessage(), null));
        }
    }

    /**
     * 内部文件下载接口（供 PC-B 回调后前端下载处理结果）
     * GET /api/internal/file/{fileName}
     */
    @GetMapping("/internal/file/{fileName}")
    public void downloadInternalFile(@PathVariable String fileName, HttpServletResponse response) {

        System.out.println(">>> [Internal File] 收到下载请求: " + fileName);

        try {
            // PC-B 处理后的文件存储在共享目录或临时目录
            // 这里假设文件在系统的临时目录中
            String tempDir = System.getProperty("java.io.tmpdir");
            java.io.File file = new java.io.File(tempDir, fileName);

            System.out.println(">>> [Internal File] 查找文件: " + file.getAbsolutePath());
            System.out.println(">>> [Internal File] 文件是否存在: " + file.exists());

            if (!file.exists()) {
                // 尝试在其他可能的位置查找
                String[] possibleDirs = {
                    System.getProperty("user.dir") + "/uploads/rvc/",
                    System.getProperty("user.dir") + "/temp/",
                    "C:/temp/",
                    "D:/temp/"
                };

                for (String dir : possibleDirs) {
                    java.io.File tryFile = new java.io.File(dir, fileName);
                    System.out.println(">>> [Internal File] 尝试路径: " + tryFile.getAbsolutePath());
                    if (tryFile.exists()) {
                        file = tryFile;
                        System.out.println(">>> [Internal File] 找到文件: " + file.getAbsolutePath());
                        break;
                    }
                }
            }

            if (!file.exists()) {
                System.err.println(">>> [Internal File] 文件不存在: " + fileName);
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("File not found: " + fileName);
                return;
            }

            System.out.println(">>> [Internal File] 文件大小: " + file.length() + " bytes");

            // 设置响应头
            response.setContentType("audio/wav");
            response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
            response.setContentLength((int) file.length());

            // 复制文件内容
            java.io.FileInputStream fis = new java.io.FileInputStream(file);
            java.io.OutputStream os = response.getOutputStream();

            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = fis.read(buffer)) != -1) {
                os.write(buffer, 0, bytesRead);
            }

            fis.close();
            os.flush();

            System.out.println(">>> [Internal File] 文件传输完成: " + fileName);

        } catch (Exception e) {
            System.err.println(">>> [Internal File] 下载文件失败: " + e.getMessage());
            e.printStackTrace();
            try {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write("Error: " + e.getMessage());
            } catch (Exception ex) {
                // ignore
            }
        }
    }
}