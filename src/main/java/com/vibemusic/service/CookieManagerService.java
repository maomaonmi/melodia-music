package com.vibemusic.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.util.RedisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import javax.annotation.PreDestroy;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Cookie 生命周期管理服务
 * 负责 VIP Cookie 的存储、刷新和自动续期
 */
@Service
public class CookieManagerService {

    private static final String VIP_COOKIE_KEY = "netease:vip:cookie";
    private static final String VIP_COOKIE_STATUS_KEY = "netease:vip:cookie:status";

    @Autowired
    private RedisService redisService;

    @Autowired
    private NeteaseApiService neteaseApiService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    // 定时任务执行器
    private ScheduledExecutorService scheduler;

    /**
     * 保存 VIP Cookie 到 Redis
     */
    public void saveVipCookie(String cookie, String userInfo) {
        try {
            // 保存 Cookie，设置 7 天过期时间（实际会定时刷新）
            redisService.set(VIP_COOKIE_KEY, cookie, 7, TimeUnit.DAYS);

            // 保存 Cookie 状态信息
            Map<String, Object> status = new HashMap<>();
            status.put("savedAt", System.currentTimeMillis());
            status.put("userInfo", userInfo);
            status.put("refreshCount", 0);
            status.put("lastRefreshAt", System.currentTimeMillis());

            redisService.set(VIP_COOKIE_STATUS_KEY, objectMapper.writeValueAsString(status), 7, TimeUnit.DAYS);

            System.out.println("[CookieManager] VIP Cookie 已保存到 Redis");
        } catch (Exception e) {
            System.err.println("[CookieManager] 保存 VIP Cookie 失败: " + e.getMessage());
        }
    }

    /**
     * 获取 VIP Cookie
     */
    public String getVipCookie() {
        try {
            String cookie = redisService.get(VIP_COOKIE_KEY);
            if (cookie != null && !cookie.isEmpty()) {
                System.out.println("[CookieManager] 从 Redis 获取 VIP Cookie，长度: " + cookie.length());
                return cookie;
            }
        } catch (Exception e) {
            System.err.println("[CookieManager] 获取 VIP Cookie 失败: " + e.getMessage());
        }
        return null;
    }

    /**
     * 检查是否存在有效的 VIP Cookie
     */
    public boolean hasValidVipCookie() {
        String cookie = getVipCookie();
        return cookie != null && !cookie.isEmpty();
    }

    /**
     * 刷新 Cookie
     * 调用 /login/refresh 接口延长 Cookie 有效期
     */
    public boolean refreshCookie() {
        try {
            String currentCookie = getVipCookie();
            if (currentCookie == null || currentCookie.isEmpty()) {
                System.out.println("[CookieManager] 没有可用的 Cookie 需要刷新");
                return false;
            }

            System.out.println("[CookieManager] 开始刷新 Cookie...");

            // 调用 /login/refresh 接口
            JsonNode result = neteaseApiService.callApiWithCookie("/login/refresh", new HashMap<>(), currentCookie);

            if (result != null && result.has("code") && result.get("code").asInt() == 200) {
                System.out.println("[CookieManager] Cookie 刷新成功");

                // 更新状态
                updateRefreshStatus();

                // 如果有新的 Cookie 返回，更新存储
                if (result.has("cookie")) {
                    String newCookie = result.get("cookie").asText();
                    if (newCookie != null && !newCookie.isEmpty()) {
                        saveVipCookie(newCookie, null);
                        System.out.println("[CookieManager] 已更新为新的 Cookie");
                    }
                }

                return true;
            } else {
                System.err.println("[CookieManager] Cookie 刷新失败: " + (result != null ? result.toString() : "null"));
                return false;
            }
        } catch (Exception e) {
            System.err.println("[CookieManager] 刷新 Cookie 异常: " + e.getMessage());
            return false;
        }
    }

    /**
     * 更新刷新状态
     */
    private void updateRefreshStatus() {
        try {
            String statusJson = redisService.get(VIP_COOKIE_STATUS_KEY);
            if (statusJson != null) {
                Map<String, Object> status = objectMapper.readValue(statusJson, Map.class);
                int refreshCount = (int) status.getOrDefault("refreshCount", 0);
                status.put("refreshCount", refreshCount + 1);
                status.put("lastRefreshAt", System.currentTimeMillis());
                redisService.set(VIP_COOKIE_STATUS_KEY, objectMapper.writeValueAsString(status), 7, TimeUnit.DAYS);
            }
        } catch (Exception e) {
            System.err.println("[CookieManager] 更新刷新状态失败: " + e.getMessage());
        }
    }

    /**
     * 初始化定时任务
     * 应用启动时自动启动
     */
    @PostConstruct
    public void init() {
        System.out.println("[CookieManager] 初始化 Cookie 管理器...");
        scheduler = Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "CookieRefresh-Thread");
            t.setDaemon(true);
            return t;
        });

        // 每 4 小时执行一次刷新
        scheduler.scheduleAtFixedRate(this::scheduledRefreshCookie, 4, 4, TimeUnit.HOURS);
        System.out.println("[CookieManager] 定时刷新任务已启动，每 4 小时执行一次");
    }

    /**
     * 销毁定时任务
     * 应用关闭时执行
     */
    @PreDestroy
    public void destroy() {
        System.out.println("[CookieManager] 销毁 Cookie 管理器...");
        if (scheduler != null && !scheduler.isShutdown()) {
            scheduler.shutdown();
            try {
                if (!scheduler.awaitTermination(60, TimeUnit.SECONDS)) {
                    scheduler.shutdownNow();
                }
            } catch (InterruptedException e) {
                scheduler.shutdownNow();
            }
        }
    }

    /**
     * 定时刷新 Cookie
     * 每 4 小时执行一次
     */
    public void scheduledRefreshCookie() {
        System.out.println("[CookieManager] 定时任务：开始检查并刷新 Cookie...");

        if (!hasValidVipCookie()) {
            System.out.println("[CookieManager] 没有有效的 VIP Cookie，跳过刷新");
            return;
        }

        boolean success = refreshCookie();
        if (success) {
            System.out.println("[CookieManager] 定时刷新成功");
        } else {
            System.err.println("[CookieManager] 定时刷新失败，可能需要重新登录");
        }
    }

    /**
     * 获取 Cookie 状态信息
     */
    public Map<String, Object> getCookieStatus() {
        try {
            String statusJson = redisService.get(VIP_COOKIE_STATUS_KEY);
            if (statusJson != null) {
                return objectMapper.readValue(statusJson, Map.class);
            }
        } catch (Exception e) {
            System.err.println("[CookieManager] 获取 Cookie 状态失败: " + e.getMessage());
        }
        return null;
    }

    /**
     * 清除 VIP Cookie
     */
    public void clearVipCookie() {
        try {
            redisService.delete(VIP_COOKIE_KEY);
            redisService.delete(VIP_COOKIE_STATUS_KEY);
            System.out.println("[CookieManager] VIP Cookie 已清除");
        } catch (Exception e) {
            System.err.println("[CookieManager] 清除 VIP Cookie 失败: " + e.getMessage());
        }
    }
}
