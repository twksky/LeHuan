//
//  LeHuanAppPwdViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/14.
//

#import "LHLoginPWDViewController.h"
#import "LHLoginCodeNumViewController.h"



#import "LHLoginRegisterInputView.h"
#import "LeHuanApp-Swift.h"

@interface LHLoginPWDViewController ()<GCRegisterInputViewDelegate>
/** 输入文本 */
//@property (nonatomic, strong) LHLoginInputView *inputView;

@property (nonatomic, strong) LHLoginRegisterInputView *inputView;
/** 跳过按钮 */
@property (nonatomic, strong) UIButton *rightBtn;

@property (nonatomic, strong) UIImageView *loginTopBg;
@property (nonatomic, strong) LHUniBtn *enterBtn;
@end

@implementation LHLoginPWDViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self fmakeTfunc:@"输入密码"];
    
    [self configSubviews];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
}
#pragma mark -- UI



-(void)configSubviews{
    
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"忘记密码" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    btn.titleLabel.font = Fnt(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;
    
    UIImageView *logoImgV = UIImageView.new;
    logoImgV.image = [UIImage imageNamed:@"AppLogo"];
    [self.view addSubview:logoImgV];
    [logoImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(SafeAreaTopHeight+30);
        make.width.height.equalTo(@(80));
        make.centerX.offset(0);
    }];
    logoImgV.corner = 24;
    [self.view addSubview:self.inputView];
    [self.inputView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(logoImgV.mas_bottom).mas_offset(32);
        make.left.right.mas_equalTo(self.view);
        make.height.mas_equalTo(48);
    }];
    
    
    [self.view addSubview:self.enterBtn];
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.inputView.mas_bottom).mas_offset(20);
        make.left.offset(40);
        make.right.offset(-40);
        make.height.mas_equalTo(44);
    }];
    
    [self updateBtnStatus];
}

#pragma mark -- lazy



- (UIImageView *)loginTopBg
{
    if (!_loginTopBg) {
        _loginTopBg = UIImageView.new;
        _loginTopBg.contentMode = UIViewContentModeScaleAspectFill;
        _loginTopBg.userInteractionEnabled = YES;
        _loginTopBg.backgroundColor = [UIColor whiteColor];
//        UIImage *image = Img(@"login_top_bg"];
//        _loginTopBg.image = image;
      //  CGFloat height = fScreenWidth *0.96;
        [self.view addSubview:_loginTopBg];
        [_loginTopBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.bottom.offset(0);
           // make.height.equalTo(@(height));
        }];
    }
    return _loginTopBg;
}



- (LHLoginRegisterInputView *)inputView {
    if (!_inputView) {
        _inputView = [[LHLoginRegisterInputView alloc] init];
        _inputView.placeholdString = [NSString stringWithFormat:@"请输入密码"];
        _inputView.maxTextLength = 12;
        _inputView.delegate = self;
        [_inputView setKeyboardType:UIKeyboardTypeDefault];
        _inputView.isSecretKB = YES;
    
        _inputView.corner = 24;
    }
    return _inputView;
}

- (LHUniBtn *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = [[LHUniBtn alloc] init];
        [_enterBtn addTarget:self action:@selector(enterActions) forControlEvents:UIControlEventTouchUpInside];
       
        [_enterBtn setTitle:@"登录" forState:UIControlStateNormal];
        _enterBtn.titleLabel.font = Fnt(16);
        _enterBtn.corner = 22;

    }
    return _enterBtn;
}

#pragma mark -- action
// 忘记密码
-(void)rightClicked{
    LHLoginCodeNumViewController *vc = [LHLoginCodeNumViewController new];
    vc.phone = [self.accountNum longLongValue];
    vc.isResetPwd = YES;
    [self.navigationController pushViewController:vc animated:YES];
}

//返回事件
- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

// 登录
-(void)requestLogin{
    // 关闭键盘
    [self.view endEditing:YES];
   
}


#pragma mark - GCRegisterInputViewDelegate
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view
{
    [self updateBtnStatus];
}


- (void)updateBtnStatus
{
    if([self.inputView getInputTextString].length <= 5){
        self.enterBtn.enabled = NO;
        
    }else{
        self.enterBtn.enabled = YES;
    }
}

- (void)enterActions
{
    [self requestLogin];
}


@end
