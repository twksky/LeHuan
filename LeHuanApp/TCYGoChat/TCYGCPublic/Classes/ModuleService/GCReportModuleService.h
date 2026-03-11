//
//  GCReportModuleService.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  举报模块组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@interface GCReportModuleService : NSObject <MWAssetsProtocol>

/// 获取举报中心控制器
+ (UIViewController *)getReportCenterViewController;


///  获取举报控制器
/// @param reportResulltBlock 反馈结果
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param reasonId 举报原因id
/// @param message 消息前后5条
+(UIViewController *)getReportViewControllerWithTargetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId reasonId:(int64_t)reasonId message:(GCMessage *)message reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock;
/// 获取原因列表
/// @param currentVC 当前控制器
/// @param reportResulltBlock 反馈结果
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
+(void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC targetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId message:(GCMessage *)message reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock;

/// 举报
/// @param currentVC 当前控制器
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
/// @param didSelectTypeBlock 选中某个举报类型回调
/// @param reportResulltBlock 举报结果回调
+(void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC
                              targetType:(GCReportTargetType)targetType
                                targetId:(int64_t)targetId
                        beReportedUserId:(int64_t)beReportedUserId
                                 message:(GCMessage *)message
                      didSelectTypeBlock:(dispatch_block_t)didSelectTypeBlock
                      reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock;

+ (void)requestFamilyFreedStatus:(NSString *)familyAccount familyId:(int64_t)familyId showAlert:(BOOL)show appealStatusComplete:(void(^)(GCFamilyStatus status,id model, NSString *account))complete;


/// 请求appeal status 包括弹窗
+ (void)requestUserAccount:(NSString *)account appealStatusComplete:(void(^)(GCAccountStatus status, id model,BOOL isCancel,NSString *account))complete;


///跳转申诉 model : GCUserAppealModel 或  GCFamilyAppealModel
+ (void)showAppealViewControllerWithModel:(id)model targetAccount:(NSString *)targetAccount;


/// 举报消息
+ (void)reportMessagae:(GCMessage *)message completion:(void (^)(BOOL isSuccess))completion;


@end


