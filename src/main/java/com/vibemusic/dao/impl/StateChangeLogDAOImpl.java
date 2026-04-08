package com.vibemusic.dao.impl;

import com.vibemusic.dao.StateChangeLogDAO;
import com.vibemusic.model.StateChangeLog;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 状态变更日志DAO实现类（内存存储）
 */
public class StateChangeLogDAOImpl implements StateChangeLogDAO {
    // 内存存储
    private static final List<StateChangeLog> logList = new ArrayList<>();

    @Override
    public StateChangeLog findById(String id) {
        return logList.stream()
                .filter(log -> log.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    @Override
    public List<StateChangeLog> findAll(int limit, int offset) {
        return logList.stream()
                .sorted((l1, l2) -> Long.compare(l2.getOperationTime(), l1.getOperationTime())) // 按操作时间倒序
                .skip(offset)
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<StateChangeLog> findByChangeType(String changeType, int limit, int offset) {
        return logList.stream()
                .filter(log -> log.getChangeType().equals(changeType))
                .sorted((l1, l2) -> Long.compare(l2.getOperationTime(), l1.getOperationTime())) // 按操作时间倒序
                .skip(offset)
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public boolean save(StateChangeLog log) {
        logList.add(log);
        return true;
    }

    @Override
    public boolean saveBatch(List<StateChangeLog> logList) {
        this.logList.addAll(logList);
        return true;
    }

    @Override
    public boolean deleteById(String id) {
        return logList.removeIf(log -> log.getId().equals(id));
    }

    @Override
    public boolean clearAll() {
        logList.clear();
        return true;
    }

    @Override
    public List<StateChangeLog> findByTimeRange(long startTime, long endTime, int limit, int offset) {
        return logList.stream()
                .filter(log -> log.getOperationTime() >= startTime && log.getOperationTime() <= endTime)
                .sorted((l1, l2) -> Long.compare(l2.getOperationTime(), l1.getOperationTime())) // 按操作时间倒序
                .skip(offset)
                .limit(limit)
                .collect(Collectors.toList());
    }
}