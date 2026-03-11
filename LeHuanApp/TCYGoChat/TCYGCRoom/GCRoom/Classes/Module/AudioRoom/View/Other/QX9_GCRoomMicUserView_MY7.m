//
//  GCRoomMicUserView.m
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//

#import "QX9_GCRoomMicUserView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCAudioRoomMicLeaveView_MY7.h"

@interface QX9_GCRoomMicUserView_MY7 ()

/** GCAudioRoomViewModel */
@property (nonatomic, strong) GCAudioRoomViewModel *vm;

/** 麦位数据源 */
@property (nonatomic, strong) GCRoomMicModel       *data;

@end

@implementation QX9_GCRoomMicUserView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        self.backgroundColor = UIColor.clearColor;
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)]];

        // 头像
        _avatarView = GCUserAvatarView.new;
        _avatarView.avatarSize = 40;
        [self addSubview:_avatarView];

        // 昵称
        _nicknameLb = [UILabel new];
        _nicknameLb.font = GCFont_Regular(11);
        _nicknameLb.textColor = UIColor.whiteColor;
        [self addSubview:_nicknameLb];
        
        // 编号
        _numLb = [[[UILabel.new makeFont:GCFont_GilroyMedium(8)] makeTextColor:UIColor.whiteColor] makeAlignment:(NSTextAlignmentCenter)];
        [_numLb roundCornerRadius:5 borderWidth:0 borderColor:nil];
        [self addSubview:_numLb];

        // 热度
        _hotLb = [[[UILabel.new makeFont:GCFont_GilroyMedium(9)] makeTextColor:[UIColor colorWithWhite:1 alpha:0.8]] makeAlignment:(NSTextAlignmentCenter)];
        [self addSubview:_hotLb];

        // 布局
        [_avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.centerX.offset(0);
            make.width.height.offset(52);
        }];
        
        [_numLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.nicknameLb);
            make.right.equalTo(self.nicknameLb.mas_left).offset(-1);
            make.width.height.offset(10);
        }];
        
        [_hotLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.offset(0);
            make.bottom.offset(0);
        }];
    }
    return self;
}


#pragma mark - Getter
/// 静音Icon
- (UIImageView *)muteImgView {
    if (!_muteImgView) {
        _muteImgView = UIImageView.new;
        [self.avatarView addSubview:_muteImgView];
        [_muteImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.bottom.offset(-6);
            make.width.height.offset(12);
        }];
    }
    return _muteImgView;
}

/// 选择按钮
- (UIButton *)selectBtn {
    if (!_selectBtn) {
        _selectBtn = UIButton.new;
        [_selectBtn setTitle:@"未选择" forState:UIControlStateNormal];
        _selectBtn.titleLabel.font = GCFont_Regular(10);
        [_selectBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_selectBtn addTarget:self action:@selector(selectBtnAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_selectBtn];
        [_selectBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.width.offset(40);
            make.bottom.equalTo(self.avatarView.mas_bottom).offset(4.5);
            make.height.offset(25);
        }];
    }
    return _selectBtn;
}

/// 离开遮罩
- (QX9_GCAudioRoomMicLeaveView_MY7 *)leaveView {
    if (!_leaveView) {
        _leaveView = QX9_GCAudioRoomMicLeaveView_MY7.new;
        [self.avatarView.avatarImgView addSubview:_leaveView];
        [_leaveView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _leaveView;
}

/// 默认图片
- (UIImage *)defaultImg {
    static UIImage *defaultImg;
    if (!defaultImg) {
        defaultImg = [GCRoomModuleService imageNamed:@"room_mic_default"];
    }
    return defaultImg;
}


#pragma mark - 绑定数据
- (void)attachVm:(GCAudioRoomViewModel *)vm micData:(GCRoomMicModel *)micData atIndex:(int64_t)index {

    self.vm = vm;
    self.data = micData;
    self.index = index;
    // 成员处理
    [self updateMember];
    // 未获取到麦位数据，直接return
    if (!micData) return;
    // 静音处理
    [self updateMuteStatus];
    // 倒计时处理
    [self updateLeaveStatus];
    // 更新按钮
    [self updateSelectBtn];
    // KVO监听
    [self addKVO];
}


#pragma mark - 更新UI
- (void)addKVO {
    GCRoomMicModel *data = self.data;
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    // 监听麦位静音状态
    [self.KVOController observe:data keyPath:MWProperty(data, isMute) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateMuteStatus];
    }];
    // 监听麦位说话状态
    [self.KVOController observe:data keyPath:MWProperty(data, isSpeaking) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateSpeakingStatus];
        })
    }];
    // 监听成员数据
    [self.KVOController observe:data keyPath:MWProperty(data, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        // 成员变化，刷新整个Cell
        [weakSelf attachVm:weakSelf.vm micData:weakSelf.data atIndex:weakSelf.index];
    }];
    // 监听当前登录用户上下麦
    [self.KVOController observe:self.vm.localMember keyPath:MWProperty(self.vm.localMember, mic) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateSelectBtn];
    }];
    if (!data.member) return;
    // 监听角色变化
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, role) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateMember];
    }];
    // 监听倒计时
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, isLeave) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateLeaveStatus];
    }];
    // 监听热度
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, hot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateHot];
    }];
    // 监听用户昵称
    [self.KVOController observe:data.member.user keyPath:MWProperty(data.member.user, nickname) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateNickname];
    }];
    // 监听用户头像
    [self.KVOController observe:data.member.user keyPath:MWProperty(data.member.user, avatar) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateAvatar];
    }];
    // 监听心动选择
    [self.KVOController observe:data keyPath:MWProperty(data, matchMic) options:(NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        // 主持人 || 麦下观众，选择后刷新按钮
        if (weakSelf.vm.localMember.isHost || !weakSelf.vm.localMember.mic) {
            [weakSelf updateSelectBtn];
        } else {
            // 麦上的用户，刷新的不是自己的按钮，是自己选择的那个按钮以及上次选择的按钮，交给updateMatchMakingMicSelectedBtn去刷新
            GCRoomMicModel *oldMatchMic = change[NSKeyValueChangeOldKey];
            if ([oldMatchMic isKindOfClass:GCRoomMicModel.class]) oldMatchMic.updateMatchMakingMicSelectedBtn = YES; 
            data.matchMic.updateMatchMakingMicSelectedBtn = YES;
        }
    }];
    // 监听心动选择
    [self.KVOController observe:data keyPath:MWProperty(data, updateMatchMakingMicSelectedBtn) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateSelectBtn];
    }];
}

/// 更新头像
- (void)updateAvatar {
    if (self.data.memberId) {
        self.avatarView.avatar = self.data.member.user.avatar;
        //        self.avatarView.avatarDress = @"";
    } else {
        self.avatarView.avatarImgView.image = self.defaultImg;
        [_avatarView stopAnimating];
    }
}

/// 更新昵称
- (void)updateNickname {
    if (!self.data.memberId) {
        self.numLb.text = @"";
        self.numLb.layer.backgroundColor = nil;
        self.nicknameLb.text = @"虚位以待";
        self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.7];
        self.nicknameLb.textAlignment = NSTextAlignmentCenter;
        [self.nicknameLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.offset(0);
            make.bottom.offset(-11);
        }];
        return;
    }
    self.numLb.text = [NSString stringWithFormat:@"%lld", self.index + 1];
    self.numLb.layer.backgroundColor = self.data.member.user.gender == GCGenderTypeMale ? GCColorFromString(@"#ACCDFF").CGColor : GCColorFromString(@"#FF87DD").CGColor;
    self.nicknameLb.textColor = self.data.member.user.getRedNameRights ? GCColorFromString(@"#FF5253") : [UIColor colorWithWhite:1 alpha:0.7];
    self.nicknameLb.textAlignment = NSTextAlignmentLeft;
    [self.nicknameLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(5.5);
        make.right.mas_lessThanOrEqualTo(self.mas_right);
        make.bottom.offset(-11);
    }];
    self.nicknameLb.text = self.data.member.user.nickname;
}

/// 更新热度
- (void)updateHot {
    if (self.data.member.memberId > 0) {
        int64_t hot = (self.data.member.hot/100);
        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:hot > 0 ? GCAudioRoomViewModel.hotAttribute : GCAudioRoomViewModel.noHotAttribute];
        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %lld", hot]]];
        self.hotLb.attributedText = attributeString;
    } else {
        _hotLb.text = @"";
    }
}

/// 更新成员
- (void)updateMember {
    [self updateHot];
    [self updateAvatar];
    [self updateNickname];
}

/// 更新静音状态
- (void)updateMuteStatus {
    if (self.data.isMute) {
        self.muteImgView.image = [GCRoomModuleService imageNamed:@"room_mic_mute"];
    } else {
        _muteImgView.image = nil;
    }
}

/// 更新说话状态
- (void)updateSpeakingStatus {
    if (self.data.isSpeaking) {
        if (self.avatarView.animationView.isAnimationPlaying) return;
        if (!self.data.isMute && self.data.member.familyRoomRole != GCFamilyRoomRoleAudience) {
            self.avatarView.animationView.hidden = NO;
            __weak typeof(self) weakSelf = self;
            [self.avatarView.animationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
                [weakSelf updateSpeakingStatus];
            }];
        }
        // 避免有时动画无法准确释放，这里每次做动画都重置为NO
        [self.data setSpeaking:NO];
    } else {
        // 播放中如果非静音且在麦上，保证至少有一次完整的json动画
        if (self.data.isMute || self.data.member.memberId <= 0) {
            [_avatarView stopAnimating];
        }
    }
}

/// 更新暂离状态
- (void)updateLeaveStatus {
    QX9_GCRoomMember_MY7 *member = self.data.member;
    if (member.isLeave) {
        [self.leaveView attachLeaveStatus];
    } else {
        MWRemoveView(_leaveView);
    }
}

/// 更新选择按钮
- (void)updateSelectBtn {
    // 非心动选择流程 || 麦上无用户，不展示按钮
    if (self.vm.room.matchMakingStatus != GCRoomMatchMakingStatusMatching || !self.data.member.memberId) {
        MWRemoveView(_selectBtn);
        return;
    }
    UIImage *backgroundImage;
    // 如果自己是主持人
    if (self.vm.localMember.isHost) {
        self.selectBtn.userInteractionEnabled = NO;
        if (self.data.matchMic) {
            // 已选择
            backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_selected"];
            [self.selectBtn makeBackgroundImage:[backgroundImage imageByResizeToSize:(CGSizeMake(40, 25)) contentMode:(UIViewContentModeScaleAspectFit)]];
            [self.selectBtn makeTitle:[NSString stringWithFormat:@"选了%lld", self.data.matchMic.micId]];
            self.selectBtn.titleLabel.font = GCFont_Regular(10);
        } else {
            // 未选择
            backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_unselected"];
            [self.selectBtn makeBackgroundImage:[backgroundImage imageByResizeToSize:(CGSizeMake(40, 25)) contentMode:(UIViewContentModeScaleAspectFit)]];
            [self.selectBtn makeTitle:@"未选择"];
            self.selectBtn.titleLabel.font = GCFont_Regular(10);
        }
        return;
    }
    
    // 如果自己在麦上
    GCRoomMicModel *localMic = self.vm.localMember.mic;
    if (localMic) {
        // 如果当前麦位是自己，则不展示
        if (self.data.micId == localMic.micId) {
            MWRemoveView(_selectBtn);
            return;
        }
        // 如果当前麦位是自己心动的麦位，展示我的心动
        if (self.data.micId == localMic.matchMic.micId) {
            backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_selected"];
            [self.selectBtn makeBackgroundImage:[backgroundImage imageByResizeToSize:(CGSizeMake(40, 25)) contentMode:(UIViewContentModeScaleAspectFit)]];
            [self.selectBtn makeTitle:@"我的心动"];
            self.selectBtn.userInteractionEnabled = NO;
            self.selectBtn.titleLabel.font = GCFont_Regular(9);
            return;
        }
        // 当前麦位不是自己心动的麦位，展示选TA
        backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_select"];
        [self.selectBtn makeTitle:@"选TA"];
        [self.selectBtn makeBackgroundImage:[backgroundImage imageByResizeToSize:(CGSizeMake(40, 25)) contentMode:(UIViewContentModeScaleAspectFit)]];
        self.selectBtn.userInteractionEnabled = YES;
        self.selectBtn.titleLabel.font = GCFont_Regular(10);
        return;
    }
    
    // 自己为麦下用户
    if (self.data.matchMic) {
        // 已选择
        backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_selected"];
        [self.selectBtn makeTitle:@"已选择"];
    } else {
        // 未选择
        backgroundImage = [GCRoomModuleService imageNamed:@"room_matchMaking_mic_unselected"];
        [self.selectBtn makeTitle:@"未选择"];
    }
    self.selectBtn.userInteractionEnabled = NO;
    self.selectBtn.titleLabel.font = GCFont_Regular(10);
    [self.selectBtn makeBackgroundImage:[backgroundImage imageByResizeToSize:(CGSizeMake(40, 25)) contentMode:(UIViewContentModeScaleAspectFit)]];
}


#pragma mark - 事件
/// 点击事件
- (void)tapAction {
    if ([self.delegate respondsToSelector:@selector(micUserView:didSelectedMic:)]) {
        [self.delegate micUserView:self didSelectedMic:self.data];
    }
}

/// 点击选择按钮
- (void)selectBtnAction {
    if ([self.delegate respondsToSelector:@selector(micUserView:didSelectedMatchBtnToMic:)]) {
        [self.delegate micUserView:self didSelectedMatchBtnToMic:self.data];
    }
}


@end


