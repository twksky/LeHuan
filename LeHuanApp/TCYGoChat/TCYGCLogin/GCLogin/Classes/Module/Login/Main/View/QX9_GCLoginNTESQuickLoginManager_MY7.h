//
//  GCLoginNTESQuickLoginManager.h
//  GCLogin
//
//  Created by pst on 2022/1/18.
//
//  易盾一键登录管理类
#import <Foundation/Foundation.h>
#import <NTESQuickPass/NTESQuickPass.h>
NS_ASSUME_NONNULL_BEGIN

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginNTESQuickLoginManagerType) {
    GCLoginNTESQuickLoginManagerTypeNone = 0,// 未曾处理过
    GCLoginNTESQuickLoginManagerTypeOtherPhone,// 其他手机登录
    GCLoginNTESQuickLoginManagerTypeWechat,// 微信登录
    GCLoginNTESQuickLoginManagerTypeQQ,// qq登录
    GCLoginNTESQuickLoginManagerTypeApple,// 苹果登录
};

@interface QX9_GCLoginNTESQuickLoginManager_MY7 : NSObject

- (instancetype)new __attribute__((unavailable("new not available, call shareInstance instead")));
- (instancetype)init __attribute__((unavailable("new not available, call shareInstance instead")));

+ (instancetype)shareInstance;

/**
 *  @abstract   判断当前上网卡的网络环境和运营商是否可以一键登录（必须开启蜂窝流量，必须上网网卡为移动、电信、联通运营商）
 */
- (BOOL)shouldQuickLogin;

/**
 *  @abstract   初始化配置参数
 *
 */
- (void)registerBusinessID;


/**
 *  @abstract   移动、联通、电信 - 预取号接口，请确保在初始化成功后再调用此方法
 *
 *  @param      phoneNumberHandler  返回预取号结果
 *
 */
- (void)getPhoneNumberCompletion:(void(^)(NSDictionary *resultDic))phoneNumberHandler;

/**
 *  @abstract  授权登录（取号接口），⚠️注意：此方法需嵌套在getPhoneNumberCompletion的回调中使用，且在setupCMModel:或setupCUModel:之后调用
 *
 *  @param      authorizeHandler    登录授权结果回调，包含认证成功和认证失败，认证失败情况包括取号失败、用户取消登录（点按返回按钮）和切换登录方式，可根据code码做后续自定义操作
 *                                  取消登录:移动返回code码200020，联通返回10104
 *                                  切换登录方式:移动返回code码200060，联通返回10105
 */
- (void)CUCMCTAuthorizeLoginCompletion:(void(^)(NSDictionary *resultDic))authorizeHandler;

/**
 *  自定义网易登录的model
 *  currentVC：显示的控制
 *  privacyState：协议是否勾选
 */
-(NTESQuickLoginModel *)setCustomUIWithCurrentVC:(UIViewController *)currentVC privacyState:(BOOL)privacyState;

/**
 *  自定义网易绑定手机号的model
 *  currentVC：显示的控制
 */
-(NTESQuickLoginModel *)setCustomBindUIWithCurrentVC:(UIViewController *)currentVC;

/** 登录按钮点击事件回调 */
@property (nonatomic, copy) void(^loginActionBlock)(BOOL isChecked);
/** 复选框点击事件回调 */
@property (nonatomic, copy) void(^checkActionBlock)(BOOL isChecked);
/// 协议点击事件。 privacyType = 0 默认协议,  privacyType = 1 第一个协议 , privacyType = 2 第二个协议
@property (nonatomic, copy) void(^authPrivacyActionBlock)(int privacyType);

/**
 *  自定义视图区
 */
/** 点击回调 */
@property (nonatomic, copy) void(^didLoginNTESQuickLoginManagerCustomViewHandle)(GCLoginNTESQuickLoginManagerType opType);

/**
 *  @abstract  手动关闭授权页
 *  @param     completionHandler 关闭授权页成功的回调
 */
- (void)closeAuthController:(void(^)(void))completionHandler;
@end

NS_ASSUME_NONNULL_END
