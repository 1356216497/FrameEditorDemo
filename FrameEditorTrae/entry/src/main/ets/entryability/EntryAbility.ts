import UIAbility from '@ohos.app.ability.UIAbility';
import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { Want } from '@ohos.app.ability.Want';
import { AbilityConstant } from '@ohos.app.ability.AbilityConstant';
import { hilog } from '@ohos.hilog';
import { BusinessError } from '@ohos.base';

// 定义日志标签
const TAG = 'FrameEditor_EntryAbility';

// 导出EntryAbility
export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    hilog.info(0x0000, TAG, 'EntryAbility onCreate');
  }

  onDestroy() {
    hilog.info(0x0000, TAG, 'EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    // 设置应用主窗口
    windowStage.loadContent('pages/index', (err: BusinessError) => {
      if (err) {
        hilog.error(0x0000, TAG, 'Failed to load content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, TAG, 'Succeeded in loading content');
    });
  }

  onWindowStageDestroy() {
    hilog.info(0x0000, TAG, 'EntryAbility onWindowStageDestroy');
  }

  onForeground() {
    hilog.info(0x0000, TAG, 'EntryAbility onForeground');
  }

  onBackground() {
    hilog.info(0x0000, TAG, 'EntryAbility onBackground');
  }
}