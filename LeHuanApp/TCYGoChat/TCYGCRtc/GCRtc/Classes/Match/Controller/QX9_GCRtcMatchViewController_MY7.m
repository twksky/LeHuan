//
//  GCRtcMatchViewController.m
//  GCRtc
//
//  Created by alfie on 2022/3/2.
//

#import "QX9_GCRtcMatchViewController_MY7.h"
#import <SDCycleScrollView/SDCycleScrollView.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCRtcInfo.h>

@interface QX9_GCRtcMatchViewController_MY7 () <SDCycleScrollViewDelegate>

/** json */
@property (nonatomic, strong) MOAnimationView   *animationView;

/// 提示文案 （当前男性才提示）
@property (nonatomic, strong) UILabel           *matchTipLab;

/** 后台等待按钮 */
@property (nonatomic, strong) UIButton          *backgroundMatchBtn;

/** 直接退出 */
@property (nonatomic, strong) UIButton         *immediateExitBtn;

/** 弹幕轮播 */
@property (nonatomic, strong) SDCycleScrollView *bulletScreenView;

/** 弹幕数据 */
@property (nonatomic, strong) NSMutableArray <NSString *> *bulletScreenData;

/** 是否后台等待 */
@property (nonatomic, assign) BOOL            isBackgroundMatch;

// channel 处理
@property (nonatomic, strong) NSString *channel;

@end


@implementation QX9_GCRtcMatchViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.statusBarStyle = MWStatusBarStyleDarkContent;
    [self initNavigationItemWithTitle:self.matchType == GCCallTypeVideoMatch ? @"视频速配" : @"语音速配" backgroundColor:nil showLine:NO];
    [self configSubViews];
    [self getRtcMatchBulletScreen];
    [self getMatchTip];
    
    [self addNotification];
}


/// 退出页面
- (void)dealloc {
    
    if ([self.delegate respondsToSelector:@selector(exitActionOnMatchViewController:isBackgroundMatch:)]) {
        [self.delegate exitActionOnMatchViewController:self isBackgroundMatch:self.isBackgroundMatch];
    }
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


- (void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(terminationMatch) name:GCNotification_DidReceivedTerminationMatch object:nil];
}

#pragma mark - notification

- (void)terminationMatch
{
    [self exitAction];
}

#pragma mark - 配置UI
- (void)configSubViews {
    
    // 背景
    NSString *imageName = self.matchType == GCCallTypeVideoMatch ? @"rtc_videoMatch_bg" : @"rtc_audioMatch_bg";
    UIImageView *backgroundView = [[UIImageView alloc] initWithImage:[GCRtcModuleService imageNamed:imageName]];
    backgroundView.contentMode = UIViewContentModeScaleAspectFill;
    [self.view addSubview:backgroundView];
    [backgroundView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.offset(0);
    }];
    
    // json
    NSString *jsonName = self.matchType == GCCallTypeVideoMatch ? @"rtc_videoMatch_matching" : @"rtc_audioMatch_matching";
    _animationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
    [_animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
    [_animationView makeContentModel:UIViewContentModeScaleAspectFill];
    [_animationView makeAnimationWithName:jsonName subdirectory:@"Json" bundle:GCRtcModuleService.assetsBundle];
    [_animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
    [self.view addSubview:_animationView];
    [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(-40);
    }];
    
    // 提示语
    UILabel *tipLb = [[[[UILabel.new makeText:@"正在为你寻找有缘人..."] makeTextColor:[GCColor_Text1 colorWithAlphaComponent:0.5]] makeAlignment:(NSTextAlignmentCenter)] makeFont:GCFont_Regular(14)];
    [self.view addSubview:tipLb];
    [tipLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(90);
    }];
    
    // 后台等待
    _backgroundMatchBtn = [[[UIButton.new makeTitle:@"后台等待"] makeTitleFont:GCFont_Regular(16)] makeTitleColor:UIColor.whiteColor];
    _backgroundMatchBtn.backgroundColor = self.matchType == GCCallTypeVideoMatch ? GCColor_Main : GCColor_DarkPurple;
    [_backgroundMatchBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [_backgroundMatchBtn addTarget:self action:@selector(backgroundMatchBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
    [self.view addSubview:_backgroundMatchBtn];
    [_backgroundMatchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.centerX.offset(0);
        make.top.equalTo(tipLb.mas_bottom).offset(20);
        make.width.offset(146);
        make.height.offset(44);
    }];
    
    
    UIColor *mainColor =   self.matchType == GCCallTypeVideoMatch ? GCColor_Main : GCColor_DarkPurple;
    
    _immediateExitBtn = [[[UIButton.new makeTitle:@"直接退出"] makeTitleFont:GCFont_Regular(16)] makeTitleColor:mainColor];
    _immediateExitBtn.backgroundColor = [UIColor clearColor];
    [_immediateExitBtn roundCornerRadius:10 borderWidth:1 borderColor:mainColor];
    [_immediateExitBtn addTarget:self action:@selector(exitAction) forControlEvents:(UIControlEventTouchUpInside)];
    [self.view addSubview:_immediateExitBtn];
    [_immediateExitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(_backgroundMatchBtn.mas_bottom).offset(20);
        make.width.offset(146);
        make.height.offset(44);
    }];
    
    
    // 弹幕轮播
    self.bulletScreenView.titlesGroup = self.bulletScreenData;
}


#pragma mark - Getter
/// 弹幕轮播
- (SDCycleScrollView *)bulletScreenView {
    if (!_bulletScreenView) {
        // 设置渐变背景
        UIColor *color = self.matchType == GCCallTypeVideoMatch ? GCColorFromString(@"#FFD0D2") : GCColorFromString(@"#E2BDFF");
        UIView *bgView = [[UIView alloc] initWithFrame:(CGRectMake(16, Screen_H - 64 - 26, Screen_W - 32, 26))];;
        CAGradientLayer *gradientLayer =  [CAGradientLayer layer];
        gradientLayer.frame = bgView.bounds;
        [gradientLayer setColors:@[(id)[color colorWithAlphaComponent:0].CGColor, (id)[color colorWithAlphaComponent:0.7].CGColor, (id)[color colorWithAlphaComponent:0.7].CGColor, (id)[color colorWithAlphaComponent:0].CGColor]];
        gradientLayer.startPoint = CGPointMake(0, 0);
        gradientLayer.endPoint = CGPointMake(1, 0);
        [bgView.layer addSublayer:gradientLayer];
        [self.view addSubview:bgView];
        
        // 轮播容器
        _bulletScreenView = [[SDCycleScrollView alloc] initWithFrame:bgView.frame];
        _bulletScreenView.delegate = self;
        _bulletScreenView.autoScrollTimeInterval = 5;
        _bulletScreenView.scrollDirection = UICollectionViewScrollDirectionVertical;
        _bulletScreenView.onlyDisplayText = YES;
        _bulletScreenView.userInteractionEnabled = NO;
        _bulletScreenView.titleLabelTextFont = GCFont_Regular(11);
        _bulletScreenView.titleLabelTextColor = [GCColor_Text1 colorWithAlphaComponent:0.5];
        _bulletScreenView.titleLabelTextAlignment = NSTextAlignmentCenter;
        _bulletScreenView.titleLabelBackgroundColor = UIColor.clearColor;
        [self.view addSubview:_bulletScreenView];
    }
    return _bulletScreenView;
}

/// 提示文本
- (UILabel *)matchTipLab {
    if (!_matchTipLab) {
        _matchTipLab = [UILabel new];
        UIColor *color = self.matchType == GCCallTypeVideoMatch ? GCColor_Main : GCColor_DarkPurple;
        _matchTipLab.textColor = color;
        _matchTipLab.font = GCFont_Regular(12);
        _matchTipLab.numberOfLines = 0;
        [_matchTipLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
        UIView *bgView = [[UIView alloc] init];
        [bgView roundCornerRadius:8 borderWidth:1.5 borderColor:[color colorWithAlphaComponent:0.08]];
        bgView.backgroundColor = self.matchType == GCCallTypeVideoMatch ? GCColorFromStringA(@"#FFCED1", 0.8) : GCColorFromString(@"#E2BDFF");
        [self.view addSubview:bgView];
        [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(NaviBar_H + 10);
            make.left.offset(16);
            make.right.offset(-16);
        }];
        
        [bgView addSubview:_matchTipLab];
        [_matchTipLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(bgView).insets(UIEdgeInsetsMake(8, 10, 8, 12));
        }];
        
        UIButton *btnClose = [UIButton new];
        [btnClose setImage:[GCRtcModuleService imageNamed:self.matchType == GCCallTypeVideoMatch ? @"rtc_videoMatch_tipClose" : @"rtc_audioMatch_tipClose"] forState:UIControlStateNormal];
        [btnClose addTarget:self action:@selector(closeTip:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:btnClose];
        [btnClose mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(bgView.mas_top).offset(-15);
            make.right.equalTo(bgView.mas_right).offset(16);
            make.width.height.mas_equalTo(44);
        }];
        
    }
    return _matchTipLab;
}

/// 弹幕数据
- (NSMutableArray<NSString *> *)bulletScreenData {
    if (!_bulletScreenData) {
        _bulletScreenData = [NSMutableArray arrayWithArray:@[self.defaultBulletScreen]];
    }
    return _bulletScreenData;
}

///  默认的第一个弹幕
- (NSString *)defaultBulletScreen {
    return self.matchType == GCCallTypeAudioMatch ? @"语音匹配时长越长，积分越多" : @"视频匹配时长越长，积分越多";;
}


#pragma mark - 点击事件
/// 后台等待
- (void)backgroundMatchBtnAction {
    self.isBackgroundMatch = YES;
    [self.navigationController popViewControllerAnimated:YES];
}


- (void)exitAction{
    self.isBackgroundMatch = NO;
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)closeTip:(UIButton *)sender {
    [self.matchTipLab.superview removeFromSuperview];
    [sender removeFromSuperview];
}

#pragma mark - 提示文案
- (void)getMatchTip {
    if (MWCache.user.gender != GCGenderTypeMale) return;

    // 获取通话信息
    WeakSelf(self);
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        GCRtcInfo *data = response.data;
        weakself.matchTipLab.text = [NSString stringWithFormat:@"%@速配成功后有10秒钟互相筛选环节，不满意可挂断，10秒钟内不收费，若10秒钟内没有挂断，会进入正式聊天交友环节，此环节需消耗%lld金币/分钟", self.matchType == GCCallTypeVideoMatch ? @"视频" : @"语音", data.audioCoin/100];

    }] makeDataClass:GCRtcInfo.class] getMatchInfo:self.matchType];

}

#pragma mark - 获取弹幕
- (void)getRtcMatchBulletScreen {
    __weak typeof(self) weakSelf = self;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                
        if (response.isSuccess) {
            [weakSelf.bulletScreenData addObjectsFromArray:[response.data valueForKey:@"screens"]];
            [weakSelf resetBulletScreen];
        }
    }] getRtcMatchBulletScreen:self.matchType];
}

/// 弹幕更新后，重置下轮播图
- (void)resetBulletScreen {
    // 需要先释放，否则重置数据源会直接往下滚一个，导致顺序错误
    MWRemoveView(_bulletScreenView);
    self.bulletScreenView.titlesGroup = self.bulletScreenData;
}


@end
