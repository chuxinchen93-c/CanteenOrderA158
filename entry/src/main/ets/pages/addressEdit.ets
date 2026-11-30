import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import ApiService from '../network/ApiService';
import { Address } from '../model/Entities';
import AuthGuard from '../utils/AuthGuard';

@Entry
@Component
struct AddressEdit {
  @State address: Address = new Address();
  @State isEdit: boolean = false;
  @State isLoading: boolean = false;
  @State isDefault: boolean = false;

  async aboutToAppear() {
    const hasAuth = await AuthGuard.checkAuthAndRedirect('pages/addressEdit');
    if (!hasAuth) {
      return;
    }

    let params = router.getParams() as Record<string, string | number>;
    if (params && params.address) {
      let addrStr = params.address.toString();
      if (addrStr.startsWith('{')) {
        this.address = JSON.parse(addrStr) as Address;
        this.isDefault = this.address.isDefault;
        this.isEdit = true;
      } else {
        this.address = new Address();
        this.isDefault = false;
        this.isEdit = false;
      }
    }
  }

  async saveAddress() {
    // 验证收货人姓名
    if (!this.address.contactName || this.address.contactName.trim() === '') {
      promptAction.showToast({ message: '请输入收货人姓名', duration: 2000 });
      return;
    }

    // 验证手机号
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!this.address.contactPhone || !phoneRegex.test(this.address.contactPhone)) {
      promptAction.showToast({ message: '请输入正确的11位手机号', duration: 2000 });
      return;
    }

    // 验证详细地址
    if (!this.address.detailAddress || this.address.detailAddress.trim() === '') {
      promptAction.showToast({ message: '请输入详细地址', duration: 2000 });
      return;
    }

    this.isLoading = true;

    try {
      // ==========【修改1】同步默认地址状态（保留原逻辑，强化双向绑定） ==========
      // 原有代码：this.address.isDefault = this.isDefault;
      this.address.isDefault = this.isDefault;
      // 补充：兜底赋值userId（适配后端必填项，和ApiService规则统一）
      // 保证新增地址时 userId 有值，避免接口异常
      if (!this.address.userId) {
        this.address.userId = 1;
      }
      // ======================================================================

      let success: boolean;

      if (this.isEdit) {
        success = await ApiService.updateAddress(this.address);
      } else {
        success = await ApiService.addAddress(this.address);
      }

      if (success) {
        promptAction.showToast({ message: '保存成功', duration: 1500 });
        setTimeout(() => {
          router.back();
        }, 500);
      } else {
        promptAction.showToast({ message: '保存失败，请重试', duration: 2000 });
      }
    } catch (e) {
      console.error('保存地址失败:', e);
      promptAction.showToast({ message: '保存失败：' + (e.message || '网络错误'), duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_backward'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })
        Text(this.isEdit ? '编辑地址' : '新增地址')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(60)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      // 表单内容
      Column() {
        // 收货人
        Row() {
          Text('收货人')
            .fontSize(14)
            .fontColor('#666666')
            .width(70)
          TextInput({ placeholder: '请输入收货人姓名', text: this.address.contactName })
            .layoutWeight(1)
            .fontSize(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(0)
            .onChange((value: string) => {
              this.address.contactName = value;
            })
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 15 })

        Divider()
          .width('90%')
          .margin({ left: 85 })

        // 手机号
        Row() {
          Text('手机号')
            .fontSize(14)
            .fontColor('#666666')
            .width(70)
          TextInput({ placeholder: '请输入手机号', text: this.address.contactPhone })
            .layoutWeight(1)
            .fontSize(14)
            .type(InputType.PhoneNumber)
            .backgroundColor('#FFFFFF')
            .borderRadius(0)
            .onChange((value: string) => {
              this.address.contactPhone = value;
            })
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 15 })

        Divider()
          .width('90%')
          .margin({ left: 85 })

        // 详细地址
        Column() {
          Text('详细地址')
            .fontSize(14)
            .fontColor('#666666')
            .width(70)
            .margin({ bottom: 10 })
          TextArea({ placeholder: '请输入详细地址', text: this.address.detailAddress })
            .width('100%')
            .height(80)
            .fontSize(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(0)
            .onChange((value: string) => {
              this.address.detailAddress = value;
            })
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 15 })
        .alignItems(HorizontalAlign.Start)

        Divider()
          .width('90%')
          .margin({ left: 85 })

        // 设为默认
        Row() {
          Text('设为默认')
            .fontSize(14)
            .fontColor('#666666')
          Blank()
          Checkbox({ name: 'defaultCheckbox', group: 'defaultGroup' })
            .select(this.isDefault)
            .onChange((value: boolean) => {
              this.isDefault = value;
              // ==========【修改2】实时同步勾选状态到地址对象（优化交互） ==========
              // 原有逻辑仅在保存时赋值，现在勾选即时同步
              this.address.isDefault = value;
              // =================================================================
            })
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 15 })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .layoutWeight(1)

      // 底部保存按钮
      Row() {
        Button(this.isLoading ? '保存中...' : '保存地址')
          .fontSize(16)
          .fontColor('#FFFFFF')
          //.backgroundColor('#FF6B35')
          .backgroundColor('#1afa29')
          .borderRadius(25)
          .width('90%')
          .height(50)
          .enabled(!this.isLoading)
          .onClick(() => {
            this.saveAddress();
          })
      }
      .width('100%')
      .height(80)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FFFFFF')
      .shadow({
        radius: 10,
        color: '#20000000',
        offsetX: 0,
        offsetY: -2
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}