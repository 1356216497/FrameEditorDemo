// 帧享剪辑 - 设置页面

import hilog from '@ohos.hilog';
import router from '@ohos.router';
import preferences from '@ohos.data.preferences';
import { ExportUtils } from '../../../../feature/export/src/main/ets/utils/ExportUtils';

const TAG = 'SettingsPage';
const DOMAIN = 0xD001100;
const PREFERENCES_NAME = 'editor_settings';

@Entry
@Component
export default class SettingsPage {
    // 状态变量
    @State themeMode: string = 'light';
    @State exportQuality: string = 'high';
    @State enableAutoSave: boolean = true;
    @State autoSaveInterval: number = 30;
    @State clearCacheConfirm: boolean = false;
    @State cacheSize: string = '0 MB';
    
    // 首选项实例
    private preferences: preferences.Preferences = null;
    
    // 页面生命周期 - 页面显示时调用
    async onPageShow() {
        hilog.info(DOMAIN, TAG, '%{public}s', 'Page onPageShow');
        
        // 初始化首选项
        await this.initPreferences();
        
        // 加载设置
        await this.loadSettings();
        
        // 计算缓存大小
        await this.calculateCacheSize();
    }
    
    // 初始化首选项
    private async initPreferences() {
        try {
            this.preferences = await preferences.getPreferences(this.context, PREFERENCES_NAME);
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to initialize preferences: ${JSON.stringify(error)}`);
        }
    }
    
    // 加载设置
    private async loadSettings() {
        try {
            if (!this.preferences) return;
            
            // 加载主题模式
            this.themeMode = await this.preferences.get('themeMode', 'light') as string;
            
            // 加载导出质量
            this.exportQuality = await this.preferences.get('exportQuality', 'high') as string;
            
            // 加载自动保存设置
            this.enableAutoSave = await this.preferences.get('enableAutoSave', true) as boolean;
            this.autoSaveInterval = await this.preferences.get('autoSaveInterval', 30) as number;
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to load settings: ${JSON.stringify(error)}`);
        }
    }
    
    // 保存设置
    private async saveSettings() {
        try {
            if (!this.preferences) return;
            
            // 保存主题模式
            await this.preferences.put('themeMode', this.themeMode);
            
            // 保存导出质量
            await this.preferences.put('exportQuality', this.exportQuality);
            
            // 保存自动保存设置
            await this.preferences.put('enableAutoSave', this.enableAutoSave);
            await this.preferences.put('autoSaveInterval', this.autoSaveInterval);
            
            // 提交更改
            await this.preferences.flush();
            
            // 显示保存成功提示
            this.showToast('设置已保存');
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to save settings: ${JSON.stringify(error)}`);
            this.showToast('保存失败');
        }
    }
    
    // 计算缓存大小
    private async calculateCacheSize() {
        try {
            // 获取缓存目录
            const cacheDir = this.context.cacheDir;
            
            // 计算缓存大小
            const size = await ExportUtils.calculateDirectorySize(cacheDir);
            
            // 格式化显示
            this.cacheSize = ExportUtils.formatFileSize(size);
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to calculate cache size: ${JSON.stringify(error)}`);
            this.cacheSize = '未知';
        }
    }
    
    // 清除缓存
    private async clearCache() {
        try {
            // 获取缓存目录
            const cacheDir = this.context.cacheDir;
            
            // 清除缓存
            await ExportUtils.clearDirectory(cacheDir);
            
            // 重新计算缓存大小
            await this.calculateCacheSize();
            
            // 显示清理成功提示
            this.showToast('缓存已清理');
            
            // 关闭确认弹窗
            this.clearCacheConfirm = false;
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to clear cache: ${JSON.stringify(error)}`);
            this.showToast('清理失败');
        }
    }
    
    // 重置设置
    private async resetSettings() {
        try {
            if (!this.preferences) return;
            
            // 重置为默认值
            this.themeMode = 'light';
            this.exportQuality = 'high';
            this.enableAutoSave = true;
            this.autoSaveInterval = 30;
            
            // 保存默认设置
            await this.saveSettings();
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to reset settings: ${JSON.stringify(error)}`);
        }
    }
    
    // 显示提示信息
    private showToast(message: string) {
        // 实际项目中应该使用鸿蒙系统的提示API
        console.log(`Toast: ${message}`);
    }
    
    // 打开关于页面
    private openAboutPage() {
        router.push({ url: 'pages/AboutPage' });
    }
    
    // 打开帮助页面
    private openHelpPage() {
        router.push({ url: 'pages/HelpPage' });
    }
    
    // 构建UI
    build() {
        return (
            <Flex className="container" direction="column">
                {/* 顶部导航栏 */}
                <Flex className="navigation-bar">
                    <Button 
                        className="back-button" 
                        icon="common/back.png"
                        onClick={() => router.back()}
                    >
                    </Button>
                    <Text className="page-title">设置</Text>
                    <Button 
                        className="save-button" 
                        onClick={this.saveSettings.bind(this)}
                    >
                        保存
                    </Button>
                </Flex>
                
                {/* 设置列表 */}
                <List className="settings-list">
                    {/* 主题设置 */}
                    <ListItem className="setting-item">
                        <Text className="setting-label">主题模式</Text>
                        <RadioGroup className="theme-radio-group">
                            <Radio 
                                className="theme-radio"
                                value="light"
                                checked={this.themeMode === 'light'}
                                onChange={(value) => this.themeMode = value}
                            >
                                浅色
                            </Radio>
                            <Radio 
                                className="theme-radio"
                                value="dark"
                                checked={this.themeMode === 'dark'}
                                onChange={(value) => this.themeMode = value}
                            >
                                深色
                            </Radio>
                            <Radio 
                                className="theme-radio"
                                value="system"
                                checked={this.themeMode === 'system'}
                                onChange={(value) => this.themeMode = value}
                            >
                                跟随系统
                            </Radio>
                        </RadioGroup>
                    </ListItem>
                    
                    {/* 导出设置 */}
                    <ListItem className="setting-item">
                        <Text className="setting-label">默认导出质量</Text>
                        <Select 
                            className="quality-select"
                            value={this.exportQuality}
                            onSelect={(value) => this.exportQuality = value}
                        >
                            <SelectOption value="high">高质量</SelectOption>
                            <SelectOption value="medium">中等质量</SelectOption>
                            <SelectOption value="low">低质量</SelectOption>
                            <SelectOption value="custom">自定义</SelectOption>
                        </Select>
                    </ListItem>
                    
                    {/* 自动保存设置 */}
                    <ListItem className="setting-item">
                        <Text className="setting-label">自动保存</Text>
                        <Switch 
                            className="auto-save-switch"
                            checked={this.enableAutoSave}
                            onToggle={(checked) => this.enableAutoSave = checked}
                        />
                    </ListItem>
                    
                    {/* 自动保存间隔 */}
                    {this.enableAutoSave && (
                        <ListItem className="setting-item">
                            <Text className="setting-label">自动保存间隔 (秒)</Text>
                            <Slider 
                                className="auto-save-slider"
                                min={10}
                                max={120}
                                value={this.autoSaveInterval}
                                step={5}
                                onValueChange={(value) => this.autoSaveInterval = value}
                            />
                            <Text className="interval-text">{this.autoSaveInterval}秒</Text>
                        </ListItem>
                    )}
                    
                    {/* 缓存清理 */}
                    <ListItem className="setting-item">
                        <Text className="setting-label">缓存管理</Text>
                        <Flex className="cache-info">
                            <Text className="cache-size">{this.cacheSize}</Text>
                            <Button 
                                className="clear-cache-button"
                                type="text"
                                onClick={() => this.clearCacheConfirm = true}
                            >
                                清理
                            </Button>
                        </Flex>
                    </ListItem>
                    
                    {/* 其他设置 */}
                    <ListItem className="setting-item">
                        <Text className="setting-label">关于</Text>
                        <Button 
                            className="about-button"
                            type="text"
                            onClick={this.openAboutPage.bind(this)}
                        >
                            查看
                        </Button>
                    </ListItem>
                    
                    <ListItem className="setting-item">
                        <Text className="setting-label">帮助与反馈</Text>
                        <Button 
                            className="help-button"
                            type="text"
                            onClick={this.openHelpPage.bind(this)}
                        >
                            查看
                        </Button>
                    </ListItem>
                    
                    {/* 重置设置 */}
                    <ListItem className="setting-item">
                        <Button 
                            className="reset-button"
                            type="text"
                            onClick={() => this.resetSettings()}
                        >
                            重置为默认设置
                        </Button>
                    </ListItem>
                </List>
                
                {/* 清除缓存确认弹窗 */}
                {this.clearCacheConfirm && (
                    <Stack className="confirm-dialog">
                        <Stack className="dialog-content">
                            <Text className="dialog-title">清除缓存</Text>
                            <Text className="dialog-message">确定要清除所有缓存数据吗？此操作不可恢复。</Text>
                            <Flex className="dialog-buttons">
                                <Button 
                                    className="dialog-button"
                                    onClick={() => this.clearCacheConfirm = false}
                                >
                                    取消
                                </Button>
                                <Button 
                                    className="dialog-button confirm"
                                    onClick={() => this.clearCache()}
                                >
                                    确定
                                </Button>
                            </Flex>
                        </Stack>
                    </Stack>
                )}
            </Flex>
        );
    }
}