//
//  GCFamilySettingAddCoinView.m
//  GCIM
//
//  Created by HuanZheng on 2022/5/12.
//

#import "QX9_GCFamilySettingAddCoinView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AFTextModule.h"
#import <YYText/YYText.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <IQKeyboardManager/IQKeyboardManager.h>

@interface QX9_GCFamilySettingAddCoinView_MY7 ()<YYTextKeyboardObserver>
//蒙版
@property (nonatomic, strong) UIView *maskView;
//内容容器
@property (nonatomic, strong) UIView *contentView;
//标题
@property (nonatomic, strong) UILabel *titlelabel;
//文本输入
@property (nonatomic, strong) UITextField *textField;
//确认
@property (nonatomic, strong) UIButton *okBtn;
@end

@implementation QX9_GCFamilySettingAddCoinView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.maskView];
        [self.maskView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.contentView];
        [self.contentView addSubview:self.titlelabel];
        [self.titlelabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.top.mas_equalTo(16);
            make.height.mas_equalTo(22);
        }];
        [self.contentView addSubview:self.textField];
        [self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(48);
            make.left.mas_equalTo(20);
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(46);
        }];
        [self.contentView addSubview:self.okBtn];
        [self.okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(110);
            make.left.mas_equalTo(20);
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(44);
        }];
        [[YYTextKeyboardManager defaultManager] addObserver:self];
        [IQKeyboardManager sharedManager].enable = NO;
        [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    }
    return self;
}

- (void)hide {
    [self.textField resignFirstResponder];
    [self removeFromSuperview];
}

+ (instancetype)showWithNum:(NSInteger)num {
    QX9_GCFamilySettingAddCoinView_MY7 *view = [[QX9_GCFamilySettingAddCoinView_MY7 alloc] initWithFrame:[UIScreen mainScreen].bounds];
    [[GCModuleService getKeyWindow] addSubview:view];
    [view.textField becomeFirstResponder];
    view.textField.text = num > 0 ? @(num).stringValue : @"";
    return view;
}

- (void)okAction {
    !self.inputTextHandler ?: self.inputTextHandler(self.textField.text);
}

- (void)tapAction {
    [self hide];
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    NSInteger existNum = text.length;
    if (existNum > 6) {
        textField.text = [text substringToIndex:6];
    }
    if ([text integerValue] == 0) {
        textField.text = @"";
    }
    self.okBtn.enabled = [textField.text integerValue] > 0 && [textField.text integerValue] < 1000000;
}

#pragma mark - YYTextKeyboardObserver
- (void)keyboardChangedWithTransition:(YYTextKeyboardTransition)transition {
    if (transition.toVisible) {
        self.contentView.height = 170;
        self.contentView.y = Screen_H-transition.toFrame.size.height-self.contentView.height;
    } else {
        self.contentView.height = 170 + SafeArea_H;
        self.contentView.y = Screen_H-self.contentView.height-SafeArea_H;
    }
}

#pragma mark - Getter

- (UIView *)maskView {
    if (!_maskView) {
        _maskView = [[UIView alloc] init];
        _maskView.backgroundColor = [UIColor colorWithHexString:@"#000000" alpha:0.1];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [_maskView addGestureRecognizer:tapGesture];
    }
    return _maskView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H-170, Screen_W, 170)];
        _contentView.backgroundColor = UIColor.whiteColor;
        [_contentView roundCornerRadius:@[@16, @0, @0, @16]];
    }
    return _contentView;
}

- (UILabel *)titlelabel {
    if (!_titlelabel) {
        _titlelabel = [[UILabel alloc] init];
        _titlelabel.font = GCFont_Regular(11);
        _titlelabel.textColor = GCColor_Text4;
        _titlelabel.textAlignment = NSTextAlignmentLeft;
        _titlelabel.text = @"塞钱进红包";
    }
    return _titlelabel;
}

- (UITextField *)textField {
    if (!_textField) {
        _textField = [[UITextField alloc] init];
        _textField.keyboardType = UIKeyboardTypeNumberPad;
        _textField.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _textField.layer.masksToBounds = YES;
        _textField.layer.cornerRadius = 8.f;
        _textField.textColor = GCColor_Red;
        _textField.font = GCFont_GilroyBold(18);
        _textField.module.maxLenght = 6;
        _textField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 44)];
        _textField.leftViewMode = UITextFieldViewModeAlways;
        [_textField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        UILabel *label = [[UILabel alloc] init];
        label.textColor = GCColor_Text4;
        label.text = @"金币";
        label.font = GCFont_Regular(14);
        label.textAlignment = NSTextAlignmentRight;
        [_textField addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-10);
        }];
    }
    return _textField;
}

- (UIButton *)okBtn {
    if (!_okBtn) {
        _okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_okBtn setTitle:@"确认支付" forState:UIControlStateNormal];
        [_okBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _okBtn.titleLabel.font = GCFont_Regular(16);
        UIImage *normalImg = [UIImage imageWithColor:GCColor_Red];
        [_okBtn setBackgroundImage:normalImg forState:UIControlStateNormal];
        UIImage *disableImg = [UIImage imageWithColor:[UIColor colorWithHexString:@"#F53A67" alpha:0.3]];
        [_okBtn setBackgroundImage:disableImg forState:UIControlStateDisabled];
        _okBtn.layer.cornerRadius = 10.0f;
        _okBtn.layer.masksToBounds = YES;
        _okBtn.enabled = NO;
        [_okBtn addTarget:self action:@selector(okAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _okBtn;
}

@end
