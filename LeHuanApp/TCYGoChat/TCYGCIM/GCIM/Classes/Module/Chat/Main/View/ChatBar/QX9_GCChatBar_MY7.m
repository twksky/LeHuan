//
//  GCChatBar.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "QX9_GCChatBar_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTextModule.h>
#import <GCPublic/QX9_GCEmojiView_MY7.h>

#import "TCYGCIMModuleService.h"
#import "QX9_GCChatRecordView_MY7.h"
//#import "GCChatBarHeadView.h"
#import "QX9_GCChatBarMoreView_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "wishProtoView.h"
#import "GCChatWishGuideView.h"
#import "QX9_GCDataUtils_MY7.h"

@interface QX9_GCChatBar_MY7 () <GCChatBarHeadViewDelegate, QX9_GCEmojiViewDelegate_MY7,GCChatRecordViewDelegate, GCChatBarMoreViewDelegate>

/** chatbar头部 */
@property (nonatomic, strong) GCChatBarHeadView *headerView;

/** 录制语音页面 */
@property (nonatomic, strong) QX9_GCChatRecordView_MY7  *recordView;

/** 表情视图 */
@property (nonatomic, strong) QX9_GCEmojiView_MY7       *emojiView;

/** 更多视图 */
@property (nonatomic, strong) QX9_GCChatBarMoreView_MY7 *moreView;

/** 保存当前的底部内容高度 */
@property (nonatomic, assign) CGFloat      supplement_H;

/// 离开输入框当前输入的string
@property (nonatomic, copy) NSString       *inputText;

@property (nonatomic, strong) UIView *wishViewyindaoview;

@property (nonatomic, strong) UIImageView *acceptGuide;

@end


@implementation QX9_GCChatBar_MY7


#pragma mark - 生命周期
- (instancetype)init {
    if (self = [super init]) {

        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
    return self;
}

- (void)dealloc {
    GCLog(@"chat bar dealloc");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)wishredbot{
    [[[[[self.api makeParameters:@{@"targetId":@(self.chatVm.conversation.user.userId)}] makeReqOp:(GCReqOp_wish_redbot)] makeSuccessHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
            // 递归转换为可变字典，确保嵌套字典也是可变的
            NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:response.data];
            if (response.data[@"wish"] && [response.data[@"wish"] isKindOfClass:[NSDictionary class]]) {
                mutableDict[@"wish"] = [NSMutableDictionary dictionaryWithDictionary:response.data[@"wish"]];
            }
            Global_609 = mutableDict;
            // 以下是新增的 三个字段
//            SendGuide   bool      `json:"sendGuide"`   // 是否需要进行心愿引导
//            AcceptGuide bool      `json:"acceptGuide"` // 是否需要接受引导
//            Wish        WishProto json:"wish" // 是个对象
//            type WishProto struct {
//                Text string json:text // 心愿声明
//                Show       bool  json:"show" // 是否需要查看规则
//            }
            if ([Global_609[@"sendGuide"] boolValue]) {
                self.wishViewyindaoview.hidden = NO;
            }
            
            if ([Global_609[@"acceptGuide"] boolValue]) {
                
                GCUserModel *user = MWCache.user;
                if (user.gender == GCGenderTypeFemale) {
                    self.acceptGuide = [[UIImageView alloc]initWithImage:[GCIMModuleService imageNamed:@"yindao_nan"]];
                }else{
                    self.acceptGuide = [[UIImageView alloc]initWithImage:[GCIMModuleService imageNamed:@"yindao_nv"]];
                }
                self.acceptGuide.frame = CGRectMake(0, 0, Screen_W, Screen_H);
                self.acceptGuide.userInteractionEnabled = YES;
                [GoChat.currentVc.view addSubview:self.acceptGuide];
                
                // 添加banner点击手势
                UITapGestureRecognizer *bannerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bannerTapped)];
                [self.acceptGuide addGestureRecognizer:bannerTap];
                
            }
            
        }else{

        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
    }] SOCKET];
}

- (void)bannerTapped {
    
    NSDictionary *ext = @{@"entranceType":@(6),@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wish_guide_finish rtcExt:ext targetId:self.chatVm.conversation.user.userId];
    
    [[[[[self.api makeParameters:@{@"pos":@(7)}] makeReqOp:(GCReqOp_wish_yindao_ok)] makeSuccessHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
    }] SOCKET];
    self.acceptGuide.hidden = YES;
    
    NSDictionary *ext2 = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_guide_end_click rtcExt:ext2 targetId:self.chatVm.conversation.user.userId];
}

#pragma mark - 配置UI
- (void)configSubViews {
    
    self.backgroundColor = GCColorFromString(@"#EEEDF0");
    self.supplement_H = SafeArea_H;
    
    // 头部容器
    _headerView = [[GCChatBarHeadView alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, headViewDef_H)) withChatViewModel:self.chatVm];
    _headerView.delegate = self;
    [self addSubview:_headerView];
    
    self.frame = CGRectMake(0, self.chatVm.chat_H - self.headerView.height - self.supplement_H, Screen_W, self.headerView.height + self.supplement_H);
    
    self.wishViewyindaoview = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.width, self.height)];
    self.wishViewyindaoview.backgroundColor = [UIColor clearColor];
    [self addSubview:self.wishViewyindaoview];
    UITapGestureRecognizer *cardTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleCardTap:)];
    [self.wishViewyindaoview addGestureRecognizer:cardTapGesture];
    self.wishViewyindaoview.userInteractionEnabled = YES;
    self.wishViewyindaoview.hidden = YES;
    
    [self wishredbot];
}

- (void)handleCardTap:(UITapGestureRecognizer *)gesture {
    //
    self.wishViewyindaoview.hidden = YES;
    //引导
    // 这里仅负责展示引导，不改变原有业务逻辑

    UIView *containerView = nil;

    // 优先取所在 view 的控制器 view
    UIResponder *responder = self.nextResponder;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            containerView = ((UIViewController *)responder).view;
            break;
        }
        responder = responder.nextResponder;
    }

    // 兜底：用 window 的根控制器 view
    if (!containerView) {
        containerView = self.window.rootViewController.view ?: self.superview;
    }

    if (!containerView) { return; }

    /// 根据当前是女方会话还是男方会话选择不同文案
    /// 这里先默认使用“女生视角”（图一），你可以根据业务替换为 GCChatWishGuideSceneMale。
    GCUserModel *user = MWCache.user;
    if (user.gender == GCGenderTypeFemale) {
        [GCChatWishGuideView showInView:containerView
                                  scene:GCChatWishGuideSceneFemale targetId:self.chatVm.conversation.user.userId];
    }else{
        [GCChatWishGuideView showInView:containerView
                                  scene:GCChatWishGuideSceneMale targetId:self.chatVm.conversation.user.userId];
    }
}

- (void)changeVoiceSwitchKeyboardBtn {
    ///语音下切换 展示输入框
    if (self.headerView.voiceSwitchKeyboardBtn.isSelected) {
        if (self.chatBarStatus == GCChatBarStatusVoice) {
            self.chatBarStatus = GCChatBarStatusNormal;
        }
        self.headerView.talkBtn.hidden = YES;
        self.headerView.voiceSwitchKeyboardBtn.selected = NO;
        if (self.inputText.length) {
            self.headerView.text = self.inputText;
        }
    }

}

#pragma mark - reply

- (void)configReplyWithMsg:(GCMessage *)msg {
    if (!msg) {
        self.headerView.replyString = nil;
        return;
    }
    
    NSString *replyStr = @"";
    if (msg.msgType == GCMessageType_Text) {
        GCTextMessageContent *content = msg.content;
        replyStr = content.text;
    } else if (msg.msgType == GCMessageType_At) {
        GCATMessageContent *content = msg.content;
        replyStr = content.text;
    } else if (msg.msgType == GCMessageType_Reply) {
        GCReplyMessageContent *content = msg.content;
        if (content.replyType == GCMessageType_Text ||
            content.replyType == GCMessageType_At) {
            GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:content.replyContent];
            replyStr = textContent.text;
        }
    }
    if (!replyStr.length) {
        self.headerView.replyString = nil;
        return;
    }
    self.headerView.replyString = [NSString stringWithFormat:@"%@:%@",msg.sender.disPlayName, replyStr];
    
}

#pragma mark - Getter
/// 录音视图
- (QX9_GCChatRecordView_MY7 *)recordView {
    if (!_recordView) {
        _recordView = [[QX9_GCChatRecordView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
        _recordView.delegate = self;
    }
    return _recordView;
}

/// 表情视图
- (QX9_GCEmojiView_MY7 *)emojiView {
    if (!_emojiView) {
        _emojiView = [[QX9_GCEmojiView_MY7 alloc] initWithFrame:(CGRectMake(0, self.headerView.height, Screen_W, Emoji_Supplement_H))];
        _emojiView.delegate = self;
        _emojiView.bgColor = GCColorFromString(@"#EEEDF0");
        [self addSubview:_emojiView];
    }
    return _emojiView;
}

/// 更多视图
- (QX9_GCChatBarMoreView_MY7 *)moreView {
    if (!_moreView) {
        _moreView = [[QX9_GCChatBarMoreView_MY7 alloc] initWithFrame:(CGRectMake(0, self.headerView.height, Screen_W, self.chatVm.chatBarModel.more_H))];
        _moreView.delegate = self;
        [self addSubview:_moreView];
    }
    return _moreView;
}

- (CGFloat)chatBar_H {
    return self.headerView.height + self.supplement_H;
}

- (CGFloat)chatBarHeader_H {
    return self.headerView.height;
}


#pragma mark - Setter
- (void)setChatVm:(GCChatViewModel *)chatVm {
    if (_chatVm != chatVm) {
        _chatVm = chatVm;
        [self configSubViews];
    }
    WeakSelf(self);
    [self.KVOController observe:self.chatVm keyPath:@"replyMsg" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCChatViewModel * _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself configReplyWithMsg:object.replyMsg];
    }];
}

/// 改变ChatBar状态
- (void)setChatBarStatus:(GCChatBarStatus)chatBarStatus {
    
    if (_chatBarStatus == chatBarStatus) return;
    _chatBarStatus = chatBarStatus;
    BOOL endEditing = YES;
    switch (chatBarStatus) {
            // 收起键盘
        case GCChatBarStatusNormal:
            self.supplement_H = SafeArea_H;
            self.headerView.emojiBtn.selected = NO;
            self.headerView.moreBtn.selected = NO;
            _emojiView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, Emoji_Supplement_H);
            _moreView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, self.chatVm.chatBarModel.more_H);
            break;
            
            // 弹出键盘
        case GCChatBarStatusKeyboard:
            if (self.inputText.length) {
                self.headerView.text = self.inputText;
                self.inputText = nil;
            }
            endEditing = NO;
            self.headerView.talkBtn.hidden = YES;
            self.headerView.voiceSwitchKeyboardBtn.selected = NO;
            self.headerView.emojiBtn.selected = NO;
            self.headerView.moreBtn.selected = NO;
            self.headerView.voiceSwitchKeyboardBtn.selected = NO;
            break;
            
            // 录音状态
        case GCChatBarStatusVoice: {
            if (self.chatVm.replyMsg) {
                self.chatVm.replyMsg = nil;
            }
            if (self.headerView.text.length) {
                self.inputText = self.headerView.text;
                self.headerView.text = nil;
            }
            endEditing = YES;
            self.headerView.talkBtn.hidden = NO;
            self.headerView.emojiBtn.selected = NO;
            self.headerView.moreBtn.selected = NO;
            self.headerView.height = headViewDef_H;
            self.supplement_H = SafeArea_H;
            _emojiView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, Emoji_Supplement_H);
            _moreView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, self.chatVm.chatBarModel.more_H);
        }
            break;
            
            // 输入表情状态
        case GCChatBarStatusEmoji:
            // 语音下要切换 展示输入框
            [self changeVoiceSwitchKeyboardBtn];
            self.supplement_H = Emoji_Supplement_H + SafeArea_H;
            self.emojiView.frame = CGRectMake(0, self.headerView.height, Screen_W, Emoji_Supplement_H);
            _moreView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, self.chatVm.chatBarModel.more_H);
            self.headerView.emojiBtn.selected = YES;
            self.headerView.moreBtn.selected = NO;
            [self insertSubview:self.emojiView belowSubview:self.headerView];
            break;
     
            // 展示更多状态
        case GCChatBarStatusMore:
            [self changeVoiceSwitchKeyboardBtn];
            self.headerView.emojiBtn.selected = NO;
            self.headerView.moreBtn.selected = YES;
            self.supplement_H = self.chatVm.chatBarModel.more_H + SafeArea_H;
            _emojiView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, Emoji_Supplement_H);
            [self insertSubview:self.moreView belowSubview:self.headerView];
            [self updateMoreView];
            break;
            
        default:
            break;
    }
    
    if (endEditing) {
        if (self.headerView.textView.isFirstResponder) {
            [self.headerView.textView endEditing:YES];
        } else {
            [self updateFrameWithAnimationDuration:NomalAnimationDuration];
        }
    } else {
        if (!self.headerView.textView.isFirstResponder) {
            [self.headerView.textView becomeFirstResponder];
        }
        if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        } else {
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(chatBar:didChangeStatus:)]) {
        [self.delegate chatBar:self didChangeStatus:chatBarStatus];
    }
}


#pragma mark - 按钮事件
/// 点击语音按钮
- (void)voiceSwitchKeyboardBtnAction {
    

    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else {
    }

    
    self.headerView.voiceSwitchKeyboardBtn.selected = !self.headerView.voiceSwitchKeyboardBtn.isSelected;
    self.chatBarStatus = self.headerView.voiceSwitchKeyboardBtn.selected ? GCChatBarStatusVoice : GCChatBarStatusKeyboard;
}

/// 点击常用语按钮
- (void)commonExpressionBtnAction {
    if ([self.delegate respondsToSelector:@selector(commonExpressionActionOnChatBar:)]) {
        [self.delegate commonExpressionActionOnChatBar:self];
    }
}

/// shiwu礼物按钮
- (void)shiwuAction {
//    MWCache.hasShowShitiRedDot = YES;//永远有红点
    self.barHeaderView.realGiftBot = NO;
    if ([self.delegate respondsToSelector:@selector(shiwuActionOnChatBar:)]) {
        [self.delegate shiwuActionOnChatBar:self];
    }
}

/// 点击发送按钮
- (void)sendBtnAction {
    if ([self.delegate respondsToSelector:@selector(chatBar:sendTextMessage:)]) {
        [self.delegate chatBar:self sendTextMessage:self.headerView.text];
    }
}

/// 点击图片按钮
- (void)imageBtnAction {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }
    
    [self.headerView.textView resignFirstResponder];
    if ([self.delegate respondsToSelector:@selector(imageActionOnChatBar:)]) {
        [self.delegate imageActionOnChatBar:self];
    }
}

/// 点击问答按钮
- (void)questionAnswerBtnAction {

    if ([self.delegate respondsToSelector:@selector(questionAnswerActionOnChatBar:)]) {
        [self.delegate questionAnswerActionOnChatBar:self];
    }
}
- (void)wishBtnAction {

    if ([self.delegate respondsToSelector:@selector(wishActionOnChatBar:)]) {
        [self.delegate wishActionOnChatBar:self];
    }
}

/// 点击音视频按钮
- (void)rtcBtnAction {
    if (GCRtcModuleService.remoteId != self.chatVm.conversation.conversationId) {
        if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
    }
    if ([self.delegate respondsToSelector:@selector(rtcActionOnChatBar:)]) {
        [self.delegate rtcActionOnChatBar:self];
    }
}

/// 点击礼物按钮
- (void)giftBtnAction {
    MWCache.hasShowShitiNew = YES;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else {
    }

    if ([self.delegate respondsToSelector:@selector(giftActionOnChatBar:)]) {
        [self.delegate giftActionOnChatBar:self];
    }
}

/// 点击空投按钮
- (void)airDropAction {
    if ([self.delegate respondsToSelector:@selector(airDropActionOnChatBar:)]) {
        [self.delegate airDropActionOnChatBar:self];
    }
}

/// 点击红包按钮
- (void)redpacketAction {
    if ([self.delegate respondsToSelector:@selector(redPacketActionOnChatBar:)]) {
        [self.delegate redPacketActionOnChatBar:self];
    }
}

/// 点击表情按钮
- (void)emojiBtnAction {
    self.headerView.emojiBtn.selected = !self.headerView.emojiBtn.selected;
    self.chatBarStatus = self.headerView.emojiBtn.selected ? GCChatBarStatusEmoji : GCChatBarStatusKeyboard;
}

/// 点击更多按钮
- (void)moreAction {
    if ([self.delegate respondsToSelector:@selector(moreActionOnChatBar:)]) {
        [self.delegate moreActionOnChatBar:self];
    }
}


#pragma mark - Frame更新
/// 更新Frame
- (void)updateFrameWithAnimationDuration:(NSTimeInterval)duration {
    CGRect frame = CGRectMake(0, self.chatVm.chat_H - self.headerView.height - self.supplement_H, Screen_W, self.headerView.height + self.supplement_H);
    if (duration > 0) {
        [UIView animateWithDuration:duration animations:^{
            self.frame = frame;
            if ([self.delegate respondsToSelector:@selector(chatBar:didChangeFrame:)]) {
                [self.delegate chatBar:self didChangeFrame:frame];
            }
        }];
    } else {
        self.frame = frame;
        if ([self.delegate respondsToSelector:@selector(chatBar:didChangeFrame:)]) {
            [self.delegate chatBar:self didChangeFrame:frame];
        }
    }
}


#pragma mark - GCEmojiViewDelegate
/// 删除表情
- (void)deleteActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    [self.headerView.textView deleteBackward];
}

/// 发送表情
- (void)sendActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    if ([self.delegate respondsToSelector:@selector(chatBar:sendTextMessage:)]) {
        [self.delegate chatBar:self sendTextMessage:self.headerView.text];
    }
}

/// 选中表情
- (void)emojiView:(QX9_GCEmojiView_MY7 *)emojiView didSelectEmojiString:(NSString *)emojiString {
    if (emojiString.length) {
//        self.headerView.textView.text = [NSString stringWithFormat:@"%@%@", self.headerView.textView.text, emojiString];
        [self.headerView.textView insertText:emojiString];
    }
    CGPoint cursorPosition = [self.headerView.textView caretRectForPosition:self.headerView.textView.selectedTextRange.end].origin;
    if (cursorPosition.y < self.headerView.textView.contentOffset.y) {
        [self.headerView.textView setContentOffset:CGPointMake(0, cursorPosition.y)];
    } else {
        if ((cursorPosition.y+ self.headerView.textView.font.lineHeight)>= self.headerView.textView.height + self.headerView.textView.contentOffset.y) {
            CGFloat offsetY = cursorPosition.y + self.headerView.textView.font.lineHeight - self.headerView.textView.height;
            [self.headerView.textView setContentOffset:CGPointMake(0, offsetY)];
        }
    }
}


#pragma mark - GCChatBarHeadViewDelegate

//- (void)chatBarHeadView:(GCChatBarHeadView *)view willChangeHeight:(float)height {
//
//}
- (void)chatBarHeadView:(GCChatBarHeadView *)view didChangeHeight:(float)height {
    _emojiView.y = height;
    [self updateFrameWithAnimationDuration:0];
}

- (void)chatBarHeadView:(GCChatBarHeadView *)view textViewDidChange:(UITextView *)textView {
    [_emojiView update:textView.text];
}

- (void)chatBarHeadView:(GCChatBarHeadView *)view textViewShouldReturn:(UITextView *)textView {
    if ([self.delegate respondsToSelector:@selector(chatBar:sendTextMessage:)]) {
        [self.delegate chatBar:self sendTextMessage:self.headerView.text];
    }
}

- (BOOL)chatBarHeadView:(GCChatBarHeadView *)view textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    // 发送消息
    if ([text isEqualToString:@"\n"]) {
//        NSString *codeString = @"\uFFFC";//处理textview复制图片导致异常
//        self.headerView.text = [self.headerView.text stringByReplacingOccurrencesOfString:codeString withString:@""];

        if ([self.delegate respondsToSelector:@selector(chatBar:sendTextMessage:)]) {
            [self.delegate chatBar:self sendTextMessage:self.headerView.text];
        }
        return NO;
    }
    return YES;
}

- (void)chatBarHeadView:(GCChatBarHeadView *)view recordBtnStatusChange:(UIGestureRecognizerState)state touchPoint:(CGPoint)point {
    if (state == UIGestureRecognizerStateBegan) {
        if (self.chatVm.playVoiceMsg) {
            self.chatVm.playVoiceMsg = nil;
            [MWAudioPlayer stop];
        }
        [self.recordView touchShowWithPoint:point inView:self.viewController.view];
    } else if (state == UIGestureRecognizerStateChanged) {
        if (_recordView) {
            [_recordView touchChangeWithPoint:point];
        }
    } else {
        if (_recordView) {
            [_recordView touchEndWithPoint:point];
        }
    }
}

/// 点击按钮事件
- (void)chatBarHeadView:(GCChatBarHeadView *)view bottomActionTag:(GCChatBarHeadViewButtonTag)tag {
    
    if (!(tag == GCChatBarHeadViewButtonTag_Voice || tag == GCChatBarHeadViewButtonTag_Common ||tag == GCChatBarHeadViewButtonTag_Send)) {
        [self changeVoiceSwitchKeyboardBtn];
    }
    
    switch (tag) {
        case GCChatBarHeadViewButtonTag_ContainImage:
            [self imageBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainQuestion:
            [self questionAnswerBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainWish:
            [self wishBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainRtc:
            [self rtcBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainAirDrop:
            [self airDropAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainRedPacket:
            [self redpacketAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainGift:
            [self giftBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainEmoji:
            [self emojiBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_Voice:
            [self voiceSwitchKeyboardBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_Common:
            [self commonExpressionBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_Send:
            [self sendBtnAction];
            break;
        case GCChatBarHeadViewButtonTag_ContainMore:
            [self moreAction];
            break;
        case GCChatBarHeadViewButtonTag_Shiwu:
            [self shiwuAction];
            break;
        default:
            break;
    }
}

- (void)addAtMemberWithUser:(GCUserModel *)user {
    [self.headerView addAtMemberWithUser:user];
}

#pragma mark - GCChatRecordViewDelegate
/// 结束录音
- (void)chatRecordView:(QX9_GCChatRecordView_MY7 *)view finishRecordFilePath:(NSString *)filePath duration:(int)duration {
    if ([self.delegate respondsToSelector:@selector(chatBar:sendVoiceMessage:duration:)]) {
        [self.delegate chatBar:self sendVoiceMessage:filePath duration:duration];
    }
}


#pragma mark - GCChatBarMoreViewDelegate
/// 选中Item的回调
- (void)moreView:(QX9_GCChatBarMoreView_MY7 *)moreView didSelectedItemAtIndex:(NSInteger)index {
    GCChatBarMoreItem *item = self.chatVm.chatBarModel.moreItems[index];
    switch (item.type) {
            // 家族邀请
        case GCChatBarMoreItemTypeFamilyInvite:
            if ([self.delegate respondsToSelector:@selector(familyInviteActionOnChatBar:)]) {
                [self.delegate familyInviteActionOnChatBar:self];
            }
            break;
            
            // 守护他
        case GCChatBarMoreItemTypeGuide:
            if ([self.delegate respondsToSelector:@selector(guideActionOnChatBar:)]) {
                [self.delegate guideActionOnChatBar:self];
            }
            break;
            
            // 赠送贵族
        case GCChatBarMoreItemTypePresentNoble:
            if ([self.delegate respondsToSelector:@selector(presentNobelActionOnChatBar:)]) {
                [self.delegate presentNobelActionOnChatBar:self];
            }
            break;
            
            // 骰子
        case GCChatBarMoreItemTypeDice:
            if ([self.delegate respondsToSelector:@selector(diceActionOnChatBar:)]) {
                [self.delegate diceActionOnChatBar:self];
            }
            break;
            
            // 猜拳
        case GCChatBarMoreItemTypeFingerGuessing:
            if ([self.delegate respondsToSelector:@selector(fingerGuessingActionOnChatBar:)]) {
                [self.delegate fingerGuessingActionOnChatBar:self];
            }
            break;
            
            // 活动
        case GCChatBarMoreItemTypeActivity:
            if ([self.delegate respondsToSelector:@selector(chatBar:didSelectedActivityItem:)]) {
                [self.delegate chatBar:self didSelectedActivityItem:item];
            }
            break;
            
        default:
            break;
    }
}


#pragma mark - 键盘
- (void)keyboardWillShow:(NSNotification *)noti {
    if (!self.headerView.textView.isFirstResponder) {
        return;
    }
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    self.supplement_H = keyboardFrame.size.height;
    if (self.chatBarStatus != GCChatBarStatusKeyboard) {
        self.chatBarStatus = GCChatBarStatusKeyboard;
    }
    [self updateFrameWithAnimationDuration:duration];
}

- (void)keyboardWillHide:(NSNotification *)noti {
    
    if (self.chatBarStatus == GCChatBarStatusKeyboard) {
        self.chatBarStatus = GCChatBarStatusNormal;
    }
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    [self updateFrameWithAnimationDuration:duration];
}

- (BOOL)resignFirstResponder {
    if (self.headerView.textView.isFirstResponder) {
        [self.headerView.textView resignFirstResponder];
    }
    if (self.chatBarStatus == GCChatBarStatusEmoji) {
        self.chatBarStatus = GCChatBarStatusNormal;
    }
    return [super resignFirstResponder];
}


#pragma mark - 输入框内容
/// 输入框添加内容
- (void)insertText:(NSString *)text {
    if (!text.length) return;
    self.headerView.textView.text = [NSString stringWithFormat:@"%@%@", self.headerView.textView.text, text];
//    [self.headerView.textView insertText:text];
}

/// 清空内容
- (void)clearInputText {
    if (self.chatVm.atMembersId.count) {
        self.chatVm.atMembersId = nil;
    }
    self.headerView.text = @"";
}

/// 更新更多面板
- (void)updateMoreView {
    [_moreView attachData:self.chatVm]; 
    _moreView.frame = CGRectMake(0, self.headerView.height, Screen_W, self.chatVm.chatBarModel.more_H);
}

- (GCChatBarHeadView *)barHeaderView
{
    return _headerView;
}

@end
