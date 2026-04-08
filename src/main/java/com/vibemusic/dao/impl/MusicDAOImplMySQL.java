package com.vibemusic.dao.impl;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.transaction.annotation.Transactional;

import com.vibemusic.dao.MusicDAO;
import com.vibemusic.model.Music;

/**
 * 音乐元数据DAO实现类（MySQL数据库）
 */
public class MusicDAOImplMySQL implements MusicDAO {
    
    @Autowired
    private JdbcTemplate jdbcTemplate;
    
    public MusicDAOImplMySQL() {
        // JdbcTemplate将通过Spring注入
    }
    
    @Override
    public Music findById(String id) {
        String sql = "SELECT * FROM music WHERE id = ?";
        List<Music> result = jdbcTemplate.query(sql, new Object[]{id}, new MusicRowMapper());
        return result.isEmpty() ? null : result.get(0);
    }
    
    @Override
    public List<Music> findAll() {
        String sql = "SELECT * FROM music";
        return jdbcTemplate.query(sql, new MusicRowMapper());
    }
    
    @Override
    public List<Music> findByCondition(String title, String artist, String album, String genre) {
        StringBuilder sql = new StringBuilder("SELECT * FROM music WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (title != null && !title.isEmpty()) {
            sql.append(" AND title LIKE ?");
            params.add("%" + title + "%");
        }
        if (artist != null && !artist.isEmpty()) {
            sql.append(" AND artist LIKE ?");
            params.add("%" + artist + "%");
        }
        if (album != null && !album.isEmpty()) {
            sql.append(" AND album LIKE ?");
            params.add("%" + album + "%");
        }
        if (genre != null && !genre.isEmpty()) {
            sql.append(" AND genre = ?");
            params.add(genre);
        }
        
        return jdbcTemplate.query(sql.toString(), params.toArray(), new MusicRowMapper());
    }
    
    @Override
    public boolean save(Music music) {
        String sql = "INSERT INTO music (id, title, artist, album, duration, audio_url, cover_url, genre, play_count, create_time, update_time, source, is_test) " +
                   "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        int result = jdbcTemplate.update(sql,
                music.getId(),
                music.getTitle(),
                music.getArtist(),
                music.getAlbum(),
                music.getDuration(),
                music.getAudioUrl(),
                music.getCoverUrl(),
                music.getGenre(),
                music.getPlayCount(),
                music.getCreateTime(),
                music.getUpdateTime(),
                music.getSource(),
                music.isTest() ? 1 : 0);
        
        return result > 0;
    }
    
    @Override
    public boolean update(Music music) {
        String sql = "UPDATE music SET title=?, artist=?, album=?, duration=?, audio_url=?, cover_url=?, genre=?, play_count=?, update_time=?, source=?, is_test=? WHERE id=?";
        
        int result = jdbcTemplate.update(sql,
                music.getTitle(),
                music.getArtist(),
                music.getAlbum(),
                music.getDuration(),
                music.getAudioUrl(),
                music.getCoverUrl(),
                music.getGenre(),
                music.getPlayCount(),
                music.getUpdateTime(),
                music.getSource(),
                music.isTest() ? 1 : 0,
                music.getId());
        
        return result > 0;
    }
    
    @Override
    public boolean deleteById(String id) {
        String sql = "DELETE FROM music WHERE id = ?";
        int result = jdbcTemplate.update(sql, id);
        return result > 0;
    }
    
    @Override
    public boolean updatePlayCount(String id, int increment) {
        String sql = "UPDATE music SET play_count = play_count + ?, update_time = ? WHERE id = ?";
        int result = jdbcTemplate.update(sql, increment, System.currentTimeMillis(), id);
        return result > 0;
    }
    
    @Override
    public List<Music> findHotMusic(int limit) {
        String sql = "SELECT * FROM music ORDER BY play_count DESC LIMIT ?";
        return jdbcTemplate.query(sql, new Object[]{limit}, new MusicRowMapper());
    }
    
    @Override
    @Transactional
    public int removeDuplicateMusic() {
        String sql = "DELETE m1 FROM music m1 " +
                   "INNER JOIN music m2 ON m1.title = m2.title AND m1.artist = m2.artist AND m1.album = m2.album " +
                   "WHERE m1.id > m2.id";
        
        int result = jdbcTemplate.update(sql);
        System.out.println("移除了 " + result + " 首重复歌曲");
        return result;
    }
    
    /**
     * 删除所有测试歌曲
     */
    @Transactional
    public int deleteTestMusic() {
        String sql = "DELETE FROM music WHERE is_test = 1";
        int result = jdbcTemplate.update(sql);
        System.out.println("删除了 " + result + " 首测试歌曲");
        return result;
    }
    
    /**
     * 根据来源删除歌曲
     */
    @Transactional
    public int deleteMusicBySource(String source) {
        String sql = "DELETE FROM music WHERE source = ?";
        int result = jdbcTemplate.update(sql, source);
        System.out.println("删除了 " + result + " 首来源为 '" + source + "' 的歌曲");
        return result;
    }
    
    /**
     * 根据条件删除歌曲
     */
    @Transactional
    public int deleteByCondition(String title, String artist, String album) {
        StringBuilder sql = new StringBuilder("DELETE FROM music WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (title != null && !title.isEmpty()) {
            sql.append(" AND title = ?");
            params.add(title);
        }
        if (artist != null && !artist.isEmpty()) {
            sql.append(" AND artist = ?");
            params.add(artist);
        }
        if (album != null && !album.isEmpty()) {
            sql.append(" AND album = ?");
            params.add(album);
        }
        
        int result = jdbcTemplate.update(sql.toString(), params.toArray());
        System.out.println("删除了 " + result + " 首符合条件的歌曲");
        return result;
    }
    
    /**
     * 备份音乐数据到SQL文件
     */
    @Transactional
    public boolean backupMusicData() {
        try {
            String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss", Locale.CHINA).format(new Date());
            String backupFile = "backup_music_" + timestamp + ".sql";
            String backupPath = System.getProperty("user.dir") + File.separator + backupFile;
            
            try (FileWriter writer = new FileWriter(backupPath)) {
                writer.write("-- 音乐数据备份 - " + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.CHINA).format(new Date()) + "\n");
                writer.write("-- 备份文件: " + backupFile + "\n\n");
                
                List<Music> allMusic = findAll();
                writer.write("INSERT INTO music (id, title, artist, album, duration, audio_url, cover_url, genre, play_count, create_time, update_time, source, is_test) VALUES\n");
                
                for (Music music : allMusic) {
                    writer.write(String.format(
                        "('%s', '%s', '%s', %d, '%s', '%s', '%s', %d, %d, %d, '%s', %d),\n",
                        escapeSql(music.getId()),
                        escapeSql(music.getTitle()),
                        escapeSql(music.getArtist()),
                        escapeSql(music.getAlbum()),
                        music.getDuration(),
                        escapeSql(music.getAudioUrl()),
                        escapeSql(music.getCoverUrl()),
                        escapeSql(music.getGenre()),
                        music.getPlayCount(),
                        music.getCreateTime(),
                        music.getUpdateTime(),
                        escapeSql(music.getSource()),
                        music.isTest() ? 1 : 0
                    ));
                }
                
                System.out.println("音乐数据已备份到: " + backupPath);
                return true;
            }
        } catch (IOException e) {
            System.err.println("备份数据失败: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 转义SQL字符串
     */
    private String escapeSql(String str) {
        if (str == null) {
            return "NULL";
        }
        return "'" + str.replace("'", "''") + "'";
    }
    
    /**
     * Music行映射器
     */
    private static class MusicRowMapper implements RowMapper<Music> {
        @Override
        public Music mapRow(ResultSet rs, int rowNum) throws SQLException {
            Music music = new Music();
            music.setId(rs.getString("id"));
            music.setTitle(rs.getString("title"));
            music.setArtist(rs.getString("artist"));
            music.setAlbum(rs.getString("album"));
            music.setDuration(rs.getInt("duration"));
            music.setAudioUrl(rs.getString("audio_url"));
            music.setCoverUrl(rs.getString("cover_url"));
            music.setGenre(rs.getString("genre"));
            music.setPlayCount(rs.getInt("play_count"));
            music.setCreateTime(rs.getLong("create_time"));
            music.setUpdateTime(rs.getLong("update_time"));
            music.setSource(rs.getString("source"));
            music.setTest(rs.getInt("is_test") == 1);
            return music;
        }
    }
}