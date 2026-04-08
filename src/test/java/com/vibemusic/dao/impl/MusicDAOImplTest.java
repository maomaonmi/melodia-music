package com.vibemusic.dao.impl;

import com.vibemusic.model.Music;
import com.vibemusic.dao.MusicDAO;
import org.junit.Before;
import org.junit.Test;

import java.util.List;

import static org.junit.Assert.*;

/**
 * MusicDAOImpl 单元测试
 */
public class MusicDAOImplTest {
    private MusicDAO musicDAO;

    @Before
    public void setUp() {
        musicDAO = new MusicDAOImpl();
    }

    @Test
    public void testFindById() {
        // 测试查找存在的音乐
        Music music = musicDAO.findById("1");
        assertNotNull("音乐应该存在", music);
        assertEquals("音乐ID应该匹配", "1", music.getId());
        assertEquals("音乐标题应该匹配", "Night Drive", music.getTitle());
        assertEquals("音乐艺术家应该匹配", "The Koxx", music.getArtist());

        // 测试查找不存在的音乐
        Music notFoundMusic = musicDAO.findById("999");
        assertNull("不存在的音乐应该返回null", notFoundMusic);
    }

    @Test
    public void testFindAll() {
        List<Music> musicList = musicDAO.findAll();
        assertNotNull("音乐列表不应该为null", musicList);
        assertTrue("音乐列表应该包含至少一条记录", musicList.size() > 0);
    }

    @Test
    public void testFindByCondition() {
        // 测试按标题搜索
        List<Music> musicListByTitle = musicDAO.findByCondition("Night Drive", null, null, null);
        assertNotNull("按标题搜索结果不应该为null", musicListByTitle);
        assertTrue("按标题搜索应该返回至少一条记录", musicListByTitle.size() > 0);

        // 测试按艺术家搜索
        List<Music> musicListByArtist = musicDAO.findByCondition(null, "The Koxx", null, null);
        assertNotNull("按艺术家搜索结果不应该为null", musicListByArtist);
        assertTrue("按艺术家搜索应该返回至少一条记录", musicListByArtist.size() > 0);

        // 测试按专辑搜索
        List<Music> musicListByAlbum = musicDAO.findByCondition(null, null, "Access OK", null);
        assertNotNull("按专辑搜索结果不应该为null", musicListByAlbum);
        assertTrue("按专辑搜索应该返回至少一条记录", musicListByAlbum.size() > 0);

        // 测试按音乐类型搜索
        List<Music> musicListByGenre = musicDAO.findByCondition(null, null, null, "Rock");
        assertNotNull("按音乐类型搜索结果不应该为null", musicListByGenre);
        assertTrue("按音乐类型搜索应该返回至少一条记录", musicListByGenre.size() > 0);

        // 测试复合条件搜索
        List<Music> musicListByMultiple = musicDAO.findByCondition("Night Drive", "The Koxx", "Access OK", "Rock");
        assertNotNull("复合条件搜索结果不应该为null", musicListByMultiple);
        assertTrue("复合条件搜索应该返回至少一条记录", musicListByMultiple.size() > 0);

        // 测试无结果搜索
        List<Music> noResultList = musicDAO.findByCondition("NonExistentTitle", null, null, null);
        assertNotNull("无结果搜索应该返回空列表", noResultList);
        assertEquals("无结果搜索应该返回空列表", 0, noResultList.size());
    }

    @Test
    public void testSave() {
        // 生成一个唯一的ID，避免重复
        String uniqueId = "test_" + System.currentTimeMillis();
        
        // 创建新音乐对象
        Music newMusic = new Music();
        newMusic.setId(uniqueId);
        newMusic.setTitle("Test Song");
        newMusic.setArtist("Test Artist");
        newMusic.setAlbum("Test Album");
        newMusic.setDuration(180);
        newMusic.setAudioUrl("https://example.com/test.mp3");
        newMusic.setCoverUrl("https://example.com/test.jpg");
        newMusic.setGenre("Test");
        newMusic.setPlayCount(0);
        newMusic.setCreateTime(System.currentTimeMillis());
        newMusic.setUpdateTime(System.currentTimeMillis());

        // 测试保存新音乐
        boolean saveResult = musicDAO.save(newMusic);
        assertTrue("保存新音乐应该成功", saveResult);

        // 验证保存的音乐是否存在
        Music savedMusic = musicDAO.findById(uniqueId);
        assertNotNull("保存的音乐应该可以被找到", savedMusic);
        assertEquals("保存的音乐标题应该匹配", "Test Song", savedMusic.getTitle());
    }

    @Test
    public void testUpdate() {
        // 获取现有音乐
        Music music = musicDAO.findById("1");
        assertNotNull("音乐应该存在", music);

        // 修改音乐信息
        String originalTitle = music.getTitle();
        music.setTitle("Updated Title");

        // 测试更新音乐
        boolean updateResult = musicDAO.update(music);
        assertTrue("更新音乐应该成功", updateResult);

        // 验证更新后的音乐
        Music updatedMusic = musicDAO.findById("1");
        assertNotNull("更新后的音乐应该可以被找到", updatedMusic);
        assertEquals("更新后的音乐标题应该匹配", "Updated Title", updatedMusic.getTitle());

        // 恢复原始标题
        updatedMusic.setTitle(originalTitle);
        musicDAO.update(updatedMusic);
    }

    @Test
    public void testDeleteById() {
        // 先创建一个测试音乐
        String testId = "delete_test_" + System.currentTimeMillis();
        Music testMusic = new Music();
        testMusic.setId(testId);
        testMusic.setTitle("Delete Test Song");
        testMusic.setArtist("Test Artist");
        testMusic.setAlbum("Test Album");
        testMusic.setDuration(180);
        testMusic.setAudioUrl("https://example.com/test.mp3");
        testMusic.setCoverUrl("https://example.com/test.jpg");
        testMusic.setGenre("Test");
        testMusic.setPlayCount(0);
        testMusic.setCreateTime(System.currentTimeMillis());
        testMusic.setUpdateTime(System.currentTimeMillis());
        
        // 保存测试音乐
        musicDAO.save(testMusic);
        
        // 验证测试音乐已保存
        assertNotNull("测试音乐应该已保存", musicDAO.findById(testId));
        
        // 测试删除存在的音乐
        boolean deleteResult = musicDAO.deleteById(testId);
        assertTrue("删除存在的音乐应该成功", deleteResult);

        // 验证音乐已被删除
        Music deletedMusic = musicDAO.findById(testId);
        assertNull("删除的音乐应该无法找到", deletedMusic);

        // 测试删除不存在的音乐
        boolean deleteNonExistentResult = musicDAO.deleteById("999");
        assertFalse("删除不存在的音乐应该返回false", deleteNonExistentResult);
    }

    @Test
    public void testUpdatePlayCount() {
        // 获取现有音乐
        Music music = musicDAO.findById("1");
        assertNotNull("音乐应该存在", music);

        int originalPlayCount = music.getPlayCount();

        // 测试更新播放次数
        boolean updateResult = musicDAO.updatePlayCount("1", 1);
        assertTrue("更新播放次数应该成功", updateResult);

        // 验证播放次数已更新
        Music updatedMusic = musicDAO.findById("1");
        assertNotNull("更新后的音乐应该可以被找到", updatedMusic);
        assertEquals("播放次数应该增加1", originalPlayCount + 1, updatedMusic.getPlayCount());
    }

    @Test
    public void testFindHotMusic() {
        // 测试获取热门音乐
        List<Music> hotMusicList = musicDAO.findHotMusic(2);
        assertNotNull("热门音乐列表不应该为null", hotMusicList);
        assertEquals("热门音乐列表应该返回指定数量的记录", 2, hotMusicList.size());

        // 测试获取所有热门音乐
        List<Music> allHotMusicList = musicDAO.findHotMusic(10);
        assertNotNull("所有热门音乐列表不应该为null", allHotMusicList);
        assertTrue("所有热门音乐列表应该返回所有记录", allHotMusicList.size() > 0);
    }
}