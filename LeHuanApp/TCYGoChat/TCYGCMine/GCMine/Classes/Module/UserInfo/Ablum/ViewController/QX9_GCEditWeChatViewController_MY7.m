//
//  QX9_GCEditWeChatViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/4/19.
//

#import "QX9_GCEditWeChatViewController_MY7.h"
#import "GCPublic.h"
#import "UIView+SDCorner.h"
#import "TCYGCApi+Mine.h"
#import "IQKeyboardManager.h"
#import <AFModule/AFTextModule.h>
#import "NSString+Extension.h"
#import "UIView+Gradient.h"
#import "QX9_GCWeChatModel_MY7.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCEditWeChatViewController_MY7 ()<UITextFieldDelegate>
@property (nonatomic ,strong)UIImageView *loginTopBg;

@property (nonatomic, strong)UILabel *tipsLabel;
@property (nonatomic, strong)UILabel *tipsLabel2;
@property (nonatomic, strong)UITextField *editTF;
@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, strong)QX9_GCWeChatModel_MY7 *wechatModel;
@end

@implementation QX9_GCEditWeChatViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
   // self.hidesNavigationBar = YES;
    
    
   // self.title = @"微信号";
     [self setUpUI];
    [self initNavigationItemWithTitle:@"微信号" backgroundColor:[UIColor whiteColor] showLine:NO];
    
   // [self initNavigationItemWithTitle:@"微信号" backgroundColor:nil showLine:NO];
   //  self.navigationView.backgroundColor = [UIColor whiteColor];
  
    [self requestWeXinInfo];
}


- (void)setUpUI
{
    [self loginTopBg];
    [self.view addSubview:self.editTF];
    CGFloat topOffsetY = 0.45*Screen_H;
    
    if (Screen_H <= kiPhone6_H) {
        topOffsetY = 0.3*Screen_H;
    }
    
    [self.editTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topOffsetY);
        make.left.offset(28);
        make.right.offset(-28);
        make.height.equalTo(@(44));
    }];
    
    UIView *line = UIView.new;
    [self.view addSubview:line];
    line.backgroundColor = [UIColor colorWithHexString:@"#D6D3D6"];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.editTF.mas_bottom);
        make.left.right.equalTo(self.editTF);
        make.height.equalTo(@(1));
    }];
    
    [self.view addSubview:self.tipsLabel];
    [self.view addSubview:self.tipsLabel2];
    [self.view addSubview:self.enterBtn];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(line.mas_bottom).offset(16);
        make.left.offset(29);
        make.right.offset(-29);
    }];
    
    [self.tipsLabel2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsLabel.mas_bottom).offset(5);
        make.left.offset(29);
        make.right.offset(-29);
    }];
    
    CGFloat btnH = 48;
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsLabel2.mas_bottom).offset(50);
        make.left.offset(27);
        make.right.offset(-27);
        make.height.equalTo(@(btnH));
        //make.bottom.equalTo(self.mas_bottom).offset(-bottomY);
    }];
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
}




- (void)requestWeXinInfo
{
    WeakSelf(self);
    [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeDataClass:QX9_GCWeChatModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        if(!response.isSuccess){
            return;
        }
        self.wechatModel = response.data;
        [self updateView:self.wechatModel.account];
        
        
    }]linkGetUserAccount:MWCache.user.userId];
    
}


- (void)updateView:(NSString *)account
{
   // [self.editTF becomeFirstResponder];
    self.editTF.text = account;
    [self setEnterBtnEnable:self.editTF.text.length >0];
}
#pragma mark - getter

- (UIImageView *)loginTopBg
{
    if (!_loginTopBg) {
        _loginTopBg = UIImageView.new;
        _loginTopBg.contentMode = UIViewContentModeScaleToFill;
        _loginTopBg.userInteractionEnabled = YES;
        UIImage *image = [GCLoginModuleService imageNamed:@"login_top_bg"];
        _loginTopBg.image = image;
      //  CGFloat height = Screen_W *0.96;
        [self.view addSubview:_loginTopBg];
        [_loginTopBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.view.mas_top).offset(NaviBar_H);
            make.left.right.bottom.offset(0);
           // make.height.equalTo(@(height));
        }];
    }
    return _loginTopBg;
}


- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.font = GCFont(12);
       // _tipsLabel.textAlignment = NSTextAlignmentCenter;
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
       // _tipsLabel2.textAlignment = NSTextAlignmentCenter;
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
                                value:GCFont_Regular(12)
                                range:NSMakeRange(0, holderText.length)];
        _editTF.attributedPlaceholder = placeholder;
        
    }
    return _editTF;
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


- (void)setEnterBtnEnable:(BOOL)enable
{
    if(enable){
        self.enterBtn.userInteractionEnabled = YES;
        
        UIColor *color1 = GCColor_Main;
        UIColor *color2 = GCColor_Main;
        
        [self.enterBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
        
       // self.enterBtn.backgroundColor = GCColor_Main;
    }else{
        //#DBDBDB
        self.enterBtn.userInteractionEnabled = NO;
        UIColor *color1 = [UIColor colorWithHexString:@"#DBDBDB"];
        UIColor *color2 = [UIColor colorWithHexString:@"#DBDBDB"];
       // self.enterBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
        [self.enterBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    }
}


#pragma mark - actions
- (void)enterActions
{
    if(self.editTF.text.length > 20 || self.editTF.text.length < 6){
        MWToast.showMsg(@"请输入6-20位字符");
        return;
    }
    
    if ([NSString isHasChineseChar:self.editTF.text]) {
        MWToast.showMsg(@"微信号不能包含中文");
        return;
    }
    
    self.enterBtn.userInteractionEnabled = NO;
    [[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        self.enterBtn.userInteractionEnabled = YES;
        if(response.isSuccess){
            
            MWToast.showMsg(@"设置成功");
            //if(self.successHandler) self.successHandler();
           // if(self.cancelHandler) self.cancelHandler();
            if (self.successHandler) {
                self.successHandler();
            }
            [self.navigationController popViewControllerAnimated:YES];
            
        }
        
    }]linkSetUserAccount:self.editTF.text];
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

@end
