//
//  LHLoginCodeNumViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHLoginCodeNumViewController.h"

#import <AFModule/AFTimer.h>


#import "LHLoginResetPWDViewController.h"
#import "LHLoginRegisterInputView.h"

#import "LeHuanApp-Swift.h"
#import <NerdyUI.h>
#import "LeHuanApp-Swift.h"

// 倒计时时间
static NSInteger const kloginCodeTimes = 60;

@interface LHLoginCodeNumViewController ()<GCRegisterInputViewDelegate>
/** 输入文本 */

@property (nonatomic, strong) LHLoginRegisterInputView *inputView;

/** 倒计时时间 */
@property (nonatomic, assign) NSInteger totalTimes;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 验证码 */
@property (nonatomic, strong) NSString *code;

@property (nonatomic ,strong)UIImageView *loginTopBg;

@property (nonatomic, strong)UIButton *codeBtn;

@end

@implementation LHLoginCodeNumViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self fmakeTfunc:@"手机号登录"];
    [self configView];
    
    [self configSubviews];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
}
#pragma mark -- UI

-(void)configOldSubviews{
    
    [self loginTopBg];
    
    self.mainLab.text = @"输入验证码";
    
    CGFloat topOffsetY = 0.45*fScreenHeight;
    
    if (fScreenHeight <= 667) {
        topOffsetY = 0.3*fScreenHeight;
    }
    
    [self.mainLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topOffsetY);
        make.left.mas_equalTo(32);
        make.right.mas_equalTo(-32);
        make.height.mas_equalTo(42);
    }];
   
    self.subLab.text = @"验证码已发送至您的手机";
    
    
    [self.subLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainLab.mas_bottom).mas_offset(4);
        make.left.mas_equalTo(32);
        make.right.mas_equalTo(-32);
        make.height.mas_equalTo(20);
    }];
    

    self.totalTimes = kloginCodeTimes;
    
    [self inputView];
    
    [self.view sendSubviewToBack:self.loginTopBg];
}

-(void)configSubviews{
    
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
    
    
    [self.view addSubview:self.codeBtn];
    
    CGFloat codeBtnH = 28;
    [self.codeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.inputView.mas_centerY);
        make.right.equalTo(self.view.mas_right).offset(-50);
        make.width.equalTo(@(90));
        make.height.equalTo(@(codeBtnH));
    }];
    _codeBtn.corner = codeBtnH/2.0f;
    self.totalTimes = kloginCodeTimes;
    
}

#pragma mark -- lazy


- (UIImageView *)loginTopBg
{
    if (!_loginTopBg) {
        _loginTopBg = UIImageView.new;
        _loginTopBg.contentMode = UIViewContentModeScaleAspectFill;
        _loginTopBg.userInteractionEnabled = YES;
        _loginTopBg.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:_loginTopBg];
        [_loginTopBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.bottom.offset(0);
        }];
    }
    return _loginTopBg;
}

- (LHLoginRegisterInputView *)inputView {
    if (!_inputView) {
        _inputView = [[LHLoginRegisterInputView alloc] init];
        _inputView.placeholdString = [NSString stringWithFormat:@"请输入验证码"];
        _inputView.maxTextLength = 6;
        _inputView.delegate = self;
        _inputView.corner = 24;
    }
    return _inputView;
}

// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

- (UIButton *)codeBtn
{
    if (!_codeBtn) {
        _codeBtn = UIButton.new;
        _codeBtn.titleLabel.font = Fnt(13);
        _codeBtn.backgroundColor = Color(@"#15b4ff");
        [_codeBtn addTarget:self action:@selector(codeActions) forControlEvents:UIControlEventTouchUpInside];
        [_codeBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_codeBtn setTitle:@"发送验证码" forState:UIControlStateNormal];
    }
    return _codeBtn;
}

#pragma mark -- input代理GCLoginInputViewDelegate
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(nonnull UIView *)view{
    LHLog(@"%@",text);
    if (text.length == 6) {
        self.code = text;
        // 重置密码需要提前检验验证码
        if (self.isResetPwd) {
            [self requestValidateCodeWithCode:self.code];
        }else{
            // 登录接口
            [self requestLogin];
        }
       
    }
}
-(void)regionSelert:(UIButton *)button{
    
    
}

#pragma mark -- 接口
// 发送短信验证码
-(void)requestCodeWithValidate:(NSString *)validate{
   
}

// 登录
-(void)requestLogin{
    
//    4-200-{"user":{"id":2012378,"account":"2998824","ut":1,"status":1,"revoked":1,"riskStatus":1,"mute":1,"birthDay":-62135596800000,"phone":16000000000,"isNew":true,"vip":{},"wealth":{"level":1,"name":"初露锋芒","nextLevelExp":300},"charm":{"level":1,"name":"谈笑风生","fName":"出水芙蓉","nextLevelExp":300},"phoneAuth":true,"registerTime":1736333010000,"noNew":-62135510400000,"appID":3003,"inviteCode":"LHIGX9W","avatarFrame":{},"bubbleFrame":{}},"authKey":160560141042104575,"register":true,"offlineTime":-62135596800000,"deviceInfo":{},"loginTime":1736333010138}
    
    LoginArg *sdb = [LoginArg new];
    sdb.loginType = GCLoginType_PhoneCode;
    sdb.cellphone = [self.inputView getInputTextString].intValue;
    sdb.code = [self.inputView getInputTextString];;
    sdb.deviceInfo = [LHSocketTool deviceInfoFunc];
    sdb.package = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleIdentifier"];
    sdb.appId = 3003;
    
    NSString *ps = sdb.yy_modelToJSONString;
    
    [OCSocketTool send4WithDataString:ps success:^(NSString * result) {
        
        GCLoginReplyModel *model = [GCLoginReplyModel yy_modelWithJSON:result];
        
        if (model.user.isPerfectInfo) {
            //首页
            Global_Login_Status = Global_Login_Status_Type_User_6_Succuss;
            [LHCache lh_config_loginWithModel:model];
            [LHAccountManager lh_config_login:result];
            [[FLoginTool shared] swift_flogin];

        }else{
            //
            LHLoginCompletViewController *vc = [LHLoginCompletViewController new];
            vc.userModel = model;
            [self.navigationController pushViewController:vc animated:YES];
        }
        
    } failure:^(NSString * result) {
        [Global_lh_Current_VC.view showmsg:result];
    }];
}

// 检验验证码
-(void)requestValidateCodeWithCode:(NSString *)code{
    //请求//25
}

#pragma mark -- action


- (void)codeActions
{

    SendCodeArg *sdb = [SendCodeArg new];
    sdb.codeType = GCSMSCodeType_LoginOrRegister;
    sdb.key = Str(self.phone);
    sdb.verify = nil;
    sdb.appId = 3003;
    
    NSString *ps = sdb.yy_modelToJSONString;
    
    [OCSocketTool send3WithDataString:ps success:^(NSString * result) {

//        SendCodeReply *model = [SendCodeReply yy_modelWithJSON:result];
        
        [self.timer fire];
        
    } failure:^(NSString * result) {
        [Global_lh_Current_VC.view showmsg:result];
    }];
    
}

- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

// 倒计时
-(void)timerClicked{
    [self setNextBtnTitle:[NSString stringWithFormat:@"%ld秒",self.totalTimes]];
    self.codeBtn.userInteractionEnabled = NO;
   
    if (self.totalTimes == 0) {
        self.totalTimes = kloginCodeTimes;
        [self setNextBtnTitle:@"重新发送"];
        [self.timer invalidate];
        self.codeBtn.userInteractionEnabled = YES;
       
    }
    else{
        self.totalTimes --;
    }
}


- (void)setNextBtnTitle:(NSString *)text
{
    [self.codeBtn setTitle:text forState:UIControlStateNormal];
}

@end

