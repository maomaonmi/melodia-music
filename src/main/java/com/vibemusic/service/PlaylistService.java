package com.vibemusic.service;

import java.util.List;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.vibemusic.entity.Playlist;
import com.vibemusic.entity.PlaylistTrack;
import com.vibemusic.entity.UserFavorite;
import com.vibemusic.repository.PlaylistRepository;
import com.vibemusic.repository.PlaylistTrackRepository;
import com.vibemusic.repository.UserFavoriteRepository;

@Service
public class PlaylistService {
    
    @Autowired
    private PlaylistRepository playlistRepository;
    
    @Autowired
    private UserFavoriteRepository userFavoriteRepository;
    
    @Autowired
    private PlaylistTrackRepository playlistTrackRepository;
    
    @Autowired
    private NeteaseApiService neteaseApiService;
    
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    private static final int TARGET_TYPE_PLAYLIST = 2;
    
    @Transactional
    public Playlist createPlaylist(Long userId, String name, String description, String tags, Integer privacy) {
        try {
            System.out.println("=== 创建本地歌单 ===");
            System.out.println("userId: " + userId);
            System.out.println("name: " + name);
            System.out.println("description: " + description);
            System.out.println("tags: " + tags);
            System.out.println("privacy: " + privacy);
            
            Playlist playlist = new Playlist();
            playlist.setPlaylistId(System.currentTimeMillis());
            playlist.setName(name);
            playlist.setDescription(description);
            playlist.setTags(tags);
            playlist.setPrivacy(privacy != null ? privacy : 0);
            playlist.setCreatorId(userId);
            playlist.setCreatorName("我");
            playlist.setCoverUrl("https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20playlist%20cover%2C%20minimalist&image_size=square");
            playlist.setTrackCount(0);
            playlist.setPlayCount(0L);
            playlist.setSubscribedCount(0L);
            playlist.setSubscribed(false);
            playlist.setSource("local");
            playlist.setCreateTime(System.currentTimeMillis());
            playlist.setUpdateTime(System.currentTimeMillis());
            playlist.setStatus(1);
            
            Playlist savedPlaylist = playlistRepository.save(playlist);
            System.out.println("歌单创建成功，ID: " + savedPlaylist.getPlaylistId());
            
            return savedPlaylist;
        } catch (Exception e) {
            System.out.println("创建歌单失败");
            e.printStackTrace();
            return null;
        }
    }
    
    @Transactional
    public Playlist saveOrUpdatePlaylist(JsonNode playlistData) {
        Long playlistId = playlistData.get("id").asLong();
        
        Optional<Playlist> existingPlaylist = playlistRepository.findByPlaylistId(playlistId);
        
        Playlist playlist;
        if (existingPlaylist.isPresent()) {
            playlist = existingPlaylist.get();
        } else {
            playlist = new Playlist();
            playlist.setPlaylistId(playlistId);
            playlist.setSource("netease");
        }
        
        playlist.setName(playlistData.has("name") ? playlistData.get("name").asText() : "");
        
        if (playlistData.has("coverImgUrl")) {
            playlist.setCoverUrl(playlistData.get("coverImgUrl").asText());
        }
        
        if (playlistData.has("creator")) {
            JsonNode creator = playlistData.get("creator");
            if (creator.has("userId")) {
                playlist.setCreatorId(creator.get("userId").asLong());
            }
            if (creator.has("nickname")) {
                playlist.setCreatorName(creator.get("nickname").asText());
            }
        }
        
        if (playlistData.has("description")) {
            playlist.setDescription(playlistData.get("description").asText());
        }
        
        if (playlistData.has("tags") && playlistData.get("tags").isArray()) {
            StringBuilder tagsBuilder = new StringBuilder();
            for (JsonNode tag : playlistData.get("tags")) {
                if (tagsBuilder.length() > 0) {
                    tagsBuilder.append(",");
                }
                tagsBuilder.append(tag.asText());
            }
            playlist.setTags(tagsBuilder.toString());
        }
        
        if (playlistData.has("playCount")) {
            playlist.setPlayCount(playlistData.get("playCount").asLong());
        }
        
        if (playlistData.has("trackCount")) {
            playlist.setTrackCount(playlistData.get("trackCount").asInt());
        }
        
        if (playlistData.has("subscribedCount")) {
            playlist.setSubscribedCount(playlistData.get("subscribedCount").asLong());
        }
        
        if (playlistData.has("commentCount")) {
            playlist.setCommentCount(playlistData.get("commentCount").asLong());
        }
        
        if (playlistData.has("shareCount")) {
            playlist.setShareCount(playlistData.get("shareCount").asLong());
        }
        
        if (playlistData.has("subscribed")) {
            playlist.setSubscribed(playlistData.get("subscribed").asBoolean());
        }
        
        if (playlistData.has("privacy")) {
            playlist.setPrivacy(playlistData.get("privacy").asInt());
        }
        
        if (playlistData.has("createTime")) {
            playlist.setCreateTime(playlistData.get("createTime").asLong());
        }
        
        if (playlistData.has("updateTime")) {
            playlist.setUpdateTime(playlistData.get("updateTime").asLong());
        }
        
        return playlistRepository.save(playlist);
    }
    
    @Transactional
    public boolean subscribePlaylist(Long userId, Long playlistId) {
        try {
            System.out.println("=== subscribePlaylist 开始 ===");
            System.out.println("userId: " + userId);
            System.out.println("playlistId: " + playlistId);
            
            Optional<UserFavorite> existing = userFavoriteRepository
                .findByUserIdAndTargetTypeAndTargetId(userId, TARGET_TYPE_PLAYLIST, playlistId);
            
            if (existing.isPresent()) {
                System.out.println("用户已经收藏过该歌单");
                return false;
            }
            
            // 先从网易云音乐API获取歌单详情并保存到数据库
            System.out.println("开始从网易云音乐API获取歌单详情...");
            Playlist playlist = syncPlaylistFromNetease(playlistId);
            
            if (playlist == null) {
                System.out.println("无法从网易云音乐API获取歌单详情，playlistId: " + playlistId);
                return false;
            }
            
            System.out.println("歌单详情保存成功，歌单ID: " + playlist.getPlaylistId());
            
            UserFavorite favorite = new UserFavorite(userId, TARGET_TYPE_PLAYLIST, playlistId);
            userFavoriteRepository.save(favorite);
            
            System.out.println("收藏记录保存成功");
            
            Optional<Playlist> existingPlaylist = playlistRepository.findByPlaylistId(playlistId);
            if (existingPlaylist.isPresent()) {
                Playlist p = existingPlaylist.get();
                p.setSubscribedCount(p.getSubscribedCount() + 1);
                playlistRepository.save(p);
                System.out.println("更新收藏计数成功");
            }
            
            System.out.println("=== subscribePlaylist 完成 ===");
            return true;
        } catch (Exception e) {
            System.out.println("=== subscribePlaylist 异常 ===");
            e.printStackTrace();
            return false;
        }
    }
    
    @Transactional
    public boolean unsubscribePlaylist(Long userId, Long playlistId) {
        try {
            Optional<UserFavorite> existing = userFavoriteRepository
                .findByUserIdAndTargetTypeAndTargetId(userId, TARGET_TYPE_PLAYLIST, playlistId);
            
            if (!existing.isPresent()) {
                return false;
            }
            
            userFavoriteRepository.delete(existing.get());
            
            Optional<Playlist> playlist = playlistRepository.findByPlaylistId(playlistId);
            if (playlist.isPresent()) {
                Playlist p = playlist.get();
                p.setSubscribedCount(Math.max(0, p.getSubscribedCount() - 1));
                playlistRepository.save(p);
            }
            
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean isSubscribed(Long userId, Long playlistId) {
        return userFavoriteRepository.existsByUserIdAndTargetTypeAndTargetId(userId, TARGET_TYPE_PLAYLIST, playlistId);
    }
    
    public List<Playlist> getUserSubscribedPlaylists(Long userId) {
        return playlistRepository.findUserSubscribedPlaylistsOrderByCreateTimeDesc(userId);
    }
    
    public List<Playlist> getUserCreatedPlaylists(Long userId) {
        return playlistRepository.findByCreatorIdOrderByCreateTimeDesc(userId);
    }
    
    public List<Playlist> getAllPlaylists() {
        return playlistRepository.findAll();
    }
    
    public Optional<Playlist> getPlaylistById(Long playlistId) {
        return playlistRepository.findByPlaylistId(playlistId);
    }
    
    @Transactional
    public boolean updatePlaylistInfo(Long playlistId, String name, String description, String tags) {
        try {
            System.out.println("=== 更新歌单信息 ===");
            System.out.println("playlistId: " + playlistId);
            System.out.println("name: " + name);
            System.out.println("description: " + description);
            System.out.println("tags: " + tags);
            
            Optional<Playlist> playlistOpt = playlistRepository.findByPlaylistId(playlistId);
            if (!playlistOpt.isPresent()) {
                System.out.println("歌单不存在，playlistId: " + playlistId);
                System.out.println("数据库中的歌单ID列表:");
                playlistRepository.findAll().forEach(p -> System.out.println("  ID: " + p.getPlaylistId() + ", Name: " + p.getName()));
                return false;
            }
            
            Playlist playlist = playlistOpt.get();
            System.out.println("找到歌单: " + playlist.getName());
            
            if (name != null && !name.trim().isEmpty()) {
                playlist.setName(name);
            }
            if (description != null) {
                playlist.setDescription(description);
            }
            if (tags != null) {
                playlist.setTags(tags);
            }
            playlist.setUpdateTime(System.currentTimeMillis());
            
            Playlist savedPlaylist = playlistRepository.save(playlist);
            System.out.println("歌单信息更新成功，ID: " + savedPlaylist.getPlaylistId());
            return true;
        } catch (Exception e) {
            System.out.println("更新歌单信息失败");
            e.printStackTrace();
            return false;
        }
    }
    
    @Transactional
    public boolean updatePlaylistCover(Long playlistId, String coverUrl) {
        try {
            System.out.println("=== 更新歌单封面 ===");
            System.out.println("playlistId: " + playlistId);
            System.out.println("coverUrl: " + coverUrl);
            
            Optional<Playlist> playlistOpt = playlistRepository.findByPlaylistId(playlistId);
            if (!playlistOpt.isPresent()) {
                System.out.println("歌单不存在");
                return false;
            }
            
            Playlist playlist = playlistOpt.get();
            playlist.setCoverUrl(coverUrl);
            playlist.setUpdateTime(System.currentTimeMillis());
            
            playlistRepository.save(playlist);
            System.out.println("歌单封面更新成功");
            return true;
        } catch (Exception e) {
            System.out.println("更新歌单封面失败");
            e.printStackTrace();
            return false;
        }
    }
    
    @Transactional
    public boolean deletePlaylist(Long playlistId) {
        try {
            System.out.println("=== 删除歌单 ===");
            System.out.println("playlistId: " + playlistId);
            
            Optional<Playlist> playlistOpt = playlistRepository.findByPlaylistId(playlistId);
            if (!playlistOpt.isPresent()) {
                System.out.println("歌单不存在");
                return false;
            }
            
            playlistRepository.delete(playlistOpt.get());
            System.out.println("歌单删除成功");
            return true;
        } catch (Exception e) {
            System.out.println("删除歌单失败");
            e.printStackTrace();
            return false;
        }
    }
    
    public List<PlaylistTrack> getPlaylistTracks(Long playlistId) {
        return playlistTrackRepository.findByPlaylistIdOrderBySortOrderAscCreateTimeAsc(playlistId);
    }
    
    @Transactional
    public boolean addTrackToPlaylist(Long playlistId, Long trackId, String trackName, String trackArtists, 
                                     String trackAlbum, String trackCoverUrl, Long trackDuration) {
        try {
            System.out.println("=== 添加歌曲到歌单 ===");
            System.out.println("playlistId: " + playlistId);
            System.out.println("trackId: " + trackId);
            System.out.println("trackName: " + trackName);
            System.out.println("trackArtists: " + trackArtists);
            System.out.println("trackAlbum: " + trackAlbum);
            System.out.println("trackCoverUrl: " + trackCoverUrl);
            System.out.println("trackDuration: " + trackDuration);
            
            // 检查是否已经存在相同的记录
            Optional<PlaylistTrack> existingTrack = playlistTrackRepository.findByPlaylistIdAndTrackId(playlistId, trackId);
            if (existingTrack.isPresent()) {
                System.out.println("歌曲已存在，跳过添加");
                return true;
            }
            
            PlaylistTrack playlistTrack = new PlaylistTrack(playlistId, trackId, trackName, trackArtists, 
                                                          trackAlbum, trackCoverUrl, trackDuration);
            playlistTrackRepository.save(playlistTrack);
            
            Optional<Playlist> playlistOpt = playlistRepository.findByPlaylistId(playlistId);
            if (playlistOpt.isPresent()) {
                Playlist playlist = playlistOpt.get();
                playlist.setTrackCount(playlist.getTrackCount() + 1);
                playlistRepository.save(playlist);
            }
            
            System.out.println("添加歌曲成功");
            return true;
        } catch (Exception e) {
            System.out.println("添加歌曲失败");
            e.printStackTrace();
            return false;
        }
    }
    
    @Transactional
    public boolean removeTrackFromPlaylist(Long playlistId, Long trackId) {
        try {
            System.out.println("=== 从歌单删除歌曲 ===");
            System.out.println("playlistId: " + playlistId);
            System.out.println("trackId: " + trackId);
            
            playlistTrackRepository.deleteByPlaylistIdAndTrackId(playlistId, trackId);
            
            Optional<Playlist> playlistOpt = playlistRepository.findByPlaylistId(playlistId);
            if (playlistOpt.isPresent()) {
                Playlist playlist = playlistOpt.get();
                playlist.setTrackCount(Math.max(0, playlist.getTrackCount() - 1));
                playlistRepository.save(playlist);
            }
            
            System.out.println("删除歌曲成功");
            return true;
        } catch (Exception e) {
            System.out.println("删除歌曲失败");
            e.printStackTrace();
            return false;
        }
    }
    
    @Transactional
    public Playlist syncPlaylistFromNetease(Long playlistId) {
        try {
            JsonNode result = neteaseApiService.getPlaylistDetail(playlistId.toString(), null);
            
            if (result != null && result.has("code") && result.get("code").asInt() == 200) {
                JsonNode playlistData = result.get("playlist");
                return saveOrUpdatePlaylist(playlistData);
            }
            
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}