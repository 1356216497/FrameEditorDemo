import { ExportRenderer, ExportOptions, ExportStatus, DEFAULT_EXPORT_OPTIONS } from '../model/ExportRenderer';
import { BusinessError } from '@ohos.base';
import { fileio } from '@ohos.fileio';
import { TaskPool } from '@ohos.taskpool';

// 帧享剪辑 - 导出服务
export class ExportService {
  private exportRenderer: ExportRenderer = new ExportRenderer();
  private static instance: ExportService | null = null;
  private exportListeners: ExportListener[] = [];
  private exportHistory: ExportHistoryItem[] = [];

  // 单例模式
  public static getInstance(): ExportService {
    if (!ExportService.instance) {
      ExportService.instance = new ExportService();
    }
    return ExportService.instance;
  }

  // 开始导出视频
  async exportVideo(
    inputPath: string,
    outputPath: string,
    options: Partial<ExportOptions> = {},
    onProgress?: (progress: number) => void,
    onComplete?: (success: boolean) => void
  ): Promise<boolean> {
    try {
      // 合并默认选项和用户选项
      const exportOptions: ExportOptions = {
        ...DEFAULT_EXPORT_OPTIONS,
        ...options
      };

      // 验证导出选项
      if (!this.validateExportOptions(exportOptions)) {
        console.error('无效的导出选项');
        return false;
      }

      // 检查设备兼容性
      const compatibility = this.exportRenderer.checkDeviceCompatibility(exportOptions);
      if (!compatibility.compatible) {
        console.error('设备不兼容此导出配置');
        return false;
      }

      // 记录导出开始时间
      const startTime = Date.now();

      // 创建自定义进度和完成回调
      const progressCallback = (progress: number) => {
        // 更新内部状态
        this.notifyProgress(progress);
        // 调用用户回调
        if (onProgress) {
          onProgress(progress);
        }
      };

      const completeCallback = (success: boolean) => {
        // 记录导出历史
        this.addToExportHistory({
          inputPath,
          outputPath,
          options: exportOptions,
          success,
          timestamp: Date.now(),
          duration: (Date.now() - startTime) / 1000
        });

        // 调用用户回调
        if (onComplete) {
          onComplete(success);
        }
      };

      // 开始导出
      const result = await this.exportRenderer.startExport(
        inputPath,
        outputPath,
        exportOptions,
        progressCallback,
        completeCallback
      );

      return result;
    } catch (error) {
      console.error(`导出服务出错: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 取消导出
  cancelExport(): boolean {
    const result = this.exportRenderer.cancelExport();
    if (result) {
      this.notifyStatusChange(ExportStatus.CANCELLED);
    }
    return result;
  }

  // 获取导出状态
  getExportStatus(): ExportStatus {
    return this.exportRenderer.getExportStatus();
  }

  // 获取导出进度
  getExportProgress(): number {
    return this.exportRenderer.getExportProgress();
  }

  // 估算导出时间
  estimateExportTime(
    duration: number,
    options: Partial<ExportOptions> = {}
  ): number {
    const exportOptions: ExportOptions = {
      ...DEFAULT_EXPORT_OPTIONS,
      ...options
    };
    return this.exportRenderer.estimateExportTime(duration, exportOptions);
  }

  // 验证导出选项
  private validateExportOptions(options: ExportOptions): boolean {
    // 验证分辨率
    const validResolutions = ['4k', '1080p', '720p', '480p'];
    if (!validResolutions.includes(options.resolution)) {
      console.error('无效的分辨率');
      return false;
    }

    // 验证质量
    const validQualities = ['high', 'medium', 'low'];
    if (!validQualities.includes(options.quality) || !validQualities.includes(options.audioQuality)) {
      console.error('无效的质量设置');
      return false;
    }

    // 验证帧率
    if (options.frameRate <= 0 || options.frameRate > 120) {
      console.error('无效的帧率设置');
      return false;
    }

    // 验证比特率
    if (options.bitrate <= 0 || options.bitrate > 50000) {
      console.error('无效的比特率设置');
      return false;
    }

    // 验证水印设置（如果有）
    if (options.watermark) {
      if (!options.watermark.path || options.watermark.path.trim() === '') {
        console.error('无效的水印路径');
        return false;
      }
      
      const validPositions = ['topLeft', 'topRight', 'bottomLeft', 'bottomRight', 'center'];
      if (!validPositions.includes(options.watermark.position)) {
        console.error('无效的水印位置');
        return false;
      }
      
      if (options.watermark.opacity < 0 || options.watermark.opacity > 1) {
        console.error('无效的水印透明度');
        return false;
      }
    }

    return true;
  }

  // 检查输出目录是否可用
  async checkOutputDirectory(directory: string): Promise<boolean> {
    try {
      // 检查目录是否存在
      try {
        await fileio.access(directory);
        return true;
      } catch (error) {
        // 尝试创建目录
        try {
          await fileio.mkdir(directory, 0o755);
          return true;
        } catch (mkdirError) {
          console.error(`创建输出目录失败: ${directory}`, mkdirError);
          return false;
        }
      }
    } catch (error) {
      console.error(`检查输出目录失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 生成唯一的输出文件名
  generateOutputFileName(originalName: string, options: ExportOptions): string {
    const timestamp = Date.now();
    const randomId = Math.random().toString(36).substring(2, 8);
    const resolutionTag = options.resolution;
    const qualityTag = options.quality;
    
    // 移除文件扩展名
    const baseName = originalName.lastIndexOf('.') !== -1 ? 
      originalName.substring(0, originalName.lastIndexOf('.')) : originalName;
    
    // 添加时间戳、分辨率、质量和随机ID
    return `${baseName}_export_${timestamp}_${resolutionTag}_${qualityTag}_${randomId}.mp4`;
  }

  // 添加导出历史记录
  private addToExportHistory(item: ExportHistoryItem): void {
    this.exportHistory.unshift(item);
    // 限制历史记录数量
    if (this.exportHistory.length > 10) {
      this.exportHistory.pop();
    }
  }

  // 获取导出历史
  getExportHistory(): ExportHistoryItem[] {
    return [...this.exportHistory];
  }

  // 清空导出历史
  clearExportHistory(): void {
    this.exportHistory = [];
  }

  // 添加导出事件监听器
  addExportListener(listener: ExportListener): void {
    if (!this.exportListeners.includes(listener)) {
      this.exportListeners.push(listener);
    }
  }

  // 移除导出事件监听器
  removeExportListener(listener: ExportListener): void {
    const index = this.exportListeners.indexOf(listener);
    if (index !== -1) {
      this.exportListeners.splice(index, 1);
    }
  }

  // 通知所有监听器进度更新
  private notifyProgress(progress: number): void {
    this.exportListeners.forEach(listener => {
      if (listener.onProgress) {
        listener.onProgress(progress);
      }
    });
  }

  // 通知所有监听器状态变化
  private notifyStatusChange(status: ExportStatus): void {
    this.exportListeners.forEach(listener => {
      if (listener.onStatusChange) {
        listener.onStatusChange(status);
      }
    });
  }

  // 检查导出权限
  async checkExportPermissions(): Promise<boolean> {
    try {
      // 在实际项目中，应该使用权限管理API检查存储权限
      // 这里简化实现，假设已经获得权限
      return true;
    } catch (error) {
      console.error(`检查导出权限失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 请求导出权限
  async requestExportPermissions(): Promise<boolean> {
    try {
      // 在实际项目中，应该使用权限管理API请求存储权限
      // 这里简化实现，假设用户已授权
      return true;
    } catch (error) {
      console.error(`请求导出权限失败: ${JSON.stringify(error)}`);
      return false;
    }
  }
}

// 导出监听器接口
export interface ExportListener {
  onProgress?: (progress: number) => void;
  onStatusChange?: (status: ExportStatus) => void;
}

// 导出历史项接口
export interface ExportHistoryItem {
  inputPath: string;
  outputPath: string;
  options: ExportOptions;
  success: boolean;
  timestamp: number;
  duration: number;
}