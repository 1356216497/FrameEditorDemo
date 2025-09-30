// 帧享剪辑 - 视频预览组件

import hilog from '@ohos.hilog';
import { Player, State } from '@ohos.multimedia.media';
import { VideoUtils } from '../../../../native/src/main/ets/VideoUtils';

const TAG = 'PreviewPlayer';
const DOMAIN = 0xD001100;

/**
 * 视频预览组件
 * 提供视频播放、暂停、进度控制等功能
 */
@Component
export struct PreviewPlayer {
    // 组件属性
    @Prop videoUri: string = '';
    @Prop width: string | number = '100%';
    @Prop height: string | number = '100%';
    @Prop autoPlay: boolean = false;
    @Prop showControls: boolean = true;
    
    // 状态变量
    @State isPlaying: boolean = false;
    @State currentTime: number = 0;
    @State duration: number = 0;
    @State volume: number = 1.0;
    @State isMuted: boolean = false;
    @State isLoading: boolean = false;
    @State isFullscreen: boolean = false;
    
    // 播放器实例
    private player: Player | null = null;
    
    // 组件生命周期 - 组件挂载时调用
    aboutToAppear() {
        // 初始化播放器
        this.initializePlayer();
    }
    
    // 组件生命周期 - 组件卸载时调用
    aboutToDisappear() {
        // 释放播放器资源
        this.releasePlayer();
    }
    
    // 监听视频URI变化
    onVideoUriChange(newUri: string) {
        if (newUri !== this.videoUri) {
            this.videoUri = newUri;
            this.loadVideo();
        }
    }
    
    // 初始化播放器
    private async initializePlayer() {
        try {
            // 创建播放器实例
            this.player = await Player.create();
            
            // 设置播放器事件监听
            this.setupPlayerListeners();
            
            // 如果有视频URI，加载视频
            if (this.videoUri) {
                this.loadVideo();
            }
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to initialize player: ${JSON.stringify(error)}`);
        }
    }
    
    // 设置播放器事件监听
    private setupPlayerListeners() {
        if (!this.player) return;
        
        // 播放状态变化监听
        this.player.on('stateChange', async (state: State, reason: number) => {
            hilog.info(DOMAIN, TAG, '%{public}s', `Player state changed: ${state}, reason: ${reason}`);
            
            switch (state) {
                case State.PLAYBACK_STATE_PLAYING:
                    this.isPlaying = true;
                    this.isLoading = false;
                    break;
                case State.PLAYBACK_STATE_PAUSED:
                    this.isPlaying = false;
                    break;
                case State.PLAYBACK_STATE_COMPLETED:
                    this.isPlaying = false;
                    // 回到开始位置
                    this.seekTo(0);
                    break;
                case State.PLAYBACK_STATE_IDLE:
                    this.isPlaying = false;
                    break;
                case State.PLAYBACK_STATE_ERROR:
                    hilog.error(DOMAIN, TAG, '%{public}s', `Player error: ${reason}`);
                    this.isPlaying = false;
                    this.isLoading = false;
                    break;
                case State.PLAYBACK_STATE_PREPARING:
                    this.isLoading = true;
                    break;
                case State.PLAYBACK_STATE_PREPARED:
                    this.isLoading = false;
                    // 获取视频时长
                    this.duration = await this.player.getDuration();
                    // 如果设置了自动播放，开始播放
                    if (this.autoPlay) {
                        this.play();
                    }
                    break;
                default:
                    break;
            }
        });
        
        // 进度更新监听
        this.player.on('timeUpdate', async (time: number) => {
            this.currentTime = time;
        });
    }
    
    // 加载视频
    private async loadVideo() {
        if (!this.player || !this.videoUri) return;
        
        try {
            // 重置播放器状态
            this.isLoading = true;
            this.currentTime = 0;
            this.duration = 0;
            
            // 设置视频源
            await this.player.setSource({
                uri: this.videoUri
            });
            
            // 准备播放
            await this.player.prepare();
            
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to load video: ${JSON.stringify(error)}`);
            this.isLoading = false;
        }
    }
    
    // 播放
    private async play() {
        if (!this.player) return;
        
        try {
            await this.player.play();
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to play video: ${JSON.stringify(error)}`);
        }
    }
    
    // 暂停
    private async pause() {
        if (!this.player) return;
        
        try {
            await this.player.pause();
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to pause video: ${JSON.stringify(error)}`);
        }
    }
    
    // 停止
    private async stop() {
        if (!this.player) return;
        
        try {
            await this.player.stop();
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to stop video: ${JSON.stringify(error)}`);
        }
    }
    
    // 跳转到指定时间
    private async seekTo(time: number) {
        if (!this.player) return;
        
        try {
            await this.player.seek(time);
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to seek video: ${JSON.stringify(error)}`);
        }
    }
    
    // 切换静音状态
    private async toggleMute() {
        if (!this.player) return;
        
        try {
            this.isMuted = !this.isMuted;
            await this.player.setMute(this.isMuted);
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to toggle mute: ${JSON.stringify(error)}`);
        }
    }
    
    // 设置音量
    private async setVolume(volume: number) {
        if (!this.player) return;
        
        try {
            this.volume = volume;
            await this.player.setVolume(volume);
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to set volume: ${JSON.stringify(error)}`);
        }
    }
    
    // 释放播放器资源
    private async releasePlayer() {
        if (!this.player) return;
        
        try {
            // 停止播放
            await this.player.stop();
            // 释放资源
            await this.player.release();
            this.player = null;
        } catch (error) {
            hilog.error(DOMAIN, TAG, '%{public}s', `Failed to release player: ${JSON.stringify(error)}`);
        }
    }
    
    // 格式化时间
    private formatTime(seconds: number): string {
        const minutes = Math.floor(seconds / 60);
        const remainingSeconds = Math.floor(seconds % 60);
        
        return `${minutes}:${String(remainingSeconds).padStart(2, '0')}`;
    }
    
    // 构建UI
    build() {
        return (
            <Stack 
                className={`preview-player ${this.isFullscreen ? 'fullscreen' : ''}`}
                style={{ width: this.width, height: this.height }}
            >
                {/* 视频播放区域 */}
                {this.player?.getPlayerSurfaceId() ? (
                    <SurfacePlayer 
                        surfaceId={this.player.getPlayerSurfaceId()}
                        style={{ width: '100%', height: '100%' }}
                    />
                ) : (
                    <Image 
                        className="placeholder-image"
                        src="common/video_placeholder.png"
                        style={{ width: '100%', height: '100%' }}
                    />
                )}
                
                {/* 加载指示器 */}
                {this.isLoading && (
                    <Stack className="loading-overlay">
                        <Progress className="loading-progress" type="circular" />
                        <Text className="loading-text">加载中...</Text>
                    </Stack>
                )}
                
                {/* 播放控制 */}
                {this.showControls && (
                    <Stack className="controls-overlay">
                        {/* 进度条 */}
                        <Slider 
                            className="progress-slider"
                            value={this.currentTime}
                            min={0}
                            max={this.duration}
                            onValueChange={async (value) => {
                                await this.seekTo(value);
                            }}
                        />
                        
                        {/* 时间显示 */}
                        <Flex className="time-display" direction="row" justifyContent="space-between">
                            <Text className="current-time">{this.formatTime(this.currentTime)}</Text>
                            <Text className="duration">{this.formatTime(this.duration)}</Text>
                        </Flex>
                        
                        {/* 控制按钮 */}
                        <Flex className="control-buttons" direction="row" justifyContent="space-between" alignItems="center">
                            <Button 
                                className="play-pause-button"
                                icon={this.isPlaying ? 'common/pause.png' : 'common/play.png'}
                                onClick={() => {
                                    if (this.isPlaying) {
                                        this.pause();
                                    } else {
                                        this.play();
                                    }
                                }}
                            >
                            </Button>
                            
                            <Button 
                                className="mute-button"
                                icon={this.isMuted ? 'common/muted.png' : 'common/volume.png'}
                                onClick={() => this.toggleMute()}
                            >
                            </Button>
                            
                            <Button 
                                className="fullscreen-button"
                                icon={this.isFullscreen ? 'common/exit_fullscreen.png' : 'common/fullscreen.png'}
                                onClick={() => this.isFullscreen = !this.isFullscreen}
                            >
                            </Button>
                        </Flex>
                    </Stack>
                )}
            </Stack>
        );
    }
}