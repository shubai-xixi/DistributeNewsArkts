import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

import distributedData from '@ohos.data.distributedData';
import distributedDeviceManager from '@ohos.distributedDeviceManager';
import { BusinessError } from '@ohos.base'; // 鸿蒙6.0：标准强类型错误

import { NewsComposition } from '../model/NewsDataModel'; // 原始数据
import { NewData } from '../model/NewsData'

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    // 👇 存原始数据（纯 JSON 兼容结构）
    AppStorage.SetOrCreate<NewData[]>('NewsItems', NewsComposition);
    AppStorage.SetOrCreate<NewData>('NewsData', NewsComposition[0]);

    // 👇 存选中的 ID（不是整个对象！）
    AppStorage.SetOrCreate<string>('NewsId', '1');

    // @Provide isLandscape: boolean = false
    AppStorage.SetOrCreate<boolean>('isLandscape',false);
    // this.initDistributedDeviceManager(); // 初始化分布式设备管理器
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/NewsMain', (err: BusinessError) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });

  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }

  private deviceManager: distributedDeviceManager.DeviceManager | null = null;

  private async initDistributedDeviceManager() {

    //硬编码
    const bundleName = "com.example.news";

    if (!this.context) {
      hilog.error(DOMAIN, 'testTag', 'Ability context is null, cannot init distributed device manager');
      return;
    }

    try {
      // 鸿蒙6.0标准用法：创建设备管理器实例
      this.deviceManager = await distributedDeviceManager.createDeviceManager(
        bundleName
      );
      hilog.info(DOMAIN, 'testTag', 'Distributed device manager initialized successfully');
    } catch (err) {
      // 捕获异常并日志输出，不阻塞应用启动
      hilog.error(
        DOMAIN,
        'testTag',
        'Failed to init distributed device manager: %{public}s',
        (err as BusinessError).message || JSON.stringify(err)
      );
    }
  }

}




// import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
// import { hilog } from '@kit.PerformanceAnalysisKit';
// import { window } from '@kit.ArkUI';
// // 1. 修正导入语句：使用 @kit.AbilityKit
// import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit';
//
// const DOMAIN = 0x0000;
//
// export default class EntryAbility extends UIAbility {
//   // 2. 创建权限管理器实例
//   private atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
//
//   // ... (onCreate, onDestroy 等生命周期方法保持不变) ...
//
//   onWindowStageCreate(windowStage: window.WindowStage): void {
//     hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
//
//     windowStage.loadContent('pages/NewsMain', (err) => {
//       if (err.code) {
//         hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
//         return;
//       }
//       hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
//     });
//
//     // 3. 取消注释，在加载页面后请求权限
//     // this.requestPermissions();
//   }
//
//   // ... (onForeground, onBackground 等其他方法) ...
//
//   /**
//    * 4. 更新请求分布式数据同步权限的方法
//    */
//   // private async requestPermissions(): Promise<void> {
//   //   const permissions: Array<Permissions> = [
//   //     'ohos.permission.DISTRIBUTED_DATASYNC',
//   //     'ohos.permission.GET_DISTRIBUTED_DEVICE_INFO'
//   //   ];
//   //
//   //   try {
//   //     hilog.info(DOMAIN, 'testTag', 'Requesting permissions: %{public}s', JSON.stringify(permissions));
//   //
//   //     const requestResult: abilityAccessCtrl.GrantRequestResult = await this.atManager.requestPermissionsFromUser(
//   //       this.context,
//   //       permissions
//   //     );
//   //
//   //     hilog.info(DOMAIN, 'testTag',
//   //       'Permission request result: %{public}s',
//   //       JSON.stringify(requestResult)
//   //     );
//   //
//   //     // requestResult.authResults 是一个数组，对应每个权限的授予结果 (0: 授权)
//   //     const allGranted = requestResult.authResults.every(result => result === 0);
//   //     if (allGranted) {
//   //       hilog.info(DOMAIN, 'testTag', 'All permissions granted.');
//   //     } else {
//   //       hilog.warn(DOMAIN, 'testTag', 'Some permissions were denied.');
//   //       // 可以在这里添加更细致的处理逻辑，例如引导用户去设置页开启
//   //     }
//   //   } catch (err) {
//   //     hilog.error(DOMAIN, 'testTag',
//   //       'Failed to request permissions. Cause: %{public}s',
//   //       JSON.stringify(err)
//   //     );
//   //   }
//   // }
// }


