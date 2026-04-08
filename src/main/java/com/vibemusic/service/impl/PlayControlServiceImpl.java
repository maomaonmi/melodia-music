package com.vibemusic.service.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.concurrent.locks.ReentrantLock;

import com.vibemusic.dao.MusicDAO;
import com.vibemusic.dao.PlayStateDAO;
import com.vibemusic.dao.StateChangeLogDAO;
import com.vibemusic.dao.impl.MusicDAOImpl;
import com.vibemusic.dao.impl.PlayStateDAOImpl;
import com.vibemusic.dao.impl.StateChangeLogDAOImpl;
import com.vibemusic.model.PlayState;
import com.vibemusic.model.StateChangeLog;
import com.vibemusic.service.PlayControlService;

/**
 * 播放控制服务实现类
 */
public class PlayControlServiceImpl implements PlayControlService {
    // 依赖注入（简化实现，直接实例化）
    private PlayStateDAO playStateDAO = new PlayStateDAOImpl();
    private MusicDAO musicDAO = new MusicDAOImpl();
    private StateChangeLogDAO stateChangeLogDAO = new StateChangeLogDAOImpl();

    // 随机数生成器（用于随机播放）
    private Random random = new Random();
    
    // 可重入锁，用于确保状态更新的原子性和一致性
    private final ReentrantLock stateLock = new ReentrantLock();

    @Override
    public PlayState getCurrentState() {
        try {
            stateLock.lock();
            return playStateDAO.getCurrentState();
        } catch (Exception e) {
            System.err.println("获取播放状态失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return playStateDAO.getCurrentState();
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean play(String musicId) {
        if (musicId == null || musicId.isEmpty()) {
            return false;
        }

        try {
            stateLock.lock();
            // 检查音乐是否存在
            if (musicDAO.findById(musicId) == null) {
                return false;
            }

            // 获取当前状态
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            // 更新状态
            currentState.setCurrentMusicId(musicId);
            currentState.setState(PlayState.STATE_PLAYING);
            currentState.setProgress(0);
            currentState.setUpdateTime(System.currentTimeMillis());

            // 更新队列
            List<String> playQueue = currentState.getPlayQueue();
            if (playQueue == null) {
                playQueue = new ArrayList<>();
            }

            // 如果当前音乐不在队列中，添加到队列末尾
            if (!playQueue.contains(musicId)) {
                playQueue.add(musicId);
                currentState.setCurrentQueueIndex(playQueue.size() - 1);
            } else {
                // 否则更新当前队列索引
                currentState.setCurrentQueueIndex(playQueue.indexOf(musicId));
            }

            // 保存状态
            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("PLAY", beforeState, currentState.toString(), "播放音乐：" + musicId);
            }

            return result;
        } catch (Exception e) {
            System.err.println("播放音乐失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean playByIndex(int index) {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            List<String> playQueue = currentState.getPlayQueue();

            if (playQueue == null || index < 0 || index >= playQueue.size()) {
                return false;
            }

            String musicId = playQueue.get(index);
            return play(musicId);
        } catch (Exception e) {
            System.err.println("按索引播放失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean pause() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            // 只有在播放状态下才能暂停
            if (currentState.getState() != PlayState.STATE_PLAYING) {
                return false;
            }

            currentState.setState(PlayState.STATE_PAUSED);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("PAUSE", beforeState, currentState.toString(), "暂停播放");
            }

            return result;
        } catch (Exception e) {
            System.err.println("暂停播放失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean resume() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            // 只有在暂停状态下才能继续播放
            if (currentState.getState() != PlayState.STATE_PAUSED) {
                return false;
            }

            currentState.setState(PlayState.STATE_PLAYING);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("RESUME", beforeState, currentState.toString(), "继续播放");
            }

            return result;
        } catch (Exception e) {
            System.err.println("继续播放失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean stop() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            // 只有在播放或暂停状态下才能停止
            if (currentState.getState() != PlayState.STATE_PLAYING && currentState.getState() != PlayState.STATE_PAUSED) {
                return false;
            }

            currentState.setState(PlayState.STATE_STOPPED);
            currentState.setProgress(0);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("STOP", beforeState, currentState.toString(), "停止播放");
            }

            return result;
        } catch (Exception e) {
            System.err.println("停止播放失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean previous() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            List<String> playQueue = currentState.getPlayQueue();

            if (playQueue == null || playQueue.isEmpty()) {
                return false;
            }

            String beforeState = currentState.toString();
            int currentIndex = currentState.getCurrentQueueIndex();
            int newIndex = 0;

            // 根据循环模式确定下一曲索引
            switch (currentState.getLoopMode()) {
                case PlayState.LOOP_MODE_SINGLE:
                    // 单曲循环，保持当前索引
                    newIndex = currentIndex;
                    break;
                case PlayState.LOOP_MODE_RANDOM:
                    // 随机播放，生成随机索引
                    newIndex = random.nextInt(playQueue.size());
                    break;
                default: // LOOP_MODE_LIST
                    // 列表循环，上一曲
                    newIndex = (currentIndex - 1 + playQueue.size()) % playQueue.size();
                    break;
            }

            // 更新状态
            currentState.setCurrentQueueIndex(newIndex);
            currentState.setCurrentMusicId(playQueue.get(newIndex));
            currentState.setProgress(0);
            currentState.setState(PlayState.STATE_PLAYING);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("PREVIOUS", beforeState, currentState.toString(), "上一曲");
            }

            return result;
        } catch (Exception e) {
            System.err.println("切换上一曲失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean next() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            List<String> playQueue = currentState.getPlayQueue();

            if (playQueue == null || playQueue.isEmpty()) {
                return false;
            }

            String beforeState = currentState.toString();
            int currentIndex = currentState.getCurrentQueueIndex();
            int newIndex = 0;

            // 根据循环模式确定下一曲索引
            switch (currentState.getLoopMode()) {
                case PlayState.LOOP_MODE_SINGLE:
                    // 单曲循环，保持当前索引
                    newIndex = currentIndex;
                    break;
                case PlayState.LOOP_MODE_RANDOM:
                    // 随机播放，生成随机索引
                    newIndex = random.nextInt(playQueue.size());
                    break;
                default: // LOOP_MODE_LIST
                    // 列表循环，下一曲
                    newIndex = (currentIndex + 1) % playQueue.size();
                    break;
            }

            // 更新状态
            currentState.setCurrentQueueIndex(newIndex);
            currentState.setCurrentMusicId(playQueue.get(newIndex));
            currentState.setProgress(0);
            currentState.setState(PlayState.STATE_PLAYING);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("NEXT", beforeState, currentState.toString(), "下一曲");
            }

            return result;
        } catch (Exception e) {
            System.err.println("切换下一曲失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean setVolume(int volume) {
        if (volume < 0 || volume > 100) {
            return false;
        }

        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            currentState.setVolume(volume);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("SET_VOLUME", beforeState, currentState.toString(), "设置音量：" + volume);
            }

            return result;
        } catch (Exception e) {
            System.err.println("设置音量失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean setProgress(int progress) {
        if (progress < 0) {
            return false;
        }

        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            currentState.setProgress(progress);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("SET_PROGRESS", beforeState, currentState.toString(), "设置进度：" + progress);
            }

            return result;
        } catch (Exception e) {
            System.err.println("设置进度失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean setLoopMode(int loopMode) {
        if (loopMode != PlayState.LOOP_MODE_LIST &&
            loopMode != PlayState.LOOP_MODE_SINGLE &&
            loopMode != PlayState.LOOP_MODE_RANDOM) {
            return false;
        }

        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            currentState.setLoopMode(loopMode);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("SET_LOOP_MODE", beforeState, currentState.toString(), "设置循环模式：" + loopMode);
            }

            return result;
        } catch (Exception e) {
            System.err.println("设置循环模式失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean addToQueue(String musicId) {
        if (musicId == null || musicId.isEmpty()) {
            return false;
        }

        try {
            stateLock.lock();
            // 检查音乐是否存在
            if (musicDAO.findById(musicId) == null) {
                return false;
            }

            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            List<String> playQueue = currentState.getPlayQueue();
            if (playQueue == null) {
                playQueue = new ArrayList<>();
            }

            // 如果音乐已在队列中，不重复添加
            if (playQueue.contains(musicId)) {
                return true;
            }

            playQueue.add(musicId);
            currentState.setPlayQueue(playQueue);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("ADD_TO_QUEUE", beforeState, currentState.toString(), "添加到队列：" + musicId);
            }

            return result;
        } catch (Exception e) {
            System.err.println("添加到队列失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean removeFromQueue(String musicId) {
        if (musicId == null || musicId.isEmpty()) {
            return false;
        }

        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            List<String> playQueue = currentState.getPlayQueue();
            if (playQueue == null || playQueue.isEmpty()) {
                return false;
            }

            // 移除音乐
            boolean removed = playQueue.remove(musicId);
            if (!removed) {
                return false;
            }

            // 更新队列索引
            int currentIndex = currentState.getCurrentQueueIndex();
            if (currentIndex >= playQueue.size()) {
                currentState.setCurrentQueueIndex(Math.max(0, playQueue.size() - 1));
                // 如果队列不为空，更新当前播放音乐
                if (!playQueue.isEmpty()) {
                    currentState.setCurrentMusicId(playQueue.get(currentState.getCurrentQueueIndex()));
                } else {
                    // 队列为空，停止播放
                    currentState.setCurrentMusicId(null);
                    currentState.setState(PlayState.STATE_STOPPED);
                    currentState.setProgress(0);
                }
            } else if (currentIndex > 0 && playQueue.get(currentIndex).equals(musicId)) {
                // 如果移除的是当前播放的音乐，播放下一首
                currentState.setCurrentMusicId(playQueue.get(currentIndex));
            }

            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("REMOVE_FROM_QUEUE", beforeState, currentState.toString(), "从队列移除：" + musicId);
            }

            return result;
        } catch (Exception e) {
            System.err.println("从队列移除失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean clearQueue() {
        try {
            stateLock.lock();
            PlayState currentState = playStateDAO.getCurrentState();
            String beforeState = currentState.toString();

            // 清空队列
            currentState.setPlayQueue(new ArrayList<>());
            currentState.setCurrentQueueIndex(0);
            currentState.setCurrentMusicId(null);
            currentState.setState(PlayState.STATE_STOPPED);
            currentState.setProgress(0);
            currentState.setUpdateTime(System.currentTimeMillis());

            boolean result = playStateDAO.save(currentState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("CLEAR_QUEUE", beforeState, currentState.toString(), "清空队列");
            }

            return result;
        } catch (Exception e) {
            System.err.println("清空队列失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean resetState() {
        try {
            stateLock.lock();
            String beforeState = playStateDAO.getCurrentState().toString();
            boolean result = playStateDAO.reset();

            // 记录状态变更日志
            if (result) {
                String afterState = playStateDAO.getCurrentState().toString();
                recordStateChangeLog("RESET_STATE", beforeState, afterState, "重置播放状态");
            }

            return result;
        } catch (Exception e) {
            System.err.println("重置状态失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    @Override
    public boolean updateState(PlayState playState) {
        if (playState == null) {
            return false;
        }

        try {
            stateLock.lock();
            String beforeState = playStateDAO.getCurrentState().toString();
            boolean result = playStateDAO.save(playState);

            // 记录状态变更日志
            if (result) {
                recordStateChangeLog("UPDATE_STATE", beforeState, playState.toString(), "更新播放状态");
            }

            return result;
        } catch (Exception e) {
            System.err.println("更新状态失败: " + e.getMessage());
            // 尝试恢复状态
            recoverFromException();
            return false;
        } finally {
            stateLock.unlock();
        }
    }

    /**
     * 记录状态变更日志
     * @param changeType 变更类型
     * @param beforeState 变更前状态
     * @param afterState 变更后状态
     * @param remark 备注信息
     */
    private void recordStateChangeLog(String changeType, String beforeState, String afterState, String remark) {
        try {
            StateChangeLog log = new StateChangeLog();
            log.setId(UUID.randomUUID().toString());
            log.setChangeType(changeType);
            log.setBeforeState(beforeState);
            log.setAfterState(afterState);
            log.setOperationTime(System.currentTimeMillis());
            log.setOperationIp("127.0.0.1"); // 默认本地IP
            log.setOperationDevice("Server"); // 默认服务器设备
            log.setRemark(remark);

            stateChangeLogDAO.save(log);
        } catch (Exception e) {
            System.err.println("记录状态变更日志失败: " + e.getMessage());
            // 日志记录失败不影响主要业务逻辑
        }
    }
    
    /**
     * 异常恢复机制
     * 处理网络中断等异常情况，确保播放状态的一致性
     */
    private void recoverFromException() {
        try {
            // 1. 强制同步状态到文件，确保持久化
            PlayStateDAOImpl.forceSyncState();
            
            // 2. 检查当前播放状态是否有效
            PlayState currentState = playStateDAO.getCurrentState();
            if (currentState == null) {
                // 状态为空，重置为默认状态
                playStateDAO.reset();
                System.out.println("播放状态异常，已重置为默认状态");
                return;
            }
            
            // 3. 检查播放队列是否有效
            List<String> playQueue = currentState.getPlayQueue();
            if (playQueue == null) {
                playQueue = new ArrayList<>();
                playQueue.add("1");
                playQueue.add("2");
                playQueue.add("3");
                currentState.setPlayQueue(playQueue);
                currentState.setCurrentQueueIndex(0);
                currentState.setCurrentMusicId("1");
                System.out.println("播放队列异常，已重置为默认队列");
            }
            
            // 4. 检查当前音乐ID是否有效
            if (currentState.getCurrentMusicId() == null || currentState.getCurrentMusicId().isEmpty()) {
                if (!playQueue.isEmpty()) {
                    currentState.setCurrentMusicId(playQueue.get(0));
                    currentState.setCurrentQueueIndex(0);
                    System.out.println("当前音乐ID异常，已重置为队列首项");
                }
            } else {
                // 检查当前音乐是否存在于队列中
                if (!playQueue.contains(currentState.getCurrentMusicId())) {
                    if (!playQueue.isEmpty()) {
                        currentState.setCurrentMusicId(playQueue.get(0));
                        currentState.setCurrentQueueIndex(0);
                        System.out.println("当前音乐不在队列中，已重置为队列首项");
                    } else {
                        currentState.setCurrentMusicId(null);
                        currentState.setState(PlayState.STATE_STOPPED);
                        System.out.println("当前音乐不在队列中且队列为空，已停止播放");
                    }
                }
            }
            
            // 5. 检查当前队列索引是否有效
            if (currentState.getCurrentQueueIndex() < 0 || currentState.getCurrentQueueIndex() >= playQueue.size()) {
                currentState.setCurrentQueueIndex(Math.max(0, Math.min(currentState.getCurrentQueueIndex(), playQueue.size() - 1)));
                System.out.println("队列索引异常，已修复");
            }
            
            // 6. 检查播放状态值是否有效
            if (currentState.getState() != PlayState.STATE_PLAYING &&
                currentState.getState() != PlayState.STATE_PAUSED &&
                currentState.getState() != PlayState.STATE_STOPPED) {
                currentState.setState(PlayState.STATE_STOPPED);
                System.out.println("播放状态值异常，已重置为停止状态");
            }
            
            // 7. 检查循环模式值是否有效
            if (currentState.getLoopMode() != PlayState.LOOP_MODE_LIST &&
                currentState.getLoopMode() != PlayState.LOOP_MODE_SINGLE &&
                currentState.getLoopMode() != PlayState.LOOP_MODE_RANDOM) {
                currentState.setLoopMode(PlayState.LOOP_MODE_LIST);
                System.out.println("循环模式值异常，已重置为列表循环");
            }
            
            // 8. 检查音量值是否有效
            if (currentState.getVolume() < 0 || currentState.getVolume() > 100) {
                currentState.setVolume(50);
                System.out.println("音量值异常，已重置为50%");
            }
            
            // 9. 检查进度值是否有效
            if (currentState.getProgress() < 0) {
                currentState.setProgress(0);
                System.out.println("进度值异常，已重置为0");
            }
            
            // 10. 保存修复后的状态
            playStateDAO.save(currentState);
            System.out.println("播放状态已从异常中恢复");
            
        } catch (Exception e) {
            System.err.println("异常恢复失败: " + e.getMessage());
            // 恢复失败，最后手段：重置为默认状态
            try {
                playStateDAO.reset();
                System.out.println("异常恢复失败，已重置为默认状态");
            } catch (Exception resetEx) {
                System.err.println("重置默认状态失败: " + resetEx.getMessage());
            }
        }
    }
}