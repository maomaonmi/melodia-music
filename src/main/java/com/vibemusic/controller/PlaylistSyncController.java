package com.vibemusic.controller;

import java.util.concurrent.TimeUnit;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.model.ApiResponse;
import com.vibemusic.util.RedisService;

/**
 * 播放列表同步控制器
 * 用于 PCA 和 PCB 之间的播放列表同步
 */
@Controller
@RequestMapping("/api/playlist-sync")
@ResponseBody
public class PlaylistSyncController {

    @Autowired
    private RedisService redisService;

    private ObjectMapper objectMapper = new ObjectMapper();

    private static final String PLAYLIST_KEY_PREFIX = "music:playlist:";
    private static final String CURRENT_SONG_KEY_PREFIX = "music:current:";
    private static final String PLAYER_STATE_KEY_PREFIX = "music:state:";
    private static final long EXPIRE_TIME = 7; // 7天过期

    /**
     * 保存播放列表到 Redis
     * @param userId 用户ID
     * @param playlistJson 播放列表JSON
     * @param request HTTP请求
     * @return 保存结果
     */
    @PostMapping("/sync")
    public ApiResponse<Boolean> syncPlaylist(
            @RequestParam String userId,
            @RequestParam String playlistJson,
            @RequestParam(required = false) String currentSongJson,
            @RequestParam(required = false) Integer currentIndex,
            @RequestParam(required = false) Boolean isPlaying,
            HttpServletRequest request) {
        try {
            // 保存播放列表
            String playlistKey = PLAYLIST_KEY_PREFIX + userId;
            redisService.set(playlistKey, playlistJson, EXPIRE_TIME, TimeUnit.DAYS);

            // 保存当前播放歌曲
            if (currentSongJson != null) {
                String currentSongKey = CURRENT_SONG_KEY_PREFIX + userId;
                redisService.set(currentSongKey, currentSongJson, EXPIRE_TIME, TimeUnit.DAYS);
            }

            // 保存播放状态
            PlayerState state = new PlayerState();
            state.setCurrentIndex(currentIndex != null ? currentIndex : 0);
            state.setPlaying(isPlaying != null ? isPlaying : false);
            state.setTimestamp(System.currentTimeMillis());

            String stateKey = PLAYER_STATE_KEY_PREFIX + userId;
            redisService.set(stateKey, objectMapper.writeValueAsString(state), EXPIRE_TIME, TimeUnit.DAYS);

            System.out.println(">>> [PlaylistSync] 播放列表已同步到 Redis, userId=" + userId + ", 歌曲数=" + playlistJson.length());

            return ApiResponse.success(true);
        } catch (Exception e) {
            System.err.println(">>> [PlaylistSync] 同步失败: " + e.getMessage());
            return ApiResponse.fail("同步播放列表失败：" + e.getMessage());
        }
    }

    /**
     * 从 Redis 获取播放列表
     * @param userId 用户ID
     * @return 播放列表数据
     */
    @GetMapping("/get")
    public ApiResponse<PlaylistData> getPlaylist(@RequestParam String userId) {
        try {
            String playlistKey = PLAYLIST_KEY_PREFIX + userId;
            String currentSongKey = CURRENT_SONG_KEY_PREFIX + userId;
            String stateKey = PLAYER_STATE_KEY_PREFIX + userId;

            String playlistJson = redisService.get(playlistKey);
            String currentSongJson = redisService.get(currentSongKey);
            String stateJson = redisService.get(stateKey);

            if (playlistJson == null) {
                return ApiResponse.success(new PlaylistData());
            }

            PlaylistData data = new PlaylistData();
            data.setPlaylistJson(playlistJson);
            data.setCurrentSongJson(currentSongJson);

            if (stateJson != null) {
                PlayerState state = objectMapper.readValue(stateJson, PlayerState.class);
                data.setCurrentIndex(state.getCurrentIndex());
                data.setPlaying(state.isPlaying());
                data.setTimestamp(state.getTimestamp());
            }

            System.out.println(">>> [PlaylistSync] 播放列表已从 Redis 获取, userId=" + userId);

            return ApiResponse.success(data);
        } catch (Exception e) {
            System.err.println(">>> [PlaylistSync] 获取失败: " + e.getMessage());
            return ApiResponse.fail("获取播放列表失败：" + e.getMessage());
        }
    }

    /**
     * 更新当前播放歌曲
     * @param userId 用户ID
     * @param currentSongJson 当前歌曲JSON
     * @param currentIndex 当前索引
     * @param isPlaying 是否正在播放
     * @return 更新结果
     */
    @PostMapping("/current")
    public ApiResponse<Boolean> updateCurrentSong(
            @RequestParam String userId,
            @RequestParam String currentSongJson,
            @RequestParam int currentIndex,
            @RequestParam boolean isPlaying) {
        try {
            String currentSongKey = CURRENT_SONG_KEY_PREFIX + userId;
            String stateKey = PLAYER_STATE_KEY_PREFIX + userId;

            redisService.set(currentSongKey, currentSongJson, EXPIRE_TIME, TimeUnit.DAYS);

            PlayerState state = new PlayerState();
            state.setCurrentIndex(currentIndex);
            state.setPlaying(isPlaying);
            state.setTimestamp(System.currentTimeMillis());

            redisService.set(stateKey, objectMapper.writeValueAsString(state), EXPIRE_TIME, TimeUnit.DAYS);

            System.out.println(">>> [PlaylistSync] 当前歌曲已更新, userId=" + userId + ", index=" + currentIndex);

            return ApiResponse.success(true);
        } catch (Exception e) {
            return ApiResponse.fail("更新当前歌曲失败：" + e.getMessage());
        }
    }

    /**
     * 播放列表数据类
     */
    public static class PlaylistData {
        private String playlistJson;
        private String currentSongJson;
        private Integer currentIndex;
        private Boolean isPlaying;
        private Long timestamp;

        // Getters and Setters
        public String getPlaylistJson() { return playlistJson; }
        public void setPlaylistJson(String playlistJson) { this.playlistJson = playlistJson; }

        public String getCurrentSongJson() { return currentSongJson; }
        public void setCurrentSongJson(String currentSongJson) { this.currentSongJson = currentSongJson; }

        public Integer getCurrentIndex() { return currentIndex; }
        public void setCurrentIndex(Integer currentIndex) { this.currentIndex = currentIndex; }

        public Boolean getPlaying() { return isPlaying; }
        public void setPlaying(Boolean playing) { isPlaying = playing; }

        public Long getTimestamp() { return timestamp; }
        public void setTimestamp(Long timestamp) { this.timestamp = timestamp; }
    }

    /**
     * 播放状态类
     */
    public static class PlayerState {
        private int currentIndex;
        private boolean isPlaying;
        private long timestamp;

        public int getCurrentIndex() { return currentIndex; }
        public void setCurrentIndex(int currentIndex) { this.currentIndex = currentIndex; }

        public boolean isPlaying() { return isPlaying; }
        public void setPlaying(boolean playing) { isPlaying = playing; }

        public long getTimestamp() { return timestamp; }
        public void setTimestamp(long timestamp) { this.timestamp = timestamp; }
    }
}
