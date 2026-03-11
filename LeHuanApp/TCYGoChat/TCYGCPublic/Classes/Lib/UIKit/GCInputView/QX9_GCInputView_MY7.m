//
//  GCInputView.m
//  GCPublic
//
//  Created by alfie on 2022/4/13.
//

#import "QX9_GCInputView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTextModule.h>

@interface QX9_GCInputView_MY7 () <UITextViewDelegate, QX9_GCEmojiViewDelegate_MY7>

@end


@implementation QX9_GCInputView_MY7

static CGFloat TextView_MinH = 49;
static CGFloat EmojiBtn_W = 40;

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = UIColor.whiteColor;
        [self addSubview:self.textView];
        [self addSubview:self.emojiBtn];
    }
    return self;
}

#pragma mark - Getetr
/// 输入框
- (UITextView *)textView {
    if (!_textView) {
        _textView = [[UITextView alloc] initWithFrame:(CGRectMake(20, 0, Screen_W - 126, TextView_MinH))];
        _textView.delegate = self;
        _textView.textContainerInset = UIEdgeInsetsMake(13.5, 0, 13.5, 0);
        _textView.contentInset =  UIEdgeInsetsZero;
        _textView.backgroundColor = UIColor.whiteColor;
        _textView.font = GCFont_Regular(14);
        _textView.textColor = GCColor_Text1;
        _textView.returnKeyType = UIReturnKeySend;
        _textView.enablesReturnKeyAutomatically = YES;
        _textView.module.placeholderLb.text = @"说点什么...";
        _textView.module.placeholderLb.textColor = GCColor_Text4;
        _textView.module.maxLenght = 50;
        _textView.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
            if (restriction == AFInputRestrictionOptionMaxLength) MWToast.showMsg(@"只可输入50字哦");
        };
        [_textView.module.placeholderLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
    }
    return _textView;
}

/// 发送按钮
- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn = UIButton.new;
        _sendBtn.frame = CGRectMake(Screen_W - 60, (self.height - 40), 44, 30);
        _sendBtn.alpha = 0;
        _sendBtn.backgroundColor = GCColor_Main;
        [_sendBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [_sendBtn setTitle:@"发送" forState:(UIControlStateNormal)];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _sendBtn.titleLabel.font = GCFont_Regular(14);
        [self addSubview:_sendBtn];
        [_sendBtn addTarget:self action:@selector(sendBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
    }
    return _sendBtn;
}

/// 表情按钮
- (UIButton *)emojiBtn {
    if (!_emojiBtn) {
        _emojiBtn = UIButton.new;
        _emojiBtn.frame = CGRectMake(Screen_W - 44 - (EmojiBtn_W - 28)/2, (self.height - 38.5 - (EmojiBtn_W - 28)/2), EmojiBtn_W, EmojiBtn_W);
        [_emojiBtn setImage:[GCRoomModuleService imageNamed:@"room_chatBar_emoji_normal"] forState:(UIControlStateNormal)];
        [_emojiBtn setImage:[GCRoomModuleService imageNamed:@"room_chatBar_emoji_select"] forState:(UIControlStateSelected)];
        [_emojiBtn addTarget:self action:@selector(emojiBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_emojiBtn];
    }
    return _emojiBtn;
}

/// 表情视图
- (QX9_GCEmojiView_MY7 *)emojiView {
    if (!_emojiView) {
        _emojiView = [[QX9_GCEmojiView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 190)];
        _emojiView.delegate = self;
        _emojiView.bgColor = GCColorFromString(@"#EEEDF0");
    }
    return _emojiView;
}


#pragma mark - UITextViewDelegate
- (void)textViewDidChange:(UITextView *)textView {
    if (textView.text.length) {
        // 显示发送按钮
        if (self.sendBtn.alpha < 1) {
            [UIView animateWithDuration:0.25 animations:^{
                self.sendBtn.alpha = 1;
                self.sendBtn.frame = CGRectMake(Screen_W - 60, (self.height - 40), 44, 30);
                self.emojiBtn.frame = CGRectMake(Screen_W - 96 - (EmojiBtn_W - 28)/2, (self.height - 38.5 - (EmojiBtn_W - 28)/2), EmojiBtn_W, EmojiBtn_W);
            }];
        }
    } else {
        // 隐藏发送按钮
        if (self.sendBtn.alpha > 0) {
            [UIView animateWithDuration:0.25 animations:^{
                self.sendBtn.alpha = 0;
                self.sendBtn.frame = CGRectMake(Screen_W, (self.height - 40), 44, 30);
                self.emojiBtn.frame = CGRectMake(Screen_W - 44 - (EmojiBtn_W - 28)/2, (self.height - 38.5 - (EmojiBtn_W - 28)/2), EmojiBtn_W, EmojiBtn_W);
            }];
        }
    }
    [_emojiView update:textView.text];
    [self updateTextViewHeight];
}


#pragma mark - 更新TextView高度
- (void)updateTextViewHeight {
    // 存在一行最后面都是空格高度不会变，系统bug
    CGFloat height = ceilf([self.textView sizeThatFits:CGSizeMake(self.textView.frame.size.width, CGFLOAT_MAX)].height);
    float maxHeight = ceil(self.textView.font.lineHeight * 6);
    if (height > maxHeight) {
        height = maxHeight;
    } else if (height < TextView_MinH) {
        height = TextView_MinH;
    }
    if (ceilf(CGRectGetHeight(self.textView.bounds)) == height) return;
    //    [self.headerView.textView scrollRectToVisible:CGRectMake(16, TextView_Inset, self.headerView.textView.bounds.size.width, self.headerView.textView.contentSize.height) animated:YES];
//    [self.textView scrollRectToVisible:CGRectMake(0, 0, self.textView.bounds.size.width, self.textView.contentSize.height) animated:YES];
    [self.textView scrollRangeToVisible:self.textView.selectedRange];
    [UIView animateWithDuration:0.25 delay:0 options:(UIViewAnimationOptionCurveLinear) animations:^{
        self.textView.height = height;
        self.height = height;
        self.sendBtn.y = (self.height - 40);
        self.emojiBtn.y = (self.height - 38.5 - (EmojiBtn_W - 28)/2);
        if ([self.delegate respondsToSelector:@selector(inputView:didChangeFrame:)]) {
            [self.delegate inputView:self didChangeFrame:self.frame];
        }
    } completion:nil];
}


#pragma mark - GCEmojiViewDelegate
/// 删除表情
- (void)deleteActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    [self.textView deleteBackward];
}

/// 发送表情
- (void)sendActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    if ([self.delegate respondsToSelector:@selector(inputView:sendTextMessage:)]) {
        [self.delegate inputView:self sendTextMessage:self.textView.text];
    }
}

/// 选中表情
- (void)emojiView:(QX9_GCEmojiView_MY7 *)emojiView didSelectEmojiString:(NSString *)emojiString {
    if (emojiString.length) {
//        self.textView.text = [NSString stringWithFormat:@"%@%@", self.textView.text, emojiString];
        [self.textView insertText:emojiString];
    }
//    CGPoint cursorPosition = [self.headerView.textView caretRectForPosition:self.headerView.textView.selectedTextRange.end].origin;
//    if (cursorPosition.y < self.headerView.textView.contentOffset.y) {
//        [self.headerView.textView setContentOffset:CGPointMake(0, cursorPosition.y)];
//    } else {
//        if (cursorPosition.y >= self.headerView.textView.height + self.headerView.textView.contentOffset.y) {
//            CGFloat offsetY = cursorPosition.y + self.headerView.textView.font.lineHeight - self.headerView.textView.height;
//            [self.headerView.textView setContentOffset:CGPointMake(0, offsetY)];
//        }
//    }
}


#pragma mark - 事件
/// 点击发送按钮
- (void)sendBtnAction {
    if ([self.delegate respondsToSelector:@selector(inputView:sendTextMessage:)]) {
        [self.delegate inputView:self sendTextMessage:self.textView.text];
    }
}

/// 点击表情按钮
- (void)emojiBtnAction {
    if ([self.delegate respondsToSelector:@selector(emojiActionOnInputView:)]) {
        [self.delegate emojiActionOnInputView:self];
    }
}


#pragma mark - UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    // 回车键，发送消息
    if ([text isEqualToString:@"\n"]) {
        if ([self.delegate respondsToSelector:@selector(inputView:sendTextMessage:)]) {
            [self.delegate inputView:self sendTextMessage:self.textView.text];
        }
        return NO;
    }
    return YES;
}



@end
