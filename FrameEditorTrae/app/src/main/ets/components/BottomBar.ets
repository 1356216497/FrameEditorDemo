// 帧享剪辑 - 底部操作栏组件

import router from '@ohos.router';
import { ButtonState, ComponentState } from '@ohos.arkui.advanced';

/**
 * 底部操作栏组件
 * 提供应用主要功能的快速访问入口
 */
@Component
export struct BottomBar {
    // 状态属性
    @State currentRoute: string = '';
    
    // 组件生命周期 - 组件创建时调用
    aboutToAppear() {
        // 获取当前路由
        this.getCurrentRoute();
    }
    
    // 获取当前路由
    private getCurrentRoute() {
        try {
            const route = router.getState();
            this.currentRoute = route.path || '';
        } catch (error) {
            console.error(`Failed to get current route: ${JSON.stringify(error)}`);
            this.currentRoute = '';
        }
    }
    
    // 导航到指定页面
    private navigateTo(url: string) {
        try {
            // 检查是否已经在目标页面
            if (this.currentRoute.includes(url)) {
                return;
            }
            
            // 导航到目标页面
            router.push({
                url: url
            });
        } catch (error) {
            console.error(`Failed to navigate to ${url}: ${JSON.stringify(error)}`);
        }
    }
    
    // 构建UI
    build() {
        return (
            <Flex className="bottom-bar" direction="row" justifyContent="space-around" alignItems="center">
                {/* 主页按钮 */}
                <Button 
                    className={`bottom-bar-item ${this.currentRoute.includes('Index') ? 'active' : ''}`}
                    type="capsule"
                    stateEffect={false}
                    onClick={() => this.navigateTo('pages/Index')}
                >
                    <Flex direction="column" alignItems="center" justifyContent="center">
                        <Image 
                            className={`bottom-bar-icon ${this.currentRoute.includes('Index') ? 'active' : ''}`}
                            src="common/home.png"
                        />
                        <Text 
                            className={`bottom-bar-text ${this.currentRoute.includes('Index') ? 'active' : ''}`}
                        >
                            主页
                        </Text>
                    </Flex>
                </Button>
                
                {/* 项目按钮 */}
                <Button 
                    className={`bottom-bar-item ${this.currentRoute.includes('ProjectsList') ? 'active' : ''}`}
                    type="capsule"
                    stateEffect={false}
                    onClick={() => this.navigateTo('pages/ProjectsListPage')}
                >
                    <Flex direction="column" alignItems="center" justifyContent="center">
                        <Image 
                            className={`bottom-bar-icon ${this.currentRoute.includes('ProjectsList') ? 'active' : ''}`}
                            src="common/projects.png"
                        />
                        <Text 
                            className={`bottom-bar-text ${this.currentRoute.includes('ProjectsList') ? 'active' : ''}`}
                        >
                            项目
                        </Text>
                    </Flex>
                </Button>
                
                {/* 创建按钮 */}
                <Button 
                    className="create-button"
                    type="circle"
                    stateEffect={true}
                    onClick={() => this.navigateTo('pages/EditPage')}
                >
                    <Image className="create-icon" src="common/create.png" />
                </Button>
                
                {/* 导入按钮 */}
                <Button 
                    className={`bottom-bar-item ${this.currentRoute.includes('Import') ? 'active' : ''}`}
                    type="capsule"
                    stateEffect={false}
                    onClick={() => this.navigateTo('pages/ImportPage')}
                >
                    <Flex direction="column" alignItems="center" justifyContent="center">
                        <Image 
                            className={`bottom-bar-icon ${this.currentRoute.includes('Import') ? 'active' : ''}`}
                            src="common/import.png"
                        />
                        <Text 
                            className={`bottom-bar-text ${this.currentRoute.includes('Import') ? 'active' : ''}`}
                        >
                            导入
                        </Text>
                    </Flex>
                </Button>
                
                {/* 设置按钮 */}
                <Button 
                    className={`bottom-bar-item ${this.currentRoute.includes('Settings') ? 'active' : ''}`}
                    type="capsule"
                    stateEffect={false}
                    onClick={() => this.navigateTo('pages/SettingsPage')}
                >
                    <Flex direction="column" alignItems="center" justifyContent="center">
                        <Image 
                            className={`bottom-bar-icon ${this.currentRoute.includes('Settings') ? 'active' : ''}`}
                            src="common/settings.png"
                        />
                        <Text 
                            className={`bottom-bar-text ${this.currentRoute.includes('Settings') ? 'active' : ''}`}
                        >
                            设置
                        </Text>
                    </Flex>
                </Button>
            </Flex>
        );
    }
}