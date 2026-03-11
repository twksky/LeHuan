//
//  GCMineModuleService.h
//  GCMine
//
//  Created by alfie on 2022/1/12.
//
//  我的组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCAuthListModel.h>)
#import <GCPublic/GCAuthListModel.h>
#else
#import "GCAuthListModel.h"
#endif

#import "GCDefines_Enum.h"

#if __has_include(<GCPublic/GCUserModel.h>)
#import <GCPublic/GCUserModel.h>
#else
#import "GCUserModel.h"
#endif


@interface GCMineModuleService : NSObject <MWAssetsProtocol>

/// 获取我的控制器
+ (UIViewController *)getMineViewController;

/// 获取用户详情控制器
+ (UIViewController *)getUserInfoViewController:(int64_t)userId withFromType:(GCUserDetailFromType)fromType;

/// 获取真人认证控制器
+ (UIViewController *)getRealAuthViewController;
/// 身份认证
+ (UIViewController *)getIdAuthViewController;

/// 获取语音签名控制器
+ (UIViewController *)getVoiceSignatureViewController;

/// 获取任务中心控制器
+ (UIViewController *)getTaskViewController;

/// 获取充值控制器
+ (UIViewController *)getRechangeViewController;

/// 获取我的相册添加控制器
+ (UIViewController *)getGCUserInfoAblumViewController;

/// 获取认证cell
+ (UITableViewCell *)getAuthCellWithIconName:(NSString *)iconName
                                       title:(NSString *)title
                                        desc:(NSString *)desc
                                      isAuth:(GCAuthStatus)isAuth
                                        type:(GCAuthType)type
                              identifier:(NSString *)identifier
                                     authBlk:(void(^)(GCAuthType type))authBlk;

/// 获取收支记录控制器
+ (UIViewController *)getGCCoinRecordViewController;

/// 获取我的收益控制器
+ (UIViewController *)getGCIncomeViewController;

/// 我的认证页
+ (UIViewController *)getMyAuthViewController;

/// 注销账号
+ (UIViewController *)getDeleteAccountViewController;

/// 贵族中心
+ (UIViewController *)getNobleCenterViewController;

/// 贵族中心
/// @param nobleId 贵族id，用于默认选择对应贵族tab
/// @param isSendMode 是否为赠送给他人模式
/// @param targetUserId 赠送目标用户id
+ (UIViewController *)getNobleViewControllerWithNobleId:(int64_t)nobleId
                                             isSendMode:(BOOL)isSendMode
                                           targetUserId:(int64_t)targetUserId;

/// 隐私设置
+ (UIViewController *)getSecretSettingViewController;

/// 贵族特权设置
+ (UIViewController *)getNobleSettingViewController;

/// 获取谁看过我控制器
+ (UIViewController *)getHistoryViewController;

/// 获取 他人自我介绍 控制器
+ (UIViewController *)getOtherIntroduceViewController;

///获取收费设置界面
+ (UIViewController *)getChargeSetingViewController;

///自我介绍编辑页
+ (UIViewController *)getIntroduceEditViewController;

+ (UIViewController *)getEditInfoViewControlle;

///通用设置
+ (UIViewController *)getNormalSettingViewController;

///积分清单
+ (UIViewController *)getGCExchangeRecordViewController;

///获取新消息通知设置页
+ (UIViewController *)getNewMsgSettingViewController;

// 上传事件
+ (UIViewController *)getUploadVideoShowViewController;


+ (UIViewController *)getPhoneAuthViewController;

// 礼物背包
+ (UIViewController *)getKnapsackViewControllerWithIndex:(NSInteger)index;

/// 签到弹窗
/// @param isAuto 是否自动，自动一天显示一次， 非自动手动调用
/// @param isShowHud 接口是否展示loading，首页不展示
+ (void)showSignInAlertIsAuto:(BOOL)isAuto isShowHud:(BOOL)isShowHud successBlk:(void(^)(void))successBlk;

/// 语音签名是否审核中
+ (void)voiceSignatureIsWaitForReview:(void(^)(BOOL isReview))checkBlk;

/// 跳转客服控制器
+ (void)pushCustomerServiceViewController;
+ (void)pushCustomerServiceViewController:(GCUserModel *)user;
/// 跳转客服控制器，并带上商品名字和recordId 和giftId
//+ (void)pushCustomerServiceViewControllerWithName:(NSString *)Name recordId:(int64_t)recordId giftId:(int64_t)giftId pictureUrlString:(NSString *)pictureUrlString;

+ (void)pushCustomerServiceViewControllerWithCode:(NSString *)code;

/// 实名认证 跳转
+ (void)idAuthPush;

/// 我的红点数
+ (void)getMineTabPoint;

+ (UIViewController *)getAccostViewController ;



+ (UIViewController *)getEditWeChatVc;

@end


