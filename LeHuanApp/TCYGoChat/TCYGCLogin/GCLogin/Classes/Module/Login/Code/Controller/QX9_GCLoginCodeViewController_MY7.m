//
//  GCLoginCodeViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginCodeViewController_MY7.h"
#import <VerifyCode/NTESVerifyCodeManager.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCApi+Login.h>
#import <AFModule/AFTimer.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCImproveInfoViewController_MY7.h"
#import "QX9_GCLoginResetPwdViewController_MY7.h"
#import "QX9_GCLoginRevokeHelp_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

// 倒计时时间
static NSInteger const kloginCodeTimes = 60;

@interface QX9_GCLoginCodeViewController_MY7 ()<NTESVerifyCodeManagerDelegate,GCLoginInputViewDelegate>
/** 网易行为验证码管理 */
@property(nonatomic, strong) NTESVerifyCodeManager *nteCodemanager;
/** 输入文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *inputView;
/** 倒计时时间 */
@property (nonatomic, assign) NSInteger totalTimes;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 验证码 */
@property (nonatomic, strong) NSString *code;

/** 图形验证码失败次数 ，点击重新发送，清零*/
@property (nonatomic, assign) NSInteger nteErrorTime;
@end

@implementation QX9_GCLoginCodeViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubviews];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.nteErrorTime = 0;
}
#pragma mark -- UI

-(void)configSubviews{
    self.mainLab.text = @"输入验证码";
    self.subLab.text = @"验证码已发送至您的手机";
    self.totalTimes = kloginCodeTimes;
    [self verifyCode];
    [self inputView];
}

#pragma mark -- lazy

- (QX9_GCLoginInputView_MY7 *)inputView {
    if (!_inputView) {
        _inputView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _inputView.delegate = self;
        _inputView.iconImgName = @"login_code_icon";
        _inputView.placeholdString = @"填写验证码";
        _inputView.nextBtnTitle = @"发送验证码";
        _inputView.isShowKB = NO;
        _inputView.isNumberKB = YES;
        _inputView.maxTextLength = 6;
        _inputView.isNoCareInput = YES;
        [_inputView setNextBtnEnable:YES];
        WeakSelf(self);
        // 下一步
        _inputView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
            self.nteErrorTime = 0;
            [self verifyCode];
        };
        [self.view addSubview:_inputView];
        [_inputView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.subLab.mas_bottom).mas_offset(89);
        }];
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

#pragma mark -- 网易 行为验证码相关

-(NTESVerifyCodeManager *)nteCodemanager{
    if (!_nteCodemanager) {
        _nteCodemanager = [NTESVerifyCodeManager getInstance];
        [_nteCodemanager configureVerifyCode:[QX9_GCPlistInfo_MY7 neteaseCaptchaId] timeout:12];
        //_nteCodemanager.mode = NTESVerifyCodeNormal;
        _nteCodemanager.color = GCColorFromString(@"000000");
        _nteCodemanager.alpha = 0.6;
        _nteCodemanager.fallBackCount = 5;// 5次错误自动认证通过
        _nteCodemanager.closeButtonHidden = YES;
        _nteCodemanager.shouldCloseByTouchBackground = NO;
        _nteCodemanager.delegate = self;
    }
    return _nteCodemanager;
}
-(void)verifyCode{
    [self.nteCodemanager openVerifyCodeView:nil];
}

#pragma mark -- input代理GCLoginInputViewDelegate
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(nonnull UIView *)view{
    GCLog(@"%@",text);
    if (text.length == 6) {
        self.code = text;
        // 重置密码需要提前检验验证码
        if (self.isResetPwd) {
            [self requestValidateCodeWithCode:self.code];
        }
        else{
            // 登录接口
            [self requestLogin];
        }
       
    }
}


#pragma mark -- 网易图形验证代理NTESVerifyCodeManagerDelegate

/**
 * 验证码组件初始化完成
 */
- (void)verifyCodeInitFinish{
    GCLog(@"finish");
}

/**
 * 验证码组件初始化出错
 *
 * @param error 错误信息
 */
- (void)verifyCodeInitFailed:(NSArray *)error{
    GCLog(@"%@",error);
}
/**
 * 完成验证之后的回调
 *
 * @param result 验证结果 BOOL:YES/NO
 * @param validate 二次校验数据，如果验证结果为false，validate返回空
 * @param message 结果描述信息
 *
 */
- (void)verifyCodeValidateFinish:(BOOL)result validate:(NSString *)validate message:(NSString *)message{
    if (result) {
        [self.nteCodemanager closeVerifyCodeView];
        // 发送验证码
        [self requestCodeWithValidate:validate];
    }
    else{
        self.nteErrorTime ++;
        if (self.nteErrorTime >= 5) {
            [self.nteCodemanager closeVerifyCodeView];
        }
        
    }
}

#pragma mark -- 接口
// 发送短信验证码
-(void)requestCodeWithValidate:(NSString *)validate{
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:NSObject.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            // 开始倒计时
            [self.timer fire];
        }
    }]sendVerificationCode:self.isResetPwd ? GCVerificationCodeTypeSetPassword : GCVerificationCodeTypeLoginAndRegister  key:[NSString stringWithFormat:@"%lld",self.phone] validate:validate];
}

// 登录
-(void)requestLogin{
    // 关闭键盘
    [self.view endEditing:YES];
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCLoginReplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (response.isSuccess) {
                GCLog(@"登录接口成功");
                // 数据
                GCLoginReplyModel *loginReplyModel = response.data;
                GCUserModel *userModel = loginReplyModel.user;
                if (loginReplyModel.isRegister) {
                    MWCache.sendedManRegisterTask = YES;
                }
                
                MWCache.appRegister = loginReplyModel.isRegister;
                
                // 注销中
                if (userModel.revoked == GCAccountRevokedStatusRevoking) {
                    [QX9_GCLoginRevokeHelp_MY7 revokeLogicWithLoginModel:loginReplyModel];
                    return;
                }
                
                if (userModel.isPerfectInfo) {
                    MWCache.user = userModel;
                    // 进入首页
                    [GCModuleService loginSuccessJumpHomeVC];
                }
                else{
                    QX9_GCImproveInfoViewController_MY7 *vc = [QX9_GCImproveInfoViewController_MY7 new];
                    vc.userModel = userModel;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        }]loginByLoginType:GCLoginType_PhoneCode cellphone:self.phone code:[self.inputView getInputTextString] ydToken:@"" ydAccessToken:@"" threeAuthCode:@"" password:@"" account:@""];
}

// 检验验证码
-(void)requestValidateCodeWithCode:(NSString *)code{
    WeakSelf(self);
    GCSMSCodeType type = GCSMSCodeType_LoginOrRegister;
    if (self.isResetPwd) {
        type = GCSMSCodeType_SetOrResetPwd;
    }
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            NSDictionary *dataDic = (NSDictionary *)response.data;
            if (dataDic[@"pass"]) {
                BOOL pass = [dataDic[@"pass"] boolValue];
                if (pass) {
                    QX9_GCLoginResetPwdViewController_MY7 *vc = [QX9_GCLoginResetPwdViewController_MY7 new];
                    vc.code = self.code;
                    vc.phone = self.phone;
                    [self.navigationController pushViewController:vc animated:YES];
                }
                else{
                    MWToast.showMsg(@"验证码有误，请重新输入");
                }
            }
            else{
                MWToast.showMsg(@"验证码有误，请重新输入");
            }
            
        }
    }]loginValidateCodeWithType:type key:[NSString stringWithFormat:@"%lld",self.phone] code:code];
    
}

#pragma mark -- action
// 倒计时
-(void)timerClicked{
    [self.inputView setNextBtnTitle:[NSString stringWithFormat:@"%ld秒",self.totalTimes]];
    [self.inputView setNextBtnEnable:NO];
    if (self.totalTimes == 0) {
        self.totalTimes = kloginCodeTimes;
        [self.inputView setNextBtnTitle:@"重新发送"];
        [self.timer invalidate];
        [self.inputView setNextBtnEnable:YES];
    }
    else{
        self.totalTimes --;
    }
}

@end
