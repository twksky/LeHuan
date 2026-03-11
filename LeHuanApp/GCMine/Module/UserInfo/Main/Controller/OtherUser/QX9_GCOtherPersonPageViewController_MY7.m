//
//  QX9_GCOtherPersonPageViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "QX9_GCOtherPersonPageViewController_MY7.h"
#import "QX9_GCSubPersonMomentViewController_MY7.h"
#import "QX9_GCSubPersonInfoViewController_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCUserInfoHeaderView_MY7.h"
#import "AFPlayerView.h"
#import "JXPagerView.h"
#import "JXCategoryView.h"
#import "QX9_UserDetailEnum_MY7.h"
#import "GCPublic.h"
#import "QX9_GCBrowserViewController_MY7.h"

#import "UIView+Gradient.h"
#import <AFModule/AFTimer.h>


#define kPersonPageBottomH  56 + SafeArea_H

#define kPersonCategoryH  44

@interface QX9_GCOtherPersonPageViewController_MY7 ()<JXPagerViewDelegate, JXPagerMainTableViewGestureDelegate,JXCategoryViewDelegate>
// 用户id
@property (nonatomic, assign) int64_t userId;
/// 用户信息
@property (nonatomic, strong) GCUserDetailModel * userDetail;

@property (nonatomic, strong) QX9_GCSubPersonMomentViewController_MY7 *momentVc;

@property (nonatomic, strong) QX9_GCSubPersonInfoViewController_MY7 *infoVc;

@property (nonatomic, strong) QX9_GCUserInfoHeaderView_MY7 * headerView;

@property (nonatomic, strong) JXPagerView *pagerView;

@property (nonatomic, strong) JXCategoryTitleView *categoryView;

//@property (nonatomic, strong) JXCategoryImageView *categoryView;

/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;
/// 导航 更多按钮
@property (nonatomic, strong) UIButton * navMoreBtn;

@property (nonatomic ,strong) UIImageView *freeVedioImgV;

@property (nonatomic, strong) UIView * bottomView;

/// 注销毛玻璃
@property(nonatomic, strong) UIVisualEffectView *effectView;

/// 底部视图 移除黑名单
@property (nonatomic, strong) UIView * bottomRemoveBlackView;

/// rtctimer
@property (nonatomic, strong) AFTimer *rtcTimer;

///进入页面时间
@property (nonatomic, assign) int64_t showDidAppearTime;

@property (nonatomic, assign) BOOL showRtcAlert;

@property (nonatomic, strong)UIButton * shotHeartBtn;

@end

@implementation QX9_GCOtherPersonPageViewController_MY7

#pragma mark - life-cycle

- (void)dealloc
{
    if (_rtcTimer) {
        [_rtcTimer invalidate];
        _rtcTimer = nil;
    }
}

/// 他人用户详情
/// @param userId 用户id
- (instancetype)initWithUserId:(int64_t)userId {
    if (self = [super init]) {
        self.userId = userId;
        
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    [self setupView];
}


- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
    
}


- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self startObserveAutoRtcAlert];
    self.navigationController.interactivePopGestureRecognizer.enabled = (self.categoryView.selectedIndex == 0);
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    [self endObserveAutoRtcAlert];
}



- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.pagerView.frame = self.view.bounds;
}

#pragma mark - ui
- (void)setupView
{
    
    self.pagerView.mainTableView.gestureDelegate = self;
    self.pagerView.pinSectionHeaderVerticalOffset = NaviBar_H;
    //self.pagerView.mainTableView.sectionHeaderHeight = 0;
    [self.view addSubview:self.pagerView];
    self.categoryView.listContainer = (id<JXCategoryViewListContainer>)self.pagerView.listContainerView;
    [self setupNavBar];
    
}

/// 配置导航栏按钮
- (void)setupNavBar {

    [self fmakeTfunc:@""];
    
 
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[UIImage imageNamed:@"userInfo_nav_left"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.basennn addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = Fnt(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.basennn addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    titleLab.alpha = 0;
    self.navTitleLab = titleLab;
    
    UIButton * navMoreBtn = [UIButton new];
    [navMoreBtn setImage:[UIImage imageNamed:@"userInfo_nav_right"] forState:UIControlStateNormal];
    [navMoreBtn addTarget:self action:@selector(moreAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.basennn addSubview:navMoreBtn];
    [navMoreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    self.navMoreBtn = navMoreBtn;
}


- (void)setupUIIsInBlackList:(BOOL)inBlack {
    
    CGFloat bottomH = 56 + SafeArea_H;
    
   // _tableView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
    
    if (!inBlack) {
        self.navMoreBtn.hidden = NO;
        
        if (_freeVedioImgV) {
            [_freeVedioImgV removeFromSuperview];
            _freeVedioImgV = nil;
        }
        if (_bottomRemoveBlackView.superview) {
            [_bottomRemoveBlackView removeFromSuperview];
        }
        
        if (!_bottomView) {
            _bottomView = [self createBottomView];
            [self.view addSubview:_bottomView];
        }
        //self.bottomView = [self createBottomView];
       // [self.view addSubview:self.bottomView];
        [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.view);
            make.height.mas_equalTo(bottomH);
        }];
        
        [self requestFreeCardInfo];
    }
    else
    {
        self.navMoreBtn.hidden = YES;
        
        if (_bottomView.superview) {
            [_bottomView removeFromSuperview];
        }
        
        if (!_bottomRemoveBlackView) {
            _bottomRemoveBlackView = [self createBottomBlackListView];
            [self.view addSubview:_bottomRemoveBlackView];
        }
        [self.bottomRemoveBlackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.offset(0);
            make.height.mas_equalTo(bottomH);
        }];
        
    }
}

//底部 view 私信
- (UIView *)createBottomView {
    UIView * bottomView = [UIView new];
    bottomView.frame = CGRectMake(0, 0, Screen_W, 56 + SafeArea_H);
    bottomView.backgroundColor = [UIColor whiteColor];
    
    bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.3].CGColor;
    bottomView.layer.shadowOffset = CGSizeMake(0,0);
    bottomView.layer.shadowOpacity = 1;
    bottomView.layer.shadowRadius = 4;
    /*
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.startPoint = CGPointMake(0.5, 1);
    gradientLayer.endPoint = CGPointMake(0.5, 0);
    gradientLayer.locations = @[@0.9];
    gradientLayer.frame = bottomView.bounds;
    
    gradientLayer.colors = [NSArray arrayWithObjects: (id)[UIColor whiteColor].CGColor,(id)[UIColor colorWithWhite:1 alpha:0.2].CGColor, nil];
    [bottomView.layer insertSublayer:gradientLayer atIndex:0];*/
    
    CGFloat heartBtnW = (Screen_W - 16 - 9)/2.0;
    CGFloat btnH = 44;
    
   
    // 视频
    CGFloat  videoWidth = 80;
    UIButton *videoBtn= [UIButton new];
    //videoBtn.backgroundColor = GCColor_Purple;
    videoBtn.tag = 102;
    [videoBtn setImage:[UIImage imageNamed:@"mine_userInfo_video"] forState:UIControlStateNormal];
    [videoBtn setTitle:@"视频" forState:UIControlStateNormal];
    videoBtn.titleLabel.font = Fnt(14);
    [videoBtn setTitleColor:Color(@"#333333") forState:UIControlStateNormal];
    //[videoBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [videoBtn addTarget:self action:@selector(videoAction) forControlEvents:UIControlEventTouchUpInside];
   // videoBtn.titleLabel.font = Fnt(16);
    UIColor *videoColor1 = Color(@"#FE538F");
    UIColor *videoColor2 = Color(@"#FF48AB");
    
    [videoBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:3];
   // videoBtn.layer.cornerRadius = 10;
   // videoBtn.clipsToBounds = YES;
    
    [bottomView addSubview:videoBtn];
    [videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.top.offset(10);
        make.width.mas_equalTo(videoWidth);
        make.height.mas_equalTo(btnH);
    }];
    
   // [self setBtnShadow:videoBtn];
    
    
    
    //私信
    CGFloat privateWidth = 80;
    UIButton * privateMsgBtn = [UIButton new];
    [privateMsgBtn setImage:[UIImage imageNamed:@"mine_userInfo_comment"] forState:UIControlStateNormal];
    [privateMsgBtn setTitle:@"聊天" forState:UIControlStateNormal];
    [privateMsgBtn setTitleColor:Color(@"#333333") forState:UIControlStateNormal];
    privateMsgBtn.titleLabel.font = Fnt(14);
    [privateMsgBtn addTarget:self action:@selector(privateMsgAction) forControlEvents:UIControlEventTouchUpInside];
   
   
    [privateMsgBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:2];
    //privateMsgBtn.layer.cornerRadius = 10;
   // privateMsgBtn.clipsToBounds = YES;
    [bottomView addSubview:privateMsgBtn];
    [privateMsgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(videoBtn.mas_left).offset(-10);
        make.top.offset(10);
        make.width.mas_equalTo(privateWidth);
        make.height.mas_equalTo(btnH);
    }];
   // [self setBtnShadow:privateMsgBtn];
    
    
    //搭讪
    UIButton * shotHeartBtn = [UIButton new];
    [shotHeartBtn setImage:[UIImage imageNamed:@"mine_userInfo_heart"] forState:UIControlStateNormal];
    [shotHeartBtn setTitle:@"打招呼" forState:UIControlStateNormal];
    [shotHeartBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    UIColor *shortColor1 = Color(@"#DF7DF1");
    UIColor *shortColor2 = Color(@"#9E5AEF");
    [shotHeartBtn setupGradientViewLeftRightWithColors:@[shortColor1,shortColor2]];
    [shotHeartBtn addTarget:self action:@selector(shotHeartAction:) forControlEvents:UIControlEventTouchUpInside];
    shotHeartBtn.titleLabel.font = Fnt(14);
    [shotHeartBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
  //  shotHeartBtn.layer.cornerRadius = 22;
   // shotHeartBtn.clipsToBounds = YES;
    [bottomView addSubview:shotHeartBtn];
    [shotHeartBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.offset(10);
        make.right.equalTo(privateMsgBtn.mas_left).offset(-10);
       // make.width.mas_equalTo(heartBtnW);
        make.height.mas_equalTo(btnH);
    }];
    GCViewRadius(shotHeartBtn, btnH/2.0f);
    GCViewRadius(privateMsgBtn, btnH/2.0f);
    GCViewRadius(videoBtn, btnH/2.0f);
  //  [self setBtnShadow:shotHeartBtn];
    self.shotHeartBtn = shotHeartBtn;
    return bottomView;
}

/// 移除黑名单view
- (UIView *)createBottomBlackListView {
    UIView * bottomView = [UIView new];
    bottomView.frame = CGRectMake(0, 0, Screen_W, 56 + SafeArea_H);
    bottomView.backgroundColor = [UIColor clearColor];
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.startPoint = CGPointMake(0.5, 1);
    gradientLayer.endPoint = CGPointMake(0.5, 0);
    gradientLayer.locations = @[@0.9];
    gradientLayer.frame = bottomView.bounds;

    gradientLayer.colors = [NSArray arrayWithObjects: (id)[UIColor whiteColor].CGColor,(id)[UIColor colorWithWhite:1 alpha:0.2].CGColor, nil];
    [bottomView.layer insertSublayer:gradientLayer atIndex:0];
    
  
    UIButton * btn = [UIButton new];
    [btn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
    [btn setTitle:@"移除黑名单" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(removeBlackListAction) forControlEvents:UIControlEventTouchUpInside];
    btn.titleLabel.font = Fnt(16);
    [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
    btn.layer.cornerRadius = 10;
    btn.clipsToBounds = YES;
    [bottomView addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.offset(6);
        make.height.mas_equalTo(44);
    }];

    return bottomView;
}

#pragma mark - getter


// 毛玻璃
-(UIVisualEffectView *)effectView{
    if (!_effectView) {
        _effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:20]];
        _effectView.frame = self.view.bounds;
        [self.view addSubview:_effectView];
    }
    return _effectView;
}


- (JXCategoryTitleView *)categoryView
{
    if (!_categoryView) {
        _categoryView =  [[JXCategoryTitleView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, kPersonCategoryH)];
        _categoryView.titles = @[@"动态",@"资料"];
        _categoryView.backgroundColor = [UIColor whiteColor];
        _categoryView.delegate = self;
        _categoryView.averageCellSpacingEnabled = NO;
        _categoryView.titleColor = Color(@"#999999");
        
        _categoryView.titleSelectedColor = Color(@"#333333");
        _categoryView.titleFont = Fnt(14);
        _categoryView.titleSelectedFont = Fnt(16);
        _categoryView.titleColorGradientEnabled = YES;
        _categoryView.titleLabelZoomEnabled = NO;
        _categoryView.contentScrollViewClickTransitionAnimationEnabled = NO;
    
        /*
        JXCategoryIndicatorImageView *lineView =[[JXCategoryIndicatorImageView alloc] init];
        lineView.indicatorImageView.image = [GCMineModuleService  imageNamed:@"homepage_indicator"];;
        lineView.indicatorImageViewSize = CGSizeMake(100, 0.5);
        _categoryView.indicators = @[lineView];*/
        
    }
    return _categoryView;
}

- (JXPagerView *)pagerView
{
    if (!_pagerView) {
        _pagerView = [[JXPagerView alloc] initWithDelegate:self];
    }
    return _pagerView;
}



- (QX9_GCSubPersonInfoViewController_MY7 *)infoVc
{
    if (!_infoVc) {
        _infoVc = QX9_GCSubPersonInfoViewController_MY7.new;
    }
    return _infoVc;
}

- (QX9_GCSubPersonMomentViewController_MY7 *)momentVc
{
    if (!_momentVc) {
        _momentVc = QX9_GCSubPersonMomentViewController_MY7.new;
    }
    return _momentVc;
}


- (QX9_GCUserInfoHeaderView_MY7 *)headerView {
   // __weak typeof(self) weakSelf = self;
    if (!_headerView) {
        _headerView = [[QX9_GCUserInfoHeaderView_MY7 alloc] init];
        WeakSelf(self);
        
        [_headerView setImgScanBlk:^(NSInteger index,  NSArray<QX9_GCAlbumPhotoModel_MY7 *> *photoArr) {
            //图片浏览
            //图片浏览
            NSMutableArray *items = [NSMutableArray array];
            [photoArr enumerateObjectsUsingBlock:^(QX9_GCAlbumPhotoModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
                if (obj.isVideo) {
                    item.type = GCBrowserTypeVideo;
                    item.src = weakself.userDetail.videoLink;
                    item.coverUrl = weakself.userDetail.videoPhoto;
                    item.width = 0;
                    item.height = 0;
                    item.duration = 0;
                    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
                } else {
                    item.type = GCBrowserTypePhoto;
                    item.imgUrl = obj.src;
                }
                [items addObject:item];
            }];
            [MWAudioPlayer stop];
            QX9_GCBrowserViewController_MY7 *ctl = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
            ctl.didDismissHandler = ^{
                [weakself.headerView startPlayVideoIfNeed];
            };
            ctl.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return weakself.headerView.scrImgV;
            };
        }];
        
        [_headerView setSignBlk:^(GCUserDetailModel * info, GCSignViewType type) {
            //标签点击 土豪 魅力
            //标签点击 土豪 魅力
            if (type == GCSignViewTypeRich) {
                //th
 
                return;
            }
            if (type == GCSignViewTypeFavorite) {
                //ml

                return;
            }

        }];
        
        [_headerView setFollowBlk:^(UIButton * _Nonnull followBtn) {
            //关注
            [weakself followAction:followBtn];
    
        }];
    }
    return _headerView;
}




- (UIImageView *)freeVedioImgV
{
    if(!_freeVedioImgV){
        _freeVedioImgV = UIImageView.new;
        _freeVedioImgV.image = [UIImage imageNamed:@"free_video_tag1"];
        [self.bottomView addSubview:_freeVedioImgV];
        UIButton *videoBtn = [self.bottomView viewWithTag:102];
        
        [_freeVedioImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(videoBtn.mas_top).offset(-0);
            make.centerX.equalTo(videoBtn.mas_centerX).offset(10);
        }];
    }
    return _freeVedioImgV;
}


#pragma mark - actions

/// 返回上一级
- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


/// 更多按钮 【推荐给好友，拉黑，举报】
- (void)moreAction:(UIButton *)sender {

    NSMutableArray * moreItemDicArr = [NSMutableArray array];
    if (self.userDetail.user.isAttention) {
        [moreItemDicArr addObject:@{@"title":@"设置备注名",@"tag":@(GCOtherMoreItemTypeRemark)}];
    }
    
    if (self.userDetail.user.isAttention) {
        [moreItemDicArr addObject:@{@"title":@"取消关注",@"tag":@(GCOtherMoreItemTypeCancelFocus)}];
    }
    if (self.userDetail.user.isFans) { //目标用户 关注了我
        [moreItemDicArr addObject:@{@"title":@"移除粉丝",@"tag":@(GCOtherMoreItemTypeRemoveFans)}];
    }
    [moreItemDicArr addObject:@{@"title":@"举报",@"tag":@(GCOtherMoreItemTypeReport)}];
    [moreItemDicArr addObject:@{@"title":@"拉黑",@"tag":@(GCOtherMoreItemTypeBlack)}];
    
    NSArray * titlesArr = [moreItemDicArr valueForKeyPath:@"title"];
    
    WeakSelf(self);
    [MWAlerter alertSheetTitle:@"更多操作" items:titlesArr itemAction:^(MWAlerter *alerter, NSInteger index) {
        
        NSDictionary * itemDic = moreItemDicArr[index];
        GCOtherMoreItemType currType = [itemDic[@"tag"] intValue];

        switch (currType) {
            case GCOtherMoreItemTypeRemark: {
                //用户备注名设置
                UIViewController * vc = [GCIMModuleService getRemarkNameViewControllerWithUser:weakself.userDetail.user];
                [weakself.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCOtherMoreItemTypeRecommand: {
           
            }
                break;

            case GCOtherMoreItemTypeCancelFocus: {
                //取消关注
                [[weakself.api makeSuccessHandler:^(MWResponseModel *response) {
                    weakself.userDetail.user.isAttention = NO;
                    [weakself.headerView setData:weakself.userDetail];
                   // weakself.tableView.tableHeaderView = weakself.headerView;
                    MWDS_Sync(weakself.userDetail.user, isAttention);
                }] cancelAttentionUserWithUserId:weakself.userId];
                
            }
                break;
            case GCOtherMoreItemTypeRemoveFans: {
                //移除粉丝
                [[weakself.api makeSuccessHandler:^(MWResponseModel *response) {
                    weakself.userDetail.user.isFans = NO;
                    MWDS_Sync(weakself.userDetail.user, isFans);
                    [Global_lh_Current_VC.view showmsg:(@"移除粉丝成功")];
                    
                }] removeFansWithUserId:weakself.userId];
            }
                break;
            case GCOtherMoreItemTypeReport: {
                // 用户举报
                [GCReportModuleService showReportReasonListWithCurrentVC:weakself targetType:GCReportTargetTypeUser targetId:weakself.userId beReportedUserId:weakself.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
                    if (isSuccess) {
                        LHLog(@"举报成功");
                    }
                    else{
                        LHLog(@"举报失败");
                    }
                }];
//                UIViewController *ctl = [GCReportModuleService getReportViewController];
//                [self.navigationController pushViewController:ctl animated:YES];
            }
                break;
            case GCOtherMoreItemTypeBlack: {
                //拉黑用户
                [MWAlerter alertTitle:@"温馨提示" msg: [NSString stringWithFormat:@"您确定要拉黑%@",weakself.userDetail.user.disPlayName] leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                                    
                    [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                        if (response.isSuccess) {
                            [Global_lh_Current_VC.view showmsg:(@"拉黑成功")];
                            weakself.userDetail.block = !weakself.userDetail.block;
                            [weakself setupUIIsInBlackList:weakself.userDetail.block];
                            
                            //[weakself.navigationController popViewControllerAnimated:YES];
                        } else {
                            [Global_lh_Current_VC.view showmsg:(response.msg)];
                        }
                    
                    }] beBlockWithIsUnBlock:NO targetType:GCBlockUser targetId:weakself.userId];
                    
                } hideWhenTouchOutside:NO];
               
                
            }
                break;
                
            default:
                break;
        }
        
    }];
}


/// 关注
- (void)followAction:(UIButton *)followBtn {

    __weak typeof(self) weakSelf = self;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            //关注成功
            weakSelf.userDetail.user.isAttention = YES;
            MWDS_Sync(weakSelf.userDetail.user, isAttention);
            followBtn.hidden = YES;
        } else {
            [Global_lh_Current_VC.view showmsg:(response.msg)];
        }
    }]  payAttentionUserWithUserId:self.userId];

}


#pragma mark - bottomActions

/// 视频
- (void)videoAction {

    [self.view endEditing:YES];
    int64_t remoteId = GCRtcModuleService.remoteId;
    // 如果当前用户就是正在通话的对象&&通话类型为视频，直接弹出
    if (remoteId == self.userId && !GCRtcModuleService.isAudioCallType) {
        [GCRtcModuleService startCallWithType:GCRtcModuleService.callType remoteUserId:remoteId entrance:(GCRtcEntranceUserInfoVideo) rtcInfo:nil completion:nil];
        return;
    }
    // 如果当前会话不是正在通话的对象 || 类型不同，则提示
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
    TAUserModel *user = MWCache.user;
    // 被封禁提示
    if (user.isBanned) {
        [Global_lh_Current_VC.view showmsg:(GCKey_BannedTip)];
        return;
    }
    // 请求通话信息
    __weak typeof(self) weakSelf = self;
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        // 展示音视频的弹窗
        GCRtcInfo *data = [GCRtcInfo yy_modelWithJSON:response.responseObject];
        NSString *videoTitle = [weakSelf videoAlertTitle:data];
        
        MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"更多" items:@[videoTitle] itemAction:^(MWAlerter *alerter, NSInteger index) {
            // 已经注销toast
            if (self.userDetail.user.revoked == GCAccountRevokedStatusRevoked) {
                [Global_lh_Current_VC.view showmsg:(GCKey_AccountRevokedTip)];
                return;
            }
            
            // 邀请音视频通话
//            if (user.ut == GCUserTypeMember) {
//                GCRtcInviteMessageContent *content = [GCRtcInviteMessageContent new];
//                content.callType = GCCallTypeVideo;
//                GCMessage *msg = [GCMessage sendMessageWithConversationType:GCConversationTypeChat conversationId:self.userId content:content];
//                [weakSelf.api sendMessage:msg progress:nil completion:^(MWResponseModel *response) {
//                    if (!response.isSuccess) {
//                        [Global_lh_Current_VC.view showmsg:(response.msg);
//                    }
//                }];
//                UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithConversationId:self.userId type:(GCConversationTypeChat)];
//                [self.navigationController pushViewController:chatVc animated:YES];
//                return;
//            }
            // 发起音视频通话
            [GCRtcModuleService startCallWithType:GCCallTypeVideo remoteUserId:self.userId entrance:(GCRtcEntranceUserInfoVideo) rtcInfo:data completion:nil];
        }];
        maker.superView = weakSelf.view;
        [MWAlerter alertMaker:maker];
    }] makeDataClass:GCRtcInfo.class] getRtcInfo:self.userId];
}

/// 心动/搭讪
- (void)shotHeartAction:(UIButton *)button{
    

    if([button.currentTitle isEqualToString:@"聊一聊"]){
        [self privateMsgAction];
        return;
    }

    // 搭讪接口
    WeakSelf(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        [Global_lh_Current_VC.view showmsg:(@"搭讪成功")];
        [button setTitle:@"聊一聊" forState:0];
    }] makeFailureHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        // 注销用户
        if (NO) {
            // 注销弹窗
            [self showRevokedView];
            return;
        }
        else {
            
        }
        
    }] setHomeListLikeUserWithUserId:self.userDetail.user.userId];
}

/// 私信
- (void)privateMsgAction {

    
    [self.navigationController pushViewController:[GCIMModuleService  getChatViewControllerWithUser:self.userDetail.user] animated:YES];
}

/// 移除黑名单
- (void)removeBlackListAction {
    
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
       // StrongSelf(self);
        if (response.isSuccess) {
            !weakself.removeBlockBlk?:weakself.removeBlockBlk();
            weakself.userDetail.block = !weakself.userDetail.block;
            [weakself setupUIIsInBlackList:weakself.userDetail.block];
            //[weakself.navigationController popViewControllerAnimated:YES];
        }
        
    }] beBlockWithIsUnBlock:YES targetType:GCBlockUser targetId:self.userId];
}



- (NSString *)videoAlertTitle:(GCRtcInfo *)data
{
    if(_freeVedioImgV && !_freeVedioImgV.hidden){
        return @"视频聊天（免费视频）";
    }
    return data.videoAlertTitle;
}


/// 注销用户弹窗
-(void)showRevokedView{
    self.effectView.hidden = NO;
    [self.view bringSubviewToFront:self.effectView];
    [MWAlerter alertTitle:@"用户已注销" msg:@"人海茫茫，有缘再见！" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        [self.navigationController popViewControllerAnimated:YES];
    } hideWhenTouchOutside:NO];
}

#pragma mark - 数据请求
- (void)requestUserDetail
{
    WeakSelf(self);
    [[[self.api makeDataClass:[GCUserDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (!response.isSuccess) {
            return;
        }
        GCUserDetailModel * userDetail = [GCUserDetailModel yy_modelWithJSON:response.responseObject];
        self.userDetail = userDetail;
        [self.headerView setData:userDetail];
        [self.headerView setPhotoArr:nil];
        self.navTitleLab.text = userDetail.user.disPlayName;
        
        if (self.categoryView.selectedIndex == 0) {
            [self.infoVc startLoadDataWithUser:userDetail];
        }
        [self.momentVc startLoadDataWithUser:userDetail];
        
        [self setupUIIsInBlackList:userDetail.block];
        
        [self.shotHeartBtn setTitle:userDetail.user.liked?@"聊一聊":@"打招呼" forState:0];
        
        // 用户已注销
        if (self.userDetail.user.revoked == GCAccountRevokedStatusRevoked) {
            // 注销弹窗
            [self showRevokedView];
        }
        else{
            self.effectView.hidden = YES;
        }
        

    }] getUserInfoDetailWithUserId:self.userId access:YES];
}

- (void)requestFreeCardInfo
{
    // 女用户不处理
    if(MWCache.user.isFemale) return;
    
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCFreeCardModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFreeCardModel_MY7 *model = [QX9_GCFreeCardModel_MY7 yy_modelWithJSON:response.responseObject];
        if ([model isVideoFreeForUserId:weakself.userId]) {
            weakself.freeVedioImgV.hidden = NO;
        }else{
            weakself.freeVedioImgV.hidden = YES;
        }
        
    }] requestFreeCardInfo];
    
}


#pragma mark - JXPagerViewDelegate

- (UIView *)tableHeaderViewInPagerView:(JXPagerView *)pagerView {
    return self.headerView;
}

- (NSUInteger)tableHeaderViewHeightInPagerView:(JXPagerView *)pagerView {
    CGFloat height = self.headerView.frame.size.height;
    
    return height;
}

- (NSUInteger)heightForPinSectionHeaderInPagerView:(JXPagerView *)pagerView {
    return kPersonCategoryH;
}

- (UIView *)viewForPinSectionHeaderInPagerView:(JXPagerView *)pagerView {
    return self.categoryView;
}

- (NSInteger)numberOfListsInPagerView:(JXPagerView *)pagerView {
    //和categoryView的item数量一致
    return self.categoryView.titles.count;
}

- (id<JXPagerViewListViewDelegate>)pagerView:(JXPagerView *)pagerView initListAtIndex:(NSInteger)index {
    
    if (index == 0) {
        return self.momentVc;
    }else{
        return self.infoVc;
    }
}

#pragma mark - JXCategoryViewDelegate

- (void)categoryView:(JXCategoryBaseView *)categoryView didSelectedItemAtIndex:(NSInteger)index {
    self.navigationController.interactivePopGestureRecognizer.enabled = (index == 0);
    
}

#pragma mark - JXPagerMainTableViewGestureDelegate

- (BOOL)mainTableViewGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    //禁止categoryView左右滑动的时候，上下和左右都可以滚动
    if (otherGestureRecognizer == self.categoryView.collectionView.panGestureRecognizer) {
        return NO;
    }
    
    // 特殊处理，解决返回手势与GKPageTableView手势的冲突
        NSArray *internalTargets = [otherGestureRecognizer valueForKey:@"targets"];
        id internalTarget = [internalTargets.firstObject valueForKey:@"target"];
        if ([internalTarget isKindOfClass:NSClassFromString(@"_UINavigationInteractiveTransition")]) return NO;


    
    return [gestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]] && [otherGestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]];
}

- (void)pagerView:(JXPagerView *)pagerView mainTableViewDidScroll:(UIScrollView *)scrollView {
    CGFloat thresholdDistance = 100;
    CGFloat percent = scrollView.contentOffset.y/thresholdDistance;
    percent = MAX(0, MIN(1, percent));
    
    self.basennn.backgroundColor = [UIColor colorWithWhite:1 alpha:percent];
    self.navTitleLab.alpha = percent;
   // self.navigationController.interactivePopGestureRecognizer.enabled = NO;
}


#pragma mark - timer

- (AFTimer *)rtcTimer {
    if (!_rtcTimer) {
        _rtcTimer = [AFTimer GCDTimerWithInterval:3 target:self selector:@selector(checkUserStayTime) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _rtcTimer;
}

- (void)checkUserStayTime
{
    int64_t diffTime = [NSDate timeInterval] - self.showDidAppearTime;
    
    BOOL timeSatisfy = NO;
    if (diffTime >= 10*1000) {
        timeSatisfy = YES;
    }
    
    if (!self.showRtcAlert && timeSatisfy) {
        
    }
    
}

- (void)startObserveAutoRtcAlert
{
    if (MWCache.user.isFemale) {
        return;
    }
    self.showDidAppearTime = [NSDate timeInterval];
    [self.rtcTimer fire];
}

- (void)endObserveAutoRtcAlert
{
    if (MWCache.user.isFemale) {
        return;
    }
    if (_rtcTimer) {
        [_rtcTimer invalidate];
    }
}

@end
