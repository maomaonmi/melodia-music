package com.vibemusic.dao.impl;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.dao.PlayStateDAO;
import com.vibemusic.model.PlayState;

import java.io.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 播放状态DAO实现类（内存存储 + 文件持久化）
 */
public class PlayStateDAOImpl implements PlayStateDAO {
    // 内存存储，只保存一个当前播放状态
    private static PlayState currentState;
    // 持久化文件路径
    private static final String STATE_FILE_PATH = "play_state.json";
    // Jackson ObjectMapper用于JSON序列化和反序列化
    private static final ObjectMapper objectMapper = new ObjectMapper();

    static {
        // 尝试从文件恢复状态，如果文件不存在则初始化默认状态
        recoverState();
    }

    /**
     * 从文件恢复播放状态
     */
    private static void recoverState() {
        File stateFile = new File(STATE_FILE_PATH);
        if (stateFile.exists()) {
            try (FileInputStream fis = new FileInputStream(stateFile);
                 InputStreamReader isr = new InputStreamReader(fis, "UTF-8");
                 BufferedReader br = new BufferedReader(isr)) {
                // 从文件读取并反序列化状态
                currentState = objectMapper.readValue(br, PlayState.class);
                System.out.println("播放状态已从文件恢复");
            } catch (Exception e) {
                System.err.println("从文件恢复播放状态失败，将使用默认状态: " + e.getMessage());
                initializeDefaultState();
            }
        } else {
            // 文件不存在，初始化默认状态
            initializeDefaultState();
        }
    }

    /**
     * 初始化默认播放状态
     */
    private static void initializeDefaultState() {
        currentState = new PlayState();
        currentState.setCurrentMusicId("1"); // 默认播放第一首歌
        currentState.setState(PlayState.STATE_STOPPED);
        currentState.setProgress(0);
        currentState.setVolume(50); // 默认音量50%
        currentState.setLoopMode(PlayState.LOOP_MODE_LIST); // 默认列表循环
        
        // 初始化播放队列
        List<String> playQueue = new ArrayList<>();
        playQueue.add("1");
        playQueue.add("2");
        playQueue.add("3");
        currentState.setPlayQueue(playQueue);
        currentState.setCurrentQueueIndex(0);
        currentState.setUpdateTime(System.currentTimeMillis());
        
        // 保存初始状态到文件
        saveStateToFile();
    }

    /**
     * 将当前状态保存到文件
     */
    private static void saveStateToFile() {
        try (FileOutputStream fos = new FileOutputStream(STATE_FILE_PATH);
             OutputStreamWriter osw = new OutputStreamWriter(fos, "UTF-8");
             BufferedWriter bw = new BufferedWriter(osw)) {
            // 将状态序列化为JSON并写入文件
            objectMapper.writeValue(bw, currentState);
        } catch (Exception e) {
            System.err.println("保存播放状态到文件失败: " + e.getMessage());
        }
    }

    @Override
    public PlayState getCurrentState() {
        return currentState;
    }

    @Override
    public boolean save(PlayState playState) {
        currentState = playState;
        currentState.setUpdateTime(System.currentTimeMillis());
        // 保存到文件，实现状态持久化
        saveStateToFile();
        return true;
    }

    @Override
    public boolean update(PlayState playState) {
        if (currentState != null) {
            currentState.setCurrentMusicId(playState.getCurrentMusicId());
            currentState.setState(playState.getState());
            currentState.setProgress(playState.getProgress());
            currentState.setVolume(playState.getVolume());
            currentState.setLoopMode(playState.getLoopMode());
            currentState.setPlayQueue(playState.getPlayQueue());
            currentState.setCurrentQueueIndex(playState.getCurrentQueueIndex());
            currentState.setUpdateTime(System.currentTimeMillis());
            
            // 保存到文件，实现状态持久化
            saveStateToFile();
            return true;
        }
        return false;
    }

    @Override
    public boolean updateProgress(int progress) {
        if (currentState != null) {
            currentState.setProgress(progress);
            currentState.setUpdateTime(System.currentTimeMillis());
            
            // 保存到文件，实现状态持久化
            saveStateToFile();
            return true;
        }
        return false;
    }

    @Override
    public boolean updateState(int state) {
        if (currentState != null) {
            currentState.setState(state);
            currentState.setUpdateTime(System.currentTimeMillis());
            
            // 保存到文件，实现状态持久化
            saveStateToFile();
            return true;
        }
        return false;
    }

    @Override
    public boolean updateVolume(int volume) {
        if (currentState != null) {
            currentState.setVolume(volume);
            currentState.setUpdateTime(System.currentTimeMillis());
            
            // 保存到文件，实现状态持久化
            saveStateToFile();
            return true;
        }
        return false;
    }

    @Override
    public boolean updateLoopMode(int loopMode) {
        if (currentState != null) {
            currentState.setLoopMode(loopMode);
            currentState.setUpdateTime(System.currentTimeMillis());
            
            // 保存到文件，实现状态持久化
            saveStateToFile();
            return true;
        }
        return false;
    }

    @Override
    public boolean reset() {
        // 重置为默认状态
        currentState = new PlayState();
        currentState.setCurrentMusicId("1");
        currentState.setState(PlayState.STATE_STOPPED);
        currentState.setProgress(0);
        currentState.setVolume(50);
        currentState.setLoopMode(PlayState.LOOP_MODE_LIST);
        
        List<String> playQueue = new ArrayList<>();
        playQueue.add("1");
        playQueue.add("2");
        playQueue.add("3");
        currentState.setPlayQueue(playQueue);
        currentState.setCurrentQueueIndex(0);
        currentState.setUpdateTime(System.currentTimeMillis());
        
        // 保存到文件
        saveStateToFile();
        return true;
    }

    /**
     * 强制同步状态到文件（用于异常恢复）
     */
    public static void forceSyncState() {
        saveStateToFile();
    }
}