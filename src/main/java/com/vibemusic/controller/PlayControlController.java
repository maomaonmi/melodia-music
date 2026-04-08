package com.vibemusic.controller;

import com.vibemusic.model.ApiResponse;
import com.vibemusic.model.PlayState;
import com.vibemusic.service.PlayControlService;
import com.vibemusic.service.impl.PlayControlServiceImpl;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

/**
 * 播放控制控制器
 */
@Controller
@RequestMapping("/api/play")
@ResponseBody
public class PlayControlController {
    // 依赖注入（简化实现，直接实例化）
    private PlayControlService playControlService = new PlayControlServiceImpl();

    /**
     * 获取当前播放状态
     * @return 播放状态
     */
    @GetMapping("/state")
    public ApiResponse<PlayState> getCurrentState() {
        try {
            PlayState state = playControlService.getCurrentState();
            return ApiResponse.success(state);
        } catch (Exception e) {
            return ApiResponse.fail("获取播放状态失败：" + e.getMessage());
        }
    }

    /**
     * 播放音乐
     * @param musicId 音乐ID
     * @return 播放结果
     */
    @PostMapping("/play")
    public ApiResponse<Boolean> play(@RequestParam String musicId) {
        try {
            boolean result = playControlService.play(musicId);
            if (result) {
                return ApiResponse.success(true);
            } else {
                return ApiResponse.fail("播放失败，音乐不存在或无效");
            }
        } catch (Exception e) {
            return ApiResponse.fail("播放失败：" + e.getMessage());
        }
    }

    /**
     * 播放指定索引的音乐
     * @param index 队列索引
     * @return 播放结果
     */
    @PostMapping("/play-by-index")
    public ApiResponse<Boolean> playByIndex(@RequestParam int index) {
        try {
            boolean result = playControlService.playByIndex(index);
            if (result) {
                return ApiResponse.success(true);
            } else {
                return ApiResponse.fail("播放失败，索引无效");
            }
        } catch (Exception e) {
            return ApiResponse.fail("播放失败：" + e.getMessage());
        }
    }

    /**
     * 暂停播放
     * @return 暂停结果
     */
    @PostMapping("/pause")
    public ApiResponse<Boolean> pause() {
        try {
            boolean result = playControlService.pause();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("暂停失败：" + e.getMessage());
        }
    }

    /**
     * 继续播放
     * @return 继续播放结果
     */
    @PostMapping("/resume")
    public ApiResponse<Boolean> resume() {
        try {
            boolean result = playControlService.resume();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("继续播放失败：" + e.getMessage());
        }
    }

    /**
     * 停止播放
     * @return 停止结果
     */
    @PostMapping("/stop")
    public ApiResponse<Boolean> stop() {
        try {
            boolean result = playControlService.stop();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("停止失败：" + e.getMessage());
        }
    }

    /**
     * 上一曲
     * @return 切换结果
     */
    @PostMapping("/previous")
    public ApiResponse<Boolean> previous() {
        try {
            boolean result = playControlService.previous();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("切换上一曲失败：" + e.getMessage());
        }
    }

    /**
     * 下一曲
     * @return 切换结果
     */
    @PostMapping("/next")
    public ApiResponse<Boolean> next() {
        try {
            boolean result = playControlService.next();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("切换下一曲失败：" + e.getMessage());
        }
    }

    /**
     * 调整音量
     * @param volume 音量（0-100）
     * @return 调整结果
     */
    @PostMapping("/volume")
    public ApiResponse<Boolean> setVolume(@RequestParam int volume) {
        try {
            if (volume < 0 || volume > 100) {
                return ApiResponse.fail("音量范围无效，应在0-100之间");
            }
            boolean result = playControlService.setVolume(volume);
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("调整音量失败：" + e.getMessage());
        }
    }

    /**
     * 设置播放进度
     * @param progress 播放进度（秒）
     * @return 设置结果
     */
    @PostMapping("/progress")
    public ApiResponse<Boolean> setProgress(@RequestParam int progress) {
        try {
            if (progress < 0) {
                return ApiResponse.fail("播放进度不能为负数");
            }
            boolean result = playControlService.setProgress(progress);
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("设置播放进度失败：" + e.getMessage());
        }
    }

    /**
     * 设置循环模式
     * @param loopMode 循环模式（1-列表循环，2-单曲循环，3-随机播放）
     * @return 设置结果
     */
    @PostMapping("/loop-mode")
    public ApiResponse<Boolean> setLoopMode(@RequestParam int loopMode) {
        try {
            if (loopMode < 1 || loopMode > 3) {
                return ApiResponse.fail("循环模式无效，应在1-3之间");
            }
            boolean result = playControlService.setLoopMode(loopMode);
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("设置循环模式失败：" + e.getMessage());
        }
    }

    /**
     * 添加音乐到播放队列
     * @param musicId 音乐ID
     * @return 添加结果
     */
    @PostMapping("/queue/add")
    public ApiResponse<Boolean> addToQueue(@RequestParam String musicId) {
        try {
            boolean result = playControlService.addToQueue(musicId);
            if (result) {
                return ApiResponse.success(true);
            } else {
                return ApiResponse.fail("添加到队列失败，音乐不存在或无效");
            }
        } catch (Exception e) {
            return ApiResponse.fail("添加到队列失败：" + e.getMessage());
        }
    }

    /**
     * 从播放队列移除音乐
     * @param musicId 音乐ID
     * @return 移除结果
     */
    @PostMapping("/queue/remove")
    public ApiResponse<Boolean> removeFromQueue(@RequestParam String musicId) {
        try {
            boolean result = playControlService.removeFromQueue(musicId);
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("从队列移除失败：" + e.getMessage());
        }
    }

    /**
     * 清空播放队列
     * @return 清空结果
     */
    @PostMapping("/queue/clear")
    public ApiResponse<Boolean> clearQueue() {
        try {
            boolean result = playControlService.clearQueue();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("清空队列失败：" + e.getMessage());
        }
    }

    /**
     * 重置播放状态
     * @return 重置结果
     */
    @PostMapping("/reset")
    public ApiResponse<Boolean> resetState() {
        try {
            boolean result = playControlService.resetState();
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.fail("重置播放状态失败：" + e.getMessage());
        }
    }
}