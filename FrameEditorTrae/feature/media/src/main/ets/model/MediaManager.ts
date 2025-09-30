import { media, fileio } from '@ohos.multimedia';
import { BusinessError } from '@ohos.base';
import { EditUtils } from '../../editing/src/main/ets/utils/EditUtils';

// 帧享剪辑 - 媒体管理模型

export class MediaManager {
  private mediaLibrary: media.MediaLibrary = null;
  private albums: MediaAlbum[] = [];
  private currentAlbumId: string = '';
  private mediaItems: MediaItem[] = [];
  private isLoading: boolean = false;

  constructor() {
    this.initMediaLibrary();
  }

  // 初始化媒体库
  private async initMediaLibrary() {
    try {
      this.mediaLibrary = await media.getMediaLibrary();
      await this.loadAlbums();
    } catch (error) {
      console.error(`初始化媒体库失败: ${JSON.stringify(error)}`);
    }
  }

  // 加载所有相册
  async loadAlbums(): Promise<MediaAlbum[]> {
    if (!this.mediaLibrary || this.isLoading) {
      return [];
    }

    this.isLoading = true;
    try {
      const result = await this.mediaLibrary.getAlbums(
        media.MediaType.VIDEO | media.MediaType.IMAGE | media.MediaType.AUDIO,
        false // 不包括隐藏相册
      );

      this.albums = result.map((album: any) => ({
        id: album.id,
        name: album.displayName,
        count: album.count,
        coverUri: album.albumUri,
        type: 'album'
      }));

      return this.albums;
    } catch (error) {
      console.error(`加载相册失败: ${JSON.stringify(error)}`);
      return [];
    } finally {
      this.isLoading = false;
    }
  }

  // 加载指定相册的媒体文件
  async loadMediaItems(albumId: string, mediaType: MediaType = MediaType.ALL): Promise<MediaItem[]> {
    if (!this.mediaLibrary || this.isLoading) {
      return [];
    }

    this.isLoading = true;
    this.currentAlbumId = albumId;
    
    try {
      let selection: string = '';
      let selectionArgs: string[] = [];

      // 根据媒体类型过滤
      if (mediaType !== MediaType.ALL) {
        const typeFilters: string[] = [];
        if (mediaType & MediaType.VIDEO) {
          typeFilters.push('MEDIA_TYPE=3'); // 视频类型为3
        }
        if (mediaType & MediaType.IMAGE) {
          typeFilters.push('MEDIA_TYPE=1'); // 图片类型为1
        }
        if (mediaType & MediaType.AUDIO) {
          typeFilters.push('MEDIA_TYPE=2'); // 音频类型为2
        }
        selection = typeFilters.join(' OR ');
      }

      const fetchOptions = {
        selections: selection,
        selectionArgs: selectionArgs,
        sortOrders: 'DATE_MODIFIED DESC' // 按修改日期降序排列
      };

      const result = await this.mediaLibrary.getFileAssets(albumId, fetchOptions);

      this.mediaItems = await Promise.all(
        result.map(async (asset: any) => {
          const info = await this.getAssetInfo(asset);
          return info;
        })
      );

      return this.mediaItems;
    } catch (error) {
      console.error(`加载媒体文件失败: ${JSON.stringify(error)}`);
      return [];
    } finally {
      this.isLoading = false;
    }
  }

  // 获取媒体资源信息
  private async getAssetInfo(asset: any): Promise<MediaItem> {
    try {
      const uri = asset.uri;
      const fileInfo = await this.mediaLibrary.getFileAssetInfo(uri);
      
      // 获取媒体文件的详细元数据
      const metadata = await this.getMediaMetadata(uri, fileInfo.mediaType);
      
      return {
        id: uri,
        name: fileInfo.displayName,
        uri: uri,
        path: '', // 在鸿蒙系统中，通常使用uri而非绝对路径
        size: fileInfo.size,
        duration: metadata.duration || 0,
        width: metadata.width || 0,
        height: metadata.height || 0,
        creationTime: fileInfo.dateAdded,
        modificationTime: fileInfo.dateModified,
        type: fileInfo.mediaType === 3 ? 'video' : 
              fileInfo.mediaType === 1 ? 'image' : 'audio',
        albumId: this.currentAlbumId,
        thumbnailUri: await this.getThumbnail(uri)
      };
    } catch (error) {
      console.error(`获取媒体资源信息失败: ${JSON.stringify(error)}`);
      // 返回基础信息，即使部分元数据获取失败
      return {
        id: asset.uri,
        name: '未知文件',
        uri: asset.uri,
        path: '',
        size: 0,
        duration: 0,
        width: 0,
        height: 0,
        creationTime: Date.now(),
        modificationTime: Date.now(),
        type: 'unknown',
        albumId: this.currentAlbumId,
        thumbnailUri: ''
      };
    }
  }

  // 获取媒体元数据
  private async getMediaMetadata(uri: string, mediaType: number): Promise<{
    duration: number;
    width: number;
    height: number;
  }> {
    try {
      if (mediaType === 3) { // 视频
        // 获取视频元数据
        const fd = await this.mediaLibrary.openFile(uri);
        // 这里应该使用视频播放器API获取详细信息
        // 简化实现
        return { duration: 60, width: 1920, height: 1080 };
      } else if (mediaType === 1) { // 图片
        // 获取图片元数据
        const fd = await this.mediaLibrary.openFile(uri);
        // 简化实现
        return { duration: 0, width: 1920, height: 1080 };
      } else if (mediaType === 2) { // 音频
        // 获取音频元数据
        const fd = await this.mediaLibrary.openFile(uri);
        // 简化实现
        return { duration: 180, width: 0, height: 0 };
      }
    } catch (error) {
      console.error(`获取媒体元数据失败: ${JSON.stringify(error)}`);
    }

    return { duration: 0, width: 0, height: 0 };
  }

  // 获取缩略图
  private async getThumbnail(uri: string): Promise<string> {
    try {
      // 在实际项目中，应该使用鸿蒙提供的缩略图API
      // 这里简化实现
      return uri + '?thumbnail=true';
    } catch (error) {
      console.error(`获取缩略图失败: ${JSON.stringify(error)}`);
      return '';
    }
  }

  // 搜索媒体文件
  async searchMediaItems(keyword: string, mediaType: MediaType = MediaType.ALL): Promise<MediaItem[]> {
    if (!this.mediaLibrary || !keyword.trim()) {
      return [];
    }

    try {
      let selection: string = 'DISPLAY_NAME LIKE ?';
      let selectionArgs: string[] = [`%${keyword}%`];

      // 根据媒体类型过滤
      if (mediaType !== MediaType.ALL) {
        const typeFilters: string[] = [];
        if (mediaType & MediaType.VIDEO) {
          typeFilters.push('MEDIA_TYPE=3');
        }
        if (mediaType & MediaType.IMAGE) {
          typeFilters.push('MEDIA_TYPE=1');
        }
        if (mediaType & MediaType.AUDIO) {
          typeFilters.push('MEDIA_TYPE=2');
        }
        
        if (typeFilters.length > 0) {
          selection += ' AND (' + typeFilters.join(' OR ') + ')';
        }
      }

      const fetchOptions = {
        selections: selection,
        selectionArgs: selectionArgs,
        sortOrders: 'DATE_MODIFIED DESC'
      };

      const result = await this.mediaLibrary.getFileAssets(null, fetchOptions);

      const searchResults = await Promise.all(
        result.map(async (asset: any) => {
          const info = await this.getAssetInfo(asset);
          return info;
        })
      );

      return searchResults;
    } catch (error) {
      console.error(`搜索媒体文件失败: ${JSON.stringify(error)}`);
      return [];
    }
  }

  // 创建新相册
  async createAlbum(albumName: string): Promise<boolean> {
    if (!this.mediaLibrary || !albumName.trim()) {
      return false;
    }

    try {
      const result = await this.mediaLibrary.createAlbum(albumName, 'image/*');
      // 重新加载相册列表
      await this.loadAlbums();
      return true;
    } catch (error) {
      console.error(`创建相册失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 将媒体文件添加到相册
  async addToAlbum(mediaUris: string[], albumId: string): Promise<boolean> {
    if (!this.mediaLibrary || !mediaUris || mediaUris.length === 0 || !albumId) {
      return false;
    }

    try {
      for (const uri of mediaUris) {
        await this.mediaLibrary.addAssetToAlbum(uri, albumId);
      }
      return true;
    } catch (error) {
      console.error(`添加到相册失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 检查是否正在加载
  isMediaLoading(): boolean {
    return this.isLoading;
  }

  // 获取所有相册
  getAlbums(): MediaAlbum[] {
    return [...this.albums];
  }

  // 获取当前相册的媒体文件
  getCurrentMediaItems(): MediaItem[] {
    return [...this.mediaItems];
  }
}

// 媒体类型枚举
export enum MediaType {
  ALL = 0,
  VIDEO = 1 << 0,
  IMAGE = 1 << 1,
  AUDIO = 1 << 2
}

// 媒体项接口
export interface MediaItem {
  id: string;
  name: string;
  uri: string;
  path: string;
  size: number;
  duration: number;
  width: number;
  height: number;
  creationTime: number;
  modificationTime: number;
  type: 'video' | 'image' | 'audio' | 'unknown';
  albumId: string;
  thumbnailUri: string;
}

// 相册接口
export interface MediaAlbum {
  id: string;
  name: string;
  count: number;
  coverUri: string;
  type: 'album';
}