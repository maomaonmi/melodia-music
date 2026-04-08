package com.vibemusic.service.impl;

import com.vibemusic.dao.PlayHistoryDAO;
import com.vibemusic.dao.impl.PlayHistoryDAOImpl;
import com.vibemusic.model.PlayHistory;
import com.vibemusic.service.PlayHistoryService;

import java.util.List;

/**
 * 播放历史服务实现类
 */
public class PlayHistoryServiceImpl implements PlayHistoryService {
    // 依赖注入（简化实现，直接实例化）
    private PlayHistoryDAO playHistoryDAO = new PlayHistoryDAOImpl();

    @Override
    public PlayHistory getPlayHistoryById(String id) {
        if (id == null || id.isEmpty()) {
            return null;
        }
        return playHistoryDAO.findById(id);
    }

    @Override
    public List<PlayHistory> getPlayHistoryByUserId(String userId, int limit, int offset) {
        if (userId == null || userId.isEmpty()) {
            return null;
        }
        if (limit <= 0) {
            limit = 10; // 默认返回10条
        }
        if (offset < 0) {
            offset = 0;
        }
        return playHistoryDAO.findByUserId(userId, limit, offset);
    }

    @Override
    public List<PlayHistory> getRecentPlaysByUserId(String userId, int limit) {
        if (userId == null || userId.isEmpty()) {
            return null;
        }
        if (limit <= 0) {
            limit = 10; // 默认返回10条
        }
        return playHistoryDAO.findRecentByUserId(userId, limit);
    }

    @Override
    public boolean savePlayHistory(PlayHistory playHistory) {
        if (playHistory == null) {
            return false;
        }
        // 验证播放历史信息
        if (playHistory.getId() == null || playHistory.getId().isEmpty() ||
            playHistory.getMusicId() == null || playHistory.getMusicId().isEmpty() ||
            playHistory.getUserId() == null || playHistory.getUserId().isEmpty()) {
            return false;
        }
        // 设置默认值
        if (playHistory.getPlayTime() <= 0) {
            playHistory.setPlayTime(System.currentTimeMillis());
        }
        return playHistoryDAO.save(playHistory);
    }

    @Override
    public boolean savePlayHistoryBatch(List<PlayHistory> playHistoryList) {
        if (playHistoryList == null || playHistoryList.isEmpty()) {
            return false;
        }
        // 验证列表中的每个元素
        for (PlayHistory playHistory : playHistoryList) {
            if (playHistory == null ||
                playHistory.getId() == null || playHistory.getId().isEmpty() ||
                playHistory.getMusicId() == null || playHistory.getMusicId().isEmpty() ||
                playHistory.getUserId() == null || playHistory.getUserId().isEmpty()) {
                return false;
            }
            // 设置默认值
            if (playHistory.getPlayTime() <= 0) {
                playHistory.setPlayTime(System.currentTimeMillis());
            }
        }
        return playHistoryDAO.saveBatch(playHistoryList);
    }

    @Override
    public boolean deletePlayHistoryById(String id) {
        if (id == null || id.isEmpty()) {
            return false;
        }
        return playHistoryDAO.deleteById(id);
    }

    @Override
    public boolean deletePlayHistoryByUserId(String userId) {
        if (userId == null || userId.isEmpty()) {
            return false;
        }
        return playHistoryDAO.deleteByUserId(userId);
    }

    @Override
    public boolean clearAllPlayHistory() {
        return playHistoryDAO.clearAll();
    }
}