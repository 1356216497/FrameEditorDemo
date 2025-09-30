// 帧享剪辑 - Entry模块构建脚本

import { entryTasks } from '@ohos/hvigor-ohos-plugin';

// 导出Entry模块构建任务
export default {
    // 使用Entry模块构建任务
    tasks: entryTasks,
    // 配置构建参数
    configuration: {
        // 应用版本配置
        app: {
            versionName: '1.0.0',
            versionCode: 1,
            minCompatibleVersionCode: 1
        },
        // 构建选项
        buildOption: {
            // 调试模式
            debugMode: true,
            // 启用资源压缩
            enableResourceMinify: false,
            // 启用代码混淆
            enableCodeObfuscation: false
        }
    }
};