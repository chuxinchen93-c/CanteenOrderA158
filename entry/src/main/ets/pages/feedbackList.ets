// feedbackList.ets
import router from '@ohos.router';

interface Feedback {
  id: number;
  time: string;
  title: string;
  content: string;
}

@Entry
@Component
struct FeedbackListPage {
  @State feedbackList: Feedback[] = [
    {
      id: 1,
      time: '2026.05.27 周三 10:43:19',
      title: '问题描述',
      content: 'adfsf'
    }
  ];

  build() {
    Column() {
      // 导航栏
      Row() {
        Image($r('app.media.ic_backward'))
          .width(32)
          .height(32)
          .backgroundColor('#F0F2F5')
          .borderRadius(16)
          .padding(8)
          .onClick(() => router.back())

        Text('反馈记录')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('').width(32)
      }
      .width('100%')
      .padding({ top: 16, bottom: 16, left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      // 反馈记录列表（这次用固定宽度 + 居中，解决超出问题）
      List() {
        ForEach(this.feedbackList, (item: Feedback) => {
          ListItem() {
            Column() {
              Text(item.time)
                .fontSize(14)
                .fontColor('#000000')
                .width('100%')
                .margin({ bottom: 12 })

              Text(item.title)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#000000')
                .width('100%')
                .margin({ bottom: 12 })

              Text(item.content)
                .fontSize(16)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
          }
          // ✅ 关键修改：不设置 width，用 padding 控制边距，避免超出
          .padding({ left: 16, right: 16, top: 12 })
        }, (item: Feedback) => item.id.toString())
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F0F2F5')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F0F2F5')
  }
}