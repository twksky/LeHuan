//
//  GCSubHomeViewController.m
//  GCHome
//
//  Created by pst on 2022/2/10.
//

#import "QX9_GCSubHomeViewController_MY7.h"
#import "GCPublic.h"
#import <AFPageClient/AFPageTableView.h>




#import "QX9_GCHomeActivityTableViewCell_MY7.h"
#import "QX9_GCHomeAlbumInfoCell_MY7.h"
#import "QX9_GCHomeNormalInfoViewCell_MY7.h"




static int32_t kRefreshTimes = 300000;// 刷新间隔时间 5min

@interface QX9_GCSubHomeViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,AFPageClientChildViewControllerDelegate, MWPageStateDelegate>
/// 列表
@property (nonatomic, strong)  AFPageTableView * tableView;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;
/// 显示的类型
@property (nonatomic, assign) GCHomeIndexType type;
/// banner数据
@property (nonatomic, strong) GCBannerListModel * bannerModel;
/* 当前播放的语音签名 */
@property(nonatomic,strong)GCHomeListItemModel *currentItemModel;

//playingIndexPath
@property (nonatomic,strong )QX9_GCBaseHomeTableViewCell_MY7 *currentPlayCell;

// 是否下拉刷新加载
@property (nonatomic, assign)BOOL isFooter;

// 是否第一次加载
@property (nonatomic, assign)BOOL firstPageClient;

@property (nonatomic, strong)NSMutableArray *hasUploadList;

@end

@implementation QX9_GCSubHomeViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = UIColor.clearColor;
    
    [self setupView];
    if (self.type == GCHomeIndexTypeRecommend) {
        //推荐才有banner
        [self getBannerData];
    }
    //[self loadCache];
    [self.tableView.mj_header beginRefreshing];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceiveUserBlock:) name:GCNotification_UserBlockSuccess object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(globalConfigSuccess) name:GCNotification_RecieveGlobalConfigSuccess object:nil];

    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(refreshHomeData) name:GCNotification_RefreshHomeData object:nil];

}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

#pragma mark - notification

- (void)didReceiveUserBlock:(NSNotification *)noti {
    [self.tableView.mj_header beginRefreshing];
}

// 获取全局配置成功配置
-(void)globalConfigSuccess{
    [self setPageNoDataView];
}

- (void)updateUserOnlineStatus:(NSNotification *)noti
{
    GCUserOnlineItem *onlineItem = noti.object;
    
    WeakSelf(self);
    [self.dataArr enumerateObjectsUsingBlock:^(GCHomeListItemModel*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        StrongSelf(self)
        if (obj.user.userId == onlineItem.userId) {
            obj.onlineItem = onlineItem;
            [self.tableView reloadData];
            *stop = YES;
        }
    }];
    
}

- (void)refreshHomeData
{
    [self.tableView.mj_header beginRefreshing];
}

#pragma mark -

// 点击pageClient
-(void)didPageClientWithType:(GCHomeIndexType)type{

    [self timeOutReLoadData];
    if(self.dataArr.count>0 && self.firstPageClient){
        [self playVideo];
    }
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self stopCurrentPlay];
    [self pauseVideo];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    if(self.dataArr.count>0 && self.firstPageClient){
        [self playVideo];
    }
    
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
//    if(!MWCache.user){
//        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
//            [self.tableView.mj_header beginRefreshing];
//        }]loginTourist];
//    }
}


// 超过5分钟，重新reloadheader
-(void)timeOutReLoadData{
    int64_t currentTime = [NSDate timeInterval];
    int32_t refreshTime = kRefreshTimes;
#if DEBUG
    NSString *debugRefreshTime = [[NSUserDefaults standardUserDefaults] valueForKey:@"debug_homeRefreshTime"];
    if (debugRefreshTime.length) {
        refreshTime = debugRefreshTime.intValue;
    }
#endif
    // 附近
    if (self.type == GCHomeIndexTypeRecommend) {
        int64_t lastTime = MWCache.lastRecommendRefresHeaderTime;
        
        if (lastTime == 0) {
        } else {
            if ((currentTime - lastTime) > refreshTime) {
                [self.tableView.mj_header beginRefreshing];// 刷新mjheader点时间
            }
        }
    }else{
        int64_t lastTime = MWCache.lastNearbyRefresHeaderTime;
        
        if (lastTime == 0) {
        } else {
            if ((currentTime - lastTime) > refreshTime) {
                [self.tableView.mj_header beginRefreshing];// 刷新mjheader点时间
            }
        }
        
    }
    
}
/**
 *  自定义初始化
 */
- (instancetype)initWithType:(GCHomeIndexType)type{
    if (self = [super init]) {
        self.type = type;
    }
    return self;
}

//ui设置
- (void)setupView {
    _tableView = [[AFPageTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    //    _tableView.backgroundColor = Color(@"F7F7F8");
    _tableView.backgroundColor = UIColor.clearColor;
    _tableView.delegate = self;
    _tableView.dataSource = self;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.estimatedRowHeight = 92 + 10;
    _tableView.rowHeight = UITableViewAutomaticDimension;// 这两行代码不加会导致上拉分页，tableview底部偏移
    [_tableView registerClass:QX9_GCHomeAlbumInfoCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCHomeAlbumInfoCell_MY7.class)];
    [_tableView registerClass:QX9_GCHomeNormalInfoViewCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCHomeNormalInfoViewCell_MY7.class)];
    [_tableView registerClass:QX9_GCHomeActivityTableViewCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCHomeActivityTableViewCell_MY7.class)];
    [self.view addSubview:_tableView];
    
    
    WeakSelf(self);
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.pageStateDelegate = self;
    // 设置无网络界面
    self.tableView.makePageState(MWPageStateNetworkUnreachable).backgroundColor(UIColor.clearColor).image([UIImage imageNamed:@"home_list_unnetwor"]).imageSize(CGSizeMake(129, 129))
        .btnAction(^(MWPageState state) {
            StrongSelf(self);
            [self reloadListDataWithType:self.type];
        });
    // 约束
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.bottom.mas_equalTo(-(TabBar_H));// segmentview 高度 45
    }];
    [self setExtraCellLineHidden:_tableView];
    
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self setupDataIsFooter:YES];
    }];
    self.tableView.hidesFooterWhenNoMoreData = NO;// 没有数据隐藏footer
    
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        [self setupDataIsFooter:NO];
    }];
    
}
#pragma mark- lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (NSMutableArray *)hasUploadList
{
    if (!_hasUploadList) {
        _hasUploadList = [NSMutableArray array];
    }
    return _hasUploadList;
}

- (GCApi *)api {
    return self.parentViewController.api ?: GCApi.new;
}

#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    GCHomeListItemModel *model = self.dataArr[indexPath.row];
    if (model.user.userId > 0) {
        QX9_GCBaseHomeTableViewCell_MY7 *cell = nil;
        if(model.pictures.count > 0){
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCHomeAlbumInfoCell_MY7.class) forIndexPath:indexPath];
        }else{
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCHomeNormalInfoViewCell_MY7.class) forIndexPath:indexPath];
        }
        [cell updateWithType:self.type model:model];
        WeakSelf(self)
        cell.greetHandler = ^(GCHomeListItemModel * _Nonnull item) {
            [weakself didGreetBtnWithItemModel:item];
        };
        return cell;
    }
    
    QX9_GCHomeActivityTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCHomeActivityTableViewCell_MY7.class) forIndexPath:indexPath];
    cell.model = self.bannerModel;
    
    return cell;
}
#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
    GCHomeListItemModel *model = self.dataArr[indexPath.row];
    if (model.user.userId > 0) {
        // 跳转用户详情
        UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId withFromType:GCUserDetailFromTypeHome];
        ctl.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:ctl animated:YES];
        
        /*
         ①预置属性
         ②list_name，列表名称，STRING，（推荐、附近）
         ③page_number，页码，NUMBER
         ⑤is_guild，是否是公会陪聊，BOOL
         ⑥real_au，真人认证情况，BOOL
         ⑦id_au，实人认证情况，BOOL
         ⑧gender，详情页的性别，STRING，（男、女）
         ⑨age，年龄，NUMBER
         */
        NSMutableArray *tempArr = [NSMutableArray new];
        for (GCHomeListItemModel *tempModel in self.dataArr) {
            if (tempModel.user.userId > 0) {
                [tempArr addObject:tempModel];
            }
        }
        int64_t page = 1;
        if ([tempArr containsObject:model]) {
            NSUInteger num = [tempArr indexOfObject:model];
            page = num/20 + 1;
        }
        // mdx埋点
        // 是否是公会陪聊
        BOOL isGuild = NO;
//        if (model.user.ut == GCUserTypeMember || model.user.ut == GCUserTypeLeader) {
//            isGuild = YES;
//        }
        NSString *age = [NSDate getAgeWithTimeStap:model.user.birthDay];
        NSDictionary *params = @{
            @"list_name" : self.type == GCHomeIndexTypeRecommend ? @"推荐" : @"附近",
            @"page_number" : @(page),
            @"is_guild": [NSNumber numberWithBool:isGuild],
            @"real_au": [NSNumber numberWithBool:model.user.realAuth],
            @"id_au": [NSNumber numberWithBool:model.user.idAuth],
            @"gender": model.user.gender == GCGenderTypeMale ? @"男" : @"女",
            @"age": @([age intValue])};
        
    }
    else{
        [Global_lh_Current_VC.view showmsg:(@"点击运营位")];
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    GCHomeListItemModel *model = self.dataArr[indexPath.row];
    if (model.user.userId > 0) {
        if(model.pictures > 0){
            return [QX9_GCHomeAlbumInfoCell_MY7 cellHeight];
        }else{
            return [QX9_GCHomeNormalInfoViewCell_MY7 cellHeight];
        }
    }
    
    return 64 + 10;
    
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}

- (__kindof UIScrollView *)childScrollViewForPageClient:(AFPageClient *)pageClient {
    return self.tableView;
}



#pragma mark -- GCHomeTableViewCellDelegate
// 点击搭讪/私信
- (void)didGreetBtnWithItemModel:(GCHomeListItemModel *)itemModel{
    
    // 私信
    if (itemModel.user.liked) {
        // 跳转聊天详情页
        UIViewController *vc = [GCIMModuleService getChatViewControllerWithUser:itemModel.user];
        vc.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:vc animated:YES];
    
    }
    // 搭讪
    else{
        // 发起搭讪
        [self requestSendLikeUserWithItemModel:itemModel];
        
    }
}
// 点击语音签名
-(void)didVoiceSignWithItemModel:(GCHomeListItemModel *)itemModel{
    self.currentItemModel = itemModel;
}
#pragma mark- action
/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    
    switch (state) {
        case MWPageStateEmptyData: {
            make.backgroundColor(UIColor.clearColor).title(@"没能找到你想要的人呢，放宽条件试试吧~").image([UIImage imageNamed:@"home_list_empty"]).imageSize(CGSizeMake(129, 129))
                .offset(CGPointMake(0, -80));
            if (MWCache.globalConfig.search) {
                // 设置无数据
                WeakSelf(self);
                
                UIImage*bcImage = [UIImage mwui_imageWithGradientColors:@[KMainColor,KMainColor] type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(220, 40) cornerRadiusArray:@[@20,@20,@20,@20]];
                
                make.btnTitle(@"设置搜索条件").btnBackgroundColor(GCColor_Main)
                    .btnAction(^(MWPageState state) {
                        StrongSelf(self);
                        !self.didFilterActionHandle ?: self.didFilterActionHandle(self.type);
                    }).btnBackgroundImage(bcImage);
            }
            else{
                // 设置无数据
                make.btnTitle(@"").btnBackgroundColor(UIColor.clearColor);
            }
        }
            break;
            
        default:
            break;
    }
}

// 无数据页面
-(void)setPageNoDataView{
    [self.tableView reloadPageState:MWPageStateEmptyData];
    [self.tableView reloadData];
}

// 滚动列表到顶部
-(void)scrollToListTop{
    // 滚动到顶部
    LHLog(@"%@",self.tableView);
    if (self.dataArr.count) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_HomePageClientToTop object:nil];
        });
    }
    
}
// 点击pageClient，停止播放
-(void)didPageClientWithStopPlay{
    [self stopCurrentPlay];
}
/// 停止当前播放的语音签名
-(void)stopCurrentPlay{
    if ([self.dataArr containsObject:self.currentItemModel]) {
        [MWAudioPlayer stop];
        self.currentItemModel = nil;
    }
    
}
/// 设置缓存
- (void)setCacheWithItems:(NSMutableArray<GCHomeListItemModel *> *)items {
    switch (self.type) {
            // 推荐
        case GCHomeIndexTypeRecommend:
            MWCache.homeRecommendList = items;
            break;
        case GCHomeIndexTypeNearby:
            MWCache.homeNearbyList = items;
            break;
        default:
            break;
    }
}
/// 加载缓存
- (void)loadCache {
    NSMutableArray *listCache = nil;
    switch (self.type) {
        case GCHomeIndexTypeRecommend:
            listCache = MWCache.homeRecommendList;
            break;
        case GCHomeIndexTypeNearby:
            listCache = MWCache.homeNearbyList;
            break;
        default:
            break;
    }
    
    [self.dataArr addObjectsFromArray:listCache];
    LHLog(@"--- self.dataArr addObjectsFromArray listcache %ld",listCache.count);
    
    [self.tableView reloadData];
}

// 刷新指定的cell
- (void)updateCellWithIndex:(NSInteger)index {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
    @try {
        [self.tableView beginUpdates];
        [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
        [self.tableView endUpdates];
    } @catch (NSException *exception) {
        [self.tableView reloadData];
    } @finally {
        
    }
}

// 刷新列表数据
-(void)reloadListDataWithType:(GCHomeIndexType)type{
    
    [self.tableView.mj_header beginRefreshing];
}
#pragma mark -- 接口


/**
 *  isFooter: 是否是下拉
 */
- (void)setupDataIsFooter:(BOOL)isFooter{
    
    _isFooter = isFooter;
    if (!isFooter) {
        // 停止播放
        [self stopCurrentPlay];
    }
    // 分页偏移量
    NSInteger offset = 0;
    if (isFooter) {
        offset = self.dataArr.count;
    }
    
    // 是否有活动banner
    BOOL hasActivityData = NO;
    for (GCHomeListItemModel *model in self.dataArr) {
        if (model.user.userId <= 0) {
            hasActivityData = YES;
            break;
        }
    }
    
    if (hasActivityData && self.dataArr.count > 0 && isFooter) {
        offset = self.dataArr.count - 1;
    }
    
    // 经纬度
    CGFloat latitude = 0;
    CGFloat longitude = 0;
    if (self.type == GCHomeIndexTypeNearby) {
        latitude = [MWCache.latitude floatValue];
        longitude = [MWCache.longitude floatValue];
    }
    WeakSelf(self);
    [[[self.api makeDataClass:GCHomeListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        //[self.tableView.mj_header endRefreshing];
        if (response.isSuccess) {
            // 是否下来刷新
            if (!isFooter) {
                self.tableView.nextPosition = 0;
                [self.dataArr removeAllObjects];
                // 记录刷新的时间
                if (self.type == GCHomeIndexTypeRecommend) {
                    MWCache.lastRecommendRefresHeaderTime = [NSDate timeInterval];
                }
                else if (self.type == GCHomeIndexTypeNearby){
                    MWCache.lastNearbyRefresHeaderTime = [NSDate timeInterval];
                }
            }
            GCHomeListModel *model = [GCHomeListModel yy_modelWithJSON:response.responseObject];
            
            NSMutableArray *filtArray = [[NSMutableArray alloc] init];
            [model.items enumerateObjectsUsingBlock:^(GCHomeListItemModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if (![MWCache.blockUserIds containsObject:@(obj.user.userId)]) {
                    [filtArray addObject:obj];
                }
            }];
            
            [self.dataArr addObjectsFromArray:filtArray.copy];
            LHLog(@"--- self.dataArr addObjectsFromArray %ld",filtArray.count);
            
            BOOL hasNextPage = model.items.count >= 20 ? YES : NO;
            [self.tableView refreshSuccessWithHasNextPage:hasNextPage];
           // self.tableView.nextPosition = self.dataArr.count;
            
            if (self.bannerModel.banners.count) {
                NSPredicate * pre = [NSPredicate predicateWithFormat:@"user == NULL"];
                NSArray * arr = [self.dataArr filteredArrayUsingPredicate:pre];
                BOOL hasBannerData = (arr.count > 0);
                if (!hasBannerData && self.dataArr.count >= 5) {
                    [self.dataArr insertObject:[GCHomeListItemModel new] atIndex:5];
                }
            }
            if (!isFooter){
                // 设置缓存
                //[self setCacheWithItems:model.items];
            }
            
           // [self.tableView reloadData];
            //拿到视频播放
            // 滚动到顶部
            if (!isFooter) {
                [self scrollToListTop];
            }
            [self queryUserOnlineStatus:filtArray];
        }
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataArr.count userInfo:nil];
        
        if (!isFooter) {
            [self refreshUploadConvData];
        }
        
    }]getHomeListWithType:self.type limit:20 offset:(int32_t)offset latitude:latitude longitude:longitude];
    
}

/// 获取banner数据
- (void)getBannerData {
    //获取banner
    WeakSelf(self);
    [[[self.api makeDataClass:[GCBannerListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.bannerModel = [GCBannerListModel yy_modelWithJSON:response.responseObject];
            if (self.dataArr.count >= 5 && self.bannerModel.banners.count) {
                [self.dataArr insertObject:[GCHomeListItemModel new] atIndex:5];
                [self.tableView reloadData];
            }
        }
    }] getBannerListWithType:GCBannerType_index];
}

// 发起心动
-(void)requestSendLikeUserWithItemModel:(GCHomeListItemModel *)itemModel{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            NSInteger index = [self.dataArr indexOfObject:itemModel];
            itemModel.user.liked = !itemModel.user.liked;
            [self updateCellWithIndex:index];
        }else{
           
        }
    }]setHomeListLikeUserWithUserId:itemModel.user.userId];
}


#pragma mark - 更新在线状态

- (void)queryUserOnlineStatus:(NSArray *)item
{
    
}

#pragma mark -自动播放视频

- (void)playVideo{
    
    [self pauseVideo];
    //QX9_GCBaseHomeTableViewCell_MY7 *firstCell = self.tableView.visibleCells.firstObject;
    //LHLog(@"firstCell.item.user.nickname:%@",firstCell.item.user.disPlayName);

    for (UITableViewCell  *baseCell in self.tableView.visibleCells) {
        
        if([baseCell isKindOfClass:[QX9_GCHomeActivityTableViewCell_MY7 class]]){
            continue;
        }
        QX9_GCBaseHomeTableViewCell_MY7 *cell = (QX9_GCBaseHomeTableViewCell_MY7*)baseCell;
        
        if(cell.videoItem){
           CGRect frame =  [cell.superview convertRect:cell.frame toView:GoChat.window];
            if(CGRectGetMinY(frame) > NaviBar_H){
                self.currentPlayCell = cell;
                break;
            }
        }
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if(self->_currentPlayCell){
            [self->_currentPlayCell playVideo:^(NSError * _Nonnull error) {
                
            }];
        }
    });
}

- (void)pauseVideo
{
    if(_currentPlayCell){
        [_currentPlayCell pauseVideo];
    }
}


- (void)didScrollFinish
{
    [self uploadConvData:NO];
}

#pragma mark - 上传曝光数据
// 下啦刷新上传数据
- (void)refreshUploadConvData
{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        [self uploadConvData:YES];
    });
}

- (void)uploadConvData:(BOOL)isRefresh
{
    if (isRefresh) {
        [self.hasUploadList removeAllObjects];
    }
    
    NSMutableArray *targetIds = [NSMutableArray array];
    NSMutableArray *targetLevels = [NSMutableArray array];
    
    for (UITableViewCell *baseCell in self.tableView.visibleCells) {
        
        if([baseCell isKindOfClass:[QX9_GCHomeActivityTableViewCell_MY7 class]]){
            continue;
        }
        
        QX9_GCBaseHomeTableViewCell_MY7 *cell = (QX9_GCBaseHomeTableViewCell_MY7*)baseCell;
        if (!cell.item) {
            continue;
        }
        
        if (![self isExit:self.hasUploadList userId:cell.item.user.userId]) {
            //如果不存在
           // [needUploadList addObject:cell.item];
            [targetIds addObject:@(cell.item.user.userId)];
            int32_t targetLevel = cell.item.user.grade;
            [targetLevels addObject:@(targetLevel)];
            [self.hasUploadList addObject:cell.item];
        }
        
    }
    
}

- (BOOL)isExit:(NSArray *)array userId:(BOOL)userId;
{
    BOOL exit = NO;
    for (GCHomeListItemModel *item in array) {
        if (item.user.userId == userId) {
            exit = YES;
            break;
        }
    }
    return exit;
    
}



@end
