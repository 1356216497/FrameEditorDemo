// 帧享剪辑 - export模块入口文件

// 导出模型
import { ExportRenderer, ExportOptions, ExportStatus, DEFAULT_EXPORT_OPTIONS } from './model/ExportRenderer';
export { ExportRenderer, ExportOptions, ExportStatus, DEFAULT_EXPORT_OPTIONS };

// 导出服务
import { ExportService, ExportListener, ExportHistoryItem } from './services/ExportService';
export { ExportService, ExportListener, ExportHistoryItem };

// 导出工具类
import { ExportUtils } from './utils/ExportUtils';
export { ExportUtils };

// 导出FeatureExport对象，供主应用调用
export const FeatureExport = {
  exportEngine: ExportService.getInstance()
};