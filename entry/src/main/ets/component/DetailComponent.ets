import { NewsData } from '../model/NewsData'
import { fetchRemoteNewsId, pushLocalNewsId, SharedNewsState } from '../utils/HttpSyncService';

@Component
export struct DetailComponent {

  @Prop newsData: NewsData;

  build() {
    Column() {
      Scroll() {
        //新闻信息详情
        NewsInfo({ newsData: this.newsData })
      }
      .flexGrow(1)
      .width("100%")

      // 新闻底部信息
      NewsBottom({ newsData: this.newsData })
    }
    .height("100%")
    .width("100%")
  }
}

@Component
struct NewsInfo {

  // 新闻详情数据,标题，点赞数量，阅读量，内容
  @Prop newsData: NewsData;

  build() {
    Column() {
      Column() {
        Text(this.newsData.title)
          .fontSize(25)
          .margin({ right: 20, left: 20, top: 10, bottom: 10 })
        Text("reads:" + this.newsData.reads + "  likes:" + this.newsData.likes)
          .fontSize(16)
          .margin({ right: 20, left: 20, bottom: 10 })
        Image(this.newsData.imgUrl)
          .margin({ bottom: 15 })
          .padding({ left: 20, right: 20,})
          .width("100%").height(180)
        Text(this.newsData.content).fontSize(18).margin({ left: 20, right: 20 })
      }.alignItems(HorizontalAlign.Start)
    }
  }

}

/**
 * 新闻详情（底部） 评论，收藏，点赞，转发到其它设备功能
 */
@Component
struct NewsBottom {
  // 可信设备列表
  // @Provide deviceList: any[] = [];
  @Prop newsData: NewsData
  // 设备管理对象
  // private deviceMag: any = null

  build() {
    Column() {
      Divider()
        .vertical(false)
        .color("#c1bdc1")
        .strokeWidth(1)
        .height(1)
        .width('100%')
        .margin({ bottom: 5 })

      Row() {
        Button("Enter a comment.       ").fontSize(15)
          .margin({ left: 20, right: 35 }).backgroundColor("#dbd8db").fontColor("#4b494b")
        Image($rawfile('icon_message.png')).width(25).height(21).margin({ right: 10 })
        Image($rawfile('icon_star.png')).width(25).height(21).margin({ right: 10 })
        Image($rawfile('icon_good.png')).width(25).height(21).margin({ right: 10 })
        Image($rawfile('icon_share.png')).width(25).height(21).margin({ right: 10 })
          .onClick(async () => {
          await this.syncOtherToCurrentState();
        });
      }
      .margin({ bottom: 5 }).height(40).width("100%")
    }
  }

  private async syncOtherToCurrentState() {
    try {
      // 1. 获取本地当前新闻ID
      const currentNewsId = this.newsData.newsId;
      // 2. 主动推送该ID到json-server（核心：让对方拉取这个最新ID）
      await pushLocalNewsId(currentNewsId);
      console.log(`[同步成功] 已推送本地当前新闻ID：${currentNewsId}，对方将同步为该状态`);
    } catch (e) {
      console.warn(`[同步失败] 推送本地新闻ID失败：${e}`);
    }
  }

}