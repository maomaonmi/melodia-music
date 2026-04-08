package com.vibemusic.service;

import com.vibemusic.model.PlayState;

/**
 * 播放控制服务接口
 */
public interface PlayControlService {
    /**
     * 获取当前播放状态
     * @return 播放状态对象
     */
    PlayState getCurrentState();

    /**
     * 播放音乐
     * @param musicId 音乐ID
     * @return 播放结果
     */
    boolean play(String musicId);

    /**
     * 播放指定索引的音乐
     * @param index 队列索引
     * @return 播放结果
     */
    boolean playByIndex(int index);

    /**
     * 暂停播放
     * @return 暂停结果
     */
    boolean pause();

    /**
     * 继续播放
     * @return 继续播放结果
     */
    boolean resume();

    /**
     * 停止播放
     * @return 停止结果
     */
    boolean stop();

    /**
     * 上一曲
     * @return 切换结果
     */
    boolean previous();

    /**
     * 下一曲
     * @return 切换结果
     */
    boolean next();

    /**
     * 调整音量
     * @param volume 音量（0-100）
     * @return 调整结果
     */
    boolean setVolume(int volume);

    /**
     * 设置播放进度
     * @param progress 播放进度（秒）
     * @return 设置结果
     */
    boolean setProgress(int progress);

    /**
     * 设置循环模式
     * @param loopMode 循环模式（1-列表循环，2-单曲循环，3-随机播放）
     * @return 设置结果
     */
    boolean setLoopMode(int loopMode);

    /**
     * 添加音乐到播放队列
     * @param musicId 音乐ID
     * @return 添加结果
     */
    boolean addToQueue(String musicId);

    /**
     * 从播放队列移除音乐
     * @param musicId 音乐ID
     * @return 移除结果
     */
    boolean removeFromQueue(String musicId);

    /**
     * 清空播放队列
     * @return 清空结果
     */
    boolean clearQueue();

    /**
     * 重置播放状态
     * @return 重置结果
     */
    boolean resetState();

    /**
     * 更新播放状态
     * @param playState 播放状态对象
     * @return 更新结果
     */
    boolean updateState(PlayState playState);
}