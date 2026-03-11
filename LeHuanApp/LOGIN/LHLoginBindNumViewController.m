//
//  LHLoginBindNumViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHLoginBindNumViewController.h"

#import <AFModule/AFTimer.h>
#import "LeHuanApp-Swift.h"
#import "LHLoginInputView.h"

// 倒计时时间
static NSInteger const kbindPhoneCodeTimes = 60;

@interface LHLoginBindNumViewController ()<GCLoginInputViewDelegate>
/** 倒计时时间 */
@property (nonatomic, assign) NSInteger totalTimes;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 手机号文本 */
@property (nonatomic, strong) LHLoginInputView *phoneView;
/** 验证码文本 */
@property (nonatomic, strong) LHLoginInputView *codeView;
/** commit */
@property (nonatomic, strong) LHUniBtn *commitBtn;

/** 手机号 */
@property (nonatomic, strong) NSString *phone;

///地区区位码
@property (nonatomic, strong) NSString *regionCode;

@property (nonatomic, assign) NSInteger touchTime;// 防抖，点击时长间隔

/** 图形验证码失败次数 ，点击重新发送，清零*/
@property (nonatomic, assign) NSInteger nteErrorTime;

@property (nonatomic ,strong)UIImageView *loginTopBg;
@end

@implementation LHLoginBindNumViewController

- (void)viewDidLoad {
    [super viewDidLoad];
   
    [self fmakeTfunc:@"绑定手机号"];
    
    [self configSubviews];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];

    self.nteErrorTime = 0;
    
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
}

#pragma mark -- UI

-(void)configSubviews{

    [self configView];
    self.mainLab.text = @"绑定手机号";
    self.subLab.text = @"为了您的账号安全，建议您绑定手机号哦~";
    self.mainLab.hidden = YES;
    self.subLab.hidden = YES;
   
    
    self.regionCode = @"86";
    [self loginTopBg];
    [self setupNavBar];
    
    [self.view sendSubviewToBack:self.loginTopBg];
    
}
/// 配置导航栏按钮
- (void)setupNavBar {
    
    // 跳过按钮
    UIButton *rightBtn = [UIButton new];
    [rightBtn setTitle:@"跳过" forState:UIControlStateNormal];
    [rightBtn setTitleColor:Color(@"47,47,47") forState:UIControlStateNormal];
    rightBtn.titleLabel.font = Fnt(16);
    [rightBtn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    self.basenext = rightBtn;
    
}
#pragma mark -- lazy

- (UIImageView *)loginTopBg
{
    if (!_loginTopBg) {
        _loginTopBg = UIImageView.new;
        _loginTopBg.contentMode = UIViewContentModeScaleAspectFill;
//        _loginTopBg.image = image;
        _loginTopBg.backgroundColor = [UIColor whiteColor];
       // CGFloat height = fScreenWidth *0.96;
        [self.view addSubview:_loginTopBg];
        [_loginTopBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.bottom.offset(0);
           // make.height.equalTo(@(height));
        }];
    }
    return _loginTopBg;
}

- (LHLoginInputView *)phoneView {
    if (!_phoneView) {
        _phoneView = [[LHLoginInputView alloc] init];
        _phoneView.iconImgName = @"login_iphone_icon";
        _phoneView.placeholdString = @"填写手机号";
        _phoneView.nextBtnTitle = @"";
        _phoneView.isShowKB = YES;
        _phoneView.isNumberKB = YES;
        _phoneView.maxTextLength = 11;
        _phoneView.enableBtnLength = 11;
        _phoneView.isHideNextBtn = YES;
        _phoneView.clearBtnMarginRight = 32;
        _phoneView.delegate = self;
        _phoneView.isShowRegion = YES;

        // 下一步
        _phoneView.didLoginInputViewActionHandle = ^{
            

        };
        
        _phoneView.getRegionActBack = ^(UIButton * _Nonnull regionBtn) {
           
        };
        
        [self.view addSubview:_phoneView];
        [_phoneView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.subLab.mas_bottom).mas_offset(89);
        }];
    }
    return _phoneView;
}

- (LHLoginInputView *)codeView {
    if (!_codeView) {
        _codeView = [[LHLoginInputView alloc] init];
        _codeView.iconImgName = @"login_code_icon";
        _codeView.placeholdString = @"输入验证码";
        _codeView.nextBtnTitle = @"发送验证码";
        _codeView.maxTextLength = 6;
        _codeView.isNoCareInput = YES;
        _codeView.isNumberKB = YES;
        _codeView.delegate = self;
        // 下一步
        _codeView.didLoginInputViewActionHandle = ^{
            
            LHLog(@"下一步");
            self.nteErrorTime = 0;
            [self sendCodeClicked];
        };
        [self.view addSubview:_codeView];
        [_codeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.phoneView.mas_bottom).mas_offset(17);
        }];
    }
    return _codeView;
}
// 提交
-(LHUniBtn *)commitBtn{
    if (!_commitBtn) {
        _commitBtn = [[LHUniBtn alloc] initWithFrame:CGRectMake(0, 0, fScreenWidth-64, 56)];
        [_commitBtn setTitle:@"提交" forState:0];
        _commitBtn.corner = 25.0f;
        _commitBtn.enabled = NO;
        [_commitBtn setTitleColor:[UIColor whiteColor] forState:0];
        _commitBtn.titleLabel.font = Fnt(16);
        [_commitBtn addTarget:self action:@selector(commitClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_commitBtn];
        [_commitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.centerX.equalTo(self.view);
            make.height.mas_equalTo(56);
            make.top.mas_equalTo(self.codeView.mas_bottom).mas_offset(23);
        }];
    }
    return _commitBtn;
}

// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

#pragma mark -- action
// 提交
-(void)commitClicked:(UIButton *)button{
    self.phone = [self.phoneView getInputTextString];
    self.commitBtn.enabled = NO;
    [self requestBindPhone];
}

// 其他手机号绑定
-(void)otherPhoneBind{
    [self phoneView];
    [self codeView];
    [self commitBtn];
    self.totalTimes = kbindPhoneCodeTimes;
}
// 点击发送验证码
-(void)sendCodeClicked{
    self.phone = [self.phoneView getInputTextString];
    
}

// 倒计时
-(void)timerClicked{
    [self.codeView setNextBtnTitle:[NSString stringWithFormat:@"%ld秒",self.totalTimes]];
    [self.codeView setNextBtnEnable:NO];
    if (self.totalTimes == 0) {
        self.totalTimes = kbindPhoneCodeTimes;
        [self.codeView setNextBtnTitle:@"重新发送"];
        [self.timer invalidate];
        [self.codeView setNextBtnEnable:YES];
    }
    else{
        self.totalTimes --;
    }
    
}
// 跳过
-(void)rightClicked{
    LHLog(@"跳过");

}
// 返回
-(void)leftClicked{
    //退出登录
    [self.navigationController popToRootViewControllerAnimated:YES];
}
#pragma mark -- 接口
// 绑定手机号
-(void)requestBindPhone{
    
}

// 发送短信验证码
-(void)requestCodeWithValidate:(NSString *)validate{
   
}


#pragma mark -- GCLoginInputViewDelegate 代理
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(nonnull UIView *)view{
    // 手机号 或 验证码
    if ([view isEqual:self.phoneView] || [view isEqual:self.codeView]) {
        NSString *phone = [self.phoneView getInputTextString];
        NSString *code = [self.codeView getInputTextString];
        if (phone.length > 0 && code.length > 0) {
            self.commitBtn.enabled = YES;
        }
        else{
            self.commitBtn.enabled = NO;
        }
        // 验证码按钮，手机号有输入，且 不在倒计时内
        if (phone.length > 0 && (self.totalTimes == kbindPhoneCodeTimes) ) {
            [self.codeView setNextBtnEnable:YES];
        }
        else{
            [self.codeView setNextBtnEnable:NO];
        }
    }
    
}

@end

