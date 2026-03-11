//
//  GCPhoneAuthViewController.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCPhoneAuthViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <YYText/YYText.h>
#import "QX9_GCAuthTfView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "JKCountDownButton.h"

#import "QX9_GCMineNTESQuickManager_MY7.h"

#import <VerifyCode/NTESVerifyCodeManager.h>
#import "QX9_GCPlistInfo_MY7.h"


@interface QX9_GCPhoneAuthViewController_MY7 ()<UITextFieldDelegate,NTESVerifyCodeManagerDelegate>


/// 非易盾界面
@property (nonatomic, strong) UIView * customBgV;


@property (nonatomic, strong) UITextField * phoneTf; //手机号
@property (nonatomic, strong) UITextField * verCodeTf; //验证码
@property (nonatomic, strong) JKCountDownButton * downButton; //验证码按钮

@property (nonatomic, strong) UIButton * verBtn;  //提交按钮

// 易盾token
@property (nonatomic, copy) NSString *ydToken;
// 易盾accessToken
@property (nonatomic, copy) NSString *ydAccessToken;

@property (nonatomic, strong) MWToast *mwtost;

@property (nonatomic, assign) NSInteger touchTime;// 防抖，点击时长间隔

/// 是否是易盾
@property (nonatomic, assign) BOOL isNTESQuick;

/** window上的跳过按钮 */
@property (nonatomic, strong) UIButton * leftWindowBtn;

/** 网易行为验证码管理 */
@property(nonatomic, strong) NTESVerifyCodeManager *nteCodemanager;

@end

@implementation QX9_GCPhoneAuthViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setupView];
    [self registerNTE];
   
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];

    if (self.leftWindowBtn) {
        [self.leftWindowBtn removeFromSuperview];
        self.leftWindowBtn = nil;
    }
    [self.mwtost hide];

}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {

    [self initNavigationItemWithTitle:@"手机认证" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    [self.view addSubview:self.customBgV];
    [self.customBgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(14);
    [self.customBgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.offset(NaviBar_H + 48);
    }];
    desLab.text = @"为了您的账号安全，建议您绑定手机号哦~";
   
    //手机号输入
    UIView * phoneInputV = [self createTfWithIcon:@"authPhoneIcon" placeHolder:@"填写手机号" currTf:self.phoneTf isVerCode:NO];
    [self.customBgV addSubview:phoneInputV];
    [phoneInputV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(70);
        make.top.equalTo(desLab.mas_bottom).offset(60);
    }];
    
    
    UIView * codeInputV = [self createTfWithIcon:@"authCodeIcon" placeHolder:@"输入验证码" currTf:self.verCodeTf isVerCode:YES];
    [self.customBgV addSubview:codeInputV];
    [codeInputV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(70);
        make.top.equalTo(phoneInputV.mas_bottom).offset(9);
    }];
    
    
    [self.customBgV addSubview:self.verBtn];
    [self.verBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(50);
        make.top.equalTo(codeInputV.mas_bottom).offset(23);
    }];
    
    self.customBgV.hidden = YES;

}

- (UIView *)createTfWithIcon:(NSString *)icon placeHolder:(NSString *)placeHolder currTf:(UITextField *)currTf isVerCode:(BOOL)isVerCode {
    
    UIView  * inputV = [UIView new];
    
    UIImageView * iconV = [UIImageView new];
    iconV.image = [GCMineModuleService imageNamed:icon];
    [inputV addSubview:iconV];
    [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(28);
        make.left.offset(0);
        make.bottom.offset(-13);
    }];
    
    currTf.placeholder = placeHolder;
    currTf.textColor = GCColor_Text1;
    currTf.font = GCFont(16);
    currTf.delegate  = self;
    [inputV addSubview:currTf];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldDidChanged:) name:@"UITextFieldTextDidChangeNotification" object:currTf];
    
    if (isVerCode) {
        
        [inputV addSubview:self.downButton];
        [self.downButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(0);
            make.height.mas_equalTo(40);
            make.width.mas_equalTo(90);
            make.centerY.equalTo(iconV);
        }];
        
        [currTf mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(iconV.mas_right).offset(15);
            make.height.mas_equalTo(40);
            make.centerY.equalTo(iconV);
            make.right.equalTo(self.downButton.mas_left).offset(-5);
        }];
    } else {
        [currTf mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(iconV.mas_right).offset(15);
            make.height.mas_equalTo(40);
            make.centerY.equalTo(iconV);
            make.right.offset(-15);
        }];
    }
    
    
    UIView * bottomLine = [[UIView alloc] init];
    bottomLine.backgroundColor = GCColorFromString(@"EEEEEF");
    [inputV addSubview:bottomLine];
    [bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(0);
        make.right.offset(-0);
        make.height.mas_equalTo(2);
        make.bottom.offset(-2);
    }];
    
    return inputV;
}


// 注册网易
-(void)registerNTE{
    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] registerBusinessID];// 注册网易易盾一键登录
    BOOL shouldQL = [[QX9_GCMineNTESQuickManager_MY7 shareInstance] shouldQuickLogin];
    self.mwtost = MWToast.showHud();
    if (shouldQL) {
        // 快捷登录检查
        WeakSelf(self);
        [[QX9_GCMineNTESQuickManager_MY7 shareInstance] getPhoneNumberCompletion:^(NSDictionary * _Nonnull resultDic) {
            StrongSelf(self);
            NSNumber *boolNum = [resultDic objectForKey:@"success"];
            self.ydToken = [resultDic objectForKey:@"token"];
            BOOL success = [boolNum boolValue];
            if (success) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.mwtost hide];
                    self.isNTESQuick = YES;
                    [self setCustomUI];
                    
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [self leftWindowBtn];
                    });
    
                    [self authorizeLogin];
                
                    
                });
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.mwtost hide];
                    /// 预取号失败走降级处理
                    [self otherPhoneBind];
                });
                
            }
        }];
    } else {
        [self.mwtost hide];
        [self otherPhoneBind];
    }
   
}

// 自定义网易易盾授权页
- (void)setCustomUI {
    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] setCustomBindUIWithCurrentVC:self];
    
   
    
    // 绑定事件
    WeakSelf(self);
    [QX9_GCMineNTESQuickManager_MY7 shareInstance].loginActionBlock = ^(BOOL isChecked) {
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
    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] CUCMCTAuthorizeLoginCompletion:^(NSDictionary * _Nonnull resultDic) {
        NSNumber *boolNum = [resultDic objectForKey:@"success"];
        BOOL success = [boolNum boolValue];
        if (success) {
            NSString *accessToken = [resultDic objectForKey:@"accessToken"];
            /// 预取号和取号分别获取的token、accessToken，到服务端校验。
            weakself.ydAccessToken = accessToken;
            if (weakself.ydAccessToken.length > 0 && weakself.ydToken) {
                [weakself requestBindPhone];
            }
            
        } else {
            /// 取号失败走降级处理
            GCLog(@"取号失败");
            [weakself otherPhoneBind];
        }
    }];
}

// 其他手机号绑定
-(void)otherPhoneBind{
    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] closeAuthController:nil];
    self.customBgV.hidden = NO;
    self.isNTESQuick = NO;
}

#pragma mark - UITextFieldDelegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {

    if ([string length]==0) {
        return YES;
    }
    //只能输入数字字母
    if ([self isInputOnlyNumber:string ] || [string isEqualToString:@""]) {
        //手机号 11位
        if (textField == self.phoneTf && textField.text.length >= 11) {
            return NO;
        }
        //验证码 6位
        if (textField == self.verCodeTf && textField.text.length >= 6) {
            return NO;
        }
        
        return YES;
    }

    
    return NO;
}

//输入内容改变时调用
- (void)textFieldDidChanged:(NSNotification *)obj {
    
    if (self.phoneTf.text.length == 0) {
        self.verBtn.enabled = NO;
        return;
    }
    self.verBtn.enabled = YES;
    
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark- Event
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
}

/// 提交
- (void)submitAction {
    if(![self isMobile:self.phoneTf.text]) {
        MWToast.showMsg(@"请输入正确的手机号");
        return;
    }
    
    if(self.verCodeTf.text.length == 0) {
        MWToast.showMsg(@"请输入验证码");
        return;
    }

    [self requestBindPhone];
    
}

- (void)downCountClick:(JKCountDownButton *)btn {
    
    btn.enabled = NO;
    if ([self isMobile:self.phoneTf.text]) {
        //易盾
        [self.view endEditing:NO];
        [self.nteCodemanager openVerifyCodeView:nil];
        
       
        
    } else {
        
        if(![self isMobile:self.phoneTf.text]) {
            MWToast.showMsg(@"请输入正确的手机号");
        }
        
        //提示不满足条件
        [btn stop];
        btn.enabled = YES;
        
    }
    [btn didChange:^NSString *(JKCountDownButton *countDownButton, int second) {
        NSString *title = [NSString stringWithFormat:@"剩余%lu秒",(unsigned long)second];
        return title;
    }];

    [btn didFinished:^NSString *(JKCountDownButton *countDownButton, int second) {
        countDownButton.enabled = YES;
        return @"重新获取";
    }];

}

- (void)leftClicked {
    
    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] closeAuthController:nil];
    [self.navigationController popViewControllerAnimated:YES];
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

        //请求验证码
        [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:NSObject.class] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                MWToast.showMsg(@"验证码已发送");
                [self.downButton startWithSecond:60];
            }
        }]sendVerificationCode:GCVerificationCodeTypeBindPhone key:self.phoneTf.text validate:validate];
    }
}

#pragma mark- Request
// 绑定手机号
-(void)requestBindPhone{
    NSString * phone = self.phoneTf.text;
    NSString * code = self.verCodeTf.text;

    WeakSelf(self);
    GCLog(@"ydToken:%@",self.ydToken);
    GCLog(@"ydAccessToken:%@",self.ydAccessToken);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
//        StrongSelf(self);
            if (response.isSuccess) {
                GCLog(@"绑定成功");
                MWToast.showMsg(@"认证成功");
                if (response.data[@"phone"]) {
                    [[QX9_GCMineNTESQuickManager_MY7 shareInstance] closeAuthController:^{
                        [weakself.navigationController popViewControllerAnimated:YES];
                    }];
                }
            }
            
    }] bindOrModifyPhoneWithType:self.isNTESQuick?GCBindPhoneType_Local:GCBindPhoneType_Code token:self.ydToken accessToken:self.ydAccessToken phone:[phone longLongValue] code:code] ;
}


#pragma mark- Getting
- (JKCountDownButton *)downButton {
    if(!_downButton)
    {
        _downButton= [JKCountDownButton buttonWithType:UIButtonTypeCustom];
        [_downButton setTitle:@"发送验证码" forState:UIControlStateNormal];
        [_downButton setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        [_downButton setTitleColor:GCColor_Text4 forState:UIControlStateDisabled];
        _downButton.titleLabel.font=  GCFont_Regular(16);

        __block typeof(self) weakSelf = self;
        
        [_downButton addToucheHandler:^(JKCountDownButton *countDownButton, NSInteger tag) {
             //发送验证码
            [weakSelf downCountClick:countDownButton];
        }];
    }
    return _downButton;
}

- (UIButton *)verBtn {
    if (!_verBtn) {
        _verBtn = [UIButton new];
        [_verBtn addTarget:self action:@selector(submitAction)  forControlEvents:UIControlEventTouchUpInside];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red_Disable] forState:UIControlStateDisabled];
        _verBtn.titleLabel.font = GCFont_Medium(16);
        [_verBtn setTitle:@"完成" forState:UIControlStateNormal];
        _verBtn.layer.cornerRadius = 10;
        _verBtn.clipsToBounds = YES;
        _verBtn.enabled = NO;
    }
    return _verBtn;
}

- (UITextField *)phoneTf {
    if (!_phoneTf) {
        _phoneTf = [[UITextField alloc] init];
        _phoneTf.keyboardType = UIKeyboardTypeNumberPad;
        _phoneTf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }
    return _phoneTf;
}
        
 
- (UITextField *)verCodeTf {
    if (!_verCodeTf) {
        _verCodeTf = [[UITextField alloc] init];
        _verCodeTf.keyboardType = UIKeyboardTypeNumberPad;
        _verCodeTf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }
    return _verCodeTf;
}



- (UIView *)customBgV {
    if (!_customBgV) {
        _customBgV = [[UIView alloc] init];
    }
    return _customBgV;
}

// windon上的跳过按钮
-(UIButton *)leftWindowBtn{
    if (!_leftWindowBtn) {
        _leftWindowBtn = [UIButton new];
//        [_rightWindowBtn setBackgroundColor:GCColor_Main];
        [_leftWindowBtn addTarget:self action:@selector(leftClicked) forControlEvents:UIControlEventTouchUpInside];
        UIWindow *window = [GCModuleService getKeyWindow];
        [window addSubview:_leftWindowBtn];
        [_leftWindowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.top.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(60, NaviBar_H));
        }];
    }
    return _leftWindowBtn;
}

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
        

#pragma mark-
//手机号
- (BOOL)isMobile:(NSString *)mobileNumbel{

    return [NSString gc_checkPhoneValid:mobileNumbel];
}

/// 只能输入数字
/// @param str 字符
- (BOOL)isInputOnlyNumber:(NSString *)str {
    NSString *other = @"➋➌➍➎➏➐➑➒";     //九宫格的输入值
    if ([other rangeOfString:str].location != NSNotFound) {
        return YES;
    }
    //@"[a-zA-Z\u4E00-\u9FA5\\u0030-\\u0039]+";
    NSString *pattern = @"[\\u0030-\\u0039]+";
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", pattern];
    BOOL isMatch = [pred evaluateWithObject:str];
    return isMatch;
}

@end
