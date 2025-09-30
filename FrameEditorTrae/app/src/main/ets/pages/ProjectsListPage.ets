// 帧享剪辑 - 项目列表页面

import hilog from '@ohos.hilog';
import router from '@ohos.router';
import { EditingService } from '../../../../feature/editing/src/main/ets/services/EditingService';

const TAG = 'ProjectsListPage';
const DOMAIN = 0xD001100;

@Entry
@Component
struct ProjectsListPage {
    // 状态变量
    @State projects: Array<{
        id: string,
        name: string,
        thumbnail: string,
        lastModified: number,
        duration: number,
        clipCount: number
    }> = [];
    @State isLoading: boolean = false;
    @State searchText: string = '';
    @State sortOption: string = 'lastModified';
    
    // 服务实例
    private editingService: EditingService = new EditingService();
    
    // 页面生命周期 - 页面显示时调用
    onPageShow() {
        hilog.info(DOMAIN, TAG, '%{public}s', 'Page onPageShow');
        
        // 加载项目列表
        this.loadProjects();
    }
    
    // 加载项目列表
    private async loadProjects() {
        try {
            this.isLoading = true;
            
            // 获取项目列表
            // 实际项目中应该调用服务获取真实的项目列表
            // 这里返回模拟数据
            this.projects = [
                {
                    id: '1',
                    name: '我的旅行视频',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 86400000, // 一天前
                    duration: 120, // 2分钟
                    clipCount: 5
                },
                {
                    id: '2',
                    name: '家庭聚会',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 172800000, // 两天前
                    duration: 180, // 3分钟
                    clipCount: 7
                },
                {
                    id: '3',
                    name: '生日派对',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 604800000, // 一周前
                    duration: 240, // 4分钟
                    clipCount: 10
                },
                {
                    id: '4',
                    name: '婚礼纪念',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 1209600000, // 两周前
                    duration: 300, // 5分钟
                    clipCount: 15
                },
                {
                    id: '5',
                    name: '宝宝成长记录',
                    thumbnail: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    lastModified: Date.now() - 2592000000, // 一个月前
                    duration: 420, // 7分钟
                    clipCount: 20
                }
            ];
            
            // 应用排序
            this.sortProjects();
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to load projects: ${JSON.stringify(error)}`);
            this.projects = [];
        } finally {
            this.isLoading = false;
        }
    }
    
    // 排序项目列表
    private sortProjects() {
        switch (this.sortOption) {
            case 'lastModified':
                this.projects.sort((a, b) => b.lastModified - a.lastModified);
                break;
            case 'name':
                this.projects.sort((a, b) => a.name.localeCompare(b.name));
                break;
            case 'duration':
                this.projects.sort((a, b) => b.duration - a.duration);
                break;
            case 'clipCount':
                this.projects.sort((a, b) => b.clipCount - a.clipCount);
                break;
            default:
                break;
        }
    }
    
    // 搜索项目
    private searchProjects() {
        // 实际项目中应该实现搜索功能
        // 这里只是重新排序作为示例
        this.sortProjects();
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
    
    // 删除项目
    private async deleteProject(projectId: string) {
        try {
            // 实际项目中应该调用服务删除项目
            await this.editingService.deleteProject(projectId);
            
            // 从列表中移除
            this.projects = this.projects.filter(project => project.id !== projectId);
            
            // 显示删除成功提示
            this.showToast('项目已删除');
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to delete project: ${JSON.stringify(error)}`);
            this.showToast('删除失败');
        }
    }
    
    // 复制项目
    private async duplicateProject(projectId: string) {
        try {
            // 实际项目中应该调用服务复制项目
            const newProjectId = await this.editingService.duplicateProject(projectId);
            
            // 重新加载项目列表
            await this.loadProjects();
            
            // 显示复制成功提示
            this.showToast('项目已复制');
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to duplicate project: ${JSON.stringify(error)}`);
            this.showToast('复制失败');
        }
    }
    
    // 分享项目
    private async shareProject(projectId: string) {
        try {
            // 实际项目中应该实现分享功能
            // 这里只是显示提示作为示例
            this.showToast('分享功能开发中');
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to share project: ${JSON.stringify(error)}`);
        }
    }
    
    // 显示提示信息
    private showToast(message: string) {
        // 实际项目中应该使用鸿蒙系统的提示API
        console.log(`Toast: ${message}`);
    }
    
    // 格式化时间
    private formatTime(timestamp: number): string {
        const date = new Date(timestamp);
        const year = date.getFullYear();
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const day = String(date.getDate()).padStart(2, '0');
        const hours = String(date.getHours()).padStart(2, '0');
        const minutes = String(date.getMinutes()).padStart(2, '0');
        
        return `${year}-${month}-${day} ${hours}:${minutes}`;
    }
    
    // 格式化时长
    private formatDuration(seconds: number): string {
        const minutes = Math.floor(seconds / 60);
        const remainingSeconds = Math.floor(seconds % 60);
        
        return `${minutes}:${String(remainingSeconds).padStart(2, '0')}`;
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
                    <Text className="page-title">我的项目</Text>
                    <Button 
                        className="new-project-button" 
                        onClick={() => {
                            router.push({ url: 'pages/EditPage', params: { projectId: '' } });
                        }}
                    >
                        新建
                    </Button>
                </Flex>
                
                {/* 搜索和排序 */}
                <Flex className="search-sort-container">
                    <Search 
                        className="search-bar"
                        value={this.searchText}
                        onSearch={(value) => {
                            this.searchText = value;
                            this.searchProjects();
                        }}
                        placeholder="搜索项目..."
                    />
                    <Select 
                        className="sort-select"
                        value={this.sortOption}
                        onSelect={(value) => {
                            this.sortOption = value;
                            this.sortProjects();
                        }}
                    >
                        <SelectOption value="lastModified">最近修改</SelectOption>
                        <SelectOption value="name">名称排序</SelectOption>
                        <SelectOption value="duration">时长排序</SelectOption>
                        <SelectOption value="clipCount">片段数量</SelectOption>
                    </Select>
                </Flex>
                
                {/* 项目列表 */}
                {this.isLoading ? (
                    <Stack className="loading-container">
                        <Progress className="loading-progress" type="circular" />
                        <Text className="loading-text">加载中...</Text>
                    </Stack>
                ) : this.projects.length > 0 ? (
                    <Grid className="projects-grid" columns={2}>
                        {this.projects.map(project => (
                            <GridItem className="project-item" key={project.id}>
                                <Stack 
                                    className="project-card"
                                    onClick={() => this.openProject(project.id)}
                                >
                                    <Image 
                                        className="project-thumbnail" 
                                        src={project.thumbnail}
                                    />
                                    <Text className="project-name">{project.name}</Text>
                                    <Text className="project-info">
                                        {this.formatTime(project.lastModified)} · {this.formatDuration(project.duration)}
                                    </Text>
                                    <Text className="project-clips">{project.clipCount} 个片段</Text>
                                    
                                    {/* 更多操作按钮 */}
                                    <Button 
                                        className="more-button" 
                                        icon="common/more.png"
                                        onClick={(event) => {
                                            event.stopPropagation(); // 阻止冒泡
                                            this.showProjectActions(project.id);
                                        }}
                                    >
                                    </Button>
                                </Stack>
                            </GridItem>
                        ))}
                    </Grid>
                ) : (
                    <Stack className="empty-container">
                        <Image className="empty-icon" src="common/empty_projects.png" />
                        <Text className="empty-text">暂无项目</Text>
                        <Text className="empty-hint">点击右上角"新建"开始创作</Text>
                        <Button 
                            className="create-button" 
                            type="capsule"
                            size="large"
                            onClick={() => {
                                router.push({ url: 'pages/EditPage', params: { projectId: '' } });
                            }}
                        >
                            新建项目
                        </Button>
                    </Stack>
                )}
            </Flex>
        );
    }
    
    // 显示项目操作菜单
    private showProjectActions(projectId: string) {
        // 实际项目中应该显示操作菜单
        // 这里只是模拟选择操作
        const action = promptAction.showDialog({
            title: '操作选择',
            message: '请选择要执行的操作',
            buttons: [
                { text: '删除', color: '#FF0000' },
                { text: '复制', color: '#0066FF' },
                { text: '分享', color: '#00CC66' },
                { text: '取消', color: '#999999' }
            ]
        });
        
        action.then((result) => {
            switch (result.index) {
                case 0: // 删除
                    this.deleteProject(projectId);
                    break;
                case 1: // 复制
                    this.duplicateProject(projectId);
                    break;
                case 2: // 分享
                    this.shareProject(projectId);
                    break;
                default: // 取消
                    break;
            }
        }).catch((error) => {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to show action dialog: ${JSON.stringify(error)}`);
        });
    }
}