//
//  GCAudioRoomPaipaiView.m
//  GCRoom
//
//  Created by xqh on 2022/6/17.
//

#import "QX9_GCAudioRoomPaipaiView_MY7.h"
#import "QX9_GCCompereView_MY7.h"
#import "QX9_GCAudioRoomPaipaiMicView_MY7.h"
#import "QX9_GCAudioRoomAuctionGuestView_MY7.h"
#import "QX9_GCAudioRoomAuctionBidderBgView_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserAvatarView.h>
#import <GCPublic/GCDataSource.h>


@interface QX9_GCAudioRoomPaipaiView_MY7 ()<GCAudioRoomPaipaiMicViewDelegate,QX9_GCCompereViewDelegate_MY7,GCAudioRoomAuctionGuestViewDelegate,QX9_GCAudioRoomAuctionBidderBgViewDelegate_MY7>
///流程背景
@property (nonatomic, strong) UIImageView *gameBgView;
///见证动画视图
@property (nonatomic, strong) MWAnimationView *animationView;
///见证 气球动画
@property (nonatomic, strong) MWAnimationView *balloonView;

///主持人
@property (nonatomic, strong) QX9_GCCompereView_MY7 *hostView;
///嘉宾位背景
@property (nonatomic, strong) QX9_GCAudioRoomAuctionGuestView_MY7 *guestBgView;
///出价 竞拍位背景
@property (nonatomic, strong) QX9_GCAudioRoomAuctionBidderBgView_MY7 *bidderBgView;


///麦位背景
@property (nonatomic, strong) QX9_GCAudioRoomPaipaiMicView_MY7 *paipaiMicView;
///设置低价中提示 -嘉宾设置好底价后自动开始
@property (nonatomic, strong) UIButton *setAuctionItemTip;
///出价背景
@property (nonatomic, strong) UIView *bidBgView;
///设置底价按钮
@property (nonatomic, strong) UIButton *setBasePriceBtn;
///下一个环节
@property (nonatomic, strong) UIButton *nextStatusBtn;
///送礼
@property (nonatomic, strong) UIButton *sendGiftBtn;
///结束拍拍
@property (nonatomic, strong) UIButton *endAuctionBtn;
///问号
@property (nonatomic, strong) UIButton *questbtn;

@property (nonatomic, strong) GCAudioRoomViewModel *data;


///见证中背景
@property (nonatomic, strong) UIView *witnessBgView;
///关系见证 -拍中者点击
@property (nonatomic, strong) UIButton *firstBidderInfoBtn;
///关系见证 -嘉宾点击
@property (nonatomic, strong) UIButton *guestInfoBtn;

@end

@implementation QX9_GCAudioRoomPaipaiView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    ///竞拍背景
    self.gameBgView = [UIImageView new];
    self.gameBgView.userInteractionEnabled = YES;
    self.gameBgView.image = [GCRoomModuleService imageNamed:@"room_paipaiBg"];
    [self addSubview:self.gameBgView];
    [self.gameBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.trailing.offset(0);
        make.height.mas_equalTo(GCScaleFloat(275));
    }];
    
    ///麦位背景
    self.paipaiMicView = [QX9_GCAudioRoomPaipaiMicView_MY7 new];
    self.paipaiMicView.delegate = self;
    [self addSubview:self.paipaiMicView];
    [self.paipaiMicView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.offset(0);
        make.top.equalTo(self.gameBgView.mas_bottom);
        make.height.mas_equalTo(GCScaleFloat(56));
    }];
    
    ///主持人
    self.hostView = [[QX9_GCCompereView_MY7 alloc] initWithType:GCCompereViewType_Paipai];
    self.hostView.delegate = self;
    [self.gameBgView addSubview:self.hostView];
    [self.hostView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.offset(GCScaleFloat(16));
        make.top.offset(GCScaleFloat(6));
    }];
    
    ///嘉宾位背景
    self.guestBgView = [QX9_GCAudioRoomAuctionGuestView_MY7 new];
    self.guestBgView.delegate = self;
    [self.guestBgView roundCornerRadius:GCScaleFloat(10) borderWidth:0 borderColor:nil];
    self.guestBgView.backgroundColor = GCColorFromStringA(@"#FFFFFF", 0.03);
    [self.gameBgView addSubview:self.guestBgView];
    [self.guestBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.hostView.mas_bottom).offset(GCScaleFloat(6));
        make.leading.offset(GCScaleFloat(40));
        make.trailing.offset(-GCScaleFloat(40));
        make.height.mas_equalTo(GCScaleFloat(90));
    }];
    
    self.bidderBgView = [QX9_GCAudioRoomAuctionBidderBgView_MY7 new];
    self.bidderBgView.delegate = self;
    [self.gameBgView addSubview:self.bidderBgView];
    [self.bidderBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.guestBgView.mas_bottom);
        make.leading.trailing.offset(0);
        make.height.mas_equalTo(GCScaleFloat(90));
    }];
        
    [self questbtn];
    
    self.setAuctionItemTip.hidden = NO;
//    self.bidBgView.hidden = NO;
//    self.setBasePriceBtn.hidden = NO;
}

- (UIButton *)configRedBgButtonWithTitle:(NSString *)title action:(SEL)action {
    UIButton *bid2 = UIButton.new;
    UIEdgeInsets insets = UIEdgeInsetsMake(0, 30, 0, 30);
    UIImage *img = [GCRoomModuleService imageNamed:@"room_paipai_bidBg"];
    img = [img resizableImageWithCapInsets:insets resizingMode:UIImageResizingModeStretch];//拉伸图片
    [bid2 setBackgroundImage:img forState:UIControlStateNormal];
    [bid2 setTitle:title forState:UIControlStateNormal];
    [bid2 setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [bid2 addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    bid2.titleLabel.font = GCFont_Semibold(GCScaleFloat(14));
    return bid2;
}


#pragma mark - data
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    
    [self.paipaiMicView attachData:data];
    
    
    GCRoomMicModel *hostMic = [data getMicWithMicId:GCId_HostMic];
    self.hostView.compere = hostMic;
    
    GCRoomMicModel *guestMic = [data getMicWithMicId:GCId_GuestMic];
    self.guestBgView.guest = guestMic;
    
    self.guestBgView.auctionModel = self.data.auction;
    self.bidderBgView.auctionModel = self.data.auction;
    
    [self updateStep];
    
    WeakSelf(self);
    [self.KVOController unobserveAll];
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, auction) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCAudioRoomViewModel * _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            weakself.guestBgView.auctionModel = object.auction;
            weakself.bidderBgView.auctionModel = object.auction;
        })
    }];
    
    [self.KVOController observe:self.data.room keyPath:MWProperty(self.data.room, auctionStatus) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself updateStep];
        })
    }];
    
    // 监听成员数据
    [self.KVOController observe:guestMic keyPath:MWProperty(guestMic, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        GCLog(@"-- 拍拍房 - 嘉宾变化 %@ - %@",object.member,object.memberId ? object.member.user.nickname : @"");
        MWSafePerformOnMainThead(^{
            [weakself configBottom];
        })
    }];
    [self.KVOController observe:hostMic keyPath:MWProperty(hostMic, member) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakself configBottom];
        })
    }];
}

- (void)configBottom {
    GCRoomAuctionStatus status = self.data.room.auctionStatus;
    
    GCLog(@"-- 拍拍房 - 底部按钮变化 -状态： %ld。---  %@ 嘉宾id：%lld  host id： %lld", status,self.data.guest,self.data.guest.memberId ,self.data.host.memberId);

    switch (status) {
        case GCRoomAuctionStatusPrepare: {
            if (self.data.guest.memberId == MWCache.user.userId) {
                self.setAuctionItemTip.hidden = YES;
                self.setBasePriceBtn.hidden = NO;
                self.bidBgView.hidden = YES;
                self.nextStatusBtn.hidden = YES;
            } else {
                self.setAuctionItemTip.hidden = NO;
                self.setBasePriceBtn.hidden = YES;
                self.bidBgView.hidden = YES;
                self.nextStatusBtn.hidden = YES;
            }
            _sendGiftBtn.hidden = YES;
        }
            break;
        case GCRoomAuctionStatusStart: {
            
            if (!(self.data.host.memberId == MWCache.user.userId || self.data.guest.memberId == MWCache.user.userId)) {
                ///展示出价
                self.setAuctionItemTip.hidden = YES;
                self.setBasePriceBtn.hidden = YES;
                self.bidBgView.hidden = NO;
                self.nextStatusBtn.hidden = YES;
            } else {
                if (self.data.host.memberId == MWCache.user.userId) {
                    ///展示下个环节
                    self.setAuctionItemTip.hidden = YES;
                    self.setBasePriceBtn.hidden = YES;
                    self.bidBgView.hidden = YES;
                    self.nextStatusBtn.hidden = NO;
                } else {
                    self.setAuctionItemTip.hidden = YES;
                    self.setBasePriceBtn.hidden = YES;
                    self.bidBgView.hidden = YES;
                    self.nextStatusBtn.hidden = YES;
                }
            }
            _sendGiftBtn.hidden = YES;
        }
            break;
        case GCRoomAuctionStatusDone: {
            self.setAuctionItemTip.hidden = YES;
            self.setBasePriceBtn.hidden = YES;
            self.bidBgView.hidden = YES;
            self.nextStatusBtn.hidden = YES;
            if (MWCache.user.userId == self.bidderBgView.firstBidder.userId) {
                self.sendGiftBtn.hidden = NO;
            }
        }
            break;
        default:
            break;
    }
}

- (void)updateStep {
    [self configBottom];
    self.hostView.step = (int)self.data.room.auctionStatus;
    self.bidderBgView.alpha = self.data.room.auctionStatus > GCRoomAuctionStatusPrepare ? 1.0 : .1;
    
    if (self.data.room.auctionStatus > GCRoomAuctionStatusPrepare && ((self.data.localMember.role == GCRoomRoleOwner || self.data.localMember.role == GCRoomRoleAdmin || self.data.host.user.userId == MWCache.user.userId))) {
        ///拍拍中或者关系见证 且。主持人、房主、管理员才有结束拍拍
        self.endAuctionBtn.hidden = NO;
    } else {
        self.endAuctionBtn.hidden = YES;
    }
    
    self.guestBgView.hidden = self.data.room.auctionStatus == GCRoomAuctionStatusDone;
    self.bidderBgView.hidden = self.data.room.auctionStatus == GCRoomAuctionStatusDone;
    if (self.data.room.auctionStatus == GCRoomAuctionStatusDone) {
        self.witnessBgView.hidden = NO;
        self.animationView.hidden = NO;
        [self configAnimationViewLayout];
        [self.animationView playWithCompletion:^(BOOL success) {}];
        WeakSelf(self);
        [self.balloonView playWithCompletion:^(BOOL success) {
            if (success) {
                [weakself.balloonView stop];
                [weakself.balloonView removeFromSuperview];
                weakself.balloonView = nil;
            }
        }];
    } else {
        if (_animationView) {//layout替换不了，先直接移除
            [_animationView removeFromSuperview];
            _animationView = nil;;
        }
        if (_witnessBgView) {
            _witnessBgView.hidden = YES;
        }
    }
}

- (void)configAnimationViewLayout {
    //        // 设置layout
    MWLottieLayout *layout = self.animationView.layout ? self.animationView.layout : MWLottieLayout.new;
    [layout setLayoutItem:[MWLottieLayoutItem itemWithImage:self.bidderBgView.firstBiddersAvatar] forLayer:@"头像1.头像1替换"];
    [layout setLayoutItem:[MWLottieLayoutItem itemWithImage:self.guestBgView.guestAvatarImg] forLayer:@"头像2.头像2替换"];
    
    [layout setLayoutItem:[MWLottieLayoutItem itemWithText:self.bidderBgView.firstBidder.nickname] forLayer:@"用户昵称用户昵称1"];
    [layout setLayoutItem:[MWLottieLayoutItem itemWithText:self.guestBgView.guest.member.user.nickname] forLayer:@"用户昵称用户昵称2"];

    NSString *reString2 = [NSString stringWithFormat:@"%@%@天",self.data.auction.reserve.relation,@(self.data.auction.reserve.day)];
    NSString *strPrice = [NSString stringWithFormat:@"成交价:%@ × %@",self.data.auction.gift.name,@(self.bidderBgView.firstBidder.num)];
    
    [layout setLayoutItem:[MWLottieLayoutItem itemWithText:strPrice] forLayer:@"文字替换1"];
    [layout setLayoutItem:[MWLottieLayoutItem itemWithText:reString2] forLayer:@"拍卖品.文字替换2"];
    
    self.animationView.layout = layout;
}

#pragma mark - GCAudioRoomPaipaiMicViewDelegate
- (void)paipaiMicView:(QX9_GCAudioRoomPaipaiMicView_MY7 *)micView didSelectedItemOnMic:(GCRoomMicModel *)mic {
    if ([self.delegate respondsToSelector:@selector(auctionView:didSelectedItemOnMic:)]) {
        [self.delegate auctionView:self didSelectedItemOnMic:mic];
    }
}


#pragma mark - GCCompereViewDelegate
- (void)compereView:(QX9_GCCompereView_MY7 *)compereView didSelectCompereAvatar:(GCUserModel *)compere {
    if ([self.delegate respondsToSelector:@selector(auctionView:didSelectedHost:)]) {
        [self.delegate auctionView:self didSelectedHost:compere];
    }
}


#pragma mark - GCAudioRoomAuctionGuestViewDelegate

- (void)auctionGuestView:(QX9_GCAudioRoomAuctionGuestView_MY7 *)view didSelectGuest:(GCUserModel *)guest {
    if ([self.delegate respondsToSelector:@selector(auctionView:didSelectedGuest:)]) {
        [self.delegate auctionView:self didSelectedGuest:guest];
    }
}

#pragma mark - GCAudioRoomAuctionBidderBgViewDelegate

- (void)bidderBgView:(QX9_GCAudioRoomAuctionBidderBgView_MY7 *)auctionView didShowUserInfoView:(int64_t)userId {
    if ([self.delegate respondsToSelector:@selector(auctionView:didShowUserInfoView:)]) {
        [self.delegate auctionView:self didShowUserInfoView:userId];
    }
}

#pragma mark - action
///出价
- (void)bidAction:(UIButton *)sender {
    NSInteger price  = sender.tag  - 10000;
    if ([self.delegate respondsToSelector:@selector(auctionView:didSelectBidNum:)]) {
        [self.delegate auctionView:self didSelectBidNum:price];
    }
}
///设置底价
- (void)setBasePriceAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionViewDidSelectSetBasePrice:)]) {
        [self.delegate auctionViewDidSelectSetBasePrice:self];
    }
}
///下个环节
- (void)nextStatusAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionViewDidSelectNextStatus:)]) {
        [self.delegate auctionViewDidSelectNextStatus:self];
    }
}
///见证关系送礼
- (void)sendGiftAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionView:sendGiftWithReceiveUserId:)]) {
        [self.delegate auctionView:self sendGiftWithReceiveUserId:self.guestBgView.guest.memberId];
    }
}
///结束拍拍
- (void)endAuctionAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionViewDidSelectEnd:)]) {
        [self.delegate auctionViewDidSelectEnd:self];
    }
}
///问号
- (void)questAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionViewDidSelectHelp:)]) {
        [self.delegate auctionViewDidSelectHelp:self];
    }
}

///显示拍中者详情
- (void)showFirstBidderInfo:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionView:didShowUserInfoView:)]) {
        [self.delegate auctionView:self didShowUserInfoView:self.bidderBgView.firstBidder.userId];
    }
}

///显示嘉宾详情
- (void)showGuestInfo:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(auctionView:didShowUserInfoView:)]) {
        [self.delegate auctionView:self didShowUserInfoView:self.guestBgView.guest.member.user.userId];
    }
}

#pragma mark - lazy

- (UIButton *)sendGiftBtn {
    if (!_sendGiftBtn) {
        _sendGiftBtn = [self configRedBgButtonWithTitle:@"送礼" action:@selector(sendGiftAction:)];
        [self.gameBgView addSubview:_sendGiftBtn];
        [_sendGiftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.offset(-GCScaleFloat(12));
            make.height.mas_equalTo(GCScaleFloat(30));
            make.width.mas_equalTo(GCScaleFloat(118));
        }];
    }
    return _sendGiftBtn;
}

- (UIButton *)nextStatusBtn {
    if (!_nextStatusBtn) {
        _nextStatusBtn = [self configRedBgButtonWithTitle:@"下一环节" action:@selector(nextStatusAction:)];
        [self.gameBgView addSubview:_nextStatusBtn];
        [_nextStatusBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.equalTo(self.bidderBgView.mas_bottom).offset(0);
            make.height.mas_equalTo(GCScaleFloat(30));
            make.width.mas_equalTo(GCScaleFloat(118));
        }];
    }
    return _nextStatusBtn;
}

- (UIButton *)setBasePriceBtn {
    if (!_setBasePriceBtn) {
        _setBasePriceBtn = [self configRedBgButtonWithTitle:@"设置底价" action:@selector(setBasePriceAction:)];
        [self.gameBgView addSubview:_setBasePriceBtn];
        [_setBasePriceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.equalTo(self.bidderBgView.mas_bottom).offset(0);
            make.height.mas_equalTo(GCScaleFloat(30));
            make.width.mas_equalTo(GCScaleFloat(118));
        }];
    }
    return _setBasePriceBtn;
}

- (UIButton *)setAuctionItemTip {
    if (!_setAuctionItemTip) {
        _setAuctionItemTip = [UIButton new];
        [_setAuctionItemTip setContentEdgeInsets:UIEdgeInsetsMake(0, 8, 0, 8)];
        [_setAuctionItemTip setTitle:@"嘉宾设置好底价后自动开始" forState:UIControlStateNormal];
        [_setAuctionItemTip setTitleColor:GCColorFromStringA(@"#FFFFFF", .3) forState:UIControlStateNormal];
        _setAuctionItemTip.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
        _setAuctionItemTip.titleLabel.font = GCFont_Regular(GCScaleFloat(8));
        [_setAuctionItemTip roundCornerRadius:GCScaleFloat(9) borderWidth:0 borderColor:nil];
        _setAuctionItemTip.userInteractionEnabled = NO;
        [self.gameBgView addSubview:_setAuctionItemTip];
        [_setAuctionItemTip mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.equalTo(self.bidderBgView.mas_bottom).offset(GCScaleFloat(6));
            make.height.mas_equalTo(GCScaleFloat(18));
        }];
    }
    return _setAuctionItemTip;
}

- (UIView *)bidBgView {
    if (!_bidBgView) {
        _bidBgView = [UIView new];
        [self.gameBgView addSubview:_bidBgView];
        [_bidBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.bidderBgView.mas_bottom).offset(0);
            make.leading.offset(40);
            make.trailing.offset(-40);
            make.bottom.offset(0);
        }];
        
        UIButton *bid1 = [self configRedBgButtonWithTitle:@"出价 1" action:@selector(bidAction:)];
        bid1.tag = 10001;
        [_bidBgView addSubview:bid1];
        UIButton *bid2 = [self configRedBgButtonWithTitle:@"出价 10" action:@selector(bidAction:)];
        bid2.tag = 10010;
        [_bidBgView addSubview:bid2];
        
        [bid1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.leading.offset(0);
            make.width.equalTo(bid2);
            make.height.mas_equalTo(GCScaleFloat(30));
        }];
        [bid2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.trailing.offset(0);
            make.width.equalTo(bid1);
            make.leading.equalTo(bid1.mas_trailing).offset(GCScaleFloat(20));
            make.height.mas_equalTo(GCScaleFloat(30));
        }];

    }
    return _bidBgView;
}

- (UIButton *)questbtn {
    if (!_questbtn) {
        _questbtn = [UIButton new];
        [_questbtn setImage:[GCRoomModuleService imageNamed:@"room_playroom_quest"] forState:UIControlStateNormal];
        [_questbtn mwui_setEnlargeEdgeWithLen:6];
        [_questbtn addTarget:self action:@selector(questAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.gameBgView addSubview:_questbtn];
        [_questbtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.trailing.offset(-GCScaleFloat(16));
            make.top.offset(GCScaleFloat(9));
            make.width.height.mas_equalTo(GCScaleFloat(16));
        }];
    }
    return _questbtn;
}

- (UIButton *)endAuctionBtn {
    if (!_endAuctionBtn) {
        _endAuctionBtn = [UIButton new];
        [_endAuctionBtn roundCornerRadius:7 borderWidth:.6 borderColor:GCColorFromStringA(@"#FFFFFF", .05)];
        [_endAuctionBtn setContentEdgeInsets:UIEdgeInsetsMake(GCScaleFloat(1.5), GCScaleFloat(5), GCScaleFloat(1.5), GCScaleFloat(5))];
        [_endAuctionBtn setTitle:@"结束拍拍" forState:UIControlStateNormal];
        [_endAuctionBtn setTitleColor:GCColorFromStringA(@"#FFFFFF", .3) forState:UIControlStateNormal];
        _endAuctionBtn.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
        _endAuctionBtn.titleLabel.font = GCFont_Regular(GCScaleFloat(9));
        [_endAuctionBtn addTarget:self action:@selector(endAuctionAction:) forControlEvents:UIControlEventTouchUpInside];
        _endAuctionBtn.hidden = YES;
        [self.gameBgView addSubview:_endAuctionBtn];
        [_endAuctionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.questbtn.mas_centerY);
            make.trailing.offset(-GCScaleFloat(38));
            make.height.mas_equalTo(GCScaleFloat(14));
        }];
    }
    return _endAuctionBtn;
}

- (MWAnimationView *)animationView {
    if (!_animationView) {
        _animationView = MWAnimationView.new;
        [_animationView attachFileName:@"room_auction_finish" bundle:[GCRoomModuleService assetsBundle]];
        _animationView.loopAnimationCount = 1;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        _animationView.userInteractionEnabled = NO;
        _animationView.viewLevel = GCRoomViewLevel_StatusAnimation;
        [self.gameBgView addSubview:_animationView];

        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _animationView;
}

- (MWAnimationView *)balloonView {
    if (!_balloonView) {
        _balloonView = MWAnimationView.new;
        [_balloonView attachFileName:@"room_auction_finishBall" bundle:[GCRoomModuleService assetsBundle]];
        _balloonView.loopAnimationCount = 1;
        _balloonView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        _balloonView.userInteractionEnabled = NO;
        _balloonView.viewLevel = GCRoomViewLevel_StatusAnimation;
        [self.superview addSubview:_balloonView];

        [_balloonView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _balloonView;
}


- (UIView *)witnessBgView {
    if (!_witnessBgView) {
        _witnessBgView = [UIView new];
        [self.gameBgView insertSubview:_witnessBgView atIndex:0];
        [_witnessBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
        
        [self firstBidderInfoBtn];
        [self guestInfoBtn];
    }
    return _witnessBgView;
}

- (UIButton *)firstBidderInfoBtn {
    if (!_firstBidderInfoBtn) {
        _firstBidderInfoBtn = [UIButton new];
        [_firstBidderInfoBtn addTarget:self action:@selector(showFirstBidderInfo:) forControlEvents:UIControlEventTouchUpInside];
        [self.witnessBgView addSubview:_firstBidderInfoBtn];
        [_firstBidderInfoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(87));
            make.left.offset(GCScaleFloat(29));
            make.height.width.mas_equalTo(GCScaleFloat(100));
        }];
    }
    return _firstBidderInfoBtn;
}

- (UIButton *)guestInfoBtn {
    if (!_guestInfoBtn) {
        _guestInfoBtn = [UIButton new];
        [_guestInfoBtn addTarget:self action:@selector(showGuestInfo:) forControlEvents:UIControlEventTouchUpInside];
        [self.witnessBgView addSubview:_guestInfoBtn];
        [_guestInfoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(GCScaleFloat(87));
            make.right.offset(-GCScaleFloat(29));
            make.height.width.mas_equalTo(GCScaleFloat(100));
        }];
    }
    return _guestInfoBtn;
}

@end
