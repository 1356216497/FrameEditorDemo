import { AppTasks } from '@ohos/hvigor';
import { appTasks } from './build-profile.json5';

// 定义应用构建任务
const tasks = new AppTasks(appTasks);

// 导出构建任务
export default tasks;

// 自定义构建任务
export const customTasks = {
  // 清理构建缓存
  cleanCache: async function() {
    console.log('Cleaning build cache...');
    // 实现清理缓存的逻辑
  },
  
  // 构建并打包应用
  buildAndPackage: async function() {
    await tasks.build();
    console.log('Building and packaging application...');
    // 实现构建并打包的逻辑
  }
};