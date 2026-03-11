//
//  GCInteractionViewController.m
//  GCInteraction
//
//  Created by 桓征 on 2022/7/5.
//

#import "QX9_GCInteractionViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCInteractionVideoViewController_MY7.h"

@interface QX9_GCInteractionViewController_MY7 () <AFPageClientDelegate>
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
//头部背景
@property (nonatomic, strong) UIImageView *headerBgView;
@end

@implementation QX9_GCInteractionViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.view.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.headerBgView];
    [self.headerBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.mas_equalTo(0);
        make.height.mas_equalTo(162);
    }];

    [self configPageClient];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(selectTabChange:) name:GCNotification_SelectedTabBarItem object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(appBecomeAction:) name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.pageClient.selectedItem.childViewController viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated {
    [self.pageClient.selectedItem.childViewController viewDidDisappear:animated];
}


#pragma mark - 通知
/// tab 选择发生变化
- (void)selectTabChange:(NSNotification *)noti {
    NSNumber *tabIndex = noti.object;
    if (tabIndex.integerValue != GCTabBarItemTypeInteraction) {
        return;
    }
}

- (void)appBecomeAction:(NSNotification *)noti {
    UIViewController *currentVc = [GoChat currentVc];
    if (currentVc == self) {
    }
}


#pragma mark - pageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.insets = UIEdgeInsetsMake(0, 14, 0, 0);
    configuration.itemSpace = 20;
    configuration.backgroundColor = UIColor.clearColor;
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H - TabBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
    tableView.scrollEnabled = NO;
    tableView.allowsSelection = NO;
    tableView.backgroundColor = UIColor.clearColor;
    self.pageClient.backgroundColor = UIColor.clearColor;
    [self.pageClient reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UICollectionView *collectionView = [self.pageClient performSelector:@selector(collectionView)];
        collectionView.allowsSelection = NO;;
    });
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
#ifdef GCDEFINE_AUDIOROOM
    return 2;
#else
    return 1;
#endif
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Semibold(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
#ifdef GCDEFINE_AUDIOROOM
    switch (index) {
            // 语音
        case GCInteractionItemTypeAudio: {
            UIViewController *ctl = [GCRoomModuleService getAudioRoomListContainController];
            item.childViewController = ctl;
            item.content = @"语音";
        }
            break;
            // 视频
        case GCInteractionItemTypeVideo: {
            GCInteractionVideoViewController *ctl = [[GCInteractionVideoViewController alloc] init];
            item.childViewController = ctl;
            item.content = @"视频";
        }
        default:
            break;
    }
#else
    QX9_GCInteractionVideoViewController_MY7 *ctl = [[QX9_GCInteractionVideoViewController_MY7 alloc] init];
    item.childViewController = ctl;
    item.content = @"视频";
#endif
    return item;
}


#pragma mark - Getter

- (UIImageView *)headerBgView {
    if (!_headerBgView) {
        _headerBgView = [[UIImageView alloc] initWithImage:[GCRoomModuleService imageNamed:@"room_bg_header"]];
    }
    return _headerBgView;
}

@end

