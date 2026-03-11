//
//  GCMineNTESQuickManager.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/22.
//

#import "QX9_GCMineNTESQuickManager_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCPlistInfo_MY7.h"

@implementation QX9_GCMineNTESQuickManager_MY7

+ (instancetype)shareInstance {
    static QX9_GCMineNTESQuickManager_MY7 * instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[QX9_GCMineNTESQuickManager_MY7 alloc] initUniqueInstance];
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


@end

