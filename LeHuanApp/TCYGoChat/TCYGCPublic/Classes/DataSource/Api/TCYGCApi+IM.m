//
//  GCApi+IM.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+IM.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCDefines_Notification.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDatabase.h>
@implementation TCYGCApi (IM)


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
                GCUserModel *user = [GCUserModel yy_modelWithJSON:[obj valueForKey:@"user"]];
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
            [MWCache.blockUserIds removeObject:@(targetId)];
        } else {
            NSMutableArray *array = [[NSMutableArray alloc] initWithArray:MWCache.blockUserIds];
            if (![array containsObject:@(targetId)]) {
                [array addObject:@(targetId)];
            }
            MWCache.blockUserIds = array;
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
    [[[[self makeParameters:param] makeHudOption:MWProgressHudOptionAll] makeReqOp:GCReqOp_RemarkUser] SOCKET];
}


#pragma mark - 群相关
/// 获取群成员列表
/// @param param 自定义参数(GCReqMemberListModel)
- (void)getGroupMemberListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberList] SOCKET];
}

/// 搜索群成员
/// @param gId 家族群id
/// @param keyword 搜索内容
- (void)searchGroupMemberWithId:(int64_t)gId keyword:(NSString *)keyword {
    NSDictionary *param = @{
        @"keyword": keyword.length ? keyword : @"",
        @"id": @(gId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberSearch] SOCKET];
}

/// 移除群成员
/// @param familyId 家族id
/// @param userId 用户id
- (void)kickOutMemberWithFamilyId:(int64_t)familyId userId:(int64_t)userId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
        @"userId": @(userId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyRemoveMember] SOCKET];
}

/// 对群成员禁言
/// @param param 请求参数（GCReqMuteMemberModel）
- (void)muteMemberWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyBannedMember] SOCKET];
}

/// 设置群成员角色
/// @param param 请求参数（GCReqSetMemberRoleModel）
- (void)setMemberRoleWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberRoleSet] SOCKET];
}

- (void)getGroupMemberWithFamilyId:(int64_t)familyId memberIds:(NSArray *)ids {
    
    [[[self makeParameters:@{@"id":@(familyId),@"userIds":ids}] makeReqOp:GCReqOp_GetFamilyMember] SOCKET];
}

//MARK: 红包

/// 发送红包
/// @param type 红包类型
/// @param targetId 接收id
/// @param coinNum 红包总金币
/// @param count 红包个数
/// @param attach 附言
- (void)sendRedPacketWithType:(GCRedPacketType)type targetId:(int64_t)targetId totalCoinNum:(int64_t)coinNum count:(int32_t)count attach:(NSString *)attach {
    
    NSDictionary *param = @{
        @"type": @(type),
        @"targetId": @(targetId),
        @"totalCoinNum" : @(coinNum),
        @"num":@(count),
        @"attach":attach ?: @"恭喜发财，大吉大利"
    };
   [[[self makeParameters:param] makeReqOp:GCReqOp_RedPacketSend] SOCKET];

}

- (void)getUnreceiveRedPacketListWithFamily:(int64_t)familyId {
    [[[[self makeParameters:@{@"familyId":@(familyId)}] makeReqOp:GCReqOp_RedPacketUnReceiveList] makeHudOption:MWProgressHudOptionOnlyMessage] SOCKET];

}


#pragma mark- 聊天室 聊天广场/家族 共用接口
/// 创建家族/聊天室
/// @param name 名称
/// @param avatar 头像
/// type<int32>, 1:家族 2:聊天室
- (void)createFamilyWithName:(NSString *)name avatar:(NSString *)avatar t:(int32_t)t {
    NSDictionary *param = @{
        @"name": name,
        @"avatar": avatar,
        @"t" : @(t),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_CreateFamily] SOCKET];
}


/// 获取家族信息
/// @param familyId id
- (void)getFamilyInfoWithFamilyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"id": @(familyId),
    };
    [[[[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyHome] makeDataClass:GCFamilyDetailModel.class] makeWillSuccessHandler:^(MWResponseModel *response) {
        GCFamilyDetailModel *model = response.data;
        model.info.notDisturb = model.notDisturb;
        model.info.role = model.role;
        model.info.inFamily = model.inFamily;
        model.info.muteStatus = model.muteStatus;

        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedFamilyUpdate object:model.info];
        if (model.inFamily && MWCache.user.family.familyId == model.info.familyId) {
            MWCache.user.family = model.info;
            MWCache.user = MWCache.user;
            [GCDatabase getConversationWithId:MWCache.user.family.familyId type:GCConversationTypeGroupChat createIfNotExit:YES];
        }
    }] SOCKET];
}


/// 关注家族
/// @param familyId 家族id
/// @param follow 是否关注
- (void)focusOnFamilyWithFamilyId:(int64_t)familyId follow:(BOOL)follow {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"follow": @(follow),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyFocusOn] SOCKET];
}


/// 申请加入家族
/// @param familyId id
/// @param reason 理由
- (void)applyJoinFamilyWithFamilyId:(int64_t)familyId reason:(NSString *)reason {
    NSMutableDictionary *param = [NSMutableDictionary dictionary];
    [param setObject:@(familyId) forKey:@"id"];
    if (reason.length) {
        [param setObject:reason forKey:@"reason"];
    }
  
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyApply] SOCKET];
}

/// 退出家族
/// @param familyId id
- (void)exitFamilyWithFamilyId:(int64_t)familyId reason:(NSString *)reason {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"reason" : reason.length ? reason : @"",
    };
    [[[[self makeParameters:param] makeReqOp:GCReqOp_FamilyExit] makeHudOption:MWProgressHudOptionAll] SOCKET];
}


/// 成员列表
/// @param pos 位置
/// @param size 尺寸
/// @param familyId 家族id
/// @param rankType 排序类型
- (void)getFamilyMembersWithPos:(int64_t)pos size:(int64_t)size familyId:(int64_t)familyId rankType:(GCFamilyMemberRankType)rankType {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"pos": @(pos),
        @"size": @(size),
        @"rankType": @(rankType),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberList] SOCKET];
}

- (void)getFamilyTopMsgWithFamilyId:(int64_t)familyId {
    
    [[[self makeParameters:@{@"id":@(familyId)}] makeReqOp:GCReqOp_GetFamilyTopMsg] SOCKET];
    
}


/// 家族申请处理
/// @param applyIds 申请id数组
/// @param handleStatus 处理状态
- (void)applyJoinFamilyOpWithApplyIds:(NSArray *)applyIds handleStatus:(GCFamilyApplyStatus)handleStatus {
    NSDictionary *param = @{
        @"ids": applyIds,
        @"handleStatus": @(handleStatus),
    };
    [[[[self makeParameters:param] makeReqOp:GCReqOp_FamilyApplyManager] makeHudOption:MWProgressHudOptionOnlyHud] SOCKET];
}


/// 家族申请记录
/// @param familyId 家族id
/// @param pos 位置
/// @param size 尺寸
- (void)getFamilyApplyRecordWithFamilyId:(int64_t)familyId pos:(int64_t)pos size:(int64_t)size {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyApplyRecord] SOCKET];
}

/// 家族退出记录
/// @param familyId 家族id
/// @param pos 位置
/// @param size 尺寸
- (void)getFamilyExitRecordWithFamilyId:(int64_t)familyId pos:(int64_t)pos size:(int64_t)size {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyExitRecord] SOCKET];
}

/// 搜索成员
/// @param familyId 家族id
/// @param keyword 关键字
- (void)searchMemberInFamilyWithFamilyId:(int64_t)familyId keyword:(NSString *)keyword {
    NSDictionary *param = @{
        @"id": @(familyId),
        @"keyword": keyword,
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberSearch] SOCKET];
}


/// 搜索家族
/// @param account 家族账号
- (void)searchFamilyWithAccount:(NSString *)account {
    NSDictionary *param = @{
        @"account": account,
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilySearch] SOCKET];
}



/// 禁言用户
/// @param familyId 家族id
/// @param userId 用户id
/// @param status 状态
- (void)muteMemberWithFamilyId:(int64_t)familyId userId:(int64_t)userId status:(GCFamilyMemberMuteType)status {
    NSDictionary *param = @{
        @"familyId": @(familyId),
        @"userId": @(userId),
        @"status": @(status),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyBannedMember] SOCKET];
}


/// 设置家族成员角色
/// @param familyId 家族id
/// @param userId 用户id
/// @param role 角色类型
- (void)setFamilyMemberRoleWithFamilyId:(int64_t)familyId userId:(int64_t)userId role:(GCFamilyMemberRoleType)role {
    NSDictionary *param = @{
        @"familyId": @(familyId),
        @"userId": @(userId),
        @"role": @(role),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyMemberRoleSet] SOCKET];
}


/// 进入家族聊天页面
/// @param familyId 家族id
- (void)enterFamilyChatWithFamilyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyVisitChatView] SOCKET];
}

/// 离开家族聊天页面
/// @param familyId 家族id
- (void)exitFamilyChatWithFamilyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyExitChatView] SOCKET];
}

- (void)transferLeaderWithFamilyId:(int64_t)familyId userId:(int64_t)userId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
        @"userId": @(userId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyUpdateLeaderLetIn] SOCKET];
    
}

///顶部语聊房
- (void)getHotestAudioRoomWithFamilyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_AudioRoomTopHot] SOCKET];
}


/// 全部聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getAllChatSqualListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ChatSqualAll] SOCKET];
}

/// 同城聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomSameCityListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ChatRoomSameCity] SOCKET];
}

/// 最近访问聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomRecentVisitListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ChatRoomRecentVisit] SOCKET];
}

/// 关注聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomFocusOnListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ChatRoomFocusOn] SOCKET];
}

/// 官方聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomGovListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ChatRoomGov] SOCKET];
}

/// 获取家族列表
/// @param pos 位置
/// @param size 尺寸
/// @param t 类型
- (void)getFamilyListWithPos:(int64_t)pos size:(int32_t)size t:(GCFamilyListType)t {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
        @"t": @(t),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyList] SOCKET];
}

/// 获取我的家族信息
- (void)getMyFamilyInfo {

    [[[[self makeParameters:nil] makeReqOp:GCReqOp_MyFamilyInfo] makeWillSuccessHandler:^(MWResponseModel *response) {
        if (response.data) {
            GCFamilyDetailModel *model = response.data;
            model.info.notDisturb = model.notDisturb;
            model.info.role = model.role;
            model.info.inFamily = model.inFamily;
            model.info.muteStatus = model.muteStatus;
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedFamilyUpdate object:model.info];
            if (model.inFamily && MWCache.user.family.familyId == model.info.familyId) {
                MWCache.user.family = model.info;
                MWCache.user = MWCache.user;
            }
        }
    }] SOCKET];
}

///更新家族信息
- (void)updateFamilyWithType:(GCFamilyUpdateType)type famiyId:(int64_t)familyId value:(NSString *)value {
    NSDictionary *param = @{
        @"t" : @(type),
        @"familyId": @(familyId),
        @"value": value.length ? value : @"",
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyUpdate] SOCKET];
}

/// 创建家族权限判断
- (void)checkCreateFamilyPermission {
  
    [[[self makeParameters:nil] makeReqOp:GCReqOp_CreateFamilyPremission] SOCKET];
}

/// 家族权限
- (void)getFamilyPermissionWithFamilyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"id": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyPermission] SOCKET];
}

///解散家族
- (void)dissloveFamilyWithId:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[[self makeParameters:param] makeReqOp:GCReqOp_FamilyDissolve] makeHudOption:MWProgressHudOptionAll] SOCKET];
}

/// 家族签到
- (void)familySignInWithId:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilySignIn] SOCKET];
}

/// 获取家族推荐列表
- (void)getRecommendFamilys {
    [[[self makeParameters:nil] makeReqOp:GCReqOp_GetRecommendFamily] SOCKET];
}

/// 获取家族魅力/土豪排行榜
/// @param param (GCReqFamilyRankListModel)
- (void)getFamilyRankListWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetFamilyRankList] SOCKET];
}

/// 获取家族加入红包信息
/// @param familyId 家族id
- (void)getFamilyJoinRedPackInfo:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId": @(familyId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyJoinRedPack] SOCKET];
}

/// 更新家族加入红包信息
/// @param param (GCReqUpdateFamilyJoinRedPackModel)
- (void)updateFamilyJoinRedPackInfoWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_UpdateFamilyJoinRedPack] SOCKET];
}

/// 添加金币到家族加入红包池
/// @param familyId 家族id
/// @param coinNum 金币数
- (void)addFamilyJoinRedPack:(int64_t)familyId coinNum:(int64_t)coinNum {
    NSDictionary *param = @{
        @"familyId": @(familyId),
        @"coinNum": @(coinNum),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_AddUpdateFamilyJoinRedPack] SOCKET];
}

/// 批量申请加入家族
/// @param familyIds 家族id
- (void)applyJoinFamily:(NSArray<NSNumber *> *)familyIds {
    NSDictionary *param = @{
        @"ids": familyIds,
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ApplyJoinFamily] SOCKET];
}

#pragma mark- 红包

- (void)getRedPacketReceiveInfoWithId:(int64_t)packetId {

    NSDictionary *param = @{
        @"id": @(packetId),
    };

    [[[[self makeParameters:param] makeReqOp:GCReqOp_RedPacketReceiveInfo] makeHudOption:MWProgressHudOptionAll] SOCKET];
}

- (void)reciveRedPacketWithId:(int64_t)packetId {
    NSDictionary *param = @{
        @"id": @(packetId),
    };

    [[[[self makeParameters:param] makeReqOp:GCReqOp_RedPacketReceive] makeHudOption:MWProgressHudOptionAll] SOCKET];
}

/// 事件上报
/// @param event 事件
/// @param targetId 目标id
- (void)eventReportWithEvent:(GCEventType)event targetId:(int64_t)targetId {
    
}

#pragma mark - 空投
/// 空投领取详情
/// @param eventId 事件id
- (void)aridropDetailWithEventId:(int64_t)eventId{
    NSDictionary *param = @{
        @"id": @(eventId),
    };

    [[[[self makeParameters:param] makeReqOp:GCReqOp_AirdropReceiveDetail] makeHudOption:MWProgressHudOptionAll] SOCKET];
}

/// 获取空投列表
/// @param LastSyncTime 最后一次获取时间
- (void)getAirdropListWithLastTime:(int64_t)LastSyncTime {
    NSDictionary *param = @{
        @"LastSyncTime": @(LastSyncTime),
    };

    [[[[self makeParameters:param] makeReqOp:GCReqOp_AirdropList] makeHudOption:MWProgressHudOptionAll] SOCKET];
}

/// 发空投
/// @param airdropId 空投id
/// @param targetId 群组id
/// @param delay 是否延迟5分钟后才可领取
- (void)sendAirdropWithId:(int64_t)airdropId
                 targetId:(int64_t)targetId
                    delay:(BOOL)delay {
    
    NSDictionary *param = @{
        @"id": @(airdropId),
        @"targetId": @(targetId),
        @"delay": @(delay),
    };

    [[[[self makeParameters:param] makeReqOp:GCReqOp_SendAirdrop] makeHudOption:MWProgressHudOptionOnlyHud] SOCKET];
}

/// 领取空投
- (void)receiveAirDrop:(int64_t)airDropId {
    [[[self makeParameters:@{@"id" : @(airDropId)}] makeReqOp:GCReqOp_ReceiveAirDrop] SOCKET];
}

/// 获取未领取的空投队列
- (void)getUnreceivedAirDrops:(int64_t)familyId {
    [[[self makeParameters:@{@"familyId" : @(familyId)}] makeReqOp:GCReqOp_GetUnreceivedAirDrops] SOCKET];
}

#pragma mark - 活动

/// 获取家族活动列表
- (void)getFamilyActivityList:(GCActivityJumpType)type {
    NSDictionary *param = @{
        @"jumpType" : @(type)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyActivityList] SOCKET];
}

/// 获取家族威望等级
- (void)getFamilyPrestige:(int64_t)familyId {
    NSDictionary *param = @{
        @"familyId" : @(familyId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_FamilyPrestige] SOCKET];
}

#pragma mark - 热聊相关

/// 获取能量记录列表
/// @param pos 第一页传0
/// @param size 分页大小
- (void)getEnergyRecordWithPos:(int64_t)pos size:(int32_t)size{
    NSDictionary *param = @{
        @"pos" : @(pos),
        @"size" : @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatEnergyRecordList] SOCKET];
}

/// 获取热聊任务能量合成配置
- (void)getHotChatCompoundConfig {
    [[self makeReqOp:GCReqOp_HotChatCompoundConfig] SOCKET];
}

/// 获取热聊任务能量合成添加礼物
/// @param param 请求参数（GCHotChatAddGiftModel）
- (void)addGiftForHotChatComoundWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatAddGift] SOCKET];
}

/// 热聊任务合成能量
/// @param seriesId 系列id
- (void)reqHotChatCompoundWithSeriesId:(int32_t)seriesId {
    NSDictionary *param = @{
        @"seriesId" : @(seriesId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatCompound] SOCKET];
}

/// 热聊任务能量合成退回礼物到背包
/// @param seriesId 系列id
- (void)reqHotChatReturnGiftWithSeriesId:(int32_t)seriesId {
    NSDictionary *param = @{
        @"seriesId" : @(seriesId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatReturnGift] SOCKET];
}

/// 获取热聊任务能量合成已经添加的礼物表
/// @param seriesId 系列id
- (void)getHotChatAlreadyAddedGiftWithSeriesId:(int32_t)seriesId {
    NSDictionary *param = @{
        @"seriesId" : @(seriesId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatGiftAdded] SOCKET];
}

/// 获取检查能量
/// @param targetId 对方id
- (void)checkEngeryWithTargetId:(int64_t)targetId{
    NSDictionary *param = @{
        @"targetId": @(targetId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatCheckEnergy] SOCKET];
}

/// 使用能量成为守护天使
/// @param targetId 对方id
- (void)setWithEnergyBecomeGuardWithTargetId:(int64_t)targetId{
    NSDictionary *param = @{
        @"targetId": @(targetId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_HotChatWithEnergyBecomeGuardian] SOCKET];
}


/// 获取亲密度等级说明列表
/// @param targetId 对方id
- (void)getIntimacyInfoListWithTargetId:(int64_t)targetId {
    NSDictionary *param = @{
        @"targetUid": @(targetId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetIntimacyInfoList] SOCKET];
}



/// 查询用户在线状态
/// @param ids // 限制最多20个，多的不做查询处理
- (void)queryUserOnline:(NSArray *)ids
{
//    if (Global_4501) {
//        return;
//    }
//    Global_4501 = YES;
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        Global_4501 = NO;
//    });
    NSDictionary *param = @{
        @"ids":ids
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetUserOnlineReqV2] SOCKET];
}
- (void)queryUserOnline2:(NSArray *)ids
{
    //    if (Global_4501) {
    //        return;
    //    }
    //    Global_4501 = YES;
    //    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    //        Global_4501 = NO;
    //    });
        NSDictionary *param = @{
            @"ids":ids
        };
        NSLog(@"online5401-请求%@",ids);
        [[[self makeParameters:param] makeReqOp:GCReqOp_GetUserOnlineReqV2] SOCKET];
}

/// 获取视频流数据
/// @param uuid // 记录编号, 首次不用，翻页时传
/// @param page // 第几页
/// @param userId / /用户编号,进去时已显示的用于去重
- (void)getVideoList:(int64_t)uuid
                page:(int32_t)page
              userId:(int64_t)userId
{
    NSDictionary *param = nil;
    
    if(uuid == 0){
        param = @{@"page":@(page),@"userId":@(userId)};
    }else{
        param = @{@"uuid":@(uuid),@"page":@(page),@"userId":@(userId)};
    }
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetVideoList] SOCKET];
}


// 获取女性用户昨日最高收益数据
- (void)getYesterdayIncome
{
    [[self makeReqOp:GCReqOp_YesterdayIncomeReply] SOCKET];
}


// 设置隐身
- (void)setOnlineInvisibility:(BOOL)open
                     targetId:(int64_t)targetId
{
    NSDictionary *param = @{
        @"operate":@(1),
        @"targetId": @(targetId),
        @"switch":@(open)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_OnlineInvisibility] SOCKET];
}


// 查询隐身状态
- (void)queryOnlineInvisibilityWithTargetId:(int64_t)targetId{
    NSDictionary *param = @{
        @"operate":@(2),
        @"targetId": @(targetId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_OnlineInvisibility] SOCKET];
}

@end
