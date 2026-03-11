//
//  QX9_EditWeiChatAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/9.
//

#import "QX9_GCEditWeiChatAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+SDCorner.h"
#import "TCYGCApi+Mine.h"
#import "IQKeyboardManager.h"
#import <AFModule/AFTextModule.h>

@interface QX9_GCEditWeiChatAlertView_MY7 ()<UITextFieldDelegate>

@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIButton *closeBtn;
@property (nonatomic, strong)UILabel *tipsLabel;
@property (nonatomic, strong)UILabel *tipsLabel2;
@property (nonatomic, strong)UITextField *editTF;
@property (nonatomic, strong)UIButton *enterBtn;


@end

@implementation QX9_GCEditWeiChatAlertView_MY7

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
}

- (instancetype)init
{
    self = [super init];
    if(self){
        self.backgroundColor = UIColor.whiteColor;
        [self setupView];
    }
    return self;
}

- (void)setupView
{
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    [IQKeyboardManager sharedManager].enable = NO;
    
    CGFloat titleTopY = 15;
    CGFloat titleH = 16;
    CGFloat tip_title_Y = 5;
    CGFloat tipH = 12;;
    CGFloat tip_tip_Y = 10;
    
    CGFloat tf_tips_Y = 15;
    CGFloat tfH = 44;
    
    CGFloat btn_tf_y = 30;
    CGFloat btnH = 44;
    CGFloat bottomY = 20;
    
    UIView *superView = self;
    
    [superView addSubview:self.titleLabel];
    [superView addSubview:self.closeBtn];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(titleTopY);
        make.left.right.equalTo(@(0));
        make.height.equalTo(@(titleH));
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.right.equalTo(superView.mas_right).offset(-15);
    }];
    
    [superView addSubview:self.tipsLabel];
    [superView addSubview:self.tipsLabel2];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(tip_title_Y);
        make.left.right.equalTo(superView);
       // make.height.equalTo(@(tipH));
    }];
    
    [self.tipsLabel2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsLabel.mas_bottom).offset(tip_tip_Y);
        make.left.right.equalTo(superView);
       // make.height.equalTo(@(tipH));
    }];
    
    [superView addSubview:self.editTF];
    [self.editTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsLabel2.mas_bottom).offset(tf_tips_Y);
        make.left.equalTo(superView.mas_left).offset(15);
        make.right.equalTo(superView.mas_right).offset(-15);
        make.height.equalTo(@(tfH));
    }];
    
    UIView *line = UIView.new;
    [superView addSubview:line];
    line.backgroundColor = GCColor_Line;
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.editTF.mas_bottom);
        make.left.right.equalTo(self.editTF);
        make.height.equalTo(@(1));
    }];
    
    [superView addSubview:self.enterBtn];
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.editTF.mas_bottom).offset(btn_tf_y);
        make.left.equalTo(superView.mas_left).offset(20);
        make.right.equalTo(superView.mas_right).offset(-20);
        make.height.equalTo(@(btnH));
        //make.bottom.equalTo(self.mas_bottom).offset(-bottomY);
    }];
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    
    //[self layoutIfNeeded];
    
    
    //CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height+bottomY;
    CGFloat height = titleTopY +titleH +tip_title_Y+tipH+tip_tip_Y+tipH+tf_tips_Y+tfH+btn_tf_y+btnH+bottomY;

    self.frame = CGRectMake(0, Screen_H-height, Screen_W, height);
    
    [self viewTopCornerRadius:16 borderColor:nil];
    
    [self addKeyboardObserver];
    
    

   
}




- (void)setEnterBtnEnable:(BOOL)enable
{
    if(enable){
        self.enterBtn.userInteractionEnabled = YES;
        self.enterBtn.backgroundColor = GCColor_Main;
    }else{
        self.enterBtn.userInteractionEnabled = NO;
        self.enterBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
    }
}


- (void)updateView:(NSString *)account
{
    [self.editTF becomeFirstResponder];
    self.editTF.text = account;
    
    [self setEnterBtnEnable:self.editTF.text.length >0];
}

#pragma mark - 键盘监听

- (void)addKeyboardObserver
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
}


- (void)keyboardWillShow:(NSNotification *)notification {

    double animationTimes = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    CGRect keyboardFrame = [notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    
    CGFloat _maxY = UIScreen.mainScreen.bounds.size.height - self.frame.size.height - keyboardFrame.size.height;
    if (self.frame.origin.y > _maxY) {
        CGRect frame = self.frame;
        frame.origin.y = _maxY;
        [UIView animateWithDuration:animationTimes animations:^{
            self.frame = frame;
        }];
    }
}

/// 收起键盘
- (void)keyboardWillHide:(NSNotification *)notification {
    double animationTimes = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    CGFloat _maxY = UIScreen.mainScreen.bounds.size.height - self.frame.size.height;
    if (self.frame.origin.y > _maxY) {
        CGRect frame = self.frame;
        frame.origin.y = _maxY;
        [UIView animateWithDuration:animationTimes animations:^{
            self.frame = frame;
        }];
    }
}

#pragma mark - getter
- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.text = @"微信号";
    }
    return _titleLabel;
}

- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.font = GCFont(12);
        _tipsLabel.textAlignment = NSTextAlignmentCenter;
        _tipsLabel.textColor = GCColor_Text3;
        _tipsLabel.text = @"微信号仅支持6-20个字母、数字、下划线、减号自由组合";
        _tipsLabel.numberOfLines = 0;
        
    }
    return _tipsLabel;
}

- (UILabel *)tipsLabel2
{
    if(!_tipsLabel2){
        _tipsLabel2 = UILabel.new;
        _tipsLabel2.font = GCFont(12);
        _tipsLabel2.textAlignment = NSTextAlignmentCenter;
        _tipsLabel2.textColor = UIColor.redColor;
        _tipsLabel2.text = @"平台将严厉打击虚假微信号，一经发现将严肃处理!!";
        _tipsLabel2.numberOfLines = 0;
    }
    return _tipsLabel2;
}

/** editTF */
-(UITextField *)editTF{
    if (!_editTF) {
        _editTF = [UITextField new];
        _editTF.textColor = GCColor_Text1;
        _editTF.font = GCFont_Regular(16);
        _editTF.delegate = self;
        _editTF.tintColor = GCColor_Text1;// 光标颜色
        _editTF.module.restrictOption = AFInputRestrictionOptionNotSpecialChar | AFInputRestrictionOptionNotChinese | AFInputRestrictionOptionNotEmoji;
        
        [_editTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        NSString *holderText = @"请填写个人微信号码";
        NSMutableAttributedString *placeholder = [[NSMutableAttributedString alloc] initWithString:holderText];
        [placeholder addAttribute:NSForegroundColorAttributeName
                                value:GCColor_Text4
                                range:NSMakeRange(0, holderText.length)];
        [placeholder addAttribute:NSFontAttributeName
                                value:GCFont_Regular(16)
                                range:NSMakeRange(0, holderText.length)];
        _editTF.attributedPlaceholder = placeholder;
        
    }
    return _editTF;
}

- (UIButton *)closeBtn
{
    if(!_closeBtn){
        _closeBtn = UIButton.new;
        [_closeBtn setImage:[GCMineModuleService imageNamed:@"common_close"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeView) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        [_enterBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_enterBtn addTarget:self action:@selector(enterActions) forControlEvents:UIControlEventTouchUpInside];
        _enterBtn.titleLabel.font = GCFont_Regular(16);
    }
    return _enterBtn;
}


//- (void)becomeFirstRes
//{
//    [self.editTF becomeFirstResponder];
//}
#pragma mark - actions

- (void)enterActions
{
    if(self.editTF.text.length > 20 || self.editTF.text.length < 6){
        MWToast.showMsg(@"请输入6-20位字符");
        return;
    }
    self.enterBtn.userInteractionEnabled = NO;
    [[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        self.enterBtn.userInteractionEnabled = YES;
        if(response.isSuccess){
            
            MWToast.showMsg(@"设置成功");
            if(self.successHandler) self.successHandler();
            if(self.cancelHandler) self.cancelHandler();
            
        }
        
    }]linkSetUserAccount:self.editTF.text];
}

- (void)closeView
{
    if(self.cancelHandler) self.cancelHandler();
}
#pragma mark -- 代理UITextFieldDelegate

- (void)textFieldDidChange:(UITextField *)textField
{
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    [self setEnterBtnEnable:text.length > 0];
    
}
//- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
//
//    return YES;
//}

@end
