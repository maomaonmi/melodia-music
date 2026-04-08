package com.vibemusic.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

/**
 * 音乐网站首页控制器
 */
@Controller
public class IndexController {
    
    /**
     * 首页跳转
     * @return 首页视图
     */
    @RequestMapping(value = {"/", "/index"})
    public String index() {
        return "index";
    }
    
    /**
     * 推荐页面
     * @return 推荐页面视图
     */
    @RequestMapping("/recommend")
    public String recommend() {
        return "index";
    }
    
    /**
     * 发现页面
     * @return 发现页面视图
     */
    @RequestMapping("/discover")
    public String discover() {
        return "index";
    }
    
    /**
     * 曲库页面
     * @return 曲库页面视图
     */
    @RequestMapping("/library")
    public String library() {
        return "index";
    }
    
    /**
     * 歌手页面
     * @return 歌手页面视图
     */
    @RequestMapping("/artist")
    public String artist() {
        return "index";
    }
    
    /**
     * 歌单页面
     * @return 歌单页面视图
     */
    @RequestMapping("/playlist")
    public String playlist() {
        return "index";
    }
    
    /**
     * 喜欢页面
     * @return 喜欢页面视图
     */
    @RequestMapping("/favorite")
    public String favorite() {
        return "index";
    }
    
    /**
     * 个人中心页面
     * @return 个人中心页面视图
     */
    @RequestMapping("/profile")
    public String profile() {
        return "index";
    }
    
    /**
     * 歌曲详情页面
     * @return 歌曲详情页面视图
     */
    @RequestMapping("/song-detail")
    public String songDetail() {
        return "song-detail";
    }
    
    /**
     * 歌手详情页面
     * @return 歌手详情页面视图
     */
    @RequestMapping("/artist-detail")
    public String artistDetail() {
        return "song-detail";
    }
    
    /**
     * 专辑详情页面
     * @return 专辑详情页面视图
     */
    @RequestMapping("/album-detail")
    public String albumDetail() {
        return "song-detail";
    }
}