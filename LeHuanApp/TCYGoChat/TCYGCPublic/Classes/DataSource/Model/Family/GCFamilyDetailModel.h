//
//  GCFamilyDetailModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//
// 家族详情model

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCFamilyModel.h>

@class GCFamilyMemberModel;
@class GCFamilyPermission;
@class GCFamilyJoinCondition;
NS_ASSUME_NONNULL_BEGIN

@interface GCFamilyDetailModel : NSObject

/// 在此家族中
@property (nonatomic, assign) BOOL inFamily;

///是否关注
@property (nonatomic, assign) BOOL follow;

/// 家族基本信息
@property (nonatomic, strong) GCFamilyModel * info;

/// 族长
@property (nonatomic, strong) GCFamilyMemberModel * leader;

/// 周威望排名
@property (nonatomic, assign) int32_t weekRank;
/// 总威望排名
@property (nonatomic, assign) int32_t totalRank;

/// 5个家族成员
@property (nonatomic, strong) NSArray <GCFamilyMemberModel *> * members;


///消息免打扰  true: 开启
@property (nonatomic, assign) BOOL notDisturb;

/// 禁言状态
@property (nonatomic, assign) GCFamilyMemberMuteType muteStatus;
/// 成员角色
@property (nonatomic, assign) GCFamilyMemberRoleType role;
//加入时间
@property (nonatomic, assign) int64_t joinTime;
/// 禁言时间
@property (nonatomic, assign) int64_t muteTime;


/// 申请状态
@property (nonatomic, assign) GCFamilyApplyStatus applyStatus;

/// 权限相关
@property (nonatomic, strong) GCFamilyPermission * permission;


/// 日威望
@property (nonatomic, assign) int64_t dayExp;

/// 加入红包信息
@property (nonatomic, strong) GCFamilyJoinReward *joinReward;

@end


/// 家族成员model
@interface GCFamilyMemberModel : NSObject

/// 基本的用户信息
@property (nonatomic, strong) GCUserModel * info;

/// 禁言状态
@property (nonatomic, assign) GCFamilyMemberMuteType muteStatus;

/// 成员角色
@property (nonatomic, assign) GCFamilyMemberRoleType role;
//加入时间
@property (nonatomic, assign) int64_t joinTime;

/// 禁言时间
@property (nonatomic, assign) int64_t muteTime;

/// 解禁时间
@property (nonatomic, assign) int64_t rmMuteTime;


/// 记录id,用于分页
@property (nonatomic, assign) int64_t memberId;

/// 用户贵族信息
@property (nonatomic, strong) GCNobleModel * noble;
/// 财富等级
@property (nonatomic, strong) GCUserLevelModel * wealth;
/// 魅力等级
@property (nonatomic, strong) GCUserLevelModel * charm;

/// 今日贡献值
@property (nonatomic, assign) int64_t todayExp;

@end

/// 家族 权限相关
@interface GCFamilyPermission : NSObject

/// 家族id
@property (nonatomic, assign) int64_t familyId;

/// 是否公开
@property (nonatomic, assign) BOOL isPublic;

/// 游客是否禁言
@property (nonatomic, assign) BOOL visitorMute;

/// 加入是否审核
@property (nonatomic, assign) BOOL audit;

///任何人都可以申请
@property (nonatomic, assign) BOOL anyone;

//加入条件
@property (nonatomic, strong) GCFamilyJoinCondition * joinCondition;

///语聊房权限
@property (nonatomic, assign) GCFamilyCreateAudioRoomPermissType createRoom;


@end


///  加入条件
@interface GCFamilyJoinCondition : NSObject

/// 男性土豪等级
@property (nonatomic, assign) int64_t maleLevel;

/// 女性魅力等级
@property (nonatomic, assign) int64_t femaleLevel;

@end


NS_ASSUME_NONNULL_END
