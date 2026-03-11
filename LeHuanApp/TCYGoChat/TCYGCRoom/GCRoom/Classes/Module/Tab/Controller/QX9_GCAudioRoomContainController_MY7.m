//
//  GCAudioRoomContainController.m
//  GCRoom
//
//  Created by HuanZheng on 2022/6/20.
//

#import "QX9_GCAudioRoomContainController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCRoomListViewController_MY7.h"
#import "QX9_GCRoomEntranceView_MY7.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCApi+Room.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCCreateAudioPlayRoomRootViewController_MY7.h"

@interface QX9_GCAudioRoomContainController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray<AFPageItem *> *items;
//创建/进入房间入口
@property (nonatomic, strong) QX9_GCRoomEntranceView_MY7 *createRoomView;
@end

@implementation QX9_GCAudioRoomContainController_MY7

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.createRoomView.hasMyRoom = MWCache.myAudioRoomInfo.roomId > 0;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    AFPageItem *item = [self.pageClient selectedItem];
    if (!item) {
        return;
    }
    QX9_GCRoomListViewController_MY7 *ctl = (QX9_GCRoomListViewController_MY7 *)item.childViewController;
    [ctl refreshIfNeed];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    [self setupItems];
    [self.pageClient reloadData];
    [self.view addSubview:self.createRoomView];
    [self.createRoomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(117, 34));
        make.centerX.mas_equalTo(0);
        make.bottom.mas_equalTo(-(10));
    }];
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

/// 初始化pageClient的item
- (void)setupItems {
    QX9_GCRoomListViewController_MY7 *hotCtl = [[QX9_GCRoomListViewController_MY7 alloc] init];
    hotCtl.itemType = GCRoomTabTypeElite;
    AFPageItem *hotItem = [self itemWithChildController:hotCtl content:@"热门" width:40];
    [self.items addObject:hotItem];
    
    QX9_GCRoomListViewController_MY7 *auctionCtl = [[QX9_GCRoomListViewController_MY7 alloc] init];
    auctionCtl.itemType = GCRoomTabTypeAuction;
    AFPageItem *auctionItem = [self itemWithChildController:auctionCtl content:@"拍拍" width:40];
    [self.items addObject:auctionItem];
    
    QX9_GCRoomListViewController_MY7 *blindDateCtl = [[QX9_GCRoomListViewController_MY7 alloc] init];
    blindDateCtl.itemType = GCRoomTabTypeMatchMaking;
    AFPageItem *blindDateItem = [self itemWithChildController:blindDateCtl content:@"相亲交友" width:64];
    [self.items addObject:blindDateItem];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content width:(CGFloat)width {
    AFPageItem *item = AFPageItem.new;
    UILabel *normalLabel = [[UILabel alloc] init];
    normalLabel.text = content;
    normalLabel.textColor = GCColor_Text4;
    normalLabel.textAlignment = NSTextAlignmentCenter;
    normalLabel.font = GCFont_Regular(12);
    normalLabel.frame = CGRectMake(0, 0, width, 24);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = GCColor_Text1;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Regular(12);
    selectLabel.backgroundColor = [UIColor colorWithHexString:@"#2F2F31" alpha:0.05];
    selectLabel.layer.cornerRadius = 12;
    selectLabel.layer.masksToBounds = YES;
    selectLabel.frame = CGRectMake(0, 0, width, 24);
    
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = normalLabel;
    item.selectedContent = selectLabel;
    return item;
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.items.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = [self.items objectAtIndex:index];
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    if (index > self.items.count-1) {
        return;
    }
    AFPageItem *item = self.items[index];
    QX9_GCRoomListViewController_MY7 *ctl = (QX9_GCRoomListViewController_MY7 *)item.childViewController;
    [ctl refreshIfNeed];
}

/// 手势x方向回调
- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if ((pageClient.selectedIndex == 0 && velocity.x > 0) || (pageClient.selectedIndex == 3 && velocity.x < 0)) {
        return NO;
    }
    return YES;
}

#pragma mark -Getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.itemSpace = 4;
        configuration.insets = UIEdgeInsetsMake(0, 16, 0, 16);
        configuration.showScrollBar = NO;
        configuration.backgroundColor = UIColor.clearColor;
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, Screen_H-BottomBar_H-NaviBar_H)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
        _pageClient.backgroundColor = UIColor.clearColor;
        UITableView *tableView = [_pageClient performSelector:@selector(tableView)];
        tableView.scrollEnabled = NO;
        tableView.allowsSelection = NO;
        tableView.backgroundColor = UIColor.clearColor;
        
        if (@available(iOS 13, *)) {
            tableView.automaticallyAdjustsScrollIndicatorInsets = NO;
        }
        if (@available(iOS 11.0, *)) {
            tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UICollectionView *collectionView = [_pageClient performSelector:@selector(collectionView)];
            collectionView.allowsSelection = NO;
        });
    }
    return _pageClient;
}

- (NSMutableArray<AFPageItem *> *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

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

@end
