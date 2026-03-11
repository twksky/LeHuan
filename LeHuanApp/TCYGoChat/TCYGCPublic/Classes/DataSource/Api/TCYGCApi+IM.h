//
//  GCApi+IM.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  IM模块接口

#import "TCYGCApi.h"

@interface TCYGCApi (IM)

#pragma mark - 用户关系相关

/// 获取亲密列表
/// @param param 自定参数
- (void)getCloseRelationListWithParam:(NSDictionary *)param;

/// 获取好友列表
/// @param param 自定参数
- (void)getFriendListWithParam:(NSDictionary *)param;
///socket连接成功拉取好友
+ (void)getFriendLoginSuccess;

/// 获取关注列表
/// @param param 自定参数
- (void)getAttentionListWithParam:(NSDictionary *)param;

/// 获取粉丝列表
/// @param param 自定参数
- (void)getFansListWithParam:(NSDictionary *)param;

/// 关注某用户
/// @param userId 用户id
- (void)payAttentionUserWithUserId:(int64_t)userId;

/// 取消关注某人
/// @param userId 用户id
- (void)cancelAttentionUserWithUserId:(int64_t)userId;

/// 移除粉丝
/// @param userId 用户id
- (void)removeFansWithUserId:(int64_t)userId;

/// 移出亲密的人
/// @param userId 用户id
- (void)removeRemoveIntimacyWithUserId:(int64_t)userId;


/// 拉黑/解除拉黑
/// @param isUnblock 是否拉黑
/// @param targetType 拉黑类型
/// @param targetId 目标id
- (void)beBlockWithIsUnBlock:(BOOL)isUnblock
                  targetType:(GCBlockType)targetType
                    targetId:(int64_t)targetId;


/// 获取拉黑用户列表
/// @param pos 位置
/// @param size 大小
- (void)getBlockListWithPos:(int64_t)pos size:(int32_t)size;


/// 更新用户设置
/// @param type GCUserSettingType
/// @param value value
/// @param userId userid
- (void)changeOtherUserSettingWithType:(GCUserSettingType)type value:(NSString *)value targetId:(int64_t)userId;


#pragma mark - 群相关

/// 获取群成员列表
/// @param param 自定义参数(GCReqMemberListModel)
- (void)getGroupMemberListWithParam:(NSDictionary *)param;

/// 搜索群成员
/// @param gId 家族群id
/// @param keyword 搜索内容
- (void)searchGroupMemberWithId:(int64_t)gId keyword:(NSString *)keyword;

/// 移除群成员
/// @param familyId 家族id
/// @param userId 用户id
- (void)kickOutMemberWithFamilyId:(int64_t)familyId userId:(int64_t)userId;

/// 对群成员禁言
/// @param param 请求参数（GCReqMuteMemberModel）
- (void)muteMemberWithParam:(NSDictionary *)param;

/// 设置群成员角色
/// @param param 请求参数（GCReqSetMemberRoleModel）
- (void)setMemberRoleWithParam:(NSDictionary *)param;


/// 获取成员信息
/// @param familyId 家族id
/// @param ids ids
- (void)getGroupMemberWithFamilyId:(int64_t)familyId memberIds:(NSArray *)ids;


// MARK: red packet

/// 发送红包
/// @param type 红包类型
/// @param targetId 接收id
/// @param coinNum 红包总金币
/// @param count 红包个数
/// @param attach 附言
- (void)sendRedPacketWithType:(GCRedPacketType)type targetId:(int64_t)targetId totalCoinNum:(int64_t)coinNum count:(int32_t)count attach:(NSString *)attach;


/// 家族内未领取的红包
/// @param familyId familyid
- (void)getUnreceiveRedPacketListWithFamily:(int64_t)familyId;

#pragma mark- 聊天室 聊天广场/家族 共用接口

/// 创建家族/聊天室
/// @param name 名称
/// @param avatar 头像
- (void)createFamilyWithName:(NSString *)name avatar:(NSString *)avatar t:(int32_t)t;


/// 获取家族信息
/// @param familyId id
- (void)getFamilyInfoWithFamilyId:(int64_t)familyId;


/// 关注家族
/// @param familyId 家族id
/// @param follow 是否关注
- (void)focusOnFamilyWithFamilyId:(int64_t)familyId follow:(BOOL)follow;


/// 申请加入家族
/// @param familyId id
/// @param reason 理由
- (void)applyJoinFamilyWithFamilyId:(int64_t)familyId reason:(NSString *)reason;

/// 退出家族
/// @param familyId id
/// @param reason 退出原因
- (void)exitFamilyWithFamilyId:(int64_t)familyId reason:(NSString *)reason;

/// 转让族长
/// @param familyId 家族id
/// @param userId 接任者id
- (void)transferLeaderWithFamilyId:(int64_t)familyId userId:(int64_t)userId;


/// 成员列表
/// @param pos 位置
/// @param size 尺寸
/// @param familyId 家族id
/// @param rankType 排序类型
- (void)getFamilyMembersWithPos:(int64_t)pos size:(int64_t)size familyId:(int64_t)familyId rankType:(GCFamilyMemberRankType)rankType;


/// 家族申请处理
/// @param applyIds 申请id数组
/// @param handleStatus 处理状态
- (void)applyJoinFamilyOpWithApplyIds:(NSArray *)applyIds handleStatus:(GCFamilyApplyStatus)handleStatus;


/// 家族申请记录
/// @param familyId 家族id
/// @param pos 位置
/// @param size 尺寸
- (void)getFamilyApplyRecordWithFamilyId:(int64_t)familyId pos:(int64_t)pos size:(int64_t)size;

/// 家族退出记录
/// @param familyId 家族id
/// @param pos 位置
/// @param size 尺寸
- (void)getFamilyExitRecordWithFamilyId:(int64_t)familyId pos:(int64_t)pos size:(int64_t)size;


/// 搜索成员
/// @param familyId 家族id
/// @param keyword 关键字
- (void)searchMemberInFamilyWithFamilyId:(int64_t)familyId keyword:(NSString *)keyword;


/// 搜索家族
/// @param account 家族账号
- (void)searchFamilyWithAccount:(NSString *)account;

- (void)getFamilyTopMsgWithFamilyId:(int64_t)familyId;


/// 禁言用户
/// @param familyId 家族id
/// @param userId 用户id
/// @param status 状态
- (void)muteMemberWithFamilyId:(int64_t)familyId userId:(int64_t)userId status:(GCFamilyMemberMuteType)status;


/// 设置家族成员角色
/// @param familyId 家族id
/// @param userId 用户id
/// @param role 角色类型
- (void)setFamilyMemberRoleWithFamilyId:(int64_t)familyId userId:(int64_t)userId role:(GCFamilyMemberRoleType)role;


/// 进入家族聊天页面
/// @param familyId 家族id
- (void)enterFamilyChatWithFamilyId:(int64_t)familyId;

/// 离开家族聊天页面
/// @param familyId 家族id
- (void)exitFamilyChatWithFamilyId:(int64_t)familyId;

///家族顶部语聊房
- (void)getHotestAudioRoomWithFamilyId:(int64_t)familyId;

/// 同城聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomSameCityListWithPos:(int64_t)pos size:(int32_t)size;

/// 全部聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getAllChatSqualListWithPos:(int64_t)pos size:(int32_t)size;


/// 最近访问聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomRecentVisitListWithPos:(int64_t)pos size:(int32_t)size;

/// 关注聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomFocusOnListWithPos:(int64_t)pos size:(int32_t)size;


/// 官方聊天室列表
/// @param pos 位置
/// @param size 大小
- (void)getCharRoomGovListWithPos:(int64_t)pos size:(int32_t)size;


/// 获取家族列表
/// @param pos 位置
/// @param size 尺寸
/// @param t 类型
- (void)getFamilyListWithPos:(int64_t)pos size:(int32_t)size t:(GCFamilyListType)t;

/// 获取我的家族信息
- (void)getMyFamilyInfo;

/// 创建家族权限判断
- (void)checkCreateFamilyPermission;

/// 家族权限
- (void)getFamilyPermissionWithFamilyId:(int64_t)familyId;


/// 修改家族信息
/// @param type GCFamilyUpdateType
/// @param familyId id
/// @param value value
- (void)updateFamilyWithType:(GCFamilyUpdateType)type famiyId:(int64_t)familyId value:(NSString *)value;

///解散家族
- (void)dissloveFamilyWithId:(int64_t)familyId;


/// 家族签到
- (void)familySignInWithId:(int64_t)familyId;


/// 获取家族推荐列表
- (void)getRecommendFamilys;

/// 获取家族魅力/土豪排行榜
/// @param param (GCReqFamilyRankListModel)
- (void)getFamilyRankListWithParam:(NSDictionary *)param;

/// 获取家族加入红包信息
/// @param familyId 家族id
- (void)getFamilyJoinRedPackInfo:(int64_t)familyId;

/// 更新家族加入红包信息
/// @param param (GCReqUpdateFamilyJoinRedPackModel)
- (void)updateFamilyJoinRedPackInfoWithParam:(NSDictionary *)param;

/// 添加金币到家族加入红包池
/// @param familyId 家族id
/// @param coinNum 金币数
- (void)addFamilyJoinRedPack:(int64_t)familyId coinNum:(int64_t)coinNum;

/// 批量申请加入家族
/// @param familyIds 家族id
- (void)applyJoinFamily:(NSArray<NSNumber *> *)familyIds;

#pragma mark - 红包

/// 获取红包领取情况
/// @param packetId 红包id
- (void)getRedPacketReceiveInfoWithId:(int64_t)packetId;

/// 领取红包
/// @param packetId 红包id
- (void)reciveRedPacketWithId:(int64_t)packetId;

#pragma mark- 空投

/// 获取空投列表
/// @param LastSyncTime 最后一次获取时间
- (void)getAirdropListWithLastTime:(int64_t)LastSyncTime;

/// 发空投
/// @param airdropId 空投id
/// @param targetId 群组id
/// @param delay 是否延迟5分钟后才可领取
- (void)sendAirdropWithId:(int64_t)airdropId targetId:(int64_t)targetId delay:(BOOL)delay;

#pragma mark-

/// 事件上报
/// @param event 事件
/// @param targetId 目标id
- (void)eventReportWithEvent:(GCEventType)event targetId:(int64_t)targetId;


#pragma mark - 空投
/// 空投领取详情
/// @param eventId 事件id
- (void)aridropDetailWithEventId:(int64_t)eventId;

/// 领取空投
- (void)receiveAirDrop:(int64_t)airDropId;

/// 获取未领取的空投队列
- (void)getUnreceivedAirDrops:(int64_t)familyId;
#pragma mark - 活动

/// 获取家族活动列表
- (void)getFamilyActivityList:(GCActivityJumpType)type;

/// 获取家族威望等级
- (void)getFamilyPrestige:(int64_t)familyId;

#pragma mark - 热聊相关

/// 获取能量记录列表
/// @param pos 第一页传0
/// @param size 分页大小
- (void)getEnergyRecordWithPos:(int64_t)pos size:(int32_t)size;

/// 获取热聊任务能量合成已经添加的礼物表
/// @param seriesId 系列id
- (void)getHotChatAlreadyAddedGiftWithSeriesId:(int32_t)seriesId;

/// 热聊任务能量合成退回礼物到背包
/// @param seriesId 系列id
- (void)reqHotChatReturnGiftWithSeriesId:(int32_t)seriesId;

/// 热聊任务合成能量
/// @param seriesId 系列id
- (void)reqHotChatCompoundWithSeriesId:(int32_t)seriesId;

/// 获取热聊任务能量合成添加礼物
/// @param param 请求参数（GCHotChatAddGiftModel）
- (void)addGiftForHotChatComoundWithParam:(NSDictionary *)param;

/// 获取热聊任务能量合成配置
- (void)getHotChatCompoundConfig;

/// 获取检查能量
/// @param targetId 对方id
- (void)checkEngeryWithTargetId:(int64_t)targetId;

/// 使用能量成为守护天使
/// @param targetId 对方id
- (void)setWithEnergyBecomeGuardWithTargetId:(int64_t)targetId;

#pragma mark - 亲密度
/// 获取亲密度等级说明列表
/// @param targetId 对方id
- (void)getIntimacyInfoListWithTargetId:(int64_t)targetId;


/// 查询用户在线状态
/// @param ids // 限制最多20个，多的不做查询处理
- (void)queryUserOnline:(NSArray *)ids;
- (void)queryUserOnline2:(NSArray *)ids;

/// 获取视频流数据
/// @param uuid // 记录编号, 首次不用，翻页时传
/// @param page // 第几页
/// @param userId / /用户编号,进去时已显示的用于去重
- (void)getVideoList:(int64_t)uuid
                page:(int32_t)page
              userId:(int64_t)userId;

// 获取女身昨日最高收益数据
- (void)getYesterdayIncome;


- (void)setOnlineInvisibility:(BOOL)open
                     targetId:(int64_t)targetId;


// 查询隐身状态
- (void)queryOnlineInvisibilityWithTargetId:(int64_t)targetId;

@end



