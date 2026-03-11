//
//  GCFamilySettingRedPackView.m
//  GCIM
//
//  Created by HuanZheng on 2022/5/12.
//

#import "QX9_GCFamilySettingRedPackView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AFTextModule.h"
#import <YYText/YYText.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "NSString+Extension.h"

#define MAX_ATTACH_LENGTH  20

@interface QX9_GCFamilySettingRedPackView_MY7 ()<YYTextKeyboardObserver>
//蒙版
@property (nonatomic, strong) UIView *maskView;
//内容容器
@property (nonatomic, strong) UIView *contentView;
//标题
@property (nonatomic, strong) UILabel *titlelabel;
//金币输入
@property (nonatomic, strong) UITextField *textField;
//附言
@property (nonatomic, strong) UITextField *attachTextField;
//确认
@property (nonatomic, strong) UIButton *okBtn;
//附言输入文字数
@property (nonatomic, strong) UILabel *inputNumLabel;
//红包设置无人可领提示
@property (nonatomic, strong) UILabel *warningLabel;
@end

@implementation QX9_GCFamilySettingRedPackView_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
}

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
        [self.contentView addSubview:self.okBtn];
        [self.okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(9);
            make.right.mas_equalTo(-12);
            make.size.mas_equalTo(CGSizeMake(50, 30));
        }];
        [self.contentView addSubview:self.textField];
        [self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(48);
            make.left.mas_equalTo(20);
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(46);
        }];
        [self.contentView addSubview:self.attachTextField];
        [self.attachTextField mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(104);
            make.left.mas_equalTo(20);
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(46);
        }];
        [self.contentView addSubview:self.warningLabel];
        [self.warningLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.top.equalTo(self.attachTextField.mas_bottom).offset(10);
            make.height.mas_equalTo(16);
        }];
        [self.contentView addSubview:self.inputNumLabel];
        [self.inputNumLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-20);
            make.top.equalTo(self.attachTextField.mas_bottom).offset(10);
            make.height.mas_equalTo(16);
        }];
        [[YYTextKeyboardManager defaultManager] addObserver:self];
        [IQKeyboardManager sharedManager].enable = NO;
        [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    }
    return self;
}

/// 隐藏
- (void)hide {
    [self.textField resignFirstResponder];
    [self removeFromSuperview];
}

/// 吊起弹窗
/// @param num 单个红包数值
/// @param attach 附言
/// @param totalNum 总数
+ (instancetype)showWithNum:(NSInteger)num attach:(NSString *_Nullable)attach totalNum:(NSInteger)totalNum {
    QX9_GCFamilySettingRedPackView_MY7 *view = [[QX9_GCFamilySettingRedPackView_MY7 alloc] initWithFrame:[UIScreen mainScreen].bounds];
    view.totalNum = totalNum;
    [[GCModuleService getKeyWindow] addSubview:view];
    view.textField.text = num > 0 ? @(num).stringValue : @"";
    view.attachTextField.text = attach;
    view.okBtn.enabled = num > 0;
    [view updateWarningLabelText:num];
    view.inputNumLabel.text = [NSString stringWithFormat:@"%ld/%d", [NSString getStringLengthWithString:attach], MAX_ATTACH_LENGTH];
    return view;
}

/// 保存
- (void)okAction {
    !self.didEditHandler ?: self.didEditHandler(self.textField.text, self.attachTextField.text);
}

/// 点击蒙层
- (void)tapAction {
    [self hide];
}

/// 更新提示语
- (void)updateWarningLabelText:(int)inputNum {
    if (inputNum == 0) {
        self.warningLabel.hidden = YES;
        return;
    }
    self.warningLabel.hidden = NO;
    if (inputNum <= self.totalNum) {
        self.warningLabel.text = [NSString stringWithFormat:@"预计还能有 %lld 个人领到红包", self.totalNum/inputNum];
    } else {
        NSString *text = @"预计还能有 0 个人领到红包：红包池内不足1人领取";
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:@"预计还能有 0 个人领到红包：红包池内不足1人领取"];
        [attr yy_setColor:GCColor_Red range:[text rangeOfString:@"0"]];
        [attr yy_setColor:GCColor_Red range:[text rangeOfString:@"红包池内不足1人领取"]];
        self.warningLabel.attributedText = attr;
    }
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    NSInteger existNum = [NSString getStringLengthWithString:text];
    if (textField == self.textField) {
        if (text.integerValue == 0) {
            textField.text = @"";
        }
        self.okBtn.enabled = [textField.text integerValue] > 0 && [textField.text integerValue] < 100000;
        [self updateWarningLabelText:text.intValue];
    } else if (textField == self.attachTextField) {
        self.inputNumLabel.text = [NSString stringWithFormat:@"%ld/%d", existNum, MAX_ATTACH_LENGTH];
    }
}

#pragma mark - YYTextKeyboardObserver
- (void)keyboardChangedWithTransition:(YYTextKeyboardTransition)transition {
    if (transition.toVisible) {
        self.contentView.height = 198;
        self.contentView.y = Screen_H-transition.toFrame.size.height-self.contentView.height;
    } else {
        self.contentView.height = 198 + SafeArea_H;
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
        _contentView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H-198-SafeArea_H, Screen_W, 198+SafeArea_H)];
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
        _titlelabel.text = @"红包设置";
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
        _textField.module.maxLenght = 5;
        _textField.module.restrictOption = AFInputRestrictionOptionOnlyNumber;
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:@"输入金币"];
        attr.yy_font = GCFont_Regular(14);
        attr.yy_color = GCColor_Text4;
        _textField.attributedPlaceholder = attr;
        _textField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 44)];
        _textField.leftViewMode = UITextFieldViewModeAlways;
        [_textField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        UILabel *label = [[UILabel alloc] init];
        label.textColor = GCColor_Text4;
        label.text = @"单个红包金币";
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

- (UITextField *)attachTextField {
    if (!_attachTextField) {
        _attachTextField = [[UITextField alloc] init];
        _attachTextField.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _attachTextField.layer.masksToBounds = YES;
        _attachTextField.layer.cornerRadius = 8.f;
        _attachTextField.textColor = GCColor_Text1;
        _attachTextField.font = GCFont_Regular(14);
        _attachTextField.module.maxLenght = MAX_ATTACH_LENGTH;
        _attachTextField.placeholder = @"附言";
        _attachTextField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 44)];
        _attachTextField.leftViewMode = UITextFieldViewModeAlways;
        [_attachTextField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        @weakify(self);
        _attachTextField.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
            @strongify(self);
            if (restriction == AFInputRestrictionOptionMaxLength) {
                self.inputNumLabel.text = [NSString stringWithFormat:@"%d/%d", MAX_ATTACH_LENGTH, MAX_ATTACH_LENGTH];
            }
        };
    }
    return _attachTextField;
}

- (UIButton *)okBtn {
    if (!_okBtn) {
        _okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_okBtn setTitle:@"保存" forState:UIControlStateNormal];
        [_okBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _okBtn.titleLabel.font = GCFont_Regular(14);
        UIImage *normalImg = [UIImage imageWithColor:GCColor_Red];
        [_okBtn setBackgroundImage:normalImg forState:UIControlStateNormal];
        UIImage *disableImg = [UIImage imageWithColor:[UIColor colorWithHexString:@"#F53A67" alpha:0.3]];
        [_okBtn setBackgroundImage:disableImg forState:UIControlStateDisabled];
        _okBtn.layer.cornerRadius = 8.0f;
        _okBtn.layer.masksToBounds = YES;
        _okBtn.enabled = NO;
        [_okBtn addTarget:self action:@selector(okAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _okBtn;
}

- (UILabel *)inputNumLabel {
    if (!_inputNumLabel) {
        _inputNumLabel = [[UILabel alloc] init];
        _inputNumLabel.font = GCFont_Regular(11);
        _inputNumLabel.textColor = GCColor_Text4;
        _inputNumLabel.textAlignment = NSTextAlignmentRight;
        _inputNumLabel.text = [NSString stringWithFormat:@"0/%d", MAX_ATTACH_LENGTH];
    }
    return _inputNumLabel;
}

- (UILabel *)warningLabel {
    if (!_warningLabel) {
        _warningLabel = [[UILabel alloc] init];
        _warningLabel.font =  GCFont_Regular(11);
        _warningLabel.textColor = GCColor_Text4;
        _warningLabel.textAlignment = NSTextAlignmentLeft;
        _warningLabel.text = @"预计还能有 0 个人领到红包：红包池内不足1人领取";
        _warningLabel.hidden = YES;
    }
    return _warningLabel;
}

@end
