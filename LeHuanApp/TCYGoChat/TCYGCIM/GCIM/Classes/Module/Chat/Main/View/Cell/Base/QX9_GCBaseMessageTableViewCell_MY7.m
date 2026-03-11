//
//  GCBaseMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCBaseMessageTableViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCUserAvatarView.h>
#import <GCPublic/QX9_GCUserSignView_MY7.h>
#import <GCPublic/MWDataSync+Extension.h>

#import "QX9_GCMessageStatusView_MY7.h"
#import "QX9_GCMessageBottomView_MY7.h"

@interface QX9_GCBaseMessageTableViewCell_MY7 () <GCMessageStatusViewDelegate>

/** 消息状态 */
@property (nonatomic, strong) QX9_GCMessageStatusView_MY7  *statusView;

/** 消息底部视图（积分） */
@property (nonatomic, strong) QX9_GCMessageBottomView_MY7  *bottomView;

/** 呼吸效果 */
@property (nonatomic, strong) UIView *breathView;

/** 等级装扮 */
@property (nonatomic, strong) QX9_GCUserSignView_MY7 *signView;

@end


@implementation QX9_GCBaseMessageTableViewCell_MY7

#pragma mark - 构造
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubViews];
    }
    return self;
}


#pragma mark - Getter
/// 气泡小图片
- (UIImageView *)bubbleIconView {
    if (!_bubbleIconView) {
        _bubbleIconView = [UIImageView new];
        _bubbleIconView.contentMode = UIViewContentModeScaleAspectFit;
        _bubbleIconView.clipsToBounds = YES;
        [self.contentView addSubview:_bubbleIconView];
    }
    return _bubbleIconView;
}

/// 消息状态
- (QX9_GCMessageStatusView_MY7 *)statusView {
    if (!_statusView) {
        _statusView = QX9_GCMessageStatusView_MY7.new;
        _statusView.delegate = self;
        [self.contentView addSubview:_statusView];
    }
    return _statusView;
}

/// 底部视图
- (QX9_GCMessageBottomView_MY7 *)bottomView {
    if (!_bottomView) {
        _bottomView = QX9_GCMessageBottomView_MY7.new;
        [self.contentView addSubview:_bottomView];
    }
    return _bottomView;
}

/// 构造气泡背景图片
- (UIImage *)boxImageWithColor:(UIColor *)color isSender:(BOOL)isSender {
    UIImage *image = [UIImage mwui_imageWithColor:color size:CGSizeMake(46, 46) cornerRadius:isSender ? @[@8,@8,@8,@0] : @[@0,@8,@8,@8]];
    return [image resizableImageWithCapInsets:UIEdgeInsetsMake(18, 18, 18, 18)];
}

/// 气泡背景图片-我
- (UIImage *)boxViewImageMe {
    static UIImage *_boxMeImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _boxMeImg = [self boxImageWithColor:GCColorFromString(@"#F989A4") isSender:YES];
    });
    return _boxMeImg;
}

/// 气泡背景图片-他
- (UIImage *)boxViewImageIt {
    static UIImage *_boxItImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _boxItImg = [self boxImageWithColor:UIColor.whiteColor isSender:NO];
    });
    return _boxItImg;
}

/// 呼吸效果背景
- (UIView *)breathView {
    if (!_breathView) {
        _breathView = [UIView new];
        [self.contentView insertSubview:_breathView atIndex:0];
        [_breathView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.equalTo(self.boxView);
            make.width.mas_equalTo(Screen_W);
        }];
    }
    return _breathView;
}

/// 昵称
- (UILabel *)nickNameLab {
    if (!_nickNameLab) {
        _nickNameLab = [UILabel new];
        _nickNameLab.font = GCFont_Regular(11);
        _nickNameLab.textColor = [UIColor whiteColor];
        [self.contentView addSubview:_nickNameLab];
    }
    return _nickNameLab;
}

/// 装扮
- (QX9_GCUserSignView_MY7 *)signView {
    if (!_signView) {
        _signView = [QX9_GCUserSignView_MY7 new];
        [self.contentView addSubview:_signView];
    }
    return _signView;
}


#pragma mark - UI
/// 配置UI
- (void)configSubViews {
    
    // 头像
    _avaterView = [[GCUserAvatarView alloc] initWithFrame:CGRectZero];
    [_avaterView roundCornerRadius:18 borderWidth:0 borderColor:nil];
    [self.contentView addSubview:_avaterView];
    
    // 头像添加单击手势
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarTapAction:)];
    [_avaterView addGestureRecognizer:avatarTap];
    
    // boxView添加长按手势
    UILongPressGestureRecognizer *avatarLongPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(avatarLongPressAction:)];
    [avatarLongPress setMinimumPressDuration:0.4f];
    [_avaterView addGestureRecognizer:avatarLongPress];

    
    // 容器
    _boxView = [UIImageView new];
    _boxView.userInteractionEnabled = YES;
    [self.contentView addSubview:_boxView];
    
    // boxView添加单击手势
    self.boxTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
    [_boxView addGestureRecognizer:self.boxTap];
    
    // boxView添加长按手势
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
    [longPress setMinimumPressDuration:0.4f];
    [_boxView addGestureRecognizer:longPress];
}

/// 显示呼吸效果
- (void)showBreathe {

    self.chatVm.indexMsg = nil;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{

        UIColor *nowC = self.contentView.backgroundColor;
        self.breathView.hidden = NO;
        self.breathView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.5];
        [UIView animateWithDuration:2.0 animations:^{
            self.breathView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.5];
            [UIView animateWithDuration:2.0 animations:^{
                self.breathView.backgroundColor = nowC;
//                self.breathView.hidden = YES;
            }];
        }];
    });
}

/// 气泡背景配置
- (void)configBubble {
    switch (self.data.msgType) {
            // 文本、语音消息，添加气泡背景
        case GCMessageType_Text:
        case GCMessageType_At:
        case GCMessageType_Voice:
        case GCMessageType_Reply:
        case GCMessageType_QuestionAnswer:
        case GCMessageType_System1000:
        case GCMessageType_Assistant: {
            self.boxView.image = self.data.isSender ? self.boxViewImageMe : self.boxViewImageIt;
        }
            break;
            
            // 礼物
        case GCMessageType_Gift: {
            if (self.data.conversationType == GCConversationTypeGroupChat) {
                self.boxView.image = self.data.isSender ? self.boxViewImageMe : self.boxViewImageIt;
            } else {
                //self.boxView.image = UIImage.new;
                self.boxView.image = self.data.isSender ? self.boxViewImageMe : self.boxViewImageIt;
            }
        }
            break;
            
            // 空投消息，固定渐变色背景
        case GCMessageType_AirDrop: {
            self.boxView.image = [GCIMModuleService imageNamed:@"im_chat_messageBubble_airDrop"];
        }
            break;
            
            // 音视频邀请消息，渐变色背景
        case GCMessageType_RtcInvite: {
            self.boxView.image = [GCIMModuleService imageNamed:self.data.isSender ? @"im_chat_message_rtcInvite_bg_sender" : @"im_chat_message_rtcInvite_bg_receiver"];

//            UIImageView *backgroundImgView = UIImageView.new;
//            UIImage *image = [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"#FFEEEC"], [UIColor colorWithHexString:@"#FFDBF7"]] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(198, 115) cornerRadiusArray:nil];
//            backgroundImgView.image = image;
//            [self.boxView addSubview:backgroundImgView];
        }
            break;
            
            // 家族邀请、家族语聊房邀请、赠送贵族、动态私信消息，固定白色背景
        case GCMessageType_FamilyInvite:
        case GCMessageType_InviteFriendJoinRoom:
        case GCMessageType_PresentNobel:
        case GCMessageType_Moment: {
            self.boxView.image = [self boxImageWithColor:UIColor.whiteColor isSender:self.data.isSender];
        }
            break;
            
            // 娱乐语聊房邀请
        case GCMessageType_InviteFriendJoinPlayRoom: {
            GCAudioRoomInviteMessageContent *content = self.data.content;
            
            NSString *bgImgName = self.data.isSender ? (content.mode == GCRoomModeAuction ? @"im_chat_message_auctionInvite_bg_r" : @"im_chat_message_matchMakingInvite_bg_r") : (content.mode == GCRoomModeAuction ? @"im_chat_message_auctionInvite_bg_l" : @"im_chat_message_matchMakingInvite_bg_l");
            self.boxView.image = [GCIMModuleService imageNamed:bgImgName];
        }
            break;

            // 其他消息，背景透明
        default: {
            self.boxView.image = UIImage.new;
        }
            break;
    }
}


#pragma mark - 长按手势
- (void)longPressAction:(UILongPressGestureRecognizer *)longPress {
    if ([self.delegate respondsToSelector:@selector(messageCell:longPressGestureActionOnBoxView:)]) {
        [self.delegate messageCell:self longPressGestureActionOnBoxView:longPress];
    }
}


#pragma mark - 单击cell
- (void)tapAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(didSelectedBoxViewOnMessageCell:)]) {
        [self.delegate didSelectedBoxViewOnMessageCell:self];
    }
}


#pragma mark - 点击头像
- (void)avatarTapAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(didSelectedAvatarImgViewOnMessageCell:)]) {
        [self.delegate didSelectedAvatarImgViewOnMessageCell:self];
    }
}

#pragma mark-长按头像

- (void)avatarLongPressAction:(UILongPressGestureRecognizer *)longPress {
    if (longPress.state == UIGestureRecognizerStateBegan) {
        if ([self.delegate respondsToSelector:@selector(longpressAvatarImgViewOnMessageCell:)]) {
            [self.delegate longpressAvatarImgViewOnMessageCell:self];
        }
    }
}

#pragma mark - MWDataSync监听
/// 监听user变化
- (void)addUserChangeObserver:(GCUserModel *)user {
    WeakSelf(self);
    [MWDataSync removeObserver:self event:nil];
    [MWDataSync addObserver:self object:user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (object.userId == weakself.data.sender.userId) {
                weakself.avaterView.avatar = [object.avatar gc_imageUrlWithQuality:20];
                if (weakself.data.conversationType == GCConversationTypeGroupChat) {
                    weakself.nickNameLab.text = object.disPlayName;
                    weakself.nickNameLab.textColor = object.getRedNameRights ? GCColor_Red : [UIColor whiteColor];

                    weakself.signView.hidden = NO;
                    [weakself.signView attachData:object];
                } else {
                    weakself.signView.hidden = YES;
                }
            }
        });
    }];
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    // 计算高度
    CGFloat space = GCMessageStyle.cell_space_H;
    CGFloat top = data.showCellTime ? (GCMessageStyle.cell_space_H + GCMessageStyle.time_H) : 0;
    top += data.style.nickName_H;
    space += top;
    CGFloat box_H = data.style.cell_H - space;
    if (data.style.showBottom) box_H -= 16;
    
//    GCUserModel *user = data.isSender ? MWCache.user : self.chatVm.conversation.user;
    self.avaterView.avatar = [data.sender.avatar gc_imageUrlWithQuality:20];
    if (data.conversationType == GCConversationTypeGroupChat) {
        self.nickNameLab.text = data.sender.disPlayName;
        self.nickNameLab.textColor = data.sender.getRedNameRights ? GCColor_Red : [UIColor whiteColor];
        self.signView.hidden = NO;
        [self.signView attachData:data.sender];
    } else {
        self.signView.hidden = YES;
    }
    [self addUserChangeObserver:data.sender];
    
    [self.statusView attachData:data];
    [self.bottomView attachData:data];
    
    // 气泡配置
    [self configBubble];
    // 更新布局
    CGFloat avaterOffset = (-data.style.nickName_H);

    if (data.isSender) {
        [self.boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.avaterView.mas_left).offset(-8);
            if (data.style.box_W > 0) {
                make.width.offset(data.style.box_W);
            } else {
                make.width.lessThanOrEqualTo(@(UIScreen.mainScreen.bounds.size.width - 128));
            }
            make.height.offset(box_H);
            make.top.offset(top);
        }];
        
        [self.avaterView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.contentView.mas_right).offset(-10);
            make.top.equalTo(self.boxView).offset(avaterOffset); //装扮外围避免切割
            make.width.height.offset(36);
        }];
        
        [self.nickNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.avaterView.mas_left).offset(-8);
            make.top.equalTo(self.avaterView.mas_top);
            make.height.mas_equalTo(22);
        }];
        
        [self.signView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.nickNameLab.mas_left).offset(-5);
            make.centerY.equalTo(self.nickNameLab);
        }];
        
        [self.statusView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.boxView.mas_left).offset(-0);
            make.centerY.equalTo(self.boxView.mas_centerY);
            make.height.equalTo(@(30));
        }];
        
        [self.bottomView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.boxView);
            make.top.equalTo(self.boxView.mas_bottom).offset(1);
            make.height.offset(16);
        }];
        
    } else {
        
        [self.boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avaterView.mas_right).offset(8);
            if (data.style.box_W > 0) {
                make.width.offset(data.style.box_W);
            } else {
                make.width.lessThanOrEqualTo(@(UIScreen.mainScreen.bounds.size.width - 128));
            }
            make.height.offset(box_H);
            make.top.offset(top);
        }];
        
        [self.avaterView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.contentView.mas_left).offset(10);
            make.top.equalTo(self.boxView).offset(avaterOffset);
            make.width.height.offset(36);
        }];
        
        [self.nickNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avaterView.mas_right).offset(8);
            make.top.equalTo(self.avaterView.mas_top);
            make.height.mas_equalTo(22);
        }];

        [self.signView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLab.mas_right).offset(5);
            make.centerY.equalTo(self.nickNameLab);
        }];

        [self.statusView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.boxView.mas_right).offset(0);
            make.centerY.equalTo(self.boxView.mas_centerY);
            make.height.equalTo(@(30));
        }];
        
        [self.bottomView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.boxView);
            make.top.equalTo(self.boxView.mas_bottom).offset(1);
            make.height.offset(16);
        }];
    }
    
    if (self.chatVm.indexMsg.msgId == self.data.msgId) {
        [self showBreathe];
    }
}


#pragma mark - TKMessageStatusViewDelegate so消息
- (void)didSelectedFailedBtn {
    if ([self.delegate respondsToSelector:@selector(resendMsgOnMessageCell:)]) {
        [self.delegate resendMsgOnMessageCell:self];
    }
}



@end
