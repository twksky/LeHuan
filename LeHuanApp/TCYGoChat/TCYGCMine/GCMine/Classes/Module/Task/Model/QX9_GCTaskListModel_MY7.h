//
//  GCTaskListModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/22.
//
// 任务中心数据模型

#import <Foundation/Foundation.h>
@class QX9_GCTaskItemModel_MY7;
NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCTaskType)
{
    GCTaskTypeNone,
    GCTaskTypeNewbie,  //新手任务
    GCTaskTypeDaily,  //日常任务
};
// 任务对应ID
typedef NS_ENUM(int32_t,GCTaskIDType)
{
    
    GCTaskIDType_none=0,
    GCTaskIDType_female_follow=10001,  // 关注

    GCTaskIDType_female_greet=10002,  // 点赞

    GCTaskIDType_female_squareAc=10003,  // 广场互动

    GCTaskIDType_female_momentAc=10004,  // 动态评论

    GCTaskIDType_female_joinFm=10005,  // 加入家族

    GCTaskIDType_female_avatar=10006,  // 上传头像

    GCTaskIDType_female_completePhoto=10007,  // 完善相册

    GCTaskIDType_female_completeInfo=10008,  // 完善资料

    GCTaskIDType_female_voiceSign=10009,  // 语音签名

    GCTaskIDType_female_face=10010,  // 真人认证
    GCTaskIDType_female_nameAuth=10012,  // 实名认证
    GCTaskIDType_female_phoneAuth=10013,  // 手机号认证

    GCTaskIDType_female_introduce=10011,  // 完善介绍

    
    
    
    GCTaskIDType_female_dailySignUp=20012,  // 每日签到

    GCTaskIDType_female_dailyPubAc=20013,  // 每日发布动态奖励

    GCTaskIDType_female_dailyVoiceMatch=20014,  // 每日语音速配

    GCTaskIDType_female_dailyVideoMatch=20015,  // 每日视频速配

    GCTaskIDType_male_follow=30016,  // 关注

    GCTaskIDType_male_greet=30017,  // 点赞

    GCTaskIDType_male_squareAc=30018,  // 广场互动

    GCTaskIDType_male_momentAc=30019,  // 动态评论

    GCTaskIDType_male_joinFm=30020,  // 加入家族

    GCTaskIDType_male_avatar=30021,  // 上传头像

    GCTaskIDType_male_completePhoto=30022,  // 完善相册

    GCTaskIDType_male_completeInfo=30023,  // 完善资料

    GCTaskIDType_male_voiceSign=30024,  // 录语音签名

    GCTaskIDType_male_face=30025,  // 真人认证
    GCTaskIDType_male_nameAuth=30030,  // 实名认证
    GCTaskIDType_male_phoneAuth=30031,  // 手机号认证
    GCTaskIDType_male_registerSuc = 30032,  // 男性注册成功任务

    
    GCTaskIDType_male_female_location = 30033,  //位置跳转
    
    GCTaskIDType_male_voiceMatch=30026,  // 语音速配

    GCTaskIDType_male_videoMatch=30027,  // 视频速配

    GCTaskIDType_male_guardFemale=30028,  // 守护女生

    GCTaskIDType_male_completeIntroduce=30029,  // 完善自我介绍

    GCTaskIDType_male_daily_signUp=40030,  // 每日签到

    GCTaskIDType_male_daily_pubAc=40031,  // 每日发布动态奖励

    GCTaskIDType_male_daily_accosted=40032,  // 每日搭讪美女

    GCTaskIDType_male_daily_singleChat=40033,  // 每日私信聊天

    GCTaskIDType_male_daily_voice=40034,  // 每日语音通话

    GCTaskIDType_male_daily_video=40035,  // 每日视频通话

};

typedef NS_ENUM(NSInteger ,GCRewardType) {
    GCRewardTypeNone,
    GCRewardTypeCoin, // 金币
    GCRewardTypeNoble, // 贵族
    GCRewardTypeGift, // 礼物
    GCRewardTypePoint, // 积分
    GCRewardTypeVip, // 会员
    GCRewardTypeTreasureBox, // 宝箱
    
};

@interface QX9_GCTaskListModel_MY7 : NSObject

/// 新手任务
@property (nonatomic, strong) NSArray <QX9_GCTaskItemModel_MY7 *> * newbie;

/// 日常任务
@property (nonatomic, strong) NSArray <QX9_GCTaskItemModel_MY7 *> * daily;

@end


/// 任务项
@interface QX9_GCTaskItemModel_MY7 : NSObject

@property (nonatomic, assign) GCTaskIDType taskId;
@property (nonatomic, assign) GCTaskType t;  //任务类型

@property (nonatomic, assign) GCRewardType rewardType; //奖励类型

@property (nonatomic, copy) NSString * name;  //任务名称
@property (nonatomic, copy) NSString * desc;  //任何描述

@property (nonatomic, assign) int64_t coin;  // 金币
@property (nonatomic, assign) int64_t point;  //女性单位转换为 元

@property (nonatomic, copy) NSString * showPoint;  //女性单位转换为 元

@property (nonatomic, copy) NSString * jumpUrl;  //跳转地址
@property (nonatomic, copy) NSString * remark;  // 备注

@property (nonatomic, assign) int32_t finishTime;  //完成次数
@property (nonatomic, assign) int32_t rank;  //排序
@property (nonatomic, assign) BOOL finished;  //该任务是否完成

@property (nonatomic, copy) NSString * icon;  //图标

@property (nonatomic, assign) int32_t rewardNum; // 奖励数量

@end

NS_ASSUME_NONNULL_END
