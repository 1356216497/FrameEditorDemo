import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { router } from '@kit.ArkUI';

// 定义日志标签
const TAG = 'FrameEditor_MainPage';

// 主页面组件
@Entry
@Component
struct Index {
  // 状态管理
  @State isPlaying: boolean = false;
  @State currentTime: number = 0;
  @State totalDuration: number = 100;
  @State zoomLevel: number = 1.0;
  @State currentFrame: number = 0;
  @State selectedMedia: string = '';
  @State mediaList: Array<{id: string, name: string, uri: string}> = [];
  @State showMediaPicker: boolean = false;
  @State showExportDialog: boolean = false;
  @State exportProgress: number = 0;
  @State isExporting: boolean = false;

  // 组件生命周期
  onPageShow() {
    hilog.info(0x0000, TAG, 'Main page shown');
    this.loadMediaLibrary();
  }

  onPageHide() {
    hilog.info(0x0000, TAG, 'Main page hidden');
    this.saveProjectState();
  }

  // 加载媒体库
  async loadMediaLibrary() {
    try {
      hilog.info(0x0000, TAG, 'Loading media library');

      // 实际项目中需要实现媒体库加载逻辑
      // 这里使用模拟数据
      this.mediaList = [
        {id: '1', name: '视频1.mp4', uri: 'media://video1'},
        {id: '2', name: '视频2.mp4', uri: 'media://video2'},
        {id: '3', name: '视频3.mp4', uri: 'media://video3'}
      ];

      hilog.info(0x0000, TAG, 'Media library loaded successfully');
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to load media library: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '加载媒体库失败' });
    }
  }

  // 选择媒体文件
  selectMedia(media: {id: string, name: string, uri: string}) {
    try {
      hilog.info(0x0000, TAG, 'Selecting media: %{public}s', media.name);
      this.selectedMedia = media.uri;
      this.loadMediaForEditing(media.uri);
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to select media: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '选择媒体失败' });
    }
  }

  // 加载媒体进行编辑
  async loadMediaForEditing(uri: string) {
    try {
      hilog.info(0x0000, TAG, 'Loading media for editing: %{public}s', uri);

      // 模拟媒体信息
      const mediaInfo = {
        duration: 120, // 2分钟
        width: 1920,
        height: 1080,
        fps: 30
      };

      // 更新状态
      this.totalDuration = mediaInfo.duration;
      this.currentTime = 0;
      this.currentFrame = 0;

      hilog.info(0x0000, TAG, 'Media loaded for editing successfully');
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to load media for editing: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '加载媒体失败' });
    }
  }

  // 播放/暂停切换
  togglePlayPause() {
    try {
      this.isPlaying = !this.isPlaying;

      if (this.isPlaying) {
        this.startPlayback();
      } else {
        this.pausePlayback();
      }
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to toggle play/pause: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '播放控制失败' });
    }
  }

  // 开始播放
  startPlayback() {
    hilog.info(0x0000, TAG, 'Starting playback');
    // 实际项目中需要实现播放逻辑
  }

  // 暂停播放
  pausePlayback() {
    hilog.info(0x0000, TAG, 'Pausing playback');
    // 实际项目中需要实现暂停逻辑
  }

  // 逐帧前进
  nextFrame() {
    try {
      if (this.currentFrame < this.totalDuration * 30) { // 假设30fps
        this.currentFrame++;
        this.currentTime = this.currentFrame / 30;
        this.seekToFrame(this.currentFrame);
      }
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to go to next frame: %{public}s', JSON.stringify(error));
    }
  }

  // 逐帧后退
  previousFrame() {
    try {
      if (this.currentFrame > 0) {
        this.currentFrame--;
        this.currentTime = this.currentFrame / 30;
        this.seekToFrame(this.currentFrame);
      }
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to go to previous frame: %{public}s', JSON.stringify(error));
    }
  }

  // 跳转到指定帧
  seekToFrame(frame: number) {
    hilog.info(0x0000, TAG, 'Seeking to frame: %{public}d', frame);
    // 实际项目中需要实现跳转到指定帧的逻辑
  }

  // 长按快速播放处理
  async handleLongPressPlay() {
    try {
      hilog.info(0x0000, TAG, 'Starting long press playback');

      // 实现长按快速播放逻辑
      this.isPlaying = true;

      // 显示长按反馈
      promptAction.showToast({ message: '快速播放中...' });

      // 播放一段时间后自动停止（仅用于演示）
      setTimeout(() => {
        this.isPlaying = false;
        promptAction.showToast({ message: '播放已停止' });
      }, 3000);
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to handle long press play: %{public}s', JSON.stringify(error));
    }
  }

  // 标记当前帧
  markCurrentFrame() {
    try {
      hilog.info(0x0000, TAG, 'Marking current frame: %{public}d', this.currentFrame);
      promptAction.showToast({ message: '已标记当前帧' });
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to mark current frame: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '标记帧失败' });
    }
  }

  // 导出当前帧为图片
  async exportCurrentFrame() {
    try {
      hilog.info(0x0000, TAG, 'Exporting current frame: %{public}d', this.currentFrame);
      promptAction.showToast({ message: '帧导出成功' });
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to export current frame: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '帧导出失败' });
    }
  }

  // 保存项目状态
  saveProjectState() {
    hilog.info(0x0000, TAG, 'Saving project state');
    // 实际项目中需要实现项目状态保存逻辑
  }

  // 导出视频
  async exportVideo() {
    try {
      this.isExporting = true;
      this.exportProgress = 0;
      this.showExportDialog = true;

      hilog.info(0x0000, TAG, 'Starting video export');

      // 模拟导出进度
      for (let i = 0; i <= 100; i += 10) {
        this.exportProgress = i;
        await new Promise(resolve => setTimeout(resolve, 200));
      }

      this.isExporting = false;
      promptAction.showToast({ message: '视频导出成功' });
      this.showExportDialog = false;
    } catch (error) {
      hilog.error(0x0000, TAG, 'Failed to export video: %{public}s', JSON.stringify(error));
      promptAction.showToast({ message: '视频导出失败' });
      this.isExporting = false;
      this.showExportDialog = false;
    }
  }

  // 格式化时间显示
  formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    const frames = Math.floor((seconds % 1) * 30); // 假设30fps
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}:${frames.toString().padStart(2, '0')}`;
  }

  // 构建UI
  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('帧享剪辑')
          .fontSize(24)
          .fontWeight(700)
          .margin(16)
          .layoutWeight(1)

        Button('导出')
          .onClick(() => {
            this.showExportDialog = true;
          })
          .margin(16)
          .backgroundColor('#007AFF')
      }
      .width('100%')
      .backgroundColor('#F8F8F8')

      // 主内容区域
      Row() {
        // 左侧媒体库面板
        Column() {
          Text('媒体库')
            .fontSize(18)
            .fontWeight(600)
            .margin(12)

          Scroll() {
            List() {
              ForEach(this.mediaList, (item: {id: string, name: string, uri: string}) => {
                ListItem() {
                  Row() {
                    Image($r('app.media.icon'))
                      .width(80)
                      .height(45)
                      .objectFit(ImageFit.Cover)

                    Text(item.name)
                      .fontSize(14)
                      .margin({ left: 8 })
                      .layoutWeight(1)
                  }
                  .padding(8)
                  .backgroundColor(this.selectedMedia === item.uri ? '#E6F2FF' : '#FFFFFF')
                  .onClick(() => {
                    this.selectMedia(item);
                  })
                }
              }, (item: {id: string, name: string, uri: string}) => item.id)
            }
          }
          .layoutWeight(1)

          Button('导入媒体')
            .onClick(() => {
              this.showMediaPicker = true;
            })
            .margin(12)
            .width('90%')
        }
        .width('25%')
        .backgroundColor('#F5F5F5')

        // 中间预览和播放控制区域
        Column() {
          // 视频预览区域
          Column() {
            if (this.selectedMedia) {
              Stack() {
                Image($r('app.media.icon'))
                  .width('100%')
                  .aspectRatio(16/9)
                  .backgroundColor('#000000')

                Text(`当前帧: ${this.currentFrame} (${this.formatTime(this.currentTime)})`)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .position({ x: 10, y: 10 })
              }
            } else {
              Column() {
                Text('请选择一个媒体文件开始编辑')
                  .fontSize(16)
                  .fontColor('#888888')
              }
              .width('100%')
              .aspectRatio(16/9)
              .backgroundColor('#E0E0E0')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
          }

          // 播放控制栏
          Column() {
            // 进度条
            Row() {
              Text(this.formatTime(this.currentTime))
                .fontSize(12)
                .width(60)
                .textAlign(TextAlign.End)

              Slider({
                value: this.currentTime,
                min: 0,
                max: this.totalDuration,
                step: 1/30 // 按帧步进
              })
                .onChange((value: number) => {
                  this.currentTime = value;
                  this.currentFrame = Math.floor(value * 30);
                  this.seekToFrame(this.currentFrame);
                })
                .layoutWeight(1)

              Text(this.formatTime(this.totalDuration))
                .fontSize(12)
                .width(60)
            }
            .padding(8)

            // 控制按钮
            Row() {
              Button('上一帧')
                .onClick(() => this.previousFrame())
                .margin(4)

              Button(this.isPlaying ? '暂停' : '播放')
                .onClick(() => this.togglePlayPause())
                .margin(4)
                .backgroundColor(this.isPlaying ? '#FF3B30' : '#007AFF')
                .gesture(
                  LongPressGesture({ repeat: false })
                    .onAction(() => {
                      this.handleLongPressPlay();
                    })
                )

              Button('下一帧')
                .onClick(() => this.nextFrame())
                .margin(4)

              Button('标记帧')
                .onClick(() => this.markCurrentFrame())
                .margin(4)

              Button('导出帧')
                .onClick(() => this.exportCurrentFrame())
                .margin(4)
            }
            .padding(8)
          }

          // 时间轴区域
          Column() {
            Text('时间轴')
              .fontSize(16)
              .fontWeight(600)
              .margin(8)
              .width('100%')
              .textAlign(TextAlign.Start)

            // 缩放控制
            Row() {
              Text('缩放')
                .fontSize(14)
                .margin({ right: 8 })

              Slider({
                value: this.zoomLevel,
                min: 0.1,
                max: 3.0,
                step: 0.1
              })
                .onChange((value: number) => {
                  this.zoomLevel = value;
                })
                .layoutWeight(1)
            }
            .padding(8)

            // 时间轴轨道
            Scroll() {
              Column() {
                // 视频轨道
                Row() {
                  Text('视频')
                    .fontSize(12)
                    .width(60)
                    .textAlign(TextAlign.Center)

                  if (this.selectedMedia) {
                    Stack() {
                      // 视频片段表示
                      Row()
                        .width('100%')
                        .height(40)
                        .backgroundColor('#007AFF')
                        .opacity(0.7)

                      // 当前播放头
                      Row()
                        .width(2)
                        .height('100%')
                        .backgroundColor('#FF3B30')
                        .position({
                          x: `${(this.currentTime / this.totalDuration) * 100}%`,
                          y: 0
                        })
                    }
                    .layoutWeight(1)
                  } else {
                    Column()
                      .layoutWeight(1)
                      .height(40)
                      .backgroundColor('#F0F0F0')
                      .justifyContent(FlexAlign.Center)
                      .alignItems(HorizontalAlign.Center)
                      .border({
                        width: 1,
                        color: '#CCCCCC',
                        style: BorderStyle.Dashed
                      })
                  }
                }
                .height(50)
                .border({
                  width: { bottom: 1 },
                  color: '#E0E0E0'
                })

                // 音频轨道
                Row() {
                  Text('音频')
                    .fontSize(12)
                    .width(60)
                    .textAlign(TextAlign.Center)

                  Column()
                    .layoutWeight(1)
                    .height(40)
                    .backgroundColor('#F0F0F0')
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)
                    .border({
                      width: 1,
                      color: '#CCCCCC',
                      style: BorderStyle.Dashed
                    })
                }
                .height(50)
                .border({
                  width: { bottom: 1 },
                  color: '#E0E0E0'
                })

                // 特效轨道
                Row() {
                  Text('特效')
                    .fontSize(12)
                    .width(60)
                    .textAlign(TextAlign.Center)

                  Column()
                    .layoutWeight(1)
                    .height(40)
                    .backgroundColor('#F0F0F0')
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)
                    .border({
                      width: 1,
                      color: '#CCCCCC',
                      style: BorderStyle.Dashed
                    })
                }
                .height(50)
              }
            }
            .layoutWeight(1)
            .scrollable(ScrollDirection.Horizontal)
          }
          .layoutWeight(1)
        }
        .layoutWeight(1)
        .backgroundColor('#FFFFFF')
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }
}