package com.vibemusic.dao.impl;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.dao.MusicDAO;
import com.vibemusic.model.Music;

/**
 * 音乐元数据DAO实现类（文件存储）
 */
public class MusicDAOImpl implements MusicDAO {
    // 文件存储路径
    private static final String MUSIC_DATA_FILE = "music_data.json";
    // JSON对象映射器
    private static final ObjectMapper objectMapper = new ObjectMapper();
    // 内存缓存
    private List<Music> musicList = new ArrayList<>();

    /**
     * 构造函数，加载音乐数据
     */
    public MusicDAOImpl() {
        loadMusicData();
        // 移除重复歌曲
        removeDuplicateMusic();
        // 如果没有数据，初始化一些示例数据
        if (musicList.isEmpty()) {
            initSampleData();
        }
    }
    
    /**
     * 移除重复的歌曲
     * 使用标题和艺术家组合作为唯一标识
     */
    @Override
    public int removeDuplicateMusic() {
        long beforeCount = musicList.size();
        
        // 使用流和集合去重，保留第一个出现的歌曲
        musicList = musicList.stream()
                .collect(Collectors.toMap(
                        music -> music.getTitle() + "_" + music.getArtist(), // 标题+艺术家作为唯一标识
                        music -> music,
                        (existing, duplicate) -> existing // 保留第一个出现的
                ))
                .values()
                .stream()
                .collect(Collectors.toList());
        
        long afterCount = musicList.size();
        int removedCount = (int) (beforeCount - afterCount);
        if (removedCount > 0) {
            System.out.println("移除了 " + removedCount + " 首重复歌曲");
            saveMusicData(); // 保存去重后的数据
        }
        return removedCount;
    }

    /**
     * 初始化示例数据
     */
    private void initSampleData() {
        // 使用Jamendo上真实存在的示例歌曲
        Music music1 = new Music();
        music1.setId("1");
        music1.setTitle("Night Drive");
        music1.setArtist("The Koxx");
        music1.setAlbum("Access OK");
        music1.setDuration(238);
        music1.setAudioUrl("https://mp3d.jamendo.com/?trackid=196769&format=mp32");
        music1.setCoverUrl("https://picsum.photos/120/120?random=1");
        music1.setGenre("Rock");
        music1.setPlayCount(1000);
        music1.setCreateTime(System.currentTimeMillis());
        music1.setUpdateTime(System.currentTimeMillis());
        musicList.add(music1);

        Music music2 = new Music();
        music2.setId("2");
        music2.setTitle("Elephant Memories");
        music2.setArtist("Kara Square");
        music2.setAlbum("Elephant Memories");
        music2.setDuration(183);
        music2.setAudioUrl("https://mp3d.jamendo.com/?trackid=1380514&format=mp32");
        music2.setCoverUrl("https://picsum.photos/120/120?random=2");
        music2.setGenre("Pop");
        music2.setPlayCount(2000);
        music2.setCreateTime(System.currentTimeMillis());
        music2.setUpdateTime(System.currentTimeMillis());
        musicList.add(music2);

        Music music3 = new Music();
        music3.setId("3");
        music3.setTitle("Sunset Boulevard");
        music3.setArtist("The Koxx");
        music3.setAlbum("Access OK");
        music3.setDuration(253);
        music3.setAudioUrl("https://mp3d.jamendo.com/?trackid=196770&format=mp32");
        music3.setCoverUrl("https://picsum.photos/120/120?random=3");
        music3.setGenre("Rock");
        music3.setPlayCount(3000);
        music3.setCreateTime(System.currentTimeMillis());
        music3.setUpdateTime(System.currentTimeMillis());
        musicList.add(music3);

        // 保存到文件
        saveMusicData();
    }

    /**
     * 从文件加载音乐数据
     */
    private void loadMusicData() {
        File dataFile = new File(MUSIC_DATA_FILE);
        if (dataFile.exists()) {
            try {
                musicList = objectMapper.readValue(dataFile, new TypeReference<List<Music>>() {});
            } catch (IOException e) {
                e.printStackTrace();
                musicList = new ArrayList<>();
            }
        } else {
            musicList = new ArrayList<>();
        }
    }

    /**
     * 保存音乐数据到文件
     */
    private void saveMusicData() {
        try {
            objectMapper.writeValue(new File(MUSIC_DATA_FILE), musicList);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    @Override
    public Music findById(String id) {
        return musicList.stream()
                .filter(music -> music.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    @Override
    public List<Music> findAll() {
        return new ArrayList<>(musicList);
    }

    @Override
    public List<Music> findByCondition(String title, String artist, String album, String genre) {
        return musicList.stream()
                .filter(music -> {
                    boolean match = true;
                    if (title != null && !title.isEmpty()) {
                        match = match && music.getTitle().toLowerCase().contains(title.toLowerCase());
                    }
                    if (artist != null && !artist.isEmpty()) {
                        match = match && music.getArtist().toLowerCase().contains(artist.toLowerCase());
                    }
                    if (album != null && !album.isEmpty()) {
                        match = match && music.getAlbum().toLowerCase().contains(album.toLowerCase());
                    }
                    if (genre != null && !genre.isEmpty()) {
                        match = match && music.getGenre().toLowerCase().equals(genre.toLowerCase());
                    }
                    return match;
                })
                .collect(Collectors.toList());
    }

    @Override
    public boolean save(Music music) {
        // 检查ID是否已存在
        if (findById(music.getId()) != null) {
            return false;
        }
        music.setCreateTime(System.currentTimeMillis());
        music.setUpdateTime(System.currentTimeMillis());
        boolean result = musicList.add(music);
        if (result) {
            saveMusicData();
        }
        return result;
    }

    @Override
    public boolean update(Music music) {
        for (int i = 0; i < musicList.size(); i++) {
            if (musicList.get(i).getId().equals(music.getId())) {
                music.setUpdateTime(System.currentTimeMillis());
                musicList.set(i, music);
                saveMusicData();
                return true;
            }
        }
        return false;
    }

    @Override
    public boolean deleteById(String id) {
        boolean result = musicList.removeIf(music -> music.getId().equals(id));
        if (result) {
            saveMusicData();
        }
        return result;
    }

    @Override
    public boolean updatePlayCount(String id, int increment) {
        Music music = findById(id);
        if (music != null) {
            music.setPlayCount(music.getPlayCount() + increment);
            music.setUpdateTime(System.currentTimeMillis());
            return update(music);
        }
        return false;
    }

    @Override
    public List<Music> findHotMusic(int limit) {
        return musicList.stream()
                .sorted((m1, m2) -> Integer.compare(m2.getPlayCount(), m1.getPlayCount()))
                .limit(limit)
                .collect(Collectors.toList());
    }
    
    @Override
    public int deleteTestMusic() {
        return 0;
    }
    
    @Override
    public int deleteMusicBySource(String source) {
        return 0;
    }
    
    @Override
    public int deleteByCondition(String title, String artist, String album) {
        return 0;
    }
    
    @Override
    public boolean backupMusicData() {
        try {
            String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss", Locale.CHINA).format(new Date());
            String backupFile = "backup_music_" + timestamp + ".sql";
            String backupPath = System.getProperty("user.dir") + File.separator + backupFile;
            
            try (FileWriter writer = new FileWriter(backupPath)) {
                writer.write("-- 音乐数据备份 - " + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.CHINA).format(new Date()) + "\n");
                writer.write("-- 备份文件: " + backupFile + "\n\n");
                
                for (Music music : musicList) {
                    writer.write(String.format(
                        "('%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s', '%s'),\n",
                        escapeSql(music.getId()),
                        escapeSql(music.getTitle()),
                        escapeSql(music.getArtist()),
                        escapeSql(music.getAlbum()),
                        String.valueOf(music.getDuration()),
                        escapeSql(music.getAudioUrl()),
                        escapeSql(music.getCoverUrl()),
                        escapeSql(music.getGenre()),
                        String.valueOf(music.getPlayCount()),
                        String.valueOf(music.getCreateTime()),
                        String.valueOf(music.getUpdateTime()),
                        escapeSql(music.getSource()),
                        music.isTest() ? "1" : "0"
                    ));
                }
                
                System.out.println("音乐数据已备份到: " + backupPath);
                return true;
            }
        } catch (IOException e) {
            System.err.println("备份数据失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    private String escapeSql(String str) {
        if (str == null) {
            return "NULL";
        }
        return "'" + str.replace("'", "''") + "'";
    }
}