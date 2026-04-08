package com.vibemusic.service;

import java.net.URI;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.TimeUnit;

import org.apache.http.HttpResponse;
import org.apache.http.client.HttpClient;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.mime.MultipartEntityBuilder;
import org.apache.http.impl.client.HttpClientBuilder;
import org.apache.http.util.EntityUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.util.UriComponentsBuilder;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.vibemusic.util.RedisService;

/**
 * 网易云音乐API服务
 * 实现所有网易云音乐接口调用
 */
@Service
public class NeteaseApiService {
    
    @Value("${netease.api.base-url:http://localhost:3000}")
    private String apiBaseUrl;
    
    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper;

    @Autowired
    private RedisService redisService;

    @Autowired
    private org.springframework.data.redis.core.StringRedisTemplate redisTemplate;
    
    public NeteaseApiService() {
        this.restTemplate = new RestTemplate();
        this.objectMapper = new ObjectMapper();
    }
    
    /**
     * 清洗 Cookie 字符串，只保留核心 key=value 对
 */
    private String cleanCookie(String cookie) {
        if (cookie == null || cookie.isEmpty()) return "";

        // 1. 统一替换掉所有的重复分号，并按单个分号拆分
        String[] parts = cookie.replace(";;", ";").split(";");
        Map<String, String> cookieMap = new LinkedHashMap<>();

        // 2. 定义必须保留的关键 Key（这些才是网易云需要的）
        List<String> essentialKeys = Arrays.asList("MUSIC_U", "__csrf", "NUID", "UAID", "MUSIC_A_T", "MUSIC_R_T", "MUSIC_R_U");

        for (String part : parts) {
            String trimmed = part.trim();
            if (!trimmed.contains("=")) continue;

            String[] kv = trimmed.split("=", 2);
            String key = kv[0].trim();
            String value = kv[1].trim();

            // 3. 只保留在白名单里的 Key，并且过滤掉那些包含 "Path=" 或 "Expires=" 的异常片段
            if (essentialKeys.contains(key) && !value.isEmpty()) {
                cookieMap.put(key, value);
            }
        }

        // 4. 重新拼接成干净的字符串
        StringBuilder sb = new StringBuilder();
        cookieMap.forEach((k, v) -> {
            if (sb.length() > 0) sb.append("; ");
            sb.append(k).append("=").append(v);
        });

        // 【VIP调试】打印清洗前后的Cookie信息
        System.out.println("[VIP] Cookie清洗 - 原始长度: " + cookie.length() + ", 清洗后长度: " + sb.length());
        System.out.println("[VIP] Cookie清洗 - 保留字段: " + cookieMap.keySet());

        String result = sb.toString();
        System.out.println("清洗后的精简Cookie (长度 " + result.length() + "): " + result);
        return result;
    }
    /**
     * 通用API调用方法
     */
    public JsonNode callApi(String endpoint, Map<String, Object> params) {
        return callApiWithCookie(endpoint, params, null);
    }
    
    /**
     * 核心请求方法：支持Cookie、自动选择GET/POST、参数编码
     * 【修复】添加真实浏览器 Header，避免被识别为爬虫
     */
    public JsonNode callApiWithCookie(String endpoint, Map<String, Object> params, String cookie) {
        try {
            // 1. 确定请求方法 (根据端点特征判断)
            HttpMethod method = HttpMethod.GET;
            if (endpoint.startsWith("/register") || endpoint.startsWith("/rebind") || endpoint.startsWith("/captcha") || 
                (endpoint.startsWith("/login") && !endpoint.startsWith("/login/qr/") && !endpoint.startsWith("/login/refresh") && !endpoint.startsWith("/login/status")) ||
                endpoint.startsWith("/playlist/subscribe") || endpoint.startsWith("/playlist/update") || endpoint.startsWith("/playlist/cover/update") ||
                endpoint.startsWith("/playlist/create") || endpoint.startsWith("/playlist/delete") || endpoint.startsWith("/playlist/tracks") ||
                endpoint.startsWith("/comment/like") || endpoint.startsWith("/hug/comment") || endpoint.startsWith("/comment") ||
                endpoint.startsWith("/scrobble") || endpoint.startsWith("/fm") || endpoint.startsWith("/like") ||
                endpoint.startsWith("/user/update") || endpoint.startsWith("/avatar/upload") ||
                endpoint.startsWith("/audio/match")) {  // 【关键】识曲接口必须使用 POST
                method = HttpMethod.POST;
            }

            // 2. 【核心修复】极其真实的 Header 伪装
            HttpHeaders headers = new HttpHeaders();
            headers.set("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36");
            headers.set("Accept", "application/json, text/plain, */*");
            headers.set("Accept-Language", "zh-CN,zh;q=0.9,en;q=0.8");
            headers.set("Referer", "https://music.163.com/");

            // 3. 处理 Cookie
            String cleanedCookie = (cookie != null && !cookie.isEmpty()) ? cleanCookie(cookie) : "";
            if (!cleanedCookie.isEmpty()) {
                headers.set("Cookie", cleanedCookie);
                System.out.println("[VIP] 设置请求头 Cookie，长度: " + cleanedCookie.length());
            }

            // 4. 构建 URL
            UriComponentsBuilder builder = UriComponentsBuilder.fromHttpUrl(apiBaseUrl + endpoint);

            // 【关键修复】GET 请求参数拼接到 URL，POST 请求参数放在 Body 中
            if (method == HttpMethod.GET && params != null) {
                params.forEach((k, v) -> {
                    if (v != null) builder.queryParam(k, v.toString());
                });
            }

            // 【修复】不再添加 realIP，避免被识别为异常请求
            // 搜索时如果带了 Cookie 容易被封，搜索接口不传 cookie 参数
            // 【关键】识曲接口的 cookie 也放在 Body 中，不拼接到 URL
            // 【VIP修复】/song/url/v1 接口的 cookie 需要拼接到 URL，因为Node.js后端从query参数读取
            if (!cleanedCookie.isEmpty() && !endpoint.contains("search") && !endpoint.startsWith("/audio/match")) {
                builder.queryParam("cookie", cleanedCookie);
            }

            // 【VIP调试】打印 /song/url/v1 请求信息
            if (endpoint.startsWith("/song/url")) {
                System.out.println("[VIP] 请求 " + endpoint + "，Cookie长度: " + cleanedCookie.length());
                System.out.println("[VIP] 请求头 Cookie: " + (headers.containsKey("Cookie") ? "已设置" : "未设置"));
                System.out.println("[VIP] URL参数 Cookie: " + (cleanedCookie.isEmpty() ? "未设置" : "已设置"));
            }

            // 5. 关键：解决编码问题的请求方式
            URI finalUri = builder.build().encode(StandardCharsets.UTF_8).toUri();
            System.out.println("[Java 转发请求] " + finalUri);
            
            // 【调试】如果是识曲接口，打印参数信息
            if (endpoint.startsWith("/audio/match")) {
                System.out.println("[AudioMatch] 请求方法: " + method);
                System.out.println("[AudioMatch] 参数是否为空: " + (params == null));
                if (params != null) {
                    System.out.println("[AudioMatch] 参数keys: " + params.keySet());
                    System.out.println("[AudioMatch] audioFP长度: " + (params.get("audioFP") != null ? params.get("audioFP").toString().length() : 0));
                }
            }

            HttpEntity<?> entity;
            if (method == HttpMethod.GET) {
                entity = new HttpEntity<>(headers);
            } else {
                // --- 处理 POST 请求 ---
                if (params == null) params = new HashMap<>();
                
                // 【关键】识曲接口的 cookie 也放入 params，不单独处理
                if (!cleanedCookie.isEmpty() && !endpoint.contains("search") && !endpoint.startsWith("/audio/match")) {
                    params.put("cookie", cleanedCookie);
                }

                // 判断 Content-Type
                // 【关键】识曲接口使用 application/x-www-form-urlencoded，因为 Node.js 后端期望这种格式
                if (endpoint.startsWith("/captcha") || endpoint.startsWith("/playlist/subscribe") || 
                    endpoint.startsWith("/playlist/update") || endpoint.startsWith("/playlist/cover/update") ||
                    endpoint.startsWith("/audio/match")) {
                    
                    headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);
                    StringBuilder formData = new StringBuilder();
                    for (Map.Entry<String, Object> entry : params.entrySet()) {
                        if (entry.getValue() != null) {
                            if (formData.length() > 0) formData.append("&");
                            formData.append(URLEncoder.encode(entry.getKey(), "UTF-8"))
                                    .append("=")
                                    .append(URLEncoder.encode(entry.getValue().toString(), "UTF-8"));
                        }
                    }
                    entity = new HttpEntity<>(formData.toString(), headers);
                    
                    // 【调试】识曲接口打印请求体长度
                    if (endpoint.startsWith("/audio/match")) {
                        System.out.println("[AudioMatch] 请求体长度: " + formData.length());
                        System.out.println("[AudioMatch] 请求体前200字符: " + formData.substring(0, Math.min(200, formData.length())));
                    }
                } else {
                    headers.setContentType(MediaType.APPLICATION_JSON);
                    entity = new HttpEntity<>(params, headers);
                }
            }

            System.out.println("[Request] " + method + " -> " + finalUri);

            // 5. 发起请求
            ResponseEntity<String> response = restTemplate.exchange(finalUri, method, entity, String.class);

            // 6. 解析响应
            if (response.getStatusCode() == HttpStatus.OK) {
                return objectMapper.readTree(response.getBody());
            } else {
                return objectMapper.readTree("{\"code\":" + response.getStatusCodeValue() + ", \"msg\":\"API返回异常\"}");
            }

        } catch (Exception e) {
            System.err.println("API请求发生异常: " + e.getMessage());
            try {
                return objectMapper.readTree("{\"code\":500, \"msg\":\"服务器内部错误\"}");
            } catch (Exception ex) { return null; }
        }
    }
    /**
     * 带缓存的搜索功能（使用 /search 接口）
     * 缓存Key格式: search:cache:[关键词]:[类型]:[分页偏移量]
     * 缓存时间: 2小时
     */
    public JsonNode searchMusicWithCache(String keywords, Integer limit, Integer offset, Integer type) {
        int finalType = type != null ? type : 1;
        int finalLimit = limit != null ? limit : 30;
        int finalOffset = offset != null ? offset : 0;

        String cacheKey = redisService.generateCacheKey("search", keywords, String.valueOf(finalType), String.valueOf(finalOffset));

        String cachedData = redisService.get(cacheKey);
        if (cachedData != null) {
            System.out.println(">>> [Redis] 搜索命中缓存: " + keywords + " (type=" + finalType + ", offset=" + finalOffset + ")");
            try {
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println("解析缓存数据失败: " + e.getMessage());
            }
        }

        System.out.println(">>> [API] 搜索未命中，请求网易云: " + keywords);

        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        params.put("limit", finalLimit);
        params.put("offset", finalOffset);
        params.put("type", finalType);

        JsonNode result = callApi("/search", params);

        if (result != null && result.has("result")) {
            redisService.set(cacheKey, result.toString(), 2, TimeUnit.HOURS);
            System.out.println(">>> [Redis] 搜索结果已缓存: " + keywords);
        }

        return result;
    }

    /**
     * 使用 /search 接口搜索（支持更多搜索类型，包括歌词搜索 type=1006）
     * 缓存Key格式: search:[关键词]:[类型]:[分页偏移量]
     * 缓存时间: 2小时
     */
    public JsonNode searchWithCloudsearch(String keywords, Integer limit, Integer offset, int type, String cookie) {
        int finalLimit = limit != null ? limit : 30;
        int finalOffset = offset != null ? offset : 0;

        String cacheKey = redisService.generateCacheKey("search", keywords, String.valueOf(type), String.valueOf(finalOffset));

        String cachedData = redisService.get(cacheKey);
        if (cachedData != null) {
            System.out.println(">>> [Redis] 搜索命中缓存: " + keywords + " (type=" + type + ")");
            try {
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println("解析缓存数据失败: " + e.getMessage());
            }
        }

        System.out.println(">>> [API] 搜索未命中，请求网易云: " + keywords + " (type=" + type + ")");

        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        params.put("limit", finalLimit);
        params.put("offset", finalOffset);
        params.put("type", type);

        // 【修复】搜索时不传 Cookie，以游客身份进行，最不容易被投毒
        // 但歌词搜索(type=1006)需要 Cookie 才能获取歌词内容
        String searchCookie = (type == 1006) ? cookie : null;
        JsonNode result = callApiWithCookie("/search", params, searchCookie);

        // 【二次补全】如果是单曲搜索(type=1)或歌词搜索(type=1006)，批量获取歌曲详情以补全封面信息
        if (result != null && (type == 1 || type == 1006)) {
            result = enrichSongsWithDetails(result);
        }

        if (result != null && (result.has("result") || result.has("data"))) {
            try {
                redisService.set(cacheKey, result.toString(), 2, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 搜索结果已缓存: " + keywords);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }

        return result;
    }

    /**
     * 【二次补全】批量获取歌曲详情，补全封面信息
     * /search 接口只返回 album.picId，不返回 picUrl，需要通过 /song/detail 补全
     */
    private JsonNode enrichSongsWithDetails(JsonNode searchResult) {
        try {
            // 获取歌曲列表
            JsonNode songsNode = searchResult.path("result").path("songs");
            if (!songsNode.isArray() || songsNode.size() == 0) {
                return searchResult;
            }

            // 收集所有歌曲 ID（最多 30 首）
            StringBuilder idsBuilder = new StringBuilder();
            for (int i = 0; i < songsNode.size() && i < 30; i++) {
                JsonNode song = songsNode.get(i);
                JsonNode idNode = song.path("id");
                if (!idNode.isMissingNode()) {
                    if (idsBuilder.length() > 0) {
                        idsBuilder.append(",");
                    }
                    idsBuilder.append(idNode.asText());
                }
            }

            if (idsBuilder.length() == 0) {
                return searchResult;
            }

            String ids = idsBuilder.toString();
            System.out.println(">>> [二次补全] 批量获取歌曲详情: " + ids);

            // 批量获取歌曲详情
            JsonNode detailResult = getSongDetail(ids);
            if (detailResult == null || !detailResult.has("songs")) {
                System.out.println(">>> [二次补全] 获取详情失败，使用原始结果");
                return searchResult;
            }

            // 构建 ID -> 详情的映射
            Map<String, JsonNode> detailMap = new HashMap<>();
            JsonNode detailSongs = detailResult.path("songs");
            for (JsonNode detailSong : detailSongs) {
                JsonNode idNode = detailSong.path("id");
                if (!idNode.isMissingNode()) {
                    detailMap.put(idNode.asText(), detailSong);
                }
            }

            // 合并详情到搜索结果
            ArrayNode enrichedSongs = objectMapper.createArrayNode();
            for (JsonNode song : songsNode) {
                String songId = song.path("id").asText();
                JsonNode detail = detailMap.get(songId);

                if (detail != null) {
                    // 使用详情数据，但保留搜索结果的原始信息
                    ObjectNode mergedSong = objectMapper.createObjectNode();

                    // 复制搜索结果的字段
                    song.fields().forEachRemaining(entry -> {
                        mergedSong.set(entry.getKey(), entry.getValue());
                    });

                    // 覆盖或添加详情中的 al 字段（包含 picUrl）
                    JsonNode alNode = detail.path("al");
                    if (!alNode.isMissingNode()) {
                        mergedSong.set("al", alNode);
                    }

                    // 添加其他可能有用的字段
                    JsonNode arNode = detail.path("ar");
                    if (!arNode.isMissingNode()) {
                        mergedSong.set("ar", arNode);
                    }

                    enrichedSongs.add(mergedSong);
                } else {
                    // 没有详情，使用原始数据
                    enrichedSongs.add(song);
                }
            }

            // 构建新的结果
            ObjectNode enrichedResult = objectMapper.createObjectNode();
            enrichedResult.set("result", objectMapper.createObjectNode().set("songs", enrichedSongs));

            // 复制其他字段
            searchResult.fields().forEachRemaining(entry -> {
                if (!"result".equals(entry.getKey())) {
                    enrichedResult.set(entry.getKey(), entry.getValue());
                }
            });

            System.out.println(">>> [二次补全] 完成，共补全 " + enrichedSongs.size() + " 首歌曲的封面信息");
            return enrichedResult;

        } catch (Exception e) {
            System.err.println(">>> [二次补全] 发生错误: " + e.getMessage());
            e.printStackTrace();
            return searchResult;
        }
    }
    
    /**
     * 获取音乐详情
     * 接口地址: /song/detail
     */
    public JsonNode getSongDetail(String ids) {
        Map<String, Object> params = new HashMap<>();
        params.put("ids", ids);
        
        return callApi("/song/detail", params);
    }
    
    /**
     * 获取音乐URL
     * 接口地址: /song/url
     */
    public JsonNode getSongUrl(String id, Integer br) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("br", br != null ? br : 320000);
        
        return callApi("/song/url", params);
    }
    
    /**
     * 获取音乐URL - 新版
     * 接口地址: /song/url/v1
     * 【修复】支持传递Cookie以获取VIP权限
     */
    public JsonNode getSongUrlV1(String id, String level, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("level", level != null ? level : "exhigh");
        
        return callApiWithCookie("/song/url/v1", params, cookie);
    }
    
    /**
     * 获取歌词
     * 接口地址: /lyric
     */
    public JsonNode getLyric(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/lyric", params);
    }
    
    /**
     * 获取歌单详情
     * 接口地址: /playlist/detail
     */
    public JsonNode getPlaylistDetail(String id, Integer s) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("s", s != null ? s : 8);
        
        return callApi("/playlist/detail", params);
    }
    
    /**
     * 获取歌单所有歌曲
     * 接口地址: /playlist/track/all
     */
    public JsonNode getPlaylistAllTracks(String id, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("limit", limit);
        params.put("offset", offset);
        
        return callApi("/playlist/track/all", params);
    }
    
    /**
     * 获取相关歌单推荐
     * 接口地址: /playlist/detail/rcmd/get
     */
    public JsonNode getRelatedPlaylists(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/playlist/detail/rcmd/get", params);
    }
    
    /**
     * 获取专辑详情
     * 接口地址: /album
     */
    public JsonNode getAlbumDetail(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/album", params);
    }
    
    /**
     * 获取专辑动态信息
     * 接口地址: /album/detail/dynamic
     */
    public JsonNode getAlbumDetailDynamic(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/album/detail/dynamic", params);
    }
    
    /**
     * 获取歌手详情
     * 接口地址: /artist/detail
     */
    public JsonNode getArtistDetail(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/artist/detail", params);
    }
    
    /**
     * 获取歌手热门歌曲
     * 接口地址: /artist/top/song
     */
    public JsonNode getArtistTopSongs(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/artist/top/song", params);
    }
    
    /**
     * 获取推荐歌单
     * 接口地址: /personalized
     */
    public JsonNode getPersonalizedPlaylists(Integer limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("limit", limit != null ? limit : 30);
        
        return callApi("/personalized", params);
    }
    
    /**
     * 获取新歌速递
     * 接口地址: /top/song
     */
    public JsonNode getNewSongs(String type) {
        Map<String, Object> params = new HashMap<>();
        params.put("type", type != null ? type : "0"); // 0: 全部
        
        return callApi("/top/song", params);
    }
    
    /**
     * 获取排行榜
     * 接口地址: /top/list
     */
    public JsonNode getTopList(String idx) {
        Map<String, Object> params = new HashMap<>();
        params.put("idx", idx != null ? idx : "0"); // 0: 飙升榜
        
        return callApi("/top/list", params);
    }
    
    public JsonNode getSongDetailWithCache(String ids) {
        String cacheKey = redisService.generateCacheKey("song_detail", ids);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 歌曲详情缓存命中: " + ids);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getSongDetail(ids);
        
        if (result != null && result.has("songs")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 歌曲详情已缓存: " + ids);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getLyricWithCache(String id) {
        String cacheKey = redisService.generateCacheKey("lyric", id);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 歌词缓存命中: " + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getLyric(id);
        
        if (result != null && (result.has("lrc") || result.has("klyric") || result.has("tlyric"))) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 歌词已缓存: " + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getPlaylistDetailWithCache(String id, Integer s) {
        String cacheKey = redisService.generateCacheKey("playlist_detail", id);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 歌单详情缓存命中: " + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getPlaylistDetail(id, s);
        
        if (result != null && result.has("playlist")) {
            try {
                redisService.set(cacheKey, result.toString(), 30, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 歌单详情已缓存: " + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getAlbumDetailWithCache(String id) {
        String cacheKey = redisService.generateCacheKey("album_detail", id);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 专辑详情缓存命中: " + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getAlbumDetail(id);
        
        if (result != null && result.has("songs")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 专辑详情已缓存: " + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getArtistDetailWithCache(String id) {
        String cacheKey = redisService.generateCacheKey("artist_detail", id);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 歌手详情缓存命中: " + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getArtistDetail(id);
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 歌手详情已缓存: " + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getMvDetailWithCache(String mvid) {
        String cacheKey = redisService.generateCacheKey("mv_detail", mvid);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] MV详情缓存命中: " + mvid);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getMvDetail(mvid);
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] MV详情已缓存: " + mvid);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getPersonalizedWithCache(Integer limit) {
        String cacheKey = redisService.generateCacheKey("personalized", String.valueOf(limit != null ? limit : 30));
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 推荐歌单缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getPersonalizedPlaylists(limit);
        
        if (result != null && result.has("result")) {
            try {
                redisService.set(cacheKey, result.toString(), 10, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 推荐歌单已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getTopListWithCache(String idx) {
        String cacheKey = redisService.generateCacheKey("toplist", idx != null ? idx : "0");
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 排行榜缓存命中: idx=" + idx);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getTopList(idx);
        
        if (result != null && result.has("playlist")) {
            try {
                redisService.set(cacheKey, result.toString(), 30, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 排行榜已缓存: idx=" + idx);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    public JsonNode getHotSearchWithCache() {
        String cacheKey = "hot_search";
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 热搜缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = callApi("/search/hot/detail", null);
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 10, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 热搜已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }
    
    public JsonNode getSearchSuggestWithCache(String keywords) {
        String cacheKey = redisService.generateCacheKey("search_suggest", keywords);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 搜索建议缓存命中: " + keywords);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        JsonNode result = callApi("/search/suggest", params);
        
        if (result != null) {
            try {
                redisService.set(cacheKey, result.toString(), 30, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 搜索建议已缓存: " + keywords);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }
    
    /**
     * 搜索多重匹配（包含歌词搜索）
     * 接口地址: /search/multimatch
     */
    public JsonNode searchMultimatch(String keywords) {
        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        return callApi("/search/multimatch", params);
    }
    
    /**
     * 带缓存的搜索多重匹配
     * 缓存Key格式: multimatch:{关键词}
     * 缓存时间: 1小时
     */
    public JsonNode searchMultimatchWithCache(String keywords) {
        String cacheKey = redisService.generateCacheKey("multimatch", keywords);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 多重匹配缓存命中: " + keywords);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        JsonNode result = callApi("/search/multimatch", params);
        
        if (result != null && result.has("result")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 多重匹配已缓存: " + keywords);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 歌词搜索（通过歌词内容搜索歌曲）
     * 接口地址: /search
     * type=1006 表示搜索歌词
     * 注意：歌词搜索需要 Cookie 才能正常工作
     */
    public JsonNode searchLyrics(String keywords, Integer limit, Integer offset, String cookie) {
        int finalLimit = (limit != null && limit > 0) ? limit : 30;
        int finalOffset = (offset != null && offset >= 0) ? offset : 0;

        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        params.put("limit", finalLimit);
        params.put("offset", finalOffset);
        params.put("type", 1006); // 1006 = 歌词搜索

        return callApiWithCookie("/search", params, cookie);
    }

    /**
     * 带缓存的歌词搜索
     * 缓存Key格式: lyric:{关键词}:{offset}
     * 缓存时间: 2小时
     */
    public JsonNode searchLyricsWithCache(String keywords, Integer limit, Integer offset, String cookie) {
        int finalLimit = (limit != null && limit > 0) ? limit : 30;
        int finalOffset = (offset != null && offset >= 0) ? offset : 0;

        String cacheKey = redisService.generateCacheKey("lyric", keywords, String.valueOf(finalOffset));
        String cachedData = redisService.get(cacheKey);

        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 歌词搜索缓存命中: " + keywords);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }

        Map<String, Object> params = new HashMap<>();
        params.put("keywords", keywords);
        params.put("limit", finalLimit);
        params.put("offset", finalOffset);
        params.put("type", 1006); // 1006 = 歌词搜索

        JsonNode result = callApiWithCookie("/search", params, cookie);

        if (result != null && result.has("result")) {
            try {
                redisService.set(cacheKey, result.toString(), 2, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 歌词搜索已缓存: " + keywords);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }

        return result;
    }

    public void saveUserCookie(String userId, String cookie) {
        String cacheKey = redisService.generateCacheKey("user_cookie", userId);
        String cleanedCookie = cleanCookie(cookie);
        redisService.set(cacheKey, cleanedCookie, 7, TimeUnit.DAYS);
        System.out.println(">>> [Redis] 用户Cookie已保存: userId=" + userId);
    }

    public String getUserCookie(String userId) {
        String cacheKey = redisService.generateCacheKey("user_cookie", userId);
        String cookie = redisService.get(cacheKey);
        if (cookie != null) {
            System.out.println(">>> [Redis] 用户Cookie命中: userId=" + userId);
        }
        return cookie;
    }

    public void deleteUserCookie(String userId) {
        String cacheKey = redisService.generateCacheKey("user_cookie", userId);
        redisService.delete(cacheKey);
        System.out.println(">>> [Redis] 用户Cookie已删除: userId=" + userId);
    }

    public void clearSongCache(String id) {
        redisService.delete(redisService.generateCacheKey("song_detail", id));
        redisService.delete(redisService.generateCacheKey("lyric", id));
        System.out.println(">>> [Redis] 歌曲缓存已清除: " + id);
    }

    public void clearPlaylistCache(String id) {
        redisService.delete(redisService.generateCacheKey("playlist_detail", id));
        System.out.println(">>> [Redis] 歌单缓存已清除: " + id);
    }
    
    /**
     * 获取私人FM
     * 接口地址: /personal_fm
     */
    public JsonNode getPersonalFM() {
        return callApi("/personal_fm", null);
    }
    
    /**
     * 获取每日推荐歌曲
     * 接口地址: /recommend/songs
     */
    public JsonNode getDailyRecommendSongs() {
        return callApi("/recommend/songs", null);
    }
    
    /**
     * 获取每日推荐歌单
     * 接口地址: /recommend/resource
     */
    public JsonNode getDailyRecommendPlaylists() {
        return callApi("/recommend/resource", null);
    }
    
    /**
     * 获取相似歌曲
     * 接口地址: /simi/song
     */
    public JsonNode getSimilarSongs(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/simi/song", params);
    }
    
    /**
     * 获取相似歌单
     * 接口地址: /simi/playlist
     */
    public JsonNode getSimilarPlaylists(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/simi/playlist", params);
    }
    
    /**
     * 获取歌曲相关视频/Mlog
     * 接口地址: /mlog/music/rcmd
     */
    public JsonNode getMusicRelatedVideos(String songid, String mvid, Integer limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("songid", songid);
        if (mvid != null && !mvid.isEmpty()) {
            params.put("mvid", mvid);
        }
        params.put("limit", limit != null ? limit : 10);
        
        return callApi("/mlog/music/rcmd", params);
    }
    
    /**
     * 获取歌手MV
     * 接口地址: /artist/mv
     */
    public JsonNode getArtistMV(String id, Integer limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("limit", limit != null ? limit : 12);
        
        return callApi("/artist/mv", params);
    }
    
    /**
     * 获取相似MV
     * 接口地址: /simi/mv
     */
    public JsonNode getSimiMV(String mvid) {
        Map<String, Object> params = new HashMap<>();
        params.put("mvid", mvid);
        
        return callApi("/simi/mv", params);
    }
    
    /**
     * 获取MV详情
     * 接口地址: /mv/detail
     */
    public JsonNode getMvDetail(String mvid) {
        Map<String, Object> params = new HashMap<>();
        params.put("mvid", mvid);
        
        return callApi("/mv/detail", params);
    }
    
    /**
     * 获取MV播放地址
     * 接口地址: /mv/url
     */
    public JsonNode getMvUrl(String id, Integer r) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (r != null) {
            params.put("r", r);
        }
        
        return callApi("/mv/url", params);
    }
    
    /**
     * 获取音乐评论
     * 接口地址: /comment/music
     */
    public JsonNode getMusicComments(String id, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("limit", limit != null ? limit : 20);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/comment/music", params);
    }
    
    /**
     * 获取歌单评论
     * 接口地址: /comment/playlist
     */
    public JsonNode getPlaylistComments(String id, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("limit", limit != null ? limit : 20);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/comment/playlist", params);
    }
    
    /**
     * 获取热门评论
     * 接口地址: /comment/hot
     */
    public JsonNode getHotComments(String id, Integer type, Integer limit, Integer offset, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("type", type != null ? type : 0);
        params.put("limit", limit != null ? limit : 20);
        params.put("offset", offset != null ? offset : 0);
        
        return callApiWithCookie("/comment/hot", params, cookie);
    }
    
    /**
     * 获取楼层评论
     * 接口地址: /comment/floor
     */
    public JsonNode getFloorComments(String parentCommentId, String id, Integer type, Integer limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("parentCommentId", parentCommentId);
        params.put("id", id);
        params.put("type", type != null ? type : 0);
        params.put("limit", limit != null ? limit : 20);
        
        return callApi("/comment/floor", params);
    }
    
    /**
     * 给评论点赞
     * 接口地址: /comment/like
     */
    public JsonNode likeComment(String id, String cid, Integer t, Integer type, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("cid", cid);
        params.put("t", t);
        params.put("type", type != null ? type : 0);
        
        return callApiWithCookie("/comment/like", params, cookie);
    }
    
    /**
     * 抱一抱评论
     * 接口地址: /hug/comment
     */
    public JsonNode hugComment(String uid, String cid, String sid, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("cid", cid);
        params.put("sid", sid);
        
        return callApiWithCookie("/hug/comment", params, cookie);
    }
    
    /**
     * 获取评论抱一抱列表
     * 接口地址: /comment/hug/list
     */
    public JsonNode getHugCommentList(String uid, String cid, String sid, Integer page, Integer pageSize, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("cid", cid);
        params.put("sid", sid);
        if (page != null) params.put("page", page);
        if (pageSize != null) params.put("pageSize", pageSize);
        
        return callApiWithCookie("/comment/hug/list", params, cookie);
    }
    
    /**
     * 发送评论
     * 接口地址: /comment
     */
    public JsonNode sendComment(Integer t, Integer type, String id, String content, String commentId, String threadId, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("t", t);
        params.put("type", type != null ? type : 0);
        if (id != null) params.put("id", id);
        params.put("content", content);
        if (commentId != null) params.put("commentId", commentId);
        if (threadId != null) params.put("threadId", threadId);
        
        return callApiWithCookie("/comment", params, cookie);
    }
    
    /**
     * 删除评论
     * 接口地址: /comment
     */
    public JsonNode deleteComment(Integer type, String id, String content, String commentId, String threadId, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("t", 0);
        params.put("type", type != null ? type : 0);
        if (id != null) params.put("id", id);
        if (content != null) params.put("content", content);
        if (commentId != null) params.put("commentId", commentId);
        if (threadId != null) params.put("threadId", threadId);
        
        return callApiWithCookie("/comment", params, cookie);
    }
    
    /**
     * 检查音乐是否可用
     * 接口地址: /check/music
     */
    public JsonNode checkMusic(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/check/music", params);
    }
    
    /**
     * 获取音乐音质详情
     * 接口地址: /song/music/detail
     */
    public JsonNode getSongMusicDetail(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        
        return callApi("/song/music/detail", params);
    }
    
    /**
     * 获取客户端歌曲下载链接 - 新版
     * 接口地址: /song/download/url/v1
     */
    public JsonNode getSongDownloadUrlV1(String id, String level) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("level", level != null ? level : "hires");
        
        return callApi("/song/download/url/v1", params);
    }
    
    /**
     * 获取用户歌单
     * 接口地址: /user/playlist
     */
    public JsonNode getUserPlaylists(String uid, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("limit", limit != null ? limit : 30);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/user/playlist", params);
    }
    
    /**
     * 获取用户听歌排行
     * 接口地址: /user/record
     */
    public JsonNode getUserRecord(String uid, String type) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("type", type != null ? type : "0"); // 0: 所有时间 1: 最近一周
        
        return callApi("/user/record", params);
    }
    
    /**
     * 获取用户听歌排行（带Cookie）
     * 接口地址: /user/record
     */
    public JsonNode getUserRecord(String uid, String type, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("type", type != null ? type : "0"); // 0: 所有时间 1: 最近一周
        
        if (cookie != null && !cookie.isEmpty()) {
            String essentialCookie = extractEssentialCookie(cookie);
            return callApiWithCookie("/user/record", params, essentialCookie);
        }
        return callApi("/user/record", params);
    }
    
    /**
     * 获取用户关注列表
     * 接口地址: /user/follows
     */
    public JsonNode getUserFollows(String uid, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("limit", limit != null ? limit : 30);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/user/follows", params);
    }
    
    /**
     * 获取用户粉丝列表
     * 接口地址: /user/followeds
     */
    public JsonNode getUserFolloweds(String uid, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("limit", limit != null ? limit : 30);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/user/followeds", params);
    }
    
    /**
     * 获取用户动态
     * 接口地址: /user/event
     */
    public JsonNode getUserEvents(String uid, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        params.put("limit", limit != null ? limit : 30);
        params.put("offset", offset != null ? offset : 0);
        
        return callApi("/user/event", params);
    }
    
    /**
     * 获取用户听歌足迹
     * 接口地址: /listen/data/total
     */
    public JsonNode getListenDataTotal() {
        return callApi("/listen/data/total", null);
    }
    
    /**
     * 获取用户听歌报告
     * 接口地址: /listen/data/report
     */
    public JsonNode getListenDataReport(String type, Long endTime) {
        Map<String, Object> params = new HashMap<>();
        params.put("type", type); // week, month, year
        if (endTime != null) {
            params.put("endTime", endTime);
        }
        
        return callApi("/listen/data/report", params);
    }
    
    /**
     * 获取年度听歌报告
     * 接口地址: /summary/annual
     */
    public JsonNode getAnnualSummary(Integer year) {
        Map<String, Object> params = new HashMap<>();
        params.put("year", year != null ? year : 2024);
        
        return callApi("/summary/annual", params);
    }
    
    // ==================== 登录注册相关接口 ====================
    
    /**
     * 手机登录
     * 接口地址: /login/cellphone
     * 【修复】返回包含 Cookie 的完整响应
     */
    public JsonNode loginByPhone(String phone, String password, String captcha, String countrycode, String md5_password) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        // 如果有验证码，优先使用验证码登录，不使用密码
        if (captcha != null && !captcha.isEmpty()) {
            params.put("captcha", captcha);
        } else if (password != null && !password.isEmpty()) {
            params.put("password", password);
        }
        params.put("countrycode", countrycode != null ? countrycode : "86");
        if (md5_password != null) {
            params.put("md5_password", md5_password);
        }

        return callLoginApi("/login/cellphone", params);
    }

    /**
     * 邮箱登录
     * 接口地址: /login
     * 【修复】返回包含 Cookie 的完整响应
     */
    public JsonNode loginByEmail(String email, String password, String md5_password) {
        Map<String, Object> params = new HashMap<>();
        params.put("email", email);
        if (password != null) {
            params.put("password", password);
        }
        if (md5_password != null) {
            params.put("md5_password", md5_password);
        }

        return callLoginApi("/login", params);
    }

    /**
     * 【新增】登录专用 API 调用，返回包含 Cookie 的响应
     */
    private JsonNode callLoginApi(String endpoint, Map<String, Object> params) {
        try {
            // 1. 确定请求方法 (登录接口都是 POST)
            HttpMethod method = HttpMethod.POST;

            // 2. 设置请求头
            HttpHeaders headers = new HttpHeaders();
            headers.set("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36");
            headers.set("Accept", "application/json, text/plain, */*");
            headers.set("Accept-Language", "zh-CN,zh;q=0.9,en;q=0.8");
            headers.set("Referer", "https://music.163.com/");

            // 3. 构建 URL
            URI finalUri = URI.create(apiBaseUrl + endpoint);
            System.out.println("[Login] 请求: " + method + " -> " + finalUri);

            // 4. 设置 Content-Type 和请求体
            headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);
            StringBuilder formData = new StringBuilder();
            if (params != null) {
                for (Map.Entry<String, Object> entry : params.entrySet()) {
                    if (entry.getValue() != null) {
                        if (formData.length() > 0) formData.append("&");
                        formData.append(URLEncoder.encode(entry.getKey(), "UTF-8"))
                                .append("=")
                                .append(URLEncoder.encode(entry.getValue().toString(), "UTF-8"));
                    }
                }
            }

            HttpEntity<String> entity = new HttpEntity<>(formData.toString(), headers);

            // 5. 发起请求
            ResponseEntity<String> response = restTemplate.exchange(finalUri, method, entity, String.class);

            // 6. 解析响应
            if (response.getStatusCode() == HttpStatus.OK) {
                JsonNode result = objectMapper.readTree(response.getBody());

                // 7. 【关键】从响应头中提取 Set-Cookie
                StringBuilder cookieBuilder = new StringBuilder();
                if (response.getHeaders().containsKey("Set-Cookie")) {
                    for (String cookie : response.getHeaders().get("Set-Cookie")) {
                        if (cookieBuilder.length() > 0) cookieBuilder.append("; ");
                        // 提取 key=value 部分（去掉 Path, Expires 等属性）
                        String[] parts = cookie.split(";");
                        if (parts.length > 0) {
                            cookieBuilder.append(parts[0].trim());
                        }
                    }
                }

                String cookie = cookieBuilder.toString();
                System.out.println("[Login] 获取到 Cookie，长度: " + cookie.length());

                // 8. 将 Cookie 添加到响应中
                if (result instanceof ObjectNode) {
                    ((ObjectNode) result).put("cookie", cookie);
                }

                return result;
            } else {
                return objectMapper.readTree("{\"code\":" + response.getStatusCodeValue() + ", \"msg\":\"登录请求失败\"}");
            }

        } catch (Exception e) {
            System.err.println("[Login] 登录请求异常: " + e.getMessage());
            try {
                return objectMapper.readTree("{\"code\":500, \"msg\":\"服务器内部错误\"}");
            } catch (Exception ex) { return null; }
        }
    }
    
    /**
     * 获取二维码key
     * 接口地址: /login/qr/key
     */
    public JsonNode getQRCodeKey() {
        return callApi("/login/qr/key", null);
    }
    
    /**
     * 生成二维码
     * 接口地址: /login/qr/create
     */
    public JsonNode createQRCode(String key, Boolean qrimg) {
        Map<String, Object> params = new HashMap<>();
        params.put("key", key);
        params.put("qrimg", qrimg != null ? qrimg : true);
        
        return callApi("/login/qr/create", params);
    }
    
    /**
     * 检查二维码状态
     * 接口地址: /login/qr/check
     */
    public JsonNode checkQRCodeStatus(String key) {
        System.out.println("=== checkQRCodeStatus 开始 ===");
        System.out.println("请求参数 key: " + key);
        
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("key", key);
            // 添加timestamp参数，防止缓存
            params.put("timestamp", System.currentTimeMillis());
            
            System.out.println("准备调用网易云API: /login/qr/check");
            JsonNode result = callApi("/login/qr/check", params);
            
            System.out.println("网易云API返回结果: " + result);
            
            if (result != null) {
                System.out.println("result的所有字段:");
                Iterator<Map.Entry<String, JsonNode>> fields = result.fields();
                while (fields.hasNext()) {
                    Map.Entry<String, JsonNode> field = fields.next();
                    System.out.println("  " + field.getKey() + " = " + field.getValue());
                }
                
                if (result.has("code")) {
                    System.out.println("result.code = " + result.get("code"));
                }
                if (result.has("data")) {
                    System.out.println("result.data = " + result.get("data"));
                    JsonNode data = result.get("data");
                    if (data.has("code")) {
                        System.out.println("result.data.code = " + data.get("code"));
                    }
                }
            } else {
                System.out.println("✗ 网易云API返回null");
            }
            System.out.println("=== checkQRCodeStatus 结束 ===");
            
            return result;
        } catch (Exception e) {
            System.out.println("✗ checkQRCodeStatus 发生异常:");
            e.printStackTrace();
            System.out.println("=== checkQRCodeStatus 异常结束 ===");
            return null;
        }
    }
    
    /**
     * 游客登录
     * 接口地址: /register/anonimous
     */
    public JsonNode guestLogin() {
        return callApi("/register/anonimous", null);
    }
    
    /**
     * 刷新登录状态
     * 接口地址: /login/refresh
     */
    public JsonNode refreshLogin() {
        return callApi("/login/refresh", null);
    }
    
    /**
     * 发送验证码
     * 接口地址: /captcha/sent
     */
    public JsonNode sendCaptcha(String phone, String ctcode) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        params.put("ctcode", ctcode != null ? ctcode : "86");
        
        return callApi("/captcha/sent", params);
    }
    
    /**
     * 验证验证码
     * 接口地址: /captcha/verify
     */
    public JsonNode verifyCaptcha(String phone, String captcha, String ctcode) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        params.put("captcha", captcha);
        params.put("ctcode", ctcode != null ? ctcode : "86");
        
        return callApi("/captcha/verify", params);
    }
    
    /**
     * 手机注册
     * 接口地址: /register/cellphone
     */
    public JsonNode registerByPhone(String phone, String password, String captcha, String nickname, String countrycode) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        params.put("password", password);
        params.put("captcha", captcha);
        params.put("nickname", nickname);
        params.put("countrycode", countrycode != null ? countrycode : "86");
        
        return callApi("/register/cellphone", params);
    }
    
    /**
     * 邮箱注册
     * 接口地址: /register
     */
    public JsonNode registerByEmail(String email, String password, String nickname) {
        Map<String, Object> params = new HashMap<>();
        params.put("email", email);
        params.put("password", password);
        params.put("nickname", nickname);
        
        return callApi("/register", params);
    }
    
    /**
     * 检测手机号是否已注册
     * 接口地址: /cellphone/existence/check
     */
    public JsonNode checkPhoneExistence(String phone, String countrycode) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        params.put("countrycode", countrycode != null ? countrycode : "86");
        
        return callApi("/cellphone/existence/check", params);
    }
    
    /**
     * 初始化昵称
     * 接口地址: /activate/init/profile
     */
    public JsonNode initProfile(String nickname) {
        Map<String, Object> params = new HashMap<>();
        params.put("nickname", nickname);
        
        return callApi("/activate/init/profile", params);
    }
    
    /**
     * 检测昵称是否重复
     * 接口地址: /nickname/check
     */
    public JsonNode checkNickname(String nickname) {
        Map<String, Object> params = new HashMap<>();
        params.put("nickname", nickname);
        
        return callApi("/nickname/check", params);
    }
    
    /**
     * 更换绑定手机
     * 接口地址: /rebind
     */
    public JsonNode rebindPhone(String phone, String oldcaptcha, String captcha, String ctcode) {
        Map<String, Object> params = new HashMap<>();
        params.put("phone", phone);
        params.put("oldcaptcha", oldcaptcha);
        params.put("captcha", captcha);
        params.put("ctcode", ctcode != null ? ctcode : "86");
        
        return callApi("/rebind", params);
    }
    
    /**
     * 退出登录
     * 接口地址: /logout
     */
    public JsonNode logout() {
        return callApi("/logout", null);
    }
    
    /**
     * 获取登录状态
     * 接口地址: /login/status
     */
    public JsonNode getLoginStatus() {
        return getLoginStatus(null);
    }
    
    /**
     * 获取登录状态（带Cookie）
     * 接口地址: /login/status
     * @param cookie 用户Cookie
     */
    public JsonNode getLoginStatus(String cookie) {
        if (cookie != null && !cookie.isEmpty()) {
            String essentialCookie = extractEssentialCookie(cookie);
            return callApiWithCookie("/login/status", null, essentialCookie);
        } else {
            return callApi("/login/status", null);
        }
    }

    /**
     * 获取用户详情
     * 接口地址: /user/detail
     */
    public JsonNode getUserDetail(String uid) {
        return getUserDetail(uid, null);
    }
    
    /**
     * 获取用户详情（带Cookie）
     * 接口地址: /user/detail
     * @param uid 用户ID
     * @param cookie 用户Cookie
     */
    public JsonNode getUserDetail(String uid, String cookie) {
        if (cookie != null && !cookie.isEmpty()) {
            String essentialCookie = extractEssentialCookie(cookie);
            return callApiWithCookie("/user/detail", Map.of("uid", uid), essentialCookie);
        } else {
            Map<String, Object> params = new HashMap<>();
            params.put("uid", uid);
            return callApi("/user/detail", params);
        }
    }

    /**
     * 获取账号信息
     * 接口地址: /user/account
     */
    public JsonNode getUserAccount() {
        return callApi("/user/account", null);
    }

    /**
     * 获取用户信息统计
     * 接口地址: /user/subcount
     */
    public JsonNode getUserSubcount() {
        return callApi("/user/subcount", null);
    }

    /**
     * 获取用户等级信息
     * 接口地址: /user/level
     */
    public JsonNode getUserLevel() {
        return callApi("/user/level", null);
    }

    /**
     * 获取私信和通知数量
     * 接口地址: /pl/count
     */
    public JsonNode getPrivateLetterCount() {
        return callApi("/pl/count", null);
    }
    
    /**
     * 更新用户信息
     * 接口地址: /user/update
     */
    public JsonNode updateUserInfo(String gender, String birthday, String nickname, 
                                   String province, String city, String signature, String cookie) {
        Map<String, Object> params = new HashMap<>();
        if (gender != null) {
            params.put("gender", gender);
        }
        if (birthday != null) {
            params.put("birthday", birthday);
        }
        if (nickname != null) {
            params.put("nickname", nickname);
        }
        if (province != null) {
            params.put("province", province);
        }
        if (city != null) {
            params.put("city", city);
        }
        if (signature != null) {
            params.put("signature", signature);
        }
        
        return callApiWithCookie("/user/update", params, cookie);
    }
    
    /**
     * 上传头像
     * 接口地址: /avatar/upload
     */
    public JsonNode uploadAvatar(String imgSize, String imgX, String imgY, MultipartFile imgFile, String cookie) {
        try {
            Map<String, Object> params = new HashMap<>();
            if (imgSize != null) {
                params.put("imgSize", imgSize);
            }
            if (imgX != null) {
                params.put("imgX", imgX);
            }
            if (imgY != null) {
                params.put("imgY", imgY);
            }
            
            // 使用multipart/form-data上传文件
            String url = apiBaseUrl + "/avatar/upload";
            
            // 构建multipart请求
            HttpClient httpClient = HttpClientBuilder.create().build();
            HttpPost httpPost = new HttpPost(url);
            
            // 设置请求头
            httpPost.setHeader("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
            httpPost.setHeader("Accept", "application/json");
            
            // 设置Cookie
            if (cookie != null && !cookie.isEmpty()) {
                String cleanedCookie = cleanCookie(cookie);
                httpPost.setHeader("Cookie", cleanedCookie);
                System.out.println("设置Cookie到请求头: " + cleanedCookie.substring(0, Math.min(50, cleanedCookie.length())) + "...");
            }
            
            MultipartEntityBuilder builder = MultipartEntityBuilder.create();
            builder.addBinaryBody("imgFile", imgFile.getInputStream(), 
                              ContentType.MULTIPART_FORM_DATA, 
                              imgFile.getOriginalFilename());
            
            for (Map.Entry<String, Object> entry : params.entrySet()) {
                builder.addTextBody(entry.getKey(), entry.getValue().toString());
            }
            
            httpPost.setEntity(builder.build());
            
            HttpResponse response = httpClient.execute(httpPost);
            String responseBody = EntityUtils.toString(response.getEntity(), "UTF-8");
            
            ObjectMapper mapper = new ObjectMapper();
            return mapper.readTree(responseBody);
            
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * 新建歌单
     * 接口地址: /playlist/create
     */
    public JsonNode createPlaylist(String name, String privacy, String type) {
        Map<String, Object> params = new HashMap<>();
        params.put("name", name);
        if (privacy != null) {
            params.put("privacy", privacy);
        }
        if (type != null) {
            params.put("type", type);
        }
        return callApi("/playlist/create", params);
    }
    
    /**
     * 删除歌单
     * 接口地址: /playlist/delete
     */
    public JsonNode deletePlaylist(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/playlist/delete", params);
    }
    
    /**
     * 添加/删除歌曲到歌单
     * 接口地址: /playlist/tracks
     * @param op 操作类型：add-添加，del-删除
     * @param pid 歌单ID
     * @param tracks 歌曲ID，多个用逗号隔开
     */
    public JsonNode updatePlaylistTracks(String op, String pid, String tracks) {
        return updatePlaylistTracks(op, pid, tracks, null);
    }
    
    /**
     * 添加/删除歌曲到歌单（带Cookie）
     * 接口地址: /playlist/tracks
     * @param op 操作类型：add-添加，del-删除
     * @param pid 歌单ID
     * @param tracks 歌曲ID，多个用逗号隔开
     * @param cookie 用户Cookie
     */
    public JsonNode updatePlaylistTracks(String op, String pid, String tracks, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("op", op);
        params.put("pid", pid);
        params.put("tracks", tracks);
        params.put("timestamp", System.currentTimeMillis());
        
        if (cookie != null && !cookie.isEmpty()) {
            String essentialCookie = extractEssentialCookie(cookie);
            return callApiWithCookie("/playlist/tracks", params, essentialCookie);
        } else {
            return callApi("/playlist/tracks", params);
        }
    }
    
    /**
     * 收藏/取消收藏歌单
     * 接口地址: /playlist/subscribe
     */
    public JsonNode subscribePlaylist(String t, String id, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("t", t);
        params.put("id", id);
        params.put("timestamp", System.currentTimeMillis());
        System.out.println("调用收藏歌单API，Cookie: " + (cookie != null && !cookie.isEmpty() ? "存在 (" + cookie.length() + " 字符)" : "不存在"));
        
        if (cookie != null && !cookie.isEmpty()) {
            System.out.println("Cookie完整内容: " + cookie);
            
            String essentialCookie = extractEssentialCookie(cookie);
            System.out.println("提取的必要Cookie: " + essentialCookie);
            return callApiWithCookie("/playlist/subscribe", params, essentialCookie);
        } else {
            return callApiWithCookie("/playlist/subscribe", params, null);
        }
    }
    
    private String extractEssentialCookie(String fullCookie) {
        StringBuilder essentialCookie = new StringBuilder();
        String[] cookieParts = fullCookie.split(";");
        for (String part : cookieParts) {
            part = part.trim();
            if (part.startsWith("MUSIC_R_T=") || part.startsWith("MUSIC_A_T=") || 
                part.startsWith("MUSIC_U=") || part.startsWith("MUSIC_R_U=") || part.startsWith("__csrf=")) {
                if (essentialCookie.length() > 0) {
                    essentialCookie.append("; ");
                }
                essentialCookie.append(part);
            }
        }
        return essentialCookie.toString();
    }
    
    /**
     * 获取歌单收藏者
     * 接口地址: /playlist/subscribers
     */
    public JsonNode getPlaylistSubscribers(String id, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (limit != null) {
            params.put("limit", limit);
        }
        if (offset != null) {
            params.put("offset", offset);
        }
        return callApi("/playlist/subscribers", params);
    }
    
    /**
     * 获取专辑收藏者
     * 接口地址: /album/subscribers
     */
    public JsonNode getAlbumSubscribers(String id, Integer limit, Integer offset) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (limit != null) {
            params.put("limit", limit);
        }
        if (offset != null) {
            params.put("offset", offset);
        }
        return callApi("/album/subscribers", params);
    }
    
    
    /**
     * 收藏视频到视频歌单
     * 接口地址: /playlist/track/add
     */
    public JsonNode addVideoToPlaylist(String pid, String ids) {
        Map<String, Object> params = new HashMap<>();
        params.put("pid", pid);
        params.put("ids", ids);
        return callApi("/playlist/track/add", params);
    }
    
    /**
     * 删除视频歌单里的视频
     * 接口地址: /playlist/track/delete
     */
    public JsonNode deleteVideoFromPlaylist(String pid, String ids) {
        Map<String, Object> params = new HashMap<>();
        params.put("pid", pid);
        params.put("ids", ids);
        return callApi("/playlist/track/delete", params);
    }
    
    /**
     * 获取最近播放的视频
     * 接口地址: /playlist/video/recent
     */
    public JsonNode getRecentVideos() {
        return callApi("/playlist/video/recent", null);
    }
    
    /**
     * 更新歌单
     * 接口地址: /playlist/update
     */
    public JsonNode updatePlaylist(String id, String name, String desc, String tags) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (name != null) {
            params.put("name", name);
        }
        if (desc != null) {
            params.put("desc", desc);
        }
        if (tags != null) {
            params.put("tags", tags);
        }
        return callApi("/playlist/update", params);
    }
    
    /**
     * 更新歌单描述
     * 接口地址: /playlist/desc/update
     */
    public JsonNode updatePlaylistDesc(String id, String desc) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("desc", desc);
        return callApi("/playlist/desc/update", params);
    }
    
    /**
     * 更新歌单名
     * 接口地址: /playlist/name/update
     */
    public JsonNode updatePlaylistName(String id, String name) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("name", name);
        return callApi("/playlist/name/update", params);
    }
    
    /**
     * 更新歌单标签
     * 接口地址: /playlist/tags/update
     */
    public JsonNode updatePlaylistTags(String id, String tags) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        params.put("tags", tags);
        return callApi("/playlist/tags/update", params);
    }
    
    /**
     * 歌单封面上传
     * 接口地址: /playlist/cover/update
     */
    public JsonNode updatePlaylistCover(String id, String imgSize, String imgX, String imgY, MultipartFile imgFile) {
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("id", id);
            if (imgSize != null) {
                params.put("imgSize", imgSize);
            }
            if (imgX != null) {
                params.put("imgX", imgX);
            }
            if (imgY != null) {
                params.put("imgY", imgY);
            }
            
            String url = apiBaseUrl + "/playlist/cover/update";
            
            HttpClient httpClient = HttpClientBuilder.create().build();
            HttpPost httpPost = new HttpPost(url);
            
            MultipartEntityBuilder builder = MultipartEntityBuilder.create();
            builder.addTextBody("id", id);
            if (imgFile != null) {
                builder.addBinaryBody("imgFile", imgFile.getInputStream(), 
                                  ContentType.MULTIPART_FORM_DATA, 
                                  imgFile.getOriginalFilename());
            }
            if (imgSize != null) {
                builder.addTextBody("imgSize", imgSize);
            }
            if (imgX != null) {
                builder.addTextBody("imgX", imgX);
            }
            if (imgY != null) {
                builder.addTextBody("imgY", imgY);
            }
            
            httpPost.setEntity(builder.build());
            
            HttpResponse response = httpClient.execute(httpPost);
            String responseBody = EntityUtils.toString(response.getEntity(), "UTF-8");
            
            ObjectMapper mapper = new ObjectMapper();
            return mapper.readTree(responseBody);
            
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * 调整歌单顺序
     * 接口地址: /playlist/order/update
     */
    public JsonNode updatePlaylistOrder(String ids) {
        Map<String, Object> params = new HashMap<>();
        params.put("ids", ids);
        return callApi("/playlist/order/update", params);
    }
    
    /**
     * 调整歌曲顺序
     * 接口地址: /song/order/update
     */
    public JsonNode updateSongOrder(String pid, String ids) {
        Map<String, Object> params = new HashMap<>();
        params.put("pid", pid);
        params.put("ids", ids);
        return callApi("/song/order/update", params);
    }

    public JsonNode getRecentSongs(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/song", params);
    }

    public JsonNode getRecentVideos(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/video", params);
    }

    public JsonNode getRecentVoices(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/voice", params);
    }

    public JsonNode getRecentPlaylists(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/playlist", params);
    }

    public JsonNode getRecentAlbums(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/album", params);
    }

    public JsonNode getRecentDjs(String limit) {
        Map<String, Object> params = new HashMap<>();
        if (limit != null) {
            params.put("limit", limit);
        }
        return callApi("/record/recent/dj", params);
    }

    /**
     * 获取乐谱列表
     * 接口地址: /sheet/list
     */
    public JsonNode getSheetList(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/sheet/list", params);
    }

    /**
     * 获取乐谱预览
     * 接口地址: /sheet/preview
     */
    public JsonNode getSheetPreview(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/sheet/preview", params);
    }

    /**
     * 获取歌手描述
     * 接口地址: /artist/desc
     */
    public JsonNode getArtistDesc(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/artist/desc", params);
    }

    /**
     * 获取歌曲音乐百科简要信息
     * 接口地址: /song/wiki/summary
     */
    public JsonNode getSongWikiSummary(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/song/wiki/summary", params);
    }

    /**
     * 获取最近5个听了这首歌的用户
     * 接口地址: /simi/user
     */
    public JsonNode getSimiUser(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/simi/user", params);
    }

    /**
     * 获取用户历史评论
     * 接口地址: /user/comment/history
     */
    public JsonNode getUserCommentHistory(String uid, Integer limit, Long time, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("uid", uid);
        if (limit != null) {
            params.put("limit", limit);
        }
        if (time != null && time > 0) {
            params.put("time", time);
        }
        return callApiWithCookie("/user/comment/history", params, cookie);
    }

    /**
     * 听歌识曲
     * 接口地址: /audio/match
     * 【最终修复】手动拼接 URL，使用 URI.create 绕过 Spring 自动编码
     */
    public JsonNode audioMatch(String duration, String audioFP, String cookie) {
        System.out.println(">>> [AudioMatch] 指纹长度: " + (audioFP != null ? audioFP.length() : 0));
        
        try {
            // 【最终修复】手动编码并拼接 URL
            // 使用 URLEncoder 编码指纹，确保 + 号变成 %2B
            String encodedFP = URLEncoder.encode(audioFP, StandardCharsets.UTF_8);
            
            String finalUrl = apiBaseUrl + "/audio/match?duration=" + duration 
                          + "&audioFP=" + encodedFP;
            
            // 【关键】使用 URI.create 绕过 Spring 的自动二次编码
            URI uri = URI.create(finalUrl);
            
            System.out.println(">>> [识曲最终修复] 最终请求 URI: " + uri);
            System.out.println(">>> [识曲最终修复] 检查 + 号是否编码为 %2B: " + finalUrl.contains("+"));
            
            HttpHeaders headers = new HttpHeaders();
            // 【关键】识曲必须保持"纯净"，不要带 cookie，不要带 realIP
            headers.set("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36");
            headers.set("Accept", "*/*");
            headers.set("Referer", "http://localhost:3000/audio_match_demo/index.html");
            
            // 【关键】发送空 Body 的 POST 请求
            HttpEntity<String> entity = new HttpEntity<>("", headers);
            
            ResponseEntity<String> response = restTemplate.exchange(
                uri,
                HttpMethod.POST,
                entity,
                String.class
            );
            
            System.out.println("[AudioMatch] Node.js 响应状态: " + response.getStatusCode());
            
            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                return objectMapper.readTree(response.getBody());
            }
            
            return null;
        } catch (Exception e) {
            System.err.println(">>> [AudioMatch] 请求失败: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    /**
     * 获取视频分类列表
     * 接口地址: /video/category/list
     */
    public JsonNode getVideoCategoryList() {
        return callApi("/video/category/list", null);
    }

    /**
     * 获取视频分组列表
     * 接口地址: /video/group/list
     */
    public JsonNode getVideoGroupList() {
        return callApi("/video/group/list", null);
    }

    /**
     * 获取视频分类列表（带缓存）
     */
    public JsonNode getVideoCategoryListWithCache() {
        String cacheKey = "video_category_list";
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 视频分类缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoCategoryList();
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 视频分类已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 获取视频分组列表（带缓存）
     */
    public JsonNode getVideoGroupListWithCache() {
        String cacheKey = "video_group_list";
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 视频分组缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoGroupList();
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 视频分组已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 获取视频标签/分类下的视频
     * 接口地址: /video/group
     */
    public JsonNode getVideoGroup(String id, Integer offset, String cookie) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (offset != null) {
            params.put("offset", offset);
        }
        return callApiWithCookie("/video/group", params, cookie);
    }

    /**
     * 获取推荐视频
     * 接口地址: /video/timeline/recommend
     */
    public JsonNode getVideoTimelineRecommend(Integer offset, String cookie) {
        Map<String, Object> params = new HashMap<>();
        if (offset != null) {
            params.put("offset", offset);
        }
        return callApiWithCookie("/video/timeline/recommend", params, cookie);
    }

    /**
     * 获取全部视频
     * 接口地址: /video/timeline/all
     */
    public JsonNode getVideoTimelineAll(Integer offset) {
        Map<String, Object> params = new HashMap<>();
        if (offset != null) {
            params.put("offset", offset);
        }
        return callApi("/video/timeline/all", params);
    }

    /**
     * 获取视频标签下的视频（带缓存）
     */
    public JsonNode getVideoGroupWithCache(String id, Integer offset, String cookie) {
        String cacheKey = redisService.generateCacheKey("video_group", id, String.valueOf(offset != null ? offset : 0));
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 视频列表缓存命中: groupId=" + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoGroup(id, offset, cookie);
        
        if (result != null && result.has("datas") && result.get("datas").isArray() && result.get("datas").size() > 0) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 视频列表已缓存: groupId=" + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 获取推荐视频（带缓存）
     */
    public JsonNode getVideoTimelineRecommendWithCache(Integer offset, String cookie) {
        String cacheKey = redisService.generateCacheKey("video_recommend", String.valueOf(offset != null ? offset : 0));
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 推荐视频缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoTimelineRecommend(offset, cookie);
        
        if (result != null && result.has("datas") && result.get("datas").isArray() && result.get("datas").size() > 0) {
            try {
                redisService.set(cacheKey, result.toString(), 30, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 推荐视频已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 获取全部视频（带缓存）
     */
    public JsonNode getVideoTimelineAllWithCache(Integer offset) {
        String cacheKey = redisService.generateCacheKey("video_all", String.valueOf(offset != null ? offset : 0));
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 全部视频缓存命中");
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoTimelineAll(offset);
        
        if (result != null && result.has("datas") && result.get("datas").isArray() && result.get("datas").size() > 0) {
            try {
                redisService.set(cacheKey, result.toString(), 30, TimeUnit.MINUTES);
                System.out.println(">>> [Redis] 全部视频已缓存");
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    /**
     * 获取视频详情
     * 接口地址: /video/detail
     */
    public JsonNode getVideoDetail(String id) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        return callApi("/video/detail", params);
    }

    /**
     * 获取视频播放地址
     * 接口地址: /video/url
     */
    public JsonNode getVideoUrl(String id, Integer resolution) {
        Map<String, Object> params = new HashMap<>();
        params.put("id", id);
        if (resolution != null) {
            params.put("resolution", resolution);
        }
        return callApi("/video/url", params);
    }

    /**
     * 获取视频详情（带缓存）
     */
    public JsonNode getVideoDetailWithCache(String id) {
        String cacheKey = redisService.generateCacheKey("video_detail", id);
        String cachedData = redisService.get(cacheKey);
        
        if (cachedData != null) {
            try {
                System.out.println(">>> [Redis] 视频详情缓存命中: " + id);
                return objectMapper.readTree(cachedData);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存解析失败: " + e.getMessage());
            }
        }
        
        JsonNode result = getVideoDetail(id);
        
        if (result != null && result.has("data")) {
            try {
                redisService.set(cacheKey, result.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [Redis] 视频详情已缓存: " + id);
            } catch (Exception e) {
                System.err.println(">>> [Redis] 缓存写入失败: " + e.getMessage());
            }
        }
        
        return result;
    }

    // ============================================
    // 分布式任务同步 - 跨机通知 PC-B 业务中心
    // ============================================

    /**
     * 向 PC-B 业务中心报告任务完成
     * 用于跨机同步用户任务状态
     *
     * @param userId 用户ID
     * @param taskType 任务类型
     */
    public void reportTaskFinished(String userId, String taskType) {
        // 指向 PC-B 的地址
        String pcBUrl = "http://192.168.2.185:8084/api/business/completeTask";

        Map<String, String> request = new HashMap<>();
        request.put("userId", userId);
        request.put("type", taskType);

        try {
            // 使用 RestTemplate 发送给 PC-B
            restTemplate.postForObject(pcBUrl, request, Map.class);
            System.out.println(">>> [分布式同步] 成功通知 PC-B 处理用户 " + userId + " 的任务");
        } catch (Exception e) {
            System.err.println(">>> [错误] 无法连接到 PC-B 业务中心: " + e.getMessage());
        }
    }

    /**
     * 向 PC-B 业务中心上报任务进度（带密钥验证）
     * 用于听歌任务等需要累加计数的场景
     *
     * @param userId 用户ID
     * @param taskTag 任务标签（如 LISTEN_SONG）
     * @return PC-B 返回的结果
     */
    public JsonNode reportTaskProgressToPCB(String userId, String taskTag) {
        // 指向 PC-B 的增加进度接口（带密钥防止伪造）
        String pcBUrl = "http://192.168.2.185:8084/api/business/task/addProgress" +
                        "?userId=" + userId +
                        "&taskTag=" + taskTag +
                        "&secret=MY_INTERNAL_TOKEN_123";

        try {
            System.out.println(">>> [分布式同步] 正在通知 PC-B 增加任务进度，用户: " + userId + ", 任务: " + taskTag);

            // 使用 RestTemplate 发送 POST 请求给 PC-B
            ResponseEntity<JsonNode> response = restTemplate.postForEntity(pcBUrl, null, JsonNode.class);

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                System.out.println(">>> [分布式同步] PC-B 响应成功: " + response.getBody());
                return response.getBody();
            } else {
                System.err.println(">>> [分布式同步] PC-B 响应异常，状态码: " + response.getStatusCode());
                return null;
            }
        } catch (Exception e) {
            System.err.println(">>> [错误] 无法连接到 PC-B 业务中心: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    /**
     * 转发 GET 请求到 PC-B
     * @param pcBUrl PC-B 的完整 URL
     * @return PC-B 返回的 JSON 数据
     */
    public JsonNode forwardToPCB(String pcBUrl) {
        try {
            System.out.println(">>> [转发] 转发 GET 请求到 PC-B: " + pcBUrl);

            ResponseEntity<JsonNode> response = restTemplate.getForEntity(pcBUrl, JsonNode.class);

            System.out.println(">>> [转发] PC-B 响应状态: " + response.getStatusCode());
            System.out.println(">>> [转发] PC-B 响应体: " + response.getBody());

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                return response.getBody();
            } else {
                System.err.println(">>> [转发] PC-B 响应异常，状态码: " + response.getStatusCode());
                return null;
            }
        } catch (Exception e) {
            System.err.println(">>> [转发] 请求 PC-B 失败: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    /**
     * 转发 POST 请求到 PC-B
     * @param pcBUrl PC-B 的完整 URL
     * @param requestData 请求数据
     * @return PC-B 返回的 JSON 数据
     */
    public JsonNode forwardToPCBPost(String pcBUrl, Map<String, Object> requestData) {
        try {
            System.out.println(">>> [转发] 转发 POST 请求到 PC-B: " + pcBUrl);
            System.out.println(">>> [转发] 请求数据: " + requestData);

            // 关键：确保以 JSON 格式发送
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(requestData, headers);

            ResponseEntity<String> response = restTemplate.postForEntity(pcBUrl, entity, String.class);

            System.out.println(">>> [转发] PC-B 响应状态: " + response.getStatusCode());
            System.out.println(">>> [转发] PC-B 响应体: " + response.getBody());

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                return objectMapper.readTree(response.getBody());
            } else {
                System.err.println(">>> [转发] PC-B 响应异常，状态码: " + response.getStatusCode());
                return null;
            }
        } catch (Exception e) {
            System.err.println(">>> [转发] 请求 PC-B 失败: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    /**
     * 直接从本机 Redis 读取排行榜（读操作，不经过 PC-B）
     * @param songId 歌曲ID
     * @return 前10名排行榜列表
     */
    public List<Map<String, Object>> getLocalLeaderboard(String songId) {
        try {
            String rankKey = "rank:song:" + songId;
            System.out.println(">>> [Redis] 读取本地排行榜: " + rankKey);

            // 从 Redis 获取前10名（带分数）
            Set<org.springframework.data.redis.core.ZSetOperations.TypedTuple<String>> range =
                redisTemplate.opsForZSet().reverseRangeWithScores(rankKey, 0, 9);

            if (range == null || range.isEmpty()) {
                System.out.println(">>> [Redis] 排行榜为空");
                return new java.util.ArrayList<>();
            }

            // 转换为前端易读的格式
            List<Map<String, Object>> leaderboard = new java.util.ArrayList<>();
            int rank = 1;
            for (org.springframework.data.redis.core.ZSetOperations.TypedTuple<String> tuple : range) {
                Map<String, Object> item = new HashMap<>();
                item.put("rank", rank++);
                item.put("userId", tuple.getValue());
                item.put("score", tuple.getScore() != null ? tuple.getScore().intValue() : 0);
                leaderboard.add(item);
            }

            System.out.println(">>> [Redis] 读取到 " + leaderboard.size() + " 条记录");
            return leaderboard;
        } catch (Exception e) {
            System.err.println(">>> [Redis] 读取排行榜失败: " + e.getMessage());
            e.printStackTrace();
            return new java.util.ArrayList<>();
        }
    }
}