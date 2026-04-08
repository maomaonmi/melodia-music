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

import com.vibemusic.entity.MvCollection;
import com.vibemusic.repository.MvCollectionRepository;

@RestController
@RequestMapping("/api/mv")
@CrossOrigin(origins = "*", maxAge = 3600)
public class MvCollectionController {
    
    @Autowired
    private MvCollectionRepository mvCollectionRepository;
    
    @PostMapping("/collect")
    public ResponseEntity<Map<String, Object>> collectMv(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long mvId = Long.valueOf(request.get("mvId").toString());
            String mvName = request.containsKey("mvName") ? request.get("mvName").toString() : "";
            String artistName = request.containsKey("artistName") ? request.get("artistName").toString() : "";
            String coverUrl = request.containsKey("coverUrl") ? request.get("coverUrl").toString() : "";
            Long playCount = request.containsKey("playCount") ? Long.valueOf(request.get("playCount").toString()) : 0L;
            Integer duration = request.containsKey("duration") ? Integer.valueOf(request.get("duration").toString()) : 0;
            
            if (mvCollectionRepository.existsByUserIdAndMvId(userId, mvId)) {
                return ResponseEntity.ok(buildResponse(400, "已经收藏过该MV", null));
            }
            
            MvCollection collection = new MvCollection(userId, mvId, mvName, artistName, coverUrl, playCount, duration);
            mvCollectionRepository.save(collection);
            
            return ResponseEntity.ok(buildResponse(200, "收藏成功", null));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误: " + e.getMessage(), null));
        }
    }
    
    @PostMapping("/uncollect")
    public ResponseEntity<Map<String, Object>> uncollectMv(@RequestBody Map<String, Object> request) {
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Long mvId = Long.valueOf(request.get("mvId").toString());
            
            if (!mvCollectionRepository.existsByUserIdAndMvId(userId, mvId)) {
                return ResponseEntity.ok(buildResponse(400, "未收藏该MV", null));
            }
            
            mvCollectionRepository.deleteByUserIdAndMvId(userId, mvId);
            
            return ResponseEntity.ok(buildResponse(200, "取消收藏成功", null));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/check-collected")
    public ResponseEntity<Map<String, Object>> checkCollected(
            @RequestParam Long userId,
            @RequestParam Long mvId) {
        try {
            boolean isCollected = mvCollectionRepository.existsByUserIdAndMvId(userId, mvId);
            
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
            List<MvCollection> collections = mvCollectionRepository.findByUserIdOrderByCreateTimeDesc(userId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("collections", collections);
            data.put("count", collections.size());
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/collection-count")
    public ResponseEntity<Map<String, Object>> getCollectionCount(@RequestParam Long userId) {
        try {
            long count = mvCollectionRepository.countByUserId(userId);
            
            Map<String, Object> data = new HashMap<>();
            data.put("count", count);
            
            return ResponseEntity.ok(buildResponse(200, "查询成功", data));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "系统错误", null));
        }
    }
    
    @GetMapping("/all-collections")
    public ResponseEntity<Map<String, Object>> getAllCollections() {
        try {
            List<MvCollection> collections = mvCollectionRepository.findAllOrderByCreateTimeDesc();
            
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
