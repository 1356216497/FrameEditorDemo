// 帧享剪辑 - 视频工具类实现

#include "include/VideoCodec.h"
#include <iostream>
#include <string>
#include <filesystem>
#include <cmath>

namespace fs = std::filesystem;

// VideoUtils类实现
bool VideoUtils::getVideoInfo(const std::string& videoPath, int& width, int& height, 
                             float& frameRate, float& duration) {
    try {
        // 检查文件是否存在
        if (!fs::exists(videoPath)) {
            std::cerr << "Video file does not exist: " << videoPath << std::endl;
            return false;
        }
        
        // 检查文件大小是否合理
        uintmax_t fileSize = fs::file_size(videoPath);
        if (fileSize < 1024) { // 文件太小，可能不是有效的视频文件
            std::cerr << "Video file is too small: " << fileSize << " bytes" << std::endl;
            return false;
        }
        
        // 模拟获取视频信息
        // 实际项目中这里应该使用FFmpeg或其他库来解析视频文件头信息
        std::cout << "Getting video info for file: " << videoPath << std::endl;
        
        // 这里返回一些示例值
        // 在实际实现中，应该使用专业的视频处理库来获取真实的视频信息
        width = 1920; // 示例宽度
        height = 1080; // 示例高度
        frameRate = 30.0f; // 示例帧率
        duration = 60.0f; // 示例时长（秒）
        
        return true;
    } catch (const std::exception& e) {
        std::cerr << "Failed to get video info: " << e.what() << std::endl;
        return false;
    }
}

bool VideoUtils::isValidVideoFile(const std::string& filePath) {
    try {
        // 检查文件是否存在
        if (!fs::exists(filePath)) {
            return false;
        }
        
        // 检查文件是否是常规文件（非目录）
        if (!fs::is_regular_file(filePath)) {
            return false;
        }
        
        // 获取文件扩展名
        std::string extension = fs::path(filePath).extension().string();
        
        // 将扩展名转换为小写
        for (char& c : extension) {
            c = std::tolower(c);
        }
        
        // 检查是否是支持的视频格式
        const std::vector<std::string> supportedExtensions = {
            ".mp4", ".mov", ".avi", ".mkv", ".wmv", ".flv", 
            ".webm", ".m4v", ".mpeg", ".mpg"
        };
        
        for (const auto& ext : supportedExtensions) {
            if (extension == ext) {
                return true;
            }
        }
        
        return false;
    } catch (const std::exception& e) {
        std::cerr << "Error checking video file validity: " << e.what() << std::endl;
        return false;
    }
}

std::string VideoUtils::formatDuration(float seconds) {
    int totalSeconds = static_cast<int>(seconds);
    int hours = totalSeconds / 3600;
    int minutes = (totalSeconds % 3600) / 60;
    int remainingSeconds = totalSeconds % 60;
    
    if (hours > 0) {
        // 带小时的格式
        char buffer[12];
        std::snprintf(buffer, sizeof(buffer), "%02d:%02d:%02d", hours, minutes, remainingSeconds);
        return std::string(buffer);
    } else {
        // 不带小时的格式
        char buffer[8];
        std::snprintf(buffer, sizeof(buffer), "%02d:%02d", minutes, remainingSeconds);
        return std::string(buffer);
    }
}

std::string VideoUtils::formatFileSize(uintmax_t bytes) {
    const char* units[] = {"B", "KB", "MB", "GB", "TB"};
    int unitIndex = 0;
    double size = static_cast<double>(bytes);
    
    while (size >= 1024 && unitIndex < 4) {
        size /= 1024;
        unitIndex++;
    }
    
    char buffer[32];
    std::snprintf(buffer, sizeof(buffer), "%.2f %s", size, units[unitIndex]);
    return std::string(buffer);
}

bool VideoUtils::calculateAspectRatio(int width, int height, float& ratio) {
    if (height <= 0) {
        return false;
    }
    
    // 计算宽高比
    ratio = static_cast<float>(width) / static_cast<float>(height);
    
    // 常见宽高比列表，用于规范化
    const std::vector<float> commonRatios = {
        1.333f, // 4:3
        1.666f, // 5:3
        1.777f, // 16:9
        1.850f, // 1.85:1
        2.350f, // 2.35:1
        2.390f  // 2.39:1
    };
    
    // 检查是否接近常见宽高比
    const float tolerance = 0.02f; // 2% 的容差
    for (float commonRatio : commonRatios) {
        if (std::abs(ratio - commonRatio) < tolerance) {
            ratio = commonRatio;
            break;
        }
    }
    
    return true;
}

bool VideoUtils::resizeDimensions(int originalWidth, int originalHeight, 
                                 int targetWidth, int targetHeight, 
                                 int& outWidth, int& outHeight) {
    if (originalWidth <= 0 || originalHeight <= 0 || targetWidth <= 0 || targetHeight <= 0) {
        return false;
    }
    
    // 计算宽高比
    float originalRatio = static_cast<float>(originalWidth) / static_cast<float>(originalHeight);
    float targetRatio = static_cast<float>(targetWidth) / static_cast<float>(targetHeight);
    
    // 根据宽高比决定如何调整大小
    if (originalRatio > targetRatio) {
        // 以宽度为基准调整
        outWidth = targetWidth;
        outHeight = static_cast<int>(targetWidth / originalRatio);
    } else {
        // 以高度为基准调整
        outHeight = targetHeight;
        outWidth = static_cast<int>(targetHeight * originalRatio);
    }
    
    return true;
}

std::vector<std::string> VideoUtils::getSupportedCodecs() {
    // 返回支持的编码器/解码器列表
    // 实际项目中应该根据底层库的能力动态获取
    return {
        "h264", "hevc", "vp9", "av1", 
        "mpeg4", "wmv3", "vc1", "vp8"
    };
}

std::string VideoUtils::getCodecDisplayName(const std::string& codecName) {
    // 映射内部编解码名称到显示名称
    std::map<std::string, std::string> codecDisplayNames = {
        {"h264", "H.264 / AVC"},
        {"hevc", "H.265 / HEVC"},
        {"vp9", "VP9"},
        {"av1", "AV1"},
        {"mpeg4", "MPEG-4"},
        {"wmv3", "Windows Media Video 9"},
        {"vc1", "VC-1"},
        {"vp8", "VP8"}
    };
    
    auto it = codecDisplayNames.find(codecName);
    if (it != codecDisplayNames.end()) {
        return it->second;
    }
    
    // 如果未找到映射，返回原始名称
    return codecName;
}