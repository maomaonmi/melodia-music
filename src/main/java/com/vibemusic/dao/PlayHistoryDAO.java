package com.vibemusic.dao;

import com.vibemusic.model.PlayHistory;

import java.util.List;

/**
 * 播放历史记录数据访问接口
 */
public interface PlayHistoryDAO {
    /**
     * 根据ID查询播放历史
     * @param id 历史记录ID
     * @return 播放历史对象
     */
    PlayHistory findById(String id);

    /**
     * 根据用户ID查询播放历史
     * @param userId 用户ID
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 播放历史列表
     */
    List<PlayHistory> findByUserId(String userId, int limit, int offset);

    /**
     * 查询所有播放历史
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 播放历史列表
     */
    List<PlayHistory> findAll(int limit, int offset);

    /**
     * 新增播放历史
     * @param playHistory 播放历史对象
     * @return 新增结果
     */
    boolean save(PlayHistory playHistory);

    /**
     * 批量新增播放历史
     * @param playHistoryList 播放历史列表
     * @return 新增结果
     */
    boolean saveBatch(List<PlayHistory> playHistoryList);

    /**
     * 根据ID删除播放历史
     * @param id 历史记录ID
     * @return 删除结果
     */
    boolean deleteById(String id);

    /**
     * 根据用户ID删除播放历史
     * @param userId 用户ID
     * @return 删除结果
     */
    boolean deleteByUserId(String userId);

    /**
     * 清空播放历史
     * @return 删除结果
     */
    boolean clearAll();

    /**
     * 查询用户最近播放的音乐
     * @param userId 用户ID
     * @param limit 数量限制
     * @return 最近播放的音乐列表
     */
    List<PlayHistory> findRecentByUserId(String userId, int limit);
}