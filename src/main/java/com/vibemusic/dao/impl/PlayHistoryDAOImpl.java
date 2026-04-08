package com.vibemusic.dao.impl;

import com.vibemusic.dao.PlayHistoryDAO;
import com.vibemusic.model.PlayHistory;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 播放历史记录DAO实现类（内存存储）
 */
public class PlayHistoryDAOImpl implements PlayHistoryDAO {
    // 内存存储
    private static final List<PlayHistory> playHistoryList = new ArrayList<>();

    @Override
    public PlayHistory findById(String id) {
        return playHistoryList.stream()
                .filter(history -> history.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    @Override
    public List<PlayHistory> findByUserId(String userId, int limit, int offset) {
        return playHistoryList.stream()
                .filter(history -> history.getUserId().equals(userId))
                .sorted((h1, h2) -> Long.compare(h2.getPlayTime(), h1.getPlayTime())) // 按播放时间倒序
                .skip(offset)
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<PlayHistory> findAll(int limit, int offset) {
        return playHistoryList.stream()
                .sorted((h1, h2) -> Long.compare(h2.getPlayTime(), h1.getPlayTime())) // 按播放时间倒序
                .skip(offset)
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public boolean save(PlayHistory playHistory) {
        playHistoryList.add(playHistory);
        return true;
    }

    @Override
    public boolean saveBatch(List<PlayHistory> playHistoryList) {
        this.playHistoryList.addAll(playHistoryList);
        return true;
    }

    @Override
    public boolean deleteById(String id) {
        return playHistoryList.removeIf(history -> history.getId().equals(id));
    }

    @Override
    public boolean deleteByUserId(String userId) {
        return playHistoryList.removeIf(history -> history.getUserId().equals(userId));
    }

    @Override
    public boolean clearAll() {
        playHistoryList.clear();
        return true;
    }

    @Override
    public List<PlayHistory> findRecentByUserId(String userId, int limit) {
        return playHistoryList.stream()
                .filter(history -> history.getUserId().equals(userId))
                .sorted((h1, h2) -> Long.compare(h2.getPlayTime(), h1.getPlayTime())) // 按播放时间倒序
                .limit(limit)
                .collect(Collectors.toList());
    }
}