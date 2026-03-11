//
//  GCChatBarHeadView.m
//  GCIM
//
//  Created by xqh on 2022/1/29.
//

#import "GCChatBarHeadView.h"
#import <GCIM/QX9_GCMemberListViewController_MY7.h>

#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <AFModule/AFTextModule.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "QX9_GCPlistInfo_MY7.h"
#import <YYImage/YYImage.h>

NSMutableDictionary *Global_609;

///输入框左边距
static CGFloat TextView_Inset_Left = 10.0;

/// 递归将字典转换为可变字典（包括嵌套字典）
static NSMutableDictionary *makeMutableDictionary(NSDictionary *dict) {
    if (!dict) return nil;
    NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:dict];
    for (NSString *key in mutableDict.allKeys) {
        id value = mutableDict[key];
        if ([value isKindOfClass:[NSDictionary class]]) {
            mutableDict[key] = makeMutableDictionary((NSDictionary *)value);
        }
    }
    return mutableDict;
}


@interface GCChatBarHeadView ()<UITextViewDelegate>

@property (nonatomic, strong) UILabel *replyLab;
@property (nonatomic, strong) UIView *replyBgView;
@property (nonatomic, strong) UIButton *replyCloseBtn;
///置顶
@property (nonatomic, strong) UIButton *toTopBtn;

@property (nonatomic, strong) GCChatViewModel *chatVm;
@property (nonatomic, strong) UIImageView *shititag;
@property (nonatomic, strong) UIImageView *shitiRedDot;
@end

@implementation GCChatBarHeadView

- (instancetype)initWithFrame:(CGRect)frame withChatViewModel:(GCChatViewModel *)chatVm
{
    self = [super initWithFrame:frame];
    if (self) {
        _chatVm = chatVm;
        [self configSubviews];
        [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aniRealGiftBot) name:GCNotification_RealGiftBot object:nil];
    }
    return self;
}


- (void)configSubviews {
    [self addSubview:self.textContainBg];
    [self addSubview:self.textContainView];

    // 输入框
    [self.textContainView addSubview:self.textView];
    
    // 语音键盘切换按钮
    _voiceSwitchKeyboardBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_voice"] selectedImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_keyboard"] tag:GCChatBarHeadViewButtonTag_Voice];
    _voiceSwitchKeyboardBtn.frame = CGRectMake(8, (self.height - 94), 44, 44);
    [self addSubview:_voiceSwitchKeyboardBtn];
    
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        // 常用语按钮
        [self commonExpressionBtn];
    }
    [self shitiBtn];
    if(!MWCache.hasShowShitiRedDot) {
        [_shitiBtn addSubview:self.shitiRedDot];
        self.shitiRedDot.frame = CGRectMake(_shitiBtn.width-6, 0, 6, 6);
    }
    
    
    // 发送按钮
    _sendBtn = [self btnWithNormalImage:nil selectedImage:nil tag:GCChatBarHeadViewButtonTag_Send];
    _sendBtn.frame = CGRectMake(Screen_W - 16, (self.height - 85), 0, 26);
    _sendBtn.backgroundColor = GCColor_Main;
    [_sendBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
    [_sendBtn setTitle:@"发送" forState:(UIControlStateNormal)];
    [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    _sendBtn.titleLabel.font = GCFont_Regular(14);
    [self addSubview:_sendBtn];
    
    // 按钮容器
    [self configBtnView];
}

// 配置按钮容器
- (void)configBtnView {

    [self wishredbot];
    // 按钮容器
    _btnView = [[UIStackView alloc] initWithFrame:(CGRectMake(0, (self.height - stackView_H), Screen_W, stackView_H))];
    _btnView.distribution = UIStackViewDistributionFillEqually;
    _btnView.alignment = UIStackViewAlignmentCenter;
    [self addSubview:_btnView];

    // 图片按钮
    _imageBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_image"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainImage];
    [_btnView addArrangedSubview:_imageBtn];
    _imageBtnfen = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_image_fen"]];
    _imageBtnfen.y = -5;
    _imageBtnfen.x = Screen_W/10;
    [_imageBtn addSubview:_imageBtnfen];
    
    if (MWCache.globalConfig.wishOpen) {
        // 心愿单
        _questionAnswerBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_wish"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainWish];
        [_btnView addArrangedSubview:_questionAnswerBtn];
    }else{
        // 问答按钮
        _questionAnswerBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_questionAnswer"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainQuestion];
        [_btnView addArrangedSubview:_questionAnswerBtn];
    }
    
    // 音视频按钮
    _rtcBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_rtc"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainRtc];
    [_btnView addArrangedSubview:_rtcBtn];

    //[GCIMModuleService imageNamed:@"im_chat_chatBar_gift"]
    // 礼物按钮
    _giftBtn = [self btnWithNormalImage:nil selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainGift];
    [_btnView addArrangedSubview:_giftBtn];
    
    YYAnimatedImageView * giftAniView = [[YYAnimatedImageView alloc] init];
    
    NSString *path = [GCIMModuleService.assetsBundle pathForResource:@"give_gift.gif" ofType:nil];
    YYImage *giftImage = [YYImage imageWithContentsOfFile:path];
    giftAniView.image = giftImage;
    [_giftBtn addSubview:giftAniView];
    [giftAniView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(_giftBtn.mas_centerX);
        make.centerY.equalTo(_giftBtn.mas_centerY);
        make.height.width.equalTo(@(30));
    }];
   // giftAniView.frame = CGSizeMake(28, 28);
    
//    if(!MWCache.hasShowShitiNew) {
        [_giftBtn addSubview:self.shititag];
        [self.shititag mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_giftBtn.mas_top);
            make.right.equalTo(_giftBtn.mas_right);
        }];
//    }
  
    // 表情按钮
    _emojiBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_emoji_normal"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_ContainEmoji];
    [_btnView addArrangedSubview:_emojiBtn];

    // 添加更多按钮
//    _moreBtn = [self btnWithNormalImage:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_normal"] selectedImage:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_select"] tag:GCChatBarHeadViewButtonTag_ContainMore];
//    [_btnView addArrangedSubview:_moreBtn];

//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [self videoTipsCardView:@"视频体验卡可免费通话60s" appdendView:self.imageBtn];
//    });
}


- (UIButton *)btnWithNormalImage:(UIImage *)norImage selectedImage:(UIImage *)selImage tag:(GCChatBarHeadViewButtonTag)tag {
    UIButton *btn = UIButton.new;
    btn.tag = tag;
    if (norImage) [btn setImage:norImage forState:(UIControlStateNormal)];
    if (selImage) [btn setImage:selImage forState:(UIControlStateSelected)];
    [btn addTarget:self action:@selector(btnAction:) forControlEvents:(UIControlEventTouchUpInside)];
    return btn;
}


- (int)textViewMaxLen {
    return self.chatVm.isToTopMsg ? 40 : 200;
}

//MARK: 底部按钮事件
- (void)btnAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(chatBarHeadView:bottomActionTag:)]) {
        
//        if (sender.tag == GCChatBarHeadViewButtonTag_ContainGift) {
//            _shititag.hidden = YES;
//        }
        if (sender.tag == GCChatBarHeadViewButtonTag_Shiwu) {
//            _shitiRedDot.hidden = YES;
        }
        [self.delegate chatBarHeadView:self bottomActionTag:sender.tag];
    }
}

#pragma mark -
//MARK: talk button 事件
- (void)recordBtnLongPressed:(UILongPressGestureRecognizer*) longPressedRecognizer {
            
    if(longPressedRecognizer.state == UIGestureRecognizerStateBegan) {
        if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
        //音视频、用户状态。。。判断
        BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Microphone];
        if (!permission) {
            [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
                if (!granted) {
                    NSString *msg = [NSString stringWithFormat:@"%@需要访问您的麦克风。点击“设置”前往系统设置允许%@访问您的麦克风",kAppName,kAppName];
                    
                    [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                        [GCModuleService openAppSetting];
                    } hideWhenTouchOutside:YES];
                }
            }];
            return;
        }
        CGPoint point = [longPressedRecognizer locationInView:self.viewController.view];
        if ([self.delegate respondsToSelector:@selector(chatBarHeadView:recordBtnStatusChange:touchPoint:)]) {
            [self.delegate chatBarHeadView:self recordBtnStatusChange:UIGestureRecognizerStateBegan touchPoint:point];
        }
    } else if(longPressedRecognizer.state == UIGestureRecognizerStateEnded ||
              longPressedRecognizer.state == UIGestureRecognizerStateCancelled) {
        CGPoint point = [longPressedRecognizer locationInView:self.viewController.view];
        if ([self.delegate respondsToSelector:@selector(chatBarHeadView:recordBtnStatusChange:touchPoint:)]) {
            [self.delegate chatBarHeadView:self recordBtnStatusChange:UIGestureRecognizerStateEnded touchPoint:point];
        }
    }else if(longPressedRecognizer.state == UIGestureRecognizerStateChanged) {
        CGPoint point = [longPressedRecognizer locationInView:self.viewController.view];
        if ([self.delegate respondsToSelector:@selector(chatBarHeadView:recordBtnStatusChange:touchPoint:)]) {
            [self.delegate chatBarHeadView:self recordBtnStatusChange:UIGestureRecognizerStateChanged touchPoint:point];
        }
    }
}

#pragma mark -
///textview 输入时最大宽度
- (CGFloat)textMaxWidth {
    return Screen_W - textContainViewPaddingDef - sendBtn_W - 16 - (self.chatVm.conversation.type == GCConversationTypeChat ? commonExpressionBtn_W+shitiBtn_W+4 : 40);
}

/// 更新TextView高度
- (void)updateTextViewHeight {
    //存在一行最后面都是空格高度不会变，系统bug
    CGFloat height = ceilf([self.textView sizeThatFits:CGSizeMake([self textMaxWidth], CGFLOAT_MAX)].height);
    float limitHeight = ceil(self.textView.font.lineHeight * 6);

    if (height > limitHeight) {
        height = limitHeight;
    } else if (height < TextView_MinH) {
        height = TextView_MinH;
    }
    
    if (ceilf(CGRectGetHeight(self.textView.bounds)) == height && self.textContainView.height == (height + (self.replyString ? 30 : 0))) {
        [self updateSendBtnShow:self.text.length duration:0.1 heightChange:NO];
        return;
    }
    //    [self.headerView.textView scrollRectToVisible:CGRectMake(16, TextView_Inset, self.headerView.textView.bounds.size.width, self.headerView.textView.contentSize.height) animated:YES];
    [self.textView scrollRangeToVisible:self.textView.selectedRange];

    CGFloat textContainH = height + (self.replyString ? 30 : 0);
    CGFloat headerViewH = textContainH + top_inset * 2 + stackView_H  ;
    NSTimeInterval dura = self.sendBtn.width == 0 ? 0 : NomalAnimationDuration;
    if ([self.delegate respondsToSelector:@selector(chatBarHeadView:willChangeHeight:)]) {
        [self.delegate chatBarHeadView:self willChangeHeight:headerViewH];
    }

    [UIView animateWithDuration:dura delay:0 options:(UIViewAnimationOptionCurveLinear) animations:^{
        self.textView.height = height;
        self.textContainView.height = textContainH;
        self.height = headerViewH;
        self.btnView.y = headerViewH - stackView_H;
        
        self.voiceSwitchKeyboardBtn.frame = CGRectMake(8, (headerViewH - 94), 44, 44);
        
        [self updateSendBtnShow:self.text.length duration:0 heightChange:YES];
        
        if ([self.delegate respondsToSelector:@selector(chatBarHeadView:didChangeHeight:)]) {
            [self.delegate chatBarHeadView:self didChangeHeight:headerViewH];
        }
    } completion:nil];
}

///关闭回复
- (void)closeReply:(UIButton *)sender {
    self.replyString = nil;
    self.chatVm.replyMsg = nil;
    
}

- (void)setToTopAction:(UIButton *)sender {
    self.textView.text = @"";

    if (self.chatVm.conversation.type == GCConversationTypeGroupChat && !sender.isSelected) {
    }

    sender.selected = !sender.isSelected;
    self.chatVm.topTopMsg = sender.isSelected;
    
}

///更新显示/不显示发送按钮
- (void)updateSendBtnShow:(BOOL)isShow duration:(NSTimeInterval)dura heightChange:(BOOL)change {
    if ((self.sendBtn.width == sendBtn_W && isShow) || (self.sendBtn.width == 0 && !isShow)) {
        //显示且宽度已经是50
        if (!change) {
            //高度变化
            return;
        }
    }
//    [UIView animateWithDuration:dura delay:0 options:(UIViewAnimationOptionCurveLinear) animations:^{
        if (isShow) {
            self.sendBtn.frame = CGRectMake(Screen_W - 16 - sendBtn_W, (self.height - 85), sendBtn_W, 30);
            self.textContainView.width = Screen_W - textContainViewPaddingDef - sendBtn_W - 16;
            self.textContainBg.width = self.textContainView.width-8-commonExpressionBtn_W-shitiBtn_W;
            self.textView.width = self.textContainView.width - _commonExpressionBtn.width*2 - (self.chatVm.conversation.type == GCConversationTypeChat ? 0 : 40);
            self.textContainBg.height = (self.textView.height<TextView_MinH)?TextView_MinH:self.textView.height;
        } else {
            self.sendBtn.frame = CGRectMake(Screen_W - 16, (self.height - 85), 0, 26);
            self.textContainView.width = Screen_W - textContainViewPaddingDef;
            self.textContainBg.width = self.textContainView.width-8-commonExpressionBtn_W-shitiBtn_W;
            self.textView.width = self.textContainView.width - _commonExpressionBtn.width*2 - (self.chatVm.conversation.type == GCConversationTypeChat ? 0 : 40);
            self.textContainBg.height = (self.textView.height<TextView_MinH)?TextView_MinH:self.textView.height;
        }
    if (_commonExpressionBtn) {
        self.commonExpressionBtn.frame = CGRectMake(self.textContainView.width - commonExpressionBtn_W, self.textContainView.height - 36, commonExpressionBtn_W, 36);
    }
    if (_shitiBtn) {
        self.shitiBtn.frame = CGRectMake(self.textContainView.width - commonExpressionBtn_W-shitiBtn_W, self.textContainView.height - 36, shitiBtn_W, shitiBtn_W);
    }
    if (_toTopBtn) {
        _toTopBtn.frame = CGRectMake(10, self.textContainView.height - 18 - 10, 30, 18);
    }
//    } completion:nil];

}


#pragma mark - reply

- (void)setReplyString:(NSString *)replyString {
    _replyString = replyString;
    self.replyLab.text = _replyString;

    if (replyString && replyString.length) {
        [self.replyBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(6);
            make.left.offset(10);
            make.right.equalTo(self.textView.mas_right);
            make.height.mas_equalTo(24);
        }];
        
        [self.replyLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.height.equalTo(_replyBgView);
            make.left.equalTo(_replyBgView.mas_left).offset(6);
            make.right.equalTo(_replyBgView.mas_right).offset(-6);
        }];

        self.replyBgView.hidden = NO;
        self.replyLab.hidden = NO;
        self.replyCloseBtn.hidden = NO;
        if (!self.textView.isFirstResponder) {
            [self.textView becomeFirstResponder];
        }
    } else {
        _replyBgView.hidden = YES;
        if (_replyBgView) {
            [_replyBgView removeFromSuperview];
            _replyBgView = nil;
            [_replyLab removeFromSuperview];
            _replyLab = nil;
            [_replyCloseBtn removeFromSuperview];
            _replyCloseBtn = nil;
        }
    }
    
    self.textView.y = replyString.length ? 30 : 0;

    [self updateTextViewHeight];
    
}

#pragma mark -

- (NSArray<NSTextCheckingResult *> *)findAllAtWithSting:(NSString *)stringT {
    // 找到文本中所有的@

    NSString *string = stringT;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kATRegular options:NSRegularExpressionCaseInsensitive error:nil];
    NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
    
    return matches;
}


#pragma mark - UITextViewDelegate

- (void)textViewDidChangeSelection:(UITextView *)textView {
    
    if (self.chatVm.conversation.type != GCConversationTypeGroupChat) {
        return;
    }
    
    // 光标不能点落在@词中间
    NSRange range = textView.selectedRange;
//    if (range.length > 0) {
//        // 选择文本时可以
//        return;
//    }
    
    NSArray *matches = [self findAllAtWithSting:self.textView.text];
    
    for (NSTextCheckingResult *match in matches) {
        NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
        if (NSLocationInRange(range.location, newRange)) {
            textView.selectedRange = NSMakeRange(match.range.location + match.range.length, 0);
            break;
        }
    }

}

- (void)textViewDidChange:(UITextView *)textView {
    if (_delegate && [_delegate respondsToSelector:@selector(chatBarHeadView:textViewDidChange:)]) {
        [_delegate chatBarHeadView:self textViewDidChange:textView];
    }
    if (!textView.text.length && self.chatVm.atMembersId.count) {
        self.chatVm.atMembersId = nil;
    }
    [self updateTextViewHeight];
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    
    
    NSString *lang = textView.textInputMode.primaryLanguage;//获取键盘输入模式
    if ([lang isEqualToString:@"zh-Hans"]){//九宫格
        //拼音输入的时候 selectedRange 会有值 输入完成 selectedRange 会等于nil
        //所以在输入完再进行相关的逻辑操作
        UITextRange *selectedRange = [textView markedTextRange];
        if (!selectedRange) {//拼音全部输入完成
            //写相关输入监听逻辑
            return  [self dealTextViewInputWithTextView:textView Range:range replacementText:text];
        }else{//bar上的拼音监听
            //不做处理
            return YES;
        }
    }else{//英文情况下
        //写相关输入监听逻辑
      return  [self dealTextViewInputWithTextView:textView Range:range replacementText:text];
    }

//
//    if (_delegate && [_delegate respondsToSelector:@selector(chatBarHeadView:textView:shouldChangeTextInRange:replacementText:)]) {
//        return [_delegate chatBarHeadView:self textView:textView shouldChangeTextInRange:range replacementText:text];
//    } else {
//        return YES;
//    }
}


- (BOOL)dealTextViewInputWithTextView:(UITextView *)textView Range:(NSRange)range replacementText:(NSString *)text {

    if (([text isEqualToString:@""] || range.length > 0 ) && self.chatVm.conversation.type == GCConversationTypeGroupChat && self.chatVm.atMembersId.count) {
        NSRange selectRange = textView.selectedRange;
        if (selectRange.length > 0) {
            //用户长按选择文本时不处理
            NSMutableString *string = [NSMutableString stringWithString:textView.text];
            NSArray *matches = [self findAllAtWithSting:self.textView.text];

            NSInteger idxAT = 0;
            for (NSTextCheckingResult *match in matches) {
                NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
                if (NSLocationInRange(newRange.location, selectRange)) {
                    if (string.length >= match.range.length + match.range.location) {
                        [self removeAtMemberIndex:idxAT];
                    }
                }
                idxAT ++;
            }

            return YES;
        }
        
        // 判断删除的是一个@中间的字符就整体删除
        NSMutableString *string = [NSMutableString stringWithString:textView.text];
        NSArray *matches = [self findAllAtWithSting:self.textView.text];
        
        BOOL inAt = NO;
        NSInteger index = range.location;
        NSInteger idxAT = 0;
        for (NSTextCheckingResult *match in matches) {
            NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
            if (NSLocationInRange(range.location, newRange)) {
                inAt = YES;
                index = match.range.location;
                if (string.length >= match.range.length + match.range.location) {
                    [string replaceCharactersInRange:match.range withString:@""];
                    [self removeAtMemberIndex:idxAT];
                }
                break;
            }
            idxAT ++;
        }
        
        if (inAt) {
            textView.text = string;
            textView.selectedRange = NSMakeRange(index, 0);
            
            return NO;
        }
    }
    
    
    //判断是回车键就发送出去
    if ([text isEqualToString:@"\n"]) {
        if (self.textView.text.length > 0) {
            NSString *codeString = @"\uFFFC";
            self.textView.text = [self.textView.text stringByReplacingOccurrencesOfString:codeString withString:@""];
        }
        
        if ([self.delegate respondsToSelector:@selector(chatBarHeadView:textViewShouldReturn:)]) {
            [self.delegate chatBarHeadView:self textViewShouldReturn:self.textView];
            [self.textView setText:@""];
            return NO;
        }
        
        return YES;
    }
    
    
    if ([text isEqualToString:@"@"]) {
        if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
            if (textView.text.length > 1) {
                if (range.location > 0 && [self checkIfNumOrEnglishChar:[textView.text substringWithRange:NSMakeRange(range.location -1, 1)]]) {
                    return YES;
                }
            }
            
            GCLog(@"--- 输入@");
            if (range.length > 0) {
                NSString *strNew = [textView.text stringByReplacingCharactersInRange:range withString:@""];
                textView.text = strNew;
            }
            [self pushToSelectATMember];
            return YES;
        }
    }
    
    return YES;

}


#pragma mark - about @
///@前面如果是英文或者数字 不弹出
- (BOOL)checkIfNumOrEnglishChar:(NSString *)string {
    NSString *strRegex = @"[A-Za-z0-9]";
    BOOL rt = [self isValidateRegularExpression:string byExpression:strRegex];
    return rt;
}
- (BOOL)isValidateRegularExpression:(NSString *)strDestination byExpression:(NSString *)strExpression {
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", strExpression];
    
    return [predicate evaluateWithObject:strDestination];
}

- (void)pushToSelectATMember {
    
//    if (_textView.isFirstResponder) {
//        [_textView resignFirstResponder];
//    }

    QX9_GCMemberListViewController_MY7 *vc = [QX9_GCMemberListViewController_MY7 new];
    vc.familyId = self.chatVm.conversation.conversationId;
    vc.isSelectMode = YES;
    vc.viewType = GCMemberListViewType_AT;
    
    WeakSelf(self);
    vc.selectMemberHandler = ^(id model) {
        if (weakself.textView.selectedRange.location > 0 && [[weakself.textView.text substringWithRange:NSMakeRange(weakself.textView.selectedRange.location-1, 1)] isEqualToString:@"@"]) {//选中后去除前面输入@
            NSString *strNew = [weakself.textView.text stringByReplacingCharactersInRange:NSMakeRange(weakself.textView.selectedRange.location-1, 1) withString:@""];
            weakself.textView.text = strNew;
        }

        GCFamilyMemberModel *member = (GCFamilyMemberModel *)model;
        [weakself addAtMemberWithUser:member.info];
        [weakself.viewController.navigationController popViewControllerAnimated:YES];
    };
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

- (void)removeAtMemberIndex:(NSInteger)idxAT {
    if (self.chatVm.atMembersId.count > idxAT) {
        [self.chatVm.atMembersId removeObjectAtIndex:idxAT];
    }
}

- (void)addAtMemberWithUser:(GCUserModel *)user {
    if (!self.chatVm.atMembersId) {
        self.chatVm.atMembersId = [[NSMutableArray alloc] init];
    }

    [self.chatVm.atMembersId addObject:@(user.userId)];
    if (!self.textView.isFirstResponder) {
        [self.textView becomeFirstResponder];
    }
    NSString *friendStr = [NSString stringWithFormat:@" %@%@ ",@"@",user.nickname];
    NSString *text = [NSString stringWithFormat:@"%@%@",self.textView.text,friendStr];
    if (text.length <= [self textViewMaxLen]) {
        self.textView.text = text;
    }
}



#pragma mark - text view

- (NSString *)text {
    return self.textView.text;
}

- (void)setText:(NSString *)text {
    self.textView.text = text;
}

#pragma mark - Getter

//按住说话按钮
- (UIButton *)talkBtn {
    if (!_talkBtn) {
        _talkBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        _talkBtn.frame = CGRectMake(60, top_inset, Screen_W - textContainViewPaddingDef, TextView_MinH);
        [_talkBtn setTitle:@"按住说话" forState:UIControlStateNormal];
        [_talkBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _talkBtn.titleLabel.font = GCFont_Regular(14);
        _talkBtn.layer.cornerRadius = 8;
        _talkBtn.layer.masksToBounds = YES;
        [_talkBtn setBackgroundColor:[UIColor whiteColor]];

        UILongPressGestureRecognizer *talkBtnGes = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(recordBtnLongPressed:)];
        talkBtnGes.delegate = (id)self;
        [_talkBtn addGestureRecognizer:talkBtnGes];
        _talkBtn.hidden = YES;
        [self addSubview:_talkBtn];
    }
    return _talkBtn;
}

- (UIView *)textContainView {
    if (!_textContainView) {
        _textContainView = [[UIView alloc] initWithFrame:(CGRectMake(60, top_inset, Screen_W - textContainViewPaddingDef, TextView_MinH))];
        _textContainView.backgroundColor = UIColor.clearColor;

//        _textContainView.layer.cornerRadius = 8;
//        _textContainView.layer.masksToBounds = YES;
    }
    return _textContainView;
}
- (UIView *)textContainBg {
    if (!_textContainBg) {
        _textContainBg = [[UIView alloc] initWithFrame:(CGRectMake(60, top_inset, Screen_W - textContainViewPaddingDef-8-commonExpressionBtn_W-shitiBtn_W, TextView_MinH))];
        _textContainBg.backgroundColor = UIColor.whiteColor;

        [_textContainBg roundCornerRadius:8 borderWidth:0 borderColor:nil];
    }
    return _textContainBg;
}

- (UITextView *)textView {
    if (!_textView) {
        _textView = [[UITextView alloc] initWithFrame:(CGRectMake((self.chatVm.conversation.type == GCConversationTypeChat ? 0 : 40), 0, _textContainView.width - (self.chatVm.conversation.type == GCConversationTypeChat ? commonExpressionBtn_W+shitiBtn_W+4 : 40), TextView_MinH))];
        _textView.textContainerInset = UIEdgeInsetsMake(TextView_Inset, TextView_Inset_Left, TextView_Inset, 0);// UIEdgeInsetsZero;
        _textView.contentInset =  UIEdgeInsetsZero;
        _textView.backgroundColor = UIColor.clearColor;
        _textView.font = GCFont_Regular(14);
        _textView.textColor = GCColor_Text1;
        _textView.returnKeyType = UIReturnKeySend;
        _textView.enablesReturnKeyAutomatically = YES;
        _textView.module.placeholderLb.text = @"";
        _textView.module.placeholderLb.textColor = GCColor_Text4;
        _textView.module.maxLenght = [self textViewMaxLen];
        __weak typeof(self) weakSelf = self;
        _textView.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
            if (weakSelf.chatVm.isToTopMsg) {
                MWToast.showMsg(@"置顶消息不可超过40字哦");//
            }
        };
        _textView.delegate = self;
    }
    return _textView;
}

- (UILabel *)replyLab {
    if (!_replyLab) {
        _replyLab = [UILabel new];
        _replyLab.font = GCFont_Regular(12);
        _replyLab.textColor = GCColor_Text4;
        _replyLab.numberOfLines = 2;
        [self.replyBgView addSubview:_replyLab];
    }
    return _replyLab;
}

- (UIView *)replyBgView {
    if (!_replyBgView) {
        _replyBgView = [UIView new];
        _replyBgView.backgroundColor = GCColor_Background;
        [_replyBgView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.textContainView addSubview:_replyBgView];
    }
    return _replyBgView;
}

- (UIButton *)replyCloseBtn {
    if (!_replyCloseBtn) {
        _replyCloseBtn = [UIButton new];
        [_replyCloseBtn setImage:[GCModuleService imageNamed:@"icon_x_white_grayBg"] forState:UIControlStateNormal];
        [_replyCloseBtn addTarget:self action:@selector(closeReply:) forControlEvents:UIControlEventTouchUpInside];
        [self.textContainView addSubview:_replyCloseBtn];
        
        [_replyCloseBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.right.offset(0);
            make.width.mas_equalTo(42);
            make.height.mas_equalTo(36);
        }];
        
    }
    return _replyCloseBtn ;
}

- (UIButton *)toTopBtn {
    if (!_toTopBtn) {
        _toTopBtn = [[UIButton alloc] initWithFrame:CGRectMake(10, self.textContainView.height - 18 - 10, 30, 18)];
        [_toTopBtn setImage:[GCIMModuleService imageNamed:@"im_chat_chatbar_untop"] forState:UIControlStateNormal];
        [_toTopBtn setImage:[GCIMModuleService imageNamed:@"im_chat_chatbar_top"] forState:UIControlStateSelected];
        [_toTopBtn addTarget:self action:@selector(setToTopAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.textContainView addSubview:_toTopBtn];
    }
    return _toTopBtn;
}

- (UIButton *)commonExpressionBtn {
    if (!_commonExpressionBtn) {
        _commonExpressionBtn = [self btnWithNormalImage:[GCModuleService imageNamed:@"icon_more_gray"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_Common];
        _commonExpressionBtn.frame = CGRectMake(self.textContainView.width - commonExpressionBtn_W, self.textContainView.height - 36, commonExpressionBtn_W, 36);
        [self.textContainView addSubview:_commonExpressionBtn];
    }
    return _commonExpressionBtn;
}
- (UIButton *)shitiBtn {
    if (!_shitiBtn) {
        _shitiBtn = [self btnWithNormalImage:[GCModuleService imageNamed:@"icon_shiti_gift"] selectedImage:nil tag:GCChatBarHeadViewButtonTag_Shiwu];
        _shitiBtn.frame = CGRectMake(self.textContainView.width - commonExpressionBtn_W-shitiBtn_W, self.textContainView.height - 36, shitiBtn_W, 32);
        [self.textContainView addSubview:_shitiBtn];
    }
    return _shitiBtn;
}


- (UIView *)videoTipsCardView:(NSString *)text
                  appdendView:(UIView *)appdendView
{
    CGFloat bgView_H = 39;
    CGFloat arrow_H = 8;
    
    CGFloat container_H = bgView_H +arrow_H;
    CGFloat container_W = 204;
    
    [appdendView layoutIfNeeded];
    
    UIView *windowView = [UIApplication sharedApplication].delegate.window;
    //UIView *windowView = self.chatVm;
    
    CGRect appdendRect = [appdendView.superview convertRect:appdendView.frame toView:windowView];
    
    CGFloat container_Y = CGRectGetMinY(appdendRect) -container_H - 10;
    CGFloat container_X = 60;


    
    UIView *container = UIView.new;
    container.backgroundColor = [UIColor clearColor];
    container.frame = CGRectMake(container_X, container_Y, container_W, container_H);
    [windowView addSubview:container];
    
    //im_tips_icon im_tips_arrow
    UIImageView *bgImgV = UIImageView.new;
    bgImgV.userInteractionEnabled = YES;
    bgImgV.frame = CGRectMake(0, 0, container_W, bgView_H);
    bgImgV.image = [GCIMModuleService imageNamed:@"im_tips_bg"];
    [container addSubview:bgImgV];
    
    UILabel *tipsLabel = UILabel.new;
    [bgImgV addSubview:tipsLabel];
    tipsLabel.font = GCFont(12);
    tipsLabel.textColor = [UIColor whiteColor];
    tipsLabel.text = text;
    [tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(bgImgV.mas_centerY);
        make.left.equalTo(container.mas_left).offset(5);
        make.height.equalTo(@(20));
    }];
    
    UIImageView *cardImgV = UIImageView.new;
    cardImgV.userInteractionEnabled = YES;
    [bgImgV addSubview:cardImgV];
    cardImgV.image = [GCIMModuleService imageNamed:@"im_tips_icon"];
    [cardImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgImgV.mas_top);
        make.right.equalTo(bgImgV.mas_right).offset(0);
        make.height.equalTo(@(bgView_H));
        make.width.equalTo(@(52));
    }];
    
    UIImageView *arrowImg = UIImageView.new;
    arrowImg.userInteractionEnabled = YES;
    arrowImg.image = [GCIMModuleService imageNamed:@"im_tips_arrow"];
    [container addSubview:arrowImg];
    
    CGFloat arrowImg_centerX = appdendRect.size.width*2+appdendRect.size.width/2.0f - container_X;
    
    [arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_top).offset(bgView_H-0.5);
        //make.right.equalTo(container.mas_right).offset(-15);
        make.centerX.equalTo(container.mas_left).offset(arrowImg_centerX);
        make.height.equalTo(@(8));
        make.width.equalTo(@(11));
    }];
    
    UITapGestureRecognizer *coverTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenTips:)];
    [container addGestureRecognizer:coverTap];
    
    return container;
    
}


- (void)hiddenTips:(UITapGestureRecognizer *)tapGes
{
    UIView *container = tapGes.view;
    [container removeFromSuperview];
    container = nil;
}

- (void)wishredbot{
    [[[[[self.api makeParameters:@{@"targetId":@(self.chatVm.conversation.user.userId)}] makeReqOp:(GCReqOp_wish_redbot)] makeSuccessHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
            Global_609 = makeMutableDictionary(response.data);
            
            if ([response.data[@"redbot"] boolValue]) {
                if (MWCache.globalConfig.wishOpen) {
                    if (_questionAnswerBtnf) {
                        [_questionAnswerBtnf removeFromSuperview];
                    }
                    _questionAnswerBtnf = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_wish_f"]];
                    _questionAnswerBtnf.y = -5;
                    _questionAnswerBtnf.x = Screen_W/10;
                    [_questionAnswerBtn addSubview:_questionAnswerBtnf];
                }
            }else{
                NSLog(@"wishredbot-没有红点");
            }
            self.realGiftBot = [response.data[@"realGiftBot"] boolValue];
        }else{

        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
    }] SOCKET];
}

-(void)aniRealGiftBot{
    self.realGiftBot = YES;
}

-(void)setRealGiftBot:(BOOL)realGiftBot{
    _realGiftBot = realGiftBot;
    if (realGiftBot) {
//        //做动画
        [self startBreathingAnimation];
    }else{
        //不做动画
        [self stopBreathingAnimation];
    }
}

// 开始呼吸动画
- (void)startBreathingAnimation {
    // 先停止之前的动画（如果存在）
    [self.shitiBtn.layer removeAnimationForKey:@"breathingAnimation"];
    
    // 恢复原始缩放
    self.shitiBtn.transform = CGAffineTransformIdentity;
    
    // 创建缩放动画
    CABasicAnimation *scaleAnimation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    scaleAnimation.fromValue = @(0.6);
    scaleAnimation.toValue = @(1.0);
    scaleAnimation.duration = 1.0; // 动画时长1秒
    scaleAnimation.autoreverses = YES; // 自动反向
    scaleAnimation.repeatCount = HUGE_VALF; // 无限循环
    scaleAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut]; // 缓动效果
    
    // 添加动画
    [self.shitiBtn.layer addAnimation:scaleAnimation forKey:@"breathingAnimation"];
}

// 停止呼吸动画
- (void)stopBreathingAnimation {
    // 移除动画
    [self.shitiBtn.layer removeAnimationForKey:@"breathingAnimation"];
    
    // 恢复原始状态
    [UIView animateWithDuration:0.3 animations:^{
        self.shitiBtn.transform = CGAffineTransformIdentity;
    }];
}

-(UIImageView *)shititag{
    if (!_shititag) {
        _shititag = [[UIImageView alloc] init];
        _shititag.image = [GCGiftModuleService imageNamed:@"gift_shiti_new"];
    }
    return _shititag;
}

-(UIImageView *)shitiRedDot{
    if (!_shitiRedDot) {
        _shitiRedDot = [[UIImageView alloc] init];
        _shitiRedDot.backgroundColor = [UIColor redColor];
        _shitiRedDot.layer.cornerRadius = 3;
        _shitiRedDot.clipsToBounds = YES;
    }
    return _shitiRedDot;
}

@end
