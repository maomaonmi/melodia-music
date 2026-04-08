package com.vibemusic.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.entity.Playlist;
import com.vibemusic.entity.PlaylistTrack;
import com.vibemusic.service.PlaylistService;

@RestController
@RequestMapping("/api/playlist")
@CrossOrigin(origins = "*", maxAge = 3600)
public class PlaylistController {
    
    @Autowired
    private PlaylistService playlistService;
    
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    @PostMapping("/create")
    public ResponseEntity<Map<String, Object>> createPlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            String name = request.containsKey("name") ? request.get("name").toString() : null;
            String description = request.containsKey("description") ? request.get("description").toString() : null;
            String tags = request.containsKey("tags") ? request.get("tags").toString() : null;
            Integer privacy = request.containsKey("privacy") ? Integer.valueOf(request.get("privacy").toString()) : null;
            
            if (name == null || name.trim().isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "歌单名称不能为空", null));
            }
            
            Playlist playlist = playlistService.createPlaylist(userId, name, description, tags, privacy);
            
            if (playlist != null) {
                Map<String, Object> data = new HashMap<>();
                data.put("playlistId", playlist.getPlaylistId());
                data.put("name", playlist.getName());
                data.put("coverUrl", playlist.getCoverUrl());
                return ResponseEntity.ok(buildResponse(200, "创建成功", data));
            } else {
                return ResponseEntity.ok(buildResponse(400, "创建失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/all")
    public ResponseEntity<Map<String, Object>> getAllPlaylists() {
        try {
            System.out.println("=== 获取所有本地歌单 ===");
            
            List<Playlist> playlists = playlistService.getAllPlaylists();
            
            Map<String, Object> data = new HashMap<>();
            data.put("playlists", playlists);
            data.put("count", playlists.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/subscribe")
    public ResponseEntity<Map<String, Object>> subscribePlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long playlistId = Long.valueOf(request.get("playlistId").toString());
            
            boolean success = playlistService.subscribePlaylist(userId, playlistId);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "收藏成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "收藏失败，可能已经收藏过", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/unsubscribe")
    public ResponseEntity<Map<String, Object>> unsubscribePlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long playlistId = Long.valueOf(request.get("playlistId").toString());
            
            boolean success = playlistService.unsubscribePlaylist(userId, playlistId);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "取消收藏成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "取消收藏失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/check-subscribed")
    public ResponseEntity<Map<String, Object>> checkSubscribed(
            @RequestParam Long userId,
            @RequestParam Long playlistId) {
        try {
            boolean isSubscribed = playlistService.isSubscribed(userId, playlistId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("isSubscribed", isSubscribed);
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/user-subscribed")
    public ResponseEntity<Map<String, Object>> getUserSubscribedPlaylists(@RequestParam Long userId) {
        try {
            List<Playlist> playlists = playlistService.getUserSubscribedPlaylists(userId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("playlists", playlists);
            data.put("count", playlists.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/user-created")
    public ResponseEntity<Map<String, Object>> getUserCreatedPlaylists(@RequestParam Long userId) {
        try {
            List<Playlist> playlists = playlistService.getUserCreatedPlaylists(userId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("playlists", playlists);
            data.put("count", playlists.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/detail/{playlistId}")
    public ResponseEntity<Map<String, Object>> getPlaylistDetail(@PathVariable Long playlistId) {
        try {
            Optional<Playlist> playlist = playlistService.getPlaylistById(playlistId);
            
            if (playlist.isPresent()) {
                Map<String, Object> data = new HashMap<>();
                data.put("playlist", playlist.get());
                return ResponseEntity.ok(buildResponse(200, "查询成功", data));
            } else {
                return ResponseEntity.ok(buildResponse(404, "歌单不存在", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/sync")
    public ResponseEntity<Map<String, Object>> syncPlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("playlistId").toString());
            
            Playlist playlist = playlistService.syncPlaylistFromNetease(playlistId);
            
            if (playlist != null) {
                Map<String, Object> data = new HashMap<>();
                data.put("playlist", playlist);
                return ResponseEntity.ok(buildResponse(200, "同步成功", data));
            } else {
                return ResponseEntity.ok(buildResponse(400, "同步失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/update")
    public ResponseEntity<Map<String, Object>> updatePlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("id").toString());
            String name = request.containsKey("name") ? request.get("name").toString() : null;
            String description = request.containsKey("description") ? request.get("description").toString() : null;
            String tags = request.containsKey("tags") ? request.get("tags").toString() : null;
            
            boolean success = playlistService.updatePlaylistInfo(playlistId, name, description, tags);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "更新成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "更新失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/update-cover")
    public ResponseEntity<Map<String, Object>> updatePlaylistCover(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("id").toString());
            String coverUrl = request.get("coverUrl").toString();
            
            boolean success = playlistService.updatePlaylistCover(playlistId, coverUrl);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "更新成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "更新失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/upload-cover")
    public ResponseEntity<Map<String, Object>> uploadPlaylistCover(
            @RequestParam("playlistId") Long playlistId,
            @RequestParam("cover") MultipartFile coverFile) {
        try {
            if (coverFile.isEmpty()) {
                return ResponseEntity.ok(buildResponse(400, "文件不能为空", null));
            }
            
            String contentType = coverFile.getContentType();
            if (contentType == null || !contentType.startsWith("image/")) {
                return ResponseEntity.ok(buildResponse(400, "只支持图片文件", null));
            }
            
            String fileName = "playlist_" + playlistId + "_" + System.currentTimeMillis() + "_" + coverFile.getOriginalFilename();
            String uploadPath = "C:\\Users\\xys\\Desktop\\BASE\\C JAVA PYTHON\\JAVA\\音乐网站\\src\\main\\webapp\\uploads\\";
            
            java.io.File uploadDir = new java.io.File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            java.io.File dest = new java.io.File(uploadPath + fileName);
            coverFile.transferTo(dest);
            
            String coverUrl = "/uploads/" + fileName;
            
            boolean success = playlistService.updatePlaylistCover(playlistId, coverUrl);
            
            if (success) {
                Map<String, Object> data = new HashMap<>();
                data.put("coverUrl", coverUrl);
                return ResponseEntity.ok(buildResponse(200, "上传成功", data));
            } else {
                return ResponseEntity.ok(buildResponse(400, "更新失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "上传失败", null));
        }
    }
    
    @PostMapping("/delete")
    public ResponseEntity<Map<String, Object>> deletePlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("id").toString());
            
            boolean success = playlistService.deletePlaylist(playlistId);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "删除成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "删除失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/tracks/{playlistId}")
    public ResponseEntity<Map<String, Object>> getPlaylistTracks(@PathVariable Long playlistId) {
        try {
            System.out.println("=== 获取歌单歌曲列表 ===");
            System.out.println("playlistId: " + playlistId);
            
            List<PlaylistTrack> tracks = playlistService.getPlaylistTracks(playlistId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("playlistId", playlistId);
            data.put("tracks", tracks);
            data.put("trackCount", tracks.size());
            
            return ResponseEntity.ok(buildResponse(200, "获取成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/tracks/add")
    public ResponseEntity<Map<String, Object>> addTrackToPlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("playlistId").toString());
            Long trackId = Long.valueOf(request.get("trackId").toString());
            String trackName = request.containsKey("trackName") ? request.get("trackName").toString() : null;
            String trackArtists = request.containsKey("trackArtists") ? request.get("trackArtists").toString() : null;
            String trackAlbum = request.containsKey("trackAlbum") ? request.get("trackAlbum").toString() : null;
            String trackCoverUrl = request.containsKey("trackCoverUrl") ? request.get("trackCoverUrl").toString() : null;
            Long trackDuration = request.containsKey("trackDuration") ? Long.valueOf(request.get("trackDuration").toString()) : null;
            
            boolean success = playlistService.addTrackToPlaylist(playlistId, trackId, trackName, trackArtists, 
                                                                 trackAlbum, trackCoverUrl, trackDuration);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "添加成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "添加失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @PostMapping("/tracks/remove")
    public ResponseEntity<Map<String, Object>> removeTrackFromPlaylist(@RequestBody Map<String, Object> request) {
        try {
            Long playlistId = Long.valueOf(request.get("playlistId").toString());
            Long trackId = Long.valueOf(request.get("trackId").toString());
            
            boolean success = playlistService.removeTrackFromPlaylist(playlistId, trackId);
            
            if (success) {
                return ResponseEntity.ok(buildResponse(200, "删除成功", null));
            } else {
                return ResponseEntity.ok(buildResponse(400, "删除失败", null));
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    private Map<String, Object> buildResponse(int code, String message, Object data) {
        Map<String, Object> response = new HashMap<>();
        response.put("code", code);
        response.put("message", message);
        if (data != null) {
            response.put("data", data);
        }
        return response;
    }
}
