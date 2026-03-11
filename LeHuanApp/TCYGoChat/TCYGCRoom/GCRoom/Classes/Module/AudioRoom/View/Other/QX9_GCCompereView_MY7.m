//
//  GCCompereView.m
//  GCRoom
//
//  Created by xqh on 2022/6/17.
//

#import "QX9_GCCompereView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserAvatarView.h>

#import "QX9_GCPopBubbleView_MY7.h"
#import "GCRoomMicModel.h"

static NSInteger compereStepViewDefaultTag = 100000;

@interface QX9_GCCompereView_MY7 ()

///头像
@property (nonatomic, strong) GCUserAvatarView *avatarView;
///昵称
@property (nonatomic, strong) UILabel *nameLab;
///主持人标识
@property (nonatomic, strong) UIButton *signBtn;
///步骤背景
@property (nonatomic, strong) UIView *stepBgView;
///静音icon
@property (nonatomic, strong) UIImageView *muteImgView;

@property (nonatomic, assign) GCCompereViewType type;
///空状态提示视图
@property (nonatomic, strong) QX9_GCPopBubbleView_MY7 *bubbleView;

@end

@implementation QX9_GCCompereView_MY7

- (instancetype)initWithType:(GCCompereViewType)type
{
    self = [super init];
    if (self) {
        _type = type;
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    self.avatarView = [[GCUserAvatarView alloc] initWithFrame:CGRectZero];
    self.avatarView.avatarSize = GCScaleFloat(30.59);
    self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
    [self addSubview:self.avatarView];
    // 头像添加单击手势
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarTapAction:)];
    [self.avatarView addGestureRecognizer:avatarTap];

    
    self.nameLab = [UILabel new];
    self.nameLab.text = @"虚位以待";
    self.nameLab.textColor = GCColorFromStringA(@"#FFFFFF", .7);
    self.nameLab.font = GCFont_Regular(GCScaleFloat(10));
    [self addSubview:self.nameLab];
        
    self.stepBgView = [UIView new];
    [self addSubview:self.stepBgView];
    
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.top.bottom.offset(0);
        make.height.width.mas_equalTo(GCScaleFloat(40));
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarView.mas_top).offset(GCScaleFloat(5));
        make.leading.equalTo(self.avatarView.mas_trailing).offset(GCScaleFloat(4));
        make.height.mas_equalTo(GCScaleFloat(12));
    }];
    
    [self.signBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.nameLab.mas_centerY);
        make.leading.equalTo(self.nameLab.mas_trailing).offset(GCScaleFloat(10));
        make.height.mas_equalTo(GCScaleFloat(12));
        make.trailing.lessThanOrEqualTo(self.mas_trailing).offset(0);
    }];
    
    [self.stepBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.nameLab.mas_leading);
        make.top.equalTo(self.nameLab.mas_bottom).offset(GCScaleFloat(5));
        make.height.mas_equalTo(GCScaleFloat(13));
        make.trailing.lessThanOrEqualTo(self.mas_trailing).offset(0);
    }];
    
    [self configStepView];
    
    self.bubbleView.hidden = NO;
}

- (void)configStepView {
    if (self.stepBgView.subviews.count) {
        [self.stepBgView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    }
    NSArray *array = @[];
    switch (self.type) {
        case GCCompereViewType_Paipai:
            array = @[@"准备中",@"拍拍中",@"关系见证"];
            break;
        case GCCompereViewType_Dating:
            array = @[@"自我介绍",@"心动选择",@"心动公布",@"心动约会"];
            break;
        default:
            break;
    }
    for (int i = 0;  i < array.count; i ++) {
        NSString *title = array[i];
        UIButton *btn = [UIButton new];
        btn.tag = compereStepViewDefaultTag + i + 1;
        btn.contentEdgeInsets = UIEdgeInsetsMake(GCScaleFloat(1.5), GCScaleFloat(5), GCScaleFloat(1.5), GCScaleFloat(5));
        [btn setTitleColor:[[UIColor whiteColor] colorWithAlphaComponent:.3] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        btn.titleLabel.font = GCFont_GilroyMedium(GCScaleFloat(8));
        [btn setTitle:title forState:UIControlStateNormal];
        [btn roundCornerRadius:GCScaleFloat(6) borderWidth:0.5 borderColor:GCColorFromStringA(@"#FFFFFF", 0.05)];
        btn.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
        [self.stepBgView addSubview:btn];
        
        UIButton *preBtn = [self.stepBgView viewWithTag:compereStepViewDefaultTag +i];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            if (preBtn) {
                make.leading.equalTo(preBtn.mas_trailing).offset(GCScaleFloat(6));
            } else {
                make.leading.offset(0);
            }
            make.top.bottom.offset(0);
            if (i == array.count -1) {
                make.trailing.offset(0);
            }
        }];
        
        if (i < array.count -1) {
            UIView *line = [UIView new];
            line.backgroundColor = GCColorFromStringA(@"#FFFFFF", 0.15);
            [line roundCornerRadius:GCScaleFloat(1) borderWidth:0 borderColor:nil];
            [self.stepBgView addSubview:line];
            [line mas_makeConstraints:^(MASConstraintMaker *make) {
                make.leading.equalTo(btn.mas_trailing).offset(GCScaleFloat(1.5));
                make.centerY.equalTo(btn.mas_centerY);
                make.height.mas_equalTo(GCScaleFloat(2));
                make.width.mas_equalTo(GCScaleFloat(3));
            }];
        }
    }
}


- (void)setStep:(int)step {
    if (_step == step) {
        return;
    }
    _step = step;
//    if (!self.compere) {
//        return;
//    }
    [self configStep:step];
}

- (void)configStep:(int)step {
    for (UIButton *btn in self.stepBgView.subviews) {
        if ([btn isKindOfClass:UIButton.class]) {
            if (btn.tag <= compereStepViewDefaultTag + step) {
                [btn setSelected:YES];
                [btn roundCornerRadius:GCScaleFloat(6) borderWidth:0.5 borderColor:GCColorFromStringA(@"#FFFFFF", 0.1)];
                btn.backgroundColor = GCColorFromStringA(@"#FFFFFF", .2);
            } else {
                [btn setSelected:NO];
                [btn roundCornerRadius:GCScaleFloat(6) borderWidth:0.5 borderColor:GCColorFromStringA(@"#FFFFFF", 0.05)];
                btn.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
            }
        }
    }
}


- (void)setCompere:(GCRoomMicModel *)compere {
    _compere = compere;
    [self addKVO];
    [self updateAvatarAndName];
    // 静音处理
    [self updateMuteStatus];

    self.bubbleView.hidden = compere.member.memberId != 0;
}

- (void)addKVO {
    
    WeakSelf(self);
    [self.KVOController unobserveAll];
    // 监听麦位说话状态
    [self.KVOController observe:self.compere keyPath:MWProperty(self.compere, isSpeaking) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateSpeakingStatus];
        })
    }];
    // 监听成员数据
    [self.KVOController observe:self.compere keyPath:MWProperty(self.compere, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateAvatarAndName];
            if (object.member.memberId) [weakself obserAvatar];
            weakself.bubbleView.hidden = object.member.memberId != 0;
        })
    }];

    
    // 监听麦位静音状态
    [self.KVOController observe:self.compere keyPath:MWProperty(self.compere, isMute) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateMuteStatus];
        })
    }];
}

- (void)obserAvatar {
    WeakSelf(self);
    [self.KVOController unobserve:self.compere.member.user];
    // 监听用户头像、昵称
    [self.KVOController observe:self.compere.member.user keyPaths:@[MWProperty(self.compere.member.user, avatar),MWProperty(self.compere.member.user, nickname)] options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateAvatarAndName];
        })
    }];
}


/// 更新说话状态
- (void)updateSpeakingStatus {
    if (self.compere.isSpeaking) {
        if (self.avatarView.animationView.isAnimationPlaying) return;
        if (!self.compere.isMute && self.compere.member) {
            self.avatarView.animationView.hidden = NO;
            __weak typeof(self) weakSelf = self;
            [self.avatarView.animationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
                [weakSelf updateSpeakingStatus];
            }];
        }
        // 避免有时动画无法准确释放，这里每次做动画都重置为NO
        [self.compere setSpeaking:NO];
    } else {
        // 播放中如果非静音且在麦上，保证至少有一次完整的json动画
        if (self.compere.isMute || self.compere.member.memberId <= 0) {
            [_avatarView stopAnimating];
        }
    }
}

- (void)updateAvatarAndName {
    if (!self.compere.member.memberId) {
        self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
        self.nameLab.text = @"虚位以待";
        self.nameLab.textColor = GCColorFromStringA(@"#FFFFFF", .7) ;
        return;
    }
    self.avatarView.avatar = self.compere.member.user.avatar;
    self.nameLab.text = self.compere.member.user.disPlayName;
    self.nameLab.textColor = self.compere.member.user.getRedNameRights ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .7);
}

/// 更新静音状态
- (void)updateMuteStatus {
    self.muteImgView.hidden = !self.compere.isMute;
}

#pragma mark - action

- (void)avatarTapAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(compereView:didSelectCompereAvatar:)]) {
        [self.delegate compereView:self didSelectCompereAvatar:self.compere.member.memberId ? self.compere.member.user : nil];
    }
}


#pragma mark - lazy

- (UIButton *)signBtn {
    if (!_signBtn) {
        _signBtn = [UIButton new];
        _signBtn.contentEdgeInsets = UIEdgeInsetsMake(0, GCScaleFloat(3), 0, GCScaleFloat(3));
        [_signBtn setTitleColor:[[UIColor whiteColor] colorWithAlphaComponent:.3] forState:UIControlStateNormal];
        _signBtn.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
        _signBtn.titleLabel.font = GCFont_GilroyMedium(GCScaleFloat(8));
        [_signBtn setTitle:@"主持" forState:UIControlStateNormal];
        [_signBtn roundCornerRadius:GCScaleFloat(6) borderWidth:0.5 borderColor:GCColorFromStringA(@"#FFFFFF", 0.05)];
        [self addSubview:_signBtn];
    }
    return _signBtn;
}

- (QX9_GCPopBubbleView_MY7 *)bubbleView {
    if (!_bubbleView) {
        _bubbleView = [QX9_GCPopBubbleView_MY7 new];
        [_bubbleView.titleBtn setTitle:@"请房主或管理员上主持位并主持游戏" forState:UIControlStateNormal];
        [self addSubview:_bubbleView];
        [_bubbleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.offset(0);
            make.bottom.equalTo(self.avatarView.mas_top).offset(0);
        }];
    }
    return _bubbleView;
}

/// 静音Icon
- (UIImageView *)muteImgView {
    if (!_muteImgView) {
        _muteImgView = UIImageView.new;
        _muteImgView.image = [GCRoomModuleService imageNamed:@"room_mic_mute"];
        [self.avatarView addSubview:_muteImgView];
        [_muteImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.trailing.offset(-GCScaleFloat(2.78));
            make.bottom.offset(-GCScaleFloat(4.78));
            make.width.height.offset(GCScaleFloat(12));
        }];
    }
    return _muteImgView;
}


@end
