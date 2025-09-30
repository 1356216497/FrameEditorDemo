// 帧享剪辑 - media模块入口文件

// 导出模型
import { MediaManager, MediaItem, MediaAlbum, MediaType } from './model/MediaManager';
export { MediaManager, MediaItem, MediaAlbum, MediaType };

// 导出服务
import { MediaService } from './services/MediaService';
export { MediaService };

// 导出工具类
import { MediaUtils } from './utils/MediaUtils';
export { MediaUtils };

// 导出FeatureMedia对象，供主应用调用
export const FeatureMedia = {
  mediaEngine: MediaService.getInstance()
};