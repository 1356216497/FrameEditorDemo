# 帧享剪辑 - 原生模块CMake构建脚本

cmake_minimum_required(VERSION 3.14)

# 设置项目名称
project(native_codec)

# 设置C++标准
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 引入鸿蒙原生API
include_directories(${OHOS_SDK_HOME}/native/sdk/include)

# 查找FFmpeg库（如果项目中使用了FFmpeg）
# find_package(FFmpeg REQUIRED)
# include_directories(${FFMPEG_INCLUDE_DIRS})

# 添加源文件
file(GLOB_RECURSE NATIVE_SOURCES "src/main/cpp/*.cpp" "src/main/cpp/*.c")

# 创建共享库
add_library(${CMAKE_PROJECT_NAME} SHARED ${NATIVE_SOURCES})

# 链接依赖库
# target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE ${FFMPEG_LIBRARIES})

# 设置库输出路径
set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES
    LIBRARY_OUTPUT_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/libs
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/libs
    PREFIX "lib"
    SUFFIX ".so"
)

# 安装库到指定目录
install(TARGETS ${CMAKE_PROJECT_NAME}
    LIBRARY DESTINATION ${CMAKE_CURRENT_SOURCE_DIR}/libs
    RUNTIME DESTINATION ${CMAKE_CURRENT_SOURCE_DIR}/libs
)

# 生成导出头文件（如果需要）
# generate_export_header(${CMAKE_PROJECT_NAME})