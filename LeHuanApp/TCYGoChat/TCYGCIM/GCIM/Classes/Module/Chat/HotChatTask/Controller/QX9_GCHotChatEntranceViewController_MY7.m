//
//  GCHotChatEntranceViewController.m
//  Pods
//
//  Created by pst on 2022/4/13.
//

#import "QX9_GCHotChatEntranceViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatBallProgressView_MY7.h"
#import "QX9_GCStrokeLabel_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCHotChatEnergyCheckModel_MY7.h"

@interface QX9_GCHotChatEntranceViewController_MY7 ()

/* 能量求view */
@property(nonatomic,strong)QX9_GCHotChatBallProgressView_MY7 *ballView;
/* 能量值 */
@property(nonatomic,strong)QX9_GCStrokeLabel_MY7 *energyLab;
/* 守护 */
@property(nonatomic,strong)UIButton *guardBtn;
/* 语音电话 */
@property(nonatomic,strong)UIButton *callBtn;
/* 视频通话 */
@property(nonatomic,strong)UIButton *videoBtn;

/* data */
@property(nonatomic,strong)QX9_GCHotChatEnergyCheckModel_MY7 *energyCheckModel;
@end

@implementation QX9_GCHotChatEntranceViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(doWakeupSuccessAnimation) name:GCNotification_DidCompoundEnergy object:nil];
    
    [self configSubview];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self requestEnergyCheck];// 能量检查
}

#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = UIColor.clearColor;
    
    // 能量球
    [self.view addSubview:self.ballView];
    [self.ballView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(170);
        make.top.mas_equalTo(GCScaleFloat(69)-7);
        make.centerX.equalTo(self.view);
    }];
    
    // 能量值
    [self.view addSubview:self.energyLab];
    [self.energyLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ballView.mas_bottom).mas_offset(8);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_equalTo(20);
    }];
    
    CGFloat btnWidth = Screen_W - 26 * 2;//rate:327 * 40
    // 兑换守护
    [self.view addSubview:self.guardBtn];
    [self.guardBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo((btnWidth * 40.0 / 327.0));
        make.left.mas_equalTo(26);
        make.right.mas_equalTo(-26);
        make.top.equalTo(self.energyLab.mas_bottom).mas_offset(40);
    }];
    // 语音通话
    [self.view addSubview:self.callBtn];
    [self.callBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo((btnWidth * 40.0 / 327.0));
        make.left.mas_equalTo(26);
        make.right.mas_equalTo(-26);
        make.top.equalTo(self.guardBtn.mas_bottom).mas_offset(12);
    }];
    // 视频通话
    [self.view addSubview:self.videoBtn];
    [self.videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo((btnWidth * 40.0 / 327.0));
        make.left.mas_equalTo(26);
        make.right.mas_equalTo(-26);
        make.top.equalTo(self.callBtn.mas_bottom).mas_offset(12);
    }];
}

#pragma mark - lazy

-(QX9_GCHotChatBallProgressView_MY7 *)ballView{
    if (!_ballView) {
        _ballView = [QX9_GCHotChatBallProgressView_MY7 new];
    }
    return _ballView;
}

-(QX9_GCStrokeLabel_MY7 *)energyLab{
    if (!_energyLab) {
        _energyLab = [QX9_GCStrokeLabel_MY7 new];
        _energyLab.font = GCFont_GilroyRegular(16);
        _energyLab.textColor = UIColor.whiteColor;
        _energyLab.strokeColor = [UIColor colorWithHexString:@"#A170FF" alpha:0.73];
        _energyLab.strokeWidth = 3;
        _energyLab.numberOfLines = 0;
        _energyLab.layer.shadowRadius = 6;
        _energyLab.layer.shadowColor = [UIColor colorWithHexString:@"#A170FF" alpha:1.0].CGColor;
        _energyLab.layer.shadowOffset = CGSizeMake(0, 0);
        _energyLab.layer.shadowOpacity = 1.0;
        _energyLab.textAlignment = NSTextAlignmentCenter;
    }
    return _energyLab;
}

-(UIButton *)guardBtn{
    if (!_guardBtn) {
        _guardBtn = [UIButton new];
        _guardBtn.hidden = YES;
        [_guardBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _guardBtn.titleLabel.font = GCFont_Regular(14);
        [_guardBtn addTarget:self action:@selector(guardClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_guardBtn setBackgroundImage:[GCIMModuleService imageNamed:@"hotchat_btn_bg"] forState:0];
    }
    return _guardBtn;
}

-(UIButton *)callBtn{
    if (!_callBtn) {
        _callBtn = [UIButton new];
        _callBtn.hidden = YES;
        [_callBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _callBtn.titleLabel.font = GCFont_Regular(14);
        [_callBtn addTarget:self action:@selector(callClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_callBtn setBackgroundImage:[GCIMModuleService imageNamed:@"hotchat_btn_bg"] forState:0];
    }
    return _callBtn;
}

-(UIButton *)videoBtn{
    if (!_videoBtn) {
        _videoBtn = [UIButton new];
        _videoBtn.hidden = YES;
        [_videoBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _videoBtn.titleLabel.font = GCFont_Regular(14);
        [_videoBtn addTarget:self action:@selector(videoClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_videoBtn setBackgroundImage:[GCIMModuleService imageNamed:@"hotchat_btn_bg"] forState:0];
    }
    return _videoBtn;
}

#pragma mark - event

// 点击守护兑换
-(void)guardClicked:(UIButton *)button{
    // 兑换守护接口，能量不足由接口判断
    [self requestBecomeGuard];
}

// 点击语音通话
-(void)callClicked:(UIButton *)button{
    // 发起语音能量通话
    [GCRtcModuleService startCallWithType:GCCallTypeAudioEnergy remoteUserId:self.conversation.conversationId entrance:(GCRtcEntranceEnergy) rtcInfo:nil completion:^(MWResponseModel *response) {
        NSString *failReason;
        if (response.isSuccess) {
            failReason = @"";
        }
        else{
            switch (response.code) {
                case GCResponseCodeStartRtcResultIntimacyNotEnough:
                {
                    failReason = @"亲密度不足";
                }
                    break;
                case GCResponseCodeStartRtcResultEnergyNotEnough:
                {
                    failReason = @"能量不足";
                }
                    break;
                    
                default:
                {
                    failReason = @"其他错误";
                }
                    break;
            }
        }
    }];
    
    
    !self.clickCallAndVideoClosePageActionHandler ?: self.clickCallAndVideoClosePageActionHandler();
}

// 点击视频通话
-(void)videoClicked:(UIButton *)button{
    // 发起语音能量通话
    [GCRtcModuleService startCallWithType:GCCallTypeVideoEnergy remoteUserId:self.conversation.conversationId entrance:(GCRtcEntranceEnergy) rtcInfo:nil completion:^(MWResponseModel *response) {
        NSString *failReason;
        if (response.isSuccess) {
            failReason = @"";
        }
        else{
            switch (response.code) {
                case GCResponseCodeStartRtcResultIntimacyNotEnough:
                {
                    failReason = @"亲密度不足";
                }
                    break;
                case GCResponseCodeStartRtcResultEnergyNotEnough:
                {
                    failReason = @"能量不足";
                }
                    break;
                    
                default:
                {
                    failReason = @"其他错误";
                }
                    break;
            }
        }
    }];
    !self.clickCallAndVideoClosePageActionHandler ?: self.clickCallAndVideoClosePageActionHandler();
}

// 更新UI
-(void)reloadUI{
    // 能量球
    self.ballView.level = [self getBallLevel];
    // 能量值
    self.energyLab.text = [NSString stringWithFormat:@"能量值：%lld点",self.energyCheckModel.localEnergy/100];
    // 守护
    self.guardBtn.hidden = self.energyCheckModel.isGuard;
    [self.guardBtn setTitle:[NSString stringWithFormat:@"使用能量兑换守护（%lld能量）",self.energyCheckModel.guardEnergy/100] forState:0];
    
    // 音视频通话
    if (self.energyCheckModel.isGuardEachOther) {
        // 语音通话
        self.callBtn.hidden = NO;
        [self.callBtn setTitle:@"使用能量拨打语音电话（0能量/分钟）" forState:0];
        // 视频通话
        self.videoBtn.hidden = NO;
        [self.videoBtn setTitle:@"使用能量拨打视频电话（0能量/分钟）" forState:0];
    }
    else{
        // 语音通话
        self.callBtn.hidden = NO;
        [self.callBtn setTitle:[NSString stringWithFormat:@"使用能量拨打语音电话（%lld能量/分钟）",self.energyCheckModel.audioEnergy/100] forState:0];
        // 视频通话
        self.videoBtn.hidden = NO;
        [self.videoBtn setTitle:[NSString stringWithFormat:@"使用能量拨打视频电话（%lld能量/分钟）",self.energyCheckModel.videoEnergy/100] forState:0];
    }
}

// 获取能量球枚举值
-(GCHotChatBallProgressLevel)getBallLevel{
    int64_t energyNum = self.energyCheckModel.localEnergy/100;
    if (0 < energyNum && energyNum <= 80) {
        return GCHotChatBallProgressLevelOne;
    }
    else if (80 < energyNum && energyNum <= 200){
        return GCHotChatBallProgressLevelTwo;
    }
    else if (200 < energyNum && energyNum <= 1000){
        return GCHotChatBallProgressLevelThree;
    }
    else if (1000 < energyNum && energyNum <= 3000){
        return GCHotChatBallProgressLevelFour;
    }
    else if (3000 < energyNum && energyNum <= 8000){
        return GCHotChatBallProgressLevelFive;
    }
    else if (energyNum && energyNum > 8000){
        return GCHotChatBallProgressLevelFive;
    }
    
    return GCHotChatBallProgressLevelNone;
}

#pragma mark - 通知
// 合成能量刷新接口
-(void)doWakeupSuccessAnimation{
    [self requestEnergyCheck];
}

#pragma mark - 接口

// 请求使用能量成为守护天使
-(void)requestBecomeGuard{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        NSString *failReason;
        if (response.isSuccess) {
            MWToast.showMsg([NSString stringWithFormat:@"恭喜，你已成为%@的守护天使",self.conversation.user.nickname]);
            [self requestEnergyCheck];
        }
        else{
            MWToast.showMsg(NoneNullString(response.msg));
            if (response.code == GCResponseCodeFailed_GuardEnergyNotEnough) {
                failReason = @"能量不足";
            }
            else{
                failReason = @"其他错误";
            }
        }
    }]setWithEnergyBecomeGuardWithTargetId:self.conversation.conversationId];
}

// 请求能量检查接口
-(void)requestEnergyCheck{
    WeakSelf(self);
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionNone] makeDataClass:QX9_GCHotChatEnergyCheckModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCHotChatEnergyCheckModel_MY7 *model = response.data;
            self.energyCheckModel = model;
            [self reloadUI];
        }
        else{
            MWToast.showMsg(NoneNullString(response.msg));
        }
    }]checkEngeryWithTargetId:self.conversation.conversationId];
}



@end
