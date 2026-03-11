//
//  GCLoginViewController.m
//  GCLogin
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCLoginViewController_MY7.h"
#import "QX9_GCSomeConfigVC_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCLoginRegisterViewController_MY7.h"
//#import "QX9_GCLoginPrivacyToastView_MY7.h"
#import <MWThirdShare/MWShareService.h>
#import "QX9_GCLoginOtherPhoneLoginView_MY7.h"
#import "QX9_GCLoginNTESQuickLoginManager_MY7.h"
#import "QX9_GCLoginBindPhoneViewController_MY7.h"
#import "QX9_GCImproveInfoViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCApi+Login.h>
#import <GCPublic/GCApplicationProxy.h>
#import <GCPublic/QX9_GCLocationManager_MY7.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GCVersionCheckModel.h>
#import <GCPublic/GCSocketClient.h>
#import <YYCategories/UIGestureRecognizer+YYAdd.h>
#import <AFModule/AFTimer.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"
#import <QxReportSDK/QXPublic.h>
#import "GCApplicationProxy+Push.h"
#import "QX9_GCImproveInfoViewController_MY7.h"

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginViewControllerType) {
    GCLoginViewControllerTypeNone = 0,// 未曾处理过
    GCLoginViewControllerTypeQuickLogin,// 一键登录
    GCLoginViewControllerTypeNTEOtherPhoneLogin,// 易盾页面的其他手机号登录
    GCLoginViewControllerTypeOtherPhoneLogin,// 其他手机号登录
    GCLoginViewControllerTypeWechat,// 微信登录
    GCLoginViewControllerTypeQQ,// qq登录
    GCLoginViewControllerTypeApple,// 苹果登录
    GCLoginViewControllerTypeAgree,// 同意协议
    GCLoginViewControllerTypeDisAgree,// 不同意协议
    GCLoginViewControllerTypeUserProtocol,// 用户协议
    GCLoginViewControllerTypePrivacyPolicy,// 隐私政策
    GCLoginViewControllerTypePhoneBrand,// 运营商条款
};
@interface QX9_GCLoginViewController_MY7 ()

/* 背景 */
@property(nonatomic,strong)UIImageView *loginBgImg;

@property(nonatomic,strong)UIImageView *loginBgImg2;


@property(nonatomic,strong)UIImageView *logoImg;

/** 隐私政策弹窗view */
//@property (nonatomic, strong) QX9_GCLoginPrivacyToastView_MY7 *privacyView;
/** 网易授权失败 或 设备没有手机号 */
@property (nonatomic, strong) QX9_GCLoginOtherPhoneLoginView_MY7 *otherPhoneLoginView;
/** 是否勾选用户协议，默认NO */
@property (nonatomic, assign) BOOL isCheckProtocol;
// 易盾token
@property (nonatomic, copy) NSString *ydToken;
// 易盾accessToken
@property (nonatomic, copy) NSString *ydAccessToken;
/** mwtoast */
@property (nonatomic, strong) MWToast *mwtoast;


/** 需求：防止网易易盾获取手机号没有回调，5内没回调默认失败 */
@property (nonatomic, strong) AFTimer *timer;
/* 易盾获取手机号是否有在5s内容回调 */
@property(nonatomic,assign)BOOL isNETCallBlock;

//@property (nonatomic, strong) AFTimer *scrollTimer;

@end

@implementation QX9_GCLoginViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.statusBarStyle = MWStatusBarStyleLightContent;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(socketDidConnected) name:GCNotification_SocketDidConnected object:nil];

}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    [self configSubviews];
    [self perDaylocation];
}
-(void)dealloc{
//    if(_scrollTimer){
//        [_scrollTimer invalidate];
//    }
    if(_timer){
        [_timer invalidate];
    }
    GCLog(@"---------GCLoginViewController dealloc ------------");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
#pragma mark -- UI
-(void)configSubviews{
    [self loginBgImg];
    [self loginBgImg2];
    [self logoImg];
//    if (!MWCache.userPrivacyAndProtocolAgreeKey) {
//        self.privacyView.hidden = NO;
//    }else{
//        self.privacyView.hidden = YES;
        [self registerNTE];
//    }
//    [self.scrollTimer fire];
}
#pragma mark -- lazy
//// 隐藏政策弹窗
//- (QX9_GCLoginPrivacyToastView_MY7 *)privacyView {
//    if (!_privacyView) {
//        _privacyView = [[QX9_GCLoginPrivacyToastView_MY7 alloc] initWithFrame:CGRectZero];
//        [self.view addSubview:_privacyView];
//        [_privacyView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.edges.mas_equalTo(self.view);
//        }];
//        WeakSelf(self);
//        _privacyView.didPrivacyToastViewHandle = ^(GCLoginPrivacyToastViewType optionType) {
//            StrongSelf(self);
//            switch (optionType) {
//                    // 同意
//                case GCLoginPrivacyToastViewTypeAgree:
//                {
//                    GCLog(@"同意");
//                    MWCache.userPrivacyAndProtocolAgreeKey = YES;
//                    QX_SDK_INIT;
//                    [self registerNTE];
//                    // 第一次
//                    [[QX9_GCLocationManager_MY7 shareInstance] startSingleLocationWithIsUpdateServer:YES completionBlock:nil];
//                    // 初始化运营打点SDK
//                   
//                    
//                    // 注册jpush sdk
//                    [[GCApplicationProxy applicationProxy] registerPushSDK];
//                    [[GCApplicationProxy applicationProxy] initTiUiSDK];
//            
//                    
//                    // 注册埋点
//                    [GCModuleService registerMODataSDK];
//                }
//                    break;
//                    // 不同意
//                case GCLoginPrivacyToastViewTypeDisagree:
//                {
//                    exit(0);
//                }
//                    break;
//                    // 隐私政策
//                case GCLoginPrivacyToastViewTypePrivacyPolicy:
//                {
//                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypePrivacyPolicy];
//                }
//                    break;
//                    // 用户协议
//                case GCLoginPrivacyToastViewTypeUserProtocol:
//                {
//                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeUserProtocol];
//                }
//                    break;
//                default:
//                    break;
//            }
//        };
//    }
//    return _privacyView;
//}
-(UIImageView *)loginBgImg2{
    if (!_loginBgImg2) {
        _loginBgImg2 = [UIImageView new];
        _loginBgImg2.contentMode = UIViewContentModeScaleAspectFill;
        _loginBgImg2.userInteractionEnabled = YES;
       // _loginBgImg2.backgroundColor = [UIColor redColor];
        [self.view addSubview:_loginBgImg2];
        
        _loginBgImg2.image = self.loginBgImg.image;
        _loginBgImg2.frame = CGRectMake(0, self.loginBgImg.frame.size.height, self.loginBgImg.frame.size.width, self.loginBgImg.frame.size.height);
        
    }
    return _loginBgImg2;
}


-(UIImageView *)loginBgImg{
    if (!_loginBgImg) {
        _loginBgImg = [UIImageView new];
        _loginBgImg.contentMode = UIViewContentModeScaleAspectFill;
        _loginBgImg.userInteractionEnabled = YES;
        
        UIImage *image = [GCLoginModuleService imageNamed:@"login_bg"];
        
//        float imgRage = (float)Screen_H/(float)Screen_W;
//        if(image){
//             imgRage = (float)image.size.height/(float)image.size.width;
//        }
        _loginBgImg.image = image;
        
//        CGFloat bgImageWidth = imgRage*Screen_W;
//        if(bgImageWidth <= Screen_H) bgImageWidth = Screen_H;
        
        _loginBgImg.frame = CGRectMake(0, 0, Screen_W, Screen_H);
        [self.view addSubview:_loginBgImg];
        
    }
    return _loginBgImg;
}

- (UIImageView *)logoImg
{
    if(!_logoImg){
        _logoImg = [UIImageView new];
        _logoImg.contentMode = UIViewContentModeScaleAspectFill;
        _logoImg.userInteractionEnabled = YES;
        _logoImg.layer.cornerRadius = 10.0f;
        _logoImg.layer.masksToBounds = YES;
        
        _logoImg.image = [GCLoginModuleService imageNamed:@"login_logo_bg"];
       // _logoImg.image =  [UIImage imageNamed:@"AppIcon"];
       
        [self.view addSubview:_logoImg];
        [_logoImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.view).offset(108 + StatusBar_H);
            make.centerX.equalTo(self.view.mas_centerX);
            make.width.equalTo(@(75));
            make.height.equalTo(@(75));
        }];
        
        UIImageView *hezuo = [[UIImageView alloc] initWithImage:[GCLoginModuleService imageNamed:@"login_logo_hezuo"]];
//        hezuo.contentMode = UIViewContentModeScaleAspectFill;
        [self.view addSubview:hezuo];
        [hezuo mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.view).offset(40 + StatusBar_H);
            make.width.equalTo(@(Screen_W-100));
            make.height.equalTo(@((Screen_W-100)/544.f*38.f));
            make.centerX.equalTo(self.view.mas_centerX);
        }];
        
        UILabel *logoTitleLabel = UILabel.new;
        logoTitleLabel.font = GCFont_Bold(20);
        logoTitleLabel.textAlignment = NSTextAlignmentCenter;
//        logoTitleLabel.text = kAppName;
        logoTitleLabel.textColor = UIColor.blackColor;
        [self.view addSubview:logoTitleLabel];
        
        UILabel *logoDesLabel = UILabel.new;
        logoDesLabel.font = GCFont(14);
        logoDesLabel.textAlignment = NSTextAlignmentCenter;
        logoDesLabel.text = @"";
        logoDesLabel.textColor = UIColor.blackColor;
        [self.view addSubview:logoDesLabel];
        
        [logoTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_logoImg.mas_bottom).offset(15);
            make.centerX.equalTo(self.view.mas_centerX);
            make.height.equalTo(@(1));
        }];

        [logoDesLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(logoTitleLabel.mas_bottom).offset(10);
            make.centerX.equalTo(self.view.mas_centerX);
            make.height.equalTo(@(12));
        }];
        
        
    }
    return _logoImg;
}

// 其他手机号登录
-(QX9_GCLoginOtherPhoneLoginView_MY7 *)otherPhoneLoginView{
    if (!_otherPhoneLoginView) {
        _otherPhoneLoginView = [QX9_GCLoginOtherPhoneLoginView_MY7 new];
        [self.view addSubview:_otherPhoneLoginView];
        [_otherPhoneLoginView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.view);
            make.height.mas_equalTo(363 - 34 + SafeArea_H);
        }];
        WeakSelf(self);
        _otherPhoneLoginView.didLoginOtherPhoneLoginViewActionHandle = ^(GCLoginOtherPhoneLoginViewType opType) {
            StrongSelf(self);
            switch (opType) {
                case GCLoginOtherPhoneLoginViewTypeOtherPhone:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeOtherPhoneLogin];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeWechat:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeWechat];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeQQ:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeQQ];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeApple:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeApple];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeAgree:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeAgree];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeDisagree:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeDisAgree];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeUserProtocal:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypeUserProtocol];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypePrivacyPolicy:
                {
                    [self didCommonAcitonWithOptype:GCLoginViewControllerTypePrivacyPolicy];
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _otherPhoneLoginView;
}
// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:5 target:self selector:@selector(timerClicked) userInfo:nil repeats:NO forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

//- (AFTimer *)scrollTimer{
//    if (!_scrollTimer) {
//        _scrollTimer = [AFTimer timerWithTimeInterval:0.008f target:self selector:@selector(autoScollTimer) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
//    }
//    return _scrollTimer;
//}


//- (AFTimer *)scrollTimer {
//    if (!_scrollTimer) {
//        _scrollTimer = [AFTimer GCDTimerWithInterval:1.0f target:self selector:@selector(autoScollTimer) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
//    }
//    return _scrollTimer;
//}

#pragma mark -- action

// 修改隐私协议勾选状态
-(void)updateCheckProtocolIsAgree:(BOOL)isAgree{
    self.isCheckProtocol = isAgree;
    [self.otherPhoneLoginView setAgreeBtnWithisSelected:isAgree];
}
// 倒计时
-(void)timerClicked{
    if (!self.isNETCallBlock) {
        // 其他手机号登录
        [self otherPhoneLoginView];
        self.otherPhoneLoginView.hidden = NO;
    }
    
}

- (void)autoScollTimer
{
    return;
    dispatch_async(dispatch_get_main_queue(), ^{
        CGRect bg1Frame = self.loginBgImg.frame;
        CGRect bg2Frame = self.loginBgImg2.frame;
        
        CGFloat spaceY = 0.5;
        
        bg1Frame.origin.y -= spaceY;
        bg2Frame.origin.y -= spaceY;
        
        if(bg1Frame.origin.y <= -bg1Frame.size.height){
            bg1Frame.origin.y = bg1Frame.size.height-spaceY;
        }
        
        if(bg2Frame.origin.y <= -bg2Frame.size.height){
            bg2Frame.origin.y = bg2Frame.size.height-spaceY;
        }
        self.loginBgImg.frame = bg1Frame;
        self.loginBgImg2.frame = bg2Frame;
    });
   

    
}

// socket链接成功
-(void)socketDidConnected{
//    if (MWCache.userPrivacyAndProtocolAgreeKey) {
//        [self requestCheakVersion];
//    }
    if (MWCache.isLogingAudit) {
        return;
    }
    NSMutableDictionary *dicConfig = [NSUserDefaults.standardUserDefaults valueForKey:@"someConfigUserDef"];
//#if DEBUG
//    if (!dicConfig) {
//        dicConfig = NSMutableDictionary.new;
//        [dicConfig setValue:@(1) forKey:@"10000"];
//        [NSUserDefaults.standardUserDefaults setValue:dicConfig.copy forKey:@"someConfigUserDef"];
//    }
//#endif
    BOOL testSnap = [[dicConfig objectForKey:@"10000"] boolValue];
    if (GoChat.isAppReviewing && testSnap) {
        MWCache.isAudit = NO;
        MWCache.environment = GCEnvironmentRelease;
        MWCache.urlConfig = nil;
        [GoChat.resendService getUrlConfig];
        [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
        [GCSocketClient.defaultClient connect];
        return;
    }
    
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        if (MWCache.curVersionStatus == 2 && !GoChat.isAppReviewing) {
            if (!testSnap) {
                // 注释这里可以关闭审核模式
                /*
                MWCache.isAudit = YES;
                MWCache.environment = GCEnvironmentReviewing;
                MWCache.urlConfig = nil;
                [GoChat.resendService getUrlConfig];
                [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
                [GCSocketClient.defaultClient connect];*/
                
            }
        }
    }] getVersionCheck];
}

// 每日定位权限访问
-(void)perDaylocation{
    // 首次启动
    if (MWCache.launchTimePerDayKey <= 0) {
        // 写入时间
        MWCache.launchTimePerDayKey = [NSDate timeInterval];
        // 是否同意了隐私权限
        if (MWCache.userPrivacyAndProtocolAgreeKey) {
            BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
            if (!permission) {
                [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
                    if (!granted) {
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            UIViewController *vc = [GoChat currentVc];
                            if ([vc isKindOfClass:NSClassFromString(@"NTESCTAuthorizeLoginController")] || [vc isKindOfClass:[QX9_GCLoginViewController_MY7 class]]) {
                                [MWAlerter alertLocation];
                            }
                        });
                    }
                }];
                return;
            }
        }
    }
    else{
        int64_t time = MWCache.launchTimePerDayKey;
        // 不是今天
        if (![NSDate isToday:time]) {
            // 写入时间
            MWCache.launchTimePerDayKey = [NSDate timeInterval];
            // 是否同意了隐私权限
            if (MWCache.userPrivacyAndProtocolAgreeKey) {
                BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
                if (!permission) {
                    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
                        if (!granted) {
                            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                                UIViewController *vc = [GoChat currentVc];
                                if ([vc isKindOfClass:NSClassFromString(@"NTESCTAuthorizeLoginController")] || [vc isKindOfClass:[QX9_GCLoginViewController_MY7 class]]) {
                                    [MWAlerter alertLocation];
                                }
                            });
                        }
                    }];
                    return;
                }
            }
        }
    }
}
/**
 *  页面点击事件统一入口操作
 *  type：操作类型
 */
-(void)didCommonAcitonWithOptype:(GCLoginViewControllerType)type{
    
    
    NSString *uaToastString = [NSString stringWithFormat:@"请勾选%@用户协议",kAppName];
    
    switch (type) {
            // 一键登录
        case GCLoginViewControllerTypeQuickLogin:
        {
            if (!self.isCheckProtocol) {
                //[self showToastEnableTouchWithMsg:uaToastString];
                return;
            }
            // 授权登录
            [self authorizeLoginWithIsLogin:YES];
        }
            break;
            // 易盾页面其他手机号登录
        case GCLoginViewControllerTypeNTEOtherPhoneLogin:
        {
            if (!self.isCheckProtocol) {
                [self showToastEnableTouchWithMsg:uaToastString];
                return;
            }
                WeakSelf(self);
                [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance]closeAuthController:^{
                                        StrongSelf(self);
                                        QX9_GCLoginRegisterViewController_MY7 *vc = [QX9_GCLoginRegisterViewController_MY7 new];
                                        [self.navigationController pushViewController:vc animated:YES];
                                    }];
        }
            break;
            // 其他手机号登录
        case GCLoginViewControllerTypeOtherPhoneLogin:
        {
            if (!self.isCheckProtocol) {
                [self showToastEnableTouchWithMsg:uaToastString];
                return;
            }

            QX9_GCLoginRegisterViewController_MY7 *vc = [QX9_GCLoginRegisterViewController_MY7 new];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
            // 微信登录
        case GCLoginViewControllerTypeWechat:
        {
            if (!self.isCheckProtocol) {
                [self showToastEnableTouchWithMsg:uaToastString];
                return;
            }
            if (![MWShareService isWXAppInstalled]) {
                [self showToastEnableTouchWithMsg:@"未安装微信"];
                return;
            }
            WeakSelf(self);
            [MWShareService auth_wechat_login:^(id  _Nonnull response) {
                StrongSelf(self);
                GCLog(@"res = %@",response);
                if (response[@"code"]) {
                    NSString *code = response[@"code"];
                    [self requestLoginThreeAuthWithLoginType:GCLoginType_Wechat code:code];
                }
                else{
                    MWToast.showMsg(@"微信授权失败，请重试");
                }
                
            } failure:^(NSError * _Nonnull error) {
                GCLog(@"error = %@",error);
                MWToast.showMsg(@"微信授权失败，请重试");
            }];
        }
            break;
            // qq登录
        case GCLoginViewControllerTypeQQ:
        {
            if (!self.isCheckProtocol) {
                [self showToastEnableTouchWithMsg:uaToastString];
                return;
            }
            if (![MWShareService isQQInstalled]) {
                [self showToastEnableTouchWithMsg:@"请先安装QQ"];
                return;
            }
            WeakSelf(self);
            [MWShareService auth_qq_login:^(id  _Nonnull response) {
                GCLog(@"res = %@",response);
                StrongSelf(self);
                if (response[@"serverSideCode"]) {
                    NSString *code = response[@"serverSideCode"];
                    [self requestLoginThreeAuthWithLoginType:GCLoginType_QQ code:code];
                }
                else{
                    MWToast.showMsg(@"QQ授权失败，请重试");
                }
                
            } failure:^(NSError * _Nonnull error) {
                GCLog(@"error = %@",error);
                MWToast.showMsg(@"QQ授权失败，请重试");
            }];
        }
            break;
            // 苹果登录
        case GCLoginViewControllerTypeApple:
        {
            if (!self.isCheckProtocol) {
                [self showToastEnableTouchWithMsg:uaToastString];
                return;
            }
            [MWShareService auth_apple_login:^(id  _Nonnull response) {
                GCLog(@"res = %@",response);
                if (response[@"authorizationCode"]) {
                    NSString *code = response[@"authorizationCode"];
                    [self requestLoginThreeAuthWithLoginType:GCLoginType_Apple code:code];
                   // MWToast.showMsg(@"苹果授权失败，请重试");
                }
            } failure:^(NSError * _Nonnull error) {
                GCLog(@"error = %@",error);
                MWToast.showMsg(@"苹果授权失败，请重试");
            }];
        }
            break;
            // 同意/不同意协议
        case GCLoginViewControllerTypeAgree:
        case GCLoginViewControllerTypeDisAgree:
        {
            if (type == GCLoginViewControllerTypeAgree) {
                self.isCheckProtocol = YES;
            }
            else if (type == GCLoginViewControllerTypeDisAgree){
                self.isCheckProtocol = NO;
            }
        }
            break;
            // 用户协议/隐私政策/运营商条款
        case GCLoginViewControllerTypeUserProtocol:
        case GCLoginViewControllerTypePrivacyPolicy:
        case GCLoginViewControllerTypePhoneBrand:
        {
            if (type == GCLoginViewControllerTypePrivacyPolicy) {
                
                NSString *url = [QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeSecretPolicy];
                
                //url = @"http://192.168.31.9:9092/test";
                
                UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url];
                [self.navigationController pushViewController:vc animated:YES];
            }
            else if (type == GCLoginViewControllerTypeUserProtocol){
                UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserPolicy]];
                [self.navigationController pushViewController:vc animated:YES];
            }
        }
            break;
            
        default:
            break;
    }
}

#pragma mark -- 网易易盾相关

// 注册网易
-(void)registerNTE{
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] registerBusinessID];// 注册网易易盾一键登录
    BOOL shouldQL = [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] shouldQuickLogin];
    if (shouldQL) {
        // 快捷登录检查
        WeakSelf(self);
        // 开启定时器
        [self.timer fire];
        self.isNETCallBlock = NO;
        self.mwtoast = MWToast.showHud();
        [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] getPhoneNumberCompletion:^(NSDictionary * _Nonnull resultDic) {
            StrongSelf(self);
            dispatch_async(dispatch_get_main_queue(), ^{
                // 停止定时器
                [self.timer invalidate];
                self.isNETCallBlock = YES;
                [self.mwtoast hide];
                NSNumber *boolNum = [resultDic objectForKey:@"success"];
                self.ydToken = [resultDic objectForKey:@"token"];
                BOOL success = [boolNum boolValue];
                if (success) {
                    [self setCustomUI];
                    [self authorizeLoginWithIsLogin:NO];
                    self.otherPhoneLoginView.hidden = YES;
                } else {
                    /// 预取号失败走降级处理
                    // 其他手机号登录
                    [self otherPhoneLoginView];
                    self.otherPhoneLoginView.hidden = NO;
                }
            });
        }];
    }
    else{
        // 其他手机号登录
        [self otherPhoneLoginView];
        self.otherPhoneLoginView.hidden = NO;
    }
    
}

// 自定义网易易盾授权页
- (void)setCustomUI {
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] setCustomUIWithCurrentVC:self privacyState:self.isCheckProtocol];
    WeakSelf(self);
    [QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance].loginActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        [self didCommonAcitonWithOptype:GCLoginViewControllerTypeQuickLogin];
    };
    [QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance].checkActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        GCLoginViewControllerType type = isChecked ? GCLoginViewControllerTypeAgree : GCLoginViewControllerTypeDisAgree;
        [self didCommonAcitonWithOptype:type];
    };
    [QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance].didLoginNTESQuickLoginManagerCustomViewHandle = ^(GCLoginNTESQuickLoginManagerType opType) {
        GCLog(@"自定义视图");
        StrongSelf(self);
        switch (opType) {
            case GCLoginNTESQuickLoginManagerTypeOtherPhone:
            {
                GCLog(@"其他手机号登录");
                [self didCommonAcitonWithOptype:GCLoginViewControllerTypeNTEOtherPhoneLogin];
            }
                break;
            case GCLoginNTESQuickLoginManagerTypeWechat:
            {
                [self didCommonAcitonWithOptype:GCLoginViewControllerTypeWechat];
            }
                break;
            case GCLoginNTESQuickLoginManagerTypeQQ:
            {
                [self didCommonAcitonWithOptype:GCLoginViewControllerTypeQQ];
            }
                break;
            case GCLoginNTESQuickLoginManagerTypeApple:
            {
                [self didCommonAcitonWithOptype:GCLoginViewControllerTypeApple];
            }
                break;
                
            default:
                break;
        }
    };
}
/**
 *  网易授权
 *  isLogin: 是否是点击，授权登录
 */
- (void)authorizeLoginWithIsLogin:(BOOL)isLogin{
    WeakSelf(self);
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] CUCMCTAuthorizeLoginCompletion:^(NSDictionary * _Nonnull resultDic) {
        NSNumber *boolNum = [resultDic objectForKey:@"success"];
        BOOL success = [boolNum boolValue];
        if (success) {
            NSString *accessToken = [resultDic objectForKey:@"accessToken"];
            StrongSelf(self);
            self.ydAccessToken = accessToken;
            /// 预取号和取号分别获取的token、accessToken，到服务端校验。
            if (isLogin) {
                [self requestLoginWithLoginType:GCLoginType_oauthPhone code:@"" phone:0];
            }
        } else {
            /// 取号失败走降级处理
            GCLog(@"取号失败");
            MWToast.showMsg(@"取号失败");
        }
    }];
}

- (void)resetYdToken {
    
    WeakSelf(self);
    if (self.mwtoast) [self.mwtoast hide];
    self.mwtoast = MWToast.showHud();
    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] getPhoneNumberCompletion:^(NSDictionary * _Nonnull resultDic) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            NSNumber *boolNum = [resultDic objectForKey:@"success"];
            self.ydToken = [resultDic objectForKey:@"token"];
            BOOL success = [boolNum boolValue];
            [self.mwtoast hide];
            if (success) {
                [self setCustomUI];
                @try {
                    if ([[GoChat currentVc] respondsToSelector:@selector(loginButtonDidTipped:)]) {
                        [[GoChat currentVc] performSelector:@selector(loginButtonDidTipped:) withObject:nil];
                    }
                } @catch (NSException *exception) {
                    
                } @finally {
                    
                }
            } else {
                /// 预取号失败走降级处理
                // 其他手机号登录
                [self otherPhoneLoginView];
                self.otherPhoneLoginView.hidden = NO;
            }
        });
    }];
}

#pragma mark -- 接口
// 第三方授权登录前置步骤(微信、苹果、QQ)
-(void)requestLoginThreeAuthWithLoginType:(GCLoginType)loginType code:(NSString *)threeAuthCode{
    WeakSelf(self);
//    GCLoginThreeAuthModel
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCLoginThreeAuthModel.class] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            GCLoginThreeAuthModel *resultModel = response.data;
            [self requestLoginWithLoginType:loginType code:threeAuthCode phone:resultModel.phone];
        }]loginThreeAuthWithLoginType:loginType code:threeAuthCode] ;
}
// 各种方式的登录
-(void)requestLoginWithLoginType:(GCLoginType)loginType code:(NSString *)threeAuthCode phone:(int64_t)phone{
    NSString *ydToken = @"";
    NSString *ydAccessToken = @"";
    if (loginType == GCLoginType_oauthPhone) {
        ydToken = self.ydToken;
        ydAccessToken = self.ydAccessToken;
    }
    WeakSelf(self);
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeDataClass:GCLoginReplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (response.isSuccess) {
                GCLog(@"登录接口成功");
                GCLoginReplyModel *loginReplyModel = response.data;
                GCUserModel *userModel = loginReplyModel.user;
                if (loginReplyModel.isRegister) {
                    MWCache.sendedManRegisterTask = YES;
                }
                
                MWCache.appRegister = loginReplyModel.isRegister;
                
                // 注销中
                if (loginReplyModel.user.revoked == GCAccountRevokedStatusRevoking) {
                    [self revokeLogicWithLoginModel:loginReplyModel];
                    return;
                }
                // 是否完善资料
                if (userModel.isPerfectInfo) {
                    if (userModel.phone > 0) {
                        [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:^{
                            // 进入首页
                            MWCache.user = userModel;
                            [GCModuleService loginSuccessJumpHomeVC];
                            
                        }];
                    }
                    else{
                        // 绑定手机号
                        WeakSelf(self);
                        [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:^{
                            StrongSelf(self);
                            QX9_GCLoginBindPhoneViewController_MY7 *vc = [QX9_GCLoginBindPhoneViewController_MY7 new];
                            vc.userModel = userModel;
                            [self.navigationController pushViewController:vc animated:YES];
                        }];
                    }
                }
                else{
                    // 去完善
                    WeakSelf(self);
                    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:^{
                        StrongSelf(self);
                        QX9_GCImproveInfoViewController_MY7 *vc = [QX9_GCImproveInfoViewController_MY7 new];
                        vc.userModel = userModel;
                        [self.navigationController pushViewController:vc animated:YES];
                    }];
                    
                }
            } else {
                if (response.code == GCResponseCodeFailedAuditEnv && loginType == GCLoginType_oauthPhone ) {
                    [self resetYdToken];
                }
            }
        }]loginByLoginType:loginType cellphone:phone code:@"" ydToken:ydToken ydAccessToken:ydAccessToken threeAuthCode:threeAuthCode password:@"" account:@""];
}

// 检查版本更新
-(void)requestCheakVersion{
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCVersionCheckModel *model = response.data;
            // 审核通过，才检查更新弹窗
            if (model.version.auditStatus == 1) {
                // 强制更新
                if (model.forceUpdate) {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        UIViewController *vc = [GoChat currentVc];
                        if ([vc isKindOfClass:NSClassFromString(@"NTESCTAuthorizeLoginController")] || [vc isKindOfClass:[QX9_GCLoginViewController_MY7 class]]) {
                            [MWAlerter alertVersionWithType:GCVersionAlertTypeForceUpdate title:@"发现新版本" des:model.version.versionDetailInfo actionBlk:^(NSInteger index) {
                                if (index == 0) {
                                    //跳转到应用市场
                                   // [GCModuleService openAppStore];
                                    [GCModuleService gotoDwonload:model.version.url];
                                }
                                
                            } closeBlk:nil];
                        }
                    });
                    
                }
                // 版本升级
                else if (model.upgrade){
                    
                    int64_t lastInnerVersion = MWCache.innerVersion;// 上一次的内部版本
                    int64_t currentInnerVersion = [[NSString gc_innerVersion] longLongValue];
                    // 仅弹一次，点击关闭才算一次，点击升级按钮不算
                    if (model.version.popupTime == 1 && lastInnerVersion != currentInnerVersion) {
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            UIViewController *vc = [GoChat currentVc];
                            if ([vc isKindOfClass:NSClassFromString(@"NTESCTAuthorizeLoginController")] || [vc isKindOfClass:[QX9_GCLoginViewController_MY7 class]]) {
                                GCLog(@"%@",vc);
                                [MWAlerter alertVersionWithType:GCVersionAlertTypeUpdate title:@"发现新版本" des:model.version.versionDetailInfo actionBlk:^(NSInteger index) {
                                    if (index == 0) {
                                        //跳转到应用市场
                                       // [GCModuleService openAppStore];
                                        [GCModuleService gotoDwonload:model.version.url];
                                    }
                                }closeBlk:^{
                                    // 点击关闭
                                    MWCache.innerVersion = [[NSString gc_innerVersion] longLongValue];
                                }];
                            }
                            
                        });
                    }
                }
            }
        }
    }]getVersionCheck];
}

- (void)showToastEnableTouchWithMsg:(NSString *)msg {
    //userInteractionEnabled 当前无效果
    MWToast.showMsg(msg).userInteractionEnabled(YES);
}

#pragma mark - 注销逻辑
-(void)revokeLogicWithLoginModel:(GCLoginReplyModel *)loginReplyModel{
    [MWAlerter alertTitle:@"申请注销" msg:@"您的账号已申请注销现无法正常使用，自申请之时起72小时内若未撤销注销申请，则账号注销成功。" leftTitle:@"撤销" leftAction:^(MWAlerter *alerter) {
        // 撤销注册，直接进入首页
        [[[[GCApi new]makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                [MWAlerter alertTitle:@"撤销成功" msg:@"该账号已恢复使用" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance] closeAuthController:^{
                        // 进入首页
                        loginReplyModel.user.revoked = GCAccountRevokedStatusNormal;
                        MWCache.user = loginReplyModel.user;
                        [GCModuleService loginSuccessJumpHomeVC];
                    }];
                } hideWhenTouchOutside:NO];
            }
            else{
                [self revokeLogicWithLoginModel:loginReplyModel];
            }
        }] cancelRevokedWithUserId:loginReplyModel.user.userId];
       
    } rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        // 退出登录
        WeakSelf(self);
        [[[[GCApi new] makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            WeakSelf(self);
            // 清除token
            [GCModuleService logoutWithIsRoveked:YES];
            self.isCheckProtocol = NO;
            [[QX9_GCLoginNTESQuickLoginManager_MY7 shareInstance]closeAuthController:^{
                self.mwtoast = MWToast.showHud();
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    StrongSelf(self);
                    [self.mwtoast hide];
                    [self registerNTE];
                });
                                    
            }];
        }]userLogout];
        
    } hideWhenTouchOutside:NO];
}
@end
