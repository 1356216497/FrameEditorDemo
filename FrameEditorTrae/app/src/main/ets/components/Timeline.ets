// 帧享剪辑 - 时间轴组件

import hilog from '@ohos.hilog';

const TAG = 'Timeline';
const DOMAIN = 0xD001100;

/**
 * 时间轴组件
 * 提供视频片段、音频、效果等在时间轴上的展示和操作功能
 */
@Component
export struct Timeline {
    // 组件属性
    @Prop width: string | number = '100%';
    @Prop height: string | number = '200px';
    @Prop duration: number = 60; // 默认60秒
    @Prop currentTime: number = 0;
    @Prop zoomLevel: number = 1.0; // 缩放级别
    @Prop onTimeChange: (time: number) => void = () => {};
    
    // 状态变量
    @State isDragging: boolean = false;
    @State tracks: Array<{
        id: string,
        name: string,
        clips: Array<{
            id: string,
            name: string,
            startTime: number,
            endTime: number,
            color: string,
            type: 'video' | 'audio' | 'effect' | 'text'
        }>
    }> = [];
    
    // 组件生命周期 - 组件挂载时调用
    aboutToAppear() {
        // 初始化时间轴轨道
        this.initializeTracks();
    }
    
    // 初始化时间轴轨道
    private initializeTracks() {
        // 实际项目中应该从编辑服务获取轨道数据
        // 这里返回模拟数据
        this.tracks = [
            {
                id: 'video1',
                name: '主视频',
                clips: [
                    {
                        id: 'clip1',
                        name: '视频片段1',
                        startTime: 0,
                        endTime: 10,
                        color: '#0066FF',
                        type: 'video'
                    },
                    {
                        id: 'clip2',
                        name: '视频片段2',
                        startTime: 10,
                        endTime: 20,
                        color: '#0066FF',
                        type: 'video'
                    },
                    {
                        id: 'clip3',
                        name: '视频片段3',
                        startTime: 20,
                        endTime: 30,
                        color: '#0066FF',
                        type: 'video'
                    }
                ]
            },
            {
                id: 'audio1',
                name: '主音频',
                clips: [
                    {
                        id: 'audio1',
                        name: '背景音乐',
                        startTime: 0,
                        endTime: 30,
                        color: '#00CC66',
                        type: 'audio'
                    }
                ]
            },
            {
                id: 'effect1',
                name: '特效',
                clips: [
                    {
                        id: 'effect1',
                        name: '滤镜1',
                        startTime: 0,
                        endTime: 10,
                        color: '#FF6600',
                        type: 'effect'
                    },
                    {
                        id: 'effect2',
                        name: '滤镜2',
                        startTime: 15,
                        endTime: 25,
                        color: '#FF6600',
                        type: 'effect'
                    }
                ]
            },
            {
                id: 'text1',
                name: '文本',
                clips: [
                    {
                        id: 'text1',
                        name: '标题',
                        startTime: 2,
                        endTime: 8,
                        color: '#CC00FF',
                        type: 'text'
                    }
                ]
            }
        ];
    }
    
    // 计算时间轴的像素宽度
    private getTimelinePixelWidth(): number {
        // 根据缩放级别和时长计算时间轴的像素宽度
        // 这里简单地假设每个单位时间对应一定的像素
        const pixelsPerSecond = 100 * this.zoomLevel;
        return this.duration * pixelsPerSecond;
    }
    
    // 计算时间对应的像素位置
    private timeToPixel(time: number): number {
        const pixelsPerSecond = 100 * this.zoomLevel;
        return time * pixelsPerSecond;
    }
    
    // 计算像素位置对应的时间
    private pixelToTime(pixel: number): number {
        const pixelsPerSecond = 100 * this.zoomLevel;
        return pixel / pixelsPerSecond;
    }
    
    // 处理时间轴拖动
    private handleTimelineDrag(event: DragEvent) {
        if (event.type === 'dragStart') {
            this.isDragging = true;
        } else if (event.type === 'dragMove') {
            const time = this.pixelToTime(event.currentX);
            // 确保时间在有效范围内
            const clampedTime = Math.max(0, Math.min(time, this.duration));
            this.onTimeChange(clampedTime);
        } else if (event.type === 'dragEnd') {
            this.isDragging = false;
        }
    }
    
    // 处理片段拖动
    private handleClipDrag(clipId: string, trackId: string, event: DragEvent) {
        // 实际项目中应该实现片段拖动功能
        // 这里只是记录日志作为示例
        hilog.info(DOMAIN, TAG, '%{public}s', `Clip ${clipId} in track ${trackId} dragged: ${JSON.stringify(event)}`);
    }
    
    // 添加新片段到时间轴
    public addClip(trackId: string, clip: {
        id: string,
        name: string,
        startTime: number,
        endTime: number,
        color: string,
        type: 'video' | 'audio' | 'effect' | 'text'
    }) {
        try {
            const track = this.tracks.find(t => t.id === trackId);
            if (track) {
                track.clips.push(clip);
                // 更新时间轴时长
                this.duration = Math.max(this.duration, clip.endTime);
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to add clip: ${JSON.stringify(error)}`);
        }
    }
    
    // 移除片段
    public removeClip(trackId: string, clipId: string) {
        try {
            const track = this.tracks.find(t => t.id === trackId);
            if (track) {
                track.clips = track.clips.filter(clip => clip.id !== clipId);
                // 重新计算时间轴时长
                this.updateDuration();
            }
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to remove clip: ${JSON.stringify(error)}`);
        }
    }
    
    // 更新时间轴时长
    private updateDuration() {
        let maxEndTime = 0;
        
        this.tracks.forEach(track => {
            track.clips.forEach(clip => {
                maxEndTime = Math.max(maxEndTime, clip.endTime);
            });
        });
        
        this.duration = maxEndTime;
    }
    
    // 格式化时间
    private formatTime(seconds: number): string {
        const minutes = Math.floor(seconds / 60);
        const remainingSeconds = Math.floor(seconds % 60);
        
        return `${minutes}:${String(remainingSeconds).padStart(2, '0')}`;
    }
    
    // 获取片段类型图标
    private getClipTypeIcon(type: string): string {
        switch (type) {
            case 'video':
                return 'common/video_icon_small.png';
            case 'audio':
                return 'common/audio_icon_small.png';
            case 'effect':
                return 'common/effect_icon_small.png';
            case 'text':
                return 'common/text_icon_small.png';
            default:
                return 'common/clip_icon_small.png';
        }
    }
    
    // 构建UI
    build() {
        return (
            <Stack 
                className="timeline-container"
                style={{ width: this.width, height: this.height }}
            >
                {/* 时间标尺 */}
                <ScrollView 
                    className="time-ruler"
                    scrollable="horizontal"
                    scrollBar="off"
                >
                    <Flex 
                        className="ruler-content"
                        direction="row"
                        style={{ width: `${this.getTimelinePixelWidth()}px` }}
                    >
                        {Array.from({ length: Math.floor(this.duration) }, (_, i) => i).map(second => (
                            <Stack 
                                key={second} 
                                className="ruler-mark"
                                style={{ width: `${100 * this.zoomLevel}px` }}
                            >
                                <Divider className="ruler-line" vertical={false} />
                                {second % 5 === 0 && (
                                    <Text className="ruler-time">{this.formatTime(second)}</Text>
                                )}
                            </Stack>
                        ))}
                    </Flex>
                </ScrollView>
                
                {/* 时间轴内容 */}
                <ScrollView 
                    className="timeline-scroll"
                    scrollable="horizontal"
                    scrollBar="auto"
                    onScrollFrameBegin={(x, y) => {
                        // 处理滚动事件
                        return { xOffset: x, yOffset: y };
                    }}
                >
                    <Flex 
                        className="timeline-content"
                        direction="column"
                        style={{ width: `${this.getTimelinePixelWidth()}px` }}
                    >
                        {/* 播放头 */}
                        <Stack 
                            className="playhead"
                            style={{ left: `${this.timeToPixel(this.currentTime)}px` }}
                            draggable={{
                                dragDirection: DragDirection.HORIZONTAL,
                                onDragStart: (event) => this.handleTimelineDrag({ type: 'dragStart', currentX: event.x }),
                                onDragMove: (event) => this.handleTimelineDrag({ type: 'dragMove', currentX: event.x }),
                                onDragEnd: (event) => this.handleTimelineDrag({ type: 'dragEnd', currentX: event.x })
                            }}
                        >
                            <Divider className="playhead-line" vertical={true} />
                            <Circle className="playhead-circle" />
                        </Stack>
                        
                        {/* 轨道 */}
                        {this.tracks.map(track => (
                            <Stack 
                                key={track.id} 
                                className="track"
                            >
                                {/* 轨道名称 */}
                                <Text className="track-name">{track.name}</Text>
                                
                                {/* 片段 */}
                                {track.clips.map(clip => (
                                    <Stack 
                                        key={clip.id} 
                                        className="clip"
                                        style={{
                                            left: `${this.timeToPixel(clip.startTime)}px`,
                                            width: `${this.timeToPixel(clip.endTime - clip.startTime)}px`,
                                            backgroundColor: clip.color
                                        }}
                                        draggable={{
                                            dragDirection: DragDirection.HORIZONTAL,
                                            onDragStart: (event) => this.handleClipDrag(clip.id, track.id, { type: 'dragStart', currentX: event.x }),
                                            onDragMove: (event) => this.handleClipDrag(clip.id, track.id, { type: 'dragMove', currentX: event.x }),
                                            onDragEnd: (event) => this.handleClipDrag(clip.id, track.id, { type: 'dragEnd', currentX: event.x })
                                        }}
                                    >
                                        <Flex className="clip-content" direction="row" alignItems="center">
                                            <Image className="clip-icon" src={this.getClipTypeIcon(clip.type)} />
                                            <Text className="clip-name" numberOfLines={1}>{clip.name}</Text>
                                        </Flex>
                                    </Stack>
                                ))}
                            </Stack>
                        ))}
                    </Flex>
                </ScrollView>
                
                {/* 缩放控制 */}
                <Flex className="zoom-controls" direction="row" alignItems="center">
                    <Button 
                        className="zoom-button"
                        icon="common/zoom_out.png"
                        onClick={() => {
                            this.zoomLevel = Math.max(0.5, this.zoomLevel - 0.1);
                        }}
                    >
                    </Button>
                    <Slider 
                        className="zoom-slider"
                        value={this.zoomLevel}
                        min={0.5}
                        max={3.0}
                        step={0.1}
                        onValueChange={(value) => {
                            this.zoomLevel = value;
                        }}
                    />
                    <Button 
                        className="zoom-button"
                        icon="common/zoom_in.png"
                        onClick={() => {
                            this.zoomLevel = Math.min(3.0, this.zoomLevel + 0.1);
                        }}
                    >
                    </Button>
                </Flex>
            </Stack>
        );
    }
}