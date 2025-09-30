// 帧享剪辑 - NAPI封装主文件

#include <node_api.h>
#include <string>
#include <vector>
#include "include/VideoCodec.h"

// NAPI回调函数定义
#define NAPI_CALL(env, call)                                                                     \
  do {                                                                                           
    napi_status status = (call);                                                                 
    if (status != napi_ok) {                                                                     
      const napi_extended_error_info* error_info = NULL;                                         
      napi_get_last_error_info((env), &error_info);                                              
      const char* err_message = error_info->error_message != NULL ? error_info->error_message : "unknown error"; 
      napi_throw_error((env), NULL, err_message);                                                
      return NULL;                                                                               
    }                                                                                            
  } while(0)

// 编码器对象包装器
struct EncoderWrapper {
  std::shared_ptr<IVideoEncoder> encoder;
  std::shared_ptr<CodecCallback> callback;
  napi_ref jsCallbackRef;
};

// 解码器对象包装器
struct DecoderWrapper {
  std::shared_ptr<IVideoDecoder> decoder;
  std::shared_ptr<CodecCallback> callback;
  napi_ref jsCallbackRef;
};

// JavaScript回调封装
class JSCallback : public CodecCallback {
private:
  napi_env env;
  napi_ref callbackRef;
  
public:
  JSCallback(napi_env env, napi_ref callbackRef) : env(env), callbackRef(callbackRef) {}
  
  ~JSCallback() override {
    if (callbackRef != nullptr) {
      napi_delete_reference(env, callbackRef);
    }
  }
  
  void onCodecComplete() override {
    napi_value callback, undefined;
    NAPI_CALL(env, napi_get_reference_value(env, callbackRef, &callback));
    NAPI_CALL(env, napi_get_undefined(env, &undefined));
    
    napi_value args[1];
    NAPI_CALL(env, napi_create_object(env, &args[0]));
    
    napi_value eventName;
    NAPI_CALL(env, napi_create_string_utf8(env, "complete", NAPI_AUTO_LENGTH, &eventName));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "event", eventName));
    
    NAPI_CALL(env, napi_call_function(env, undefined, callback, 1, args, NULL));
  }
  
  void onCodecError(int errorCode, const std::string& errorMessage) override {
    napi_value callback, undefined;
    NAPI_CALL(env, napi_get_reference_value(env, callbackRef, &callback));
    NAPI_CALL(env, napi_get_undefined(env, &undefined));
    
    napi_value args[1];
    NAPI_CALL(env, napi_create_object(env, &args[0]));
    
    napi_value eventName;
    NAPI_CALL(env, napi_create_string_utf8(env, "error", NAPI_AUTO_LENGTH, &eventName));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "event", eventName));
    
    napi_value code;
    NAPI_CALL(env, napi_create_int32(env, errorCode, &code));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "code", code));
    
    napi_value message;
    NAPI_CALL(env, napi_create_string_utf8(env, errorMessage.c_str(), NAPI_AUTO_LENGTH, &message));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "message", message));
    
    NAPI_CALL(env, napi_call_function(env, undefined, callback, 1, args, NULL));
  }
  
  void onProgressUpdate(int progress) override {
    napi_value callback, undefined;
    NAPI_CALL(env, napi_get_reference_value(env, callbackRef, &callback));
    NAPI_CALL(env, napi_get_undefined(env, &undefined));
    
    napi_value args[1];
    NAPI_CALL(env, napi_create_object(env, &args[0]));
    
    napi_value eventName;
    NAPI_CALL(env, napi_create_string_utf8(env, "progress", NAPI_AUTO_LENGTH, &eventName));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "event", eventName));
    
    napi_value progressValue;
    NAPI_CALL(env, napi_create_int32(env, progress, &progressValue));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "value", progressValue));
    
    NAPI_CALL(env, napi_call_function(env, undefined, callback, 1, args, NULL));
  }
  
  void onFrameDecoded(const VideoFrame& frame) override {
    napi_value callback, undefined;
    NAPI_CALL(env, napi_get_reference_value(env, callbackRef, &callback));
    NAPI_CALL(env, napi_get_undefined(env, &undefined));
    
    napi_value args[1];
    NAPI_CALL(env, napi_create_object(env, &args[0]));
    
    napi_value eventName;
    NAPI_CALL(env, napi_create_string_utf8(env, "frameDecoded", NAPI_AUTO_LENGTH, &eventName));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "event", eventName));
    
    // 填充帧数据信息
    napi_value width, height, format, timestamp, isKeyFrame;
    NAPI_CALL(env, napi_create_int32(env, frame.width, &width));
    NAPI_CALL(env, napi_create_int32(env, frame.height, &height));
    NAPI_CALL(env, napi_create_int32(env, frame.format, &format));
    NAPI_CALL(env, napi_create_int64(env, frame.timestamp, &timestamp));
    NAPI_CALL(env, napi_get_boolean(env, frame.isKeyFrame, &isKeyFrame));
    
    NAPI_CALL(env, napi_set_named_property(env, args[0], "width", width));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "height", height));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "format", format));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "timestamp", timestamp));
    NAPI_CALL(env, napi_set_named_property(env, args[0], "isKeyFrame", isKeyFrame));
    
    // 注意：帧数据本身不直接传递给JavaScript，避免内存问题
    // 实际项目中可能需要使用共享内存或其他机制
    
    NAPI_CALL(env, napi_call_function(env, undefined, callback, 1, args, NULL));
  }
};

// 创建编码器实例
static napi_value CreateEncoder(napi_env env, napi_callback_info info) {
  napi_value result;
  NAPI_CALL(env, napi_create_object(env, &result));
  
  EncoderWrapper* wrapper = new EncoderWrapper();
  wrapper->encoder = createVideoEncoder();
  wrapper->callback = nullptr;
  wrapper->jsCallbackRef = nullptr;
  
  // 设置包装器作为对象的私有数据
  NAPI_CALL(env, napi_wrap(env, result, wrapper, 
    [](napi_env env, void* data, void* hint) {
      EncoderWrapper* wrapper = static_cast<EncoderWrapper*>(data);
      delete wrapper;
    }, nullptr, NULL));
  
  return result;
}

// 创建解码器实例
static napi_value CreateDecoder(napi_env env, napi_callback_info info) {
  napi_value result;
  NAPI_CALL(env, napi_create_object(env, &result));
  
  DecoderWrapper* wrapper = new DecoderWrapper();
  wrapper->decoder = createVideoDecoder();
  wrapper->callback = nullptr;
  wrapper->jsCallbackRef = nullptr;
  
  // 设置包装器作为对象的私有数据
  NAPI_CALL(env, napi_wrap(env, result, wrapper, 
    [](napi_env env, void* data, void* hint) {
      DecoderWrapper* wrapper = static_cast<DecoderWrapper*>(data);
      delete wrapper;
    }, nullptr, NULL));
  
  return result;
}

// 编码器初始化
static napi_value EncoderInitialize(napi_env env, napi_callback_info info) {
  size_t argc = 2;
  napi_value args[2];
  napi_value thisArg;
  
  NAPI_CALL(env, napi_get_cb_info(env, info, &argc, args, &thisArg, NULL));
  
  // 获取编码器包装器
  EncoderWrapper* wrapper;
  NAPI_CALL(env, napi_unwrap(env, thisArg, reinterpret_cast<void**>(&wrapper)));
  
  // 解析参数
  VideoEncodeParams params = {0};
  
  // 从第一个参数（对象）中读取属性
  napi_value widthValue, heightValue, frameRateValue, bitRateValue, 
             codecNameValue, gopSizeValue, maxBFramesValue, threadCountValue;
  
  NAPI_CALL(env, napi_get_named_property(env, args[0], "width", &widthValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "height", &heightValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "frameRate", &frameRateValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "bitRate", &bitRateValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "codecName", &codecNameValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "gopSize", &gopSizeValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "maxBFrames", &maxBFramesValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "threadCount", &threadCountValue));
  
  // 转换参数类型
  NAPI_CALL(env, napi_get_value_int32(env, widthValue, &params.width));
  NAPI_CALL(env, napi_get_value_int32(env, heightValue, &params.height));
  NAPI_CALL(env, napi_get_value_int32(env, frameRateValue, &params.frameRate));
  NAPI_CALL(env, napi_get_value_int32(env, bitRateValue, &params.bitRate));
  
  // 获取codecName字符串
  size_t codecNameLength;
  NAPI_CALL(env, napi_get_value_string_utf8(env, codecNameValue, nullptr, 0, &codecNameLength));
  
  char* codecNameBuffer = new char[codecNameLength + 1];
  NAPI_CALL(env, napi_get_value_string_utf8(env, codecNameValue, codecNameBuffer, codecNameLength + 1, &codecNameLength));
  params.codecName = std::string(codecNameBuffer);
  delete[] codecNameBuffer;
  
  NAPI_CALL(env, napi_get_value_int32(env, gopSizeValue, &params.gopSize));
  NAPI_CALL(env, napi_get_value_int32(env, maxBFramesValue, &params.maxBFrames));
  NAPI_CALL(env, napi_get_value_int32(env, threadCountValue, &params.threadCount));
  
  // 设置回调（如果提供）
  if (argc >= 2 && args[1] != nullptr) {
    napi_create_reference(env, args[1], 1, &wrapper->jsCallbackRef);
    wrapper->callback = std::make_shared<JSCallback>(env, wrapper->jsCallbackRef);
    wrapper->encoder->setCallback(wrapper->callback);
  }
  
  // 初始化编码器
  bool success = wrapper->encoder->initialize(params);
  
  napi_value result;
  NAPI_CALL(env, napi_get_boolean(env, success, &result));
  
  return result;
}

// 解码器初始化
static napi_value DecoderInitialize(napi_env env, napi_callback_info info) {
  size_t argc = 2;
  napi_value args[2];
  napi_value thisArg;
  
  NAPI_CALL(env, napi_get_cb_info(env, info, &argc, args, &thisArg, NULL));
  
  // 获取解码器包装器
  DecoderWrapper* wrapper;
  NAPI_CALL(env, napi_unwrap(env, thisArg, reinterpret_cast<void**>(&wrapper)));
  
  // 解析参数
  VideoDecodeParams params = {};
  
  // 从第一个参数（对象）中读取属性
  napi_value codecNameValue, threadCountValue, enableHardwareAccelValue;
  
  NAPI_CALL(env, napi_get_named_property(env, args[0], "codecName", &codecNameValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "threadCount", &threadCountValue));
  NAPI_CALL(env, napi_get_named_property(env, args[0], "enableHardwareAccel", &enableHardwareAccelValue));
  
  // 转换参数类型
  // 获取codecName字符串
  size_t codecNameLength;
  NAPI_CALL(env, napi_get_value_string_utf8(env, codecNameValue, nullptr, 0, &codecNameLength));
  
  char* codecNameBuffer = new char[codecNameLength + 1];
  NAPI_CALL(env, napi_get_value_string_utf8(env, codecNameValue, codecNameBuffer, codecNameLength + 1, &codecNameLength));
  params.codecName = std::string(codecNameBuffer);
  delete[] codecNameBuffer;
  
  NAPI_CALL(env, napi_get_value_int32(env, threadCountValue, &params.threadCount));
  NAPI_CALL(env, napi_get_value_bool(env, enableHardwareAccelValue, &params.enableHardwareAccel));
  
  // 设置回调（如果提供）
  if (argc >= 2 && args[1] != nullptr) {
    napi_create_reference(env, args[1], 1, &wrapper->jsCallbackRef);
    wrapper->callback = std::make_shared<JSCallback>(env, wrapper->jsCallbackRef);
    wrapper->decoder->setCallback(wrapper->callback);
  }
  
  // 初始化解码器
  bool success = wrapper->decoder->initialize(params);
  
  napi_value result;
  NAPI_CALL(env, napi_get_boolean(env, success, &result));
  
  return result;
}

// 获取视频信息
static napi_value GetVideoInfo(napi_env env, napi_callback_info info) {
  size_t argc = 1;
  napi_value args[1];
  
  NAPI_CALL(env, napi_get_cb_info(env, info, &argc, args, NULL, NULL));
  
  // 获取视频路径
  size_t pathLength;
  NAPI_CALL(env, napi_get_value_string_utf8(env, args[0], nullptr, 0, &pathLength));
  
  char* pathBuffer = new char[pathLength + 1];
  NAPI_CALL(env, napi_get_value_string_utf8(env, args[0], pathBuffer, pathLength + 1, &pathLength));
  std::string videoPath(pathBuffer);
  delete[] pathBuffer;
  
  // 调用视频工具获取信息
  int width, height;
  float frameRate, duration;
  bool success = VideoUtils::getVideoInfo(videoPath, width, height, frameRate, duration);
  
  // 创建结果对象
  napi_value result;
  NAPI_CALL(env, napi_create_object(env, &result));
  
  // 设置属性
  napi_value successValue, widthValue, heightValue, frameRateValue, durationValue;
  
  NAPI_CALL(env, napi_get_boolean(env, success, &successValue));
  NAPI_CALL(env, napi_set_named_property(env, result, "success", successValue));
  
  if (success) {
    NAPI_CALL(env, napi_create_int32(env, width, &widthValue));
    NAPI_CALL(env, napi_create_int32(env, height, &heightValue));
    NAPI_CALL(env, napi_create_double(env, frameRate, &frameRateValue));
    NAPI_CALL(env, napi_create_double(env, duration, &durationValue));
    
    NAPI_CALL(env, napi_set_named_property(env, result, "width", widthValue));
    NAPI_CALL(env, napi_set_named_property(env, result, "height", heightValue));
    NAPI_CALL(env, napi_set_named_property(env, result, "frameRate", frameRateValue));
    NAPI_CALL(env, napi_set_named_property(env, result, "duration", durationValue));
  }
  
  return result;
}

// 初始化模块
static napi_value Init(napi_env env, napi_value exports) {
  // 定义模块方法
  napi_property_descriptor desc[] = {
    {
      "createEncoder",
      nullptr,
      CreateEncoder,
      nullptr,
      nullptr,
      nullptr,
      napi_default,
      nullptr
    },
    {
      "createDecoder",
      nullptr,
      CreateDecoder,
      nullptr,
      nullptr,
      nullptr,
      napi_default,
      nullptr
    },
    {
      "getVideoInfo",
      nullptr,
      GetVideoInfo,
      nullptr,
      nullptr,
      nullptr,
      napi_default,
      nullptr
    }
  };
  
  // 定义编码器方法
  napi_value encoderPrototype;
  NAPI_CALL(env, napi_create_object(env, &encoderPrototype));
  
  napi_property_descriptor encoderDesc[] = {
    {
      "initialize",
      nullptr,
      EncoderInitialize,
      nullptr,
      nullptr,
      nullptr,
      napi_default,
      nullptr
    }
  };
  
  NAPI_CALL(env, napi_define_properties(env, encoderPrototype, sizeof(encoderDesc) / sizeof(encoderDesc[0]), encoderDesc));
  
  // 定义解码器方法
  napi_value decoderPrototype;
  NAPI_CALL(env, napi_create_object(env, &decoderPrototype));
  
  napi_property_descriptor decoderDesc[] = {
    {
      "initialize",
      nullptr,
      DecoderInitialize,
      nullptr,
      nullptr,
      nullptr,
      napi_default,
      nullptr
    }
  };
  
  NAPI_CALL(env, napi_define_properties(env, decoderPrototype, sizeof(decoderDesc) / sizeof(decoderDesc[0]), decoderDesc));
  
  // 设置模块属性
  NAPI_CALL(env, napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc));
  
  // 将原型对象也导出，方便JavaScript使用
  NAPI_CALL(env, napi_set_named_property(env, exports, "encoderPrototype", encoderPrototype));
  NAPI_CALL(env, napi_set_named_property(env, exports, "decoderPrototype", decoderPrototype));
  
  return exports;
}

// 模块注册
NAPI_MODULE(native_codec, Init)