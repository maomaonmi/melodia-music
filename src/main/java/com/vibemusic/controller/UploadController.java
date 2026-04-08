package com.vibemusic.controller;

import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.Map;

/**
 * 文件上传控制器
 */
@RestController
@RequestMapping("/api/upload")
@CrossOrigin(origins = "*")
public class UploadController {
    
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
     * 上传图片
     * POST /api/upload/image
     */
    @PostMapping("/image")
    public Map<String, Object> uploadImage(@RequestParam("file") MultipartFile file) {
        try {
            if (file.isEmpty()) {
                return buildResponse(400, "文件不能为空", null);
            }
            
            String contentType = file.getContentType();
            if (contentType == null || !contentType.startsWith("image/")) {
                return buildResponse(400, "只支持图片文件", null);
            }
            
            String fileName = System.currentTimeMillis() + "_" + file.getOriginalFilename();
            String uploadPath = "C:\\Users\\xys\\Desktop\\BASE\\C JAVA PYTHON\\JAVA\\音乐网站\\src\\main\\webapp\\uploads\\";
            
            java.io.File uploadDir = new java.io.File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            java.io.File dest = new java.io.File(uploadPath + fileName);
            file.transferTo(dest);
            
            String fileUrl = "/uploads/" + fileName;
            
            Map<String, Object> data = new HashMap<>();
            data.put("url", fileUrl);
            data.put("fileName", fileName);
            
            return buildResponse(200, "上传成功", data);
        } catch (Exception e) {
            e.printStackTrace();
            return buildResponse(500, "上传失败", null);
        }
    }
}
