import router from '@ohos.router';
import { getNewsDatas,getDefaultData } from '../model/NewsDataModel'
import { NewsData } from '../model/NewsData'
import {DetailComponent} from '../component/DetailComponent'
import { fetchRemoteNewsId, pushLocalNewsId, SharedNewsState } from '../utils/HttpSyncService';

@Entry
@Component
struct NewsDetail {

  @StorageLink('NewsData') newsData: NewsData = getDefaultData()
  private newsItems: NewsData[] = getNewsDatas()
  private isPolling: boolean = true;

  build() {
    Column() {
      DetailComponent({ newsData: this.newsData })
    }
    .height("100%")
    .width("100%")
  }

  // 健壮版轮询逻辑
  private async startPolling() {
    // 双重确认 isPolling 为 true
    if (!this.isPolling) {
      this.isPolling = true;
    }

    // 用递归替代 while 循环，更稳定（避免鸿蒙异步循环兼容问题）
    const pollFunc = async () => {
      if (!this.isPolling) {
        return; // 终止递归
      }

      try {
        // 拉取远程ID
        const remoteNewsId: string = await fetchRemoteNewsId();
        console.log(`[轮询日志] 拉取到远程ID：${remoteNewsId}，本地ID：${this.newsData.newsId}`);

        // 严格判断：ID有效且不一致
        if (remoteNewsId && remoteNewsId.trim() !== '' && remoteNewsId !== this.newsData.newsId) {
          const targetNews = this.newsItems.find(item => item.newsId === remoteNewsId);
          if (targetNews) {
            this.newsData = targetNews;
            console.log(`[轮询日志] 同步成功，当前新闻：${targetNews.title}`);
          } else {
            console.warn(`[轮询日志] 未找到对应新闻，远程ID：${remoteNewsId}`);
          }
        }
      } catch (e) {
        console.error(`[轮询错误] 拉取失败：`, e);
      }

      // 延迟1.5秒后，递归调用自身，实现轮询
      setTimeout(async () => {
        await pollFunc();
      }, 1500);
    };

    // 启动递归轮询
    await pollFunc();
  }

  aboutToAppear(): void {

    this.isPolling = true;
    this.startPolling();

    if (router.getParams()) {
      // 从本机获取数据
      // const params = router.getParams();
      // const detailParams = params as NewsDetailRouterParams;
      // const newsId = detailParams.newsId;
      // // 替换 filter + [0] 为 find，直接返回第一个符合条件的元素
      // this.newsData = this.newsItems.find(item => item.newsId === newsId) || this.newsData;
    }
  }

  aboutToDisappear(): void {
    this.isPolling = false;
    console.log(`[SYNC] 页面销毁，停止轮询`);
  }

}

interface NewsDetailRouterParams {
  newsId: string; // 与传参的 key 一致，类型匹配 NewsData
}

