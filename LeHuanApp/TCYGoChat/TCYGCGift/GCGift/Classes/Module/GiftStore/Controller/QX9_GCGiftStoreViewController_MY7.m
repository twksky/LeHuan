//
//  GCGiftStoreViewController.m
//  GCGift
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCGiftStoreViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCGiftStoreListViewController_MY7.h"
#import <GCPublic/MWCache+Disk.h>
#import <GCPublic/GCGiftModel.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCApi+Gift.h>
#import <GCPublic/GCCommonDatabase.h>
#import "NSString+YYAdd.h"
#import "QX9_GCCommonProtocolView_MY7.h"

@interface QX9_GCGiftStoreViewController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
@end

@implementation QX9_GCGiftStoreViewController_MY7

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.removeOtherSameControllers = YES;
    [self setupViews];
    [self bindData];
}

- (void)setupViews {
    self.title = @"礼物商店";
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setImage:[GCMineModuleService imageNamed:@"mine_help"] forState:UIControlStateNormal];
    rightBtn.frame = CGRectMake(0, 0, 30, 30);
    [rightBtn addTarget:self action:@selector(navRightAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    self.navigationItem.rightBarButtonItem = rightItem;
    
    self.view.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
}

- (void)bindData {
    MWToast.showHud();
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loadData) name:GCNotification_SyncGiftConfigEnd object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loadData) name:GCNotification_SyncGiftConfigFail object:nil];
    [self.api syncGiftConfig];
}

- (void)loadData {
    [MWToast clear];
    [self setupItems];
    [self.pageClient reloadData];
}

/// 初始化pageClient的item
- (void)setupItems {
    if (MWCache.giftGroupList.count == 0) {
        return;
    }
    NSMutableArray *giftGroupList = [NSMutableArray arrayWithArray:MWCache.giftGroupList];
    //排序
    [giftGroupList sortUsingComparator:^NSComparisonResult(GCGiftGroupModel *  _Nonnull obj1, GCGiftGroupModel * _Nonnull obj2) {
        if (obj1.rank > obj2.rank) {
            return YES;
        } else if (obj1.rank < obj2.rank) {
            return NO;
        }
        return obj1.updateTime < obj2.updateTime;
    }];
    [giftGroupList enumerateObjectsUsingBlock:^(GCGiftGroupModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.status != GCGiftTypeNormal) {
            return;
        }
        NSArray *dataSource = [GCCommonDatabase getOnlineGiftListWithGroupType:(int32_t)obj.gId];
        if (dataSource.count == 0) {
            return;
        }
        QX9_GCGiftStoreListViewController_MY7 *storeCtl = [[QX9_GCGiftStoreListViewController_MY7 alloc] init];
        if (self.enableSendGift) {
            @weakify(self);
            storeCtl.didSelectSendGiftHandler = ^(GCGiftModel * _Nonnull model, NSUInteger count) {
                @strongify(self);
                [self sendGiftWithModel:model count:count];
            };
        } else {
            storeCtl.didSelectSendGiftHandler = self.didSelectSendGiftHandler;
        }
        storeCtl.groupId = (int32_t)obj.gId;
        storeCtl.dataSource = dataSource;
        storeCtl.groupName = obj.groupName;
        AFPageItem *item = [self itemWithChildController:storeCtl content:obj.groupName];
        [self.items addObject:item];
    }];
}

/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:self.userId conversationType:GCConversationTypeChat userIds:@[@(self.userId)]];

    @weakify(self);
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name]);
        !self.didSendGiftHandler ?: self.didSendGiftHandler(giftModel, count);
    }]makeFailureHandler:^(MWResponseModel *response) {
        if (response.msg.length > 0) {
            MWToast.showMsg(response.msg);
        }
    }] sendGiftWithReqModel:reqModel];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    CGFloat width = [content widthForFont:GCFont_Regular(12)] + 16;
    if (width < 40) {
        width = 40;
    }
    AFPageItem *item = AFPageItem.new;
    UILabel *normalLabel = [[UILabel alloc] init];
    normalLabel.text = content;
    normalLabel.textColor = [UIColor colorWithHexString:@"#3D4049"];
    normalLabel.textAlignment = NSTextAlignmentCenter;
    normalLabel.font = GCFont_Regular(12);
    normalLabel.frame = CGRectMake(0, 0, width, 21);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = UIColor.whiteColor;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Regular(12);
    selectLabel.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
    selectLabel.layer.cornerRadius = 10.5;
    selectLabel.layer.masksToBounds = YES;
    selectLabel.frame = CGRectMake(0, 0, width, 21);
    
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

/// 手势x方向回调
- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) {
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
        configuration.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        configuration.itemSpace = 6;
        configuration.insets = UIEdgeInsetsMake(0, 16, 0, 16);
        configuration.scrollBar_bottomInset = 6;
        configuration.showScrollBar = NO;
        
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H-NaviBar_H)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
        UITableView *tableView = [_pageClient performSelector:@selector(tableView)];
        tableView.scrollEnabled = NO;
        tableView.allowsSelection = NO;
        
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

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}


- (void)navRightAction
{
    [QX9_GCCommonProtocolView_MY7 showGiftProtocolView];
}

@end
