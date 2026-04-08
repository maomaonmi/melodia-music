package com.vibemusic.controller;

import java.io.File;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

/**
 * 内部 API 控制器
 * 用于 PC-B 与 PC-A 之间的内部通信
 * 路径前缀: /api/internal
 */
@RestController
@RequestMapping("/api/internal")
@CrossOrigin(origins = "*")
public class InternalApiController {

    @Autowired
    private StringRedisTemplate redisTemplate;

    // 直接创建 ObjectMapper 实例，而不是依赖注入
    private ObjectMapper objectMapper = new ObjectMapper()
            .configure(com.fasterxml.jackson.databind.DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);

    /**
     * 接收 PC-B 处理完成的音频文件（成品收货站）
     * POST /api/internal/upload-finished-audio
     */
    @PostMapping("/upload-finished-audio")
    public ResponseEntity<Map<String, Object>> receiveProcessedFile(
            @RequestParam("file") MultipartFile file,
            @RequestParam("taskId") String taskId,
            @RequestParam("userId") String userId,
            @RequestParam("songId") String songId) {

        System.out.println(">>> [PC-A仓库] 收到AI成品上传请求，任务: " + taskId);

        try {
            // 1. 定义存储目录 (PC-A 的静态资源目录)
            String rootPath = System.getProperty("user.dir") + File.separator + "uploads" + File.separator + "results" + File.separator;
            File dir = new File(rootPath);
            if (!dir.exists()) {
                dir.mkdirs();
                System.out.println(">>> [PC-A仓库] 创建目录: " + rootPath);
            }

            // 2. 构造文件名：任务ID_AI成品.wav
            String fileName = taskId + "_ai.wav";
            File dest = new File(rootPath + fileName);

            // 3. 保存文件
            file.transferTo(dest);
            System.out.println(">>> [PC-A仓库] AI成品已入库: " + dest.getAbsolutePath());
            System.out.println(">>> [PC-A仓库] 文件大小: " + dest.length() + " bytes");

            // 4. 构造下载URL
            String downloadUrl = "http://192.168.2.128:8083/api/internal/results/" + fileName;

            // 5. 更新Redis中的任务状态，添加结果URL
            String key = "voice_clone:status:" + taskId;
            String existingJson = redisTemplate.opsForValue().get(key);

            ObjectNode statusNode;
            if (existingJson != null) {
                // 更新已有状态
                statusNode = (ObjectNode) objectMapper.readTree(existingJson);
                System.out.println(">>> [PC-A仓库] 找到已有状态，正在更新: " + taskId);
            } else {
                // 创建新状态（如果Key已过期或被删除）
                System.out.println(">>> [PC-A仓库] 未找到已有状态，创建新状态: " + taskId);
                statusNode = objectMapper.createObjectNode();
                statusNode.put("taskId", taskId);
                statusNode.put("userId", userId);
                statusNode.put("songId", songId);
            }

            // 更新状态字段
            statusNode.put("status", "completed");
            statusNode.put("resultUrl", downloadUrl);
            statusNode.put("fileName", fileName);
            statusNode.put("updateTime", System.currentTimeMillis());

            // 保存到Redis
            redisTemplate.opsForValue().set(key, statusNode.toString(), 30, TimeUnit.MINUTES);
            System.out.println(">>> [PC-A仓库] 任务状态已更新为完成: " + taskId);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("url", downloadUrl);
            result.put("fileName", fileName);

            return ResponseEntity.ok(buildResponse(200, "文件接收成功", result));

        } catch (Exception e) {
            System.err.println(">>> [PC-A仓库] 接收文件失败: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.ok(buildResponse(500, "接收文件失败: " + e.getMessage(), null));
        }
    }

    /**
     * 下载处理完成的AI音频文件
     * GET /api/internal/results/{fileName}
     */
    @GetMapping("/results/{fileName}")
    public void downloadResultFile(@PathVariable String fileName, HttpServletResponse response) {

        System.out.println(">>> [PC-A仓库] 下载AI成品: " + fileName);

        try {
            String filePath = System.getProperty("user.dir") + File.separator + "uploads" + File.separator + "results" + File.separator + fileName;
            File file = new File(filePath);

            System.out.println(">>> [PC-A仓库] 查找文件: " + file.getAbsolutePath());

            if (!file.exists()) {
                System.err.println(">>> [PC-A仓库] 文件不存在: " + filePath);
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            // 设置响应头
            // 根据文件扩展名设置正确的 Content-Type
            String contentType = "audio/wav";
            if (fileName.endsWith(".mp3")) {
                contentType = "audio/mpeg";
            } else if (fileName.endsWith(".ogg")) {
                contentType = "audio/ogg";
            }
            response.setContentType(contentType);
            response.setHeader("Content-Disposition", "inline; filename=\"" + fileName + "\"");
            response.setContentLength((int) file.length());

            // 添加缓存控制头，防止浏览器缓存问题
            response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            response.setHeader("Pragma", "no-cache");
            response.setHeader("Expires", "0");

            // 复制文件内容
            FileInputStream fis = new FileInputStream(file);
            OutputStream os = response.getOutputStream();

            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = fis.read(buffer)) != -1) {
                os.write(buffer, 0, bytesRead);
            }

            fis.close();
            os.flush();

            System.out.println(">>> [PC-A仓库] AI成品下载完成: " + fileName);

        } catch (Exception e) {
            System.err.println(">>> [PC-A仓库] 下载失败: " + e.getMessage());
            e.printStackTrace();
            try {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            } catch (Exception ex) {
                // ignore
            }
        }
    }

    /**
     * 构建统一响应
     */
    private Map<String, Object> buildResponse(int code, String message, Object data) {
        Map<String, Object> response = new HashMap<>();
        response.put("code", code);
        response.put("message", message);
        response.put("data", data);
        return response;
    }
}
