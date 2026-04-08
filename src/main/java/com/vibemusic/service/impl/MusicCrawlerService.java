package com.vibemusic.service.impl;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.channels.Channels;
import java.nio.channels.ReadableByteChannel;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.apache.http.HttpEntity;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpGet;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.util.EntityUtils;

import com.vibemusic.model.Music;

public class MusicCrawlerService {
    
    // 网易云音乐API基础URL
    private static final String NETEASE_API_BASE = "http://localhost:3000";
    // 本地音乐存储目录（在webapp下，确保Tomcat可以访问）
    private static final String LOCAL_MUSIC_DIR = "src/main/webapp/static/music";
    // 本地封面存储目录（在webapp下，确保Tomcat可以访问）
    private static final String LOCAL_COVER_DIR = "src/main/webapp/static/covers";
    
    // 初始化存储目录
    static {
        // 创建音乐存储目录
        File musicDir = new File(LOCAL_MUSIC_DIR);
        if (!musicDir.exists()) {
            musicDir.mkdirs();
        }
        
        // 创建封面存储目录
        File coverDir = new File(LOCAL_COVER_DIR);
        if (!coverDir.exists()) {
            coverDir.mkdirs();
        }
    }
    
    public List<Music> crawlMusic(String genre, int limit) {
        // 如果是网易云热门音乐，使用专门的爬虫
        if ("netease-hot".equals(genre)) {
            return crawlNetEaseHotMusic(limit);
        }
        
        // 如果是其他类型，返回空列表（暂时不爬取其他类型）
        return new ArrayList<>();
    }
    
    private String sendHttpRequest(String url) throws IOException {
        CloseableHttpClient httpClient = HttpClients.createDefault();
        HttpGet httpGet = new HttpGet(url);
        
        try (CloseableHttpResponse response = httpClient.execute(httpGet)) {
            HttpEntity entity = response.getEntity();
            if (entity != null) {
                return EntityUtils.toString(entity);
            }
        } catch (Exception e) {
            System.err.println("HTTP请求失败: " + e.getMessage());
            throw new IOException("HTTP请求失败: " + e.getMessage(), e);
        }
        
        return "";
    }
    
    private String downloadAudio(String audioUrl, String title) throws IOException {
        URL url = new URL(audioUrl);
        ReadableByteChannel rbc = Channels.newChannel(url.openStream());
        
        // 构建本地文件路径
        String fileName = title.replaceAll("[\\/:*?\"<>|]", "_") + ".mp3";
        File outputFile = new File(LOCAL_MUSIC_DIR, fileName);
        
        FileOutputStream fos = new FileOutputStream(outputFile);
        fos.getChannel().transferFrom(rbc, 0, Long.MAX_VALUE);
        fos.close();
        rbc.close();
        
        // 返回本地文件的绝对路径
        return outputFile.getAbsolutePath();
    }
    
    private String downloadCover(String coverUrl, String title) throws IOException {
        URL url = new URL(coverUrl);
        ReadableByteChannel rbc = Channels.newChannel(url.openStream());
        
        // 构建本地文件路径
        String fileName = title.replaceAll("[\\/:*?\"<>|]", "_") + ".jpg";
        File outputFile = new File(LOCAL_COVER_DIR, fileName);
        
        FileOutputStream fos = new FileOutputStream(outputFile);
        fos.getChannel().transferFrom(rbc, 0, Long.MAX_VALUE);
        fos.close();
        rbc.close();
        
        // 返回本地文件的绝对路径
        return outputFile.getAbsolutePath();
    }
    
    private String extractMusicUrlFromJson(String json) {
        try {
            // 使用正则表达式提取音乐URL
            Pattern pattern = Pattern.compile("\"url\":\"(.*?)\"");
            Matcher matcher = pattern.matcher(json);
            
            if (matcher.find()) {
                String url = matcher.group(1);
                System.out.println("成功提取音乐URL: " + url);
                return url;
            }
            
            System.out.println("警告：无法从JSON中提取音乐URL");
            return "";
            
        } catch (Exception e) {
            System.err.println("提取音乐URL失败: " + e.getMessage());
            return "";
        }
    }
    
    private String getMusicUrlV1(String musicId, String level) throws IOException {
        try {
            // 使用网易云音乐API新版本接口获取音乐URL
            String apiUrl = NETEASE_API_BASE + "/song/url/v1?id=" + musicId;
            if (level != null && !level.isEmpty()) {
                apiUrl += "&level=" + level;
            }
            System.out.println("正在获取音乐URL（新版本）: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到音乐URL响应，长度: " + response.length());
            
            // 解析响应，提取音乐URL
            String musicUrl = extractMusicUrlFromJson(response);
            
            if (!musicUrl.isEmpty()) {
                System.out.println("成功获取音乐URL: " + musicUrl);
                return musicUrl;
            } else {
                System.out.println("警告：无法从响应中提取音乐URL");
                return "";
            }
            
        } catch (Exception e) {
            System.err.println("获取音乐URL失败: " + e.getMessage());
            return "";
        }
    }
    
    private String getMusicUrl(String musicId, String br) throws IOException {
        try {
            // 使用网易云音乐API接口获取音乐URL
            String apiUrl = NETEASE_API_BASE + "/song/url?id=" + musicId;
            if (br != null && !br.isEmpty()) {
                apiUrl += "&br=" + br;
            }
            System.out.println("正在获取音乐URL: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到音乐URL响应，长度: " + response.length());
            
            // 解析响应，提取音乐URL
            String musicUrl = extractMusicUrlFromJson(response);
            
            if (!musicUrl.isEmpty()) {
                System.out.println("成功获取音乐URL: " + musicUrl);
                return musicUrl;
            } else {
                System.out.println("警告：无法从响应中提取音乐URL");
                return "";
            }
            
        } catch (Exception e) {
            System.err.println("获取音乐URL失败: " + e.getMessage());
            return "";
        }
    }
    
    private boolean checkMusicAvailable(String musicId) throws IOException {
        try {
            // 检查音乐是否可用
            String apiUrl = NETEASE_API_BASE + "/check/music?id=" + musicId;
            System.out.println("正在检查音乐是否可用: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到音乐可用性检查响应，长度: " + response.length());
            
            // 解析响应，检查音乐是否可用
            if (response.contains("\"success\":true")) {
                System.out.println("音乐可用: " + musicId);
                return true;
            } else if (response.contains("\"success\":false")) {
                System.out.println("音乐不可用: " + musicId);
                return false;
            }
            
            System.out.println("警告：无法从响应中判断音乐可用性");
            return false;
            
        } catch (Exception e) {
            System.err.println("检查音乐可用性失败: " + e.getMessage());
            return false;
        }
    }
    
    private String getGrayMusicUrl(String musicId) throws IOException {
        try {
            // 使用UnblockNeteaseMusic支持的灰色歌曲链接接口
            String apiUrl = NETEASE_API_BASE + "/song/url/match?id=" + musicId;
            System.out.println("正在获取灰色歌曲链接: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到灰色歌曲链接响应，长度: " + response.length());
            
            // 解析响应，提取音乐URL（灰色歌曲链接的URL在"data"字段中）
            String musicUrl = extractGrayMusicUrlFromJson(response);
            
            if (!musicUrl.isEmpty()) {
                System.out.println("成功获取灰色歌曲链接: " + musicUrl);
                return musicUrl;
            } else {
                System.out.println("警告：无法从响应中提取灰色歌曲链接");
                return "";
            }
            
        } catch (Exception e) {
            System.err.println("获取灰色歌曲链接失败: " + e.getMessage());
            return "";
        }
    }
    
    private String extractGrayMusicUrlFromJson(String json) {
        try {
            // 灰色歌曲链接的URL在"data"字段中
            Pattern pattern = Pattern.compile("\"data\"\\s*:\\s*\"(https?://[^\"]+)\"");
            Matcher matcher = pattern.matcher(json);
            
            if (matcher.find()) {
                String url = matcher.group(1);
                System.out.println("成功提取灰色歌曲URL: " + url);
                return url;
            }
            
            System.out.println("警告：无法从JSON中提取灰色歌曲URL");
            return "";
            
        } catch (Exception e) {
            System.err.println("提取灰色歌曲URL失败: " + e.getMessage());
            return "";
        }
    }
    
    private List<Music> searchMusic(String keywords, int limit) throws IOException {
        return searchMusic(keywords, limit, 0, 1);
    }
    
    private List<Music> searchMusic(String keywords, int limit, int offset, int type) throws IOException {
        try {
            // 使用网易云音乐API搜索音乐
            String apiUrl = NETEASE_API_BASE + "/search?keywords=" + URLEncoder.encode(keywords, "UTF-8");
            if (limit > 0) {
                apiUrl += "&limit=" + limit;
            }
            if (offset > 0) {
                apiUrl += "&offset=" + offset;
            }
            if (type > 0) {
                apiUrl += "&type=" + type;
            }
            System.out.println("正在搜索音乐: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到搜索响应，长度: " + response.length());
            
            // 解析响应，提取搜索结果
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("搜索完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("搜索音乐失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> searchMusicCloud(String keywords, int limit, int offset, int type) throws IOException {
        try {
            // 使用网易云音乐API更全的搜索接口
            String apiUrl = NETEASE_API_BASE + "/cloudsearch?keywords=" + URLEncoder.encode(keywords, "UTF-8");
            if (limit > 0) {
                apiUrl += "&limit=" + limit;
            }
            if (offset > 0) {
                apiUrl += "&offset=" + offset;
            }
            if (type > 0) {
                apiUrl += "&type=" + type;
            }
            System.out.println("正在搜索音乐（更全）: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到搜索响应，长度: " + response.length());
            
            // 解析响应，提取搜索结果
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("搜索完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("搜索音乐失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> getHotSearchList() throws IOException {
        try {
            // 使用网易云音乐API获取热门搜索列表（简略）
            String apiUrl = NETEASE_API_BASE + "/search/hot";
            System.out.println("正在获取热门搜索列表（简略）: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到热门搜索列表响应，长度: " + response.length());
            
            // 解析响应，提取热门搜索列表
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("获取热门搜索列表完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("获取热门搜索列表失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> getHotSearchListDetail() throws IOException {
        try {
            // 使用网易云音乐API获取热门搜索列表（详细）
            String apiUrl = NETEASE_API_BASE + "/search/hot/detail";
            System.out.println("正在获取热门搜索列表（详细）: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到热门搜索列表响应，长度: " + response.length());
            
            // 解析响应，提取热门搜索列表
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("获取热门搜索列表（详细）完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("获取热门搜索列表（详细）失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> getSearchSuggest(String keywords, String type) throws IOException {
        try {
            // 使用网易云音乐API获取搜索建议
            String apiUrl = NETEASE_API_BASE + "/search/suggest?keywords=" + URLEncoder.encode(keywords, "UTF-8");
            if (type != null && !type.isEmpty()) {
                apiUrl += "&type=" + type;
            }
            System.out.println("正在获取搜索建议: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到搜索建议响应，长度: " + response.length());
            
            // 解析响应，提取搜索建议
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("获取搜索建议完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("获取搜索建议失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> searchMultiMatch(String keywords) throws IOException {
        try {
            // 使用网易云音乐API搜索多重匹配
            String apiUrl = NETEASE_API_BASE + "/search/multimatch?keywords=" + URLEncoder.encode(keywords, "UTF-8");
            System.out.println("正在搜索多重匹配: " + apiUrl);
            
            String response = sendHttpRequest(apiUrl);
            System.out.println("收到多重匹配响应，长度: " + response.length());
            
            // 解析响应，提取搜索结果
            List<Music> musicList = parseSearchResults(response);
            
            System.out.println("多重匹配搜索完成，共获取 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("多重匹配搜索失败: " + e.getMessage());
            return new ArrayList<>();
        }
    }
    
    private List<Music> parseSearchResults(String jsonResponse) {
        List<Music> musicList = new ArrayList<>();
        
        try {
            // 解析JSON响应，提取歌曲信息
            // 提取songs数组（使用更智能的方法来处理嵌套结构）
            int songsStart = jsonResponse.indexOf("\"songs\"");
            if (songsStart == -1) {
                System.out.println("未找到songs字段");
                return musicList;
            }
            
            int arrayStart = jsonResponse.indexOf("[", songsStart);
            if (arrayStart == -1) {
                System.out.println("未找到songs数组开始位置");
                return musicList;
            }
            
            // 找到songs数组的结束位置（考虑嵌套结构）
            int arrayEnd = findMatchingBracket(jsonResponse, arrayStart, '[', ']');
            if (arrayEnd == -1) {
                System.out.println("未找到songs数组结束位置");
                return musicList;
            }
            
            String songsJson = jsonResponse.substring(arrayStart + 1, arrayEnd);
            System.out.println("提取到的songs JSON长度: " + songsJson.length());
            
            // 提取每个歌曲的信息（使用更智能的方法来处理嵌套对象）
            List<String> songObjects = extractSongObjects(songsJson);
            System.out.println("提取到 " + songObjects.size() + " 个歌曲对象");
            
            int count = 0;
            for (String songJson : songObjects) {
                if (count >= 15) break;
                
                // 提取歌曲ID
                String id = extractJsonValue(songJson, "id");
                
                // 提取歌曲名称
                String name = extractJsonValue(songJson, "name");
                
                // 提取艺术家名称
                String artist = extractArtistName(songJson);
                
                // 提取专辑名称
                String album = extractAlbumName(songJson);
                
                // 提取时长（毫秒）
                String durationStr = extractJsonValue(songJson, "duration");
                int duration = 180000;
                if (durationStr != null && !durationStr.isEmpty()) {
                    try {
                        duration = Integer.parseInt(durationStr);
                    } catch (NumberFormatException e) {
                    }
                }
                
                // 创建Music对象
                Music music = new Music();
                music.setId(id);
                music.setTitle(name);
                music.setArtist(artist);
                music.setAlbum(album != null ? album : "未知专辑");
                music.setDuration(duration / 1000);
                music.setGenre("search");
                music.setPlayCount((int)(Math.random() * 1000000));
                music.setCreateTime(System.currentTimeMillis());
                music.setUpdateTime(System.currentTimeMillis());
                
                musicList.add(music);
                count++;
            }
            
            System.out.println("成功解析 " + musicList.size() + " 首歌曲");
            return musicList;
            
        } catch (Exception e) {
            System.err.println("解析搜索结果失败: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    private int findMatchingBracket(String str, int start, char open, char close) {
        int count = 1;
        for (int i = start + 1; i < str.length(); i++) {
            char c = str.charAt(i);
            if (c == open) {
                count++;
            } else if (c == close) {
                count--;
                if (count == 0) {
                    return i;
                }
            }
        }
        return -1;
    }
    
    private List<String> extractSongObjects(String songsJson) {
        List<String> songObjects = new ArrayList<>();
        int braceCount = 0;
        int startIndex = -1;
        
        for (int i = 0; i < songsJson.length(); i++) {
            char c = songsJson.charAt(i);
            
            if (c == '{') {
                if (braceCount == 0) {
                    startIndex = i;
                }
                braceCount++;
            } else if (c == '}') {
                braceCount--;
                if (braceCount == 0 && startIndex != -1) {
                    String songObject = songsJson.substring(startIndex, i + 1);
                    songObjects.add(songObject);
                    startIndex = -1;
                }
            }
        }
        
        return songObjects;
    }
    
    private String extractArtistName(String songJson) {
        try {
            // 提取artists数组
            Pattern artistsPattern = Pattern.compile("\"artists\"\\s*:\\s*\\[([^\\]]+)\\]");
            Matcher artistsMatcher = artistsPattern.matcher(songJson);
            
            if (artistsMatcher.find()) {
                String artistsJson = artistsMatcher.group(1);
                // 提取第一个艺术家的name
                Pattern namePattern = Pattern.compile("\"name\"\\s*:\\s*\"([^\"]+)\"");
                Matcher nameMatcher = namePattern.matcher(artistsJson);
                
                if (nameMatcher.find()) {
                    return nameMatcher.group(1);
                }
            }
            
            return "未知艺术家";
        } catch (Exception e) {
            return "未知艺术家";
        }
    }
    
    private String extractAlbumName(String songJson) {
        try {
            // 提取album对象
            Pattern albumPattern = Pattern.compile("\"album\"\\s*:\\s*\\{([^}]+)\\}");
            Matcher albumMatcher = albumPattern.matcher(songJson);
            
            if (albumMatcher.find()) {
                String albumJson = albumMatcher.group(1);
                // 提取album的name
                Pattern namePattern = Pattern.compile("\"name\"\\s*:\\s*\"([^\"]+)\"");
                Matcher nameMatcher = namePattern.matcher(albumJson);
                
                if (nameMatcher.find()) {
                    return nameMatcher.group(1);
                }
            }
            
            return "未知专辑";
        } catch (Exception e) {
            return "未知专辑";
        }
    }
    
    private String extractJsonValue(String json, String key) {
        try {
            // 首先尝试匹配字符串值
            Pattern pattern = Pattern.compile("\"" + key + "\"\\s*:\\s*\"([^\"]+)\"");
            Matcher matcher = pattern.matcher(json);
            
            if (matcher.find()) {
                return matcher.group(1);
            }
            
            // 如果没有找到字符串值，尝试匹配数字值
            Pattern numberPattern = Pattern.compile("\"" + key + "\"\\s*:\\s*(\\d+)");
            Matcher numberMatcher = numberPattern.matcher(json);
            
            if (numberMatcher.find()) {
                return numberMatcher.group(1);
            }
            
            return "";
            
        } catch (Exception e) {
            return "";
        }
    }
    
    private String[] extractJsonArray(String json, String key) {
        try {
            Pattern pattern = Pattern.compile("\"" + key + "\"\\s*:\\s*\\[([^\\]]+)\\]");
            Matcher matcher = pattern.matcher(json);
            
            if (matcher.find()) {
                String arrayJson = matcher.group(1);
                
                // 提取数组中的所有元素
                Pattern elementPattern = Pattern.compile("\"([^\"]+)\"");
                Matcher elementMatcher = elementPattern.matcher(arrayJson);
                
                List<String> elements = new ArrayList<>();
                while (elementMatcher.find()) {
                    elements.add(elementMatcher.group(1));
                }
                
                return elements.toArray(new String[0]);
            }
            
            return new String[0];
            
        } catch (Exception e) {
            return new String[0];
        }
    }
    
    private List<Music> crawlNetEaseHotMusic(int limit) {
        List<Music> musicList = new ArrayList<>();
        
        try {
            System.out.println("开始从网易云音乐API获取热门音乐...");
            
            // 使用搜索API获取热门歌曲的真实ID
            String[][] hotSongs = {
                {"起风了", "买辣椒也用券"},
                {"嘉宾", "张远"},
                {"孤勇者", "陈奕迅"},
                {"踏山河", "七叔（叶泽浩）"},
                {"可可托海的牧羊人", "王琪"},
                {"星辰大海", "黄霄雲"},
                {"白月光与朱砂痣", "大籽"},
                {"四季予你", "程响"},
                {"浪子闲话", "花僮"},
                {"醒不来的梦", "回小仙"},
                {"错位时空", "艾辰"},
                {"千千万万", "深海鱼子酱"},
                {"沦陷", "王靖雯"},
                {"简单的幸福", "罗聪"},
                {"清空", "王忻辰/苏星婕"}
            };
            
            // 限制爬取数量
            int actualLimit = Math.min(limit, hotSongs.length);
            
            for (int i = 0; i < actualLimit; i++) {
                Music music = new Music();
                
                // 生成唯一ID
                String uniqueId = "netease_hot_" + System.currentTimeMillis() + "_" + i;
                music.setId(uniqueId);
                
                // 设置歌曲信息
                String title = hotSongs[i][0];
                String artist = hotSongs[i][1];
                
                music.setTitle(title);
                music.setArtist(artist);
                music.setAlbum("网易云热门音乐");
                music.setDuration(180 + i * 5);
                
                // 使用网易云音乐API搜索歌曲，获取真实的音乐ID
                String musicUrl = "";
                String coverUrl = String.format("https://picsum.photos/120/120?random=%d", title.hashCode() + System.currentTimeMillis());
                
                try {
                    // 搜索歌曲，获取真实的音乐ID
                    System.out.println("正在搜索歌曲: " + title + " - " + artist);
                    List<Music> searchResults = searchMusic(title + " " + artist, 1);
                    
                    if (!searchResults.isEmpty()) {
                        String realMusicId = searchResults.get(0).getId();
                        System.out.println("找到歌曲ID: " + realMusicId);
                        
                        // 检查音乐是否可用
                        if (checkMusicAvailable(realMusicId)) {
                            // 优先使用灰色歌曲链接（可以获取完整版本）
                            System.out.println("正在为歌曲 '" + title + "' 获取音乐URL...");
                            musicUrl = getGrayMusicUrl(realMusicId);
                            
                            // 如果灰色歌曲链接失败，尝试使用官方API
                            if (musicUrl.isEmpty()) {
                                System.out.println("尝试使用官方API...");
                                musicUrl = getMusicUrlV1(realMusicId, "exhigh");
                            }
                            
                            // 如果仍然没有音乐URL，使用示例音频
                            if (musicUrl.isEmpty()) {
                                System.out.println("使用示例音频URL...");
                                String[] exampleAudios = {
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3",
                                    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3"
                                };
                                int index = Math.abs(title.hashCode()) % exampleAudios.length;
                                musicUrl = exampleAudios[index];
                            }
                        } else {
                            System.out.println("音乐不可用，跳过: " + title);
                        }
                    } else {
                        System.out.println("未找到歌曲: " + title + " - " + artist);
                    }
                    
                    // 如果有音乐URL，下载音频文件到本地
                    if (!musicUrl.isEmpty()) {
                        System.out.println("正在下载音频文件: " + musicUrl + " 对应歌曲: " + title);
                        String localAudioPath = downloadAudio(musicUrl, title);
                        
                        // 使用本地文件路径作为音频URL
                        String relativeAudioPath = "/static/music/" + new File(localAudioPath).getName();
                        music.setAudioUrl(relativeAudioPath);
                        
                        System.out.println("音频文件已下载到: " + localAudioPath);
                    } else {
                        // 如果没有音乐URL，使用空字符串
                        music.setAudioUrl("");
                        System.out.println("警告：歌曲 " + title + " 没有可用的音频URL");
                    }
                    
                    // 下载封面图片到本地
                    System.out.println("正在下载封面图片: " + coverUrl);
                    String localCoverPath = downloadCover(coverUrl, title);
                    
                    // 使用本地文件路径作为封面URL
                    String relativeCoverPath = "/static/covers/" + new File(localCoverPath).getName();
                    music.setCoverUrl(relativeCoverPath);
                    
                    System.out.println("封面图片已下载到: " + localCoverPath);
                } catch (Exception e) {
                    // 如果下载失败，使用原始URL作为备份
                    System.err.println("下载失败: " + e.getMessage());
                    music.setAudioUrl(musicUrl);
                    music.setCoverUrl(coverUrl);
                }
                
                music.setGenre("netease-hot");
                music.setPlayCount((int)(Math.random() * 1000000));
                music.setCreateTime(System.currentTimeMillis());
                music.setUpdateTime(System.currentTimeMillis());
                
                musicList.add(music);
                System.out.println("爬取到网易云热门音乐: " + music.getTitle() + " - " + music.getArtist());
            }
            
            System.out.println("网易云热门音乐爬取完成，共获取 " + musicList.size() + " 首歌曲");
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return musicList;
    }
}