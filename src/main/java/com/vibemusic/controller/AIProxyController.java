package com.vibemusic.controller;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.PrintWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;

@RestController
@RequestMapping("/api/ai")
@CrossOrigin(origins = "*")
public class AIProxyController {

    @Value("${deepseek.api.key:}")
    private String deepseekApiKey;

    @Value("${deepseek.api.url:https://api.deepseek.com/v1/chat/completions}")
    private String deepseekApiUrl;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @PostMapping("/chat")
    public ResponseEntity<?> chat(@RequestBody Map<String, Object> request) {
        System.out.println(">>> [AI] 收到对话请求");

        try {
            String message = (String) request.get("message");
            String mode = (String) request.getOrDefault("mode", "normal");
            @SuppressWarnings("unchecked")
            List<Map<String, String>> history = (List<Map<String, String>>) request.get("history");

            if (message == null || message.trim().isEmpty()) {
                return ResponseEntity.badRequest().body(buildErrorResponse("消息不能为空"));
            }

            String requestBody = buildRequestBody(message, mode, history, false);
            String response = callDeepSeekAPI(requestBody);
            JsonNode responseJson = objectMapper.readTree(response);
            String aiMessage = extractMessageContent(responseJson);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", aiMessage);
            result.put("mode", mode);

            Map<String, Object> action = parseActionCommand(aiMessage);
            if (action != null) {
                result.put("action", action);
            }

            return ResponseEntity.ok(result);

        } catch (Exception e) {
            System.err.println(">>> [AI] 对话失败：" + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.ok(buildErrorResponse("AI 服务暂时不可用：" + e.getMessage()));
        }
    }

    @PostMapping(value = "/chat/stream", produces = "text/event-stream;charset=UTF-8")
    public void chatStream(@RequestBody Map<String, Object> request, HttpServletResponse response) throws IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/event-stream;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");
        response.setHeader("Connection", "keep-alive");
        System.out.println(">>> [AI] 收到流式对话请求");

        PrintWriter writer = response.getWriter();

        try {
            String message = (String) request.get("message");
            String mode = (String) request.getOrDefault("mode", "normal");
            @SuppressWarnings("unchecked")
            List<Map<String, String>> history = (List<Map<String, String>>) request.get("history");

            if (message == null || message.trim().isEmpty()) {
                writer.write("event: error\n");
                writer.write("data: 消息不能为空\n\n");
                writer.flush();
                return;
            }

            String requestBody = buildRequestBody(message, mode, history, true);
            callDeepSeekAPIStreamDirect(requestBody, writer);

        } catch (Exception e) {
            System.err.println(">>> [AI] 流式调用失败：" + e.getMessage());
            e.printStackTrace();
            writer.write("event: error\n");
            writer.write("data: " + e.getMessage() + "\n\n");
            writer.flush();
        } finally {
            writer.flush();
        }
    }

    private String buildRequestBody(String message, String mode, List<Map<String, String>> history, boolean stream) {
        ObjectNode root = objectMapper.createObjectNode();
        String model = "deepseek-chat";
        String systemPrompt = "你是一个专业的音乐助手，可以帮助用户发现音乐、控制播放、解答音乐相关问题。\n\n" +
                "【重要规则】\n" +
                "1. 你必须用自然语言（中文）回复用户，不要只返回 JSON 格式的控制指令。\n" +
                "2. 你可以在自然语言回复的末尾嵌入控制指令，格式为：[[指令类型:参数]]\n" +
                "3. 支持的指令格式：\n" +
                "   - 播放歌曲：[[PLAY:歌曲ID]]，歌曲ID必须是纯数字，例如：[[PLAY:186016]]\n" +
                "   - 搜索歌曲：[[SEARCH:关键词]]\n" +
                "   - 暂停播放：[[PAUSE]]\n" +
                "   - 下一首：[[NEXT]]\n" +
                "   - 上一首：[[PREV]]\n" +
                "4. 示例：\"好的，我来为你播放周杰伦的七里香 [[PLAY:186016]]\"\n" +
                "5. 指令会被系统自动拦截执行，用户看不到指令代码。\n" +
                "6. 如果你不知道具体的歌曲ID，请使用 [[SEARCH:歌曲名]] 指令而不是随意编造ID。\n\n";

        if ("think".equals(mode)) {
            model = "deepseek-reasoner";
            systemPrompt += "请深入思考后再回答，提供详细的分析和建议。";
        } else if ("online".equals(mode)) {
            systemPrompt += "请结合最新的音乐趋势和资讯进行回答，像是一个了解最新音乐动态的助手。";
        } else {
            systemPrompt += "请简洁明了地回答，适合快速获取信息。";
        }

        root.put("model", model);
        root.put("stream", stream);

        ArrayNode messages = root.putArray("messages");

        ObjectNode systemMsg = messages.addObject();
        systemMsg.put("role", "system");
        systemMsg.put("content", systemPrompt);

        if (history != null) {
            for (Map<String, String> msg : history) {
                ObjectNode historyMsg = messages.addObject();
                historyMsg.put("role", msg.get("role"));
                historyMsg.put("content", msg.get("content"));
            }
        }

        ObjectNode userMsg = messages.addObject();
        userMsg.put("role", "user");
        userMsg.put("content", message);

        return root.toString();
    }

    private String callDeepSeekAPI(String requestBody) throws IOException {
        URL url = new URL(deepseekApiUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setRequestProperty("Authorization", "Bearer " + deepseekApiKey);
        conn.setDoOutput(true);
        conn.setConnectTimeout(30000);
        conn.setReadTimeout(60000);

        try (OutputStream os = conn.getOutputStream()) {
            os.write(requestBody.getBytes(StandardCharsets.UTF_8));
        }

        int responseCode = conn.getResponseCode();
        if (responseCode != 200) {
            throw new IOException("API 返回错误码：" + responseCode);
        }

        StringBuilder response = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
        }

        return response.toString();
    }

    private void callDeepSeekAPIStreamDirect(String requestBody, PrintWriter writer) throws IOException {
        URL url = new URL(deepseekApiUrl);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
        conn.setRequestProperty("Authorization", "Bearer " + deepseekApiKey);
        conn.setRequestProperty("Accept", "text/event-stream");
        conn.setRequestProperty("Accept-Charset", "UTF-8");
        conn.setDoOutput(true);
        conn.setConnectTimeout(30000);
        conn.setReadTimeout(300000);

        try (OutputStream os = conn.getOutputStream()) {
            os.write(requestBody.getBytes(StandardCharsets.UTF_8));
        }

        int responseCode = conn.getResponseCode();
        if (responseCode != 200) {
            throw new IOException("API 返回错误码：" + responseCode);
        }

        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
            String line;
            StringBuilder contentBuffer = new StringBuilder();
            StringBuilder reasoningBuffer = new StringBuilder();

            while ((line = reader.readLine()) != null) {
                if (line.startsWith("data: ")) {
                    String data = line.substring(6);

                    if ("[DONE]".equals(data)) {
                        // 发送思考内容（如果有）
                        if (reasoningBuffer.length() > 0) {
                            String reasoningJson = "{\"type\":\"reasoning\",\"content\":" + objectMapper.writeValueAsString(reasoningBuffer.toString()) + "}";
                            writer.write("event: reasoning\n");
                            writer.write("data: " + reasoningJson + "\n\n");
                            writer.flush();
                        }
                        // 发送正式回复
                        if (contentBuffer.length() > 0) {
                            String contentJson = "{\"type\":\"message\",\"content\":" + objectMapper.writeValueAsString(contentBuffer.toString()) + "}";
                            writer.write("event: message\n");
                            writer.write("data: " + contentJson + "\n\n");
                            writer.flush();
                        }
                        writer.write("event: done\n");
                        writer.write("data: {\"type\":\"done\"}\n\n");
                        writer.flush();
                        break;
                    }

                    try {
                        JsonNode jsonNode = objectMapper.readTree(data);
                        JsonNode choices = jsonNode.get("choices");
                        if (choices != null && choices.isArray() && choices.size() > 0) {
                            JsonNode delta = choices.get(0).get("delta");
                            if (delta != null) {
                                // 处理思考过程（R1 模型）
                                if (delta.has("reasoning_content") && !delta.get("reasoning_content").isNull()) {
                                    String reasoning = delta.get("reasoning_content").asText();
                                    System.out.println(">>> [AI] 收到思考：" + reasoning);
                                    if (!reasoning.isEmpty()) {
                                        reasoningBuffer.append(reasoning);
                                        String reasoningJson = "{\"type\":\"reasoning\",\"content\":" + objectMapper.writeValueAsString(reasoning) + "}";
                                        writer.write("event: reasoning\n");
                                        writer.write("data: " + reasoningJson + "\n\n");
                                        writer.flush();
                                    }
                                }
                                // 处理正式回复
                                if (delta.has("content") && !delta.get("content").isNull()) {
                                    String content = delta.get("content").asText();
                                    System.out.println(">>> [AI] 收到内容：" + content);
                                    if (!content.isEmpty()) {
                                        contentBuffer.append(content);
                                        String contentJson = "{\"type\":\"message\",\"content\":" + objectMapper.writeValueAsString(content) + "}";
                                        writer.write("event: message\n");
                                        writer.write("data: " + contentJson + "\n\n");
                                        writer.flush();
                                    }
                                }
                            }
                        }
                    } catch (Exception e) {
                        System.err.println(">>> [AI] 解析流数据失败：" + e.getMessage());
                    }
                }
            }
        }
    }

    private String extractMessageContent(JsonNode responseJson) {
        JsonNode choices = responseJson.get("choices");
        if (choices != null && choices.isArray() && choices.size() > 0) {
            JsonNode message = choices.get(0).get("message");
            if (message != null && message.has("content")) {
                return message.get("content").asText();
            }
        }
        return "";
    }

    private Map<String, Object> parseActionCommand(String message) {
        try {
            int startIdx = message.indexOf("{\"action\"");
            if (startIdx != -1) {
                int endIdx = message.indexOf("}", startIdx);
                if (endIdx != -1) {
                    String jsonStr = message.substring(startIdx, endIdx + 1);
                    JsonNode actionNode = objectMapper.readTree(jsonStr);

                    Map<String, Object> action = new HashMap<>();
                    action.put("action", actionNode.get("action").asText());

                    if (actionNode.has("songId")) {
                        action.put("songId", actionNode.get("songId").asText());
                    }
                    if (actionNode.has("keyword")) {
                        action.put("keyword", actionNode.get("keyword").asText());
                    }

                    return action;
                }
            }
        } catch (Exception e) {
            System.err.println(">>> [AI] 解析控制指令失败：" + e.getMessage());
        }
        return null;
    }

    private Map<String, Object> buildErrorResponse(String message) {
        Map<String, Object> error = new HashMap<>();
        error.put("success", false);
        error.put("error", message);
        return error;
    }

    @GetMapping("/health")
    public ResponseEntity<?> health() {
        Map<String, Object> status = new HashMap<>();
        status.put("status", "UP");
        status.put("apiKeyConfigured", deepseekApiKey != null && !deepseekApiKey.isEmpty());
        return ResponseEntity.ok(status);
    }
}
