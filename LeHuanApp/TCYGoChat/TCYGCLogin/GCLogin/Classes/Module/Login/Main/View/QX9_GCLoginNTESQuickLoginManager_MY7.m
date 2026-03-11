//
//  GCLoginNTESQuickLoginManager.m
//  GCLogin
//
//  Created by pst on 2022/1/18.
//

#import "QX9_GCLoginNTESQuickLoginManager_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCLoginThirdLoginView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@implementation QX9_GCLoginNTESQuickLoginManager_MY7

+ (instancetype)shareInstance {
    static QX9_GCLoginNTESQuickLoginManager_MY7 * instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[QX9_GCLoginNTESQuickLoginManager_MY7 alloc] initUniqueInstance];
    });
    return instance;
}

-(instancetype)initUniqueInstance {
    return [super init];
}
/**
 *  @abstract   判断当前上网卡的网络环境和运营商是否可以一键登录（必须开启蜂窝流量，必须上网网卡为移动、电信、联通运营商）
 */
- (BOOL)shouldQuickLogin{
    BOOL shouldQL = [[NTESQuickLoginManager sharedInstance] shouldQuickLogin];
    return shouldQL;
}
/**
 *  @abstract   初始化配置参数
 *
 */
- (void)registerBusinessID{
    [[NTESQuickLoginManager sharedInstance] registerWithBusinessID:[QX9_GCPlistInfo_MY7 neteaseBusinessId]];// 注册网易易盾一键登录
}
/**
 *  @abstract   移动、联通、电信 - 预取号接口，请确保在初始化成功后再调用此方法
 *
 *  @param      phoneNumberHandler  返回预取号结果
 *
 */
- (void)getPhoneNumberCompletion:(void(^)(NSDictionary *resultDic))phoneNumberHandler{
    [[NTESQuickLoginManager sharedInstance] getPhoneNumberCompletion:phoneNumberHandler];
}
/**
 *  @abstract  授权登录（取号接口），⚠️注意：此方法需嵌套在getPhoneNumberCompletion的回调中使用，且在setupCMModel:或setupCUModel:之后调用
 *
 *  @param      authorizeHandler    登录授权结果回调，包含认证成功和认证失败，认证失败情况包括取号失败、用户取消登录（点按返回按钮）和切换登录方式，可根据code码做后续自定义操作
 *                                  取消登录:移动返回code码200020，联通返回10104
 *                                  切换登录方式:移动返回code码200060，联通返回10105
 */
- (void)CUCMCTAuthorizeLoginCompletion:(void(^)(NSDictionary *resultDic))authorizeHandler{
    [[NTESQuickLoginManager sharedInstance] CUCMCTAuthorizeLoginCompletion:authorizeHandler];
}
/**
 *  自定义网易登录的model
 *  currentVC：显示的控制
 *  privacyState：协议是否勾选
 */
-(NTESQuickLoginModel *)setCustomUIWithCurrentVC:(UIViewController *)currentVC privacyState:(BOOL)privacyState{
    NTESQuickLoginModel *model = [[NTESQuickLoginModel alloc] init];
    model.currentVC = currentVC;
    //model.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    model.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    model.presentDirectionType = NTESPresentDirectionPresent;
    //model.authWindowPop = NTESAuthWindowPopBottom;
    model.authWindowPop = NTESAuthWindowPopBottom;
    model.authWindowHeight = 425 - 34 + SafeArea_H;// 授权弹窗高度
   // model.authWindowHeight = Screen_H;
    //model.navTextColor = [UIColor blueColor];
    //model.navBgColor = [UIColor whiteColor];
    //model.backgroundColor = [UIColor whiteColor];
    model.navTextColor = GCColor_Text1;
    model.navBgColor = [UIColor whiteColor];
    model.backgroundColor = [UIColor clearColor];
    
    ///  关闭按钮
    model.closePopImg = [GCLoginModuleService imageNamed:@"没有图"];
    model.closePopImgWidth = 0;
    model.closePopImgHeight = 0;
    model.closePopImgOriginX = Screen_W;
    
    /// logo
    model.logoHidden = YES;
    
    ///  品牌（天翼账号提供认证服务）
    model.brandHidden = YES;

    /// 手机号码
    model.numberFont = GCFont_GilroyBold(28);
    model.numberOffsetX = 0;
    model.numberHeight = 34;
    model.numberOffsetTopY = 10;
    model.numberColor = [UIColor blackColor];

    /// 登录按钮
    model.logBtnTextFont = GCFont_Regular(16);
    model.logBtnTextColor = [UIColor whiteColor];
    model.logBtnText = @"本机一键登录";
    model.logBtnRadius = 6;
    model.logBtnHeight = 50;
    model.logBtnOriginLeft = 32;
    model.logBtnOriginRight = 32;
    model.logBtnOffsetTopY = model.numberOffsetTopY + model.numberHeight + 28; // 手机号高度 + 手机号y值 + 28间距
    //model.logBtnUsableBGColor = GCColor_Main;
    UIColor *color1 = GCColor_Main;
    UIColor *color2 = GCColor_Main;
    model.colors = @[(__bridge id)color1.CGColor,(__bridge id)color2.CGColor];
    
    
    /// 隐私协议
    model.appPrivacyText =  [NSString stringWithFormat:@"同意《默认》和《用户协议》、《隐私协议》"];
    model.appFPrivacyText = @"《用户协议》";
    model.appPrivacyOriginBottomMargin = 50;
    model.appFPrivacyURL = [QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserPolicy];
    model.appSPrivacyText = @"《隐私协议》";
    model.appSPrivacyURL = [QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeSecretPolicy];
    model.progressColor = GCColor_Main;
    model.privacyNavReturnImg = [GCModuleService imageNamed:@"icon_arrow_left_black"];
    model.uncheckedImg = [[GCLoginModuleService imageNamed:@"login_unselect_icon"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    model.checkedImg = [[GCLoginModuleService imageNamed:@"login_select_icon"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    model.checkboxWH = 18;
    model.privacyState = privacyState;
    model.isOpenSwipeGesture = NO;
    model.privacyFont = GCFont_Regular(12);
    //model.privacyColor = GCColor_Text4;
    //model.protocolColor = GCColor_Text2;
    model.privacyColor = [UIColor blackColor];
    model.protocolColor = [UIColor blackColor];
    
    // 自定义区
    WeakSelf(self);
    WeakSelf(model);
    model.customViewBlock = ^(UIView * _Nullable customView) {
        StrongSelf(self);
        customView.backgroundColor = [UIColor clearColor];
        // 其他手机号登录
        UILabel *otherLabel = [[UILabel alloc] init];
        otherLabel.userInteractionEnabled = YES;
        otherLabel.text = @"手机号码登录";
        otherLabel.textAlignment = NSTextAlignmentCenter;
       // otherLabel.textColor = GCColor_Text1;
        otherLabel.textColor = [UIColor blackColor];
        
        otherLabel.font = GCFont_Regular(16);
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(otherPhoneTapAction)];
        [otherLabel addGestureRecognizer:singleTap];
        [customView addSubview:otherLabel];
        [otherLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(customView);
            make.top.equalTo(customView).mas_offset(model.logBtnOffsetTopY + model.logBtnHeight + 10);
            make.height.mas_equalTo(50);
            make.left.equalTo(customView).mas_offset(32);
            make.right.mas_equalTo(-32);
        }];
        
        // 第三方登录
        QX9_GCLoginThirdLoginView_MY7 *thirdView = [QX9_GCLoginThirdLoginView_MY7 new];
        [customView addSubview:thirdView];
        [thirdView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(customView);
//            make.top.equalTo(otherLabel.mas_bottom).mas_offset(80 - 8);
            StrongSelf(model);
            make.bottom.equalTo(model.checkBox.mas_top).mas_offset(-34);
            make.height.mas_equalTo(60);
            make.left.right.equalTo(customView);
        }];
        thirdView.didLoginThirdLoginViewActionHandle = ^(GCLoginThirdLoginViewType opType) {
            StrongSelf(self);
            switch (opType) {
                case GCLoginThirdLoginViewTypeWechat:
                {
                    !self.didLoginNTESQuickLoginManagerCustomViewHandle ?: self.didLoginNTESQuickLoginManagerCustomViewHandle(GCLoginNTESQuickLoginManagerTypeWechat);
                }
                    break;
                case GCLoginThirdLoginViewTypeQQ:
                {
                    !self.didLoginNTESQuickLoginManagerCustomViewHandle ?: self.didLoginNTESQuickLoginManagerCustomViewHandle(GCLoginNTESQuickLoginManagerTypeQQ);
                }
                    break;
                case GCLoginThirdLoginViewTypeApple:
                {
                    !self.didLoginNTESQuickLoginManagerCustomViewHandle ?: self.didLoginNTESQuickLoginManagerCustomViewHandle(GCLoginNTESQuickLoginManagerTypeApple);
                }
                    break;
                    
                default:
                    break;
            }
        };
    };
    
    /**登录按钮点击事件回调*/
    model.loginActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        !self.loginActionBlock ?: self.loginActionBlock(isChecked);
    };

    /**复选框点击事件回调*/
    model.checkActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        !self.checkActionBlock ?: self.checkActionBlock(isChecked);
    };
            
    /**协议点击事件回调*/
    model.privacyActionBlock = ^(int privacyType) {
//        !self.authPrivacyActionBlock ?: self.authPrivacyActionBlock(privacyType);
    };
    [[NTESQuickLoginManager sharedInstance] setupModel:model];
    
    return model;
}

/**
 *  自定义网易绑定手机号的model
 *  currentVC：显示的控制
 */
-(NTESQuickLoginModel *)setCustomBindUIWithCurrentVC:(UIViewController *)currentVC{
    NTESQuickLoginModel *model = [[NTESQuickLoginModel alloc] init];
    model.currentVC = currentVC;
    model.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    model.presentDirectionType = NTESPresentDirectionPresent;
    model.authWindowPop = NTESAuthWindowPopBottom;
    model.authWindowHeight = Screen_H - (266 - 20 + StatusBar_H);// 授权弹窗高度
    model.navTextColor = [UIColor blueColor];
    model.navBgColor = [UIColor whiteColor];
    model.backgroundColor = [UIColor whiteColor];
    
    ///  关闭按钮
    model.closePopImg = [GCLoginModuleService imageNamed:@"没有图"];
    model.closePopImgWidth = 0;
    model.closePopImgHeight = 0;
    model.closePopImgOriginX = Screen_W;
    
    /// 隐私条款
    model.appPrivacyOriginRightMargin = Screen_W;
    model.checkedHidden = YES;
    /// logo
    model.logoHidden = YES;
    
    ///  品牌（天翼账号提供认证服务）
    model.brandHidden = NO;
    model.brandOffsetX = 0;
    model.brandOffsetTopY = 50;
    model.brandFont = GCFont_Regular(16);

    /// 手机号码
    model.numberFont = GCFont_GilroyBold(28);
    model.numberOffsetX = 0;
    model.numberHeight = 34;
    model.numberOffsetTopY = 1;

    /// 登录按钮
    model.logBtnTextFont = GCFont_Regular(16);
    model.logBtnTextColor = [UIColor whiteColor];
    model.logBtnText = @"一键绑定";
    model.logBtnRadius = 10;
    model.logBtnHeight = 50;
    model.logBtnOriginLeft = 32;
    model.logBtnOriginRight = 32;
    model.logBtnOffsetTopY = model.brandOffsetTopY + model.brandHeight + 44;
    model.logBtnUsableBGColor = GCColor_Main;
    
    /**登录按钮点击事件回调*/
    WeakSelf(self);
    model.loginActionBlock = ^(BOOL isChecked) {
        StrongSelf(self);
        !self.loginActionBlock ?: self.loginActionBlock(isChecked);
    };

    [[NTESQuickLoginManager sharedInstance] setupModel:model];
    
    return model;
}

/**
 *  @abstract  手动关闭授权页
 *  @param     completionHandler 关闭授权页成功的回调
 */
- (void)closeAuthController:(void(^)(void))completionHandler{
    [[NTESQuickLoginManager sharedInstance] closeAuthController:completionHandler];
}

#pragma mark -- action
// 其他手机号登录
-(void)otherPhoneTapAction{
    !self.didLoginNTESQuickLoginManagerCustomViewHandle ?: self.didLoginNTESQuickLoginManagerCustomViewHandle(GCLoginNTESQuickLoginManagerTypeOtherPhone);
}

@end
