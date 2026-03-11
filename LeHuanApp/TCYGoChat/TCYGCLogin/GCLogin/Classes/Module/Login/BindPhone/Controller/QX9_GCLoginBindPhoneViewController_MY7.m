//
//  GCLoginBindPhoneViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginBindPhoneViewController_MY7.h"
#import "QX9_GCLoginNTESQuickLoginManager_MY7.h"
#import <GCPublic/GCApi+Login.h>
#import "QX9_GCPlistInfo_MY7.h"
#import <VerifyCode/NTESVerifyCodeManager.h>
#import <AFModule/AFTimer.h>
// 倒计时时间
static NSInteger const kbindPhoneCodeTimes = 60;

@interface QX9_GCLoginBindPhoneViewController_MY7 ()<NTESVerifyCodeManagerDelegate,GCLoginInputViewDelegate>
/** 网易行为验证码管理 */
@property(nonatomic, strong) NTESVerifyCodeManager *nteCodemanager;
/** 倒计时时间 */
@property (nonatomic, assign) NSInteger totalTimes;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 手机号文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *phoneView;
/** 验证码文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *codeView;
/** commit */
@property (nonatomic, strong) UIButton *commitBtn;
// 易盾token
@property (nonatomic, copy) NSString *ydToken;
// 易盾accessToken
@property (nonatomic, copy) NSString *ydAccessToken;

/** 绑定方式 */
@property (nonatomic, assign) GCBindPhoneType bindPhoneType;

/** 手机号 */
@property (nonatomic, strong) NSString *phone;

/** window上的跳过按钮 */
@property (nonatomic, strong) UIButton *rightWindowBtn;
/** window上的返回按钮 */
@property (nonatomic, strong) UIButton *leftWindowBtn;
@property (nonatomic, assign) NSInteger touchTime;// 防抖，点击时长间隔
@property (nonatomic, strong) MWToast *mwtost;
/** 图形验证码失败次数 ，点击重新发送，清零*/
@property (nonatomic, assign) NSInteger nteErrorTime;
@end

@implementation QX9_GCLoginBindPhoneViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;// 关闭侧滑
    [self configSubviews];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];

    self.nteErrorTime = 0;
    
    [self registerNTE];// 易盾取号
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    if (self.rightWindowBtn) {
        [self.rightWindowBtn removeFromSuperview];
        self.rightWindowBtn = nil;
    }
    if (self.leftWindowBtn) {
        [self.leftWindowBtn removeFromSuperview];
        self.leftWindowBtn = nil;
    }
}

#pragma mark -- UI

-(void)configSubviews{
    self.mainLab.text = @"绑定手机号";
    self.subLab.text = @"为了您的账号安全，建议您绑定手机号哦~";
    [self setupNavBar];
    
}
/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    // 返回按钮
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.width.height.mas_equalTo(22);
        make.centerY.offset(StatusBar_H/2);
    }];
    // 跳过按钮
    UIButton *rightBtn = [UIButton new];
    [rightBtn setTitle:@"跳过" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:rightBtn];
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.height.mas_equalTo(22);
        make.centerY.offset(StatusBar_H/2);
    }];
}
#pragma mark -- lazy

// windon上的跳过按钮
-(UIButton *)rightWindowBtn{
    if (!_rightWindowBtn) {
        _rightWindowBtn = [UIButton new];
//        [_rightWindowBtn setBackgroundColor:GCColor_Main];
        [_rightWindowBtn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
        UIWindow *window = [GCModuleService getKeyWindow];;
        [window addSubview:_rightWindowBtn];
        [_rightWindowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(0);
            make.top.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(60, NaviBar_H));
        }];
    }
    return _rightWindowBtn;
}
// window上的返回按钮
-(UIButton *)leftWindowBtn{
    if (!_leftWindowBtn) {
        _leftWindowBtn = [UIButton new];
//        [_leftWindowBtn setBackgroundColor:GCColor_Main];
        [_leftWindowBtn addTarget:self action:@selector(leftClicked) forControlEvents:UIControlEventTouchUpInside];
        UIWindow *window = [GCModuleService getKeyWindow];;
        [window addSubview:_leftWindowBtn];
        [_leftWindowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.top.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(60, NaviBar_H));
        }];
    }
    return _leftWindowBtn;
}


- (QX9_GCLoginInputView_MY7 *)phoneView {
    if (!_phoneView) {
        _phoneView = [[QX9_GCLoginInputView_MY7 alloc] init];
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
        WeakSelf(self);
        // 下一步
        _phoneView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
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

- (QX9_GCLoginInputView_MY7 *)codeView {
    if (!_codeView) {
        _codeView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _codeView.iconImgName = @"login_code_icon";
        _codeView.placeholdString = @"输入验证码";
        _codeView.nextBtnTitle = @"发送验证码";
        _codeView.maxTextLength = 6;
        _codeView.isNoCareInput = YES;
        _codeView.isNumberKB = YES;
        _codeView.delegate = self;
//        _codeView.enableBtnLength = 6;
        WeakSelf(self);
        // 下一步
        _codeView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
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
-(UIButton *)commitBtn{
    if (!_commitBtn) {
        _commitBtn = [UIButton new];
        
        _commitBtn.backgroundColor = GCColor_Red_Disable;
        [_commitBtn setTitle:@"提交" forState:0];
        GCViewRadius(_commitBtn, 10);
        _commitBtn.enabled = NO;
        [_commitBtn setTitleColor:[UIColor whiteColor] forState:0];
        _commitBtn.titleLabel.font = GCFont_Regular(16);
        [_commitBtn addTarget:self action:@selector(commitClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_commitBtn];
        [_commitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.centerX.equalTo(self.view);
            make.height.mas_equalTo(50);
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

#pragma mark -- 网易易盾相关

// 注册网易
-(void)registerNTE{
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] registerBusinessID];// 注册网易易盾一键登录
    BOOL shouldQL = [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] shouldQuickLogin];
    self.mwtost = MWToast.showHud();
    if (shouldQL) {
        // 快捷登录检查
        WeakSelf(self);
        [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] getPhoneNumberCompletion:^(NSDictionary * _Nonnull resultDic) {
            StrongSelf(self);
            NSNumber *boolNum = [resultDic objectForKey:@"success"];
            self.ydToken = [resultDic objectForKey:@"token"];
            BOOL success = [boolNum boolValue];
            if (success) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.mwtost hide];
                    [self setCustomUI];
                    self.bindPhoneType = GCBindPhoneType_Local;
                    [self authorizeLogin];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [self rightWindowBtn];
                        [self leftWindowBtn];
                    });
                    
                });
            } else {
                /// 预取号失败走降级处理
                // 其他手机号登录
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.mwtost hide];
                    [self otherPhoneBind];
                });
                
            }
        }];
    }
    else{
        [self.mwtost hide];
        // 其他手机号登录
        [self otherPhoneBind];
    }
    
}

// 自定义网易易盾授权页
- (void)setCustomUI {
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] setCustomBindUIWithCurrentVC:self];
    // 绑定事件
    WeakSelf(self);
    [QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance].loginActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        GCLog(@"一键绑定");
        if (self.ydAccessToken.length > 0 && self.ydToken > 0) {
            // 1、防抖
            NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
            NSInteger iTime = (NSInteger)(time * 1000);
            if (iTime - self.touchTime < 200) {
                return;
            }
            time = [[NSDate date] timeIntervalSince1970];
            iTime = (NSInteger)(time * 1000);
            self.touchTime = iTime;
            [self registerNTE];
        }
    };
}
/**
 *  网易授权
 *  isBindPhone：是否点击一键绑定
 */
- (void)authorizeLogin {
    WeakSelf(self);
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] CUCMCTAuthorizeLoginCompletion:^(NSDictionary * _Nonnull resultDic) {
        StrongSelf(self);
        NSNumber *boolNum = [resultDic objectForKey:@"success"];
        BOOL success = [boolNum boolValue];
        if (success) {
            NSString *accessToken = [resultDic objectForKey:@"accessToken"];
            /// 预取号和取号分别获取的token、accessToken，到服务端校验。
            self.ydAccessToken = accessToken;
            if (self.ydAccessToken.length > 0 && self.ydToken) {
                [self requestBindPhone];
            }
            
        } else {
            /// 取号失败走降级处理
            GCLog(@"取号失败");
        }
    }];
}
#pragma mark -- action
// 提交
-(void)commitClicked:(UIButton *)button{
    self.phone = [self.phoneView getInputTextString];
    if (![NSString gc_checkPhoneValid:self.phone]) {
        MWToast.showMsg(@"不支持的号码段请换个号码段注册");
        return;
    }
    self.commitBtn.enabled = NO;
    [self requestBindPhone];
}

// 其他手机号绑定
-(void)otherPhoneBind{
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:nil];
    [self phoneView];
    [self codeView];
    [self commitBtn];
    [self leftWindowBtn];
    [self rightWindowBtn];
    self.bindPhoneType = GCBindPhoneType_Code;
    self.totalTimes = kbindPhoneCodeTimes;
}
// 点击发送验证码
-(void)sendCodeClicked{
    self.phone = [self.phoneView getInputTextString];
    if ([NSString gc_checkPhoneValid:self.phone]) {
        [self.view endEditing:NO];
        [self.nteCodemanager openVerifyCodeView:nil];
    }
    else{
        MWToast.showMsg(@"不支持的号码段请换个号码段注册");
    }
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
    GCLog(@"跳过");
    if (self.userModel) {
        MWCache.user = self.userModel;
        [GCModuleService loginSuccessJumpHomeVC];
    }
}
// 返回
-(void)leftClicked{
    //退出登录
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:nil];
    [GCModuleService logout];
    [self.navigationController popToRootViewControllerAnimated:YES];
}
#pragma mark -- 接口
// 绑定手机号
-(void)requestBindPhone{
    NSString *phone = @"";
    NSString *code = @"";
    if (self.bindPhoneType == GCBindPhoneType_Code) {
        phone = [self.phoneView getInputTextString];
        code = [self.codeView getInputTextString];
    }
    WeakSelf(self);
    GCLog(@"ydToken:%@",self.ydToken);
    GCLog(@"ydAccessToken:%@",self.ydAccessToken);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (self.bindPhoneType == GCBindPhoneType_Code) {
            self.commitBtn.enabled = YES;
        }
            if (response.isSuccess) {
                GCLog(@"绑定成功");
                if (response.data[@"phone"]) {
                    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:^{
                        NSNumber *serverPhone = response.data[@"phone"];
                        self.userModel.phone = [serverPhone longLongValue];// 获取服务端手机号，更新user
                        MWCache.user = self.userModel;
                        // 进入首页
                        [GCModuleService loginSuccessJumpHomeVC];
                    }];
                }
            }
            
    }]bindOrModifyPhoneWithType:self.bindPhoneType token:self.ydToken accessToken:self.ydAccessToken phone:[phone longLongValue] code:code] ;
}

// 发送短信验证码
-(void)requestCodeWithValidate:(NSString *)validate{
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:NSObject.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self.timer fire];
        }
        }]sendVerificationCode:GCVerificationCodeTypeBindPhone key:self.phone validate:validate];
}


#pragma mark -- GCLoginInputViewDelegate 代理
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(nonnull UIView *)view{
    // 手机号 或 验证码
    if ([view isEqual:self.phoneView] || [view isEqual:self.codeView]) {
        NSString *phone = [self.phoneView getInputTextString];
        NSString *code = [self.codeView getInputTextString];
        if (phone.length > 0 && code.length > 0) {
            self.commitBtn.enabled = YES;
            self.commitBtn.backgroundColor = GCColor_Main;
        }
        else{
            self.commitBtn.enabled = NO;
            self.commitBtn.backgroundColor = GCColor_Red_Disable;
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

#pragma mark -- 网易 行为验证码相关

-(NTESVerifyCodeManager *)nteCodemanager{
    if (!_nteCodemanager) {
        _nteCodemanager = [NTESVerifyCodeManager getInstance];
        
        [_nteCodemanager configureVerifyCode:[QX9_GCPlistInfo_MY7 neteaseCaptchaId] timeout:12];
       // _nteCodemanager.mode = NTESVerifyCodeNormal;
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

@end
