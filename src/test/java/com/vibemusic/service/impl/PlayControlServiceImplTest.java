package com.vibemusic.service.impl;

import com.vibemusic.model.PlayState;
import com.vibemusic.service.PlayControlService;
import org.junit.Before;
import org.junit.Test;

import static org.junit.Assert.*;

/**
 * PlayControlServiceImpl 单元测试
 */
public class PlayControlServiceImplTest {
    private PlayControlService playControlService;

    @Before
    public void setUp() {
        playControlService = new PlayControlServiceImpl();
        // 重置状态，确保测试之间相互隔离
        playControlService.resetState();
    }

    @Test
    public void testGetCurrentState() {
        PlayState currentState = playControlService.getCurrentState();
        assertNotNull("当前播放状态不应该为null", currentState);
        assertNotNull("播放队列不应该为null", currentState.getPlayQueue());
        assertTrue("播放队列应该包含至少一条记录", currentState.getPlayQueue().size() > 0);
    }

    @Test
    public void testPlay() {
        // 测试播放存在的音乐
        boolean playResult = playControlService.play("1");
        assertTrue("播放存在的音乐应该成功", playResult);

        // 验证播放状态
        PlayState currentState = playControlService.getCurrentState();
        assertEquals("播放状态应该为PLAYING", PlayState.STATE_PLAYING, currentState.getState());
        assertEquals("当前播放的音乐ID应该匹配", "1", currentState.getCurrentMusicId());
        assertEquals("播放进度应该为0", 0, currentState.getProgress());

        // 测试播放不存在的音乐
        boolean playNonExistentResult = playControlService.play("999");
        assertFalse("播放不存在的音乐应该失败", playNonExistentResult);
    }

    @Test
    public void testPauseAndResume() {
        // 首先播放音乐
        boolean playResult = playControlService.play("1");
        assertTrue("播放音乐应该成功", playResult);

        // 测试暂停播放
        boolean pauseResult = playControlService.pause();
        assertTrue("暂停播放应该成功", pauseResult);

        // 验证暂停状态
        PlayState pausedState = playControlService.getCurrentState();
        assertEquals("播放状态应该为PAUSED", PlayState.STATE_PAUSED, pausedState.getState());

        // 测试继续播放
        boolean resumeResult = playControlService.resume();
        assertTrue("继续播放应该成功", resumeResult);

        // 验证继续播放状态
        PlayState resumedState = playControlService.getCurrentState();
        assertEquals("播放状态应该为PLAYING", PlayState.STATE_PLAYING, resumedState.getState());
    }

    @Test
    public void testStop() {
        // 首先播放音乐
        boolean playResult = playControlService.play("1");
        assertTrue("播放音乐应该成功", playResult);

        // 测试停止播放
        boolean stopResult = playControlService.stop();
        assertTrue("停止播放应该成功", stopResult);

        // 验证停止状态
        PlayState stoppedState = playControlService.getCurrentState();
        assertEquals("播放状态应该为STOPPED", PlayState.STATE_STOPPED, stoppedState.getState());
        assertEquals("播放进度应该为0", 0, stoppedState.getProgress());
    }

    @Test
    public void testPreviousAndNext() {
        // 首先播放音乐
        boolean playResult = playControlService.play("1");
        assertTrue("播放音乐应该成功", playResult);

        // 测试下一曲
        boolean nextResult = playControlService.next();
        assertTrue("下一曲应该成功", nextResult);

        // 验证下一曲状态
        PlayState nextState = playControlService.getCurrentState();
        assertEquals("播放状态应该为PLAYING", PlayState.STATE_PLAYING, nextState.getState());
        assertEquals("当前播放的音乐ID应该为2", "2", nextState.getCurrentMusicId());

        // 测试上一曲
        boolean previousResult = playControlService.previous();
        assertTrue("上一曲应该成功", previousResult);

        // 验证上一曲状态
        PlayState previousState = playControlService.getCurrentState();
        assertEquals("播放状态应该为PLAYING", PlayState.STATE_PLAYING, previousState.getState());
        assertEquals("当前播放的音乐ID应该为1", "1", previousState.getCurrentMusicId());
    }

    @Test
    public void testSetVolume() {
        // 测试设置音量
        boolean volumeResult = playControlService.setVolume(75);
        assertTrue("设置音量应该成功", volumeResult);

        // 验证音量设置
        PlayState currentState = playControlService.getCurrentState();
        assertEquals("音量应该设置为75", 75, currentState.getVolume());

        // 测试设置无效音量（超出范围）
        boolean invalidVolumeResult = playControlService.setVolume(150);
        assertFalse("设置无效音量应该失败", invalidVolumeResult);
    }

    @Test
    public void testSetProgress() {
        // 首先播放音乐
        boolean playResult = playControlService.play("1");
        assertTrue("播放音乐应该成功", playResult);

        // 测试设置播放进度
        boolean progressResult = playControlService.setProgress(30);
        assertTrue("设置播放进度应该成功", progressResult);

        // 验证播放进度设置
        PlayState currentState = playControlService.getCurrentState();
        assertEquals("播放进度应该设置为30", 30, currentState.getProgress());

        // 测试设置无效进度（负数）
        boolean invalidProgressResult = playControlService.setProgress(-10);
        assertFalse("设置无效进度应该失败", invalidProgressResult);
    }

    @Test
    public void testSetLoopMode() {
        // 测试设置列表循环模式
        boolean listLoopResult = playControlService.setLoopMode(PlayState.LOOP_MODE_LIST);
        assertTrue("设置列表循环模式应该成功", listLoopResult);

        // 验证列表循环模式
        PlayState listLoopState = playControlService.getCurrentState();
        assertEquals("循环模式应该为LOOP_MODE_LIST", PlayState.LOOP_MODE_LIST, listLoopState.getLoopMode());

        // 测试设置单曲循环模式
        boolean singleLoopResult = playControlService.setLoopMode(PlayState.LOOP_MODE_SINGLE);
        assertTrue("设置单曲循环模式应该成功", singleLoopResult);

        // 验证单曲循环模式
        PlayState singleLoopState = playControlService.getCurrentState();
        assertEquals("循环模式应该为LOOP_MODE_SINGLE", PlayState.LOOP_MODE_SINGLE, singleLoopState.getLoopMode());

        // 测试设置随机播放模式
        boolean randomLoopResult = playControlService.setLoopMode(PlayState.LOOP_MODE_RANDOM);
        assertTrue("设置随机播放模式应该成功", randomLoopResult);

        // 验证随机播放模式
        PlayState randomLoopState = playControlService.getCurrentState();
        assertEquals("循环模式应该为LOOP_MODE_RANDOM", PlayState.LOOP_MODE_RANDOM, randomLoopState.getLoopMode());

        // 测试设置无效循环模式
        boolean invalidLoopResult = playControlService.setLoopMode(4);
        assertFalse("设置无效循环模式应该失败", invalidLoopResult);
    }

    @Test
    public void testAddToQueueAndRemoveFromQueue() {
        // 测试添加音乐到队列
        boolean addToQueueResult = playControlService.addToQueue("1");
        assertTrue("添加音乐到队列应该成功", addToQueueResult);

        // 验证队列中是否包含添加的音乐
        PlayState currentState = playControlService.getCurrentState();
        assertTrue("队列中应该包含添加的音乐", currentState.getPlayQueue().contains("1"));

        // 测试从队列中移除音乐
        boolean removeFromQueueResult = playControlService.removeFromQueue("1");
        assertTrue("从队列中移除音乐应该成功", removeFromQueueResult);

        // 验证队列中是否已移除音乐
        PlayState updatedState = playControlService.getCurrentState();
        assertFalse("队列中应该不包含已移除的音乐", updatedState.getPlayQueue().contains("1"));
    }

    @Test
    public void testClearQueue() {
        // 测试清空队列
        boolean clearQueueResult = playControlService.clearQueue();
        assertTrue("清空队列应该成功", clearQueueResult);

        // 验证队列已清空
        PlayState currentState = playControlService.getCurrentState();
        assertTrue("队列应该为空", currentState.getPlayQueue().isEmpty());
        assertEquals("当前播放的音乐ID应该为null", null, currentState.getCurrentMusicId());
        assertEquals("播放状态应该为STOPPED", PlayState.STATE_STOPPED, currentState.getState());
        
        // 重置状态，避免影响其他测试
        playControlService.resetState();
    }

    @Test
    public void testResetState() {
        // 首先修改播放状态
        boolean playResult = playControlService.play("2");
        assertTrue("播放音乐应该成功", playResult);

        boolean volumeResult = playControlService.setVolume(80);
        assertTrue("设置音量应该成功", volumeResult);

        // 测试重置状态
        boolean resetResult = playControlService.resetState();
        assertTrue("重置状态应该成功", resetResult);

        // 验证重置后的状态
        PlayState resetState = playControlService.getCurrentState();
        assertEquals("重置后的音乐ID应该为1", "1", resetState.getCurrentMusicId());
        assertEquals("重置后的状态应该为STOPPED", PlayState.STATE_STOPPED, resetState.getState());
        assertEquals("重置后的进度应该为0", 0, resetState.getProgress());
        assertEquals("重置后的音量应该为50", 50, resetState.getVolume());
        assertEquals("重置后的循环模式应该为列表循环", PlayState.LOOP_MODE_LIST, resetState.getLoopMode());
    }
}