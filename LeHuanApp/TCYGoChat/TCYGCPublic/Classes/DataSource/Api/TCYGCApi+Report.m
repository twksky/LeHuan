//
//  GCApi+Report.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Report.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCDatabase.h"

@implementation TCYGCApi (Report)

/// 获取举报中心列表
-(void)getReportListWithPotion:(int64_t)position type:(GCReportCenterItemType)type {
    NSDictionary *params = @{
        @"pos" : @(position),
        @"size" : @(10),
        @"type" : @(type),
    };
    [[[self makeParameters:params] makeReqOp:(GCReqOp_GetReportList)] SOCKET];
}

/// 获取举报详情
-(void)getReportDetail:(int64_t)reportId {
    [[[self makeParameters:@{@"reportId" : @(reportId)}] makeReqOp:(GCReqOp_GetReportDetail)] SOCKET];
}

/// 获取举报原因列表
-(void)getReportReasonList{
    NSDictionary *params = @{};
    [[[self makeParameters:params]makeReqOp:(GCReqOp_ReportTypeList)] SOCKET];
}

/// 举报
/// @param reasonId 举报原因
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id、家族id，等）
/// @param beReportedUserId 举报人的用户id
/// @param desc 举报描述
/// @param images 举报截图数组
/// @param message 消息
-(void)setReportWithReasonId:(int64_t)reasonId targetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId desc:(NSString *)desc images:(NSArray *)images message:(GCMessage *)message{
    
    /**
     *  普通举报，不带message
     */
    if (!message &&(targetType != GCReportTargetTypeSingleMsg || targetType != GCReportTargetTypeFamilyMsg)) {
        NSDictionary *params = @{
            @"reasonId":@(reasonId),
            @"targetType":@(targetType),
            @"targetId":@(targetId),
            @"beReportedUserId":@(beReportedUserId),
            @"desc":NoneNullString(desc),
            @"images":images,
            @"msg" : @[],
            @"targetMsg":@{},
        };
        
        [[[self makeParameters:params] makeReqOp:(GCReqOp_Report)] SOCKET];
    }
    else{
        /**
         *  单聊/家族群聊举报
         */
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            // 保存消息参数的数组
            NSMutableArray *msgDics = NSMutableArray.array;
            // 获取msg前后各10条消息
            NSArray *msgs = [GCDatabase getMsgsBesideMsg:message count:10];
            for (GCMessage *msg in msgs) {
                // 发送方用户信息，群聊需要获取消息的用户信息
                NSDictionary *sender;
                if (message.conversationType == GCConversationTypeChat) {
                    sender = @{@"id" : @(message.fromId)};
                } else {
                    GCUserModel *user = [GCDatabase getUserWithId:message.fromId];
                    sender = @{
                        @"id" : @(message.fromId),
                        @"account" : NoneNullString(user.account),
                        @"nickname" : NoneNullString(user.nickname),
                    };
                }
                // 构造消息参数
                NSDictionary *msgDic = @{
                    @"conversationType" : @(msg.conversationType),
                    @"msgType" : @(msg.msgType),
                    @"msgId" : @(msg.msgId),
                    @"sendTime" : @(msg.timestamp),
                    @"from" : @(msg.fromId),
                    @"to" : @(msg.toId),
                    @"content" : NoneNullString(msg.content.modelToDto),
                    @"readStatus" : msg.isRead ? @(1) : @(0),
                    @"coinNum" : @(msg.coinNum),
                    @"coinStatus" : @(msg.coinStatus),
//                    @"coinExpireTime" : @(msg.coinExpireTime),
                    @"sender" : sender,
                };
                [msgDics addObject:msgDic];
            }
            // 被举报的消息
            // 发送方用户信息，群聊需要获取消息的用户信息
            NSDictionary *sender;
            if (message.conversationType == GCConversationTypeChat) {
                sender = @{@"id" : @(message.fromId)};
            } else {
                GCUserModel *user = [GCDatabase getUserWithId:message.fromId];
                sender = @{
                    @"id" : @(message.fromId),
                    @"account" : NoneNullString(user.account),
                    @"nickname" : NoneNullString(user.nickname),
                };
            }
            NSDictionary *targetMsgDic = @{
                @"conversationType" : @(message.conversationType),
                @"msgType" : @(message.msgType),
                @"msgId" : @(message.msgId),
                @"sendTime" : @(message.timestamp),
                @"from" : @(message.fromId),
                @"to" : @(message.toId),
                @"content" : NoneNullString(message.content.modelToDto),
                @"readStatus" : message.isRead ? @(1) : @(0),
                @"coinNum" : @(message.coinNum),
                @"coinStatus" : @(message.coinStatus),
//                @"coinExpireTime" : @(message.coinExpireTime),
                @"sender" : sender,
            };
            
            NSDictionary *params = @{
                @"reasonId":@(reasonId),
                @"targetType":@(targetType),
                @"targetId":@(targetId),
                @"beReportedUserId":@(beReportedUserId),
                @"desc":NoneNullString(desc),
                @"images":images,
                @"msg" : msgDics,
                @"targetMsg":targetMsgDic,
            };
            [[[self makeParameters:params] makeReqOp:(GCReqOp_Report)] SOCKET];
        });
    }
}

- (void)requestFamilyAppealStatusWithFamilyId:(int64_t)familyId {
    
    [[[self makeParameters:@{@"id":@(familyId)}] makeReqOp:GCReqop_FamilyStatusCheck] SOCKET];
}




- (void)appealWithType:(GCAppealType)type qqAccount:(NSString *)qqAccount realName:(NSString *)realName phone:(NSString *)phone idNumber:(NSString *)idNum idCardImages:(NSArray *)idCards reason:(NSString *)reason {
    
    NSDictionary *params = @{
        @"type":@(type),
        @"qqAccount":NoneNullString(qqAccount),
        @"realName":NoneNullString(realName),
        @"phone":NoneNullString(phone),
        @"idNumber":NoneNullString(idNum),
        @"idCardImages":idCards,
        @"reason" : NoneNullString(reason),
    };
    [[[self makeParameters:params] makeReqOp:(GCReqop_UserAppeal)] SOCKET];
}

@end
