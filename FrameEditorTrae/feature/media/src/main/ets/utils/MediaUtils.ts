import { fileio } from '@ohos.fileio';
import { BusinessError } from '@ohos.base';

// 帧享剪辑 - 媒体工具类
export class MediaUtils {
  // 获取媒体文件的MIME类型
  static getMimeType(fileName: string): string {
    const extension = this.getFileExtension(fileName).toLowerCase();
    
    const mimeTypes: Record<string, string> = {
      // 视频格式
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'avi': 'video/x-msvideo',
      'mkv': 'video/x-matroska',
      'wmv': 'video/x-ms-wmv',
      'flv': 'video/x-flv',
      'webm': 'video/webm',
      // 图片格式
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'bmp': 'image/bmp',
      'webp': 'image/webp',
      // 音频格式
      'mp3': 'audio/mpeg',
      'wav': 'audio/wav',
      'ogg': 'audio/ogg',
      'flac': 'audio/flac',
      'aac': 'audio/aac',
      'm4a': 'audio/mp4'
    };
    
    return mimeTypes[extension] || 'application/octet-stream';
  }

  // 获取文件扩展名
  static getFileExtension(fileName: string): string {
    const lastDotIndex = fileName.lastIndexOf('.');
    if (lastDotIndex === -1) {
      return '';
    }
    return fileName.substring(lastDotIndex + 1);
  }

  // 生成唯一的文件名
  static generateUniqueFileName(originalName: string): string {
    const extension = this.getFileExtension(originalName);
    const baseName = originalName.substring(0, originalName.lastIndexOf('.')) || 'file';
    const timestamp = Date.now();
    const randomId = Math.random().toString(36).substring(2, 10);
    
    return extension ? 
      `${baseName}_${timestamp}_${randomId}.${extension}` : 
      `${baseName}_${timestamp}_${randomId}`;
  }

  // 检查文件是否为支持的媒体类型
  static isSupportedMediaType(fileName: string): boolean {
    const supportedExtensions = [
      // 视频
      'mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 'webm',
      // 图片
      'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp',
      // 音频
      'mp3', 'wav', 'ogg', 'flac', 'aac', 'm4a'
    ];
    
    const extension = this.getFileExtension(fileName).toLowerCase();
    return supportedExtensions.includes(extension);
  }

  // 检查是否为视频文件
  static isVideoFile(fileName: string): boolean {
    const videoExtensions = ['mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 'webm'];
    const extension = this.getFileExtension(fileName).toLowerCase();
    return videoExtensions.includes(extension);
  }

  // 检查是否为图片文件
  static isImageFile(fileName: string): boolean {
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    const extension = this.getFileExtension(fileName).toLowerCase();
    return imageExtensions.includes(extension);
  }

  // 检查是否为音频文件
  static isAudioFile(fileName: string): boolean {
    const audioExtensions = ['mp3', 'wav', 'ogg', 'flac', 'aac', 'm4a'];
    const extension = this.getFileExtension(fileName).toLowerCase();
    return audioExtensions.includes(extension);
  }

  // 格式化媒体时长
  static formatDuration(seconds: number): string {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const remainingSeconds = Math.floor(seconds % 60);
    
    if (hours > 0) {
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
    } else {
      return `${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
    }
  }

  // 解析媒体时长字符串
  static parseDuration(durationStr: string): number {
    const parts = durationStr.split(':').map(part => parseInt(part, 10));
    
    if (parts.length === 2) {
      // MM:SS
      return parts[0] * 60 + parts[1];
    } else if (parts.length === 3) {
      // HH:MM:SS
      return parts[0] * 3600 + parts[1] * 60 + parts[2];
    }
    
    return 0;
  }

  // 计算文件大小的可读格式
  static getReadableFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';
    
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  }

  // 获取媒体方向（根据宽高比）
  static getMediaOrientation(width: number, height: number): 'portrait' | 'landscape' | 'square' {
    if (width > height) {
      return 'landscape';
    } else if (height > width) {
      return 'portrait';
    } else {
      return 'square';
    }
  }

  // 获取媒体文件的缩略图尺寸
  static getThumbnailSize(
    originalWidth: number,
    originalHeight: number,
    maxSize: number
  ): { width: number; height: number } {
    if (originalWidth === 0 || originalHeight === 0) {
      return { width: maxSize, height: maxSize };
    }
    
    let newWidth = originalWidth;
    let newHeight = originalHeight;
    
    // 计算缩放比例
    if (originalWidth > originalHeight) {
      if (originalWidth > maxSize) {
        const ratio = maxSize / originalWidth;
        newWidth = maxSize;
        newHeight = Math.floor(originalHeight * ratio);
      }
    } else {
      if (originalHeight > maxSize) {
        const ratio = maxSize / originalHeight;
        newHeight = maxSize;
        newWidth = Math.floor(originalWidth * ratio);
      }
    }
    
    return { width: newWidth, height: newHeight };
  }

  // 验证URI格式
  static isValidUri(uri: string): boolean {
    try {
      // 简单验证URI格式
      return uri.startsWith('file://') || 
             uri.startsWith('content://') || 
             uri.startsWith('http://') || 
             uri.startsWith('https://');
    } catch (error) {
      return false;
    }
  }

  // 从URI中提取文件名
  static getFileNameFromUri(uri: string): string {
    try {
      // 处理文件URI
      if (uri.startsWith('file://')) {
        const path = uri.substring(7);
        const lastSlashIndex = path.lastIndexOf('/');
        return lastSlashIndex !== -1 ? path.substring(lastSlashIndex + 1) : path;
      }
      
      // 处理内容URI
      if (uri.startsWith('content://')) {
        // 从content URI中提取文件名可能需要额外的处理
        // 这里简化实现
        const parts = uri.split('/');
        return parts[parts.length - 1] || 'unknown_file';
      }
      
      // 处理HTTP/HTTPS URI
      if (uri.startsWith('http://') || uri.startsWith('https://')) {
        const url = new URL(uri);
        const pathname = url.pathname;
        const lastSlashIndex = pathname.lastIndexOf('/');
        return lastSlashIndex !== -1 ? pathname.substring(lastSlashIndex + 1) : pathname;
      }
      
      // 处理普通路径
      const lastSlashIndex = uri.lastIndexOf('/');
      const lastBackslashIndex = uri.lastIndexOf('\\');
      const lastSeparatorIndex = Math.max(lastSlashIndex, lastBackslashIndex);
      
      return lastSeparatorIndex !== -1 ? uri.substring(lastSeparatorIndex + 1) : uri;
    } catch (error) {
      console.error(`从URI提取文件名失败: ${error}`);
      return 'unknown_file';
    }
  }

  // 清理文件名中的非法字符
  static sanitizeFileName(fileName: string): string {
    // 移除或替换文件名中的非法字符
    // 在不同操作系统中，非法字符可能有所不同
    const illegalChars = /[\\/:*?"<>|]/g;
    return fileName.replace(illegalChars, '_');
  }

  // 获取媒体质量级别
  static getMediaQuality(
    width: number,
    height: number,
    bitrate: number
  ): 'low' | 'medium' | 'high' | 'ultra' {
    const resolution = width * height;
    
    if (resolution >= 8294400) { // 4K (3840x2160)
      return 'ultra';
    } else if (resolution >= 2073600) { // 1080p (1920x1080)
      return 'high';
    } else if (resolution >= 921600) { // 720p (1280x720)
      return 'medium';
    } else {
      return 'low';
    }
  }
}