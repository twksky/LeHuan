//
//  GCSettingRemarkNameController.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCSettingRemarkNameController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWDataSync+Extension.h>

#import "NSAttributedString+YYText.h"
#import "UIViewController+MWNavigation.h"

@interface QX9_GCSettingRemarkNameController_MY7 ()<UITextFieldDelegate>
@property (nonatomic, strong) UITextField *inputTextField;
@property (nonatomic, strong) UILabel *countLabel;
@property (nonatomic, assign) int maxLength;
@end

@implementation QX9_GCSettingRemarkNameController_MY7


- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.inputTextField becomeFirstResponder];

}

/// 初始化view相关
- (void)setupViews {
    self.view.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    
    self.navigationView.backgroundColor = UIColor.whiteColor;
    [self initNavigationItemWithTitle:@"备注名" backgroundColor:UIColor.whiteColor showLine:NO];
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setTitle:@"保存" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont_Regular(14);
    [rightBtn addTarget:self action:@selector(updateRemarkNameToServer) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    self.navigationItem.rightBarButtonItem = rightItem;
    
    [self.view addSubview:self.inputTextField];
    [self.inputTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10 + NaviBar_H);
        make.left.right.mas_equalTo(0);
        make.height.mas_equalTo(54);
    }];
    
    [self.view addSubview:self.countLabel];
    [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.top.equalTo(self.inputTextField.mas_bottom).offset(10);
    }];
}

/// 数据绑定
- (void)bindData {

    self.maxLength = 10;
    self.inputTextField.text = self.user.remarkName;
    self.countLabel.text = [NSString stringWithFormat:@"%zi/%d", self.inputTextField.text.length, self.maxLength];
}

/// 更新到服务器
- (void)updateRemarkNameToServer {
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            weakself.user.remarkName = weakself.inputTextField.text;
            MWDS_Sync(weakself.user, remarkName);
            MWToast.showMsg(@"设置成功");
            [weakself.navigationController popViewControllerAnimated:YES];
        }
    }] changeOtherUserSettingWithType:GCUserSettingType_RemarkName value:self.inputTextField.text targetId:self.user.userId];
}

/// 文本长度计算
- (NSInteger)displayLengthWithString:(NSString *)string {
    if (!string) return 0;
    
    __block NSInteger length = 0;
    [string enumerateSubstringsInRange:NSMakeRange(0, string.length) options:(NSStringEnumerationByComposedCharacterSequences) usingBlock:^(NSString * _Nullable substring, NSRange substringRange, NSRange enclosingRange, BOOL * _Nonnull stop) {
        length++;
    }];
    return length;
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
            if ([self displayLengthWithString:textField.text] >= _maxLength) {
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
    NSInteger existNum = [self displayLengthWithString:text];
    if (existNum > self.maxLength) {
        textField.text = [text substringToIndex:self.maxLength];
    }
    self.countLabel.text = [NSString stringWithFormat:@"%zi/%d",textField.text.length, self.maxLength];
}

#pragma mark - Getter

- (UITextField *)inputTextField {
    if (!_inputTextField) {
        _inputTextField = [[UITextField alloc] initWithFrame:CGRectZero];
        NSMutableAttributedString *placeHolder = [[NSMutableAttributedString alloc] initWithString:@"请输入备注名"];
        placeHolder.yy_color = GCColor_Text4;
        placeHolder.yy_font = GCFont_Regular(16);
        _inputTextField.attributedPlaceholder = placeHolder;
        _inputTextField.font = GCFont_Regular(16);
        _inputTextField.textColor = GCColor_Text1;
        _inputTextField.backgroundColor = UIColor.whiteColor;
        _inputTextField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 26, 54)];
        _inputTextField.leftViewMode = UITextFieldViewModeAlways;
        _inputTextField.delegate = self;
        [_inputTextField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    }
    return _inputTextField;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_Regular(14);
        _countLabel.textColor = GCColor_Text3;
        _countLabel.textAlignment = NSTextAlignmentRight;
    }
    return _countLabel;
}

@end
