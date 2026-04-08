package com.vibemusic.service;

import com.vibemusic.model.PlayHistory;

import java.util.List;

/**
 * 播放历史服务接口
 */
public interface PlayHistoryService {
    /**
     * 根据ID查询播放历史
     * @param id 历史记录ID
     * @return 播放历史对象
     */
    PlayHistory getPlayHistoryById(String id);

    /**
     * 根据用户ID查询播放历史
     * @param userId 用户ID
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 播放历史列表
     */
    List<PlayHistory> getPlayHistoryByUserId(String userId, int limit, int offset);

    /**
     * 查询用户最近播放的音乐
     * @param userId 用户ID
     * @param limit 数量限制
     * @return 最近播放的音乐列表
     */
    List<PlayHistory> getRecentPlaysByUserId(String userId, int limit);

    /**
     * 保存播放历史
     * @param playHistory 播放历史对象
     * @return 保存结果
     */
    boolean savePlayHistory(PlayHistory playHistory);

    /**
     * 批量保存播放历史
     * @param playHistoryList 播放历史列表
     * @return 保存结果
     */
    boolean savePlayHistoryBatch(List<PlayHistory> playHistoryList);

    /**
     * 根据ID删除播放历史
     * @param id 历史记录ID
     * @return 删除结果
     */
    boolean deletePlayHistoryById(String id);

    /**
     * 根据用户ID删除播放历史
     * @param userId 用户ID
     * @return 删除结果
     */
    boolean deletePlayHistoryByUserId(String userId);

    /**
     * 清空播放历史
     * @return 删除结果
     */
    boolean clearAllPlayHistory();
}