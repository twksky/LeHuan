//
//  GCMomentCommentBar.m
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentCommentBar_MY7.h"
#import <GCPublic/QX9_GCEmojiView_MY7.h>
#import "UITextView+AFModule.h"
#import <AFModule/AFTextModule.h>
#import <GCPublic/GCPublic.h>
#import <YYText/YYText.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import "UIScrollView+YYAdd.h"
#import "TCYGCMomentCommentListModel.h"
#import "MWCache+MemoryAndDisk.h"

#define INPUT_MAX_HEIGHT  134

@interface QX9_GCMomentCommentBar_MY7 ()<YYTextKeyboardObserver, QX9_GCEmojiViewDelegate_MY7, UITextViewDelegate>
//输入框
@property (nonatomic, strong) UITextView *inputTextView;
//发送按钮
@property (nonatomic, strong) UIButton *sendBtn;
//表情按钮
@property (nonatomic, strong) UIButton *emojBtn;
//表情列表
@property (nonatomic, strong) QX9_GCEmojiView_MY7 *emojiView;
//表情列表是否已经展示
@property (nonatomic, assign) BOOL emojiViewShow;
@end


@implementation QX9_GCMomentCommentBar_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        [self addSubview:self.inputTextView];
        [self addSubview:self.emojBtn];
        [self addSubview:self.sendBtn];
        [self.inputTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(7);
            make.right.mas_equalTo(-54);
            make.bottom.mas_equalTo(-7);
            make.height.mas_greaterThanOrEqualTo(35);
        }];
        [self.emojBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(28, 28));
            make.top.mas_equalTo(10.5);
            make.right.mas_equalTo(-16);
        }];
        [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(44, 30));
            make.top.mas_equalTo(9.5);
            make.right.mas_equalTo(-16);
        }];
        self.sendBtn.hidden = YES;
        [[YYTextKeyboardManager defaultManager] addObserver:self];
        [IQKeyboardManager sharedManager].enable = NO;
        [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
        @weakify(self);
        [self.inputTextView addObserverBlockForKeyPath:GCKeyPath(self.inputTextView, contentSize) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
            @strongify(self);
            NSValue *value = newVal;
            CGSize size = value.CGSizeValue;
            if (size.height > INPUT_MAX_HEIGHT) {
                return;
            }
            CGFloat change = size.height + 20 - self.height;
            self.height = size.height + 20;
            self.y = self.y - change;
        }];
    }
    return self;
}

/// 对某条评论进行回复
/// @param model 直接回复可以传nil
- (void)startInputWithRelationComment:(QX9_GCMomentCommentModel_MY7 * __nullable)model {
    self.relationComment = model;
    if (model) {
        self.inputTextView.module.placeholderLb.text = [NSString stringWithFormat:@"回复@%@", model.owner.nickname];
    }
    [self.inputTextView becomeFirstResponder];
}

/// 停止评论
- (void)stopInputComment {
    self.isNeedTrack = YES;
    self.emojiViewShow = NO;
    [self.inputTextView resignFirstResponder];
    [self.emojiView removeFromSuperview];
    self.relationComment = nil;
    self.inputTextView.module.placeholderLb.text = @"请输入评论";
    self.y = Screen_H - self.height - SafeArea_H;
    [self.emojBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_comment_emoj"] forState:UIControlStateNormal];
}

/// 评论成功
- (void)completeComment {
    [self stopInputComment];
    self.inputTextView.text = nil;
}

/// 提交评论
- (void)sendAction {
    
    if([self alertAuthentication]){
        [self.inputTextView resignFirstResponder];
        return;
    }
    
    if (self.inputTextView.text.length == 0) {
        return;
    }
    !self.addCommentHandler ?: self.addCommentHandler(self.inputTextView.text, self.relationComment);
}

/// 选择表情
- (void)emojAction {
    if (self.emojiViewShow) {
        self.emojiViewShow = NO;
        [self.emojBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_comment_emoj"] forState:UIControlStateNormal];
        [self.inputTextView becomeFirstResponder];
    } else {
        self.emojiViewShow = YES;
        [self.inputTextView resignFirstResponder];
        [self.superview addSubview:self.emojiView];
        self.y = Screen_H-self.emojiView.height-self.height-SafeArea_H;
        [self.emojBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_keyboard"] forState:UIControlStateNormal];
    }
}

#pragma mark - UITextViewDelegate

- (void)textViewDidBeginEditing:(UITextView *)textView {
    if (self.isNeedTrack) {
    }
    self.emojiViewShow = NO;
    [self.emojBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_comment_emoj"] forState:UIControlStateNormal];
}

- (void)textViewDidChange:(UITextView *)textView {
    if (textView.text.length) {
        [self.inputTextView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-108);
        }];
        [self.emojBtn mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-70);
        }];
        self.sendBtn.hidden = NO;
    } else {
        [self.inputTextView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-54);
        }];
        [self.emojBtn mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
        }];
        self.sendBtn.hidden = YES;
    }
    [self.emojiView update:self.inputTextView.text];
}

#pragma mark - YYTextKeyboardObserver
- (void)keyboardChangedWithTransition:(YYTextKeyboardTransition)transition {
    if (transition.toVisible) {
        self.y = Screen_H-transition.toFrame.size.height-self.height;
    } else {
        if (!self.emojiViewShow) {
            [self stopInputComment];
        }
    }
}

#pragma mark - GCEmojiViewDelegate
// 选中表情
- (void)emojiView:(QX9_GCEmojiView_MY7 *)emojiView didSelectEmojiString:(NSString *)emojiString {
    if (emojiString.length) {
//        self.headerView.textView.text = [NSString stringWithFormat:@"%@%@", self.headerView.textView.text, emojiString];
        [self.inputTextView insertText:emojiString];
    }
    CGPoint cursorPosition = [self.inputTextView caretRectForPosition:self.inputTextView.selectedTextRange.end].origin;
    if (cursorPosition.y < self.inputTextView.contentOffset.y) {
        [self.inputTextView setContentOffset:CGPointMake(0, cursorPosition.y)];
    } else {
        if ((cursorPosition.y+ self.inputTextView.font.lineHeight) >= self.inputTextView.height + self.inputTextView.contentOffset.y) {
            CGFloat offsetY = cursorPosition.y + self.inputTextView.font.lineHeight - self.inputTextView.height;
            [self.inputTextView setContentOffset:CGPointMake(0, offsetY)];
        }
    }

//    self.inputTextView.text = [NSString stringWithFormat:@"%@%@", self.inputTextView.text, emojiString];
//    [self.inputTextView scrollToBottom];
}

// 删除
- (void)deleteActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    [self.inputTextView deleteBackward];
}

// 发送
- (void)sendActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView {
    [self sendAction];
}

#pragma mark - Getter

- (UITextView *)inputTextView {
    if (!_inputTextView) {
        _inputTextView = [[UITextView alloc] init];
        _inputTextView.module.maxLenght = 100;
        _inputTextView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _inputTextView.layer.masksToBounds = YES;
        _inputTextView.layer.cornerRadius = 8.f;
        _inputTextView.textColor = GCColor_Text1;
        _inputTextView.delegate = self;
        _inputTextView.font = GCFont_Regular(14);
        _inputTextView.module.placeholderLb.text = @"请输入评论";
        _inputTextView.module.placeholderLb.font = GCFont_Regular(14);
        [_inputTextView removeConstraints:_inputTextView.constraints];
        _inputTextView.module.placeholderLb.textColor = [UIColor colorWithHexString:@"#DBDBDD"];
        [_inputTextView.module.placeholderLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.centerY.mas_equalTo(0);
            make.height.mas_equalTo(18);
        }];
        _inputTextView.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
            if (restriction == AFInputRestrictionOptionMaxLength) {
                MWToast.showMsg(@"只可输入100字哦");
            }
        };
        _inputTextView.textContainerInset = UIEdgeInsetsMake(7, 5, 2, 5);
    }
    return _inputTextView;
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_sendBtn setTitle:@"发送" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _sendBtn.titleLabel.font = GCFont_Regular(14);
        _sendBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _sendBtn.layer.cornerRadius = 8.0f;
        [_sendBtn addTarget:self action:@selector(sendAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}

- (UIButton *)emojBtn {
    if (!_emojBtn) {
        _emojBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_emojBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_comment_emoj"] forState:UIControlStateNormal];
        [_emojBtn addTarget:self action:@selector(emojAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _emojBtn;
}

- (QX9_GCEmojiView_MY7 *)emojiView; {
    if (!_emojiView) {
        CGFloat height = 250;
        _emojiView = [[QX9_GCEmojiView_MY7 alloc] initWithFrame:CGRectMake(0, Screen_H-SafeArea_H-height, Screen_W, height)];
        _emojiView.delegate = self;
        _emojiView.bgColor = GCColorFromString(@"#EEEDF0");
    }
    return _emojiView;
}


#pragma mark - 认证弹框提示
- (BOOL)alertAuthentication
{
    GCUserModel *user = MWCache.user;
    if(user.gender == GCGenderTypeFemale && !user.realAuth && !user.idAuth){
        
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"您还未完成认证" msg:@"完成真人认证和实名认证后才能聊天哦" leftTitle:@"暂不认证" leftAction:^(MWAlerter *alerter) {
            //[self.viewController.navigationController popViewControllerAnimated:YES];
            
        } rightTitle:@"去认证" rightAction:^(MWAlerter *alerter) {
            //[self dismissViewControllerAnimated:YES completion:nil];
            UIViewController* vc = [GCMineModuleService getMyAuthViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
            
        } hideWhenTouchOutside:NO];
       // maker.superView = self.view;
        [MWAlerter alertMaker:maker];
        return YES;
    }
    
    return NO;
   
}

@end
