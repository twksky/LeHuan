//
//  GCUserInfoModel.h
//  GCMine
//
//  Created by pst on 2022/3/4.
//
//  用户编辑资料使用的model
#import <Foundation/Foundation.h>
#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif
NS_ASSUME_NONNULL_BEGIN

@interface GCUserInfoFinishModel : NSObject

/** 是否完成 */
@property (nonatomic, assign) BOOL finished;
/// 奖励(男性金币,女性积分转化为元) 男性:reward/100 金币女性:reward/1000 元
@property (nonatomic, assign) int64_t reward;


@end

@interface GCUserInfoModel : NSObject
/* 用户信息 */
@property(nonatomic,strong)GCUserModel *user;

/** 是否有充值过 */
@property (nonatomic, assign) BOOL recharged;
/* 完善资料任务 */
@property(nonatomic,strong)GCUserInfoFinishModel *complete;
/* 自我介绍任务 */
@property(nonatomic,strong)GCUserInfoFinishModel *intro;
/* 头像任务 */
@property(nonatomic,strong)GCUserInfoFinishModel *avatar;
/* 语音签名任务*/
@property(nonatomic,strong)GCUserInfoFinishModel *voice;

/** 头像状态 1:审核中 3:拒绝 11:通过 */
@property (nonatomic, assign) GCEditAvatarStatusType avatarStatus;
/** 语音签名状态 1:审核中 3:拒绝 11:通过 */
@property (nonatomic, assign) GCEditVoiceSignStatusType voiceStatus;
/** 个人介绍状态  1:审核中 3:拒绝 11:通过 */
@property (nonatomic, assign) GCEditIntroduceStatusType introStatus;
/* 是否是超级管理员 */
@property(nonatomic,assign)BOOL isSuperUser;

// 是否是超推
@property (nonatomic, assign) int32_t userType;
@end

NS_ASSUME_NONNULL_END
