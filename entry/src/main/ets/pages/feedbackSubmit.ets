// feedbackSubmit.ets
import router from '@ohos.router';

@Entry
@Component
struct FeedbackSubmitPage {
  // 表单数据
  @State problemDesc: string = '';
  @State contact: string = '';

  build() {
    Column() {
      // 导航栏
      Row() {
        Image($r('app.media.ic_backward'))
          .width(24)
          .height(24)
          .onClick(() => router.back())
        Text('反馈问题')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('').width(24)
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 问题描述
          Column() {
            Text('问题描述')
              .fontSize(16)
              .width('100%')
              .margin({ bottom: 8 })
            TextArea({ text: this.problemDesc, placeholder: '请详细描述您的问题（必填）' })
              .width('100%')
              .height(120)
              .fontSize(14)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value: string) => {
                this.problemDesc = value;
              })
              .maxLength(100)
              .showCounter(true)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .margin({ bottom: 12 })

          // 图片上传（简化版，只显示一个添加按钮）
          Column() {
            Text('添加图片')
              .fontSize(16)
              .width('100%')
              .margin({ bottom: 8 })
            Button('+')
              .width(80)
              .height(80)
              .backgroundColor('#f5f5f5')
              .fontColor('#999')
              .borderRadius(8)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .margin({ bottom: 12 })

          // 联系方式
          Column() {
            Text('联系方式（选填）')
              .fontSize(16)
              .width('100%')
              .margin({ bottom: 8 })
            TextInput({ text: this.contact, placeholder: '请填写联系手机' })
              .width('100%')
              .height(48)
              .fontSize(14)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value: string) => {
                this.contact = value;
              })
              .maxLength(11)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)

          // 提交按钮
          Button('提交反馈')
            .width('80%')
            .height(48)
            .margin({ top: 40 })
            .backgroundColor('#1afa29') // 你的主题色
            .fontColor(Color.White)
            .onClick(() => {
              if (!this.problemDesc) {
                // 提示用户填写问题描述
                AlertDialog.show({ message: '请填写问题描述' });
                return;
              }
              // TODO: 调用 API 提交反馈
              console.info('提交反馈：', this.problemDesc, this.contact);
              AlertDialog.show({
                message: '提交成功',
                primaryButton: {
                  value: '确定',
                  action: () => {
                    router.back(); // 提交成功后返回上一页
                  }
                }
              });
            })
        }
        .width('100%')
        .padding({ bottom: 40 })
      }
      .layoutWeight(1)
      .backgroundColor('#f5f5f5')
    }
    .width('100%')
    .height('100%')
  }
}