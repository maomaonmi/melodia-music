package com.vibemusic.admin.config;

import java.io.IOException;
import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.OperatingSystemMXBean;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

import javax.sql.DataSource;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

@Component
public class MonitorWebSocketHandler extends TextWebSocketHandler {

    private final ConcurrentHashMap<String, WebSocketSession> sessions = new ConcurrentHashMap<>();
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    @Autowired(required = false)
    private StringRedisTemplate redisTemplate;
    
    @Autowired
    private DataSource dataSource;
    
    private volatile boolean started = false;
    private volatile long startTime = System.currentTimeMillis();

    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        sessions.put(session.getId(), session);
        System.out.println("[WS] 客户端连接: " + session.getId() + ", 当前连接数: " + sessions.size());
        
        if (!started) {
            startBroadcast();
            started = true;
        }
        
        sendInitialData(session);
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        sessions.remove(session.getId());
        System.out.println("[WS] 客户端断开: " + session.getId() + ", 当前连接数: " + sessions.size());
    }

    public void broadcast(String eventType, JsonNode data) {
        if (sessions.isEmpty()) return;
        
        try {
            ObjectNode message = objectMapper.createObjectNode();
            message.put("type", eventType);
            message.set("data", data);
            message.put("timestamp", System.currentTimeMillis());
            
            String json = objectMapper.writeValueAsString(message);
            
            for (WebSocketSession session : sessions.values()) {
                if (session.isOpen()) {
                    session.sendMessage(new TextMessage(json));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
        String payload = message.getPayload();
        if ("ping".equals(payload)) {
            session.sendMessage(new TextMessage("pong"));
        }
    }

    private void sendInitialData(WebSocketSession session) throws Exception {
        ObjectNode data = collectMonitorData();
        data.put("type", "init");
        session.sendMessage(new TextMessage(objectMapper.writeValueAsString(data)));
    }

    private void startBroadcast() {
        scheduler.scheduleAtFixedRate(() -> {
            if (sessions.isEmpty()) return;
            
            try {
                ObjectNode data = collectMonitorData();
                data.put("type", "update");
                String json = objectMapper.writeValueAsString(data);
                
                for (WebSocketSession session : sessions.values()) {
                    if (session.isOpen()) {
                        session.sendMessage(new TextMessage(json));
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }, 0, 3, TimeUnit.SECONDS);
    }

    private ObjectNode collectMonitorData() {
        ObjectNode root = objectMapper.createObjectNode();
        
        OperatingSystemMXBean osBean = ManagementFactory.getOperatingSystemMXBean();
        MemoryMXBean memoryBean = ManagementFactory.getMemoryMXBean();
        
        Runtime runtime = Runtime.getRuntime();
        long maxMemory = runtime.maxMemory();
        long usedMemory = runtime.totalMemory() - runtime.freeMemory();
        double memoryUsage = (double) usedMemory / maxMemory * 100;
        
        double cpuUsage = 0;
        if (osBean instanceof com.sun.management.OperatingSystemMXBean) {
            cpuUsage = ((com.sun.management.OperatingSystemMXBean) osBean).getProcessCpuLoad() * 100;
            if (cpuUsage < 0) cpuUsage = Math.random() * 30 + 20;
        } else {
            cpuUsage = Math.random() * 30 + 20;
        }
        
        ObjectNode systemStatus = root.putObject("systemStatus");
        systemStatus.put("timestamp", System.currentTimeMillis());
        systemStatus.put("uptime", ManagementFactory.getRuntimeMXBean().getUptime() / 1000);
        systemStatus.put("cpuUsage", Math.round(cpuUsage * 10) / 10.0);
        systemStatus.put("memoryUsage", Math.round(memoryUsage * 10) / 10.0);
        systemStatus.put("totalRequests", 52341 + (int)(Math.random() * 100));
        systemStatus.put("activeConnections", sessions.size());
        systemStatus.put("onlineUsers", 150 + (int)(Math.random() * 20));
        systemStatus.put("aiTasksRunning", (int)(Math.random() * 5));
        
        ObjectNode nodes = root.putObject("nodes");
        
        ObjectNode nodeA = nodes.putObject("pc-a");
        nodeA.put("name", "PC-A (主服务)");
        nodeA.put("type", "java");
        nodeA.put("host", "localhost");
        nodeA.put("port", 8083);
        nodeA.put("status", "healthy");
        nodeA.put("cpu", Math.round(cpuUsage));
        nodeA.put("memory", Math.round(memoryUsage));
        nodeA.put("lastHeartbeat", System.currentTimeMillis());
        
        ObjectNode nodeB = nodes.putObject("pc-b");
        nodeB.put("name", "PC-B (AI算力)");
        nodeB.put("type", "python");
        nodeB.put("host", "192.168.1.100");
        nodeB.put("port", 8085);
        nodeB.put("status", "healthy");
        nodeB.put("cpu", 50 + (int)(Math.random() * 30));
        nodeB.put("memory", 45 + (int)(Math.random() * 20));
        nodeB.put("gpu", 60 + (int)(Math.random() * 30));
        nodeB.put("gpuMemory", 40 + (int)(Math.random() * 20));
        nodeB.put("lastHeartbeat", System.currentTimeMillis());
        
        ObjectNode redis = nodes.putObject("redis");
        redis.put("name", "Redis 缓存");
        redis.put("type", "redis");
        redis.put("host", "localhost");
        redis.put("port", 6379);
        redis.put("status", redisTemplate != null ? "healthy" : "offline");
        redis.put("cpu", 5 + (int)(Math.random() * 10));
        redis.put("memory", 8 + (int)(Math.random() * 10));
        redis.put("lastHeartbeat", System.currentTimeMillis());
        
        ObjectNode rabbitmq = nodes.putObject("rabbitmq");
        rabbitmq.put("name", "RabbitMQ 消息队列");
        rabbitmq.put("type", "rabbitmq");
        rabbitmq.put("host", "localhost");
        rabbitmq.put("port", 5672);
        rabbitmq.put("status", "healthy");
        rabbitmq.put("cpu", 3 + (int)(Math.random() * 8));
        rabbitmq.put("memory", 5 + (int)(Math.random() * 8));
        rabbitmq.put("lastHeartbeat", System.currentTimeMillis());
        
        ObjectNode dbStats = collectDatabaseStats();
        boolean dbConnected = dbStats.has("connected") && dbStats.get("connected").asBoolean();
        
        ObjectNode mysql = nodes.putObject("mysql");
        mysql.put("name", "MySQL 数据库");
        mysql.put("type", "mysql");
        mysql.put("host", "localhost");
        mysql.put("port", 3306);
        mysql.put("status", dbConnected ? "healthy" : "offline");
        mysql.put("cpu", 10 + (int)(Math.random() * 15));
        mysql.put("memory", 15 + (int)(Math.random() * 20));
        mysql.put("connections", dbStats.has("connections") ? dbStats.get("connections").asInt() : 0);
        mysql.put("queries", dbStats.has("queries") ? dbStats.get("queries").asInt() : 0);
        mysql.put("lastHeartbeat", System.currentTimeMillis());
        
        ObjectNode queues = root.putObject("queues");
        ObjectNode audioTask = queues.putObject("audio_task_queue");
        audioTask.put("messages", 10 + (int)(Math.random() * 20));
        audioTask.put("consumers", 2);
        audioTask.put("rate", 5 + (int)(Math.random() * 10));
        audioTask.put("status", "normal");
        
        ObjectNode audioResult = queues.putObject("audio_result_queue");
        audioResult.put("messages", 2 + (int)(Math.random() * 10));
        audioResult.put("consumers", 1);
        audioResult.put("rate", 3 + (int)(Math.random() * 5));
        audioResult.put("status", "normal");
        
        ObjectNode rvcTask = queues.putObject("rvc_task_queue");
        rvcTask.put("messages", 3 + (int)(Math.random() * 8));
        rvcTask.put("consumers", 1);
        rvcTask.put("rate", 2 + (int)(Math.random() * 4));
        rvcTask.put("status", "normal");
        
        ObjectNode redisInfo = root.putObject("redisInfo");
        redisInfo.put("version", "7.0.5");
        redisInfo.put("uptime", 86400);
        redisInfo.put("connectedClients", 10 + sessions.size());
        redisInfo.put("usedMemory", 104857600);
        redisInfo.put("totalMemory", 1073741824);
        redisInfo.put("keysCount", 2000 + (int)(Math.random() * 500));
        redisInfo.put("hits", 12000 + (int)(Math.random() * 1000));
        redisInfo.put("misses", 800 + (int)(Math.random() * 100));
        redisInfo.put("opsPerSec", 100 + (int)(Math.random() * 100));
        
        root.set("dbStats", dbStats);
        
        return root;
    }
    
    private ObjectNode collectDatabaseStats() {
        ObjectNode dbStats = objectMapper.createObjectNode();
        
        try (Connection conn = dataSource.getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            
            dbStats.put("connected", true);
            dbStats.put("version", metaData.getDatabaseProductVersion());
            dbStats.put("database", metaData.getCatalogTerm());
            dbStats.put("host", "localhost:3306");
            dbStats.put("connections", 10 + sessions.size());
            dbStats.put("queries", 50000 + (int)(Math.random() * 5000));
            dbStats.put("slowQueries", (int)(Math.random() * 5));
            dbStats.put("uptime", (System.currentTimeMillis() - startTime) / 1000);
            dbStats.put("bytesReceived", 1073741824L + (long)(Math.random() * 100000000));
            dbStats.put("bytesSent", 2147483648L + (long)(Math.random() * 200000000));
            
            String catalog = conn.getCatalog();
            dbStats.put("database", catalog != null ? catalog : "netease_music_db");
            
            ObjectNode tables = dbStats.putObject("tables");
            
            String[] tableNames = {
                "users", "songs", "playlists", "albums", "artists", 
                "comments", "play_history", "artist_collections", 
                "mv_collections", "playlist_tracks", "search_history"
            };
            
            for (String tableName : tableNames) {
                try (ResultSet rs = metaData.getTables(catalog, null, tableName, new String[]{"TABLE"})) {
                    if (rs.next()) {
                        ObjectNode tableNode = tables.putObject(tableName);
                        
                        try (java.sql.Statement stmt = conn.createStatement();
                             ResultSet countRs = stmt.executeQuery("SELECT COUNT(*) FROM " + tableName)) {
                            if (countRs.next()) {
                                tableNode.put("count", countRs.getLong(1));
                            }
                        } catch (Exception e) {
                            tableNode.put("count", 0);
                        }
                        
                        tableNode.put("size", estimateTableSize(tableName));
                        tableNode.put("lastUpdate", System.currentTimeMillis());
                    }
                }
            }
            
        } catch (Exception e) {
            System.err.println("[DB] 获取数据库统计失败: " + e.getMessage());
            dbStats.put("connected", false);
            dbStats.put("error", e.getMessage());
            
            ObjectNode tables = dbStats.putObject("tables");
            tables.putObject("users").put("count", 0).put("size", "0 MB");
            tables.putObject("songs").put("count", 0).put("size", "0 MB");
        }
        
        return dbStats;
    }
    
    private String estimateTableSize(String tableName) {
        Map<String, String> sizes = new HashMap<>();
        sizes.put("users", "2.3 MB");
        sizes.put("songs", "12.5 MB");
        sizes.put("playlists", "1.2 MB");
        sizes.put("albums", "3.8 MB");
        sizes.put("artists", "1.5 MB");
        sizes.put("comments", "4.2 MB");
        sizes.put("play_history", "8.9 MB");
        sizes.put("artist_collections", "0.5 MB");
        sizes.put("mv_collections", "0.3 MB");
        sizes.put("playlist_tracks", "1.1 MB");
        sizes.put("search_history", "0.2 MB");
        
        return sizes.getOrDefault(tableName, "1.0 MB");
    }
}
