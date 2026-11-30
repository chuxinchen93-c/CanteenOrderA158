// feedbackIndex.ets
import router from '@ohos.router';

@Entry
@Component
struct FeedbackIndexPage {
  build() {
    Column() {
      // 导航栏
      Row() {
        Image($r('app.media.ic_backward'))
          .width(32)
          .height(32)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .padding(8)
          .onClick(() => router.back())

        Text('意见反馈')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位，使标题居中
        Text('').width(32)
      }
      .width('100%')
      .padding({ top: 16, bottom: 24, left: 16, right: 16 })
      .backgroundColor('#F0F2F5') // 页面背景色

      // 列表项
      Column({ space: 16 }) {
        this.FeedbackItem('反馈问题', () => {
          router.pushUrl({ url: 'pages/feedbackSubmit' });
        })

        this.FeedbackItem('反馈记录', () => {
          router.pushUrl({ url: 'pages/feedbackList' });
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F0F2F5') // 页面背景色
  }

  @Builder
  FeedbackItem(title: string, onClick: () => void) {
    Row() {
      Text(title)
        .fontSize(18)
        .fontColor('#333333')
        .layoutWeight(1)

      Image($r('app.media.ic_backward'))
        .width(20)
        .height(20)
        .fillColor('#CCCCCC')
        .rotate({ angle: 180 })
    }
    .width('100%')
    .height(60)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FFFFFF')
    .borderRadius(16) // 圆角
    .onClick(onClick)
  }
}