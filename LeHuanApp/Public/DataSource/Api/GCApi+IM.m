//
//  GCApi+IM.m
//  GCPublic
//
//  Created by apple on 2022/1/12.
//



#import "GCDefines_Notification.h"
#import "GCPublic.h"
#import "GCDataBase.h"
@implementation GCApi (IM)


#pragma mark - 用户关系相关
/// 获取亲密列表
/// @param param 自定参数
- (void)getCloseRelationListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetCloseRelationList] SOCKET];
}

/// 获取好友列表
/// @param param 自定参数
- (void)getFriendListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFriendList] SOCKET];
}

+ (void)getFriendLoginSuccess {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [[[[GCApi.new makeParameters:@{@"pos":@0,@"size":@1000,@"orderBy":@1}] makeWillSuccessHandler:^(MWResponseModel *response) {
            NSArray *array = [response.data valueForKey:@"items"];
            [array enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                TAUserModel *user = [TAUserModel yy_modelWithJSON:[obj valueForKey:@"user"]];
                if (user) {
                    user.isAttention = YES;
                    user.isFans = YES;
                    MWDS_Sync(user,nickname.avatar.isAttention.isFans);
                }
            }];

        }] makeReqOp:GCReqOp_GetFriendList] SOCKET];
    });


}

/// 获取关注列表
/// @param param 自定参数
- (void)getAttentionListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetAttentionList] SOCKET];
}

/// 获取粉丝列表
/// @param param 自定参数
- (void)getFansListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFansList] SOCKET];
}

/// 关注某用户
/// @param userId 用户id
- (void)payAttentionUserWithUserId:(int64_t)userId {
   // [[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_PayAttention] SOCKET];
    
    [[[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_PayAttention] makeWillSuccessHandler:^(MWResponseModel *response) {
        [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_DidPayOrCancelAttention object:nil];
    }]SOCKET];
}

/// 取消关注某人
/// @param userId 用户id
- (void)cancelAttentionUserWithUserId:(int64_t)userId {
    //[[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_CancelAttention] SOCKET];
    [[[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_CancelAttention] makeWillSuccessHandler:^(MWResponseModel *response) {
        
        [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_DidPayOrCancelAttention object:nil];
            
    }]SOCKET];
}

/// 移除粉丝
/// @param userId 用户id
- (void)removeFansWithUserId:(int64_t)userId {
    [[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_RemoveFans] SOCKET];
}

/// 移出亲密的人
/// @param userId 用户id
- (void)removeRemoveIntimacyWithUserId:(int64_t)userId {
    [[[self makeParameters:@{@"userId":@(userId)}] makeReqOp:GCReqOp_RemoveIntimacy] SOCKET];
}

/// 拉黑/解除拉黑
/// @param isUnblock YES解除拉黑
/// @param targetType 拉黑类型
/// @param targetId 目标id
- (void)beBlockWithIsUnBlock:(BOOL)isUnblock
                  targetType:(GCBlockType)targetType
                    targetId:(int64_t)targetId {
    
    [[[[self makeParameters:@{@"isUnblock":[NSNumber numberWithBool:isUnblock],@"targetType":@(targetType),@"targetId":@(targetId)}] makeReqOp:GCReqOp_BlockOrUnBlock] makeWillSuccessHandler:^(MWResponseModel *response) {
        if (isUnblock) {
            
        } else {
            
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UserBlockSuccess object:@(targetId)];
        }
    }] SOCKET];
}


/// 获取拉黑用户列表
/// @param pos 位置
/// @param size 大小
- (void)getBlockListWithPos:(int64_t)pos size:(int32_t)size {
    
    [[[self makeParameters:@{@"pos":@(pos),@"size":@(size)}] makeReqOp:GCReqOp_BlockList] SOCKET];
    
}

- (void)changeOtherUserSettingWithType:(GCUserSettingType)type value:(NSString *)value targetId:(int64_t)userId {
    NSDictionary *param = @{
        @"type": @(type),
        @"value": value.length ? value : @"",
        @"targetId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_RemarkUser] SOCKET];
}

/// 查询用户在线状态
/// @param ids // 限制最多20个，多的不做查询处理
//- (void)queryUserOnline:(NSArray *)ids
//{
//    NSDictionary *param = @{
//        @"ids":ids
//    };
//    [[[self makeParameters:param] makeReqOp:GCReqOp_GetUserOnlineReqV2] SOCKET];
//}


@end
