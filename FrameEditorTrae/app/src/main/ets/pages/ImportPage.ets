// 帧享剪辑 - 导入页面

import hilog from '@ohos.hilog';
import router from '@ohos.router';
import fileAccess from '@ohos.fileAccess';
import { Image } from '@ohos.multimedia.image';
import { ExportUtils } from '../../../../feature/export/src/main/ets/utils/ExportUtils';
import { VideoUtils } from '../../../../native/src/main/ets/VideoUtils';

const TAG = 'ImportPage';
const DOMAIN = 0xD001100;

@Entry
@Component
struct ImportPage {
    // 状态变量
    @State isLoading: boolean = false;
    @State selectedFiles: Array<{
        uri: string,
        name: string,
        size: number,
        duration: number,
        thumbnail: string,
        type: 'video' | 'image' | 'audio'
    }> = [];
    @State mediaFiles: Array<{
        uri: string,
        name: string,
        size: number,
        duration: number,
        thumbnail: string,
        type: 'video' | 'image' | 'audio'
    }> = [];
    @State currentDirectory: string = '';
    @State fileTypeFilter: string = 'all'; // 'all', 'video', 'image', 'audio'
    @State searchQuery: string = '';
    @State isSelectMode: boolean = false;
    
    // 初始化
    onPageShow() {
        hilog.info(DOMAIN, TAG, '%{public}s', 'Page onPageShow');
        
        // 检查权限
        this.checkPermissions();
        
        // 加载媒体文件
        this.loadMediaFiles();
    }
    
    // 检查权限
    private async checkPermissions() {
        try {
            // 实际项目中应该检查并请求必要的权限
            // 例如：读取存储权限
            const permissions = ['ohos.permission.READ_MEDIA', 'ohos.permission.WRITE_MEDIA'];
            
            // 检查权限
            for (const permission of permissions) {
                const status = await permissionManager.requestPermission(permission);
                if (status !== 0) { // 0 表示已授权
                    hilog.warn(DOMAIN, TAG, '%{public}s', `Permission ${permission} denied`);
                }
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to check permissions: ${JSON.stringify(error)}`);
        }
    }
    
    // 加载媒体文件
    private async loadMediaFiles() {
        try {
            this.isLoading = true;
            
            // 实际项目中应该调用fileAccess API获取真实的媒体文件
            // 这里返回模拟数据
            this.mediaFiles = [
                {
                    uri: 'media://video1.mp4',
                    name: '旅行视频.mp4',
                    size: 1024 * 1024 * 50, // 50MB
                    duration: 120, // 2分钟
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'video'
                },
                {
                    uri: 'media://video2.mp4',
                    name: '家庭聚会.mp4',
                    size: 1024 * 1024 * 30, // 30MB
                    duration: 180, // 3分钟
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'video'
                },
                {
                    uri: 'media://image1.jpg',
                    name: '风景照片.jpg',
                    size: 1024 * 1024 * 5, // 5MB
                    duration: 0,
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'image'
                },
                {
                    uri: 'media://image2.jpg',
                    name: '人物肖像.jpg',
                    size: 1024 * 1024 * 3, // 3MB
                    duration: 0,
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'image'
                },
                {
                    uri: 'media://audio1.mp3',
                    name: '背景音乐.mp3',
                    size: 1024 * 1024 * 8, // 8MB
                    duration: 240, // 4分钟
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'audio'
                },
                {
                    uri: 'media://audio2.mp3',
                    name: '音效.mp3',
                    size: 1024 * 1024 * 2, // 2MB
                    duration: 60, // 1分钟
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    type: 'audio'
                }
            ];
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to load media files: ${JSON.stringify(error)}`);
            this.mediaFiles = [];
        } finally {
            this.isLoading = false;
        }
    }
    
    // 过滤文件
    private getFilteredFiles() {
        return this.mediaFiles.filter(file => {
            // 类型过滤
            if (this.fileTypeFilter !== 'all' && file.type !== this.fileTypeFilter) {
                return false;
            }
            
            // 搜索过滤
            if (this.searchQuery && !file.name.toLowerCase().includes(this.searchQuery.toLowerCase())) {
                return false;
            }
            
            return true;
        });
    }
    
    // 选择文件
    private toggleFileSelection(file: any) {
        const index = this.selectedFiles.findIndex(selected => selected.uri === file.uri);
        
        if (index === -1) {
            // 添加到已选择
            this.selectedFiles.push(file);
        } else {
            // 从已选择中移除
            this.selectedFiles.splice(index, 1);
        }
    }
    
    // 切换选择模式
    private toggleSelectMode() {
        this.isSelectMode = !this.isSelectMode;
        
        // 如果退出选择模式，清空已选择的文件
        if (!this.isSelectMode) {
            this.selectedFiles = [];
        }
    }
    
    // 导入文件
    private async importFiles() {
        try {
            this.isLoading = true;
            
            // 实际项目中应该实现导入逻辑
            // 例如：复制文件到应用目录、生成缩略图等
            
            // 传递导入的文件信息回上一页
            router.back({
                params: {
                    importedFiles: this.selectedFiles
                }
            });
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to import files: ${JSON.stringify(error)}`);
            this.showToast('导入失败');
        } finally {
            this.isLoading = false;
        }
    }
    
    // 打开文件详情
    private openFileDetails(file: any) {
        // 实际项目中应该显示文件详情
        // 这里只是作为示例
        this.showToast(`打开文件: ${file.name}`);
    }
    
    // 显示提示信息
    private showToast(message: string) {
        // 实际项目中应该使用鸿蒙系统的提示API
        console.log(`Toast: ${message}`);
    }
    
    // 格式化文件大小
    private formatFileSize(bytes: number): string {
        if (bytes < 1024) {
            return `${bytes} B`;
        } else if (bytes < 1024 * 1024) {
            return `${(bytes / 1024).toFixed(2)} KB`;
        } else if (bytes < 1024 * 1024 * 1024) {
            return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
        } else {
            return `${(bytes / (1024 * 1024 * 1024)).toFixed(2)} GB`;
        }
    }
    
    // 格式化时长
    private formatDuration(seconds: number): string {
        if (seconds === 0) return '';
        
        const minutes = Math.floor(seconds / 60);
        const remainingSeconds = Math.floor(seconds % 60);
        
        return `${minutes}:${String(remainingSeconds).padStart(2, '0')}`;
    }
    
    // 获取文件图标
    private getFileIcon(type: string): string {
        switch (type) {
            case 'video':
                return 'common/video_icon.png';
            case 'image':
                return 'common/image_icon.png';
            case 'audio':
                return 'common/audio_icon.png';
            default:
                return 'common/file_icon.png';
        }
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
                    <Text className="page-title">导入媒体</Text>
                    {this.isSelectMode ? (
                        <Button 
                            className="import-button" 
                            type="capsule"
                            size="small"
                            disabled={this.selectedFiles.length === 0}
                            onClick={() => this.importFiles()}
                        >
                            导入({this.selectedFiles.length})
                        </Button>
                    ) : (
                        <Button 
                            className="select-button" 
                            type="capsule"
                            size="small"
                            onClick={() => this.toggleSelectMode()}
                        >
                            选择
                        </Button>
                    )}
                </Flex>
                
                {/* 搜索栏 */}
                <Search 
                    className="search-bar"
                    value={this.searchQuery}
                    onSearch={(value) => {
                        this.searchQuery = value;
                    }}
                    placeholder="搜索文件..."
                />
                
                {/* 文件类型过滤 */}
                <Flex className="filter-container">
                    <Button 
                        className={`filter-button ${this.fileTypeFilter === 'all' ? 'active' : ''}`}
                        type="text"
                        onClick={() => this.fileTypeFilter = 'all'}
                    >
                        全部
                    </Button>
                    <Button 
                        className={`filter-button ${this.fileTypeFilter === 'video' ? 'active' : ''}`}
                        type="text"
                        onClick={() => this.fileTypeFilter = 'video'}
                    >
                        视频
                    </Button>
                    <Button 
                        className={`filter-button ${this.fileTypeFilter === 'image' ? 'active' : ''}`}
                        type="text"
                        onClick={() => this.fileTypeFilter = 'image'}
                    >
                        图片
                    </Button>
                    <Button 
                        className={`filter-button ${this.fileTypeFilter === 'audio' ? 'active' : ''}`}
                        type="text"
                        onClick={() => this.fileTypeFilter = 'audio'}
                    >
                        音频
                    </Button>
                </Flex>
                
                {/* 目录导航 */}
                <Flex className="directory-nav">
                    <Text className="directory-path">{this.currentDirectory || '全部媒体'}</Text>
                </Flex>
                
                {/* 文件列表 */}
                {this.isLoading ? (
                    <Stack className="loading-container">
                        <Progress className="loading-progress" type="circular" />
                        <Text className="loading-text">加载中...</Text>
                    </Stack>
                ) : (
                    <List className="files-list">
                        {this.getFilteredFiles().map(file => (
                            <ListItem 
                                className="file-item"
                                key={file.uri}
                                onClick={() => {
                                    if (this.isSelectMode) {
                                        this.toggleFileSelection(file);
                                    } else {
                                        this.openFileDetails(file);
                                    }
                                }}
                            >
                                <Flex className="file-item-content" direction="row" alignItems="center">
                                    {/* 选择框 */}
                                    {this.isSelectMode && (
                                        <Checkbox 
                                            className="file-checkbox"
                                            checked={this.selectedFiles.some(selected => selected.uri === file.uri)}
                                            onChange={(isChecked) => {
                                                // 这里的onChange会在点击checkbox时触发
                                                // 但是ListItem的onClick也会触发，所以需要处理
                                                if (isChecked) {
                                                    // 检查是否已存在
                                                    if (!this.selectedFiles.some(selected => selected.uri === file.uri)) {
                                                        this.selectedFiles.push(file);
                                                    }
                                                } else {
                                                    // 移除
                                                    this.selectedFiles = this.selectedFiles.filter(selected => selected.uri !== file.uri);
                                                }
                                            }}
                                        />
                                    )}
                                    
                                    {/* 缩略图或图标 */}
                                    <Stack className="file-thumbnail">
                                        {file.type === 'video' || file.type === 'image' ? (
                                            <Image src={file.thumbnail} />
                                        ) : (
                                            <Image src={this.getFileIcon(file.type)} />
                                        )}
                                        
                                        {/* 时长信息 */}
                                        {file.duration > 0 && (
                                            <Text className="file-duration">{this.formatDuration(file.duration)}</Text>
                                        )}
                                    </Stack>
                                    
                                    {/* 文件信息 */}
                                    <Flex className="file-info" direction="column" flexGrow={1}>n                                        <Text className="file-name">{file.name}</Text>
                                        <Text className="file-size">{this.formatFileSize(file.size)}</Text>
                                    </Flex>
                                    
                                    {/* 文件类型图标 */}
                                    <Image className="file-type-icon" src={this.getFileIcon(file.type)} />
                                </Flex>
                            </ListItem>
                        ))}
                    </List>
                )}
            </Flex>
        );
    }
}