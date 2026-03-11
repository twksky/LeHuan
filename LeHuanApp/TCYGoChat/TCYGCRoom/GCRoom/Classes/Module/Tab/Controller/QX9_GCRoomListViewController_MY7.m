//
//  GCRoomListViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCRoomListViewController_MY7.h"
#import "QX9_GCRoomListCollectionViewCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCRoomTabListModel_MY7.h"

#import <GCPublic/GCApi+Room.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/MWCache+Disk.h>
#import <GCPublic/MWCache+Memory.h>

@interface QX9_GCRoomListViewController_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource>
//表
@property (nonatomic, strong) UICollectionView *collectionView;
//数据
@property (nonatomic, strong) NSMutableArray *dataSource;
//上次刷新时间
@property (nonatomic, assign) NSTimeInterval lastRequestTime;
//重新刷新间隔
@property (nonatomic, assign) int32_t refreshInterval;
@end

@implementation QX9_GCRoomListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view的初始化和布局
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.bottom.mas_equalTo(0);
    }];
    self.collectionView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text5).title(@"暂时没有房间哦～").image([GCRoomModuleService imageNamed:@"room_list_empty"]).backgroundColor(UIColor.clearColor);
    
    @weakify(self);
    [self.collectionView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    self.dataSource = [NSMutableArray array];
    self.refreshInterval = 60 * 5;
    [self loadCache];
    [self.collectionView.mj_header beginRefreshing];
}

/// 加载缓存
- (void)loadCache {
    NSArray *listCache = nil;
    switch (self.itemType) {
        case GCRoomTabTypeElite:
            listCache = MWCache.roomTabHotList;
            break;
        case GCRoomTabTypeAuction:
            listCache = MWCache.roomTabAuctionList;
            break;
        case GCRoomTabTypeMatchMaking:
            listCache = MWCache.roomTabMatchMakingList;
            break;
        default:
            break;
    }
    NSArray *items = [self itemsTransformFromModels:listCache];
    [self.dataSource addObjectsFromArray:items];
    if (items.count >= 20) {
        [self addTableViewRefreshFooter];
    }
    [self.collectionView reloadData];
}

/// 设置缓存
- (void)setCacheWithItems:(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *)items {
    switch (self.itemType) {
        case GCRoomTabTypeElite:
            MWCache.roomTabHotList = items;
            break;
        case GCRoomTabTypeAuction:
            MWCache.roomTabAuctionList = items;
            break;
        case GCRoomTabTypeMatchMaking:
            MWCache.roomTabMatchMakingList = items;
            break;
        default:
            break;
    }
}

/// 获取数据
- (void)getNetData:(BOOL)isLoadNext {
    BOOL needScrollTop = NO;
    if (!isLoadNext) {
        self.collectionView.nextPosition = 0;
        self.lastRequestTime = ServerTimestamp;
    } else {
        if (self.collectionView.nextPosition == 0) {
            isLoadNext = NO;
            needScrollTop = YES;
        }
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCRoomTabListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCRoomTabListModel_MY7 *model = (QX9_GCRoomTabListModel_MY7 *)response.data;
        NSArray *items = [self itemsTransformFromModels:model.roomList];
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
            self.collectionView.mj_footer = nil;
            [self setCacheWithItems:model.roomList];
        }
        [self.dataSource addObjectsFromArray:items];
        if (model.hasNext) {
            [self addTableViewRefreshFooter];
        }
        [self.collectionView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
        [self.collectionView refreshSuccessWithNextPosition:model.nextPos];
        if (needScrollTop && self.dataSource.count > 0) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
                [self.collectionView scrollToItemAtIndexPath:indexPath atScrollPosition:UICollectionViewScrollPositionTop animated:YES];
            });
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(response.msg);
        [self.collectionView refreshFailure];
        [self.collectionView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] getRoomTabListWithType:self.itemType pos:self.collectionView.nextPosition size:20];
}

/// 数据转换
- (NSArray<QX9_GCRoomListCollectionViewCellItem_MY7 *> *)itemsTransformFromModels:(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    WeakSelf(self);
    [models enumerateObjectsUsingBlock:^(QX9_GCRoomTabListItemModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCRoomListCollectionViewCellItem_MY7 *item = [[QX9_GCRoomListCollectionViewCellItem_MY7 alloc] init];
        item.name = obj.name;
        item.itemId = obj.roomId;
        item.iconUrl = obj.icon;
        if (obj.type == GCRoomModeMatchMaking) {
            item.statusText = @"相亲交友";
            item.suspendImgName = @"room_cell_suspend_match";
        } else {
            item.statusText = @"拍拍";
            item.status = obj.auctionStatus > GCRoomAuctionStatusPrepare;
            item.suspendImgName = @"room_cell_suspend_auction";
        }
        item.onlineNums = obj.num;
        item.avatarUrls = obj.userIcon;
        item.didSelectHandler = ^(QX9_GCRoomListCollectionViewCellItem_MY7 * _Nonnull item) {
            /*
             ①预置属性
             ②front_source，前向业务渠道，STRING，（互动交友热门tab、互动交友拍拍tab、私聊站内分享、群聊站内分享）
             */
            
            switch (weakself.itemType) {
                case GCRoomTabTypeElite:
                    MWCache.roomFrontSource = @"互动交友热门tab";
                    break;
                case GCRoomTabTypeAuction:
                    MWCache.roomFrontSource = @"互动交友拍拍tab";
                    break;
                case GCRoomTabTypeMatchMaking:
                    MWCache.roomFrontSource = @"互动交友相亲tab";
                    break;
                default:
                    break;
            }
            [GCRoomModuleService enterAudioRoom:obj.roomId mode:obj.type completion:nil];
            //埋点
            NSDictionary *tabNames = @{@(GCRoomTabTypeElite):@"热门", @(GCRoomTabTypeAuction):@"拍拍", @(GCRoomTabTypeMatchMaking):@"相亲交友"};
            NSString *roomType = obj.type == GCRoomModeAuction ? @"拍拍房" : @"相亲房";
            NSInteger pageNum = item.index / 20 + 1;
        };
        [items addObject:item];
    }];
    return items;
}

/// 添加加载更多
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.collectionView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

/// 判断是否超时需要更新
- (void)refreshIfNeed {
    if (self.lastRequestTime > 0 && (ServerTimestamp - self.lastRequestTime)/1000 > self.refreshInterval) {
        if ([self.collectionView numberOfItemsInSection:0] > 0) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
            [self.collectionView scrollToItemAtIndexPath:indexPath atScrollPosition:UICollectionViewScrollPositionTop animated:YES];
        }
        [self.collectionView.mj_header beginRefreshing];
    }
}

#pragma mark - MWPageStateDelegate
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self.collectionView.mj_header beginRefreshing];
            break;
            
        default:
            break;
    }
}

/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            make.backgroundColor(UIColor.clearColor);
            break;
            
        default:
            break;
    }
}

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCRoomListCollectionViewCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_GCRoomListCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_GCRoomListCollectionViewCell_MY7.class) forIndexPath:indexPath];
    item.index = indexPath.row;
    [cell reloadCellWithItem:item];
    return cell;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0,0,30,0);
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 11;
        layout.minimumInteritemSpacing = 11;
        CGFloat width = (Screen_W - 16 * 2 - 11) / 2;
        CGFloat height = width * 136 / 166;
        layout.itemSize = CGSizeMake(width, height);
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, Screen_H-BottomBar_H-NaviBar_H-44) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.hidesFooterWhenNoMoreData = YES;
        [_collectionView registerClass:[QX9_GCRoomListCollectionViewCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCRoomListCollectionViewCell_MY7 class])];
    }
    return _collectionView;
}

@end
