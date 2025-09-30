// 帧享剪辑 - editing模块入口文件

// 导出模型
import { EditingModel, VideoClip, VideoEffect, VideoQuality, VideoMetadata } from './model/EditingModel';
export { EditingModel, VideoClip, VideoEffect, VideoQuality, VideoMetadata };

// 导出服务
import { EditingService } from './services/EditingService';
export { EditingService };

// 导出工具类
import { EditUtils } from './utils/EditUtils';
export { EditUtils };

// 导出FeatureEditing对象，供主应用调用
export const FeatureEditing = {
  editingEngine: EditingService.getInstance()
};