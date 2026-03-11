//
//  GCApi+Room.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Room.h"
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Memory.h"
#import "GCDefines_Notification.h"
#import "GCDefines_Key.h"

@implementation TCYGCApi (Room)

#pragma mark - 房间相关
/// 获取当前所在语聊房
- (void)getCurrentAudioRoom {
    [[[[self makeReqOp:(GCReqOp_GetCurrentAudioRoom)] makeParameters:@{}] makeWillFailureHandler:^(MWResponseModel *response) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RequestAudioRoomListFirstPage object:nil];
    }] SOCKET];
}

/// 创建语聊房
- (void)createRoomWithName:(NSString *)roomName backgroundImageId:(int64_t)backgroundImageId permission:(GCRoomPermission)permission familyId:(int64_t)familyId {
    NSDictionary *param = @{
        @"type" : @(0),
        @"name" : NoneNullString(roomName),
        @"bgPos" : @(backgroundImageId),
        @"perm" : @(permission),
        @"familyId" : @(familyId),
    };
    [[[self makeReqOp:(GCReqOp_CreateAudioRoom)] makeParameters:param] SOCKET];
}

- (void)getAudioRoomJoinTokenWithRoomID:(int64_t)roomId {
    [[[self makeReqOp:(GCReqOp_AudioRoom_GetjoinToken)] makeParameters:@{@"roomId":@(roomId)}] SOCKET];
}

/// 加入房间
- (void)joinRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = GCReqOp_JoinAudioRoom;
    NSMutableDictionary *param = @{
        @"id" : @(roomId),
    }.mutableCopy;
    
    if (mode != GCRoomModeFamily) {
        op = GCReqOp_AudioPlayRoom_JoinRoom;
        param[@"token"] = MWCache.shareRoomToken.length ? MWCache.shareRoomToken : @"";
    }
    MWCache.shareRoomToken = nil;
    [[[[self makeReqOp:(op)] makeParameters:param] makeWillFailureHandler:^(MWResponseModel *response) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RequestAudioRoomListFirstPage object:nil];
    }] SOCKET];
}

/// 离开房间
- (void)leaveRoom:(int64_t)roomId newOwner:(int64_t)ownerId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_LeaveAudioRoom : GCReqOp_AudioPlayRoom_LeaveRoom;
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"nextOwnerId":@(ownerId),
    };
    [[[[[self makeReqOp:(op)] makeParameters:param] makeWillSuccessHandler:^(MWResponseModel *response) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RequestAudioRoomListFirstPage object:nil];
    }] makeReqDependency:(MWApiReqDependencyLogin)] SOCKET];
}

/// 房间列表
- (void)getFamilyRoomList:(int64_t)familyId withPos:(int64_t)pos size:(int64_t)size {
    NSDictionary *params = @{
        @"pos":@(pos),
        @"size":@(size),
        @"familyId" : @(familyId),
    };
    [[[[self makeReqOp:(GCReqOp_GetAudioRoomList)] makeParameters:params] makeWillSuccessHandler:^(MWResponseModel *response) {
        if (pos == 0) {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ReceiveAudioRoomListFirstPage object:response];
        }
    }] SOCKET];
}

/// 创建娱乐房
/// @param roomType 房间类型
/// @param name 房间名
/// @param bgPos 房间背景图索引（0:拍拍房；1:相亲房）
- (void)createAudioPlayRoomWithRoomType:(GCRoomMode)roomType name:(NSString *)name bgPos:(int32_t)bgPos{
    NSDictionary *param = @{
        @"type" : @(roomType),
        @"name" : NoneNullString(name),
        @"bgPos" : @(bgPos),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_CreateRoom)] SOCKET];
}

/// 获取娱乐房列表
/// @param type tab类型
/// @param pos 下一页位置
/// @param size 页大小
- (void)getRoomTabListWithType:(GCRoomTabType)type pos:(int64_t)pos size:(int64_t)size {
    NSDictionary *param = @{
        @"tabType" : @(type),
        @"pos"  :  @(pos),
        @"size" : @(size),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_GetRoomList)] SOCKET];
}


#pragma mark - 房间信息相关
/// 娱乐房信息
/// @param ownerId 房主用户id
- (void)getAudioPlayRoomInfoWithOwnerId:(int64_t)ownerId {
    NSDictionary *param = @{
        @"ownerId" : @(ownerId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_GetRoomInfo)] SOCKET];
}

/// 更新房间名称
- (void)updatName:(NSString *)roomName forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_UpdateAudioRoomInfo : GCReqOp_AudioPlayRoom_UpdateRoomInfo;
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"filed" : @(GCRoomInfoTypeName),
        @"value" : NoneNullString(roomName), 
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 更新房间背景
- (void)updatBackgroundImage:(int64_t)imageId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_UpdateAudioRoomInfo : GCReqOp_AudioPlayRoom_UpdateRoomInfo;
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"filed" : @(GCRoomInfoTypeBackgroundImageId),
        @"value" : @(imageId).stringValue,
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 更新房间公告
- (void)updatAnnouncement:(NSString *)announcement forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_UpdateAudioRoomInfo : GCReqOp_AudioPlayRoom_UpdateRoomInfo;
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"filed" : @(GCRoomInfoTypeAnnouncement),
        @"value" : NoneNullString(announcement),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 更新房间权限
- (void)updatPerssion:(GCRoomPermission)permissionOpen forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_UpdateAudioRoomInfo : GCReqOp_AudioPlayRoom_UpdateRoomInfo;
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"filed" : @(GCRoomInfoTypePermission),
        @"value" : @(permissionOpen).stringValue,
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 清空房间热度
- (void)clearAudioRoomHot:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_ClearAudioRoomHot : GCReqOp_AudioPlayRoom_ClearHot;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 通知服务器更新前三榜
/// @param roomId 房间id
- (void)updateTopThree:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AudioRoomUpdateRank : GCReqOp_AudioPlayRoom_UpdateRank;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 获取房间送礼前三榜
/// @param roomId 房间id
- (void)getTopThree:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AudioRoomTopThreeRank : GCReqOp_AudioPlayRoom_TopThreeRank;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 更新娱乐房房间信息
/// @param roomId 房间id
/// @param filedOp 更改类型
/// @param value 更新的值
- (void)updatePlayRoomInfoWithRoomId:(int64_t)roomId filedOp:(GCRoomInfoType)filedOp value:(NSString *)value{
    NSDictionary *param = @{
        @"id" : @(roomId),
        @"filed" : @(filedOp),
        @"value" : NoneNullString(value),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_UpdateRoomInfo)] makeParameters:param] SOCKET];
}
/// 娱乐房获取管理员列表
/// @param roomId 房间id
- (void)getPlayRoomAdminListWithRoomId:(int64_t)roomId{
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_GetAdminList)] makeParameters:param] SOCKET];
}

/// 娱乐房设置/取消管理员
/// @param roomId 房间id
/// @param op 增删改
/// @param account app号
- (void)setPlayRoomAdminWithRoomId:(int64_t)roomId op:(GCOperateAdminType)op account:(NSString *)account{
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"op" : @(op),
        @"account" : NoneNullString(account),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_OperationAdmin)] makeParameters:param] SOCKET];
}

#pragma mark - 麦位相关
/// 麦位上锁/解锁
- (void)lockMic:(BOOL)isLock micId:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op;
    if (mode == GCRoomModeFamily) {
        op = isLock ? GCReqOp_LockMic : GCReqOp_UnlockMic;
    } else {
        op = isLock ? GCReqOp_AudioPlayRoom_LockMic : GCReqOp_AudioPlayRoom_UnlockMic;
    }
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"pos" : @(micId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 麦位静音/取消静音
- (void)member:(int64_t)userId muteMic:(BOOL)isMute micId:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op;
    if (mode == GCRoomModeFamily) {
        op = isMute ? GCReqOp_MuteMic : GCReqOp_UnmuteMic;
    } else {
        op = isMute ? GCReqOp_AudioPlayRoom_MuteMic : GCReqOp_AudioPlayRoom_UnmuteMic;
    }
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"pos" : @(micId),
        @"userId" : @(userId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 自己上麦
- (void)onMic:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_OnMic : GCReqOp_AudioPlayRoom_OnMic;
    NSMutableDictionary *param = @{
        @"roomId" : @(roomId),
    }.mutableCopy;
    if (micId) param[@"pos"] = @(micId);
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 下麦
- (void)member:(int64_t)userId offMic:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_OffMic : GCReqOp_AudioPlayRoom_OffMic;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"pos" : @(micId),
        @"userId" : @(userId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 将用户踢下麦
- (void)removeMemberFromMic:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    
}

/// 将用户闭麦
- (void)muteMemberFromMic:(BOOL)isMute userId:(int64_t)userId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    
}

/// 邀请用户上麦
- (void)inviteMemberOnMic:(int64_t)userId forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_InviteMemberOnMic : GCReqOp_AudioPlayRoom_InviteMemberOnMic;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"userId" : @(userId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 用户接受上麦邀请
- (void)acceptedOnMicInvitation:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AcceptOnMicInvitation : GCReqOp_AudioPlayRoom_AcceptOnMicInvitation;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 邀请用户上嘉宾位(op 值和邀请上麦一致，考虑新增参数对原逻辑的影响，故新增方法)
- (void)inviteMemberBeGuest:(int64_t)userId forRoom:(int64_t)roomId {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"userId" : @(userId),
        @"pos"    : @(GCId_GuestMic),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_InviteMemberOnMic)] makeParameters:param] SOCKET];
}

/// 用户响应嘉宾邀请
- (void)acceptedBeGuestInvitation:(int64_t)roomId isReject:(BOOL)isReject {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"pos" : @(GCId_GuestMic),
        @"reject" : @(isReject),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_AcceptOnMicInvitation)] makeParameters:param] SOCKET];
}

/// 移动麦位
- (void)switchFromMic:(int64_t)fromMic toMic:(int64_t)toMic forRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_SwitchMic : GCReqOp_AudioPlayRoom_SwitchMic;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"pos" : @(fromMic),
        @"targetPos" : @(toMic),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 申请上麦
- (void)requestOnMicForRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_RequestOnMic)] makeParameters:param] SOCKET];
}

/// 获取上麦申请表
/// @param roomId 房间id
- (void)getOnMicApplyList:(int64_t)roomId pos:(int64_t)pos size:(int64_t)size {
    NSDictionary *param = @{
        @"roomId": @(roomId),
        @"pos"  : @(pos),
        @"size" : @(size),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_GetOnMicRequestList)] makeParameters:param] SOCKET];
}

/// 对申请上麦用户进行操作
/// @param roomId 房间id
/// @param userId 用户id
/// @param op 操作类型
- (void)dealOnMicApply:(int64_t)roomId userId:(int64_t)userId op:(GCRoomOnMicApplyOp)op {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"userId" : @(userId),
        @"op"     : @(op),
    };
    [[[self makeReqOp:(GCReqOp_AudioPlayRoom_OperationOnMicRequest)] makeParameters:param] SOCKET];
}


#pragma mark - 成员相关
/// 获取房间在线成员列表 (返回数据GCAudioRoomOnlineListModel)
- (void)getRoomMemberList:(int64_t)roomId mode:(GCRoomMode)mode{
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AudioRoomOnline : GCReqOp_AudioPlayRoom_GetOnlineUser;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

/// 转让房主
- (void)updateOwner:(int64_t)newOwner forRoom:(int64_t)roomId {
    
}

/// 将用户踢出房间
- (void)removeMember:(int64_t)userId fromRoom:(int64_t)roomId mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AudioRoomRemoveMember : GCReqOp_AudioPlayRoom_RemoveMember;
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"userId" : @(userId),
    };
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}

///用户拓展属性
- (void)getAudioRoomExtUserInfoWithUserId:(int64_t)userId {
    NSDictionary *param = @{
        @"id" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioRoomExtUserInfo)] SOCKET];
}

/// 获取娱乐房用户拓展属性
- (void)getPlayRoomExtUserInfoWithUserId:(int64_t)userId roomId:(int64_t)roomId {
    NSDictionary *param = @{
        @"id" : @(userId),
        @"roomId": @(roomId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_GetUserInfoExt)] SOCKET];
}

#pragma mark - 拍拍房相关

/// 获取拍拍底价礼物表
- (void)getAuctionReserveGiftList {
    [[self makeReqOp:(GCReqOp_AudioPlayRoom_GetReserveGiftList)] SOCKET];
}

/// 设置拍拍底价礼物
/// @param param 自定义参数(GCAuctionSettingModel)
- (void)updateAuctionReserveGift:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_SetReserveGift)] SOCKET];
}

/// 获取拍拍成绩
/// @param userId 用户id
/// @param page 第一页传0
- (void)getAuctionedHistoryWithUserId:(int64_t)userId page:(int64_t)page;{
    NSDictionary *param = @{
        @"userId" : @(userId),
        @"pos" : @(page),
        @"size" : @(20),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_GetAuctionedRecord)] SOCKET];
}
/// 出价
/// @param roomId 房间id
/// @param giftId 礼物id
/// @param num 出价个数
- (void)auctionBidWithRoomId:(int64_t)roomId giftId:(int64_t)giftId num:(int32_t)num {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"giftId" : @(giftId),
        @"num" : @(num),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_AuctionBid)] SOCKET];
}

/// 拍拍流程变更
/// @param roomId 房间id
/// @param status 状态
- (void)auctionStatusChange:(int64_t)roomId status:(GCRoomAuctionStatus)status {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"progress" : @(status),
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_AuctionStatusChange)] makeHudOption:MWProgressHudOptionOnlyMessage] SOCKET];
}


#pragma mark - 相亲房相关
/// 获取相亲房档位信息
- (void)getMatchMakingLevelInfo {
    static BOOL updateSuccess = NO;
    if (updateSuccess) return;
    [[[[[self makeParameters:@{}] makeReqOp:(GCReqOp_AudioPlayRoom_GetMatchMakingLevelInfo)] makeWillSuccessHandler:^(MWResponseModel *response) {
                
        updateSuccess = YES;
        MWCache.matchMakingLevel = response.data;
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FinishGetMatchMakingLevelInfo object:response.data];
    }] makeDataClass:NSClassFromString(@"QX9_GCMatchMakingLevelModel_MY7")] SOCKET]; 
}

/// 更新相亲流程
- (void)updateMatchMakingStatus:(GCRoomMatchMakingStatus)status forRoom:(int64_t)roomId {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"progress" : @(status),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_UpdateMatchMakingStatus)] SOCKET];
}

/// 相亲房-选择心动用户
- (void)matchMakingSelectedUser:(int64_t)userId forRoom:(int64_t)roomId {
    NSDictionary *param = @{
        @"roomId" : @(roomId),
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AudioPlayRoom_MatchMakingSelectedUser)] SOCKET];
}


#pragma mark - 其他
/// 获取语聊房排行榜单
/// @param param 请求参数（GCReqAuidoRoomRankModel）
- (void)getRoomMemberRankList:(NSDictionary *)param mode:(GCRoomMode)mode {
    GCReqOp op = mode == GCRoomModeFamily ? GCReqOp_AudioRoomRank : GCReqOp_AudioPlayRoom_GetRankList;
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}


@end
