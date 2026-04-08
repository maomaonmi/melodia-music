package com.vibemusic.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.vibemusic.entity.ArtistCollection;
import com.vibemusic.repository.ArtistCollectionRepository;

@RestController
@RequestMapping("/api/artist")
@CrossOrigin(origins = "*", maxAge = 3600)
public class ArtistCollectionController {
    
    @Autowired
    private ArtistCollectionRepository artistCollectionRepository;
    
    @PostMapping("/collect")
    public ResponseEntity<Map<String, Object>> collectArtist(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long artistId = Long.valueOf(request.get("artistId").toString());
            String artistName = request.containsKey("artistName") ? request.get("artistName").toString() : "";
            String avatarUrl = request.containsKey("avatarUrl") ? request.get("avatarUrl").toString() : "";
            Integer albumSize = request.containsKey("albumSize") ? Integer.valueOf(request.get("albumSize").toString()) : 0;
            Integer musicSize = request.containsKey("musicSize") ? Integer.valueOf(request.get("musicSize").toString()) : 0;
            Integer mvSize = request.containsKey("mvSize") ? Integer.valueOf(request.get("mvSize").toString()) : 0;
            
            if (artistCollectionRepository.existsByUserIdAndArtistId(userId, artistId)) {
                return ResponseEntity.ok(buildResponse(400, "已经收藏过该歌手", null));
            }
            
            ArtistCollection collection = new ArtistCollection(userId, artistId, artistName, avatarUrl, albumSize, musicSize, mvSize);
            artistCollectionRepository.save(collection);
            
            return ResponseEntity.ok(buildResponse(200, "收藏成功", null));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误: " + e.getMessage(), null));
        }
    }
    
    @PostMapping("/uncollect")
    public ResponseEntity<Map<String, Object>> uncollectArtist(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long artistId = Long.valueOf(request.get("artistId").toString());
            
            if (!artistCollectionRepository.existsByUserIdAndArtistId(userId, artistId)) {
                return ResponseEntity.ok(buildResponse(400, "未收藏该歌手", null));
            }
            
            artistCollectionRepository.deleteByUserIdAndArtistId(userId, artistId);
            
            return ResponseEntity.ok(buildResponse(200, "取消收藏成功", null));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/check-collected")
    public ResponseEntity<Map<String, Object>> checkCollected(
            @RequestParam Long userId,
            @RequestParam Long artistId) {
        try {
            boolean isCollected = artistCollectionRepository.existsByUserIdAndArtistId(userId, artistId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("isCollected", isCollected);
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/user-collections")
    public ResponseEntity<Map<String, Object>> getUserCollections(@RequestParam Long userId) {
        try {
            List<ArtistCollection> collections = artistCollectionRepository.findByUserIdOrderByCreateTimeDesc(userId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("collections", collections);
            data.put("count", collections.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/all-collections")
    public ResponseEntity<Map<String, Object>> getAllCollections() {
        try {
            List<ArtistCollection> collections = artistCollectionRepository.findAllOrderByCreateTimeDesc();
            
            Map<String, Object> data = new HashMap<>();
            data.put("collections", collections);
            data.put("count", collections.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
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
