//
//  GCAudioRoomMicCollectionViewCell.m
//  GCRoom
//
//  Created by alfie on 2022/4/1.
//

#import "QX9_GCAudioRoomMicCollectionViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCAudioRoomMicCollectionViewCell_MY7 ()

/** indexPath */
@property (nonatomic, strong) NSIndexPath            *indexPath;

/** 数据源 */
@property (nonatomic, strong) GCRoomMicModel         *data;

@end

#pragma mark - 🌺🌺Cell
@implementation QX9_GCAudioRoomMicCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        self.backgroundColor = UIColor.clearColor;

        // 背景
        _lockImgView = UIImageView.new;
        [self.contentView addSubview:_lockImgView];
        
        // 头像
        _avatarView = GCUserAvatarView.new;
        _avatarView.avatarSize = 56;
        [self.contentView addSubview:_avatarView];

        // 昵称
        _nicknameLb = [UILabel new];
        _nicknameLb.font = GCFont_Regular(11);
        _nicknameLb.textColor = GCColor_Text3;
        _nicknameLb.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_nicknameLb];
        
        // 编号
        _numLb = [[[UILabel.new makeFont:GCFont_GilroyExtraBoldItalic(24)] makeTextColor:[UIColor colorWithWhite:1 alpha:0.08]] makeAlignment:(NSTextAlignmentCenter)];
        [_lockImgView addSubview:_numLb];

        // 热度
        _hotLb = [[[UILabel.new makeFont:GCFont_GilroyMedium(9)] makeTextColor:[UIColor colorWithWhite:1 alpha:0.4]] makeAlignment:(NSTextAlignmentCenter)];
        [self.contentView addSubview:_hotLb];

        // 布局
        [_lockImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.top.offset(9);
            make.width.height.offset(56);
        }];
        
        [_avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.centerX.offset(0);
            make.width.height.offset(74);
        }];
        
        [_nicknameLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.offset(0);
            make.bottom.offset(-20);
        }];
        
        [_numLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
        
        [_hotLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.offset(0);
            make.bottom.offset(-8);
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
            
            make.right.bottom.offset(-9);
            make.width.height.offset(16);
        }];
    }
    return _muteImgView;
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

/// 热度icon富文本
- (NSAttributedString *)hotAttribute {
    static NSAttributedString *hotAttribute;
    if (!hotAttribute) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_mic_hot"];
        NSTextAttachment *attachment = NSTextAttachment.new;
        attachment.image = image;
        attachment.bounds = CGRectMake(0, -1.5, 8, 8);
        hotAttribute = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return hotAttribute;
}

/// 默认图片
- (UIImage *)defaultImg {
    static UIImage *defaultImg;
    if (!defaultImg) {
        defaultImg = [[UIImage imageWithColor:[GCColor_Background colorWithAlphaComponent:0.1] size:(CGSizeMake(56, 56))] imageByRoundCornerRadius:28];
    }
    return defaultImg;
}


#pragma mark - 绑定数据
- (void)attachData:(GCRoomMicModel *)data atIndexPath:(NSIndexPath *)indexPath {

    self.data = data;
    self.indexPath = indexPath;
    // 默认样式，未获取到麦位数据的展示
    UIImage *defaultImg = self.defaultImg;
    if (!data) {
        self.lockImgView.image = defaultImg;
        self.numLb.text = [NSString stringWithFormat:@"%lu", indexPath.item + 1];
        self.nicknameLb.text = @"点击上麦";
        self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.2];
        _hotLb.text = @"";
        return;
    }
    
    // 锁状态和成员处理
    [self updateLockStatusAndMember];
    // 静音处理
    [self updateMuteStatus];
    // 倒计时处理
    [self updateOfflineTimestamp];
    // 热度
    [self updateHot];
    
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
    // 监听麦位上锁状态
    [self.KVOController observe:data keyPath:MWProperty(data, isLock) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateLockStatusAndMember];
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
        [weakSelf attachData:object atIndexPath:weakSelf.indexPath];
    }];
    if (!data.member) return;
    // 监听角色变化
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, role) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateLockStatusAndMember];
    }];
    // 监听倒计时
    [self.KVOController observe:data.member keyPath:MWProperty(data.member, offlineTimestamp) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateOfflineTimestamp];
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
}

/// 更新头像
- (void)updateAvatar {
    self.avatarView.avatar = self.data.member.user.avatar;
    //        self.avatarView.avatarDress = @"";
}

/// 更新昵称
- (void)updateNickname {
    self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.7];
    NSString *nickname = self.data.member.user.nickname;
    // 角色处理
    if (self.data.member.isOwner) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_mic_roomOwner"];
        NSTextAttachment *attachment = NSTextAttachment.new;
        attachment.image = image;
        attachment.bounds = CGRectMake(0, -2, 12, 12);
        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:nickname]];
        self.nicknameLb.attributedText = attributeString;
    } else {
        self.nicknameLb.text = nickname;
    }
}

/// 更新热度
- (void)updateHot {
    if (self.data.member.memberId > 0) {
        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:GCAudioRoomViewModel.hotAttribute];
        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %lld", (self.data.member.hot/100)]]];
        self.hotLb.attributedText = attributeString;
    } else {
        _hotLb.text = @"";
    }
}

/// 更新锁状态及成员
- (void)updateLockStatusAndMember {
    GCRoomMicModel *data = self.data;
    // 麦位被锁的状态
    if (data.isLock) {
        self.lockImgView.image = [GCRoomModuleService imageNamed:@"room_mic_lock"];
        _avatarView.avatarImgView.image = nil;
        _nicknameLb.text = @"";
        _numLb.text = @"";
        _hotLb.text = @"";
        return;
    }
    // 麦位没有锁，且没有人
    if (data.member.memberId <= 0 || data.member.familyRoomRole == GCFamilyRoomRoleAudience) {
        self.lockImgView.image = self.defaultImg;
        self.numLb.text = [NSString stringWithFormat:@"%lu", self.indexPath.item + 1];
        self.nicknameLb.text = @"点击上麦";
        self.nicknameLb.textColor = [UIColor colorWithWhite:1 alpha:0.2];
        _avatarView.avatarImgView.image = UIImage.new;
        _hotLb.text = @"";
        [_avatarView stopAnimating];
        return;
    }
    // 麦上有人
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


/// 更新倒计时
- (void)updateOfflineTimestamp {
    QX9_GCRoomMember_MY7 *member = self.data.member;
    if (member.offlineTimestamp > 0) {
        int64_t time = member.offlineTimestamp - ServerTimestamp;
        if (time <= 0) {
            MWRemoveView(_leaveView);
            return;
        }
        [self.leaveView updateLeaveTime:[NSString stringWithFormat:@"%d", (int)(time/1000)]];
    } else {
        MWRemoveView(_leaveView);
    }
}


@end
