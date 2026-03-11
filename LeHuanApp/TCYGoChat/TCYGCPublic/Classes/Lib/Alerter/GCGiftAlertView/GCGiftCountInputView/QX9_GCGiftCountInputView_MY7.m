//
//  GCGiftCountInputView.m
//  Pods
//
//  Created by HuanZheng on 2022/1/25.
//

#import "QX9_GCGiftCountInputView_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCGiftCountInputView_MY7 ()<UITextFieldDelegate>
//输入框
@property (nonatomic, strong) UITextField *inputView;
//确认按钮
@property (nonatomic, strong) UIButton *ensureBtn;
//输入最大值
@property (nonatomic, assign) NSUInteger maxLength;
@end

@implementation QX9_GCGiftCountInputView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.maxLength = 6;
        [self addSubview:self.inputView];
        [self addSubview:self.ensureBtn];
        [self.inputView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(7);
            make.bottom.mas_equalTo(-7);
            make.right.mas_equalTo(-70);
        }];
        [self.ensureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(44, 30));
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-16);
        }];
    }
    return self;
}

- (BOOL)becomeFirstResponder {
    return [self.inputView becomeFirstResponder];
}

/// 设置按钮名称
- (void)setEnsureBtnName:(NSString *)name {
    if (name.length == 0) {
        return;
    }
    [self.ensureBtn setTitle:name forState:UIControlStateNormal];
}

/// 确定点击事件
- (void)ensureAction {
    if (self.inputView.text.integerValue != 0) {
        !self.textDidInputHandler ?: self.textDidInputHandler(self.inputView.text);
    } else {
        MWToast.showMsg(@"送礼数量必须大于0");
    }
    [self.inputView resignFirstResponder];
    self.inputView.text = @"";
    [self removeFromSuperview];
}

#pragma mark - UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if (_maxLength == 0) {
        return YES;
    }
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    UITextRange *selectedRange = [textField markedTextRange];
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        if (string.length > 0) {
            if (textField.text.length >= _maxLength) {
                return NO;
            }
        }
    }
    return YES;
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    NSInteger existNum = text.length;
    if (existNum > self.maxLength) {
        textField.text = [text substringToIndex:self.maxLength];
    }
}

#pragma mark - Getter

- (UITextField *)inputView {
    if (!_inputView) {
        _inputView = [[UITextField alloc] init];
        NSMutableAttributedString *placeHolder = [[NSMutableAttributedString alloc] initWithString:@"请输入数量"];
        placeHolder.yy_color = [UIColor colorWithHexString:@"#DBDBDD"];
        placeHolder.yy_font = GCFont_Regular(14);
        _inputView.attributedPlaceholder = placeHolder;
        _inputView.font = GCFont_Regular(14);
        _inputView.textColor = GCColor_Text1;
        _inputView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _inputView.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 35)];
        _inputView.leftViewMode = UITextFieldViewModeAlways;
        _inputView.keyboardType = UIKeyboardTypeNumberPad;
        _inputView.layer.cornerRadius = 8.f;
        _inputView.delegate = self;
        [_inputView addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    }
    return _inputView;
}

- (UIButton *)ensureBtn {
    if (!_ensureBtn) {
        _ensureBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_ensureBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_ensureBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _ensureBtn.titleLabel.font = GCFont_Regular(14);
        _ensureBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _ensureBtn.layer.cornerRadius = 8.0f;
        [_ensureBtn addTarget:self action:@selector(ensureAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _ensureBtn;
}

@end
