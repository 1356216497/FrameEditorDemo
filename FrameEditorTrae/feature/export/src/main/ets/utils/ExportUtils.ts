import { fileio } from '@ohos.fileio';
import { BusinessError } from '@ohos.base';
import { ExportOptions } from '../model/ExportRenderer';

// 帧享剪辑 - 导出工具类
export class ExportUtils {
  // 计算导出文件的预估大小
  static estimateFileSize(duration: number, options: ExportOptions): number {
    // 基础计算公式: 比特率 (kbps) * 时长 (秒) / 8 = 文件大小 (KB)
    // 这里做一些简化处理，实际项目中可以根据编码格式和内容复杂度做更精确的估算
    
    // 将比特率从kbps转换为KB/s
    const bitrateKBps = options.bitrate / 8;
    // 计算基础视频文件大小 (KB)
    let estimatedSize = bitrateKBps * duration;
    
    // 根据分辨率调整
    const resolutionMultiplier = {
      '4k': 2.0,
      '1080p': 1.0,
      '720p': 0.5,
      '480p': 0.25
    };
    
    estimatedSize *= resolutionMultiplier[options.resolution];
    
    // 根据质量调整
    const qualityMultiplier = {
      'high': 1.3,
      'medium': 1.0,
      'low': 0.7
    };
    
    estimatedSize *= qualityMultiplier[options.quality];
    
    // 添加音频大小估计 (如果启用音频)
    if (options.audioEnabled) {
      // 假设音频比特率为128kbps
      const audioBitrateKBps = 16; // 128kbps / 8 = 16KB/s
      estimatedSize += audioBitrateKBps * duration * (
        options.audioQuality === 'high' ? 1.5 : 
        options.audioQuality === 'medium' ? 1.0 : 0.7
      );
    }
    
    return estimatedSize; // 返回KB
  }

  // 获取文件大小的可读格式
  static getReadableFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';
    
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  }

  // 验证输出文件路径
  static async validateOutputPath(outputPath: string): Promise<boolean> {
    try {
      // 检查路径格式
      if (!outputPath || outputPath.trim() === '') {
        return false;
      }
      
      // 检查文件扩展名
      const extension = this.getFileExtension(outputPath).toLowerCase();
      if (!['mp4', 'mov', 'mkv'].includes(extension)) {
        return false;
      }
      
      // 检查输出目录是否存在，如果不存在则创建
      const outputDir = this.getDirectoryPath(outputPath);
      try {
        await fileio.access(outputDir);
      } catch (error) {
        try {
          await fileio.mkdir(outputDir, 0o755);
        } catch (mkdirError) {
          console.error(`创建输出目录失败: ${outputDir}`, mkdirError);
          return false;
        }
      }
      
      return true;
    } catch (error) {
      console.error(`验证输出路径失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 获取文件扩展名
  static getFileExtension(filePath: string): string {
    const lastDotIndex = filePath.lastIndexOf('.');
    if (lastDotIndex === -1 || lastDotIndex === filePath.length - 1) {
      return '';
    }
    return filePath.substring(lastDotIndex + 1);
  }

  // 获取目录路径
  static getDirectoryPath(filePath: string): string {
    const lastSlashIndex = Math.max(filePath.lastIndexOf('/'), filePath.lastIndexOf('\\'));
    if (lastSlashIndex === -1) {
      return '.'; // 当前目录
    }
    return filePath.substring(0, lastSlashIndex);
  }

  // 生成唯一的导出文件名
  static generateUniqueFileName(baseName: string, options: ExportOptions): string {
    const timestamp = Date.now();
    const randomId = Math.random().toString(36).substring(2, 8);
    const resolutionTag = options.resolution;
    
    // 移除可能存在的文件扩展名
    const nameWithoutExtension = baseName.lastIndexOf('.') !== -1 ? 
      baseName.substring(0, baseName.lastIndexOf('.')) : baseName;
    
    // 生成唯一文件名
    return `${nameWithoutExtension}_export_${timestamp}_${resolutionTag}_${randomId}.mp4`;
  }

  // 格式化导出时长
  static formatExportDuration(seconds: number): string {
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = Math.floor(seconds % 60);
    
    if (minutes > 0) {
      return `${minutes}分${remainingSeconds}秒`;
    } else {
      return `${remainingSeconds}秒`;
    }
  }

  // 获取导出质量的显示名称
  static getQualityDisplayName(quality: string): string {
    const qualityNames: Record<string, string> = {
      'high': '高',
      'medium': '中',
      'low': '低'
    };
    
    return qualityNames[quality] || quality;
  }

  // 获取分辨率的显示名称
  static getResolutionDisplayName(resolution: string): string {
    const resolutionNames: Record<string, string> = {
      '4k': '4K',
      '1080p': '1080P',
      '720p': '720P',
      '480p': '480P'
    };
    
    return resolutionNames[resolution] || resolution;
  }

  // 获取水印位置的显示名称
  static getWatermarkPositionDisplayName(position: string): string {
    const positionNames: Record<string, string> = {
      'topLeft': '左上角',
      'topRight': '右上角',
      'bottomLeft': '左下角',
      'bottomRight': '右下角',
      'center': '中心'
    };
    
    return positionNames[position] || position;
  }

  // 检查系统存储空间是否足够
  static async checkStorageSpace(
    requiredSpaceKB: number,
    storagePath: string
  ): Promise<boolean> {
    try {
      // 在实际项目中，应该使用系统API获取存储空间信息
      // 这里简化实现，假设存储空间足够
      return true;
    } catch (error) {
      console.error(`检查存储空间失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 获取系统临时目录
  static async getTempDirectory(): Promise<string> {
    try {
      // 在实际项目中，应该使用系统API获取临时目录
      // 这里简化实现
      return '/data/storage/el2/base/temp';
    } catch (error) {
      console.error(`获取临时目录失败: ${JSON.stringify(error)}`);
      return '.';
    }
  }

  // 获取导出文件的MIME类型
  static getExportMimeType(fileExtension: string): string {
    const mimeTypes: Record<string, string> = {
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'mkv': 'video/x-matroska'
    };
    
    return mimeTypes[fileExtension.toLowerCase()] || 'video/mp4';
  }

  // 检查文件是否存在
  static async fileExists(filePath: string): Promise<boolean> {
    try {
      await fileio.access(filePath);
      return true;
    } catch (error) {
      return false;
    }
  }

  // 清理临时文件
  static async cleanupTempFiles(tempFiles: string[]): Promise<void> {
    for (const filePath of tempFiles) {
      try {
        if (await this.fileExists(filePath)) {
          await fileio.unlink(filePath);
          console.log(`清理临时文件: ${filePath}`);
        }
      } catch (error) {
        console.error(`清理临时文件失败: ${filePath}`, error);
        // 继续清理其他文件，不中断流程
      }
    }
  }

  // 保存导出配置
  static async saveExportPreset(name: string, options: ExportOptions): Promise<boolean> {
    try {
      // 在实际项目中，应该使用数据存储API保存配置
      // 这里简化实现
      console.log(`保存导出预设: ${name}`, options);
      return true;
    } catch (error) {
      console.error(`保存导出预设失败: ${JSON.stringify(error)}`);
      return false;
    }
  }

  // 加载导出配置
  static async loadExportPreset(name: string): Promise<ExportOptions | null> {
    try {
      // 在实际项目中，应该使用数据存储API加载配置
      // 这里简化实现
      console.log(`加载导出预设: ${name}`);
      return null;
    } catch (error) {
      console.error(`加载导出预设失败: ${JSON.stringify(error)}`);
      return null;
    }
  }

  // 删除导出配置
  static async deleteExportPreset(name: string): Promise<boolean> {
    try {
      // 在实际项目中，应该使用数据存储API删除配置
      // 这里简化实现
      console.log(`删除导出预设: ${name}`);
      return true;
    } catch (error) {
      console.error(`删除导出预设失败: ${JSON.stringify(error)}`);
      return false;
    }
  }
}