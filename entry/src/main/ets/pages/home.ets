import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import ApiService from '../network/ApiService';
import AppStorage from '../utils/AppStorage';
import { Banner, Dish } from '../model/Entities';
import AuthGuard from '../utils/AuthGuard';

@Entry
@Component
struct Home {
  @State banners: Banner[] = [];
  @State categories: string[] = ['全部', '家常','主食', '荤菜', '素菜', '烧烤','面食','小吃'];
  @State selectedCategory: string = '全部';
  @State dishes: Dish[] = [];
  @State isLoading: boolean = false;
  @State currentBannerIndex: number = 0;
  @State cartCount: number = 0;
  @State isLoggedIn: boolean = false;


  async aboutToAppear() {
    this.checkLoginStatus();
    this.loadData();
  }

  aboutToDisappear() {
  }

  async onPageShow() {
    this.checkLoginStatus();
    this.loadCartCount();
  }

  async checkLoginStatus() {
    this.isLoggedIn = await AuthGuard.isLoggedIn();
  }

  async loadCartCount() {
    try {
      let cartList = await ApiService.getCartList();
      let total = 0;
      cartList.forEach(item=>{
        total += item.quantity;
      })
      this.cartCount = total;
    } catch (e) {
    }
  }

  async loadData() {
    this.isLoading = true;
    try {
      let bannerList = await ApiService.getBannerList();
      this.banners = bannerList;

      let dishList = await ApiService.getDishList();
      this.dishes = dishList;

      let cartList = await ApiService.getCartList();
      this.cartCount = cartList.length;
    } catch (e) {
      promptAction.showToast({ message: '加载数据失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  getFilteredDishes(): Dish[] {
    if (this.selectedCategory === '全部') {
      return this.dishes;
    }
    return this.dishes.filter(dish => dish.category === this.selectedCategory);
  }

  async goToOrder() {
    const loggedIn = await AuthGuard.isLoggedIn();
    if (!loggedIn) {
      AuthGuard.setRedirectUrl('pages/order');
      router.pushUrl({ url: 'pages/login' });
    } else {
      router.pushUrl({ url: 'pages/order' });
    }
  }

  async goToCart() {
    const loggedIn = await AuthGuard.isLoggedIn();
    if (!loggedIn) {
      AuthGuard.setRedirectUrl('pages/cart');
      router.pushUrl({ url: 'pages/login' });
    } else {
      router.pushUrl({ url: 'pages/cart' });
    }
  }

  build() {
    Column() {
      Row() {
        Text('食堂订餐')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          //.fontColor($r('app.color.color_primary'))
          .fontColor('#1afa29')

        Blank()

        if (this.isLoggedIn) {
          //Image($r('app.media.ic_my'))
          Image($r('app.media.my'))
            .width(28)
            .height(28)
            .onClick(() => {
              router.pushUrl({ url: 'pages/mine' });
            })
            .margin({ right: 15 })
        } else {
          Text('登录')
            .fontSize(16)
            .fontColor($r('app.color.color_primary'))
            .onClick(() => {
              AuthGuard.setRedirectUrl('pages/home');
              router.pushUrl({ url: 'pages/login' });
            })
            .margin({ right: 15 })
        }

        Badge({
          count: this.cartCount,
          style: { badgeSize: 16,
            badgeColor: $r('app.color.color_primary') },
          position: BadgePosition.Right
        }) {
          //Image($r('app.media.ic-cart'))
          Image($r('app.media.cart'))
            .width(28)
            .height(28)
        }

        .onClick(() => {
          this.goToCart();
        })
      }
      .width('100%')
      .height(60)
      .padding({ left: 15, right: 15 })
      .backgroundColor($r('app.color.page_bg'))

      Scroll() {
        Column() {
          if (this.banners && this.banners.length > 0) {
            Swiper() {
              ForEach(this.banners, (banner: Banner, index: number) => {
                // 原代码使用 banner.image 动态加载
                //  Image(banner.image)
                // 修改：替换为三张静态图片
                if (index === 0) {
                  Image($r('app.media.picture1'))
                    .width('100%')
                    .height(180)
                    .objectFit(ImageFit.Cover)
                } else if (index === 1) {
                  Image($r('app.media.picture2'))
                    .width('100%')
                    .height(180)
                    .objectFit(ImageFit.Cover)
                } else {
                  Image($r('app.media.picture3'))
                    .width('100%')
                    .height(180)
                    .objectFit(ImageFit.Cover)
                }
              })
            }
            .width('100%')
            .height(180)
            .autoPlay(true)
            .interval(3000)
            .indicator(true)
            .loop(true)
            .onChange((index: number) => {
              this.currentBannerIndex = index;
            })
          } else {
            Image($r('app.media.icon'))
              .width('100%')
              .height(180)
              .objectFit(ImageFit.Cover)
          }

          Column() {
            Text('美食分类')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .padding({ left: 15, top: 15, bottom: 10 })

            Scroll() {
              Row() {
                ForEach(this.categories, (category: string) => {
                  Column() {
                    Text(category)
                      .fontSize(14)
                      .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')
                      .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                      //.backgroundColor(this.selectedCategory === category ? '#FF6B35' : '#F5F5F5')

                      .backgroundColor(this.selectedCategory === category ? '#1afa29' : '#F5F5F5')
                      .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')

                      .borderRadius(20)
                  }
                  .margin({ right: 10 })
                  .onClick(() => {
                    this.selectedCategory = category;
                  })
                })
              }
              .padding({ left: 15, right: 15 })
            }
            .align(Alignment.Top)
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')

          Column() {
            Text('推荐菜品')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .padding({ left: 15, top: 15, bottom: 10 })

            Grid() {
              ForEach(this.getFilteredDishes(), (dish: Dish) => {
                GridItem() {
                  this.DishCard(dish)
                }
              })
            }
            .width('100%')
            // .columnsTemplate('1fr 1fr') // 原2列布局
            .columnsTemplate('1fr 1fr 1fr') // 修改：改为3列布局
            // .columnsGap(10) // 原列间距
            .columnsGap(12) // 修改：增大列间距，避免内容拥挤
            // .rowsGap(10) // 原行间距
            .rowsGap(12) // 修改：增大行间距，和列间距保持统一
            .padding({ left: 15, right: 15 })
            .height(this.getFilteredDishes().length > 0 ? Math.ceil(this.getFilteredDishes().length / 3) * 220 : 200)
          } // 修改：适配3列后的高度计算
          .width('100%')
          .backgroundColor('#FFFFFF')
          .margin({ top: 10 })
        }
        .width('100%')
      }
      .align(Alignment.Top)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)

      Row() {
        //this.BottomNavItem('首页', $r('app.media.ic_home'), true, () => {})
        this.BottomNavItem('首页', $r('app.media.home'), true, () => {})


        //this.BottomNavItem('订单', $r('app.media.ic_order'), false, () => {
        this.BottomNavItem('订单', $r('app.media.order'), false, () => {

          this.goToOrder();
        })

        Badge({
          count: this.cartCount,
          position: BadgePosition.RightTop,
          style: { badgeSize: 16,
            badgeColor: $r('app.color.color_primary')},
        }) {
          //this.BottomNavItem('购物车', $r('app.media.ic_cart'), false, () => {
          this.BottomNavItem('购物车', $r('app.media.cart'), false, () => {
            router.pushUrl({ url: 'pages/cart' });
          })
        }

        //this.BottomNavItem('我的', $r('app.media.ic_my'), false, () => {
        this.BottomNavItem('我的', $r('app.media.my'), false, () => {
          router.pushUrl({ url: 'pages/mine' });
        })
      }
      .width('100%')
      .height(60)
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.SpaceEvenly)
      .alignItems(VerticalAlign.Center)
      .shadow({
        radius: 10,
        color: '#10000000',
        offsetX: 0,
        offsetY: -2
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')


  }

  @Builder
  DishCard(dish: Dish) {
    Column() {
      Image(dish.imageUrl || $r('app.media.icon'))
        .width('100%')
        .height(120)
        // .borderRadius({ topLeft: 10, topRight: 10 }) // 原圆角
        .borderRadius({ topLeft: 15, topRight: 15 }) // 修改：增大顶部圆角，更柔和

      Text(dish.name)
        .fontSize(14)
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .padding({ left: 8, right: 8, top: 8 })

      Row() {
        Text('¥' + dish.price)
          .fontSize(16)
          // .fontColor('#FF6B35') // 原橙色价格
          .fontColor('#1afa29') // 修改为绿色价格
          .fontWeight(FontWeight.Bold)

        Blank()

        Image($r('app.media.add'))
          .width(24)
          .height(24)
          // .fillColor('#FF6B35') // 原橙色加号
          .fillColor('#1afa29') // 修改为绿色加号
          .onClick(() => {
            this.addToCart(dish);
          })
      }
      .width('100%')
      .padding({ left: 8, right: 8, bottom: 8 })
    }
    .width('100%')
    // .backgroundColor('#FFFFFF') // 原白色卡片底色
    .backgroundColor('#FFF8E8') // 修改：改为浅米色底色
    // .borderRadius(10) // 原整体圆角
    .borderRadius(15) // 修改：增大整体圆角，风格更统一
    .shadow({
      // radius: 5, // 原阴影大小
      radius: 8, // 修改：增大阴影半径，卡片更立体
      color: '#20000000', // 修改：加深阴影颜色，层次感更强
      offsetX: 0,
      // offsetY: 2 // 原阴影偏移
      offsetY: 3 // 修改：增大阴影偏移，立体感更强
    })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/dishDetail',
        params: { dishId: dish.id }
      });
    })
  }

  @Builder
  BottomNavItem(title: string, icon: Resource, isSelected: boolean, onClickHandler: () => void) {
    Column() {
      Image(icon)
        .width(26)
        .height(26)
        //.fillColor(isSelected ? '#FF6B35' : '#999999')
        .fillColor(isSelected ? '#1afa29' : '#999999') // 修改为绿色选中色


      Text(title)
        .fontSize(12)
        //.fontColor(isSelected ? '#FF6B35' : '#999999')
        .fontColor(isSelected ? '#1afa29' : '#999999') // 修改为绿色选中色
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(onClickHandler)
  }

  async addToCart(dish: Dish) {
    const loggedIn = await AuthGuard.isLoggedIn();
    if (!loggedIn) {
      AuthGuard.setRedirectUrl('pages/home');
      router.pushUrl({ url: 'pages/login' });
      return;
    }
    try {
      let success = await ApiService.addToCart(dish.id, 1);
      if (success) {
        this.cartCount++;
        promptAction.showToast({ message: '已添加到购物车', duration: 1500 });
      }
    } catch (e) {
      promptAction.showToast({ message: '添加失败', duration: 1500 });
    }
  }

}