//
//  GCHomeViewController.m
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCHomeViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHomeFilterViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFSegmentView.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCSubHomeViewController_MY7.h"
#import <GCPublic/GCHomeModuleService.h>
//#import "QX9_GCHomeHeaderView_MY7.h"
#import "QX9_GCNewerHomeHeaderView_MY7.h"
#import <GCPublic/QX9_GCLocationManager_MY7.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GCVersionCheckModel.h>
#import <GCPublic/QX9_GCEventUploadUtil_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <GCPublic/GCHomeTVFileModel.h>
#import "QX9_GCHomeRollChatView_MY7.h"
#import "GCApplicationProxy+Push.h"
#import "GCRechargeModel.h"
#import "QX9_GCHomeFirstRechargeView_MY7.h"
#import "QX9_GCCommonProtocolView_MY7.h"
#import "QX9_GCFreeCardModel_MY7.h"
#import "QX9_GCMaleNewerAlertView_MY7.h"

#define Angle2Radian(angle) ((angle) / 180.0 * M_PI)

@interface QX9_GCHomeViewController_MY7 ()<AFPageClientDelegate,AFFakeScollViewDelegate>
/* 背景图 */
@property(nonatomic,strong)UIImageView *headBgImg;
/// 头部view(推荐入口、电视墙)
//@property (nonatomic, strong) QX9_GCHomeHeaderView_MY7 * headerV;

@property (nonatomic ,strong)QX9_GCNewerHomeHeaderView_MY7 *headerTopV;
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
/** 搜索 */
@property (nonatomic, strong) UIButton *searchBtn;
/** 红包（任务） */
@property (nonatomic, strong) UIButton *taskBtn;
/** segmentView 推荐、在线的superview*/
@property (nonatomic, strong) UICollectionView *segmentView;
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

// 首充有礼
@property (nonatomic, strong)QX9_GCHomeFirstRechargeView_MY7 *firstRechargeView;

/* 电视墙资源下载成功标志 */
//@property(nonatomic,assign)BOOL isTVFileDownloadSuccess;
@end

@implementation QX9_GCHomeViewController_MY7

#pragma mark - 生命周期
- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [[GCApplicationProxy applicationProxy] setRegistrationId];
    // debug环境给H5调试电视墙输出日志使用
//    self.tvWallHeight = (Screen_W - 16 * 2.0)/(1029.0/177.0);
//#if DEBUG
//    BOOL isOn = [[NSUserDefaults.standardUserDefaults valueForKey:@"tvwalldebug_switch"] boolValue];
//    self.tvWallHeight = isOn ? Screen_H * 0.7 : 59;
//#endif
    
    self.hidesNavigationBar = YES;
    self.isFirst = YES;
    // 上报定位
    [self updateLocation];

    // 配置UI
    [self configSubviews];
    
    // 签到弹窗
   // [GCMineModuleService showSignInAlertIsAuto:YES isShowHud:NO successBlk:nil];
    
    // 通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didChangeRtcMatchStatus:) name:GCNotification_DidChangeRtcMatchStatus object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(pageClientScrollToTop) name:GCNotification_HomePageClientToTop object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(globalConfigSuccess) name:GCNotification_RecieveGlobalConfigSuccess object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rollChatSuccess:) name:GCNotification_RollChatSuccess object:nil];
    

    //任务红包领取
    [MWAlerter showTaskRedPackageAlert];
    // 获取首充数据
    [self loadHomeCommonAlert];
    //[self requestFreeCardInfo];
}


// 首页弹窗处理
- (void)loadHomeCommonAlert
{
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
       // [MWAlerter showTaskRedPackageAlert];
        // 获取首充数据
        [self requestFirstRechargeInfo];
        [MWAlerter showOneKeyAccostAlert];
        
        [QX9_GCCommonProtocolView_MY7 showMalePayProtocolView];
        
        [self requestFreeCardInfo];
    });
}

#pragma mark - 网络请求

- (void)requestFreeCardInfo
{
    // 女用户不处理
    if(MWCache.user.isFemale) {
        return;
    }
    
   // WeakSelf(self)
    [[[GCApi.api makeDataClass:QX9_GCFreeCardModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFreeCardModel_MY7 *model = response.data;
        
        if ([self isShowMaleAlert] && (model.hasFreeChatCard || model.hasFreeVideoCard) ) {
            [QX9_GCMaleNewerAlertView_MY7 showAlertWithModel:model handler:^(NSInteger index) {
                
            }];
        }
    }] requestFreeCardInfo];
}
- (BOOL)isShowMaleAlert
{
    int32_t index = MWCache.lastMaleTimeIndex;
    NSArray *timeList = @[@(10),@(30),@(120)];
    // 时间秒
    int32_t spaceTime = 0;
    if (index > 2) {
        spaceTime = 120;
    }else{
        spaceTime = [timeList[index] intValue];
    }
   
    spaceTime = spaceTime*60;
    
    if (MWCache.lastMaleNewerAlertTime <= 0) {
       
        [self addIndex];
        return  YES;
    }
    
    
    int64_t timeVal = (MWCache.lastMaleNewerAlertTime - ServerTimestamp)/1000;
    
    if (timeVal > spaceTime) {
        [self addIndex];
        return YES;
    }
    return NO;
    
}

- (void)addIndex
{
    MWCache.lastMaleNewerAlertTime = ServerTimestamp;
    int32_t currentIndex = MWCache.lastMaleTimeIndex;
    if (currentIndex < 2) {
        currentIndex += 1;
        MWCache.lastMaleTimeIndex = currentIndex;
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    if (!self.isFirst) {
        GCLog(@" home - self.pageClient select idx :%ld ,selectedVc :%@",self.pageClient.selectedIndex,self.pageClient.selectedVc);
        if (_recommendVC) {
            GCLog(@" home - recommendVC = %@ ,recommend super:%@",self.recommendVC,[self.recommendVC parentViewController]);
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
        GCLog(@" home - pageClientScrollToTop tablewview sub :%@",tableview.subviews);
        BOOL hasCell = NO;
        for (UIView *v in tableview.subviews) {
            if ([v isKindOfClass:UITableViewCell.class]) {
                hasCell = YES;
            }
        }
        if (!hasCell) {
#if DEBUG
            [MWAlerter alertTitle:@"" msg:@"出现首页列表为空" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                
            } hideWhenTouchOutside:NO];
#endif
            [self.pageClient reloadData];
        }
    }
    self.isFirst = NO;
    
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (MWCache.sendedManRegisterTask) {
        if (MWCache.user.gender == GCGenderTypeMale) {//男性才上报
            [[QX9_GCEventUploadUtil_MY7 new] uploadEvent:GCEventType_task_man_registerSuc targetId:MWCache.user.userId];
        }
        MWCache.sendedManRegisterTask = NO;
    }
    if (MWCache.globalConfig.search) {
        self.searchBtn.hidden = NO;
    } else {
        if (_searchBtn) {
            _searchBtn.hidden = YES;
        }
    }


}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
}

#pragma mark -- UI

-(void)configSubviews{
    self.view.backgroundColor = GCColorFromString(@"F7F7F8");
    [self headBgImg];
    [self configPageClient];
    [self taskAnimation];
    [self perDaylocation];// 每日首次
    [self requestCheakVersion];// 升级弹窗
   
}



#pragma mark- lazy
// 渐变背景图
-(UIImageView *)headBgImg{
    if (!_headBgImg) {
        _headBgImg = [UIImageView new];
        _headBgImg.frame = CGRectMake(0, 0, Screen_W, 162);
        _headBgImg.contentMode = UIViewContentModeScaleAspectFill;
        _headBgImg.image = [GCHomeModuleService imageNamed:@"home_bg"];
        [self.view addSubview:_headBgImg];
    }
    return _headBgImg;
}
///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.style = AFPageClientStylePullItem;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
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
    /*
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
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
     */
    // 添加任务按钮
    [self taskBtn];
    
}

- (void)pageClientScrollToTop {
    GCLog(@" home - pageClientScrollToTop");
    
    MWSafePerformOnMainThead(^{
        UITableView *tableview = [self.pageClient tableView];
        [tableview setContentOffset:CGPointZero animated:NO];
        GCLog(@" home - pageClientScrollToTop tablewview sub :%@",tableview.subviews);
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
                [MWAlerter alertTitle:@"出现首页列表为空" msg:@"pageClientScrollToTop" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                    
                } hideWhenTouchOutside:NO];
    #endif
                [self.pageClient reloadData];
            }
        });
    });
}

- (QX9_GCNewerHomeHeaderView_MY7 *)headerTopV
{
    if(!_headerTopV){
        _headerTopV = [[QX9_GCNewerHomeHeaderView_MY7 alloc] init];
        CGFloat headerViewHeight = [_headerTopV headerViewH:YES];
        _headerTopV.frame = CGRectMake(0, 0, Screen_W, headerViewHeight);
    }
    return _headerTopV;
}
/** searchBtn */
-(UIButton *)searchBtn{
    if (!_searchBtn) {
        _searchBtn = [UIButton new];
        [_searchBtn setImage:[GCHomeModuleService imageNamed:@"home_search"] forState:0];
        [_searchBtn addTarget:self action:@selector(searchClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.pageClient.segmentView addSubview:_searchBtn];
        [_searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(self.pageClient.segmentView);
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.right.mas_equalTo(-58);
        }];
    }
    return _searchBtn;
}
/** 任务 */
-(UIButton *)taskBtn{
    if (!_taskBtn) {
        _taskBtn = [UIButton new];
        [_taskBtn setImage:[GCHomeModuleService imageNamed:@"home_task"] forState:0];
        [_taskBtn mwui_setEnlargeEdgeWithLen:11];
        [_taskBtn addTarget:self action:@selector(taskClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.pageClient.segmentView addSubview:_taskBtn];
        [_taskBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(self.pageClient.segmentView);
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.right.mas_equalTo(-20);
        }];
    }
    return _taskBtn;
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

- (QX9_GCHomeFirstRechargeView_MY7 *)firstRechargeView
{
    if(!_firstRechargeView){
        CGFloat width = 60;
        
        CGFloat originY = self.view.frame.size.height-width-50-20-80;
        CGFloat originX = self.view.frame.size.width-16-width;
        
        _firstRechargeView = [[QX9_GCHomeFirstRechargeView_MY7 alloc] initWithFrame:CGRectMake(originX, originY, width, width)];
        [self.view addSubview:_firstRechargeView];

        
    }
    return _firstRechargeView;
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
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    
    switch (index) {
        case 0: {
            item.childViewController = [self recommendVC];
            item.content = @"推荐";
        }
            break;
        case 1: {
            item.childViewController = [self nearbyVC];
            item.content = @"附近";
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

- (UIView *)headerViewForPageClient:(AFPageClient *)pageClient {
    return self.headerTopV;
}
    


    
#pragma mark -- action
// 电视墙下载成功
-(void)tvFileDownloadSuccess{
//    self.isTVFileDownloadSuccess = YES;
//    [self globalConfigSuccess];
//    [self.headerV reloadWebview];
}

// 获取全局配置成功配置
-(void)globalConfigSuccess{
    [self reloadPageClientHeaderView];
    if (MWCache.globalConfig.search) {
        self.searchBtn.hidden = NO;
    } else {
        if (_searchBtn) {
            _searchBtn.hidden = YES;
        }
    }
}


// 刷新表头高度
-(void)reloadPageClientHeaderView{
   
    BOOL hasTvWall = YES;
    CGFloat headerViewH = [_headerTopV headerViewH:hasTvWall];;
    self.headerTopV.frame = CGRectMake(0, 0, Screen_W, headerViewH);

   // self.headerV.isHideTVWall = YES;
    [self.pageClient reloadData];

}
/// 更新定位
-(void)updateLocation{
    // 更新定位信息
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    if (permission) {
        [[QX9_GCLocationManager_MY7 shareInstance] startSingleLocationWithIsUpdateServer:YES completionBlock:nil];
    }
}
// 搜索过滤
-(void)searchClicked{
    
    QX9_GCHomeFilterViewController_MY7 *vc = [QX9_GCHomeFilterViewController_MY7 new];
    [self.navigationController gc_customPushAnimationWithToVC:vc];
    WeakSelf(self);
    vc.didActionHomeFilterVCHandle = ^(GCHomeFilterViewControllerType opType) {
        // 重置/完成过滤
        StrongSelf(self);
        [self.recommendVC reloadListDataWithType:GCHomeIndexTypeRecommend];
//        [self.nearbyVC reloadListDataWithType:GCHomeIndexTypeNearby];
    };
}
// 任务
-(void)taskClicked{
    
    UIViewController *vc = [GCMineModuleService getTaskViewController];
    [self.navigationController pushViewController:vc animated:YES];
}

// 任务红包动画
-(void)taskAnimation{
   CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"transform.rotation"];
    anim.values = @[@(Angle2Radian(-30)), @(Angle2Radian(30)), @(Angle2Radian(-30)), @(Angle2Radian(30)),@(Angle2Radian(0))];
    anim.duration = 2;
    anim.repeatCount = HUGE_VAL;
    anim.keyTimes = @[@0,@0.1,@0.2,@0.3,@.4];
    // removedOnCompletion和fillMode一般是配合起来用的
    // 添加layer层的核心动画都会加上
    anim.removedOnCompletion = NO;
    anim.fillMode = kCAFillModeForwards;
    [self.taskBtn.layer addAnimation:anim forKey:@"SHAKE"];
}
    
    
// 每日定位权限访问
-(void)perDaylocation{
    // 首次启动
    if (MWCache.launchTimePerDayKey <= 0) {
        // 写入时间
        MWCache.launchTimePerDayKey = [NSDate timeInterval];
        // 是否同意了隐私权限
        if (MWCache.userPrivacyAndProtocolAgreeKey) {
            BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
            if (!permission) {
                [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
                    if (!granted) {
                        // 定位弹窗
                        [MWAlerter alertLocation];
                    }
                }];
                return;
            }
        }
    }
    else{
        int64_t time = MWCache.launchTimePerDayKey;
        // 不是今天
        if (![NSDate isToday:time]) {
            // 写入时间
            MWCache.launchTimePerDayKey = [NSDate timeInterval];
            // 是否同意了隐私权限
            if (MWCache.userPrivacyAndProtocolAgreeKey) {
                BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
                if (!permission) {
                    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
                        if (!granted) {
                            // 定位弹窗
                            [MWAlerter alertLocation];
                        }
                    }];
                    return;
                }
            }
        }
    }
}



#pragma mark - 通知
/// 速配状态变化通知
- (void)didChangeRtcMatchStatus:(NSNotification *)notification {
    GCRtcMatchStatus status = (GCRtcMatchStatus)([notification.object intValue]);
    GCCallType callType = [[notification.userInfo valueForKey:@"callType"] intValue];
    switch (status) {
        case GCRtcMatchStatusMatching:
        case GCRtcMatchStatusBackgroundMatching:
            if (callType == GCCallTypeVideoMatch) {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVideo title:@"视频匹配中..."];
            } else {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVoice title:@"语音匹配中..."];
            }
            break;
            
        case GCRtcMatchStatusSuccess:
            if (callType == GCCallTypeVideoMatch) {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVideo title:@"正在通话中"];
            } else {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVoice title:@"正在通话中"];
            }
            break;
            
        default:
            if (callType == GCCallTypeVideoMatch) {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVideo title:@"视频速配"];
            } else {
               // [self.headerV updateEnterWithType:GCHomeHeaderEnterTypeVoice title:@"语音速配"];
            }
            break;
    }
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
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCVersionCheckModel *model = response.data;
            // 审核通过，才检查更新弹窗
            if (model.version.auditStatus == 1) {
                // 强制更新
                if (model.forceUpdate) {
                    [MWAlerter alertVersionWithType:GCVersionAlertTypeForceUpdate title:@"发现新版本" des:model.version.versionDetailInfo actionBlk:^(NSInteger index) {
                        if (index == 0) {
                            //跳转到应用市场
                           // [GCModuleService openAppStore];
                            [GCModuleService gotoDwonload:model.version.url];
                        }
                        
                    } closeBlk:nil];
                }
                // 版本升级
                else if (model.upgrade){
                    
                    int64_t lastInnerVersion = MWCache.innerVersion;// 上一次的内部版本
                    int64_t currentInnerVersion = [[NSString gc_innerVersion] longLongValue];
                    // 仅弹一次，点击关闭才算一次，点击升级按钮不算
                    if (model.version.popupTime == 1 && lastInnerVersion != currentInnerVersion) {
                        [MWAlerter alertVersionWithType:GCVersionAlertTypeUpdate title:@"发现新版本" des:model.version.versionDetailInfo actionBlk:^(NSInteger index) {
                            if (index == 0) {
                                //跳转到应用市场
                               // [GCModuleService openAppStore];
                                [GCModuleService gotoDwonload:model.version.url];
                            }
                        }closeBlk:^{
                            // 点击关闭
                            MWCache.innerVersion = [[NSString gc_innerVersion] longLongValue];
                        }];
                    }
                }
            }
        }else{

        }
    }]getVersionCheck];
}

- (void)requestFirstRechargeInfo
{
    if(!MWCache.firstRecharge){
        return;
    }
    
    if([MWCache.user isFemale]){
        return;
    }
    
    WeakSelf(self);
    [self.api getFirstRechargeInfo:^(MWResponseModel *response) {
        StrongSelf(self)
        if(!response.isSuccess){
            return;
        }
        GCRechargeModel *rechargeData = (GCRechargeModel*)response.data;
        if(rechargeData.isFirst){
            self.firstRechargeView.hidden = NO;
            self.firstRechargeView.model = rechargeData;
        }else{
            self.firstRechargeView.hidden = YES;
            
            MWRemoveView(_firstRechargeView);
        }
    }];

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

#pragma mark - 自动播放视频

- (void)af_scrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    [self pauseVideo];
}

- (void)af_scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
    if(!decelerate) {
    
        [self playVideo];
    }
}

- (void)af_scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    [self playVideo];
}


#pragma mark - 获取当前index
- (NSInteger)currentIndex
{
    return self.pageClient.segmentView.current_index;
}

    

@end
