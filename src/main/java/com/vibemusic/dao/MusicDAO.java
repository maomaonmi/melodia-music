package com.vibemusic.dao;

import java.util.List;

import com.vibemusic.model.Music;

/**
 * 音乐元数据数据访问接口
 */
public interface MusicDAO {
    /**
     * 根据ID查询音乐
     * @param id 音乐ID
     * @return 音乐对象
     */
    Music findById(String id);

    /**
     * 查询所有音乐
     * @return 音乐列表
     */
    List<Music> findAll();

    /**
     * 根据条件查询音乐
     * @param title 标题（模糊匹配）
     * @param artist 艺术家（模糊匹配）
     * @param album 专辑（模糊匹配）
     * @param genre 音乐类型
     * @return 音乐列表
     */
    List<Music> findByCondition(String title, String artist, String album, String genre);

    /**
     * 新增音乐
     * @param music 音乐对象
     * @return 新增结果
     */
    boolean save(Music music);

    /**
     * 更新音乐
     * @param music 音乐对象
     * @return 更新结果
     */
    boolean update(Music music);

    /**
     * 根据ID删除音乐
     * @param id 音乐ID
     * @return 删除结果
     */
    boolean deleteById(String id);

    /**
     * 更新播放次数
     * @param id 音乐ID
     * @param increment 增量
     * @return 更新结果
     */
    boolean updatePlayCount(String id, int increment);

    /**
     * 查询热门音乐
     * @param limit 数量限制
     * @return 热门音乐列表
     */
    List<Music> findHotMusic(int limit);
    
    /**
     * 移除重复的歌曲条目
     * @return 移除的重复条目数量
     */
    int removeDuplicateMusic();
    
    /**
     * 删除所有测试歌曲
     * @return 删除的测试歌曲数量
     */
    int deleteTestMusic();
    
    /**
     * 根据来源删除歌曲
     * @param source 歌曲来源
     * @return 删除的歌曲数量
     */
    int deleteMusicBySource(String source);
    
    /**
     * 根据条件删除歌曲
     * @param title 标题
     * @param artist 艺术家
     * @param album 专辑
     * @return 删除的歌曲数量
     */
    int deleteByCondition(String title, String artist, String album);
    
    /**
     * 备份音乐数据
     * @return 备份是否成功
     */
    boolean backupMusicData();


}