//
//  GCTabBarController.m
//  Pods
//
//  Created by apple on 2022/1/11.
//

#import "GCTabBarController.h"
#import "GCPublic.h"
#import "GCModuleService.h"
#import "GCUnreadService.h"

#import "NSObject+YYAddForKVO.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "MWAnimationView.h"
#import "LeHuanApp-Swift.h"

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
   // item.title = title;
   // item.jsonFile = jsonFile;
   // item.jsonFile = @"";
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

    //下面
    [self initTabbarNew];
    
    self.tabBar.barTintColor = UIColor.whiteColor;
    self.tabBar.shadowImage = UIImage.new;
    self.tabBar.backgroundImage = UIImage.new;
    self.tabBar.backgroundColor = UIColor.whiteColor;
    self.selectedIndex = GCTabBarItemTypeNewHome;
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
    self.tabBar.tintColor = KMainColor;
}

- (void)initTabbarNew{
    
    NSLog(@"Tabbar------非非非非非非非");
    
    LHBaseNavigationController *nav0 = [self creatNav:@"QX9_GCHomeViewController_MY7" title:@"首页" image:@"icon_lhtab_1" selImg:@"icon_lhtab_1"];
    LHBaseNavigationController *nav1 = [self creatNav:@"LHMomentViewController" title:@"动态" image:@"icon_lhtab_2" selImg:@"icon_lhtab_2"];
    LHBaseNavigationController *nav3 = [self creatNav:@"QX9_GCIMViewController_MY7" title:@"消息" image:@"icon_lhtab_3" selImg:@"icon_lhtab_3"];
    LHBaseNavigationController *nav4 = [self creatNav:@"QX9_GCMainMineViewController_MY7" title:@"我的" image:@"icon_lhtab_4" selImg:@"icon_lhtab_4"];
    self.viewControllers = @[nav0,nav1,nav3,nav4];
    
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController{
    
}

- (LHBaseNavigationController *)creatNav:(NSString *)vcName title:(NSString *)title image:(NSString *)image selImg:(NSString *)selImg
{
    UIViewController *vc = [[NSClassFromString(vcName) alloc]init];
    LHBaseNavigationController *nav = [[LHBaseNavigationController alloc]initWithRootViewController:vc];
    
    UITabBarItem *tabBarItem = [[UITabBarItem alloc]init];
    [tabBarItem setImage:[[UIImage imageNamed:image] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    [tabBarItem setSelectedImage:[[UIImage imageNamed:selImg] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    
    [tabBarItem setTitle:title];
    NSDictionary *dictHome = [NSDictionary dictionaryWithObject:KMainColor forKey:NSForegroundColorAttributeName];
    [tabBarItem setTitleTextAttributes:dictHome forState:UIControlStateSelected];
    
    NSDictionary *dictHome2 = [NSDictionary dictionaryWithObject:[UIColor colorWithHexString:@"#D0CDD8"] forKey:NSForegroundColorAttributeName];
    [tabBarItem setTitleTextAttributes:dictHome2 forState:UIControlStateNormal];
    
    nav.tabBarItem = tabBarItem;
    return nav;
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
        GCTabBarItem *homeItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeHome) title:@"首页" jsonFile:@"tab_home" image:[UIImage imageNamed:@"icon_tab_find_normal"] selectedImage:[UIImage imageNamed:@"icon_tab_find_selected"]];
        homeItem.viewController = [[LHBaseNavigationController alloc] initWithRootViewController:GCHomeModuleService.getHomeViewController];
        homeItem.businessType = GCUnreadBusinessTypeHome;
        // 动态
        GCTabBarItem *momentItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeMoment) title:@"发现" jsonFile:@"tab_moment" image:[UIImage imageNamed:@"icon_tab_moment_normal"] selectedImage:[UIImage imageNamed:@"icon_tab_moment_selected"]];
        momentItem.viewController = [[LHBaseNavigationController alloc] initWithRootViewController:GCMomentModuleService.getMomentViewController];
        momentItem.businessType = GCUnreadBusinessTypeMoment;

        // 消息
        GCTabBarItem *imItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeChat) title:@"消息" jsonFile:@"tab_im" image:[UIImage imageNamed:@"icon_tab_im_normal"] selectedImage:[UIImage imageNamed:@"icon_tab_im_selected"]];
        imItem.viewController = [[LHBaseNavigationController alloc] initWithRootViewController:GCIMModuleService.getIMViewController];
        imItem.businessType = GCUnreadBusinessTypeIM;
        // 我的
        GCTabBarItem *mineItem = [GCTabBarItem itemWithType:(GCTabBarItemTypeMine) title:@"我的" jsonFile:@"tab_mine" image:[UIImage imageNamed:@"icon_tab_mine_normal"] selectedImage:[UIImage imageNamed:@"icon_tab_mine_selected"]];
        mineItem.viewController = [[LHBaseNavigationController alloc] initWithRootViewController:GCMineModuleService.getMineViewController];
        mineItem.businessType = GCUnreadBusinessTypeMine;
//        _items = @[homeItem, momentItem, imItem, mineItem];
        _items = @[homeItem, momentItem, imItem, mineItem];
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
    [animationView attachFileName:fileName bundle:nil];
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
    
//    LHBaseNavigationController *nav3 = self.viewControllers[3];
//    if(node.num<=0){
//        nav3.tabBarItem.badgeValue = nil;
//    }else if(node.num>99){
//        nav3.tabBarItem.badgeValue = @"99+";
//    }else{
//        nav3.tabBarItem.badgeValue = [NSString stringWithFormat:@"%ld",node.num];
//    }
    
    
//    [self.tabBar setBadgeWithItemType:itemType badgedType:node.type value:node.num];
}

@end
