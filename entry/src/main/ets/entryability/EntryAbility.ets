import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index').catch(() => console.error('轻笺首页加载失败'));
    windowStage.getMainWindow().then(async (mainWindow: window.Window) => {
      await mainWindow.setWindowBackgroundColor('#F8F6F0');
      await mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#F8F6F0', statusBarContentColor: '#303A35',
        navigationBarColor: '#F8F6F0', navigationBarContentColor: '#303A35'
      });
    }).catch(() => console.warn('系统栏样式使用默认值'));
  }
}
