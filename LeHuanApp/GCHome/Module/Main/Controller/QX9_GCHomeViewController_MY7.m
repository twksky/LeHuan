//
//  GCHomeViewController.m
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCHomeViewController_MY7.h"
#import "GCPublic.h"
#import "QX9_GCHomeFilterViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFSegmentView.h>

#import "QX9_GCSubHomeViewController_MY7.h"

#import "QX9_GCHomeHeaderView_MY7.h"
#import "QX9_GCHomeRollChatView_MY7.h"

#define Angle2Radian(angle) ((angle) / 180.0 * M_PI)

@interface QX9_GCHomeViewController_MY7 ()<AFPageClientDelegate,AFFakeScollViewDelegate>
/// 头部view(推荐入口、电视墙)
//@property (nonatomic, strong) QX9_GCHomeHeaderView_MY7 * headerV;

@property (nonatomic ,strong)QX9_GCHomeHeaderView_MY7 *headerTopV;
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
/** 搜索 */
@property (nonatomic, strong) UIButton *searchBtn;

/** segmentView 推荐、在线的superview*/
//@property (nonatomic, strong) UICollectionView *segmentView;
/** 推荐vc */
@property (nonatomic, strong) QX9_GCSubHomeViewController_MY7 *recommendVC;
///** 在线vc */
@property (nonatomic, strong) QX9_GCSubHomeViewController_MY7 *nearbyVC;

/// 是否首次
@property (nonatomic, assign) BOOL isFirst;

/// 是否隐藏电视墙（默认不隐藏）
@property (nonatomic, assign) BOOL isHideTVWallView;
/* 电视墙高度 59 默认不展示，等json下载回来，在去load*/
//@property(nonatomic,assign)CGFloat tvWallHeight;

// 滚动聊天
@property (nonatomic, strong)QX9_GCHomeRollChatView_MY7 *floatRollView;



@end

@implementation QX9_GCHomeViewController_MY7

#pragma mark - 生命周期
- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.hidesNavigationBar = YES;
    self.isFirst = YES;
    // 上报定位
    [self updateLocation];

    // 配置UI
    [self configSubviews];
    
    // 通知
    [self registerNotification];
//    [self test];
}

- (void)registerNotification
{
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(pageClientScrollToTop) name:GCNotification_HomePageClientToTop object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(globalConfigSuccess) name:GCNotification_RecieveGlobalConfigSuccess object:nil];
}

//- (void)test{
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [self test];
//    });
//    LHLog(@"QX9_GCHomeViewController_MY7-----test:%zd-%@",MWCache.user.userId,MWCache.user);
//}


-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    if (!self.isFirst) {
        LHLog(@" home - self.pageClient select idx :%ld ,selectedVc :%@",self.pageClient.selectedIndex,self.pageClient.selectedVc);
        if (_recommendVC) {
            LHLog(@" home - recommendVC = %@ ,recommend super:%@",self.recommendVC,[self.recommendVC parentViewController]);
        }
        switch (self.pageClient.selectedIndex) {
            case 0:
            {
                [self.recommendVC didPageClientWithType:GCHomeIndexTypeRecommend];
            }
                break;
            case 1:
            {
                [self.nearbyVC didPageClientWithType:GCHomeIndexTypeNearby];
            }
                break;
                
            default:
                break;
        }
        
        UITableView *tableview = [self.pageClient tableView];
        LHLog(@" home - pageClientScrollToTop tablewview sub :%@",tableview.subviews);
        BOOL hasCell = NO;
        for (UIView *v in tableview.subviews) {
            if ([v isKindOfClass:UITableViewCell.class]) {
                hasCell = YES;
            }
        }
        if (!hasCell) {
#if DEBUG
            /*
            [MWAlerter alertTitle:@"" msg:@"出现首页列表为空" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                
            } hideWhenTouchOutside:NO];*/
#endif
            [self.pageClient reloadData];
        }
    }
    self.isFirst = NO;
    
    
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    // 每次刷新视频卡数据
    if (_headerTopV) {
        [_headerTopV reloadFreeCardData];
    }
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
}

#pragma mark -- UI

-(void)configSubviews{
   // self.view.backgroundColor = Color(@"#EFF0F8");
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self configPageClient];
    [self perDaylocation];// 每日首次
    [self requestCheakVersion];// 升级弹窗
}



#pragma mark- lazy
// 渐变背景图

- (UIButton *)searchBtn
{
    if (!_searchBtn) {
        _searchBtn = UIButton.new;
       // _searchBtn.backgroundColor = [UIColor  colorWithHexStringString:@"#F4F4F4"];
        [_searchBtn setImage:[UIImage imageNamed:@"home_search"] forState:UIControlStateNormal];
        [_searchBtn addTarget:self action:@selector(searchClicked) forControlEvents:UIControlEventTouchUpInside];
        
        
        [self.pageClient.segmentView addSubview:_searchBtn];
        [_searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(self.pageClient.segmentView);
           // make.size.mas_equalTo(CGSizeMake(40, 23));
            make.width.equalTo(@(46));
            make.height.equalTo(@(29));
            make.right.mas_equalTo(-14);
        }];
     
    }
    return _searchBtn;
}


///初始化PageClient
- (void)configPageClient {
    // pageClient
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.style = AFPageClientStylePullItem;
    configuration.scrollBarColor = [UIColor clearColor];; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.clearColor;
    configuration.insets = UIEdgeInsetsMake(0, 10, 0, 90);
    configuration.itemSpace = 20;
    configuration.headerViewScrollEnable = YES;
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    self.pageClient.backgroundColor = [UIColor clearColor];
    [self.pageClient reloadData];
    self.pageClient.segmentView.backgroundColor = [UIColor clearColor];
    self.pageClient.scrollProxy.showsVerticalScrollIndicator = NO;
    self.pageClient.scrollProxy.fakeScrollDelegate = self;
    
   // [self searchBtn];
}

- (void)pageClientScrollToTop {
    LHLog(@" home - pageClientScrollToTop");
    
    dispatch_main_async_safe(^{
        UITableView *tableview = [self.pageClient tableView];
        [tableview setContentOffset:CGPointZero animated:NO];
        LHLog(@" home - pageClientScrollToTop tablewview sub :%@",tableview.subviews);
        [self.pageClient.scrollProxy setContentOffset:CGPointZero animated:NO];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ///出现pageClient 的cell为空的bug
            BOOL hasCell = NO;
            for (UIView *v in tableview.subviews) {
                if ([v isKindOfClass:UITableViewCell.class]) {
                    hasCell = YES;
                }
            }
            if (!hasCell) {
    #if DEBUG
                /*
                [MWAlerter alertTitle:@"出现首页列表为空" msg:@"pageClientScrollToTop" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                    
                } hideWhenTouchOutside:NO];*/
    #endif
                [self.pageClient reloadData];
            }
        });
    });
}



- (QX9_GCHomeHeaderView_MY7 *)headerTopV
{
    if(!_headerTopV){
        _headerTopV = [[QX9_GCHomeHeaderView_MY7 alloc] init];
        CGFloat headerViewHeight = [_headerTopV headerViewH:YES];
        _headerTopV.frame = CGRectMake(0, 0, Screen_W, headerViewHeight);
        WeakSelf(self);
        _headerTopV.tvWallHandler = ^(BOOL hiddenTv) {
            [weakself reloadPageClientHeaderView:hiddenTv];
        };
        _headerTopV.searchHandler = ^{
            [weakself searchClicked];
        };
    }
    return _headerTopV;
}



// 推荐vc
-(QX9_GCSubHomeViewController_MY7 *)recommendVC{
    if (!_recommendVC) {
        _recommendVC = [[QX9_GCSubHomeViewController_MY7 alloc] initWithType:GCHomeIndexTypeRecommend];
        WeakSelf(self);
        _recommendVC.didFilterActionHandle = ^(GCHomeIndexType type) {
            StrongSelf(self);
            // 点击搜索
            [self searchClicked];
        };
    }
    return _recommendVC;
}
// 在线vc
-(QX9_GCSubHomeViewController_MY7 *)nearbyVC{
    if (!_nearbyVC) {
        _nearbyVC = [[QX9_GCSubHomeViewController_MY7 alloc] initWithType:GCHomeIndexTypeNearby];
        WeakSelf(self);
        _nearbyVC.didFilterActionHandle = ^(GCHomeIndexType type) {
            StrongSelf(self);
            // 点击搜索
            [self searchClicked];
        };
    }
    return _nearbyVC;
}

- (QX9_GCHomeRollChatView_MY7 *)floatRollView
{
    if(!_floatRollView){
        
        CGFloat viewWidth = 150;
        CGFloat viewHeight = 50;
        
        CGFloat originY = self.view.frame.size.height-80-viewHeight;
        CGFloat originX = self.view.frame.size.width-16-viewWidth;
        
        
        _floatRollView = [[QX9_GCHomeRollChatView_MY7 alloc] initWithFrame:CGRectMake(originX, originY, viewWidth, viewHeight)];
        [self.view addSubview:_floatRollView];
        [self.view bringSubviewToFront:_floatRollView];
//
//        [_floatRollView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.bottom.equalTo(self.view.mas_bottom).offset(-80);
//            make.right.equalTo(self.view.mas_right).offset(-16);
//            make.height.equalTo(@(50));
//            make.width.equalTo(@(150));
//        }];
    }
    return _floatRollView;
}
    
#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
//    return 1;//隐藏在线
    return 2;
}
/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    //item.textColor = GCColor_Text4;
    //item.selectedTextColor = GCColor_Text1;
    //item.font = Fnt(16);
    //item.selectedFont = Fnt(18);
    item.backgroundColor = [UIColor clearColor];
    
    item.content = [self commonView:index select:NO];
    item.selectedContent = [self commonView:index select:YES];
    
    switch (index) {
        case 0: {
            item.childViewController = [self recommendVC];
            //item.content = @"推荐";
        }
            break;
        case 1: {
            item.childViewController = [self nearbyVC];
           // item.content = @"附近";
        }
            break;
           
        default: {
        }
            break;
    }
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
//    [pageClient.selectedVc viewWillAppear:YES];
    switch (index) {
        case 0:
        {
//            [self.nearbyVC didPageClientWithStopPlay];
            [self.nearbyVC pauseVideo];
            [self.recommendVC didPageClientWithType:GCHomeIndexTypeRecommend];
            
        }
            break;
        case 1:
        {
           // [self.recommendVC didPageClientWithStopPlay];
            [self.recommendVC pauseVideo];
            [self.nearbyVC didPageClientWithType:GCHomeIndexTypeNearby];
        }
            break;
        default:
            break;
    }
    
   
}

- (void)pageClient:(AFPageClient *)pageClient didScrollHorizontal:(UIScrollView *)scrollView
{
    //[self.segmentV reloadSegmentView:index];
}



- (UIView *)headerViewForPageClient:(AFPageClient *)pageClient {
    return self.headerTopV;
}
    
- (UIView *)commonView:(NSInteger)index select:(BOOL)select
{
    UIView *aView = UIView.new;
    aView.backgroundColor = [UIColor clearColor];
    aView.frame = CGRectMake(0, 0, 60, 26);
    
    UILabel *titleLabel = UILabel.new;
    titleLabel.backgroundColor = [UIColor clearColor];
    
    if (select) {
        titleLabel.font = Fnt(18);
        titleLabel.textColor = Color(@"#1B1B1B");
    }else{
        titleLabel.font = Fnt(18);
        titleLabel.textColor = Color(@"#333333");
    }
    [aView addSubview:titleLabel];
   
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.height.equalTo(@(18));
        make.centerX.offset(0);
    }];
    if (index == 0) {
        titleLabel.text = @"推荐";
    }else{
        titleLabel.text = @"附近";
    }
    
    UIView *dotView = UIView.new;
    dotView.backgroundColor = Color(@"#1B1B1B");
    [aView addSubview:dotView];
    GCViewRadius(dotView, 2);
    
    [dotView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(3);
        make.centerX.offset(0);
        make.width.height.equalTo(@(4));
    }];
    
    dotView.hidden = !select;
    return aView;
}

    
#pragma mark -- action
// 电视墙下载成功


// 获取全局配置成功配置
-(void)globalConfigSuccess{
   // [self reloadPageClientHeaderView];
    if (MWCache.globalConfig.search) {
       // self.searchBtn.hidden = NO;
    } else {
        /*
        if (_searchBtn) {
            _searchBtn.hidden = YES;
        }*/
    }
}


// 刷新表头高度
-(void)reloadPageClientHeaderView:(BOOL)hiddenTvWall{
   
   // BOOL hasTvWall = YES;
    CGFloat headerViewH = [_headerTopV headerViewH:hiddenTvWall];
    
    self.headerTopV.frame = CGRectMake(0, 0, Screen_W, headerViewH);

   // self.headerV.isHideTVWall = YES;
    [self.pageClient reloadData];

}
/// 更新定位
-(void)updateLocation{

}
// 搜索过滤
-(void)searchClicked{
    // mdx埋点
    
    
    QX9_GCHomeFilterViewController_MY7 *vc = [QX9_GCHomeFilterViewController_MY7 new];
    vc.hidesBottomBarWhenPushed = YES;
    [self.navigationController lh_customPushAnimationWithToVC:vc];
    WeakSelf(self);
    vc.didActionHomeFilterVCHandle = ^(GCHomeFilterViewControllerType opType) {
        // 重置/完成过滤
        StrongSelf(self);
        [self.recommendVC reloadListDataWithType:GCHomeIndexTypeRecommend];
//        [self.nearbyVC reloadListDataWithType:GCHomeIndexTypeNearby];
    };
}

// 每日定位权限访问
-(void)perDaylocation{
    
}

- (void)rollChatSuccess:(NSNotification *)notification
{
    GCUserRollChatModel *model = notification.object;
    if(![model isKindOfClass:GCUserRollChatModel.class]){
        return;
    }
    
    if(model.list.count >0){
        [self.floatRollView reload:model];
        
    }

}

#pragma mark - 接口
// 检查版本升级接口
-(void)requestCheakVersion{
   
}

- (void)requestFirstRechargeInfo{
    
}

- (void)playVideo
{
    QX9_GCSubHomeViewController_MY7 *selectVc = self.pageClient.selectedVc;
    [selectVc playVideo];
}

- (void)pauseVideo{
    QX9_GCSubHomeViewController_MY7 *selectVc = self.pageClient.selectedVc;
    [selectVc pauseVideo];
}

- (void)didScrollFinish
{
    QX9_GCSubHomeViewController_MY7 *selectVc = self.pageClient.selectedVc;
    [selectVc didScrollFinish];
}

#pragma mark - 自动播放视频

- (void)af_scrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    [self pauseVideo];
}

- (void)af_scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
    if(!decelerate) {
    
        [self playVideo];
        [self didScrollFinish];
    }
}

- (void)af_scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    [self playVideo];
    [self didScrollFinish];
    
}


#pragma mark - 获取当前index
- (NSInteger)currentIndex
{
    return self.pageClient.segmentView.current_index;
}

#pragma mark - actions

- (void)switchVc:(NSInteger)index
{
    //[self.pageClient reloadPageClient:<#(NSInteger)#>];
    [self.pageClient setSelectedIndex:index animated:YES];
}

- (UIScrollView *)superScrollView
{
    return self.pageClient.superScrollView;
}

@end
