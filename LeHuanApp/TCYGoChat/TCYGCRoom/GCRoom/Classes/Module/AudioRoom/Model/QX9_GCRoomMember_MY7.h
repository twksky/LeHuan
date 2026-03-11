//
//  GCRoomMember.h
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//
//  房间成员模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>

@class GCRoomMicModel;

/// 房间成员状态
typedef NS_ENUM(NSUInteger, GCRoomMemberStatus) {
    GCRoomMemberStatusNormal,  ///< 正常
    GCRoomMemberStatusOffline, ///< 掉线
};

/// 家族角色
typedef NS_ENUM(NSUInteger, GCFamilyRole) {
    GCFamilyRoleVisitor = 0, ///< 游客
    GCFamilyRoleMember = 1,  ///< 普通成员
    GCFamilyRoleElder = 80,  ///< 长老
    GCFamilyRoleDeputyLeader = 90, ///< 副族长
    GCFamilyRoleLeader = 100, ///< 族长
};


@interface QX9_GCRoomMember_MY7 : NSObject

/** 成员Id，等于用户Id */
@property (nonatomic, assign) int64_t             memberId;

/** 用户信息 */
@property (nonatomic, strong) GCUserModel         *user;

/** 成员所在麦位信息（不在麦上则为nil） */
@property (nonatomic, weak) GCRoomMicModel        *mic;

/** 娱乐房房间角色 */
@property (nonatomic, assign) GCRoomRole          role;

/** 家族房房间角色 */
@property (nonatomic, assign) GCFamilyRoomRole    familyRoomRole;

/** 家族角色 */
@property (nonatomic, assign) GCFamilyRole        familyRole;

/** 成员状态 */
@property (nonatomic, assign) GCRoomMemberStatus  status;

/** 成员掉线的截止时间戳，用于倒计时 */
@property (nonatomic, assign) int64_t             offlineTimestamp;

/** 是否暂离状态 */
@property (nonatomic, assign) BOOL                isLeave;

/** 热度 */
@property (nonatomic, assign) int64_t             hot;

/** 判断member是否处于上麦申请中，未申请过或申请已被处理，则返回false */
@property (nonatomic, assign) BOOL               isOnMicRequest;

/// 构造方法
+ (instancetype)memberWithUser:(GCUserModel *)user;

/// 构造方法
+ (instancetype)memberWithId:(int64_t)memberId;

/// 判断member是否可以发流，在麦上 && 非静音
- (BOOL)isBroadcast;

/// 判断member是否房主
- (BOOL)isOwner;

/// 判断member是否管理员，如果是房主会返回false
- (BOOL)isAdmin;

/// 判断member是否有管理权限（房主或管理员）
- (BOOL)isOwnerOrAdmin;

/// 判断member是否族长
- (BOOL)isLeader;

/// 判断member是否主持人
- (BOOL)isHost;

/// 判断member是否嘉宾
- (BOOL)isGuest;

/// 下麦，重置数据
- (void)resetOffMic;

@end



