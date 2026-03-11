//
//  GCMineModuleService.h
//  GCMine
//
//  Created by apple on 2022/1/12.
//
//  我的组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>
#import "GCAuthListModel.h"
#import "GCDefines_Enum.h"



@interface GCMineModuleService : NSObject <MWAssetsProtocol>

/// 获取我的控制器
+ (UIViewController *)getMineViewController;

/// 获取用户详情控制器
+ (UIViewController *)getUserInfoViewController:(int64_t)userId withFromType:(GCUserDetailFromType)fromType;

/// 获取真人认证控制器
//+ (UIViewController *)getRealAuthViewController;
/// 身份认证
//+ (UIViewController *)getIdAuthViewController;

/// 获取语音签名控制器
+ (UIViewController *)getVoiceSignatureViewController;

/// 获取我的相册添加控制器
+ (UIViewController *)getGCUserInfoAblumViewController;

/// 获取认证cell
//+ (UITableViewCell *)getAuthCellWithIconName:(NSString *)iconName
//                                       title:(NSString *)title
//                                        desc:(NSString *)desc
//                                      isAuth:(GCAuthStatus)isAuth
//                                        type:(GCAuthType)type
//                              identifier:(NSString *)identifier
//                                     authBlk:(void(^)(GCAuthType type))authBlk;

/// 获取收支记录控制器
//+ (UIViewController *)getGCCoinRecordViewController;

/// 获取我的收益控制器
//+ (UIViewController *)getGCIncomeViewController;

/// 我的认证页
//+ (UIViewController *)getMyAuthViewController;

/// 注销账号
//+ (UIViewController *)getDeleteAccountViewController;

/// 隐私设置

/// 获取谁看过我控制器
//+ (UIViewController *)getHistoryViewController;

/// 获取 他人自我介绍 控制器
+ (UIViewController *)getOtherIntroduceViewController;

///获取收费设置界面
//+ (UIViewController *)getChargeSetingViewController;

///自我介绍编辑页
+ (UIViewController *)getIntroduceEditViewController;

+ (UIViewController *)getEditInfoViewControlle;

///通用设置
+ (UIViewController *)getNormalSettingViewController;

///积分清单
//+ (UIViewController *)getGCExchangeRecordViewController;

///获取新消息通知设置页
+ (UIViewController *)getNewMsgSettingViewController;

// 上传事件
//+ (UIViewController *)getUploadVideoShowViewController;


+ (UIViewController *)getPhoneAuthViewController;

// 礼物背包
//+ (UIViewController *)getKnapsackViewControllerWithIndex:(NSInteger)index;

/// 语音签名是否审核中
+ (void)voiceSignatureIsWaitForReview:(void(^)(BOOL isReview))checkBlk;

/// 跳转客服控制器
+ (void)pushCustomerServiceViewController;

/// 实名认证 跳转
+ (void)idAuthPush;

/// 我的红点数
+ (void)getMineTabPoint;

+ (UIViewController *)getAccostViewController;


@end


