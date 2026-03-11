//
//  GCRoomMainViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCRoomMainViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCCreateAudioPlayRoomRootViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCRoomEntranceView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCAudioRoomContainController_MY7.h"
#import "TCYGCApi+Room.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCRoomMainViewController_MY7 ()<AFPageClientDelegate>
//创建/进入房间入口
@property (nonatomic, strong) QX9_GCRoomEntranceView_MY7 *createRoomView;
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
//头部背景
@property (nonatomic, strong) UIImageView *headerBgView;
@end

@implementation QX9_GCRoomMainViewController_MY7

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.createRoomView.hasMyRoom = MWCache.myAudioRoomInfo.roomId > 0;
//    self.createRoomView.hasMyRoom = MWCache.myAudioRoomInfo.roomId > 0 || MWCache.myAudioRoomInfo.status == GCRoomStatusInReview;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.headerBgView];
    [self.headerBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.mas_equalTo(0);
        make.height.mas_equalTo(162);
    }];

    [self configPageClient];
    [self.view addSubview:self.createRoomView];
    [self.createRoomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(117, 34));
        make.centerX.mas_equalTo(0);
        make.bottom.mas_equalTo(-10);
    }];
    [self getMyRoomInfo];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(selectTabChange:) name:GCNotification_SelectedTabBarItem object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(appBecomeAction:) name:UIApplicationDidBecomeActiveNotification object:nil];
}

/// 获取我的房间信息
- (void)getMyRoomInfo {
    @weakify(self);
    [[[self.api makeDataClass:GCAudioPlayRoomDataInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            GCAudioPlayRoomDataInfoModel *model = response.data;
            MWCache.myAudioRoomInfo = model.info;
            self.createRoomView.hasMyRoom = model.info.roomId > 0;
        }
    }] getAudioPlayRoomInfoWithOwnerId:MWCache.user.userId];
}

/// tab 选择发生变化
- (void)selectTabChange:(NSNotification *)noti {
//    NSNumber *tabIndex = noti.object;
//    if (tabIndex.integerValue != GCTabBarItemTypeInteraction) {
//        return;
//    }
}

- (void)appBecomeAction:(NSNotification *)noti {
    UIViewController *currentVc = [GoChat currentVc];
    if (currentVc == self) {
    }
}

/// 点击事件
- (void)createRoomAction {
    NSString *btnName = NoneNullString(self.createRoomView.showText);
    if (MWCache.myAudioRoomInfo.roomId > 0) {
        [GCRoomModuleService enterAudioRoom:MWCache.myAudioRoomInfo.roomId mode:MWCache.myAudioRoomInfo.type completion:nil];
    } else if (MWCache.myAudioRoomInfo.status == GCRoomStatusInReview) {
        //审核中，需要拉取下数据
        WeakSelf(self);
        [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCAudioPlayRoomDataInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            // 缓存房间信息
            if (response.isSuccess) {
                GCAudioPlayRoomDataInfoModel *infoModel = response.data;
                QX9_GCAudioPlayRoomInfoModel_MY7 *model = infoModel.info;
                MWCache.myAudioRoomInfo = model;
                if (model.roomId > 0) {
                    [GCRoomModuleService enterAudioRoom:MWCache.myAudioRoomInfo.roomId mode:MWCache.myAudioRoomInfo.type completion:nil];
                } else {
                    QX9_GCCreateAudioPlayRoomRootViewController_MY7 *vc = QX9_GCCreateAudioPlayRoomRootViewController_MY7.new;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }

        }] getAudioPlayRoomInfoWithOwnerId:MWCache.user.userId];
    } else {
        if (!MWCache.user.idAuth || !MWCache.user.realAuth) {
            UIViewController *vc = [GCIMModuleService getAuthViewControllerWithCreateAuthType:GCCreateAuthTypeAudioRoom];
            [self.navigationController pushViewController:vc animated:YES];
            return;
        }
        QX9_GCCreateAudioPlayRoomRootViewController_MY7 *vc = QX9_GCCreateAudioPlayRoomRootViewController_MY7.new;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

/// 配置pageClient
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
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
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
    return 1;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Semibold(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    QX9_GCAudioRoomContainController_MY7 *ctl = [[QX9_GCAudioRoomContainController_MY7 alloc] init];
    item.childViewController = ctl;
    item.content = @"语音";
    return item;
}

#pragma mark - Getter

- (QX9_GCRoomEntranceView_MY7 *)createRoomView {
    if (!_createRoomView) {
        _createRoomView = [[QX9_GCRoomEntranceView_MY7 alloc] initWithFrame:CGRectZero];
        _createRoomView.hasMyRoom = NO;
        @weakify(self);
        _createRoomView.didClickHandler = ^{
            @strongify(self);
            [self createRoomAction];
        };
    }
    return _createRoomView;
}

- (UIImageView *)headerBgView {
    if (!_headerBgView) {
        _headerBgView = [[UIImageView alloc] initWithImage:[GCRoomModuleService imageNamed:@"room_bg_header"]];
    }
    return _headerBgView;
}

@end
