# 帧享剪辑

帧享剪辑是一款基于鸿蒙系统开发的专业级视频编辑应用，提供强大的视频编辑、特效添加、音视频混合等功能。

## 功能特性

- **视频编辑**：裁剪、分割、合并视频片段
- **特效添加**：丰富的滤镜、转场效果
- **音频处理**：背景音乐添加、音量调节、配音
- **文本字幕**：添加文本、字幕、标题
- **高级功能**：关键帧动画、调色、变速
- **导出分享**：多种分辨率、格式导出选项

## 项目结构

```
├── app/                   # 应用主模块
│   ├── src/main/ets/      # ETS源代码
│   │   ├── components/    # UI组件
│   │   ├── pages/         # 页面
│   │   ├── App.ets        # 应用入口
│   │   └── EntryAbility.ts # 入口能力
│   ├── package.json       # 模块配置
│   └── hvigorfile.ts      # 构建脚本
├── feature/               # 特性模块
│   ├── editing/           # 编辑功能模块
│   ├── export/            # 导出功能模块
│   └── media/             # 媒体处理模块
├── native/                # 原生模块
│   ├── src/main/cpp/      # C++源代码
│   ├── CMakeLists.txt     # CMake构建配置
│   └── package.json       # 原生模块配置
├── build-profile.json5    # 应用构建配置
├── hvigorfile.ts          # 项目构建脚本
└── package.json           # 项目依赖配置
```

## 技术栈

- **鸿蒙系统**：HarmonyOS
- **开发语言**：TypeScript, C++
- **UI框架**：ArkUI
- **媒体处理**：自研原生编解码模块

## 快速开始

### 环境准备

1. 安装鸿蒙开发环境 DevEco Studio
2. 配置HarmonyOS SDK
3. 准备开发证书

### 构建项目

```bash
# 安装依赖
npm install

# 构建项目
npm run build

# 调试构建
npm run build:debug

# 发布构建
npm run build:release

# 清理构建
npm run clean
```

### 运行项目

使用DevEco Studio将应用部署到设备或模拟器上运行。

## 开发指南

### 模块开发

1. **应用主模块(app)**：处理UI交互和页面逻辑
2. **编辑模块(feature/editing)**：实现视频编辑核心功能
3. **导出模块(feature/export)**：处理视频渲染和导出
4. **媒体模块(feature/media)**：管理媒体资源
5. **原生模块(native)**：提供高性能的音视频处理

### 代码规范

- 遵循TypeScript/JavaScript编码规范
- 使用ES6+语法
- 采用组件化、模块化开发方式
- 添加必要的注释和文档

## 权限说明

应用需要以下权限：

- 读取媒体文件权限
- 写入媒体文件权限
- 相机权限（用于拍摄）
- 麦克风权限（用于录音）
- 存储管理权限（用于管理存储空间）

## 注意事项

- 编辑大型视频文件时可能需要较大的内存
- 导出高清视频可能需要较长时间
- 请确保设备有足够的存储空间

## 版权信息

© 2023 帧享剪辑团队. All Rights Reserved.