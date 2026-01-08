// 先定义接口（统一数据结构）
export interface NewData {
  newsId: string;
  title: string;
  newsType: string;
  imgUrl: Resource;
  reads: string;
  likes: string;
  content: string;
}


// 类实现接口，构造函数接收接口对象
@Observed
export class NewsData implements NewData {
  newsId: string;
  title: string;
  newsType: string;
  imgUrl: Resource;
  reads: string;
  likes: string;
  content: string;

  // 接收接口对象，既减少参数，又保留平铺字段
  constructor(data: NewData) {
    // 加默认值（类的核心价值）
    this.newsId = data.newsId || '0';
    this.title = data.title || '默认标题';
    this.newsType = data.newsType || '未知类型';
    this.imgUrl = data.imgUrl || $rawfile('news_image1.jpg') as Resource;
    this.reads = data.reads || '0';
    this.likes = data.likes || '0';
    this.content = data.content || '暂无内容';
  }
}