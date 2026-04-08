package com.vibemusic.service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.fasterxml.jackson.databind.JsonNode;
import com.vibemusic.model.Music;

/**
 * 音乐资源管理服务
 * 处理音乐搜索、播放、收藏等功能
 */
@Service
public class MusicService {
    
    @Autowired
    private NeteaseApiService neteaseApiService;
    
    // 模拟音乐数据存储（实际项目中应使用数据库）
    private Map<Long, Music> musicStorage = new HashMap<>();
    private Map<Long, List<Long>> userFavorites = new HashMap<>();
    private Map<Long, List<Long>> userPlayHistory = new HashMap<>();
    
    /**
     * 搜索音乐
     */
    public List<Music> searchMusic(String keyword, Integer limit, Integer offset) {
        try {
            JsonNode result = neteaseApiService.searchMusicWithCache(keyword, limit, offset, 1);
            if (result != null && result.has("result") && result.get("result").has("songs")) {
                return parseSongsFromJson(result.get("result").get("songs"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }
    
    /**
     * 获取音乐详情
     */
    public Music getMusicDetail(String musicId) {
        try {
            JsonNode result = neteaseApiService.getSongDetail(musicId);
            if (result != null && result.has("songs") && result.get("songs").isArray()) {
                List<Music> songs = parseSongsFromJson(result.get("songs"));
                if (!songs.isEmpty()) {
                    return songs.get(0);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * 获取音乐播放URL
     */
    public String getMusicUrl(String musicId, String level) {
        try {
            JsonNode result = neteaseApiService.getSongUrlV1(musicId, level, null);
            if (result != null && result.has("data")) {
                JsonNode data = result.get("data");
                if (data.isArray() && data.size() > 0) {
                    JsonNode song = data.get(0);
                    if (song.has("url")) {
                        return song.get("url").asText();
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * 获取歌词
     */
    public String getLyric(String musicId) {
        try {
            JsonNode result = neteaseApiService.getLyric(musicId);
            if (result != null && result.has("lrc") && result.get("lrc").has("lyric")) {
                return result.get("lrc").get("lyric").asText();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * 获取推荐歌单
     */
    public List<Map<String, Object>> getRecommendPlaylists(Integer limit) {
        try {
            JsonNode result = neteaseApiService.getPersonalizedPlaylists(limit);
            if (result != null && result.has("result")) {
                return parsePlaylistsFromJson(result.get("result"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }
    
    /**
     * 获取新歌速递
     */
    public List<Music> getNewSongs(String type) {
        try {
            JsonNode result = neteaseApiService.getNewSongs(type);
            if (result != null && result.has("data")) {
                return parseSongsFromJson(result.get("data"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }
    
    /**
     * 获取排行榜
     */
    public List<Music> getTopList(String idx) {
        try {
            JsonNode result = neteaseApiService.getTopList(idx);
            if (result != null && result.has("playlist") && result.get("playlist").has("tracks")) {
                return parseSongsFromJson(result.get("playlist").get("tracks"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }
    
    /**
     * 获取热门搜索
     */
    public List<Map<String, Object>> getHotSearch() {
        try {
            JsonNode result = neteaseApiService.getHotSearchWithCache();
            if (result != null && result.has("data")) {
                return parseHotSearchFromJson(result.get("data"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }
    
    /**
     * 添加收藏
     */
    public boolean addFavorite(Long userId, String musicId) {
        try {
            Long musicIdLong = Long.parseLong(musicId);
            List<Long> favorites = userFavorites.computeIfAbsent(userId, k -> new ArrayList<>());
            
            if (!favorites.contains(musicIdLong)) {
                favorites.add(musicIdLong);
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    /**
     * 移除收藏
     */
    public boolean removeFavorite(Long userId, String musicId) {
        try {
            Long musicIdLong = Long.parseLong(musicId);
            List<Long> favorites = userFavorites.get(userId);
            
            if (favorites != null) {
                return favorites.remove(musicIdLong);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    /**
     * 获取用户收藏列表
     */
    public List<Music> getUserFavorites(Long userId) {
        List<Music> favorites = new ArrayList<>();
        try {
            List<Long> favoriteIds = userFavorites.get(userId);
            if (favoriteIds != null) {
                for (Long musicId : favoriteIds) {
                    Music music = getMusicDetail(musicId.toString());
                    if (music != null) {
                        favorites.add(music);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return favorites;
    }
    
    /**
     * 检查是否已收藏
     */
    public boolean isFavorite(Long userId, String musicId) {
        try {
            Long musicIdLong = Long.parseLong(musicId);
            List<Long> favorites = userFavorites.get(userId);
            return favorites != null && favorites.contains(musicIdLong);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    /**
     * 添加播放历史
     */
    public void addPlayHistory(Long userId, String musicId) {
        try {
            Long musicIdLong = Long.parseLong(musicId);
            List<Long> history = userPlayHistory.computeIfAbsent(userId, k -> new ArrayList<>());
            
            // 移除已存在的记录（如果存在）
            history.remove(musicIdLong);
            // 添加到开头
            history.add(0, musicIdLong);
            
            // 限制历史记录数量
            if (history.size() > 100) {
                history = history.subList(0, 100);
                userPlayHistory.put(userId, history);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    /**
     * 获取播放历史
     */
    public List<Music> getPlayHistory(Long userId, Integer limit) {
        List<Music> history = new ArrayList<>();
        try {
            List<Long> historyIds = userPlayHistory.get(userId);
            if (historyIds != null) {
                int max = limit != null ? Math.min(limit, historyIds.size()) : historyIds.size();
                for (int i = 0; i < max; i++) {
                    Music music = getMusicDetail(historyIds.get(i).toString());
                    if (music != null) {
                        history.add(music);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return history;
    }
    
    // 辅助方法：解析歌曲JSON数据
    private List<Music> parseSongsFromJson(JsonNode songsNode) {
        List<Music> songs = new ArrayList<>();
        
        if (songsNode != null && songsNode.isArray()) {
            for (JsonNode songNode : songsNode) {
                Music music = new Music();
                
                // 【调试】打印原始 JSON 数据
                System.out.println(">>> [DEBUG] 原始歌曲 JSON: " + songNode.toString());
                
                if (songNode.has("id")) {
                    music.setId(songNode.get("id").asText());
                }
                if (songNode.has("name")) {
                    music.setTitle(songNode.get("name").asText());
                }
                if (songNode.has("ar")) {
                    JsonNode artists = songNode.get("ar");
                    System.out.println(">>> [DEBUG] artists 节点：" + artists.toString());
                    if (artists.isArray() && artists.size() > 0) {
                        music.setArtist(artists.get(0).get("name").asText());
                        System.out.println(">>> [DEBUG] 设置歌手：" + music.getArtist());
                    }
                }
                if (songNode.has("al")) {
                    JsonNode album = songNode.get("al");
                    System.out.println(">>> [DEBUG] album 节点：" + album.toString());
                    if (album.has("name")) {
                        music.setAlbum(album.get("name").asText());
                    }
                    if (album.has("picUrl")) {
                        music.setCoverUrl(album.get("picUrl").asText());
                    }
                }
                if (songNode.has("dt")) {
                    music.setDuration(songNode.get("dt").asInt() / 1000); // 转换为秒
                }
                
                // 设置默认值，避免前端收到 null
                if (music.getArtist() == null) {
                    System.out.println(">>> [DEBUG] 歌手为空，设置为默认值");
                    music.setArtist("未知歌手");
                }
                if (music.getAlbum() == null) {
                    System.out.println(">>> [DEBUG] 专辑为空，设置为默认值");
                    music.setAlbum("未知专辑");
                }
                if (music.getCoverUrl() == null) {
                    System.out.println(">>> [DEBUG] 封面为空，设置为默认图片");
                    // 使用默认封面图片
                    music.setCoverUrl("https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover%20placeholder&image_size=square");
                }
                
                System.out.println(">>> [DEBUG] 最终 Music 对象：" + music.toString());
                songs.add(music);
            }
        }
        
        return songs;
    }
    
    // 辅助方法：解析歌单JSON数据
    private List<Map<String, Object>> parsePlaylistsFromJson(JsonNode playlistsNode) {
        List<Map<String, Object>> playlists = new ArrayList<>();
        
        if (playlistsNode != null && playlistsNode.isArray()) {
            for (JsonNode playlistNode : playlistsNode) {
                Map<String, Object> playlist = new HashMap<>();
                
                if (playlistNode.has("id")) {
                    playlist.put("id", playlistNode.get("id").asText());
                }
                if (playlistNode.has("name")) {
                    playlist.put("name", playlistNode.get("name").asText());
                }
                if (playlistNode.has("picUrl")) {
                    playlist.put("coverUrl", playlistNode.get("picUrl").asText());
                }
                if (playlistNode.has("playCount")) {
                    playlist.put("playCount", playlistNode.get("playCount").asInt());
                }
                
                playlists.add(playlist);
            }
        }
        
        return playlists;
    }
    
    // 辅助方法：解析热门搜索JSON数据
    private List<Map<String, Object>> parseHotSearchFromJson(JsonNode hotSearchNode) {
        List<Map<String, Object>> hotSearches = new ArrayList<>();
        
        if (hotSearchNode != null && hotSearchNode.isArray()) {
            for (JsonNode searchNode : hotSearchNode) {
                Map<String, Object> search = new HashMap<>();
                
                if (searchNode.has("searchWord")) {
                    search.put("keyword", searchNode.get("searchWord").asText());
                }
                if (searchNode.has("score")) {
                    search.put("score", searchNode.get("score").asInt());
                }
                if (searchNode.has("content")) {
                    search.put("content", searchNode.get("content").asText());
                }
                
                hotSearches.add(search);
            }
        }
        
        return hotSearches;
    }
    
    /**
     * 添加音乐到存储
     */
    public boolean addMusic(Music music) {
        if (music == null || music.getId() == null) {
            return false;
        }
        try {
            Long musicId = Long.parseLong(music.getId());
            musicStorage.put(musicId, music);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 获取所有音乐
     */
    public List<Music> getAllMusic() {
        return new ArrayList<>(musicStorage.values());
    }
    
    /**
     * 初始化测试数据
     */
    public void initTestData() {
        System.out.println("音乐服务测试数据初始化完成");
    }
}