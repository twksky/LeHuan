//
//  GCAudioRoomPaipaiMicCell.m
//  GCRoom
//
//  Created by xqh on 2022/6/20.
//

#import "QX9_GCAudioRoomPaipaiMicCell_MY7.h"
#import "QX9_GCAudioRoomMicLeaveView_MY7.h"

@interface QX9_GCAudioRoomPaipaiMicCell_MY7 ()

/** indexPath */
@property (nonatomic, strong) NSIndexPath            *indexPath;

/** 数据源 */
@property (nonatomic, strong) GCRoomMicModel         *data;

/** 离开遮罩 */
@property (nonatomic, strong) QX9_GCAudioRoomMicLeaveView_MY7  *leaveView;

@end

@implementation QX9_GCAudioRoomPaipaiMicCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        self.backgroundColor = UIColor.clearColor;
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    
    self.avatarView = [GCUserAvatarView new];
    self.avatarView.avatarSize = GCScaleFloat(26);
    self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_paipai_micAdd"];
    [self.contentView addSubview:self.avatarView];
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(GCScaleFloat(6));
        make.centerX.offset(0);
        make.width.height.mas_equalTo(GCScaleFloat(34));
    }];
    
    self.numLb = [UILabel new];
    self.numLb.textAlignment = NSTextAlignmentCenter;
    self.numLb.textColor = GCColorFromStringA(@"#FFFFFF", .3);
    self.numLb.font = GCFont_GilroyMedium(GCScaleFloat(8));
    self.numLb.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
    [self.numLb roundCornerRadius:GCScaleFloat(5) borderWidth:.6 borderColor:GCColorFromStringA(@"#FFFFFF", .05)];
    [self.contentView addSubview:self.numLb];
    [self.numLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.avatarView.mas_bottom);
        make.height.width.mas_equalTo(GCScaleFloat(10));
    }];
}

- (void)attachData:(GCRoomMicModel *)data atIndexPath:(NSIndexPath *)indexPath {
    self.data = data;
    self.indexPath = indexPath;
    self.numLb.text = @(indexPath.row + 1).stringValue;
    
    // 锁状态和成员处理
//    [self updateLockStatusAndMember];
    // 静音处理
    [self updateMuteStatus];
    // 倒计时处理
    [self updateOfflineTimestamp];
    // 热度
//    [self updateHot];
    [self updateAvatar];
    // KVO监听
    [self addKVO];

}


#pragma mark - lazy

/// 静音Icon
- (UIImageView *)muteImgView {
    if (!_muteImgView) {
        _muteImgView = UIImageView.new;
        _muteImgView.image = [GCRoomModuleService imageNamed:@"room_mic_mute"];
        [self.avatarView addSubview:_muteImgView];
        [_muteImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.offset(-GCScaleFloat(2));
            make.width.height.offset(GCScaleFloat(12));
        }];
    }
    return _muteImgView;
}

/// 离开遮罩
- (QX9_GCAudioRoomMicLeaveView_MY7 *)leaveView {
    if (!_leaveView) {
        _leaveView = QX9_GCAudioRoomMicLeaveView_MY7.new;
        [self.avatarView.avatarImgView addSubview:_leaveView];
        
        [_leaveView.leaveImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
            make.width.height.offset(GCScaleFloat(12));
        }];
        _leaveView.timeLb.hidden = YES;
        
        [_leaveView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _leaveView;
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
//    // 监听麦位上锁状态
//    [self.KVOController observe:data keyPath:MWProperty(data, isLock) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
//        [weakSelf updateLockStatusAndMember];
//    }];
    // 监听麦位说话状态
    [self.KVOController observe:data keyPath:MWProperty(data, isSpeaking) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateSpeakingStatus];
        })
    }];
    // 监听成员数据
    [self.KVOController observe:data keyPath:MWProperty(data, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        // 成员变化，刷新整个Cell
        [weakSelf attachData:object atIndexPath:weakSelf.indexPath];
//        [weakSelf updateAvatar];
    }];
    if (!data.member) return;
//    // 监听角色变化
//    [self.KVOController observe:data.member keyPath:MWProperty(data.member, role) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
//        [weakSelf updateLockStatusAndMember];
//    }];
    // 监听倒计时
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, isLeave) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateOfflineTimestamp];
    }];
//    // 监听热度
//    [self.KVOController observe:data.member keyPath:MWProperty(data.member, hot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMember *object, NSDictionary<NSString *,id> * _Nonnull change) {
//        [weakSelf updateHot];
//    }];
    // 监听用户昵称
//    [self.KVOController observe:data.member.user keyPath:MWProperty(data.member.user, nickname) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMember *object, NSDictionary<NSString *,id> * _Nonnull change) {
//        [weakSelf updateNickname];
//    }];
    // 监听用户头像
    [self.KVOController observe:data.member.user keyPath:MWProperty(data.member.user, avatar) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateAvatar];
    }];
}

/// 更新头像
- (void)updateAvatar {
    if (!self.data.memberId) {
        self.avatarView.avatar = nil;
        self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_paipai_micAdd"];
        return;
    }
    self.avatarView.avatar = self.data.member.user.avatar;
    //        self.avatarView.avatarDress = @"";
}

/// 更新昵称
//- (void)updateNickname {
//    self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.7];
//    NSString *nickname = self.data.member.user.disPlayName;
//    // 角色处理
//    if (self.data.member.isOwner) {
//        UIImage *image = [GCRoomModuleService imageNamed:@"room_mic_roomOwner"];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -2, 12, 12);
//        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
//        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:nickname]];
//        self.nicknameLb.attributedText = attributeString;
//    } else {
//        self.nicknameLb.text = nickname;
//    }
//}

/// 更新热度
//- (void)updateHot {
//    if (self.data.member.memberId > 0) {
//        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:self.hotAttribute];
//        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %lld", (self.data.member.hot/100)]]];
//        self.hotLb.attributedText = attributeString;
//    } else {
//        _hotLb.text = @"";
//    }
//}

/// 更新锁状态及成员
- (void)updateLockStatusAndMember {
    GCRoomMicModel *data = self.data;
//    // 麦位被锁的状态
//    if (data.isLock) {
//        self.lockImgView.image = [GCRoomModuleService imageNamed:@"room_mic_lock"];
//        _avatarView.avatarImgView.image = nil;
//        _nicknameLb.text = @"";
//        _numLb.text = @"";
//        _hotLb.text = @"";
//        return;
//    }
//    // 麦位没有锁，且没有人
    if (data.member.memberId <= 0 || data.member.role == GCRoomRoleMember) {
//        self.lockImgView.image = self.defaultImg;
        self.numLb.text = @(self.indexPath.row + 1).stringValue;
//        self.nicknameLb.text = @"点击上麦";
//        self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.2];
        _avatarView.avatarImgView.image = UIImage.new;
//        _hotLb.text = @"";
        [_avatarView stopAnimating];
        return;
    }
//    // 麦上有人
    [self updateAvatar];
//    [self updateNickname];
}

/// 更新静音状态
- (void)updateMuteStatus {
    self.muteImgView.hidden = !self.data.isMute;
}

/// 更新说话状态
- (void)updateSpeakingStatus {
    if (self.data.isSpeaking) {
        if (self.avatarView.animationView.isAnimationPlaying) return;
        if (!self.data.isMute && self.data.member) {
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


/// 更新倒计时
- (void)updateOfflineTimestamp {
    QX9_GCRoomMember_MY7 *member = self.data.member;
    if (member.isLeave) {
        [self leaveView];
    } else {
        MWRemoveView(_leaveView);
    }

//    GCRoomMember *member = self.data.member;
//    if (member.offlineTimestamp > 0) {
//        int64_t time = member.offlineTimestamp - ServerTimestamp;
//        if (time <= 0) {
//            MWRemoveView(_leaveView);
//            return;
//        }
//        [self.leaveView updateLeaveTime:[NSString stringWithFormat:@"%d", (int)(time/1000)]];
//    } else {
//        MWRemoveView(_leaveView);
//    }
}



@end
