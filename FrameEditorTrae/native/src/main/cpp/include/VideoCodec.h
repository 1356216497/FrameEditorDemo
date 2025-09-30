// 帧享剪辑 - 视频编解码头文件

#ifndef VIDEO_CODEC_H
#define VIDEO_CODEC_H

#include <string>
#include <memory>
#include <functional>

// 视频编解码状态枚举
enum class CodecStatus {
    IDLE,
    INITIALIZED,
    RUNNING,
    PAUSED,
    COMPLETED,
    ERROR
};

// 视频编码参数结构体
struct VideoEncodeParams {
    int width;                  // 视频宽度
    int height;                 // 视频高度
    int frameRate;              // 帧率
    int bitRate;                // 比特率 (kbps)
    std::string codecName;      // 编码器名称
    int gopSize;                // GOP大小
    int maxBFrames;             // 最大B帧数量
    int threadCount;            // 编码线程数
};

// 视频解码参数结构体
struct VideoDecodeParams {
    std::string codecName;      // 解码器名称
    int threadCount;            // 解码线程数
    bool enableHardwareAccel;   // 是否启用硬件加速
};

// 视频帧数据结构体
struct VideoFrame {
    unsigned char* data;        // 帧数据
    size_t dataSize;            // 数据大小
    int width;                  // 帧宽度
    int height;                 // 帧高度
    int format;                 // 像素格式
    long timestamp;             // 时间戳 (微秒)
    bool isKeyFrame;            // 是否为关键帧
};

// 视频编解码回调接口
class CodecCallback {
public:
    virtual ~CodecCallback() = default;
    
    // 编码/解码完成回调
    virtual void onCodecComplete() = 0;
    
    // 编码/解码错误回调
    virtual void onCodecError(int errorCode, const std::string& errorMessage) = 0;
    
    // 进度更新回调
    virtual void onProgressUpdate(int progress) = 0;
    
    // 解码帧数据回调
    virtual void onFrameDecoded(const VideoFrame& frame) = 0;
};

// 视频编码器接口
class IVideoEncoder {
public:
    virtual ~IVideoEncoder() = default;
    
    // 初始化编码器
    virtual bool initialize(const VideoEncodeParams& params) = 0;
    
    // 编码一帧数据
    virtual bool encodeFrame(const VideoFrame& frame) = 0;
    
    // 结束编码
    virtual bool finishEncoding() = 0;
    
    // 取消编码
    virtual bool cancel() = 0;
    
    // 获取编码状态
    virtual CodecStatus getStatus() const = 0;
    
    // 设置回调接口
    virtual void setCallback(std::shared_ptr<CodecCallback> callback) = 0;
    
    // 获取编码器支持的参数
    virtual std::vector<std::string> getSupportedCodecs() const = 0;
};

// 视频解码器接口
class IVideoDecoder {
public:
    virtual ~IVideoDecoder() = default;
    
    // 初始化解码器
    virtual bool initialize(const VideoDecodeParams& params) = 0;
    
    // 解码一帧数据
    virtual bool decodeFrame(const unsigned char* data, size_t dataSize, long timestamp) = 0;
    
    // 结束解码
    virtual bool finishDecoding() = 0;
    
    // 取消解码
    virtual bool cancel() = 0;
    
    // 获取解码状态
    virtual CodecStatus getStatus() const = 0;
    
    // 设置回调接口
    virtual void setCallback(std::shared_ptr<CodecCallback> callback) = 0;
    
    // 获取解码器支持的参数
    virtual std::vector<std::string> getSupportedCodecs() const = 0;
};

// 视频处理工具类
class VideoUtils {
public:
    // 转换像素格式
    static bool convertPixelFormat(const VideoFrame& srcFrame, VideoFrame& dstFrame, int dstFormat);
    
    // 缩放视频帧
    static bool resizeFrame(const VideoFrame& srcFrame, VideoFrame& dstFrame, int dstWidth, int dstHeight);
    
    // 旋转视频帧
    static bool rotateFrame(const VideoFrame& srcFrame, VideoFrame& dstFrame, int rotation);
    
    // 提取视频帧
    static bool extractFrame(const std::string& videoPath, long timestamp, VideoFrame& frame);
    
    // 获取视频信息
    static bool getVideoInfo(const std::string& videoPath, int& width, int& height, float& frameRate, float& duration);
};

// 创建编码器实例
std::shared_ptr<IVideoEncoder> createVideoEncoder();

// 创建解码器实例
std::shared_ptr<IVideoDecoder> createVideoDecoder();

#endif // VIDEO_CODEC_H