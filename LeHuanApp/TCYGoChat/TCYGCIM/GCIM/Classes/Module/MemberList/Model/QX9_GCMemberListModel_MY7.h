//
//  GCMemberListModel.h
//
//
//  Created by HuanZheng on 2022/1/29.
//
// 成员列表model

#import <Foundation/Foundation.h>
#import <GCPublic/GCFamilyDetailModel.h>

//成员列表排序规则
typedef NS_ENUM(NSInteger, GCMemberRankType) {
    GCMemberRankTypeNone,
    GCMemberRankTypeDayPre = 1,  // 日威望
    GCMemberRankTypeTotalPre = 2,// 总威望
};

//成员禁言状态
typedef NS_ENUM(NSInteger, GCMemberMuteType) {
    GCMemberMuteTypeNone,
    GCMemberMuteTypeNormal,  // 正常
    GCMemberMuteTypeMute,    // 禁言
};

//成员角色
typedef NS_ENUM(NSInteger, GCMemberRoleType) {
    GCMemberRoleTypetourist = 0, //游客
    GCMemberRoleTypeNormal = 1,  //普通成员
    GCMemberRoleTypeLeader = 100,  ///<族长
    GCMemberRoleTypeDeputyLeader = 90,    ///<副族长
    GCMemberRoleTypeElder = 80,        ///<长老
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMemberListModel_MY7 : NSObject
//成员列表
@property (nonatomic, copy) NSArray<GCFamilyMemberModel *> *members;
//下一页位置
@property (nonatomic, assign) int64_t nextPos;
//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
@end


@interface GCReqMemberListModel : NSObject
//记录id
@property (nonatomic, assign) int64_t pos;
//分页大小
@property (nonatomic, assign) int64_t size;
//家族群id
@property (nonatomic, assign) int64_t gId;
//排序类型
@property (nonatomic, assign) GCMemberRankType rankType;

@end

@interface GCReqMuteMemberModel : NSObject
//家族id
@property (nonatomic, assign) int64_t familyId;
//用户id
@property (nonatomic, assign) int64_t userId;
//禁言状态
@property (nonatomic, assign) GCMemberMuteType status;

@end


@interface GCReqSetMemberRoleModel : NSObject
//家族id
@property (nonatomic, assign) int64_t familyId;
//用户id
@property (nonatomic, assign) int64_t userId;
//设置角色
@property (nonatomic, assign) GCMemberRoleType role;
@end

NS_ASSUME_NONNULL_END
