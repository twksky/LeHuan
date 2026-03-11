//
//  GCGiftComboView.m
//  GCGift
//
//  Created by xqh on 2022/3/29.
//

#import "QX9_GCGiftComboView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <AFModule/AFTimer.h>


@interface QX9_GCGiftComboView_MY7 ()

///礼物页面连击动画背景
@property (nonatomic, strong) MOAnimationView *comboBg;

///聊天页面连击动画背景
@property (nonatomic, strong) MOAnimationView *comboChatBg;

@property (nonatomic, strong) AFTimer *timer;

@property (nonatomic, assign) int countDownTime;

@property (nonatomic, strong) UILabel *lab;

@property (nonatomic, strong) UIImageView *giftImgV;
@property (nonatomic, strong) UILabel *giftCount;

@property (nonatomic, assign) GCGiftComboViewType viewType;

@property (nonatomic, strong) GCGiftSendReqModel *reqModel;

@property (nonatomic, assign) BOOL giftSending;

@property (nonatomic, copy) void(^comboFinishHandle)(BOOL isSuccess);

@end

@implementation QX9_GCGiftComboView_MY7


- (instancetype)initWithFrame:(CGRect)frame type:(GCGiftComboViewType)type
{
    self = [super initWithFrame:frame];
    if (self) {
        _viewType = type;
        _countDownTime = 200;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(sendComboGift)];
        [self addGestureRecognizer:tap];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didReciveSendGiftCombo:) name:GCNotification_StartSendGiftCombo object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didReciveEndGiftCombo:) name:GCNotification_EndSendGiftCombo object:nil];

        
        
        [self configSubviews];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)configSubviews {
    
//    UIImageView *imgV = [[UIImageView alloc] initWithFrame:CGRectMake(12, 12, 32, 14)];
//    imgV.image = [GCGiftModuleService imageNamed:@"gift_combo_lianji"];
//    [self addSubview:imgV];
    
    if (self.viewType == GCGiftComboViewType_Chat) {
        self.tag = GGChatViewLevel_GiftCombo;
        
        self.giftImgV = [UIImageView new];
        [self addSubview:self.giftImgV];
        [self.giftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(17);
            make.centerX.offset(0);
            make.width.height.mas_equalTo(30);
        }];
        
        self.giftCount = [UILabel new];
        self.giftCount.font = GCFont_GilroyExtraBoldItalic(12);
        self.giftCount.textColor = UIColor.whiteColor;
        self.giftCount.textAlignment = NSTextAlignmentCenter;
        [self addSubview:self.giftCount];
        
        [self.giftCount mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.offset(-15);
        }];
        
    } else {
        self.lab = [UILabel new];
        self.lab.textColor = [UIColor.whiteColor colorWithAlphaComponent:.9];
        self.lab.font = GCFont_Medium(14);
        self.lab.textAlignment = NSTextAlignmentCenter;
        self.lab.text = @"200";
        [self addSubview:self.lab];
        
        [self.lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-16);
            make.centerX.offset(0);
        }];
    }
}

- (void)startTimerAndAnimation {
    WeakSelf(self);
    if (self.viewType == GCGiftComboViewType_Chat) {
        self.giftCount.text= [NSString stringWithFormat:@"x%d",self.reqModel.count];
        [self.giftImgV sd_setImageWithURL:[NSURL URLWithString:self.reqModel.giftModel.staticSrc]];
        if (_comboChatBg) {
//            [self.comboBg pause];
            self.comboChatBg.currentProgress = 0.0;
        }
        [self.comboChatBg playFromProgress:0 toProgress:1 playTimes:1 completeBlock:^(BOOL complete) {
            if (complete) {
                [weakself hide];
            }
            if (weakself.comboFinishHandle) weakself.comboFinishHandle(complete);
        }];

    } else {
        if (_comboBg) {
//            [self.comboBg pause];
            self.comboBg.currentProgress = 0.0;
        }
        [self.comboBg playFromProgress:0 toProgress:1 playTimes:1 completeBlock:^(BOOL complete) {
            if (complete) {
                [weakself hide];
            }
            if (weakself.comboFinishHandle) weakself.comboFinishHandle(complete);
        }];
    }
    _countDownTime = 200;
   if (![self.timer isValid]) [self.timer fire];
}


// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:.1 target:self selector:@selector(timerCountDown) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

- (void)invalidateTimer {
    if (_timer) {
        if ([self.timer isValid]) [self.timer invalidate];
    }
}

- (void)timerCountDown {
    _countDownTime -= 1;
    if (_countDownTime <= 0) {
        if (self.comboFinishHandle) self.comboFinishHandle(YES);
        [self hide];
        return;
    }
    WeakSelf(self);
    if (self.viewType == GCGiftComboViewType_Chat) {
        if (_comboChatBg) {
//            [self.comboBg pause];
            float progress = 1 - _countDownTime/200.0;
            if (fabs(progress - self.comboChatBg.currentProgress) > 0.1) {
//                NSLog(@"pro = %f  ----- pro 2=%f",progress,self.comboChatBg.currentProgress);
                self.comboChatBg.currentProgress = progress;
                [self.comboChatBg playFromProgress:progress toProgress:1 playTimes:1 completeBlock:^(BOOL complete) {
                    if (complete) {
                        [weakself hide];
                    }
                    if (weakself.comboFinishHandle) weakself.comboFinishHandle(complete);
                }];
            }
        }

    } else {
        self.lab.text = [NSString stringWithFormat:@"%d",MAX(0, _countDownTime)];
    }
}

- (void)sendComboGift {
    [self requestComboSendGiftComplete:^(BOOL isSuccess) {
        
    }];
}

#pragma mark - noti

- (void)didReciveSendGiftCombo:(NSNotification *)noti {
    GCGiftSendReqModel *reqModel = noti.object;
    if (reqModel) {
        self.reqModel = reqModel;
        [self startTimerAndAnimation];
    }
}

- (void)didReciveEndGiftCombo:(NSNotification *)noti {
    [self hide];
}

#pragma mark - lazy


- (MOAnimationView *)comboChatBg {
    if (!_comboChatBg) {
        _comboChatBg = [[MOAnimationView alloc] initWithFrame:self.bounds];
        [_comboChatBg makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_comboChatBg makeContentModel:UIViewContentModeScaleAspectFit];
        [_comboChatBg makeAnimationWithName:@"gift_combo_time" subdirectory:@"Json" bundle:[GCGiftModuleService assetsBundle]];
        _comboChatBg.backgroundColor = [UIColor clearColor];
        _comboChatBg.userInteractionEnabled = NO;
        [self insertSubview:_comboChatBg atIndex:0];
    }
    return _comboChatBg;
}


- (MOAnimationView *)comboBg {
    if (!_comboBg) {
        _comboBg = [[MOAnimationView alloc] initWithFrame:self.bounds];
        [_comboBg makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_comboBg makeContentModel:UIViewContentModeScaleAspectFit];
        [_comboBg makeAnimationWithName:@"gift_combo_ro" subdirectory:@"Json" bundle:[GCGiftModuleService assetsBundle]];
        _comboBg.backgroundColor = [UIColor clearColor];
        _comboBg.userInteractionEnabled = NO;
        [self insertSubview:_comboBg atIndex:0];
    }
    return _comboBg;
}

#pragma mark - request

- (void)requestComboSendGiftComplete:(void (^)(BOOL isSuccess))complete {
    if (self.giftSending) {
        return;
    }
    if (self.reqModel.conversationId == MWCache.user.family.familyId &&  MWCache.user.family.muteStatus == GCFamilyMemberMuteTypeMute && MWCache.user.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可送礼");
        if (complete) {
            complete(NO);
        }
        return;
    }

    if (!self.reqModel.giftModel) {
        MWToast.showMsg(@"未选中礼物");
        if (complete) {
            complete(NO);
        }
        return;
    }
    
    if (MWCache.user.noble.nobleId <= 0 && self.reqModel.giftModel.type == GCGiftTypeNoble) {
        [MWAlerter alertTitle:@"贵族专属礼物" msg:@"开通贵族才能赠送贵族专属礼物哦~" leftTitle:@"取消" leftAction:nil rightTitle:@"去开通" rightAction:^(MWAlerter *alerter) {
            [GCRtcModuleService animateCallVcToFloatView];
            [GoChat.currentVc.navigationController pushViewController:GCMineModuleService.getNobleCenterViewController animated:YES];
        } hideWhenTouchOutside:YES];
        if (complete) {
            complete(NO);
        }
        return;
    }

    if (!self.reqModel.userIds.count) {
        MWToast.showMsg(@"请先选择送礼对象！");
        if (complete) {
            complete(NO);
        }
        return;
    }
    self.reqModel.combo += 1;
    self.giftSending = YES;
//    MWToast *toast = MWToast.showHud();
    WeakSelf(self);
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
//        [toast hide];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_StartSendGiftCombo object:weakself.reqModel];
        if (complete) {
            complete(YES);
        }
        weakself.giftSending = NO;
    }] makeFailureHandler:^(MWResponseModel *response) {
//        [toast hide];
        weakself.reqModel.combo -= 1;
        if (complete) {
            complete(NO);
        }
        weakself.giftSending = NO;
    }] sendGiftWithReqModel:self.reqModel];
}



#pragma mark -


- (void)hide {
    
    [self invalidateTimer];
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
//        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        self.hidden = YES;
        [self removeFromSuperview];
    }];
}

- (void)showInView:(UIView *)view {
    if (self.isHidden) {
        self.hidden = NO;
    } else {
        if (self.viewType == GCGiftComboViewType_Chat) {
            NSInteger insertIdx = view.subviews.count -1;
            for (NSInteger i = view.subviews.count -1; i > 0 ; i --) {
                UIView *subV = view.subviews[i];
                if (subV.tag > GGChatViewLevel_GiftCombo) {
                    insertIdx = MAX(0, i);
                }
            }
            [view insertSubview:self atIndex:insertIdx];
        } else {
            [view addSubview:self];
        }
    }
    
    [self startTimerAndAnimation];
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
    } completion:^(BOOL finished) {
        
    }];
}


+ (instancetype)showGiftComboViewWithReqModel:(GCGiftSendReqModel *)reqModel type:(GCGiftComboViewType)type frame:(CGRect)frame inView:(UIView *)view complete:(void (^)(BOOL))complete {
    if (!reqModel) return nil;
    if (!view) view = [GCModuleService getKeyWindow];
    QX9_GCGiftComboView_MY7 *comboView = [[QX9_GCGiftComboView_MY7 alloc] initWithFrame:frame type:type];
    comboView.reqModel = reqModel;
    comboView.comboFinishHandle = complete;
    [comboView showInView:view];
    
    return comboView;
}




@end
