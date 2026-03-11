//
//  GCApi+Report.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  举报模块接口

#import "TCYGCApi.h"

@class GCMessage;

@interface TCYGCApi (Report)

/// 获取举报原因列表
-(void)getReportReasonList;

/// 获取举报中心列表
-(void)getReportListWithPotion:(int64_t)position type:(GCReportCenterItemType)type;

/// 获取举报详情
-(void)getReportDetail:(int64_t)reportId;

/// 举报
/// @param reasonId 举报原因
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id、家族id，等）
/// @param beReportedUserId 举报人的用户id
/// @param desc 举报描述
/// @param images 举报截图数组
/// @param message 消息
-(void)setReportWithReasonId:(int64_t)reasonId targetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId desc:(NSString *)desc images:(NSArray *)images message:(GCMessage *)message;


- (void)requestFamilyAppealStatusWithFamilyId:(int64_t)familyId;


- (void)appealWithType:(GCAppealType)type qqAccount:(NSString *)qqAccount realName:(NSString *)realName phone:(NSString *)phone idNumber:(NSString *)idNum idCardImages:(NSArray *)idCards reason:(NSString *)reason;

@end



