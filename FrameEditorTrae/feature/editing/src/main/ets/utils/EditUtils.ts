import { fileio } from '@ohos.fileio';
import { BusinessError } from '@ohos.base';

// 帧享剪辑 - 编辑工具类
export class EditUtils {
  // 格式化时间（秒 -> MM:SS:FF）
  static formatTime(seconds: number, frameRate: number = 30): string {
    const totalFrames = Math.floor(seconds * frameRate);
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = Math.floor(seconds % 60);
    const frames = totalFrames % frameRate;
    
    return `${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}:${frames.toString().padStart(2, '0')}`;
  }

  // 将时间格式（MM:SS:FF）转换为秒
  static parseTime(timeStr: string, frameRate: number = 30): number {
    const parts = timeStr.split(':');
    if (parts.length !== 3) {
      throw new Error('时间格式错误，应为MM:SS:FF');
    }
    
    const minutes = parseInt(parts[0], 10);
    const seconds = parseInt(parts[1], 10);
    const frames = parseInt(parts[2], 10);
    
    return minutes * 60 + seconds + frames / frameRate;
  }

  // 获取文件大小（字节 -> 可读格式）
  static getReadableFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';
    
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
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

  // 创建目录（递归）
  static async createDirectory(dirPath: string): Promise<boolean> {
    try {
      // 检查目录是否已存在
      if (await this.fileExists(dirPath)) {
        return true;
      }
      
      // 创建目录
      await fileio.mkdir(dirPath, 0o755);
      return true;
    } catch (error) {
      console.error(`创建目录失败: ${dirPath}`, error);
      return false;
    }
  }

  // 生成唯一ID
  static generateUniqueId(): string {
    return Date.now().toString(36) + Math.random().toString(36).substr(2);
  }

  // 限制数值在指定范围内
  static clamp(value: number, min: number, max: number): number {
    return Math.min(Math.max(value, min), max);
  }

  // 防抖函数
  static debounce<T extends (...args: any[]) => any>(
    func: T,
    delay: number
  ): (...args: Parameters<T>) => void {
    let timeoutId: NodeJS.Timeout | null = null;
    
    return function (...args: Parameters<T>) {
      if (timeoutId) {
        clearTimeout(timeoutId);
      }
      
      timeoutId = setTimeout(() => {
        func(...args);
      }, delay);
    };
  }

  // 节流函数
  static throttle<T extends (...args: any[]) => any>(
    func: T,
    delay: number
  ): (...args: Parameters<T>) => void {
    let lastCall = 0;
    
    return function (...args: Parameters<T>) {
      const now = Date.now();
      if (now - lastCall >= delay) {
        lastCall = now;
        func(...args);
      }
    };
  }

  // 深拷贝对象
  static deepClone<T>(obj: T): T {
    if (obj === null || typeof obj !== 'object') {
      return obj;
    }
    
    if (obj instanceof Date) {
      return new Date(obj.getTime()) as unknown as T;
    }
    
    if (obj instanceof Array) {
      return obj.map(item => this.deepClone(item)) as unknown as T;
    }
    
    if (typeof obj === 'object') {
      const clonedObj: Record<string, any> = {};
      
      for (const key in obj) {
        if (obj.hasOwnProperty(key)) {
          clonedObj[key] = this.deepClone(obj[key]);
        }
      }
      
      return clonedObj as T;
    }
    
    return obj;
  }

  // 计算两点之间的距离
  static calculateDistance(
    x1: number, y1: number,
    x2: number, y2: number
  ): number {
    return Math.sqrt(Math.pow(x2 - x1, 2) + Math.pow(y2 - y1, 2));
  }

  // 角度转换（弧度 -> 角度）
  static radiansToDegrees(radians: number): number {
    return radians * (180 / Math.PI);
  }

  // 角度转换（角度 -> 弧度）
  static degreesToRadians(degrees: number): number {
    return degrees * (Math.PI / 180);
  }

  // 格式化文件路径（处理鸿蒙系统中的路径分隔符）
  static formatFilePath(path: string): string {
    // 确保使用系统正确的路径分隔符
    return path.replace(/[\\/]/g, '\\');
  }

  // 获取文件扩展名
  static getFileExtension(fileName: string): string {
    const lastDotIndex = fileName.lastIndexOf('.');
    if (lastDotIndex === -1) {
      return '';
    }
    return fileName.substring(lastDotIndex + 1).toLowerCase();
  }

  // 检查是否为视频文件
  static isVideoFile(fileName: string): boolean {
    const videoExtensions = ['mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 'webm'];
    const extension = this.getFileExtension(fileName);
    return videoExtensions.includes(extension);
  }

  // 检查是否为图片文件
  static isImageFile(fileName: string): boolean {
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    const extension = this.getFileExtension(fileName);
    return imageExtensions.includes(extension);
  }

  // 检查是否为音频文件
  static isAudioFile(fileName: string): boolean {
    const audioExtensions = ['mp3', 'wav', 'ogg', 'flac', 'aac', 'm4a'];
    const extension = this.getFileExtension(fileName);
    return audioExtensions.includes(extension);
  }
}