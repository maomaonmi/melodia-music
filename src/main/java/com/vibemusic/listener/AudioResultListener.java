package com.vibemusic.listener;

import java.util.concurrent.TimeUnit;

import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.vibemusic.config.RabbitConfig;

import javax.annotation.PostConstruct;

/**
 * ============================================
 * 音频处理结果监听器
 * PC-A (消息队列消费者)
 *
 * 功能：
 * - 监听 PC-B 完成音频处理后的结果通知
 * - 更新 Redis 中的任务状态
 * - 缓存音轨数据到 Redis
 * ============================================
 */
@Component
public class AudioResultListener {

    @Autowired
    private StringRedisTemplate redisTemplate;

    @Autowired
    private RabbitTemplate rabbitTemplate;

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 启动后初始化，手动拉取消息
     */
    @PostConstruct
    public void init() {
        System.out.println(">>> [MQ-Listener] 音频结果监听器已启动");
        // 启动后台线程监听结果队列
        new Thread(this::startListening).start();
    }

    /**
     * 后台监听线程
     */
    private void startListening() {
        System.out.println(">>> [MQ-Listener] 开始监听结果队列: " + RabbitConfig.AUDIO_RESULT_QUEUE);

        while (true) {
            try {
                // 从队列中拉取消息（阻塞式，等待5秒）
                Object message = rabbitTemplate.receiveAndConvert(RabbitConfig.AUDIO_RESULT_QUEUE, 5000);

                if (message != null) {
                    System.out.println(">>> [MQ-Listener] 收到音频处理结果: " + message);
                    handleMessage(message.toString());
                }

            } catch (Exception e) {
                System.err.println(">>> [MQ-Listener] 监听异常: " + e.getMessage());
                try {
                    Thread.sleep(5000);
                } catch (InterruptedException ie) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }
        }
    }

    /**
     * 处理消息
     */
    private void handleMessage(String message) {
        try {
            // 解析消息
            JsonNode result = objectMapper.readTree(message);
            String songId = result.get("songId").asText();
            String status = result.get("status").asText();

            // 更新任务状态
            String statusKey = "task:status:" + songId;

            if ("completed".equals(status)) {
                // 任务完成，缓存结果
                String resultKey = "melody:" + songId;

                // 缓存音轨数据（1小时过期）
                if (result.has("data")) {
                    JsonNode data = result.get("data");
                    redisTemplate.opsForValue().set(resultKey, data.toString(), 1, TimeUnit.HOURS);
                    System.out.println(">>> [MQ-Listener] 音轨数据已缓存到 Redis: " + songId);
                }

                // 更新状态为完成
                ObjectNode statusNode = objectMapper.createObjectNode();
                statusNode.put("status", "completed");
                statusNode.put("progress", 100);
                statusNode.put("message", "音轨提取完成");
                statusNode.put("songId", songId);
                statusNode.put("timestamp", System.currentTimeMillis());

                redisTemplate.opsForValue().set(statusKey, statusNode.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [MQ-Listener] 任务状态已更新为完成: " + songId);

            } else if ("failed".equals(status)) {
                // 任务失败
                ObjectNode statusNode = objectMapper.createObjectNode();
                statusNode.put("status", "failed");
                statusNode.put("progress", 0);
                statusNode.put("message", result.get("message").asText("音轨提取失败"));
                statusNode.put("songId", songId);
                statusNode.put("timestamp", System.currentTimeMillis());

                redisTemplate.opsForValue().set(statusKey, statusNode.toString(), 1, TimeUnit.HOURS);
                System.out.println(">>> [MQ-Listener] 任务状态已更新为失败: " + songId);
            }

        } catch (Exception e) {
            System.err.println(">>> [MQ-Listener] 处理结果失败: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
