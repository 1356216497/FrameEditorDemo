// 帧享剪辑 - 应用构建脚本

import { appTasks } from '@ohos/hvigor-ohos-plugin';

// 导出应用构建任务
export default {
    // 使用应用构建任务
    tasks: appTasks,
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
            // 混淆配置
            shrinkRsrc: false,
            // 优化配置
            optimize: false,
            // 生成映射文件
            generateMappingFile: true,
            // 输出日志级别
            logLevel: 'info'
        },
        // 编译配置
        compileOption: {
            // ECMAScript版本
            ecmaVersion: 'ES6',
            // 启用严格模式
            strictMode: true,
            // 启用类型检查
            enableTypeCheck: true,
            // 禁用装饰器元数据
            disableDecoratorMetadata: false,
            // 生成源代码映射
            sourceMap: true
        },
        // 签名配置
        signingConfig: {
            // 签名证书配置
            material: {
                // 证书路径
                certpath: '../AppScope/resources/rawfile/cert.p12',
                // 证书别名
                keyAlias: 'debug',
                // 证书密码
                storePassword: '123456',
                // 密钥密码
                keyPassword: '123456'
            },
            // 签名类型
            type: 'debug'
        },
        // 资源配置
        resourceOption: {
            // 启用资源压缩
            compressResources: false,
            // 启用资源混淆
            obfuscateResources: false,
            // 资源优化级别
            optimizationLevel: 'none'
        },
        // 依赖配置
        dependency: {
            // 依赖解析策略
            resolveStrategy: 'latest',
            // 传递依赖
            transitive: true
        },
        // 输出配置
        outputOption: {
            // 输出路径
            outputPath: '../build/outputs',
            // 构建输出文件名格式
            outputFileNameFormat: 'app-${versionName}-${buildType}',
            // 生成安装包类型
            packageType: 'hap'
        },
        // 构建缓存配置
        cacheOption: {
            // 启用构建缓存
            enableBuildCache: true,
            // 缓存路径
            cachePath: '../build/cache',
            // 缓存有效期（小时）
            cacheValidityPeriod: 72
        },
        // 并行构建配置
        parallelBuildOption: {
            // 启用并行构建
            enableParallelBuild: true,
            // 最大并行任务数
            maxParallelTasks: 4
        },
        // 预编译配置
        precompileOption: {
            // 启用预编译
            enablePrecompile: true,
            // 预编译缓存路径
            precompileCachePath: '../build/precompile'
        }
    }
};