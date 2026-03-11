//
//  GCAudioRoomMessageTableViewCell.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "QX9_GCAudioRoomMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCDisplayUserView_MY7.h>

@interface QX9_GCAudioRoomMessageTableViewCell_MY7 ()

/** 聊天气泡容器 */
@property (strong, nonatomic) UIImageView          *bubbleView;

/** 聊天气泡Json动画 */
@property (nonatomic, strong) MWAnimationView      *animationView;

/** 用户信息 */
@property (nonatomic, strong) QX9_GCDisplayUserView_MY7    *userView;

/** 内容文本（昵称+内容+尾巴的拼接） */
@property (nonatomic, strong) YYLabel              *textLb;

@end


@implementation QX9_GCAudioRoomMessageTableViewCell_MY7

#pragma mark - 构造
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {

        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = UIColor.clearColor;
        [self.contentView addSubview:self.bubbleView];
        
        //文本
        _textLb = YYLabel.new;
        _textLb.numberOfLines = 0;
        _textLb.font = GCMessageStyle.room_font;
        _textLb.textColor = GCColor_Yellow;
        _textLb.lineBreakMode = NSLineBreakByWordWrapping;
        [_textLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [self.contentView addSubview:_textLb];
    }
    return self;
}


#pragma mark - Getter
/// 气泡容器
- (UIImageView *)bubbleView {
    if (!_bubbleView) {
        _bubbleView = UIImageView.new;
        _bubbleView.userInteractionEnabled = YES;
        // boxView添加单击手势
        [_bubbleView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBubbleAction:)]];
//        self.bubbleView.backgroundColor = [[UIColor colorWithHexString:@"#211E24"] colorWithAlphaComponent:0.3];
//        [self.bubbleView roundCornerRadius:10 borderWidth:0 borderColor:nil];
    }
    return _bubbleView;
}

/// 气泡json
- (MWAnimationView *)animationView {
    if (!_animationView) {
        _animationView = MWAnimationView.new;
        _animationView.loopAnimationCount = -1;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        [self.bubbleView addSubview:_animationView];
        // 设置layout
        MWLottieLayout *layout = MWLottieLayout.new;
        layout.scale = 1/3.0;
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionLeftTop) offset:(CGPointZero)] forLayer:@"左上角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionLeftBottom) offset:(CGPointZero)] forLayer:@"左下角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionRightTop) offset:(CGPointZero)] forLayer:@"右上角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionRightBottom) offset:(CGPointZero)] forLayer:@"右下角"];
        _animationView.layout = layout;
        [self.bubbleView addSubview:_animationView];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _animationView;
}

/// 用户信息
- (QX9_GCDisplayUserView_MY7 *)userView {
    if (!_userView) {
        _userView = QX9_GCDisplayUserView_MY7.new;
        [self.contentView addSubview:_userView];
    }
    return _userView;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    self.data = data;
    
    // 更新气泡
    [self updateBubble];

    // 展示用户信息
    if (data.style.room_showUserInfo) {
        // 用户信息
        self.userView.hidden = NO;
        if (data.conversationType == GCConversationTypePlayAudioRoom) {
            [self.userView attachPlayAudioRoomUserMsg:data];
        } else {
            [self.userView attachFamilyAudioRoomUserMsg:data];
        }
        [self.userView mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.leading.equalTo(self.textLb);
            make.width.offset(data.style.roomUser_W);
            make.top.offset(11);
            make.height.offset(18);
        }];
    } else {
        _userView.hidden = YES;
    }
    
    // 内容文本
    [self updateAttribute];
    [self.textLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.leading.offset(20);
        make.centerY.offset(0);
        make.height.offset(data.style.content_H);
        make.width.offset(data.style.content_W);
    }];
    
    // 富文本点击
    GCRoomMessageContent *content = data.content;
    if ([content isKindOfClass:GCRoomMessageContent.class]) {
        __weak typeof(self) weakSelf = self;
        content.tapAction = ^(GCRoomMessageAttributeType type) {
            if ([weakSelf.delegate respondsToSelector:@selector(messageCell:attributeActionWithType:)]) {
                [weakSelf.delegate messageCell:weakSelf attributeActionWithType:type];
            }
        };
    } else if ([content isKindOfClass:GCGiftMessageContent.class]) {
        GCGiftMessageContent *giftContent = (GCGiftMessageContent *)content;
        __weak typeof(self) weakSelf = self;
        giftContent.didSelectedUser = ^(int64_t userId) {
            if ([weakSelf.delegate respondsToSelector:@selector(messageCell:attributeActionWithType:)]) {
                [weakSelf.delegate messageCell:weakSelf showUserInfo:userId];
            }
        };
    }
    
    // KVO
    [self addKVO];
}


#pragma mark - KVO
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, displayRoomContent) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateAttribute];
    }];
}


#pragma mark - 更新UI
/// 更新富文本
- (void)updateAttribute {
    self.textLb.attributedText = self.data.displayRoomContent;
//    self.textLb.preferredMaxLayoutWidth = self.data.style.content_W;
}

/// 更新气泡
- (void)updateBubble {
    
    switch (self.data.contentType) {
        case GCSystemContentType_Room_SystemTip:
            self.bubbleView.image = nil;
            break;
            
        default: {
            static UIImage *image;
            if (!image) {
                image = [GCRoomModuleService imageNamed:@"room_bubble"];
                image = [image resizableImageWithCapInsets:UIEdgeInsetsMake(25, 40, 24, 39) resizingMode:UIImageResizingModeStretch];
            }
            self.bubbleView.image = image;
        }
            break;
    }
    
//    if (self.data.contentType == GCSystemContentType_Room_SystemTip) {
//        // 官方消息不展示气泡
//        self.bubbleView.image = nil;
//    } else {
//        static UIImage *image;
//        if (!image) {
//            image = [GCRoomModuleService imageNamed:@"room_bubble"];
//            image = [image resizableImageWithCapInsets:UIEdgeInsetsMake(25, 40, 24, 39) resizingMode:UIImageResizingModeStretch];
//        }
//        self.bubbleView.image = image;
//
//        // 消息Json气泡，本期不做
//    //    BOOL hasBubbleDress = NO;
//    //    if (hasBubbleDress) {
//    //        UIImage *image = [GCRoomModuleService imageNamed:@"room_bubble_background"];
//    //        self.bubbleView.image = [image resizableImageWithCapInsets:UIEdgeInsetsMake(20, 28, 19, 27) resizingMode:UIImageResizingModeStretch];
//    //        self.animationView.hidden = NO;
//    //        [self.animationView attachFileName:@"bubble" bundle:GCRoomModuleService.assetsBundle];
//    //        [self.animationView playWithCompletion:nil];
//    //    } else {
//    //        UIImage *image = [GCRoomModuleService imageNamed:@"room_bubble"];
//    //        self.bubbleView.image = [image resizableImageWithCapInsets:UIEdgeInsetsMake(25, 40, 24, 39) resizingMode:UIImageResizingModeStretch];
//    //        [_animationView stop];
//    //        _animationView.hidden = YES;
//    //    }
//    }
    [self.bubbleView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.offset(0);
        make.bottom.offset(0);
        make.width.offset(self.data.style.box_W);
    }];
}


#pragma mark - 事件
/// 点击气泡
- (void)tapBubbleAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(didSelectedBubbleViewOnMessageCell:)]) {
        [self.delegate didSelectedBubbleViewOnMessageCell:self];
    }
}

/// YYLabel富文本会拦截点击事件，在touchesEnded方法中将事件转发给气泡点击
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (![self.delegate respondsToSelector:@selector(didSelectedBubbleViewOnMessageCell:)]) return;
    UITouch *touch = touches.anyObject;
    CGPoint point = [touch locationInView:self];
    CGPoint convertPoint = [self convertPoint:point toView:self.bubbleView];
    if (![self.bubbleView pointInside:convertPoint withEvent:event]) return;
    [self.delegate didSelectedBubbleViewOnMessageCell:self];
}



@end
