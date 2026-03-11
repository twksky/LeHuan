//
//  GCMomentModuleService.h
//  AFBrowser
//
//  Created by apple on 2022/1/6.
//
//  动态组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

@class TAUserModel;

@interface GCMomentModuleService : NSObject <MWAssetsProtocol>


/// 获取动态控制器
+ (UIViewController *)getMomentViewController;


/// 获取屏蔽列表
+ (UIViewController *)getShieldViewController;

/// 获取个人动态类别
/// @param userInfo 用户信息
+ (UIViewController *)getUserMomentListWithUserInfo:(TAUserModel *)userInfo;

/// 获取动态相关红点信息
+ (void)getMomentRedDotInfo;

/// 获取动态详情控制器
/// @param momentId 动态id
+ (UIViewController *)getMomentDetailWithMomentId:(int64_t)momentId;

/// 组件外部调用发布动态
/// @param parms 字典
/*
 parms
 {
   image:'', //动态图片 url
   content:'' //动态内容
   w:图片宽
   h:图片高
 }
 */
+ (void)publishMomentWithParms:(NSDictionary *)parms completion:(void (^)(BOOL isSuccess, NSString *errStr))completion;


+ (UIView *)personMomentView;
@end


