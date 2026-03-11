//
//  QX9_GCPersonPageViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "QX9_GCPersonPageViewController_MY7.h"
#import "QX9_GCUserInfoHeaderView_MY7.h"
#import "QX9_GCSubPersonMomentViewController_MY7.h"
#import "QX9_GCSubMinePersonInfoViewController_MY7.h"
#import "AFPlayerView.h"
#import "JXPagerView.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCPublic.h"
#import "JXCategoryView.h"
#import "QX9_GCBrowserViewController_MY7.h"
#import "GCUserDetailModel.h"

#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import "QX9_GCEditInfoViewController_MY7.h"
#import "GCUserInfoModel.h"


#import "UIView+Gradient.h"

#define kMinePersonCategoryH  44
@interface QX9_GCPersonPageViewController_MY7 ()<JXPagerViewDelegate, JXPagerMainTableViewGestureDelegate,JXCategoryViewDelegate>

@property (nonatomic, strong) QX9_GCUserInfoHeaderView_MY7 * headerView;

@property (nonatomic, strong) QX9_GCSubPersonMomentViewController_MY7 *momentVc;

@property (nonatomic, strong) QX9_GCSubMinePersonInfoViewController_MY7 *infoVc;

@property (nonatomic, strong) JXPagerView *pagerView;

@property (nonatomic, strong) JXCategoryTitleView *categoryView;

/// 用户信息
@property (nonatomic, strong) GCUserDetailModel * userDetail;

/// 用户信息
@property (nonatomic, strong) GCUserInfoModel * userInfo;

/// 图片视频浏览器
@property (nonatomic, weak) QX9_GCBrowserViewController_MY7 *browser;

/// 导航编辑按钮
@property (nonatomic, strong) UIButton * navMoreBtn;
/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;

/// 红包待领取 悬浮
//@property (nonatomic, strong) UIImageView * popTipView;

@end

@implementation QX9_GCPersonPageViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    [self setupView];
    [self updateLocation];
    
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self requestUserDetail];
    [self.headerView startPlayVideoIfNeed];
}
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
}


/// 更新定位
-(void)updateLocation{
   
}


- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.pagerView.frame = self.view.bounds;
}


#pragma mark - UI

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

//    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    [self fmakeClearTfunc:@""];
    self.navigationView.backgroundColor = [UIColor clearColor];
    
    UIButton * navLeftBtn = self.basebbb;
    [navLeftBtn setImage:[UIImage imageNamed:@"userInfo_nav_left"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    
    UILabel * titleLab = self.basettt;
    titleLab.textColor = GCColor_Text1;
    titleLab.font = Fnt(16);
    titleLab.textAlignment = NSTextAlignmentCenter;

    titleLab.alpha = 0;
    self.navTitleLab = titleLab;
    
    UIButton * navMoreBtn = self.basenext;
    [navMoreBtn setTitle:@"编辑" forState:UIControlStateNormal];
    navMoreBtn.titleLabel.font = Fnt(14);
    [navMoreBtn addTarget:self action:@selector(moreAction:) forControlEvents:UIControlEventTouchUpInside];

    navMoreBtn.layer.cornerRadius = 10;
    navMoreBtn.clipsToBounds = YES;
   // navMoreBtn.backgroundColor = GCColor_Red;
    
    UIColor *color1 = Color(@"#DF7DF1");
    UIColor *color2 = Color(@"#9E5AEF");
    [navMoreBtn setupGradientViewUpDownWithColors:@[KMainColor,KMainColor]];
    
    self.navMoreBtn = navMoreBtn;
    
}

#pragma mark -getter

- (JXCategoryTitleView *)categoryView
{
    if (!_categoryView) {
        _categoryView =  [[JXCategoryTitleView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, kMinePersonCategoryH)];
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
    }
    return _categoryView;
}

- (JXPagerView *)pagerView
{
    if (!_pagerView) {
        _pagerView = [[JXPagerView alloc] initWithDelegate:self];
        _pagerView.frame = CGRectMake(0, 0, Screen_W, Screen_H);
    }
    return _pagerView;
}



- (QX9_GCSubMinePersonInfoViewController_MY7 *)infoVc
{
    if (!_infoVc) {
        _infoVc = QX9_GCSubMinePersonInfoViewController_MY7.new;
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
    __weak typeof(self) weakSelf = self;
    if (!_headerView) {
        _headerView = [[QX9_GCUserInfoHeaderView_MY7 alloc] init];
        
        [_headerView setImgScanBlk:^(NSInteger index, NSArray<QX9_GCAlbumPhotoModel_MY7 *> *photoArr) {
            //图片浏览
            NSMutableArray *items = [NSMutableArray array];
            [photoArr enumerateObjectsUsingBlock:^(QX9_GCAlbumPhotoModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
                if (obj.isVideo) {

                    item.type = GCBrowserTypeVideo;
                    item.src = weakSelf.userDetail.videoLink;
                    item.coverUrl = weakSelf.userDetail.videoPhoto;
                    item.width = 0;
                    item.height = 0;
                    item.duration = 0;
                } else {
                    item.type = GCBrowserTypePhoto;
                    item.imgUrl = obj.src;
                }
                [items addObject:item];
            }];
            [MWAudioPlayer stop];
            weakSelf.browser = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
            weakSelf.browser.didDismissHandler = ^{
                [weakSelf.headerView startPlayVideoIfNeed];
            };
            weakSelf.browser.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return weakSelf.headerView.scrImgV;
            };
        }];
       
        [_headerView setSignBlk:^(GCUserDetailModel * info, GCSignViewType type) {
            //标签点击 土豪 魅力 贵族
            if (type == GCSignViewTypeRich) {
                
            }
            if (type == GCSignViewTypeFavorite) {
              
            }
        }];
        
        [_headerView setRecordVoiceBlk:^{
           //去录音
            if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
                //录音
              
                [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                   
                    if (!isReview) {
                        //语音
                        QX9_GCVoiceSignatureViewController_MY7 * vc = [[QX9_GCVoiceSignatureViewController_MY7 alloc] init];
                        [weakSelf.navigationController pushViewController:vc animated:YES];
                    }
                    
                }];
            }
     
        }];
        
    }
    return _headerView;
}


//- (UIImageView *)popTipView {
//    if (!_popTipView) {
//        _popTipView = [UIImageView new];
//        _popTipView.image = [UIImage imageNamed:@"redPackageTip"];
//        _popTipView.hidden = YES;
//    }
//    return _popTipView;
//}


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
            [self.infoVc startLoadDataWithUser:self.userDetail];
        }
        
        [self.momentVc startLoadDataWithUser:self.userDetail];
        [self requestUserInfo];
        
        

    }] getUserInfoDetailWithUserId:MWCache.user.userId access:YES];
}


- (void)requestUserInfo
{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionNone] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        if (response.isSuccess) {
            
            GCUserInfoModel *model = response.data;
            self.userInfo = model;
            
            if (self.categoryView.selectedIndex == 0) {
                [self.infoVc reloadWithUserInfo:model];
            }
           
            
        }
    }] getUserInfo:MWCache.user.userId];
}

#pragma mark - actions

/// 返回上一级
/// @param sender 按钮
- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

/// 更多 到编辑页面
/// @param sender 按钮
- (void)moreAction:(UIButton *)sender {
    QX9_GCEditInfoViewController_MY7 * vc = [[QX9_GCEditInfoViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - JXPagerViewDelegate

- (UIView *)tableHeaderViewInPagerView:(JXPagerView *)pagerView {
    return self.headerView;
}

- (NSUInteger)tableHeaderViewHeightInPagerView:(JXPagerView *)pagerView {
    return Screen_W;
}

- (NSUInteger)heightForPinSectionHeaderInPagerView:(JXPagerView *)pagerView {
    return kMinePersonCategoryH;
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
    
    self.navigationView.backgroundColor = [UIColor colorWithWhite:1 alpha:percent];
    self.navTitleLab.alpha = percent;
   // self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    [self scrChangeNavAlpha:percent];
}


- (void)scrChangeNavAlpha:(CGFloat)alpha {
    
    CGFloat useAlpha = ((1 - alpha) > 0)?(1 - alpha):0;
//    self.popTipView.alpha = useAlpha;
    self.navTitleLab.alpha = alpha;
    
}

@end

