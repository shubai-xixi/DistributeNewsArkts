import { getDefaultData, getNewsDatas } from '../model/NewsDataModel'
import { NewsData } from '../model/NewsData'
import mediaQuery from '@ohos.mediaquery';
import router from '@ohos.router';
import { DetailComponent } from '../component/DetailComponent'
import { hilog } from '@kit.PerformanceAnalysisKit';

@Preview
@Entry
@Component
struct NewsMain {

  // 这里provide要改成新的全局状态
  @StorageLink('isLandscape') isLandscape: boolean = false
  @StorageProp ('NewsItems') newsItems: NewsData[] = getNewsDatas();
  // 横屏时，详情页默认展示第一条数据
  @StorageLink('NewsData') newsData: NewsData= this.newsItems[0]
  // 监听设备状态：横屏并且宽度大于1500,返回MediaQueryResult
  // private orientationListener = mediaQuery.matchMediaSync(
  //   '(min-width: 1500px) and (orientation: landscape)'
  // );
  // 新写法弃用px
  private orientationListener = mediaQuery.matchMediaSync(
    '(min-width: 520vp) and (orientation: landscape)'
  );
  private  portraitFunc = (res: mediaQuery.MediaQueryResult) => {};


  build() {
    Row() {
      // 竖屏状态下分类展示新闻列表
      Column() {
        NewsTypeComponent({ newsItems: this.newsItems })
      }
      .layoutWeight(2)

      // 横屏状态下先展示第一条新闻，后面会变化
      if (this.isLandscape) {
        Column() {
          DetailComponent({ newsData: this.newsData })
        }
        .layoutWeight(3)
      }
    }
  }

  //这个屏幕状态监听要改
  onPortrait(mediaQueryResult: mediaQuery.MediaQueryResult) {
    this.orientationListener = mediaQuery.matchMediaSync('(orientation: landscape)');
    if (mediaQueryResult.matches) {
      //旋转监听不生效，无法解决
      hilog.info(0x0000, 'DEBUG', "isLandscape: hhhhhhhhhhhhhh");
    }
    else {
      hilog.info(0x0000, 'DEBUG', "isLandscape: wwwwwwwwwwwwwwwwwwwwwwww");
    }
    this.isLandscape = mediaQueryResult.matches;
  }

  aboutToAppear() {
    this.portraitFunc = (res: mediaQuery.MediaQueryResult) => {
      this.onPortrait(res);
    };
    this.orientationListener.on('change', this.portraitFunc);
  }

  aboutToDisappear() {
    if (this.orientationListener && this.portraitFunc) {
      this.orientationListener.off('change', this.portraitFunc);
    }
  }
}

// 分类展示新闻列表 > 新闻列表组件> 新闻列表条目组件
@Component
struct NewsTypeComponent {
  @Prop newsItems: NewsData[]

  build() {
    Tabs() {
      TabContent() {
        NewsListPage({ newsItems: this.newsItems })
      }.tabBar('All')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Health')) })
      }.tabBar('Health')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Finance')) })
      }.tabBar('Finance')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Technology')) })
      }.tabBar('Technology')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Sport')) })
      }.tabBar('Sport')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Internet')) })
      }.tabBar('Internet')

      TabContent() {
        NewsListPage({ newsItems: this.newsItems.filter(item => (item.newsType == 'Game')) })
      }.tabBar('Game')
    }
    .barWidth(310)
    .barHeight(50)
    .barMode(BarMode.Scrollable)
  }
}


// 新闻列表组件
@Component
struct NewsListPage {

  @Prop newsItems: NewsData[]

  build() {
    Column() {
      List() {
        ForEach(this.newsItems, (item: NewsData) => {
          ListItem() {
            NewsListItem({ newsItem: item })
          }
        }, (item: NewsData) => item.newsId.toString())
      }
    }
    .height('100%')
  }
}

// 新闻列表条目组件
@Component
struct NewsListItem {

  @Prop newsItem: NewsData
  @StorageProp('isLandscape') isLandscape: boolean = false;
  @StorageLink('NewsData') newsData: NewsData = getDefaultData();

  build() {
    Column() {
      Row() {
        Text(this.newsItem.title)
          .fontSize(17)
          .width("55%")
          .height(80)
          .maxLines(4)
          .margin(10)

        Image(this.newsItem.imgUrl).width("35%").height(80).margin(10)
      }

      // 分割线
      Divider()
        .vertical(false)
        .color("#dbd8db")
        .strokeWidth(1)
    }
    .height(101)
    .width("100%")
    .onClick(() => {
      if (this.isLandscape) {
        // 如果为横屏则切换右侧详情页数据
        this.newsData = this.newsItem
      } else {
        this.newsData = this.newsItem
        // 如果为竖屏则跳转到详情页
        // const data = AppStorage.Get<NewData>('NewsData');
        // if (data) {
        //   hilog.info(0x0000, 'TAG', JSON.stringify(data.newsId));
        // } else {
        //   hilog.error(0x0000, 'TAG', 'NewsData is not found in AppStorage!');
        // }

        router.push(
          {
            // 跳转到指定页面
            url: 'pages/NewsDetail',
            // params: {
            //   newsId: this.newsItem.newsId  // 👈 跳转时携带的参数
            // }
          })
      }
    })
  }
}