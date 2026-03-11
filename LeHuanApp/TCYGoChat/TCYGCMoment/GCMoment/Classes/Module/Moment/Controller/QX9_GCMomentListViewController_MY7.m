//
//  GCMomentListViewController.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentListViewController_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentPhotosCell_MY7.h"
#import "QX9_GCMomentSignatureCell_MY7.h"
#import "QX9_GCMomentVideoCell_MY7.h"
#import <GCPublic/GCMomentModuleService.h>
#import "QX9_GCMomentListItemHelper_MY7.h"
#import <GCPublic/GCApi+Moment.h>
#import <GCPublic/MWCache+Disk.h>
#import "TCYGCMomentSyncCenter.h"
#import "UIScrollView+YYAdd.h"
#import "QX9_GCMomentVideoCellItem_MY7.h"
#import "TCYGCApi+IM.h"

@interface QX9_GCMomentListViewController_MY7 ()<GCMomentListItemHelperProtocol, MWPageStateDelegate>
//逻辑转换实例
@property (nonatomic, strong) QX9_GCMomentListItemHelper_MY7 *itemHelper;
//表格显示数据
@property (nonatomic, strong) NSMutableArray *dataSource;
//上次刷新时间
@property (nonatomic, assign) NSTimeInterval lastRequestTime;
//重新刷新间隔
@property (nonatomic, assign) int32_t refreshInterval;
//正在播放的视频cellItem
@property (nonatomic, strong) QX9_GCMomentVideoCellItem_MY7 *playingVideoItem;
@end

@implementation QX9_GCMomentListViewController_MY7

- (void)dealloc {
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupViews];
    [self bindData];
}

/// view布局相关初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
#ifdef ENABLE_THE_SAME_CITY
    NSString *title = @"暂无动态，去同城看看";
    NSString *btnTitle = @"去同城看看";
#else
    NSString *title = @"暂无动态，去全部动态看看";
    NSString *btnTitle = @"去全部看看";
#endif
    MWPageStateMaker *pageMaker =  self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"暂无动态").image([GCMomentModuleService imageNamed:@"moment_icon_list_empty"]).backgroundColor(UIColor.clearColor);
    if (self.type == GCMomentListTypeAttention) {
        pageMaker.title(title)
                .btnSize(CGSizeMake(157, 44))
                .btnTitle(btnTitle)
                .btnBackgroundColor([UIColor colorWithHexString:@"#F53A67"])
                .btnTitleFont(GCFont_Regular(16))
                .btnTitleColor(UIColor.whiteColor)
                .btnCornerRadius(10)
                .backgroundColor(UIColor.clearColor)
                .btnAction(^(MWPageState state) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_MomentJump2TheSameCityList object:nil];
                });
    }
  
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 100+SafeArea_H)];
    [self.tableView registerClass:[QX9_GCMomentPhotosCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentSignatureCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentVideoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(5);
        make.left.right.bottom.mas_equalTo(0);
    }];
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
}

/// 数据相关初始化
- (void)bindData {
    self.refreshInterval = 60 * 5;
    [self loadCache];
    [self.tableView.mj_header beginRefreshing];
    @weakify(self);
    [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
        @strongify(self);
        if (event != GCMomentSyncEventBlock) {
            return;
        }
        __block GCMomentBaseCellItem *targetItem = nil;
        [self.dataSource enumerateObjectsUsingBlock:^(GCMomentBaseCellItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.momentId == uid) {
                targetItem = obj;
                *stop = YES;
            }
        }];
        if (targetItem) {
            [self.dataSource removeObject:targetItem];
            if (self.dataSource.count == 0) {
                [self.tableView setPageState:MWPageStateEmptyData];
            }
            [self.tableView reloadData];
        }
    }];
}

/// 请求网络数据
/// @param isLoadNext 是否为加载更多
- (void)getNetData:(BOOL)isLoadNext {
    BOOL needScrollTop = NO;
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
        self.lastRequestTime = ServerTimestamp;
    } else {
        if (self.tableView.nextPosition == 0) {
            isLoadNext = NO;
            needScrollTop = YES;
        }
    }
    @weakify(self);
    GCApi *api = [[[self.api makeDataClass:GCMomentListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentListModel *listModel = (GCMomentListModel *)response.data;
        NSArray *items = [self.itemHelper itemsTransformFromModels:listModel.items];
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
            self.tableView.mj_footer = nil;
            [self setCacheWithItems:listModel.items];
            !self.didRefreshHandler ?: self.didRefreshHandler();
        }
        [self.dataSource addObjectsFromArray:items];
        if (listModel.hasNext) {
            [self addTableViewRefreshFooter];
        }
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
        [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
        [self queryUserOnlineStatus:items];
        if (needScrollTop && self.dataSource.count > 0) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:YES];
            });
        }
        
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(response.msg);
        [self.tableView refreshFailure];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }];
    switch (self.type) {
        case GCMomentListTypeTheSameCity:
            [api getTheSameCityMomentWithPos:self.tableView.nextPosition size:20];
            self.itemHelper.businessType = GCMomentItemHelperBusinessTypeSameCity;
            break;
        case GCMomentListTypeRecommend:
            [api getLatestMomentWithPos:self.tableView.nextPosition size:20];
            self.itemHelper.businessType = GCMomentItemHelperBusinessTypeAll;
            break;
        case GCMomentListTypeAttention:
            [api getAttentionMomentWithPos:self.tableView.nextPosition size:20];
            self.itemHelper.businessType = GCMomentItemHelperBusinessTypeAttention;
            break;
        default:
            break;
    }
}

/// 添加加载更多
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

/// 加载缓存
- (void)loadCache {
    NSArray *listCache = nil;
    switch (self.type) {
        case GCMomentListTypeTheSameCity:
            listCache = MWCache.theSameCityMomentList;
            break;
        case GCMomentListTypeRecommend:
            listCache = MWCache.latestMomentList;
            break;
        case GCMomentListTypeAttention:
            listCache = MWCache.attentionMomentList;
            break;
        default:
            break;
    }
    NSArray *items = [self.itemHelper itemsTransformFromModels:listCache];
    [self.dataSource addObjectsFromArray:items];
    if (items.count > 0) {
        [self addTableViewRefreshFooter];
    }
    [self.tableView reloadData];
}

/// 设置缓存
- (void)setCacheWithItems:(NSArray<QX9_GCMomentModel_MY7 *> *)items {
    switch (self.type) {
        case GCMomentListTypeTheSameCity:
            MWCache.theSameCityMomentList = items;
            break;
        case GCMomentListTypeRecommend:
            MWCache.latestMomentList = items;
            break;
        case GCMomentListTypeAttention:
            MWCache.attentionMomentList = items;
            break;
        default:
            break;
    }
}

/// 显示在屏幕的视频动态
- (void)visibleVideoCellDisplay {
    NSArray<NSIndexPath *> *indexPaths = self.tableView.indexPathsForVisibleRows;
    __block QX9_GCMomentVideoCellItem_MY7 *targetItem = nil;
    [indexPaths enumerateObjectsUsingBlock:^(NSIndexPath * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (idx >= self.dataSource.count) {
            return;
        }
        GCMomentBaseCellItem *item = [self.dataSource objectAtIndex:obj.row];
        if ([item isKindOfClass:QX9_GCMomentVideoCellItem_MY7.class]) {
            
            GCLog(@"cell frame = (%f,%f,%f,%f) contentOffsetY=%f", item.cell.frame.origin.x, item.cell.frame.origin.y, item.cell.frame.size.width, item.cell.frame.size.height, self.tableView.contentOffset.y);
            if (item.cell.y >= self.tableView.contentOffset.y && item.cell.y <= self.tableView.contentOffset.y + self.tableView.height-TabBar_H-item.cell.height+70) {
                targetItem = (QX9_GCMomentVideoCellItem_MY7 *)item;
                GCLog(@"Find Video Cell : id = %lld", item.momentId);
                *stop = YES;
            }
        }
    }];
    if (!targetItem) {
        [self.playingVideoItem stopPlayVideo];
        self.playingVideoItem = nil;
    } else {
        if (self.playingVideoItem != targetItem) {
            [self.playingVideoItem stopPlayVideo];
            self.playingVideoItem = targetItem;
            [self.playingVideoItem startPlayVideo];
        }
    }
}

#pragma mark - Public

/// 判断是否超时需要更新
- (void)refreshIfNeed {
    if (self.lastRequestTime > 0 && (ServerTimestamp - self.lastRequestTime)/1000 > self.refreshInterval) {
        if ([self.tableView numberOfRowsInSection:0] > 0) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
            [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:YES];
        }
//        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO]; 会崩
        [self.tableView.mj_header beginRefreshing];
    }
}

#pragma mark - MWPageStateDelegate
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self.tableView.mj_header beginRefreshing];
            break;
            
        default:
            break;
    }
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.dataSource.count <= indexPath.row) {
        return UITableViewCell.new;
    }
    GCMomentBaseCellItem *item = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCMomentBaseCell_MY7 *cell = nil;
    switch (item.type) {
        case GCMomentListCellTypePhoto:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeVideo:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeSignature:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class) forIndexPath:indexPath];
            break;
        default:
            cell = QX9_GCMomentBaseCell_MY7.new;
            break;
    }
    if (indexPath.row == self.dataSource.count-1) {
        item.isShowLine = NO;
    }
    item.index = (int)indexPath.row;
    [cell reloadWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 240.f;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    [self visibleVideoCellDisplay];
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    if (decelerate) return;
    [self visibleVideoCellDisplay];
}

#pragma mark - GCMomentListItemHelperProtocol

#pragma mark - Getter

- (QX9_GCMomentListItemHelper_MY7 *)itemHelper {
    if (!_itemHelper) {
        _itemHelper = [[QX9_GCMomentListItemHelper_MY7 alloc] init];
        _itemHelper.businessType = GCMomentItemHelperBusinessTypeNone;
        _itemHelper.target = self;
    }
    return _itemHelper;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

#pragma mark - 更新在线状态

- (void)queryUserOnlineStatus:(NSArray *)item
{
    if(item.count == 0){
        return;
    }
    __block  NSMutableDictionary *users =  [NSMutableDictionary dictionary];
    [item enumerateObjectsUsingBlock:^(GCMomentBaseCellItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        users[@(obj.userId)] = @"1";
    }];
    
    //GCUserOnlineItem *onlineItem = nil;
    NSArray *ids = users.allKeys;
    
    [[GCApi.api makeCompletionHandler:^(MWResponseModel *response) {
       
        if(!response.isSuccess){
            return;
        }
        if(![response.data isKindOfClass:[NSDictionary class]]){
            return;
        }
        NSDictionary *online = response.data[@"online"];
        if(![online isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        int64_t stimestamp = [response.data[@"timestamp"] longLongValue];
        
        //WeakSelf(self)
        [self.dataSource enumerateObjectsUsingBlock:^(GCMomentBaseCellItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            //StrongSelf(self)
            
            /*
            if(online[@(obj.userId).stringValue]){
                GCUserOnlineItem *onlineItem = [[GCUserOnlineItem alloc]init];
                onlineItem.userId = obj.userId;
                onlineItem.timestamp = timestamp;
                onlineItem.onlineTime = [online[@(obj.userId).stringValue] longLongValue];
                obj.onlineItem = onlineItem;
            }*/
            NSDictionary *obDict = online[@(obj.userId).stringValue];
            GCUserOnlineItem *onlineItem = [GCUserOnlineItem generateOnlineItem:obj.userId map:obDict stimestamp:stimestamp];
            if(onlineItem){
                obj.onlineItem = onlineItem;
            }
        }];
        [self.tableView reloadData];
        
    }]queryUserOnline:ids] ;
    NSLog(@"在线状态--%@-%@",self,ids);
}

@end
