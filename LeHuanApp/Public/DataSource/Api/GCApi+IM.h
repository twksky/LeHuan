//
//  GCApi+IM.h
//  GCPublic
//
//  Created by apple on 2022/1/12.
//
//  IM模块接口

#import "GCApi.h"

@interface GCApi (IM)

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

/// 查询用户在线状态
/// @param ids // 限制最多20个，多的不做查询处理
//- (void)queryUserOnline:(NSArray *)ids;

@end



