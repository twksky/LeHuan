//
//  GCReportReasonListManager.h
//  AFBrowser
//
//  Created by pst on 2022/2/21.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
@class GCMessage;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCReportReasonListManager_MY7 : NSObject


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
                      didSelectTypeBlock:(dispatch_block_t _Nullable)didSelectTypeBlock
                      reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock;

@end

NS_ASSUME_NONNULL_END
