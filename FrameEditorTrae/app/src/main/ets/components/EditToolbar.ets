// 帧享剪辑 - 编辑工具栏组件

import hilog from '@ohos.hilog';

const TAG = 'EditToolbar';
const DOMAIN = 0xD001100;

/**
 * 编辑工具栏组件
 * 提供视频编辑的常用工具和功能
 */
@Component
export struct EditToolbar {
    // 组件属性
    @Prop width: string | number = '100%';
    @Prop height: string | number = '60px';
    @Prop onToolSelect: (tool: string) => void = () => {};
    @Prop selectedTool: string = 'select';
    
    // 工具项配置
    private tools = [
        {
            id: 'select',
            name: '选择',
            icon: 'common/select.png'
        },
        {
            id: 'trim',
            name: '裁剪',
            icon: 'common/trim.png'
        },
        {
            id: 'split',
            name: '分割',
            icon: 'common/split.png'
        },
        {
            id: 'rotate',
            name: '旋转',
            icon: 'common/rotate.png'
        },
        {
            id: 'crop',
            name: '裁剪画面',
            icon: 'common/crop.png'
        },
        {
            id: 'text',
            name: '文本',
            icon: 'common/text.png'
        },
        {
            id: 'effect',
            name: '特效',
            icon: 'common/effect.png'
        },
        {
            id: 'filter',
            name: '滤镜',
            icon: 'common/filter.png'
        },
        {
            id: 'transition',
            name: '转场',
            icon: 'common/transition.png'
        },
        {
            id: 'music',
            name: '音乐',
            icon: 'common/music.png'
        },
        {
            id: 'voiceover',
            name: '配音',
            icon: 'common/voiceover.png'
        },
        {
            id: 'subtitle',
            name: '字幕',
            icon: 'common/subtitle.png'
        }
    ];
    
    // 处理工具选择
    private handleToolSelect(toolId: string) {
        try {
            this.selectedTool = toolId;
            this.onToolSelect(toolId);
            hilog.info(DOMAIN, TAG, '%{public}s', `Tool selected: ${toolId}`);
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to select tool: ${JSON.stringify(error)}`);
        }
    }
    
    // 构建UI
    build() {
        return (
            <ScrollView 
                className="edit-toolbar"
                scrollable="horizontal"
                scrollBar="auto"
                style={{ width: this.width, height: this.height }}
            >
                <Flex 
                    className="toolbar-content"
                    direction="row"
                    alignItems="center"
                    justifyContent="flex-start"
                >
                    {/* 工具按钮 */}
                    {this.tools.map(tool => (
                        <Button 
                            key={tool.id}
                            className={`tool-button ${this.selectedTool === tool.id ? 'active' : ''}`}
                            icon={tool.icon}
                            onClick={() => this.handleToolSelect(tool.id)}
                        >
                            <Text className="tool-name">{tool.name}</Text>
                        </Button>
                    ))}
                </Flex>
            </ScrollView>
        );
    }
}