package com.vibemusic.dao;

import com.vibemusic.model.PlayState;

/**
 * 播放状态数据访问接口
 */
public interface PlayStateDAO {
    /**
     * 获取当前播放状态
     * @return 播放状态对象
     */
    PlayState getCurrentState();

    /**
     * 保存播放状态
     * @param playState 播放状态对象
     * @return 保存结果
     */
    boolean save(PlayState playState);

    /**
     * 更新播放状态
     * @param playState 播放状态对象
     * @return 更新结果
     */
    boolean update(PlayState playState);

    /**
     * 更新播放进度
     * @param progress 播放进度（秒）
     * @return 更新结果
     */
    boolean updateProgress(int progress);

    /**
     * 更新播放状态
     * @param state 播放状态
     * @return 更新结果
     */
    boolean updateState(int state);

    /**
     * 更新音量
     * @param volume 音量（0-100）
     * @return 更新结果
     */
    boolean updateVolume(int volume);

    /**
     * 更新循环模式
     * @param loopMode 循环模式
     * @return 更新结果
     */
    boolean updateLoopMode(int loopMode);

    /**
     * 重置播放状态
     * @return 重置结果
     */
    boolean reset();
}