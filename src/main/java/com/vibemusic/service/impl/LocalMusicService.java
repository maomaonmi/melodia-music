package com.vibemusic.service.impl;

import com.vibemusic.model.Music;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

/**
 * 本地音乐存储管理服务
 * 负责处理本地音乐文件的存储和管理
 */
public class LocalMusicService {
    
    // 本地音乐存储目录
    private static final String LOCAL_MUSIC_DIR = "music";
    // 本地封面存储目录
    private static final String LOCAL_COVER_DIR = "covers";
    
    // 支持的音频文件格式
    private static final List<String> SUPPORTED_AUDIO_FORMATS = List.of(".mp3", ".wav", ".flac", ".ogg", ".aac");
    
    /**
     * 扫描本地音乐目录，获取所有音乐文件
     * @return 音乐列表
     */
    public List<Music> scanLocalMusic() {
        List<Music> musicList = new ArrayList<>();
        
        File musicDir = new File(LOCAL_MUSIC_DIR);
        if (!musicDir.exists() || !musicDir.isDirectory()) {
            return musicList;
        }
        
        try (Stream<Path> paths = Files.walk(Paths.get(LOCAL_MUSIC_DIR))) {
            List<File> musicFiles = paths
                    .filter(Files::isRegularFile)
                    .map(Path::toFile)
                    .filter(file -> SUPPORTED_AUDIO_FORMATS.stream()
                            .anyMatch(format -> file.getName().toLowerCase().endsWith(format)))
                    .collect(Collectors.toList());
            
            // 为每个音乐文件创建Music对象
            for (File file : musicFiles) {
                Music music = createMusicFromFile(file);
                if (music != null) {
                    musicList.add(music);
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        return musicList;
    }
    
    /**
     * 从本地文件创建Music对象
     * @param file 音乐文件
     * @return Music对象
     */
    private Music createMusicFromFile(File file) {
        try {
            Music music = new Music();
            
            // 设置基本信息
            music.setId(String.valueOf(file.hashCode()));
            music.setTitle(extractTitleFromFilename(file.getName()));
            music.setArtist("Unknown Artist");
            music.setAlbum("Unknown Album");
            music.setGenre("Unknown");
            music.setDuration(extractDurationFromFile(file));
            music.setAudioUrl(file.getAbsolutePath());
            
            // 查找对应的封面文件
            String coverPath = findCoverForMusic(file);
            music.setCoverUrl(coverPath != null ? coverPath : "https://picsum.photos/120/120?random=" + file.hashCode());
            
            music.setPlayCount(0);
            music.setCreateTime(file.lastModified());
            music.setUpdateTime(file.lastModified());
            
            // 提取元数据（简化实现，实际需要使用专门的库如Jaudiotagger）
            extractMetadataFromFile(file, music);
            
            return music;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * 从文件名提取标题
     * @param filename 文件名
     * @return 标题
     */
    private String extractTitleFromFilename(String filename) {
        // 移除文件扩展名
        int lastDotIndex = filename.lastIndexOf('.');
        if (lastDotIndex != -1) {
            filename = filename.substring(0, lastDotIndex);
        }
        
        // 移除可能的数字前缀和分隔符
        return filename.replaceAll("^\\d+[-.\\s]+", "")
                      .replaceAll("[_.]+", " ")
                      .trim();
    }
    
    /**
     * 从文件提取时长（简化实现）
     * @param file 音乐文件
     * @return 时长（秒）
     */
    private int extractDurationFromFile(File file) {
        // 简化实现，实际需要使用专门的库如Jaudiotagger
        // 这里返回一个随机值作为演示
        return 180 + (int) (Math.random() * 120);
    }
    
    /**
     * 从文件提取元数据（简化实现）
     * @param file 音乐文件
     * @param music Music对象
     */
    private void extractMetadataFromFile(File file, Music music) {
        // 简化实现，实际需要使用专门的库如Jaudiotagger
        // 这里可以添加实际的元数据提取逻辑
        
        // 示例：尝试从文件名中提取艺术家和标题
        String filename = file.getName();
        int lastDotIndex = filename.lastIndexOf('.');
        if (lastDotIndex != -1) {
            filename = filename.substring(0, lastDotIndex);
        }
        
        // 尝试使用"艺术家 - 标题"格式解析
        String[] parts = filename.split("\\s*-\\s*");
        if (parts.length == 2) {
            music.setArtist(parts[0].trim());
            music.setTitle(parts[1].trim());
        }
    }
    
    /**
     * 查找音乐对应的封面文件
     * @param musicFile 音乐文件
     * @return 封面文件路径，找不到则返回null
     */
    private String findCoverForMusic(File musicFile) {
        // 查找与音乐文件同名的图片文件
        String musicFilename = musicFile.getName();
        int lastDotIndex = musicFilename.lastIndexOf('.');
        if (lastDotIndex == -1) {
            return null;
        }
        
        String baseName = musicFilename.substring(0, lastDotIndex);
        File parentDir = musicFile.getParentFile();
        
        // 支持的图片格式
        List<String> imageFormats = List.of(".jpg", ".jpeg", ".png", ".gif");
        
        // 查找同名图片文件
        for (String format : imageFormats) {
            File coverFile = new File(parentDir, baseName + format);
            if (coverFile.exists()) {
                return coverFile.getAbsolutePath();
            }
        }
        
        // 查找文件夹中的cover图片
        File coverFile = new File(parentDir, "cover.jpg");
        if (coverFile.exists()) {
            return coverFile.getAbsolutePath();
        }
        coverFile = new File(parentDir, "folder.jpg");
        if (coverFile.exists()) {
            return coverFile.getAbsolutePath();
        }
        
        return null;
    }
    
    /**
     * 添加音乐文件到本地存储
     * @param musicFile 音乐文件
     * @return 保存后的Music对象
     */
    public Music addMusicFile(File musicFile) {
        try {
            // 检查文件格式是否支持
            String fileName = musicFile.getName().toLowerCase();
            boolean isSupportedFormat = SUPPORTED_AUDIO_FORMATS.stream()
                    .anyMatch(format -> fileName.endsWith(format));
            
            if (!isSupportedFormat) {
                return null;
            }
            
            // 创建目标目录（如果不存在）
            File destDir = new File(LOCAL_MUSIC_DIR);
            if (!destDir.exists()) {
                destDir.mkdirs();
            }
            
            // 复制文件到目标目录
            Path sourcePath = musicFile.toPath();
            Path destPath = Paths.get(LOCAL_MUSIC_DIR, musicFile.getName());
            Files.copy(sourcePath, destPath);
            
            // 创建Music对象
            return createMusicFromFile(destPath.toFile());
        } catch (IOException e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * 删除本地音乐文件
     * @param musicId 音乐ID
     * @return 是否删除成功
     */
    public boolean deleteMusicFile(String musicId) {
        try {
            List<Music> musicList = scanLocalMusic();
            Music musicToDelete = musicList.stream()
                    .filter(music -> music.getId().equals(musicId))
                    .findFirst()
                    .orElse(null);
            
            if (musicToDelete == null) {
                return false;
            }
            
            // 删除音频文件
            File audioFile = new File(musicToDelete.getAudioUrl());
            if (audioFile.exists()) {
                Files.delete(audioFile.toPath());
            }
            
            // 尝试删除对应的封面文件
            String coverUrl = musicToDelete.getCoverUrl();
            if (coverUrl != null && !coverUrl.startsWith("http")) {
                File coverFile = new File(coverUrl);
                if (coverFile.exists()) {
                    Files.delete(coverFile.toPath());
                }
            }
            
            return true;
        } catch (IOException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 更新音乐元数据
     * @param music 更新后的Music对象
     * @return 是否更新成功
     */
    public boolean updateMusicMetadata(Music music) {
        try {
            // 检查音乐是否存在
            List<Music> musicList = scanLocalMusic();
            Music existingMusic = musicList.stream()
                    .filter(m -> m.getId().equals(music.getId()))
                    .findFirst()
                    .orElse(null);
            
            if (existingMusic == null) {
                return false;
            }
            
            // 更新元数据（简化实现，实际需要写入文件）
            // 这里可以添加实际的元数据写入逻辑
            
            // 更新本地文件的修改时间
            File audioFile = new File(existingMusic.getAudioUrl());
            if (audioFile.exists()) {
                audioFile.setLastModified(System.currentTimeMillis());
            }
            
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 根据条件搜索本地音乐
     * @param keyword 搜索关键词
     * @return 匹配的音乐列表
     */
    public List<Music> searchLocalMusic(String keyword) {
        List<Music> musicList = scanLocalMusic();
        
        if (keyword == null || keyword.isEmpty()) {
            return musicList;
        }
        
        String lowerKeyword = keyword.toLowerCase();
        return musicList.stream()
                .filter(music -> music.getTitle().toLowerCase().contains(lowerKeyword) ||
                        music.getArtist().toLowerCase().contains(lowerKeyword) ||
                        music.getAlbum().toLowerCase().contains(lowerKeyword) ||
                        music.getGenre().toLowerCase().contains(lowerKeyword))
                .collect(Collectors.toList());
    }
    
    /**
     * 获取本地音乐目录大小
     * @return 目录大小（字节）
     */
    public long getLocalMusicDirSize() {
        try (Stream<Path> paths = Files.walk(Paths.get(LOCAL_MUSIC_DIR))) {
            return paths
                    .filter(Files::isRegularFile)
                    .mapToLong(path -> {
                        try {
                            return Files.size(path);
                        } catch (IOException e) {
                            return 0;
                        }
                    })
                    .sum();
        } catch (IOException e) {
            e.printStackTrace();
            return 0;
        }
    }
    
    /**
     * 获取本地音乐文件数量
     * @return 文件数量
     */
    public int getLocalMusicCount() {
        return scanLocalMusic().size();
    }
    
    /**
     * 清理无效的音乐条目
     * @return 清理的条目数量
     */
    public int cleanupInvalidMusic() {
        List<Music> musicList = scanLocalMusic();
        int cleanupCount = 0;
        
        for (Music music : musicList) {
            File audioFile = new File(music.getAudioUrl());
            if (!audioFile.exists()) {
                // 这里可以添加从持久化存储中删除无效条目的逻辑
                cleanupCount++;
            }
        }
        
        return cleanupCount;
    }
}