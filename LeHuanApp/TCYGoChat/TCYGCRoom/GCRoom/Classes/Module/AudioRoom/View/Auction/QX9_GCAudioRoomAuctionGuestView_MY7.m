//
//  GCAudioRoomAuctionGuestView.m
//  GCRoom
//
//  Created by xqh on 2022/6/22.
//

#import "QX9_GCAudioRoomAuctionGuestView_MY7.h"
#import "GCRoomMicModel.h"
#import "QX9_GCAuctionModel_MY7.h"
#import "QX9_GCAudioRoomMicLeaveView_MY7.h"


@interface QX9_GCAudioRoomAuctionGuestView_MY7 ()

///嘉宾头像
@property (nonatomic, strong)  GCUserAvatarView *avatarView;
///嘉宾昵称
@property (nonatomic, strong) UILabel *guestNameLab;

///头像左边背景
@property (nonatomic, strong) UIView *leftBgView;
///提示文本-  拍卖内容 ：
@property (nonatomic, strong) UILabel *auctionItemTip;
///提示文本- 底价
@property (nonatomic, strong) UILabel *priceTip;

///头像右边背景
@property (nonatomic, strong) UIView *rightBgView;
///拍卖内容
@property (nonatomic, strong) UILabel *auctionItemName;
///底价
@property (nonatomic, strong) UILabel *price;
@property (nonatomic, strong) UIImageView *giftImgV;

/** 离开遮罩 */
@property (nonatomic, strong) QX9_GCAudioRoomMicLeaveView_MY7  *leaveView;
///静音icon
@property (nonatomic, strong) UIImageView *muteImgView;

@end


@implementation QX9_GCAudioRoomAuctionGuestView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    self.avatarView = [GCUserAvatarView new];
    self.avatarView.avatarSize = GCScaleFloat(56);
    self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
    [self addSubview:self.avatarView];
    // 头像添加单击手势
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarTapAction:)];
    [self.avatarView addGestureRecognizer:avatarTap];

    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
        make.height.width.mas_equalTo(GCScaleFloat(74));
    }];
    
    self.guestNameLab = [UILabel new];
    self.guestNameLab.text = @"等待主持人邀请";
    self.guestNameLab.font = GCFont_Regular(GCScaleFloat(11));
    self.guestNameLab.textColor = GCColorFromStringA(@"#FFFFFF", .7);
    [self addSubview:self.guestNameLab];
    [self.guestNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.bottom.offset(-GCScaleFloat(4));
        make.width.mas_lessThanOrEqualTo(GCScaleFloat(78));
    }];
    
    self.leftBgView = [UIView new];
    [self addSubview:self.leftBgView];
    [self.leftBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.bottom.offset(0);
        make.right.equalTo(self.avatarView.mas_left).offset(-8);
    }];
    
    self.rightBgView = [UIView new];
    [self addSubview:self.rightBgView];
    [self.rightBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.top.bottom.offset(0);
        make.left.equalTo(self.avatarView.mas_right).offset(8);
    }];
    
    self.priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
    self.auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
    self.price.textColor = GCColorFromStringA(@"#FFFFFF", .1);
    self.auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", .1);
}

- (void)setGuest:(GCRoomMicModel *)guest {
    _guest = guest;
    [self addKVO];
    [self updateAvatarAndName];
    // 暂离处理
    [self updateOfflineTimestamp];
    ///静音
    [self updateMuteStatus];

    if (guest.member.memberId) {
        _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
        _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
        _price.textColor = GCColorFromStringA(@"#FFFFFF", 1);
        _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", 1);
        _price.text = @"设置中";
        _auctionItemName.text = @"设置中";
    } else {
        _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _price.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _price.text = @"待设置";
        _auctionItemName.text = @"待设置";
    }
}

- (void)setAuctionModel:(QX9_GCAuctionModel_MY7 *)auctionModel {
    _auctionModel = auctionModel;
    [self configAuctionWithModel:auctionModel];
}

- (void)configAuctionWithModel:(QX9_GCAuctionModel_MY7 *)model {
    if (self.auctionModel) {
        _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
        _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
        _price.textColor = GCColorFromStringA(@"#FFFFFF", 1);
        _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", 1);
        _price.text = self.auctionModel.gift.name;
        _auctionItemName.text = [NSString stringWithFormat:@"%@%@天",self.auctionModel.reserve.relation,@(self.auctionModel.reserve.day)];
        self.giftImgV.hidden = NO;
        [self.giftImgV sd_setImageWithURL:[NSURL URLWithString:[self.auctionModel.gift.staticSrc gc_imageUrlWithQuality:.1]]];
        [_price mas_updateConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(10);
        }];
        [_priceTip mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.price.mas_left).offset(-18);
        }];
    } else {
        self.giftImgV.hidden = YES;
        if (self.guest.member.memberId) {
            _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
            _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .4);
            _price.textColor = GCColorFromStringA(@"#FFFFFF", 1);
            _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", 1);
            _price.text = @"设置中";
            _auctionItemName.text = @"设置中";
        } else {
            _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
            _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
            _price.textColor = GCColorFromStringA(@"#FFFFFF", .1);
            _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", .1);
            _price.text = @"待设置";
            _auctionItemName.text = @"待设置";
        }
        [_price mas_updateConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0).priorityHigh();
        }];
        [_priceTip mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.price.mas_left);
        }];

    }
}

- (void)addKVO {
    
    WeakSelf(self);
    [self.KVOController unobserveAll];
    // 监听麦位说话状态
    [self.KVOController observe:self.guest keyPath:MWProperty(self.guest, isSpeaking) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateSpeakingStatus];
        })
    }];
    // 监听成员数据
    [self.KVOController observe:self.guest keyPath:MWProperty(self.guest, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        GCLog(@"----嘉宾变化 ---%@  --- %@",self.guest,self.guest.memberId ? self.guest.member.user.nickname:@"");
        MWSafePerformOnMainThead(^{
            [weakself updateAvatarAndName];
            [weakself configAuctionWithModel:weakself.auctionModel];
            [weakself updateOfflineTimestamp];
            [weakself obserOffline];
            if (object.memberId) [weakself observeUserAvatar];
        })
    }];
    
    // 监听麦位静音状态
    [self.KVOController observe:self.guest keyPath:MWProperty(self.guest, isMute) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself updateMuteStatus];
    }];

    if (self.guest.memberId) [weakself observeUserAvatar];

    [self obserOffline];
}

// 监听倒计时
- (void)obserOffline {
    WeakSelf(self);
    [self.KVOController observe:self.guest.member keyPath:MWProperty(self.guest.member, isLeave) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself updateOfflineTimestamp];
    }];
}

- (void)observeUserAvatar {
    WeakSelf(self);
    [self.KVOController unobserve:self.guest.member.user];
    // 监听用户头像、昵称
    [self.KVOController observe:self.guest.member.user keyPaths:@[MWProperty(self.guest.member.user, avatar),MWProperty(self.guest.member.user, nickname)] options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateAvatarAndName];
        })
    }];

}

/// 更新说话状态
- (void)updateSpeakingStatus {
    if (self.guest.isSpeaking) {
        if (self.avatarView.animationView.isAnimationPlaying) return;
        if (!self.guest.isMute && self.guest.member) {
            self.avatarView.animationView.hidden = NO;
            __weak typeof(self) weakSelf = self;
            [self.avatarView.animationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
                [weakSelf updateSpeakingStatus];
            }];
        }
        // 避免有时动画无法准确释放，这里每次做动画都重置为NO
        [self.guest setSpeaking:NO];
    } else {
        // 播放中如果非静音且在麦上，保证至少有一次完整的json动画
        if (self.guest.isMute || self.guest.member.memberId <= 0) {
            [_avatarView stopAnimating];
        }
    }
}

- (void)updateAvatarAndName {
    if (!self.guest.member.memberId) {
        self.avatarView.avatar = nil;
        self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
        self.guestNameLab.text = @"等待主持人邀请";
        self.guestNameLab.textColor = GCColorFromStringA(@"#FFFFFF", .7) ;
        return;
        
    }
    
    self.avatarView.avatar = self.guest.member.user.avatar;
    self.guestNameLab.text = self.guest.member.user.disPlayName;
    self.guestNameLab.textColor = self.guest.member.user.getRedNameRights ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .7);

}


- (UIImage *)guestAvatarImg {
    if (!self.guest.member.memberId) {
        return PlaceholderImage_UserAvatar;
    }
    UIImage *image = [SDImageCache.sharedImageCache imageFromCacheForKey:self.guest.member.user.avatar];
    return image ? image : PlaceholderImage_UserAvatar;
    
}

/// 更新倒计时
- (void)updateOfflineTimestamp {
    QX9_GCRoomMember_MY7 *member = self.guest.member;
    if (member.isLeave) {
        [self leaveView];
    } else {
        MWRemoveView(_leaveView);
    }
//    if (member.offlineTimestamp > 0) {
//        int64_t time = member.offlineTimestamp - ServerTimestamp;
//        if (time <= 0) {
//            MWRemoveView(_leaveView);
//            return;
//        }
//        [self.leaveView updateLeaveTime:[NSString stringWithFormat:@"%d", (int)(time/1000)]];
//    } else {
//    MWRemoveView(_leaveView);
//    }
}

/// 更新静音状态
- (void)updateMuteStatus {
    self.muteImgView.hidden = !self.guest.isMute;
}

#pragma mark -
- (void)avatarTapAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(auctionGuestView:didSelectGuest:)]) {
        [self.delegate auctionGuestView:self didSelectGuest:self.guest.member.memberId ? self.guest.member.user : nil];
    }
}


#pragma mark - lazy

- (UILabel *)auctionItemTip {
    if (!_auctionItemTip) {
        _auctionItemTip = [UILabel new];
//        _auctionItemTip.textAlignment = NSTextAlignmentCenter;
        _auctionItemTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _auctionItemTip.font = GCFont_Regular(GCScaleFloat(11));
        _auctionItemTip.text = @"拍卖内容:";
        [self.leftBgView addSubview:_auctionItemTip];
        [_auctionItemTip mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(26));
            make.left.equalTo(self.auctionItemName.mas_left);
        }];
    }
    return _auctionItemTip;
}

- (UILabel *)auctionItemName {
    if (!_auctionItemName) {
        _auctionItemName = [UILabel new];
        _auctionItemName.textAlignment = NSTextAlignmentCenter;
        _auctionItemName.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _auctionItemName.font = GCFont_Regular(GCScaleFloat(13));
        _auctionItemName.adjustsFontSizeToFitWidth = YES;
        _auctionItemName.text = @"待设置";
        [self.leftBgView addSubview:_auctionItemName];
        [_auctionItemName mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(47));
            make.centerX.offset(0);
            
            make.left.greaterThanOrEqualTo(self.leftBgView.mas_left);
        }];
    }
    return _auctionItemName;
}


- (UILabel *)priceTip {
    if (!_priceTip) {
        _priceTip = [UILabel new];
//        _priceTip.textAlignment = NSTextAlignmentCenter;
        _priceTip.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _priceTip.font = GCFont_Regular(GCScaleFloat(11));
        _priceTip.text = @"底价:";
        [self.rightBgView addSubview:_priceTip];
        [_priceTip mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(26));
            make.left.equalTo(self.price.mas_left);
        }];
    }
    return _auctionItemTip;
}

- (UILabel *)price {
    if (!_price) {
        _price = [UILabel new];
        _price.textColor = GCColorFromStringA(@"#FFFFFF", .1);
        _price.font = GCFont_Regular(GCScaleFloat(13));
        _price.text = @"待设置";
        _price.adjustsFontSizeToFitWidth = YES;
        [self.rightBgView addSubview:_price];
        
        _giftImgV = [UIImageView new];
        [_price addSubview:_giftImgV];
        [_giftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.right.equalTo(_price.mas_left).offset(-GCScaleFloat(2));
            make.width.height.mas_equalTo(GCScaleFloat(16));
        }];
        
        [_price mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(47));
            make.centerX.offset(0).priorityHigh();
            make.right.lessThanOrEqualTo(self.rightBgView.mas_right);
        }];
    }
    return _price;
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

/// 静音Icon
- (UIImageView *)muteImgView {
    if (!_muteImgView) {
        _muteImgView = UIImageView.new;
        _muteImgView.image = [GCRoomModuleService imageNamed:@"room_mic_mute"];
        [self.avatarView addSubview:_muteImgView];
        [_muteImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-GCScaleFloat(5));
            make.bottom.offset(-GCScaleFloat(8));
            make.width.height.offset(GCScaleFloat(16));
        }];
    }
    return _muteImgView;
}


@end
