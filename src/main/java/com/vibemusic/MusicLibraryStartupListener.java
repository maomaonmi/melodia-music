package com.vibemusic;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;

import org.springframework.web.context.WebApplicationContext;
import org.springframework.web.context.support.WebApplicationContextUtils;

import com.vibemusic.service.MusicCleanupService;
import com.vibemusic.service.MusicService;
import com.vibemusic.service.impl.MusicLibraryUpdateService;

public class MusicLibraryStartupListener implements ServletContextListener {
    
    private MusicLibraryUpdateService musicLibraryUpdateService;
    private Process neteaseApiProcess;
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("正在启动音乐库更新服务...");
        
        try {
            // 获取Spring应用上下文
            WebApplicationContext context = WebApplicationContextUtils.getWebApplicationContext(sce.getServletContext());
            
            if (context == null) {
                System.err.println("无法获取Spring应用上下文");
                return;
            }
            
            // 从Spring容器中获取服务实例
            MusicService musicService = context.getBean(MusicService.class);
            MusicCleanupService musicCleanupService = context.getBean(MusicCleanupService.class);
            
            // 创建音乐库更新服务实例
            musicLibraryUpdateService = new MusicLibraryUpdateService(musicService);
            
            // 启动自动更新服务（初始延迟为0，会立即执行一次更新）
            musicLibraryUpdateService.startAutoUpdate();
            
            // 执行音乐数据清理
            System.out.println("正在执行音乐数据清理...");
            musicCleanupService.cleanupMusicData();
            
            // 启动网易云音乐API服务
            startNeteaseApiService();
            
            System.out.println("音乐库更新服务启动成功！");
        } catch (Exception e) {
            System.err.println("音乐库更新服务启动失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("正在关闭音乐库更新服务...");
        
        if (musicLibraryUpdateService != null) {
            // 关闭音乐库更新服务
            musicLibraryUpdateService.shutdown();
            System.out.println("音乐库更新服务已关闭！");
        }
        
        // 关闭网易云音乐API服务
        stopNeteaseApiService();
    }
    
    private void startNeteaseApiService() {
        try {
            System.out.println("正在启动网易云音乐API服务...");
            
            // 使用ProcessBuilder启动网易云音乐API服务
            ProcessBuilder processBuilder = new ProcessBuilder();
            processBuilder.directory(new java.io.File("C:\\Users\\xys\\Desktop\\BASE\\C JAVA PYTHON\\JAVA\\音乐网站\\api-enhanced"));
            
            // 使用PowerShell启动API服务
            processBuilder.command("powershell.exe", "-Command", "$env:PORT=3000; node app.js");
            
            // 重定向错误流到输出流
            processBuilder.redirectErrorStream(true);
            
            // 启动进程
            neteaseApiProcess = processBuilder.start();
            
            // 等待API服务启动（增加到30秒）
            Thread.sleep(30000);
            
            // 验证API服务是否成功启动
            if (neteaseApiProcess != null && neteaseApiProcess.isAlive()) {
                System.out.println("网易云音乐API服务启动成功！");
            } else {
                System.err.println("警告：网易云音乐API服务启动失败！");
            }
            
        } catch (Exception e) {
            System.err.println("网易云音乐API服务启动失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private void stopNeteaseApiService() {
        if (neteaseApiProcess != null) {
            try {
                System.out.println("正在关闭网易云音乐API服务...");
                neteaseApiProcess.destroy();
                System.out.println("网易云音乐API服务已关闭！");
            } catch (Exception e) {
                System.err.println("关闭网易云音乐API服务失败：" + e.getMessage());
                e.printStackTrace();
            }
            neteaseApiProcess = null;
        }
    }
}