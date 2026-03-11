//
//  GCCallView.m
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//

#import "GCCallView.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTimer.h>
#import <AFBrowser/AFPlayerView.h>
#import <AFBrowser/AFBrowserItem.h>
#import "QX9_GCCallBottomBar_MY7.h"
#import "GCCallFloatView.h"
#import "QX9_GCRtcViewModel_MY7.h"
#import <GCPublic/GCUserModel.h>
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCGiftModel.h"
#import "TCYGCGiftVapView.h"
#import "QX9_GCCallUserInfoView_MY7.h"
#import "QX9_GCCallRightView_MY7.h"
#import "TCYGCApi+Rtc.h"
#import "QX9_GCRtcCounDownView_MY7.h"
#import "QX9_GCFirstChargeAlertView_MY7.h"
#import "AttributedStringCommon.h"
#import "TCYGCApi+Public.h"

@interface GCCallView () <QX9_GCCallBottomBarDelegate_MY7>

/** 对方头像 */
/** 新版本隐藏头像*/
//@property (nonatomic, strong) UIImageView        *remoteAvatarImgView;

/** 对方昵称 */
//@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *remoteNickNameLb;
@property (nonatomic, strong) QX9_GCCallUserInfoView_MY7 *remoteUserView;



/** 通话状态/音频通话的计时 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *callStatusLb;

/** 视频通话的计时 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *timeLb;


/** 通话费用 */
@property (nonatomic, strong)QX9_GCStrokeLabel_MY7 *callCostLb;

/** 对方已关闭摄像头的提示 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *remoteCloseCameraTipLb;

/** 底部按钮 */
@property (nonatomic, strong) QX9_GCCallBottomBar_MY7    *bottomBar;

/** viewModel */
@property (nonatomic, strong) QX9_GCRtcViewModel_MY7     *vm;

/** 定时器 */
//@property (nonatomic, strong) AFTimer            *timer;
//@property (nonatomic, strong) AFTimer            *tipsTimer;

/** 通话时间 */
@property (nonatomic, assign) NSUInteger         callTime;


/** 毛玻璃背景 */
@property (nonatomic, strong) UIVisualEffectView *effectView;

/** 毛玻璃背景的图片 */
@property (nonatomic, strong) UIImageView        *backgroundImageView;

/** 播放器，播放对方的推荐视频 */
@property (nonatomic, strong) AFPlayerView       *playerView;

@property (nonatomic, strong) GCGiftVapView *vapView;

// 充值 、礼物
@property (nonatomic, strong)QX9_GCCallRightView_MY7 *rightView;

// 直播间提示语句
@property (nonatomic, strong)QX9_GCStrokeLabel_MY7 *roomTipsLabel;

//余额只够播放60s 倒计时
@property (nonatomic, strong)QX9_GCRtcCounDownView_MY7 *countDownView;

//男性用户显示真人认证、实名认证
@property (nonatomic, strong)UIView *realLabelView;

// 免费视频、免费语音
@property (nonatomic, strong)UILabel *freeRtcLabel;

// 不合法的违规提示
@property (nonatomic, strong)QX9_GCStrokeLabel_MY7 *illegalTipsLable;

@end



@implementation GCCallView

- (void)dealloc {
    NSLog(@"-------------------------- GCCallView 释放 --------------------------");
    [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_DidReceivedChatMessage object:nil];
    [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_MessageRechrgeSuccess object:nil];
}

- (void)didMoveToSuperview {
    if (!self.superview) {
        [_playerView stop];
    }
}



#pragma mark - 构造

- (instancetype)init {
    if (self = [super initWithFrame:(CGRectMake(0, 0, Screen_W, Screen_H))]) {
        [self configSubViews];
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)]];
        [self addObserver];
    }
    return self;
}

/// 礼物动效
- (GCGiftVapView *)vapView {
    if (!_vapView) {
        _vapView = [[GCGiftVapView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
        _vapView.userInteractionEnabled = NO;
        NSInteger insertIdx = self.viewController.view.subviews.count -1;
        for (NSInteger i = self.viewController.view.subviews.count -1; i > 0 ; i --) {
            UIView *subV = self.viewController.view.subviews[i];
            if (subV.tag > GCChatViewLevel_VapView) {
                insertIdx = MAX(0, i);
            }
        }
        [self.viewController.view insertSubview:_vapView atIndex:insertIdx];
    }
    return _vapView;
}

#pragma mark - 收到礼物通知

- (void)addObserver
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedMessage:) name:GCNotification_DidReceivedChatMessage object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rechargeSuccess:) name:GCNotification_MessageRechrgeSuccess object:nil];
}


- (void)didReceivedMessage:(NSNotification *)notification {
    
    GCMessage *msg = notification.object;
    if(msg.msgType != GCMessageType_Gift){
        return;
    }
    
    GCGiftMessageContent *content = msg.content;
    GCGiftModel *msgGift = [GCGiftModel yy_modelWithJSON:content.gift];
    GCGiftDisplayPriority priority = GCGiftDisplayPriorityLow;
    if (content.userId == MWCache.user.userId) {
        priority = GCGiftDisplayPriorityNormal;
    }
    if (msg.fromId == MWCache.user.userId) {
        priority = GCGiftDisplayPriorityHigh;
    }
    
    [self.vapView addGiftModel:msgGift priority:priority];
    
}


- (void)rechargeSuccess:(NSNotification *)note
{
    //[self showRechargeSuccessAlert];
    if (!self.vm.local.isCaller) {
        [self realAccept];
    }
}

#pragma mark - Getter
// 悬浮窗口
- (GCCallFloatView *)floatView {
    if (!_floatView) {
        _floatView = [[GCCallFloatView alloc] initWithType:(self.vm.callType)];
        if (self.vm.isAudio) _floatView.alpha = 0;
        if (self.vm) [_floatView updateStatusWithViewModel:self.vm];
    }
    return _floatView;
}

/// 全屏渲染视图
- (UIView *)fullScreenView {
    return self.vm.localViewState == GCVideoViewStateFullScreen ? self.localView : self.remoteView;
}

/// 小屏渲染视图
- (UIView *)smallScreenView {
    return self.vm.localViewState == GCVideoViewStateFullScreen ? self.remoteView : self.localView;
}

// 远端预览视图
- (UIView *)remoteView {
    if (!_remoteView) {
        _remoteView = UIView.new;
        _remoteView.frame = UIScreen.mainScreen.bounds;
        _remoteView.userInteractionEnabled = NO;
    }
    return _remoteView;
}

// 本地预览视图
- (UIView *)localView {
    if (!_localView) {
        _localView = UIView.new;
        _localView.frame = UIScreen.mainScreen.bounds;
        _localView.userInteractionEnabled = NO;
    }
    return _localView;
}

// 毛玻璃
- (UIVisualEffectView *)effectView {
    if (!_effectView) {
        self.backgroundImageView = [[UIImageView alloc] initWithFrame:self.bounds];
        self.backgroundImageView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:self.backgroundImageView];
        UIView *coverView = [[UIView alloc] initWithFrame:self.bounds];
        coverView.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.2];
        [self.backgroundImageView addSubview:coverView];
       // UIBlurEffect *blurEffect = [UIBlurEffect mwui_effectWithBlurRadius:20];
        UIBlurEffect *blurEffect = [UIBlurEffect mwui_effectWithBlurRadius:10];
//        [UIBlurEffect mwui_effectWithBlurRadius:20];
        //[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
        _effectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
        _effectView.frame = self.bounds;
        _effectView.userInteractionEnabled = NO;
    }
    return _effectView;
}

/// 通话计时
- (QX9_GCStrokeLabel_MY7 *)timeLb {
    if (!_timeLb) {
        _timeLb = [[QX9_GCStrokeLabel_MY7.new makeFont:self.vm.isAudio ? GCFont_Regular(22) : GCFont_Regular(22)] makeTextColor:UIColor.whiteColor];
        _timeLb.strokeWidth = 1;
        _timeLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _timeLb.shadowOffset = CGSizeMake(1, 1);
        [self addSubview:_timeLb];
        [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {

           // make.bottom.offset(-202 - SafeArea_H);
           // make.bottom.offset(-170 - SafeArea_H);
            make.bottom.offset(-250 - SafeArea_H);
            make.centerX.offset(0);
        }];
    }
    return _timeLb;
}



/// 对方关闭摄像头的提示
- (QX9_GCStrokeLabel_MY7 *)remoteCloseCameraTipLb {
    if (!_remoteCloseCameraTipLb) {
        _remoteCloseCameraTipLb = [[[QX9_GCStrokeLabel_MY7.new makeFont:GCFont_Regular(16)] makeTextColor:UIColor.whiteColor] makeAlignment:(NSTextAlignmentCenter)];
        _remoteCloseCameraTipLb.strokeWidth = 1;
        _remoteCloseCameraTipLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _remoteCloseCameraTipLb.shadowOffset = CGSizeMake(1, 1);
        [self addSubview:_remoteCloseCameraTipLb];
        [_remoteCloseCameraTipLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
           // make.centerX.offset(0);
           // make.bottom.equalTo();
        }];
    }
    return _remoteCloseCameraTipLb;
}

/// 推荐视频播放器
- (AFPlayerView *)playerView {
    if (!_playerView) {
        _playerView = [AFPlayerView playerViewWithSharePlayer:NO];
        _playerView.playerId = GCPlayerId_RtcCall;
        [self insertSubview:_playerView aboveSubview:self.effectView];
        [_playerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _playerView;
}

- (QX9_GCStrokeLabel_MY7 *)callCostLb
{
    if(!_callCostLb){
        _callCostLb = [[[QX9_GCStrokeLabel_MY7.new makeTextColor:[UIColor colorWithWhite:1 alpha:0.8]] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentCenter)];
        _callCostLb.strokeWidth = 1;
        _callCostLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _callCostLb.shadowOffset = CGSizeMake(1, 1);
        [self addSubview:_callCostLb];
        [_callCostLb mas_makeConstraints:^(MASConstraintMaker *make) {
           // make.bottom.offset(-250 - SafeArea_H);
            make.bottom.offset(-280 - SafeArea_H);
            make.centerX.offset(0);
           // make.height.equalTo(@(14));
        }];
    }
    return _callCostLb;
}


- (UILabel *)freeRtcLabel
{
    if(!_freeRtcLabel){
       // _freeRtcLabel = [[[QX9_GCStrokeLabel_MY7.new makeTextColor:[UIColor colorWithWhite:1 alpha:0.8]] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentCenter)];
        _freeRtcLabel = UILabel.new;
        _freeRtcLabel.clipsToBounds = YES;
        _freeRtcLabel.layer.cornerRadius = 5.0f;
        
        _freeRtcLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6];
        
        [self addSubview:_freeRtcLabel];
        
        NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@" 免费畅聊" font:GCFont_Regular(14) textColor:[UIColor whiteColor] scale:NO];
        NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"1分钟 " font:GCFont_Regular(14) textColor:[UIColor colorWithHexString:@"#F14075"] scale:NO];
        
        [as appendAttributedString:as1];
        

        _freeRtcLabel.attributedText = as;
        
        [_freeRtcLabel mas_makeConstraints:^(MASConstraintMaker *make) {
           // make.bottom.offset(-280 - SafeArea_H-20);
            make.bottom.equalTo(self.callCostLb.mas_top).offset(-5);
            make.centerX.offset(0);
            make.height.equalTo(@(18));
        }];
    }
    return _freeRtcLabel;
}




- (QX9_GCCallRightView_MY7 *)rightView
{
    if(!_rightView){
        _rightView = [[QX9_GCCallRightView_MY7 alloc] init];
        _rightView.userId = self.vm.remote.user.userId;
        WeakSelf(self)
        _rightView.rightHandler = ^(NSInteger index) {
            if(index == 0){
                [weakself giftActionWithBottomBar:nil];
            }else{
                // 充值
                [weakself rechargeAction];
            }
        };
        [self addSubview:self.rightView];
    }
    return _rightView;
}


- (QX9_GCStrokeLabel_MY7 *)roomTipsLabel
{
    if(!_roomTipsLabel){
        _roomTipsLabel = [[[QX9_GCStrokeLabel_MY7.new makeTextColor:[UIColor colorWithWhite:1 alpha:0.8]] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentLeft)];
        _roomTipsLabel.strokeWidth = 1;
        _roomTipsLabel.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _roomTipsLabel.shadowOffset = CGSizeMake(1, 1);
        _roomTipsLabel.numberOfLines = 0;
        //_roomTipsLabel.backgroundColor = UIColor.redColor;
        _roomTipsLabel.text = @"严禁通过引流其他App、网站/添加外部联系方式/约线下见面等理由进行引流、广告等违规行为，系统检测将自动中断通话，频繁违规将进行封号处理！";
        [self addSubview:_roomTipsLabel];
        
    }
    return _roomTipsLabel;
}

- (QX9_GCStrokeLabel_MY7 *)illegalTipsLable
{
    if (!_illegalTipsLable) {
        _illegalTipsLable = [[[QX9_GCStrokeLabel_MY7.new makeTextColor:[UIColor redColor]] makeFont:GCFont_Regular(12)] makeAlignment:(NSTextAlignmentLeft)];
        _illegalTipsLable.strokeWidth = 1;
        _illegalTipsLable.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _illegalTipsLable.shadowOffset = CGSizeMake(1, 1);
        _illegalTipsLable.numberOfLines = 0;
        //_roomTipsLabel.backgroundColor = UIColor.redColor;
        [self addSubview:_illegalTipsLable];
    }
    return _illegalTipsLable;
}

- (QX9_GCRtcCounDownView_MY7 *)countDownView
{
    if(!_countDownView){
        _countDownView = [[QX9_GCRtcCounDownView_MY7 alloc] init];
        [self addSubview:_countDownView];
        
        CGFloat top = StatusBar_H +10+50+15;
        //[_countDownView]
        [_countDownView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.mas_top).offset(top);
            make.left.equalTo(self.mas_left).offset(5);
            make.width.equalTo(@(150));
            make.height.equalTo(@(50));
        }];
        
    }
    return _countDownView;
}


- (UIView *)realLabelView
{
    if(!_realLabelView){
        _realLabelView = UIView.new;
        CGFloat height = 46;
        CGFloat width = 86;
        [self addSubview:_realLabelView];
        CGFloat top = StatusBar_H +10+50+15 + 60;
        [_realLabelView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.mas_top).offset(top);
            make.left.equalTo(self.mas_left).offset(5);
            make.width.equalTo(@(width));
            make.height.equalTo(@(height));
        }];
        
        UIImageView *realPersonImgV = UIImageView.new;
        realPersonImgV.image = [GCRtcModuleService imageNamed:@"rtc_real_person"];
        [_realLabelView addSubview:realPersonImgV];
        
        UIImageView *realNameImgV = UIImageView.new;
        realNameImgV.image = [GCRtcModuleService imageNamed:@"rtc_real_name"];
        [_realLabelView addSubview:realNameImgV];
        
        [realPersonImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.offset(0);
            make.width.equalTo(@(width));
            make.height.equalTo(@(20));
        }];
        
        [realNameImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(0);
            make.left.offset(0);
            make.width.equalTo(@(width));
            make.height.equalTo(@(20));
        }];
    }
    
    return _realLabelView;
    
}

#pragma mark - 定时器


- (void)updateTipsLabel
{
    if(self.vm.tipSpaceInterval == 10){
        if(self.vm.tipIndex > 1){
            self.vm.tipIndex = 0;
        }else{
            self.vm.tipIndex += 1;
        }
        NSString *text = [self.vm tipsDescription:self.vm.tipIndex];
        self.roomTipsLabel.text = text;
    }
}


#pragma mark - UI
- (void)configSubViews {

    // 背景
    [self addSubview:self.effectView];

    // 对方头像
    
    _remoteUserView = [[QX9_GCCallUserInfoView_MY7 alloc] init];
    [self addSubview:_remoteUserView];
    

    // 状态
    _callStatusLb = [[[[QX9_GCStrokeLabel_MY7 new] makeFont:GCFont_Regular(14)] makeTextColor:[UIColor.whiteColor colorWithAlphaComponent:0.8]] makeNumberOfLines:1];
    _callStatusLb.hidden = YES; // 先隐藏
    _callStatusLb.strokeWidth = 1;
    _callStatusLb.shadowOffset = CGSizeMake(1, 1);
    _callStatusLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
    [self addSubview:_callStatusLb];

    // 底部按钮
    _bottomBar = QX9_GCCallBottomBar_MY7.new;
    _bottomBar.delegate = self;
    [self addSubview:_bottomBar];

    // 布局
    [_bottomBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(254 + SafeArea_H);
        make.left.right.bottom.offset(0);
    }];
    
   
}

/// 布局
- (void)layoutConstraints {

    [_remoteUserView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(StatusBar_H + 16);
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(Screen_W-120-80));
        make.height.equalTo(@(64));
    }];
    [self addSubview:self.bottomBar.scaleBtn];
    
    
   // self.callStatusLb.hidden = !self.vm.isAudio;
    
    if(self.vm.isAudio){
        self.callStatusLb.hidden = !self.vm.isAudio;
        [_callStatusLb mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.bottom.offset(-202 - SafeArea_H);
            make.bottom.offset(-170 - SafeArea_H);
            make.centerX.offset(0);
        }];
    }

    
}

#pragma mark - 绑定数据
- (void)attachViewModel:(QX9_GCRtcViewModel_MY7 *)vm {
    
    if (!vm || self.vm == vm) return;
    self.vm = vm;
    
    

    
    if (self.vm.local.isCaller) {
        // 男用户主动拨打，需要获取卡信息
        [self handlerCallerFreeCard];
    }else{
        // 视频和语音速配需要请求接口获取视频卡数据
        if (MWCache.user.isMale &&
            (self.vm.callType == GCCallTypeVideoMatch || self.vm.callType == GCCallTypeAudioMatch)) {
            [self handlerAudioVideoMatch];
        }
    }
    
    
    
    
    // 更新约束
    [self layoutConstraints];
    // 更新状态
    [self updateStatus];
    // 更新底部按钮
    [self.bottomBar updateWithViewModel:vm];
    // 更新远端用户数据
    [self updateRemoteUser];
    // 更新视频通话预览视图
    [self updateVideoView];
    // 更新播放器
    [self updatePlayerView];
    // 绑定KVO监听
    [self addKVO];
    /// 余额不足弹窗
    //[self alertRechargeView];
}

/// KVO自动更新
- (void)addKVO {

    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    
    // 视频通话
    if (!self.vm.isAudio) {
        // 监听画面变化
        [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, localViewState) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            [weakSelf updateVideoView];
        }];
        // 监听对方视频信息变化
        /*
        [self.KVOController observe:self.vm.remote keyPath:GCKeyPath(self.vm.remote, video) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            [weakSelf updatePlayerView];
        }];*/
        
        if([self.vm.local.user isMale]){
            [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, totalTime) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
                [weakSelf updateFlickerTimeView];
            }];
        }
    }
    
    // 监听通话状态变化
    [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, status) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {

        [weakSelf updateStatus];
        [weakSelf.bottomBar updateWithViewModel:object];
        [weakSelf updatePlayerView];
    }];
    
    // 监听通话时长变化
    [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, callTime) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
        //[weakSelf updateCountDownStatus];
        
    }];

    // 监听用户数据变化
    GCUserModel *user = self.vm.remote.user;
    [self.KVOController observe:user keyPath:GCKeyPath(user, avatar) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRemoteUser];
    }];
    [self.KVOController observe:user keyPath:GCKeyPath(user, nickname) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        //weakSelf.remoteNickNameLb.text = user.nickname ?: @"";
        [weakSelf.remoteUserView updateUserInfo:user];
    }];
    
    [self.KVOController observe:user keyPath:GCKeyPath(user, birthDay) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        //weakSelf.remoteNickNameLb.text = user.nickname ?: @"";
        [weakSelf.remoteUserView updateUserInfo:user];
    }];
    
    //监听对方摄像头是否开启关闭
    [self.KVOController observe:self.vm.remote keyPath:GCKeyPath(self.vm.remote, cameraEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRemoteView];
    }];
    
    //监听自己摄像头是否开启关闭
    [self.KVOController observe:self.vm.local keyPath:GCKeyPath(self.vm.local, cameraEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf observerLocalCamera];
    }];
    
    //监听自己是否开启 看对方开关
    [self.KVOController observe:self.vm.local keyPath:GCKeyPath(self.vm.local, isLookOther) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateLookOtherStatus];
    }];
    
    
    // 监听通话时长变化
    [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, tipSpaceInterval) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {

        [weakSelf updateTipsLabel];
    }];
    
    //监听 违规提示变化
    [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, rtcIllegallyAlertTime) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {

        [weakSelf updateIllegalTipsLable];
    }];
    
    // 黑屏处理
    [self.KVOController observe:self.vm keyPath:GCKeyPath(self.vm, rtcIllegallyBlackScrrenTime) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRtcViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {

        [weakSelf updateBlackScreen];
    }];
    
    
}


// 主动拨打视频弹框处理
- (void)handlerCallerFreeCard
{
    if (MWCache.user.isFemale) {
        return;
    }
    WeakSelf(self);
    [self requestFreeCardInfo:^(QX9_GCFreeCardModel_MY7 *cardInfo) {
        weakself.vm.freeCardInfo = cardInfo;
        //[weakself handlerCallerRechargeView:cardInfo];
    }];
}


- (void)handlerAudioVideoMatch
{
    WeakSelf(self);
    [self requestFreeCardInfo:^(QX9_GCFreeCardModel_MY7 *cardInfo) {
        weakself.vm.freeCardInfo = cardInfo;
    }];
}

// 主动接听视频弹框处理
- (void)handlerAcceptFreeCard:(GCRtcInfo *)rtcInfo
{
    WeakSelf(self);
    [self requestFreeCardInfo:^(QX9_GCFreeCardModel_MY7 *cardInfo) {
        weakself.vm.freeCardInfo = cardInfo;
        
        if (weakself.vm.isAudio) {
            [weakself handlerAccpetVoiceRechargeView:cardInfo rtcInfo:rtcInfo];
        }else{
            [weakself handlerAccpetRechargeView:cardInfo rtcInfo:rtcInfo];
        }
        
    }];
}

#pragma mark - 更新UI
/// 更新远端用户数据
- (void)updateRemoteUser {
    GCUserModel *user = self.vm.remote.user;
    [self.backgroundImageView sd_setImageWithURL:[NSURL URLWithString:user.avatar ?: @""] placeholderImage:PlaceholderImage_UserAvatar];
   // [self.remoteAvatarImgView sd_setImageWithURL:[NSURL URLWithString:[user.avatar gc_imageUrlWithQuality:40] ?: @""] placeholderImage:PlaceholderImage_UserAvatar];
    if (!self.vm.isAudio) {
        [self.floatView.removeAvatarView sd_setImageWithURL:[NSURL URLWithString:user.avatar ?: @""] placeholderImage:PlaceholderImage_UserAvatar];
    }
    [_remoteUserView updateUserInfo:user];
   // _remoteNickNameLb.text = user.nickname ?: @"";
}

/// 更新远端视图状态
- (void)updateRemoteView {
    if (self.vm.remote.cameraEnable) {
        self.remoteCloseCameraTipLb.text = @"";
        [self insertSubview:self.remoteView aboveSubview:self.effectView];
        [self.remoteView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.bottom.offset(0);
        }];
    } else {
        self.remoteCloseCameraTipLb.text = @"对方已关闭摄像头";
        if (self.remoteView.superview) [self.remoteView removeFromSuperview];
    }
    
    if (_remoteCloseCameraTipLb) {
        [_remoteCloseCameraTipLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.equalTo(self.roomTipsLabel.mas_top).offset(-10);
            
            
        }];
    }
    
    [self updateVideoView];
}

/// 更新本地和远端视图
- (void)updateVideoView {
    if (self.vm.isAudio) return;
    
    // 添加远端视图
    if (self.vm.localViewState == GCVideoViewStateSmallScreen && (!self.vm.remote.cameraEnable || self.vm.local.isLookOther)) {
        // 对方视图为全屏，且(关闭了摄像头 || 不看对方)，移除远端渲染
        if (self.remoteView.superview) [self.remoteView removeFromSuperview];
    } else {
        [self insertSubview:self.fullScreenView aboveSubview:self.effectView];
        [self.fullScreenView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.bottom.offset(0);
        }];
    }
    
    // floatView添加到Window
    [UIApplication.sharedApplication.delegate.window addSubview:self.floatView];
    [self.floatView.contentView insertSubview:self.smallScreenView atIndex:0];
   
    
    [self.smallScreenView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.bottom.offset(0);
    }];
    
    
    [self.floatView enableCamera:self.vm.localViewState == GCVideoViewStateFullScreen ? self.vm.remote.cameraEnable : self.vm.local.cameraEnable];
}

- (void)updateCallCostStatus
{
    NSString *displayRecommendCallPrice = self.vm.displayRecommendCallPrice;
    
    BOOL isDialingOrInviting = (self.vm.status == GCCallStatusDialing ||
                                self.vm.status == GCCallStatusInviting );
    
    
    if(self.vm.status == GCCallStatusInviting)  {
        self.callCostLb.text = @"";
    }else if(self.vm.status == GCCallStatusFinished)  {
        //通话结束，字符串置为空，加一个判断逻辑
        self.callCostLb.text = @"";
    }else{
        self.callCostLb.text = displayRecommendCallPrice;
    }
    
   // self.callCostLb.text = displayRecommendCallPrice;
    
    if(isDialingOrInviting){
        
        CGFloat offsetY = self.vm.isAudio ? 280:280;
        [_callCostLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-offsetY - SafeArea_H);
            make.centerX.offset(0);
        }];
    }else{
        [_callCostLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-280 - SafeArea_H);
            make.centerX.offset(0);
        }];
    }
   
}


- (void)updateLookOtherStatus
{
    if(!self.vm.local.isLookOther && self.vm.remote.cameraEnable){
        // 看对方 并且对方开启了摄像头
        [self insertSubview:self.fullScreenView aboveSubview:self.effectView];
        [self.fullScreenView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.bottom.offset(0);
        }];
    }else{
        // 不看对方
        if (self.remoteView.superview) [self.remoteView removeFromSuperview];
    }
}

- (void)updateIllegalTipsLable{
    
    if (self.vm.rtcIllegallyAlertTime == 0) {
        if (_illegalTipsLable) {
            MWRemoveView(_illegalTipsLable);
        }
        return;
    }
    
    if (self.vm.illegallyTips.length == 0) {
        return;
    }
    self.illegalTipsLable.text = self.vm.illegallyTips;
    [self.illegalTipsLable mas_remakeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.callCostLb.mas_bottom).offset(15);
        make.bottom.offset(-170 - SafeArea_H);
        make.width.lessThanOrEqualTo(@(Screen_W-110));
        make.centerX.offset(0);
    }];
    
    
    
}


- (void)updateBlackScreen
{
    if (self.vm.rtcIllegallyBlackScrrenTime == 0) {
        
       // 要延时一会
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            GCLog(@"关闭黑屏，开始显示默认图片");
            self.backgroundImageView.image = nil;
            [self.backgroundImageView sd_setImageWithURL:[NSURL URLWithString:self.vm.remote.user.avatar ?: @""] placeholderImage:PlaceholderImage_UserAvatar];
        });
        return;
    }
    
    self.backgroundImageView.image = [UIImage imageWithColor:UIColor.blackColor];
}

/// 更新状态
- (void)updateStatus {

    [_floatView updateStatusWithViewModel:self.vm];
    
    [self updateCallCostStatus];
    
    [self updateRightView];
    
    [self updateRealLabelView];
    
    // 更新免费聊天状态
    [self updateFreeLabelStatus];
    
    switch (self.vm.status) {
        // 拨号中、邀请中
        case GCCallStatusDialing:
        case GCCallStatusInviting: {
            if (self.vm.isAudio) {
                // 语音
                self.callStatusLb.text = self.vm.local.isCaller ? @"正在呼叫..." : @"正在呼叫你...";
            } else {
                // 视频
                self.callStatusLb.text = @"视频连接中，请稍后...";
            }
            [self.bottomBar.scaleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.mas_left).offset(5);
                make.top.equalTo(self.mas_top).offset(StatusBar_H + 10);
                make.width.offset(50);
                make.height.offset(50);
            }];
            
        }
            break;
            
            // 连接中
        case GCCallStatusConnecting: {
            if (self.vm.isAudio) {
                // 语音
                self.callStatusLb.text = @"连接中";
            } else {
                // 视频
                self.callStatusLb.text = @"视频连接中，请稍后...";
            }
            [self.bottomBar.scaleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.mas_left).offset(5);
                make.top.equalTo(self.mas_top).offset(StatusBar_H + 10);
                make.width.offset(50);
                make.height.offset(50);
            }];
        }
            break;

        // 通话中
        case GCCallStatusCalling: {
            MWRemoveView(_callStatusLb);
            self.timeLb.text = self.vm.displayCallTime;
            [self.bottomBar.scaleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(5);
                make.top.offset(StatusBar_H + 10);
                make.width.offset(50);
                make.height.offset(50);
            }];
        }
            break;

        // 通话结束
        case GCCallStatusFinished: {

            switch (self.vm.local.endReason) {
                case GCCallEndReasonReject:
                    if (self.vm.local.isCaller) {
                        self.callStatusLb.text = @"对方正忙，请稍后再拨";
                    }
                    break;

                case GCCallEndReasonNoResponse:
                    if (self.vm.local.isCaller) {
                        self.callStatusLb.text = @"对方未接听，请稍后再拨";
                    }
                    break;

                case GCCallEndReasonBusy:
                    if (self.vm.local.isCaller) {
                        self.callStatusLb.text = @"对方正忙，请稍后再拨";
                    }
                    break;

                default:
                    break;
            }
        }
            break;

        default:
            break;
    }
}



- (void)updateCountDownStatus
{
    NSString *text = self.vm.displayLeftTime;
    if(text.length >0 ){
        [self.countDownView setTimeLbText:text];
    }
}



- (void)updateRightView
{
    BOOL isDialingOrInviting = (self.vm.status == GCCallStatusDialing ||
                                self.vm.status == GCCallStatusInviting ||
                                self.vm.status == GCCallStatusFinished);
    
    
    BOOL hiddenRightView = YES;
    
    if(self.vm.isAudio){
        // 语音
        hiddenRightView = isDialingOrInviting;
        
    }else{
        // 视频
        if(isDialingOrInviting && !self.vm.local.isCaller){
            // 隐藏
            hiddenRightView = YES;
        }else{
            hiddenRightView = NO;
        }
    }
    if(!hiddenRightView){
        [self.rightView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.bottomBar.mas_top).offset(-25-100);
            make.right.equalTo(self.mas_right);
            make.width.offset(50);
            make.height.offset(140/2*3+20);
        }];
        
        [self.roomTipsLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
           // make.top.equalTo(self.mas_bottom).offset(-250 - SafeArea_H);
           // make.top.equalTo(self.rightView.mas_top).offset(10);
            make.bottom.equalTo(self.callCostLb.mas_top).offset(-40);
            make.left.offset(10);
            make.width.equalTo(@(Screen_W-110));
           // make.height.equalTo(@(100));
           // make.centerX.offset(0);
        }];
        
       // self.roomTipsLabel.hidden = YES;
        
       // [self.tipsTimer fire];
    }
}

/// 更新视频播放器（播放对方视频）
- (void)updatePlayerView {
    // 语音通话 || 已经在通话中 || 不存在审核通过的视频，不播放视频
    
    // 女性用户不展示视频秀
    if([self.vm.local.user isFemale]){
        return;
    }
    
    // 没有视频秀，不展示
    if(!self.vm.remote.browserItem){
        return;
    }
    
    // 如果是视频，通话中不展示
    // 如果是语音全程展示视频
    if(!self.vm.isAudio && self.vm.status == GCCallStatusCalling){
        
        if(_playerView){
            [_playerView stop];
            MWRemoveView(_playerView);
        }
        return;
    }
    
    // 播放视频
    if (self.vm.status != GCCallStatusFinished) {
        [self.playerView playVideoItem:self.vm.remote.browserItem completion:nil];
    }
}


- (void)updateRealLabelView
{
    if(MWCache.user.isMale &&
       self.vm.status == GCCallStatusCalling){
        self.realLabelView.hidden = NO;
    }else{
        MWRemoveView(_realLabelView);
    }
}



- (void)updateFreeLabelStatus
{
    // 女性用户不展示
    if([self.vm.local.user isFemale]){
        
        return;
    }
    // 是否免费
    // 请密度等级达到
    if (self.vm.isAudio && self.vm.rtcInfo.isAudioIntimacyFree) {
        if (_freeRtcLabel) MWRemoveView(_freeRtcLabel);
        return;
    }
    
    if (!self.vm.isAudio && self.vm.rtcInfo.isVideoIntimacyFree) {
        if (_freeRtcLabel) MWRemoveView(_freeRtcLabel);
        return;
    }
    
    
    BOOL isFree = NO;
    
    if (self.vm.local.isCaller) {
        // 男用户主动拨打
        if (self.vm.isAudio) {
            if(self.vm.freeCardInfo && [self.vm.freeCardInfo isVoiceFreeForUserId:self.vm.remote.user.userId]){
                isFree = YES;
            }
            
        }else{
            if(self.vm.freeCardInfo && [self.vm.freeCardInfo isVideoFreeForUserId:self.vm.remote.user.userId]){
                isFree = YES;
            }
        }
        
    }else{
        
        // 男用户接听
        if (self.vm.isAudio) {
            if(self.vm.freeCardInfo && [self.vm.freeCardInfo isVoiceFreeForUserId:self.vm.remote.user.userId]){
                isFree = YES;
            }
            
        }else{
            if(self.vm.freeCardInfo && [self.vm.freeCardInfo isVideoFreeForUserId:self.vm.remote.user.userId]){
                isFree = YES;
            }
        }
    }
    
   
   
    if (!isFree) {
        if (_freeRtcLabel) MWRemoveView(_freeRtcLabel);
        return;
    }
    if (self.vm.status == GCCallStatusDialing ||
        self.vm.status == GCCallStatusInviting) {
        self.freeRtcLabel.hidden = NO;
    }else if (self.vm.status == GCCallStatusCalling){
        
        self.freeRtcLabel.hidden = self.vm.callTime > 60*1000;
        
    }else{
      //  if (_freeRtcLabel) MWRemoveView(_freeRtcLabel);
    }
    
    if (_freeRtcLabel) {
        [_freeRtcLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
           // make.bottom.offset(-280 - SafeArea_H-20);
            make.bottom.equalTo(self.callCostLb.mas_top).offset(-10);
            make.centerX.offset(0);
            make.height.equalTo(@(18));
        }];
    }
    
    
}


///监听自己的摄像头状态
- (void)observerLocalCamera
{
    if(self.vm.local.cameraEnable){
        [self.bottomBar removeCameraTips];
    }else{
        self.vm.flickerTime = 1;
        [self.bottomBar showCameraTips:YES];
    }
}

///更新“开启摄像头闪烁提示”
- (void)updateFlickerTimeView
{
    if(self.vm.local.cameraEnable){
        return;
    }
    if(self.vm.flickerTime > 15){
        self.vm.flickerTime = 0;
        [self.bottomBar removeCameraTips];
    }
    if (self.vm.flickerTime >= 1) {
        self.vm.flickerTime += 1;
        [self.bottomBar flickerCameraTips];
    }
}

#pragma mark - GCCallBottomBarDelegate
/// 拒绝/挂断/取消
- (void)hangupActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(hangupActionOnCallView:)]) {
        [self.delegate hangupActionOnCallView:self];
    }
}



/// 接听
- (void)answerActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    
    if (MWCache.user.isMale /*&& !self.vm.isAudio*/) {
        // 男用户接听逻辑
        [self maleAccept];
        return;
    }
    [self realAccept];
    
}


#pragma mark - 接听逻辑

- (void)maleAccept
{
    // 如果info为空，需要请求接口，实时获取
    WeakSelf(self);
    [[[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        // 展示音视频的弹窗
        GCRtcInfo * info = response.data;
        weakself.vm.rtcInfo = info;
        [weakself handlerAcceptFreeCard:info];
        
    }] makeFailureHandler:^(MWResponseModel *response) {
       
    }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getRtcInfo:self.vm.remote.user.userId];
}


- (void)realAccept
{
    if ([self.delegate respondsToSelector:@selector(answerActionOnCallView:)]) {
        [self.delegate answerActionOnCallView:self];
    }
}


/// 静音
- (void)muteActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(muteActionOnCallView:)]) {
        [self.delegate muteActionOnCallView:self];
    }
}

/// 扬声器
- (void)speakerActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(speakerActionOnCallView:)]) {
        [self.delegate speakerActionOnCallView:self];
    }
}

/// 关闭/开启摄像头
- (void)enableCameraActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(enableCameraActionOnCallView:)]) {
        [self.delegate enableCameraActionOnCallView:self];
    }
}

/// 切换摄像头
- (void)switchCameraActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(switchCameraActionOnCallView:)]) {
        [self.delegate switchCameraActionOnCallView:self];
    }
}


// 美颜开关
- (void)beautyActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar
{
    if ([self.delegate respondsToSelector:@selector(beautyActionOnCallView:)]) {
        [self.delegate beautyActionOnCallView:self];
    }
}

/// 收起
- (void)scaleActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(scaleActionOnCallView:)]) {
        [self.delegate scaleActionOnCallView:self];
    }
}

/// 礼物
- (void)giftActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar {
    if ([self.delegate respondsToSelector:@selector(giftActionOnCallView:)]) {
        [self.delegate giftActionOnCallView:self];
    }
}

- (void)rechargeAction
{
    UIViewController * vc = [GCMineModuleService getRechangeViewController];
    [self pushViewController:vc];
}

- (void)pushViewController:(UIViewController *)viewController {
    
    [GCRtcModuleService animateCallVcToFloatView];
    if (self.viewController.presentingViewController && self.viewController.beingDismissed) {
        UIViewController *pushVc = self.viewController.presentingViewController;
        if ([pushVc isKindOfClass:UITabBarController.class]) {
            pushVc = [(UITabBarController *)pushVc selectedViewController];
        }
        if (![pushVc isKindOfClass:UINavigationController.class]) {
            pushVc = pushVc.navigationController;
        }
        // 如果正在通话控制器，需要收起通话页面再push
        [(UINavigationController *)pushVc pushViewController:viewController animated:YES];
    } else {
        // 不在通话控制器，直接跳
        [self.viewController.navigationController pushViewController:viewController animated:YES];
    }
    
}


// 不看对方
- (void)lookOtherActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar
{
    if ([self.delegate respondsToSelector:@selector(lookOtherActionOnCallView:)]) {
        [self.delegate lookOtherActionOnCallView:self];
    }
}

#pragma mark - 点击隐藏

- (void)tapAction {
    if (self.vm.isAudio) return;
    if (self.vm.status != GCCallStatusCalling) return;
    self.bottomBar.alpha = self.bottomBar.alpha > 0 ? 0: 1;
    self.timeLb.alpha = self.timeLb.alpha > 0 ? 0: 1;
    self.remoteUserView.alpha = self.remoteUserView.alpha > 0 ? 0: 1;
    self.bottomBar.scaleBtn.alpha = self.bottomBar.scaleBtn.alpha > 0 ? 0: 1;
    self.rightView.alpha = self.rightView.alpha > 0 ? 0: 1;
    self.roomTipsLabel.alpha = self.roomTipsLabel.alpha > 0 ? 0: 1;
    
    if(_realLabelView){
        _realLabelView.alpha = _realLabelView.alpha > 0 ? 0: 1;
    }
    
    if(_freeRtcLabel){
        _freeRtcLabel.alpha = _freeRtcLabel.alpha > 0 ? 0: 1;
    }
    if(_callCostLb){
        _callCostLb.alpha = _callCostLb.alpha > 0 ? 0: 1;
    }
}

#pragma mark - 余额充值弹窗


- (void)commoneAlertRechargeView
{
    if(MWCache.firstRecharge){
        [self alertFirstRechargeAlertView];
        return;
    }

    [MWAlerter alertBalanceNotEnough:GCBalanceAlerterEntranceNone isFake:NO userInfo:nil completion:^(BOOL isSuccess, NSString * _Nullable error) {

    }];
    /*
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
       
    });*/
}

// 男用户主动拨打弹框处理
- (void)handlerCallerRechargeView:(QX9_GCFreeCardModel_MY7 *)freeCardInfo
{
    if([self.vm.local.user isFemale]){
        return;
    }
    if (self.vm.isAudio) {
        return;
    }
    
    BOOL isFree = NO;
    if(freeCardInfo && [freeCardInfo isVideoFreeForUserId:self.vm.remote.user.userId]){
        isFree = YES;
    }
    if(!isFree  && self.vm.rtcInfo.localCoin < self.vm.rtcInfo.videoCoin){
        [self commoneAlertRechargeView];
    }
}

// 男用户接受弹框处理
- (void)handlerAccpetRechargeView:(QX9_GCFreeCardModel_MY7 *)freeCardInfo
                          rtcInfo:(GCRtcInfo *)rtcInfo
{
    BOOL isFree = NO;
    if(freeCardInfo && [freeCardInfo hasFreeVideoCard]){
        isFree = YES;
    }
    
    if(!isFree  && rtcInfo.localCoin < rtcInfo.videoCoin){
        [self commoneAlertRechargeView];
    }else{
        [self realAccept];
    }
}


- (void)handlerAccpetVoiceRechargeView:(QX9_GCFreeCardModel_MY7 *)freeCardInfo
                          rtcInfo:(GCRtcInfo *)rtcInfo
{
    // 语音卡只要没钱就弹框
    if (rtcInfo.localCoin < rtcInfo.audioCoin) {
        [self commoneAlertRechargeView];
        return;
    }
    
    
    BOOL isFree = NO;
    if(freeCardInfo && [freeCardInfo hasFreeVoiceCard]){
        isFree = YES;
    }
    
    if(!isFree  && rtcInfo.localCoin < rtcInfo.audioCoin){
        [self commoneAlertRechargeView];
    }else{
        [self realAccept];
    }
}


- (void)alertFirstRechargeAlertView
{
    QX9_GCFirstChargeAlertView_MY7 * alertV = [[QX9_GCFirstChargeAlertView_MY7 alloc] init];
    
    alertV.openVipHandler = ^{
        UIViewController *vc = [GCMineModuleService getNobleViewControllerWithNobleId:0 isSendMode:NO targetUserId:MWCache.user.userId];
        [self pushViewController:vc];
    };
    
    [alertV setHideBlock:^(GCFirstReChargeHideType type) {
        [self hiddenFirstRechargeHandler:type];
    }];
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_FirstRechargeAlert;
    maker.level = GCAlerterLevel_NoHide;
    MWAlerter * alert = [MWAlerter alertMaker:maker];//不能去掉
    [alertV reloadAlertView:nil];
    
    maker.didHideHandle = ^(MWAlerter *alerter, MWAlerterHideReason reason) {
        if(reason == MWAlerterHideReasonByOutsideClick){
            // 关闭Rtc
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_CloseVideoChatBalanceNotEnough object:@{@"type":@(GCRechargeUITypeFirstAlert)}];
        }
    };
    
}


- (void)hiddenFirstRechargeHandler:(GCFirstReChargeHideType)type
{
    if(type == GCFirstReChargeHideTypeByClickOutSide){
        // 关闭Rtc
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_CloseVideoChatBalanceNotEnough object:@{@"type":@(GCRechargeUITypeFirstAlert)}];
        
    }else if (type == GCFirstReChargeHideTypeByOpenVip){
        
        // 不做处理
        
    }else if (type == GCFirstReChargeHideTypeByPaySuceess){
        
        //如果正在通话中...
        if (self.vm.local.user.isMale &&
            self.vm.status == GCCallStatusCalling){
           // 需要重新获取
            [self requestCountDownInfo];
            
        }
        
    }
}


- (void)requestCountDownInfo{
    
    // 真正进入房间才获取倒计时时间
    int64_t targetId = self.vm.remote.user.userId;
    
    WeakSelf(self);
    [[[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeDataClass:QX9_GCRtcCountDownInfo_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if(!response.isSuccess){
           
            return;
        }
        self.vm.countdownInfo = (QX9_GCRtcCountDownInfo_MY7 *)response.data;
            
    }]getRtcCountDownInfo:targetId callType:self.vm.callType];
}


- (void)requestFreeCardInfo:(void(^)(QX9_GCFreeCardModel_MY7 *cardInfo))completion
{
    if (MWCache.user.isFemale) {
        !completion ?: completion(nil);
        return;
    }
   // WeakSelf(self);
    [[[GCApi.new makeDataClass:QX9_GCFreeCardModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
       // StrongSelf(self);
        if(!response.isSuccess){
            
            !completion ?: completion(nil);
            return;
        }
        QX9_GCFreeCardModel_MY7 *model = (QX9_GCFreeCardModel_MY7 *)response.data;
        !completion ?: completion(model);
        
    }] requestFreeCardInfo] ;
}



@end
