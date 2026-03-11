//
//  GCApi+Room.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  房间模块接口

#import "TCYGCApi.h"

@interface TCYGCApi (Room)

#pragma mark - 房间相关
/// 获取当前所在语聊房
- (void)getCurrentAudioRoom;

/// 创建语聊房
- (void)createRoomWithName:(NSString *)roomName backgroundImageId:(int64_t)backgroundImageId permission:(GCRoomPermission)permission familyId:(int64_t)familyId; 

/// 加入房间
- (void)joinRoom:(int64_t)roomId mode:(GCRoomMode)mode;

///获取加入房间token ，当前分享用
- (void)getAudioRoomJoinTokenWithRoomID:(int64_t)roomId;

/// 离开房间
- (void)leaveRoom:(int64_t)roomId newOwner:(int64_t)ownerId mode:(GCRoomMode)mode;

/// 房间列表
- (void)getFamilyRoomList:(int64_t)familyId withPos:(int64_t)pos size:(int64_t)size;

/// 创建娱乐房
/// @param roomType 房间类型
/// @param name 房间名
/// @param bgPos 房间背景图索引（0:拍拍房；1:相亲房）
- (void)createAudioPlayRoomWithRoomType:(GCRoomMode)roomType name:(NSString *)name bgPos:(int32_t)bgPos;

/// 获取娱乐房列表
/// @param type tab类型
/// @param pos 下一页位置
/// @param size 页大小
- (void)getRoomTabListWithType:(GCRoomTabType)type pos:(int64_t)pos size:(int64_t)size;


#pragma mark - 房间信息相关
/// 娱乐房信息
/// @param ownerId 房主用户id
- (void)getAudioPlayRoomInfoWithOwnerId:(int64_t)ownerId;

/// 更新房间名称
- (void)updatName:(NSString *)roomName forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 更新房间权限
- (void)updatPerssion:(GCRoomPermission)permissionOpen forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 更新房间背景
- (void)updatBackgroundImage:(int64_t)imageId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 更新房间公告
- (void)updatAnnouncement:(NSString *)announcement forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 清空房间热度
- (void)clearAudioRoomHot:(int64_t)roomId mode:(GCRoomMode)mode;

/// 通知服务器更新前三榜
/// @param roomId 房间id
- (void)updateTopThree:(int64_t)roomId mode:(GCRoomMode)mode;

/// 获取房间送礼前三榜
/// @param roomId 房间id
- (void)getTopThree:(int64_t)roomId mode:(GCRoomMode)mode;

/// 更新娱乐房房间信息
/// @param roomId 房间id
/// @param filedOp 更改类型
/// @param value 更新的值
- (void)updatePlayRoomInfoWithRoomId:(int64_t)roomId filedOp:(GCRoomInfoType)filedOp value:(NSString *)value;

/// 娱乐房获取管理员列表
/// @param roomId 房间id
- (void)getPlayRoomAdminListWithRoomId:(int64_t)roomId;

/// 娱乐房设置/取消管理员
/// @param roomId 房间id
/// @param op 增删改
/// @param account app号
- (void)setPlayRoomAdminWithRoomId:(int64_t)roomId op:(GCOperateAdminType)op account:(NSString *)account;

#pragma mark - 麦位相关
/// 麦位上锁/解锁
- (void)lockMic:(BOOL)isLock micId:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 麦位静音/取消静音
- (void)member:(int64_t)userId muteMic:(BOOL)isMute micId:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 自己上麦
- (void)onMic:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 下麦
- (void)member:(int64_t)userId offMic:(int64_t)micId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 邀请用户上麦
- (void)inviteMemberOnMic:(int64_t)userId forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 用户接受上麦邀请
- (void)acceptedOnMicInvitation:(int64_t)roomId mode:(GCRoomMode)mode;

/// 邀请用户上嘉宾位(op 值和邀请上麦一致，考虑新增参数对原逻辑的影响，故新增方法)
- (void)inviteMemberBeGuest:(int64_t)userId forRoom:(int64_t)roomId;

/// 用户响应嘉宾邀请
- (void)acceptedBeGuestInvitation:(int64_t)roomId isReject:(BOOL)isReject;

/// 移动麦位
- (void)switchFromMic:(int64_t)fromMic toMic:(int64_t)toMic forRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 申请上麦
- (void)requestOnMicForRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 获取上麦申请表
/// @param roomId 房间id
- (void)getOnMicApplyList:(int64_t)roomId pos:(int64_t)pos size:(int64_t)size;

/// 对申请上麦用户进行操作
/// @param roomId 房间id
/// @param userId 用户id
/// @param op 操作类型
- (void)dealOnMicApply:(int64_t)roomId userId:(int64_t)userId op:(GCRoomOnMicApplyOp)op;


#pragma mark - 成员相关
/// 获取房间在线成员列表 (返回数据GCAudioRoomOnlineListModel)
- (void)getRoomMemberList:(int64_t)roomId mode:(GCRoomMode)mode;

/// 转让房主
- (void)updateOwner:(int64_t)newOwner forRoom:(int64_t)roomId;

/// 将用户踢出房间
- (void)removeMember:(int64_t)userId fromRoom:(int64_t)roomId mode:(GCRoomMode)mode;

/// 用户拓展属性
- (void)getAudioRoomExtUserInfoWithUserId:(int64_t)userId;

/// 获取娱乐房用户拓展属性
- (void)getPlayRoomExtUserInfoWithUserId:(int64_t)userId roomId:(int64_t)roomId;

#pragma mark - 拍拍房相关
/// 获取拍拍底价礼物表
- (void)getAuctionReserveGiftList;

/// 设置拍拍底价礼物
/// @param param 自定义参数
- (void)updateAuctionReserveGift:(NSDictionary *)param;

/// 获取拍拍成绩
/// @param userId 用户id
/// @param page 第一页传0
- (void)getAuctionedHistoryWithUserId:(int64_t)userId page:(int64_t)page;
/// 出价
/// @param roomId 房间id
/// @param giftId 礼物id
/// @param num 出价个数
- (void)auctionBidWithRoomId:(int64_t)roomId giftId:(int64_t)giftId num:(int32_t)num;

/// 拍拍流程变更
/// @param roomId 房间id
/// @param status 状态
- (void)auctionStatusChange:(int64_t)roomId status:(GCRoomAuctionStatus)status;


#pragma mark - 相亲房相关
/// 获取相亲房档位信息
- (void)getMatchMakingLevelInfo;

/// 更新相亲流程
- (void)updateMatchMakingStatus:(GCRoomMatchMakingStatus)status forRoom:(int64_t)roomId;

/// 相亲房-选择心动用户
- (void)matchMakingSelectedUser:(int64_t)userId forRoom:(int64_t)roomId;


#pragma mark - 其他
/// 获取语聊房排行榜单
/// @param param 请求参数（GCReqAuidoRoomRankModel）
- (void)getRoomMemberRankList:(NSDictionary *)param mode:(GCRoomMode)mode;



@end




