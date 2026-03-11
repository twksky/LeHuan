//
//  GCTabBarController.m
//  Pods
//
//  Created by alfie on 2022/1/11.
//

#import "GCTabBarController.h"
#import "GCPublic.h"
#import "GCModuleService.h"
#import "GCUnreadService.h"
#import "UITabBar+GCBadge.h"
#import "NSObject+YYAddForKVO.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "MWAnimationView.h"
#import "MWCache+MemoryAndDisk.h"
#import <QxReportSDK/QXPublic.h>
#import "GCApplicationProxy.h"


#pragma mark - 🌺🌺GCTabBarItem
@interface GCTabBarItem : NSObject

/** 类型 */
@property (nonatomic, assign) GCTabBarItemType   type;

/** 标题 */
@property (nonatomic, copy) NSString             *title;

/** json动画文件 */
@property (nonatomic, copy) NSString             *jsonFile;

/** 非选中图片 */
@property (nonatomic, strong) UIImage            *image;

/** 选中图片 */
@property (nonatomic, strong) UIImage            *selectedImage;

/** 控制器 */
@property (nonatomic, strong) UIViewController   *viewController;

/** 红点业务对应的枚举 */
@property (nonatomic, assign) GCUnreadBusinessType businessType;

@end

@implementation GCTabBarItem
+ (GCTabBarItem *)itemWithType:(GCTabBarItemType)type title:(NSString *)title jsonFile:(NSString *)jsonFile image:(UIImage *)image selectedImage:(UIImage *)selectedImage {
    GCTabBarItem *item = GCTabBarItem.new;
    item.type = type;
    item.title = title;
    item.jsonFile = jsonFile;
    item.image = image;
    item.selectedImage = selectedImage;
    return item;
}
@end


#pragma mark - 🌺🌺GCTabBarController
@interface GCTabBarController () <UITabBarControllerDelegate, GCUnreadUpdateProtocol>
//正在执行josn动画的view
@property (nonatomic, strong) MWAnimationView *animationView;
@property (nonatomic, strong) UIView *currentTabBarSwappableImageView;
/** 数据源 */
@property (nonatomic, strong) NSArray <GCTabBarItem *>   *items;
@end

@implementation GCTabBarController

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    
//    UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
    self.view.backgroundColor = UIColor.whiteColor;
    self.tabBar.translucent = NO;
    self.delegate = self;
    
    

    self.viewControllers = self.makeViewControllers;

    for (int i = 0; i < self.viewControllers.count; i++) {
        GCTabBarItem *item = self.items[i];
        [[GCUnreadService shareInstance] addNodeObserver:self businessType:item.businessType];
        GCNavigationController *navCtrl = self.viewControllers[i];
        navCtrl.tabBarItem.title = item.title;
        navCtrl.tabBarItem.image = [item.image imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        navCtrl.tabBarItem.selectedImage = [item.selectedImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        [navCtrl.tabBarItem setTitleTextAttributes:@{NSForegroundColorAttributeName : GCColor_Text4, NSFontAttributeName : GCFont_Regular(10)} forState:UIControlStateNormal];
        [navCtrl.tabBarItem setTitleTextAttributes:@{NSForegroundColorAttributeName : GCColor_Text1, NSFontAttributeName : GCFont_Regular(10)} forState:UIControlStateSelected];
    }
    // iOS 13+ 使用 UITabBarAppearance 统一配置，避免首次进入时图标/标题错位（iOS 18 可复现）
    if (@available(iOS 13.0, *)) {
        UIColor *normalColor = [UIColor colorWithHexString:@"#999999"];
        UIColor *selectColor = [UIColor colorWithHexString:@"#F44185"];
        UITabBarAppearance *appearance = [[UITabBarAppearance alloc] init];
        [appearance configureWithOpaqueBackground];
        appearance.backgroundColor = UIColor.whiteColor;

        UITabBarItemAppearance *stacked = appearance.stackedLayoutAppearance; // iPhone 竖屏
        stacked.normal.titleTextAttributes = @{NSForegroundColorAttributeName: normalColor, NSFontAttributeName: GCFont_Regular(10)};
        stacked.selected.titleTextAttributes = @{NSForegroundColorAttributeName: selectColor, NSFontAttributeName: GCFont_Regular(10)};
        stacked.normal.iconColor = normalColor;
        stacked.selected.iconColor = selectColor;

        UITabBarItemAppearance *inlineApp = appearance.inlineLayoutAppearance; // iPad/横屏
        inlineApp.normal.titleTextAttributes = stacked.normal.titleTextAttributes;
        inlineApp.selected.titleTextAttributes = stacked.selected.titleTextAttributes;
        inlineApp.normal.iconColor = normalColor;
        inlineApp.selected.iconColor = selectColor;

        UITabBarItemAppearance *compactInline = appearance.compactInlineLayoutAppearance;
        compactInline.normal.titleTextAttributes = stacked.normal.titleTextAttributes;
        compactInline.selected.titleTextAttributes = stacked.selected.titleTextAttributes;
        compactInline.normal.iconColor = normalColor;
        compactInline.selected.iconColor = selectColor;

        self.tabBar.standardAppearance = appearance;
        if (@available(iOS 15.0, *)) {
            self.tabBar.scrollEdgeAppearance = appearance;
        }
        // 触发布局，确保初始状态正确
        [self.tabBar setNeedsLayout];
        [self.tabBar layoutIfNeeded];
    }
    self.tabBar.barTintColor = UIColor.whiteColor;
    self.tabBar.shadowImage = UIImage.new;
    self.tabBar.backgroundImage = UIImage.new;
    self.tabBar.backgroundColor = UIColor.whiteColor;
    self.selectedIndex = GCTabBarItemTypeHome;
    [[GCUnreadService shareInstance] getBusinessRedPointData];
    @weakify(self);
    [self.view addObserverBlockForKeyPath:GCKeyPath(self.view, frame) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        if (self.view.height != Screen_H) {
            [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(recoverCorrectFrame) object:nil];
            [self performSelector:@selector(recoverCorrectFrame) withObject:nil afterDelay:0.5];
        }
    }];
    
    // 上传sdk
    [self uploadQXLoginOrRegister];

}

- (void)dealloc {
    for (GCTabBarItem *item in self.items) {
        [[GCUnreadService shareInstance] removeNodeObserver:self businessType:item.businessType];
    }
    [self removeObserverBlocks];
}


#pragma mark - 数据
- (NSArray<GCTabBarItem *> *)items {
    if (!_items) {
        // 首页
        GCTabBarItem *homeItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeHome) title:@"缘分" jsonFile:@"tab_home" image:[GCModuleService imageNamed:@"icon_tab_find_normal"] selectedImage:[GCModuleService imageNamed:@"icon_tab_find_selected"]];
        homeItem.viewController = [[GCNavigationController alloc] initWithRootViewController:GCHomeModuleService.getHomeViewController];
        homeItem.businessType = GCUnreadBusinessTypeHome;
        // 动态
        GCTabBarItem *momentItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeMoment) title:@"动态" jsonFile:@"tab_moment" image:[GCModuleService imageNamed:@"icon_tab_moment_normal"] selectedImage:[GCModuleService imageNamed:@"icon_tab_moment_selected"]];
        momentItem.viewController = [[GCNavigationController alloc] initWithRootViewController:GCMomentModuleService.getMomentViewController];
        momentItem.businessType = GCUnreadBusinessTypeMoment;
        // 互动交友
//        GCTabBarItem *interactionItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeHome) title:@"互动交友" jsonFile:@"tab_room" image:[GCModuleService imageNamed:@"icon_tab_room_normal"] selectedImage:[GCModuleService imageNamed:@"icon_tab_room_selected"]];
//        interactionItem.viewController = [[GCNavigationController alloc] initWithRootViewController:GCInteractionModuleService.getInteractionViewController];
//        interactionItem.businessType = GCUnreadBusinessTypeRoom;
        // 消息
        GCTabBarItem *imItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeChat) title:@"消息" jsonFile:@"tab_im" image:[GCModuleService imageNamed:@"icon_tab_im_normal"] selectedImage:[GCModuleService imageNamed:@"icon_tab_im_selected"]];
        imItem.viewController = [[GCNavigationController alloc] initWithRootViewController:GCIMModuleService.getIMViewController];
        imItem.businessType = GCUnreadBusinessTypeIM;
        // 我的
        GCTabBarItem *mineItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeMine) title:@"我的" jsonFile:@"tab_mine" image:[GCModuleService imageNamed:@"icon_tab_mine_normal"] selectedImage:[GCModuleService imageNamed:@"icon_tab_mine_selected"]];
        mineItem.viewController = [[GCNavigationController alloc] initWithRootViewController:GCMineModuleService.getMineViewController];
        mineItem.businessType = GCUnreadBusinessTypeMine;
        _items = @[homeItem, momentItem, imItem, mineItem];
       // _items = @[homeItem, momentItem,interactionItem, imItem, mineItem];
    }
    return _items;
}

- (NSArray *)makeViewControllers {
    NSMutableArray *array = NSMutableArray.array;
    for (GCTabBarItem *item in self.items) {
        [array addObject:item.viewController];
    }
    return array;
}


#pragma mark - TabbarDelegate
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController {

    NSInteger index = [tabBarController.viewControllers indexOfObject:viewController];
    if (self.selectedIndex == index) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ReselectedTabBarItem object:@(index)];
    } else {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SelectedTabBarItem object:@(index)];
    }
    return YES;
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController {
    [self setAnaimationWithTabBarController:tabBarController selectViewController:viewController];
}


#pragma mark -- 旋转控制
- (BOOL)shouldAutorotate{
    return self.viewControllers[self.selectedIndex].shouldAutorotate;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations{
    return self.viewControllers[self.selectedIndex].supportedInterfaceOrientations;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation{
    return self.viewControllers[self.selectedIndex].preferredInterfaceOrientationForPresentation;
}


#pragma mark - 动画
- (void)recoverCorrectFrame {
    self.view.height = Screen_H;
}

/// 设置json动画
- (void)setAnaimationWithTabBarController:(UITabBarController *)tabBarController selectViewController:(UIViewController *)viewController {
    NSInteger index = [tabBarController.viewControllers indexOfObject:viewController];
    
    // 添加安全检查，防止index无效
    if (index == NSNotFound || index < 0) {
        NSLog(@"GCTabBarController: Invalid index for viewController");
        return;
    }
    
    NSMutableArray <UIView *>*tabBarSwappableImageViews = [NSMutableArray arrayWithCapacity:5];
    for (UIView *tempView in tabBarController.tabBar.subviews) {
        if ([tempView isKindOfClass:NSClassFromString(@"UITabBarButton")]) {
            for (UIImageView *tempImageView in tempView.subviews) {
                if ([tempImageView isKindOfClass:NSClassFromString(@"UITabBarSwappableImageView")]) {
                    [tabBarSwappableImageViews addObject:tempImageView];
                }
            }
        }
    }
    
    // 添加数组边界检查，防止iOS 26等新版本系统上的崩溃
    if (index >= tabBarSwappableImageViews.count) {
        NSLog(@"GCTabBarController: Index %ld out of bounds for tabBarSwappableImageViews count %lu", (long)index, (unsigned long)tabBarSwappableImageViews.count);
        return;
    }
    
    // 添加items数组边界检查
    if (index >= self.items.count) {
        NSLog(@"GCTabBarController: Index %ld out of bounds for items count %lu", (long)index, (unsigned long)self.items.count);
        return;
    }
    
    self.currentTabBarSwappableImageView.hidden = NO;
    [self.animationView removeFromSuperview];
    self.animationView = nil;
    
    UIView *currentTabBarSwappableImageView = tabBarSwappableImageViews[index];
    self.currentTabBarSwappableImageView = currentTabBarSwappableImageView;
    
    // animation
    CGRect frame = currentTabBarSwappableImageView.frame;
    frame.origin.x = 0;
    frame.origin.y = 0;
    
    MWAnimationView *animationView = [[MWAnimationView alloc] initWithFrame:frame];;
    animationView.contentMode = UIViewContentModeScaleAspectFill;
    NSString *fileName = self.items[index].jsonFile;
    
    // 添加文件名检查
    if (!fileName || fileName.length == 0) {
        NSLog(@"GCTabBarController: Invalid jsonFile for index %ld", (long)index);
        return;
    }
    
    [animationView attachFileName:fileName bundle:GCModuleService.assetsBundle];
    animationView.center = currentTabBarSwappableImageView.center;
    self.animationView = animationView;
    
    [currentTabBarSwappableImageView.superview addSubview:animationView];
    currentTabBarSwappableImageView.hidden = YES;
    @weakify(animationView);
    [animationView playFromProgress:0 toProgress:1 completion:^(BOOL finished) {
        @strongify(animationView);
        currentTabBarSwappableImageView.hidden = NO;
        [animationView removeFromSuperview];
        animationView = nil;
    }];
}

#pragma mark - GCUnreadUpdateProtocol
- (void)unreadNodeUpdate:(GCUnreadNode *)node {
    GCTabBarItemType itemType = GCTabBarItemTypeHome;
    for (GCTabBarItem *item in self.items) {
        if (item.businessType == node.businessType) {
            itemType = item.type;
            break;
        }
    }
    [self.tabBar setBadgeWithItemType:itemType badgedType:node.type value:node.num];
}


- (void)uploadQXLoginOrRegister
{
    GCUserModel *model = MWCache.user;
    NSDictionary *info = @{@"username":@(model.userId).stringValue,@"sex":@(MWCache.user.gender)};
    if(MWCache.appRegister && MWCache.user.isPerfectInfo){
        MWCache.appRegister = NO;
        // 第一次注册 并完善资料
        QX_SDK_REGISTER(info);
    }
    
}

@end
