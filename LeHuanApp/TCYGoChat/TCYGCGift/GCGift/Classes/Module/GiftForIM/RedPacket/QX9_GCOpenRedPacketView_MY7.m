//
//  GCOpenRedPacketView.m
//  GCIM
//
//  Created by xqh on 2022/1/30.
//
// 消息-会话-打开红包界面


#import "QX9_GCOpenRedPacketView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCRedPacket_MY7.h"
#import "QX9_GCRedPacketReceiveInfoView_MY7.h"
#import <YYCategories/UIGestureRecognizer+YYAdd.h>

@interface QX9_GCOpenRedPacketView_MY7 ()<CAAnimationDelegate,UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIView *containView;
///顶部浅红色背景
@property (nonatomic, strong) UIImageView *topCoverView;
///头像
@property (nonatomic, strong) UIImageView *avatarImgV;
///昵称
@property (nonatomic, strong) UILabel *nameLab;
///红包标题/状态
@property (nonatomic, strong) UILabel *titleLab;
///打开按钮
@property (nonatomic, strong) UIButton *openBtn;
///关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
///金币数视图
@property (nonatomic, strong) UIView *goldView;
///金币数
@property (nonatomic, strong) UILabel *goldLab;
///底部提示
@property (nonatomic, strong) UIButton *bottomTipsBtn;

///查看大家手气
@property (nonatomic, strong) UIButton *lookInfoBtn;

@property (nonatomic, assign) GCRedPacketType packetType;
///是否从未领取到领取
@property (nonatomic, assign) BOOL firstReceive;

@property (nonatomic, copy) void(^viewActionBlock)(QX9_GCOpenRedPacketView_MY7 *view,GCOpenRedPacketViewActionType type);

@end

@implementation QX9_GCOpenRedPacketView_MY7

- (instancetype)initWithFrame:(CGRect)frame viewType:(GCOpenRedPacketViewType)type redpacketType:(GCRedPacketType)packetType
{
    self = [super initWithFrame:frame];
    if (self) {
        _viewType = type;
        _packetType = packetType;
        [self configSubviewsWithViewType:type];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hide)];
        tap.delegate = self;
        [self addGestureRecognizer:tap];

    }
    return self;
}

- (void)configSubviewsWithViewType:(GCOpenRedPacketViewType)viewType {

    [self closeBtn];
    
    [self.topCoverView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.offset((viewType == GCOpenRedPacketViewType_Open  ? 0 : -63));
        make.height.mas_equalTo(531/2.0);
    }];
    
    switch (viewType) {
        case GCOpenRedPacketViewType_Open:
            [self openBtn];
            break;
        case GCOpenRedPacketViewType_Expired:
            self.titleLab.text = @"红包已过期";
            break;
        case GCOpenRedPacketViewType_Wait:
            [self goldView];
            [self.bottomTipsBtn setTitle:@"等待对方领取" forState:UIControlStateNormal];
            break;
        case GCOpenRedPacketViewType_BeRecived:
            [self goldView];
            [self.bottomTipsBtn setTitle:@"对方已领取你的红包" forState:UIControlStateNormal];
            break;
        case GCOpenRedPacketViewType_Recived:
            if (self.packetType == GCRedPacketType_Family) {
                if (self.firstReceive) {
                    [self goldView];
                    [self.bottomTipsBtn setTitle:@"已存入账户，可以直接使用" forState:UIControlStateNormal];
                    [self.bottomTipsBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.bottom.offset(-57);
                        make.left.offset(10);
                        make.right.offset(-10);
                        make.height.mas_equalTo(22);
                    }];
                } else {
                    if (_goldView) {
                        _goldView.hidden = YES;
                    }
                    self.titleLab.text = @"你已领过该红包了";
                }
            } else {
                [self goldView];
                [self.bottomTipsBtn setTitle:@"已存入账户" forState:UIControlStateNormal];
            }
            break;
        case GCOpenRedPacketViewType_Over:
            self.titleLab.text = @"下手太慢，红包已被抢光";
            break;
        default:
            break;
    }
    
    if (self.packetType == GCRedPacketType_Family) {
        if (viewType != GCOpenRedPacketViewType_Open) {
            self.lookInfoBtn.hidden = NO;
        }
    }
    
}

- (void)setViewType:(GCOpenRedPacketViewType)viewType {
    if (_viewType == viewType) {
        return;
    }
    //只能从初始状态 - 终态
    if (_viewType == GCOpenRedPacketViewType_Recived ||
        _viewType == GCOpenRedPacketViewType_BeRecived ||
        _viewType == GCOpenRedPacketViewType_Expired ||
        _viewType == GCOpenRedPacketViewType_Over) {
        return;
    }
    if (_viewType == GCOpenRedPacketViewType_Open && viewType == GCOpenRedPacketViewType_Recived) {
        self.openBtn.hidden = YES;
        self.firstReceive = YES;
        [self goldView];
        [self configSubviewsWithViewType:viewType];
    }
    if (_viewType == GCOpenRedPacketViewType_Open && (viewType == GCOpenRedPacketViewType_Expired || viewType == GCOpenRedPacketViewType_Over)) {
        self.openBtn.hidden = YES;
        [self configSubviewsWithViewType:viewType];
    }
    
    _viewType = viewType;
}

#pragma mark - 按钮事件
///查看大家手气
- (void)lookInfoBtnAction:(UIButton *)sender {
    [self hide];
    [QX9_GCRedPacketReceiveInfoView_MY7 showPacketInfoView:self.packetInfo inView:self.superview];
}

- (void)openAction:(UIButton *)sender {
    if (self.viewActionBlock) {
        self.viewActionBlock(self,GCOpenRedPacketViewActionType_Open);
    }
}

- (void)closeAction:(UIButton *)sender {
    [self hide];
}

- (void)pushToSender:(UITapGestureRecognizer *)tap {
    return;
    [self.viewController.navigationController pushViewController:[GCMineModuleService getUserInfoViewController:self.packetInfo.redPacket.sender.userId withFromType:GCUserDetailFromTypeNone] animated:YES];
}

#pragma mark - 按钮动画

//MARK: openBtn 按钮动画
- (CAKeyframeAnimation *)confirmViewRotateInfo {
    CAKeyframeAnimation *theAnimation = [CAKeyframeAnimation animation];
    
    theAnimation.values = [NSArray arrayWithObjects:
                           [NSValue valueWithCATransform3D:CATransform3DMakeRotation(0, 0, 0.5, 0)],
                           [NSValue valueWithCATransform3D:CATransform3DMakeRotation(3.13, 0, 0.5, 0)],
                           [NSValue valueWithCATransform3D:CATransform3DMakeRotation(6.28, 0, 0.5, 0)],
                           nil];
    
    theAnimation.cumulative = YES;
    theAnimation.duration = 1.2;
    theAnimation.repeatCount = 3;
    theAnimation.removedOnCompletion = YES;
    theAnimation.fillMode = kCAFillModeForwards;
    theAnimation.delegate = self;
    
    return theAnimation;
}

#pragma mark -
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    if ([touch.view isEqual:self.containView] || [self.containView.subviews containsObject:touch.view]) {
        return NO;
    }
    return YES;
}

#pragma mark -

- (void)hide {
    if (self.openViewHide) {
        self.openViewHide();
    }
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
//        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

+ (GCOpenRedPacketViewType)viewTypeWithRedPacketStatus:(GCRedPacketStatus)status redPacketType:(GCRedPacketType)packetType sendId:(int64_t)sendId reciveCoin:(int64_t)coin {
    GCOpenRedPacketViewType type = GCOpenRedPacketViewType_Open;
    switch (status) {
        case GCRedPacketStatus_Normal: {
            if (packetType == GCRedPacketType_Single) {
                if (MWCache.user.userId == sendId) {
                    type = GCOpenRedPacketViewType_Wait;
                } else {
                    type = GCOpenRedPacketViewType_Open;
                }
            } else {
                if (coin > 0) {
                    type = GCOpenRedPacketViewType_Recived;
                } else {
                    type = GCOpenRedPacketViewType_Open;
                }
            }
        }
            break;
        case GCRedPacketStatus_Done: {
            //还需判断单聊、群聊
            if (packetType == GCRedPacketType_Single) {
                if (MWCache.user.userId == sendId) {
                    type = GCOpenRedPacketViewType_BeRecived;
                } else {
                    type = GCOpenRedPacketViewType_Recived;
                }
            } else {
                type = GCOpenRedPacketViewType_Over;
            }
        }
            break;
        case GCRedPacketStatus_Expired: {
            type = GCOpenRedPacketViewType_Expired;
        }
            break;
            
        case GCRedPacketStatus_Recived: {
            type = GCOpenRedPacketViewType_Recived;
        }
            break;
        default:
            break;
    }
    return type;
}

+ (void)showWithRedPacket:(GCRedPacketInfo *)redPacket inView:(nonnull UIView *)view actionComplete:(nonnull void (^)(QX9_GCOpenRedPacketView_MY7 * _Nonnull, GCOpenRedPacketViewActionType))complete closeHandle:(void(^)(void))closeHandle {
    
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    
    QX9_GCRedPacket_MY7 *packet = redPacket.redPacket;
    if (redPacket.receivedCoinNum) packet.status = GCRedPacketStatus_Recived;

    GCOpenRedPacketViewType type = [QX9_GCOpenRedPacketView_MY7 viewTypeWithRedPacketStatus:packet.status redPacketType:packet.type sendId:packet.sender.userId reciveCoin:redPacket.receivedCoinNum];

    QX9_GCOpenRedPacketView_MY7 *openView = [[QX9_GCOpenRedPacketView_MY7 alloc] initWithFrame:view.bounds viewType:type redpacketType:packet.type];
    openView.tag = GCChatViewLevel_OpenRedPacket;
    openView.openViewHide = closeHandle;
    [openView.avatarImgV sd_setImageWithURL:[NSURL URLWithString:[packet.sender.avatar gc_imageUrlWithQuality:20]]];
    openView.nameLab.text = packet.sender.disPlayName;
    if (packet.type == GCRedPacketType_Single) {
        openView.goldLab.text = [NSString stringWithFormat:@"%lld",packet.totalCoinNum/100];
        if (packet.status != GCRedPacketStatus_Expired) {
            openView.titleLab.text = packet.attach;
        }
    } else {
        if (packet.status == GCRedPacketStatus_Normal) {
            openView.titleLab.text = packet.attach;
        }
        openView.goldLab.text = [NSString stringWithFormat:@"%lld",redPacket.receivedCoinNum/100];
    }
    openView.packetInfo = redPacket;
    [view addSubview:openView];
    [view bringSubviewToFront:openView];

    if (complete) {
        openView.viewActionBlock = complete;
    }
    

    openView.containView.alpha = 0;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        openView.containView.alpha = 1.0;
    } completion:^(BOOL finished) {
    }];
}


#pragma mark - lazy

- (void)setGoldNum:(int64_t)goldNum {
    self.goldLab.text = [NSString stringWithFormat:@"%lld",goldNum/100];
}

- (UIView *)containView {
    if (!_containView) {
        _containView = [[UIView alloc] init];
        _containView.backgroundColor = GCColorFromString(@"#DF3932");
        [_containView roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self addSubview:_containView];
        
        [_containView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self);
            make.width.mas_equalTo(241);
            make.height.mas_equalTo(350);
        }];
    }
    return _containView;
}

- (UIImageView *)topCoverView {
    if (!_topCoverView) {
        _topCoverView = [UIImageView new];//底部22阴影
        _topCoverView.image = [GCIMModuleService imageNamed:@"im_chat_redpacket_open_top"];
        [self.containView insertSubview:_topCoverView atIndex:0];
    }
    return _topCoverView;
}

- (UIImageView *)avatarImgV {
    if (!_avatarImgV) {
        _avatarImgV = [UIImageView new];
        _avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
        [_avatarImgV roundCornerRadius:23 borderWidth:0 borderColor:nil];
        _avatarImgV.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pushToSender:)];
        [_avatarImgV addGestureRecognizer:tap];
        [self.containView addSubview:_avatarImgV];
        [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(34);
            make.centerX.offset(0);
            make.width.height.mas_equalTo(46);
        }];
    }
    return _avatarImgV;
}

- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.font = GCFont_Regular(12);
        _nameLab.textColor = UIColor.whiteColor;
        _nameLab.textAlignment = NSTextAlignmentCenter;
        [self.containView addSubview:_nameLab];
        [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.avatarImgV.mas_bottom).offset(8);
            make.left.offset(10);
            make.right.offset(-10);
            make.height.mas_equalTo(16);
        }];
    }
    return _nameLab;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [UILabel new];
        _titleLab.textColor = GCColorFromString(@"#FFDF6F");
        _titleLab.font = GCFont_Regular(18);
        _titleLab.numberOfLines = 2;
        _titleLab.textAlignment = NSTextAlignmentCenter;
        [self.containView addSubview:_titleLab];
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nameLab.mas_bottom).offset(17);
            make.left.offset(10);
            make.right.offset(-10);
        }];
    }
    return _titleLab;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCModuleService imageNamed:@"icon_x_white"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.containView addSubview:_closeBtn];
        [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.right.offset(0);
            make.height.width.mas_equalTo(44);
        }];
    }
    return _closeBtn;
}

- (UIButton *)openBtn {
    if (!_openBtn) {
        _openBtn = [UIButton new];//80width h 阴影8
        [_openBtn setImage:[GCIMModuleService imageNamed:@"im_chat_redpacket_open"] forState:UIControlStateNormal];
        [_openBtn addTarget:self action:@selector(openAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.containView addSubview:_openBtn];
        [_openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-73);
            make.centerX.offset(0);
            make.width.height.mas_equalTo(80);
        }];
    }
    return _openBtn;
}

- (UIView *)goldView {
    if (!_goldView) {
        _goldView = UIView.new;
        [self.containView addSubview:_goldView];
        [_goldView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.offset(-100);
        }];
        
        [_goldView addSubview:self.goldLab];
        
        UIImageView *icon = [UIImageView new];
        icon.image = [GCIMModuleService imageNamed:@"im_chat_redpacket_gold_heart"];
        [_goldView addSubview:icon];
        
        [_goldLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.right.offset(0);
        }];
        
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(_goldLab.mas_left).offset(-6);
            make.bottom.offset(-9);
            make.left.offset(0);
            make.width.height.mas_equalTo(16);
        }];
    }
    return _goldView;
}

- (UILabel *)goldLab {
    if (!_goldLab) {
        _goldLab = [UILabel new];
        _goldLab.font = GCFont_GilroyBold(40);
        _goldLab.textColor = UIColor.whiteColor;
    }
    return _goldLab;
}

- (UIButton *)bottomTipsBtn {
    if (!_bottomTipsBtn) {
        _bottomTipsBtn = [UIButton new];
        [_bottomTipsBtn setTitleColor:[UIColor.whiteColor colorWithAlphaComponent:.5] forState:UIControlStateNormal];
        _bottomTipsBtn.titleLabel.font = GCFont_Regular(12);
        [self.containView addSubview:_bottomTipsBtn];
        [_bottomTipsBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-27);
            make.left.offset(10);
            make.right.offset(-10);
            make.height.mas_equalTo(22);
        }];
    }
    return _bottomTipsBtn;
}

- (UIButton *)lookInfoBtn {
    if (!_lookInfoBtn) {
        _lookInfoBtn = [UIButton new];
        [_lookInfoBtn setTitle:@"查看大家手气" forState:UIControlStateNormal];
        _lookInfoBtn.alpha = 0.5;
        _lookInfoBtn.titleLabel.font = GCFont_Regular(12);
        _lookInfoBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [_lookInfoBtn setImage:[GCModuleService imageNamed:@"icon_arrow_right_gray_12"] forState:UIControlStateNormal];
        [_lookInfoBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_lookInfoBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_lookInfoBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 85, 0, 0)];
        [_lookInfoBtn addTarget:self action:@selector(lookInfoBtnAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.containView addSubview:_lookInfoBtn];
        [_lookInfoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-27);
            make.centerX.offset(0);
            make.width.mas_greaterThanOrEqualTo(105);
            make.height.mas_equalTo(22);
        }];
    }
    return _lookInfoBtn;
}

@end
