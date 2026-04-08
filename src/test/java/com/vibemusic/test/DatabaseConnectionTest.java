package com.vibemusic.test;

import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import com.vibemusic.dao.MusicDAO;
import com.vibemusic.dao.impl.MusicDAOImplMySQL;
import com.vibemusic.model.Music;

/**
 * 数据库连接测试类
 */
public class DatabaseConnectionTest {
    
    public static void main(String[] args) {
        System.out.println("开始测试数据库连接...");
        
        try {
            // 创建数据源
            DriverManagerDataSource dataSource = new DriverManagerDataSource();
            dataSource.setDriverClassName("com.mysql.cj.jdbc.Driver");
            dataSource.setUrl("jdbc:mysql://localhost:3306/music_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8");
            dataSource.setUsername("root");
            dataSource.setPassword("123456");
            
            // 创建JdbcTemplate
            JdbcTemplate jdbcTemplate = new JdbcTemplate(dataSource);
            
            // 创建DAO实例
            MusicDAO musicDAO = new MusicDAOImplMySQL();
            // musicDAO.setJdbcTemplate(jdbcTemplate);
            
            // 测试查询
            System.out.println("测试查询所有音乐...");
            List<Music> allMusic = musicDAO.findAll();
            System.out.println("查询到 " + allMusic.size() + " 首歌曲");
            
            // 测试备份
            System.out.println("测试备份功能...");
            boolean backupSuccess = musicDAO.backupMusicData();
            System.out.println(backupSuccess ? "备份成功" : "备份失败");
            
            System.out.println("数据库连接测试完成！");
            
        } catch (Exception e) {
            System.err.println("数据库连接测试失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
}