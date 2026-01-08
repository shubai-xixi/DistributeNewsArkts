// src/main/ets/utils/HttpSyncService.ts
import http from '@ohos.net.http';

// 模拟器访问本机电脑用 10.0.2.2
const SERVER_URL = 'http://10.0.2.2:3000/currentNewsId';

// 从服务器获取当前选中的新闻ID
export async function fetchRemoteNewsId(): Promise<string> {
  const req = http.createHttp(); // 创建HTTP实例
  try {
    const res = await req.request(SERVER_URL);

    // 新增：打印 res.result 的原始值和类型（关键！确认是否为字符串）
    console.log(`[拉取响应] 状态码：${res.responseCode}，result原始值：${res.result}，result类型：${typeof res.result}`);

    // 第一步：判断状态码为200（单独判断，避免被数据类型阻塞）
    if (res.responseCode === 200) {
      let remoteState: SharedNewsState | null = null;

      // 第二步：处理 res.result（可能是字符串，手动解析为对象）
      if (typeof res.result === 'string' && res.result.trim() !== '') {
        // 字符串类型：手动解析为JSON对象
        try {
          remoteState = JSON.parse(res.result) as SharedNewsState;
        } catch (e) {
          console.error(`[拉取失败] JSON解析失败，错误：`, e);
        }
      } else if (typeof res.result === 'object' && res.result !== null) {
        // 对象类型：直接断言使用
        remoteState = res.result as SharedNewsState;
      }

      // 第三步：读取真实ID（匹配db.json的id字段）
      if (remoteState && remoteState.id) {
        console.log(`[拉取成功] 获取到新闻ID：${remoteState.id}`);
        return remoteState.id;
      } else {
        console.warn(`[拉取失败] 未从响应中提取到有效ID`);
      }
    } else {
      console.warn(`[拉取失败] 状态码非200，当前状态码：${res.responseCode}`);
    }
  } catch (e) {
    console.error(`[拉取异常] 拉取失败，错误：`, e);
  } finally {
    req.destroy();
  }

  // 兜底返回默认值
  console.log(`[拉取兜底] 返回默认ID：1`);
  return '1';
}

// 将本地选择同步到服务器
export async function pushLocalNewsId(newsId: string): Promise<void> {
  const req = http.createHttp();
  try {
    await req.request(SERVER_URL, {
      method: http.RequestMethod.PUT,
      header: { 'Content-Type': 'application/json' },
      extraData: JSON.stringify({ id: newsId })
    });
  } catch (e) {
    console.warn('Push local state failed:', e);
  } finally {
    req.destroy();
  }
}

export interface SharedNewsState{
  id: string
}