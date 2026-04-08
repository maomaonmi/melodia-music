package com.vibemusic.dao;

import com.vibemusic.model.StateChangeLog;

import java.util.List;

/**
 * 状态变更日志数据访问接口
 */
public interface StateChangeLogDAO {
    /**
     * 根据ID查询日志
     * @param id 日志ID
     * @return 日志对象
     */
    StateChangeLog findById(String id);

    /**
     * 查询所有日志
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 日志列表
     */
    List<StateChangeLog> findAll(int limit, int offset);

    /**
     * 根据变更类型查询日志
     * @param changeType 变更类型
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 日志列表
     */
    List<StateChangeLog> findByChangeType(String changeType, int limit, int offset);

    /**
     * 新增日志
     * @param log 日志对象
     * @return 新增结果
     */
    boolean save(StateChangeLog log);

    /**
     * 批量新增日志
     * @param logList 日志列表
     * @return 新增结果
     */
    boolean saveBatch(List<StateChangeLog> logList);

    /**
     * 根据ID删除日志
     * @param id 日志ID
     * @return 删除结果
     */
    boolean deleteById(String id);

    /**
     * 清空日志
     * @return 删除结果
     */
    boolean clearAll();

    /**
     * 查询指定时间段内的日志
     * @param startTime 开始时间
     * @param endTime 结束时间
     * @param limit 数量限制
     * @param offset 偏移量
     * @return 日志列表
     */
    List<StateChangeLog> findByTimeRange(long startTime, long endTime, int limit, int offset);
}