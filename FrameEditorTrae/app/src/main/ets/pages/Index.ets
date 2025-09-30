// 帧享剪辑 - 主页面

import hilog from '@ohos.hilog';
import router from '@ohos.router';
import { VideoClip } from '../../../../feature/editing/src/main/ets/model/EditingModel';
import { MediaService } from '../../../../feature/media/src/main/ets/services/MediaService';
import { EditingService } from '../../../../feature/editing/src/main/ets/services/EditingService';
import { ExportService } from '../../../../feature/export/src/main/ets/services/ExportService';

const TAG = 'IndexPage';
const DOMAIN = 0xD001100;

@Entry
@Component
struct Index {
    // 状态变量
    @State isLoading: boolean = false;
    @State recentProjects: Array<{id: string, name: string, thumbnail: string, lastModified: number}> = [];
    @State isPermissionsGranted: boolean = false;
    
    // 服务实例
    private mediaService: MediaService = new MediaService();
    private editingService: EditingService = new EditingService();
    private exportService: ExportService = new ExportService();
    
    // 页面生命周期 - 页面显示时调用
    onPageShow() {
        hilog.info(DOMAIN, TAG, '%{public}s', 'Page onPageShow');
        
        // 检查权限
        this.checkPermissions();
        
        // 加载最近项目
        this.loadRecentProjects();
    }
    
    // 检查应用权限
    private async checkPermissions() {
        try {
            this.isLoading = true;
            
            // 检查并请求必要的权限
            const hasStoragePermission = await this.mediaService.checkAndRequestStoragePermission();
            const hasCameraPermission = await this.mediaService.checkAndRequestCameraPermission();
            const hasMicrophonePermission = await this.mediaService.checkAndRequestMicrophonePermission();
            
            this.isPermissionsGranted = hasStoragePermission && hasCameraPermission && hasMicrophonePermission;
            
            if (!this.isPermissionsGranted) {
                hilog.warn(DOMAIN, TAG, '%{public}s', 'Some permissions are not granted');
                // 可以显示权限提示
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to check permissions: ${JSON.stringify(error)}`);
            this.isPermissionsGranted = false;
        } finally {
            this.isLoading = false;
        }
    }
    
    // 加载最近项目
    private async loadRecentProjects() {
        try {
            this.isLoading = true;
            
            // 实际项目中应该从本地存储或数据库加载最近项目
            // 这里返回模拟数据
            this.recentProjects = [
                {
                    id: '1',
                    name: '我的旅行视频',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 86400000 // 一天前
                },
                {
                    id: '2',
                    name: '家庭聚会',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 172800000 // 两天前
                },
                {
                    id: '3',
                    name: '生日派对',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 604800000 // 一周前
                }
            ];
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to load recent projects: ${JSON.stringify(error)}`);
            this.recentProjects = [];
        } finally {
            this.isLoading = false;
        }
    }
    
    // 创建新项目
    private async createNewProject() {
        try {
            this.isLoading = true;
            
            // 创建新项目
            const projectId = await this.editingService.createNewProject('我的新项目');
            
            if (projectId) {
                // 跳转到编辑页面
                router.push({
                    url: 'pages/EditPage',
                    params: { projectId: projectId }
                });
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to create new project: ${JSON.stringify(error)}`);
        } finally {
            this.isLoading = false;
        }
    }
    
    // 打开项目
    private openProject(projectId: string) {
        try {
            router.push({
                url: 'pages/EditPage',
                params: { projectId: projectId }
            });
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to open project: ${JSON.stringify(error)}`);
        }
    }
    
    // 导入视频
    private async importVideo() {
        try {
            this.isLoading = true;
            
            // 选择视频文件
            const videoFile = await this.mediaService.selectVideoFile();
            
            if (videoFile) {
                // 创建新项目并导入视频
                const projectId = await this.editingService.createNewProject('导入的视频');
                
                if (projectId) {
                    const clip: VideoClip = {
                        id: `clip_${Date.now()}`,
                        filePath: videoFile.uri,
                        startTime: 0,
                        endTime: videoFile.duration,
                        volume: 1.0,
                        speed: 1.0
                    };
                    
                    await this.editingService.addVideoClip(projectId, clip);
                    
                    // 跳转到编辑页面
                    router.push({
                        url: 'pages/EditPage',
                        params: { projectId: projectId }
                    });
                }
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to import video: ${JSON.stringify(error)}`);
        } finally {
            this.isLoading = false;
        }
    }
    
    // 格式化时间
    private formatTime(timestamp: number): string {
        const date = new Date(timestamp);
        const now = new Date();
        const diffDays = Math.floor((now.getTime() - date.getTime()) / (1000 * 60 * 60 * 24));
        
        if (diffDays === 0) {
            return '今天';
        } else if (diffDays === 1) {
            return '昨天';
        } else if (diffDays < 7) {
            return `${diffDays}天前`;
        } else if (diffDays < 30) {
            const weeks = Math.floor(diffDays / 7);
            return `${weeks}周前`;
        } else {
            const months = Math.floor(diffDays / 30);
            return `${months}个月前`;
        }
    }
    
    // 渲染权限提示
    private renderPermissionPrompt() {
        if (!this.isPermissionsGranted) {
            return (
                <Stack className="permission-prompt">
                    <Text className="permission-text">请授予应用所需权限以正常使用</Text>
                    <Button 
                        className="permission-button" 
                        onClick={this.checkPermissions.bind(this)}
                    >
                        授予权限
                    </Button>
                </Stack>
            );
        }
        return null;
    }
    
    // 渲染加载状态
    private renderLoading() {
        if (this.isLoading) {
            return (
                <Stack className="loading-overlay">
                    <Progress className="loading-progress" type="circular" />
                    <Text className="loading-text">加载中...</Text>
                </Stack>
            );
        }
        return null;
    }
    
    // 构建UI
    build() {
        return (
            <Flex className="container" direction="column">
                {/* 顶部标题栏 */}
                <Flex className="header">
                    <Text className="app-title">帧享剪辑</Text>
                    <Button 
                        className="settings-button" 
                        icon="common/settings.png"
                        onClick={() => router.push({ url: 'pages/SettingsPage' })}
                    >
                    </Button>
                </Flex>
                
                {/* 主要操作区 */}
                <Flex className="actions-container" direction="column">
                    <Flex className="main-actions">
                        <Button 
                            className="main-action-button" 
                            type="capsule" 
                            size="large"
                            onClick={this.createNewProject.bind(this)}
                        >
                            <Text className="button-text">新建项目</Text>
                        </Button>
                        <Button 
                            className="main-action-button" 
                            type="capsule" 
                            size="large"
                            onClick={this.importVideo.bind(this)}
                        >
                            <Text className="button-text">导入视频</Text>
                        </Button>
                    </Flex>
                </Flex>
                
                {/* 最近项目列表 */}
                <Flex className="recent-projects-section" direction="column">
                    <Flex className="section-header">
                        <Text className="section-title">最近项目</Text>
                        <Button 
                            className="view-all-button" 
                            type="text"
                            onClick={() => router.push({ url: 'pages/ProjectsListPage' })}
                        >
                            查看全部
                        </Button>
                    </Flex>
                    
                    {this.recentProjects.length > 0 ? (
                        <List className="projects-list" scroller="vertical">
                            {this.recentProjects.map(project => (
                                <ListItem 
                                    className="project-item" 
                                    key={project.id}
                                    onClick={() => this.openProject(project.id)}
                                >
                                    <Image 
                                        className="project-thumbnail" 
                                        src={project.thumbnail}
                                    />
                                    <Flex className="project-info" direction="column">
                                        <Text className="project-name">{project.name}</Text>
                                        <Text className="project-date">{this.formatTime(project.lastModified)}</Text>
                                    </Flex>
                                    <Button 
                                        className="project-more-button" 
                                        icon="common/more.png"
                                    >
                                    </Button>
                                </ListItem>
                            ))}
                        </List>
                    ) : (
                        <Stack className="empty-projects">
                            <Image className="empty-icon" src="common/empty.png" />
                            <Text className="empty-text">暂无项目</Text>
                            <Text className="empty-hint">点击"新建项目"开始创作</Text>
                        </Stack>
                    )}
                </Flex>
                
                {/* 权限提示 */}
                {this.renderPermissionPrompt()}
                
                {/* 加载状态 */}
                {this.renderLoading()}
            </Flex>
        );
    }
}