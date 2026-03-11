//
//  GCGlobalConfigModel.h
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//
//  全局配置

#import <Foundation/Foundation.h>
#import "GCUserModel.h"


@class GCGlobalConfigFamily,GCGlobalConfigFamilyFMT,GCGlobalConfigNoble,GCGlobalConfigIndex;

// 入口类型 1:语音速配 2:视频速配 3:排行榜 （#warning：枚举顺序不能改）
typedef NS_ENUM(NSUInteger, GCHomeHeaderEnterType) {
    GCHomeHeaderEnterTypeNone,
    GCHomeHeaderEnterTypeVideo = 1, ///视频
    GCHomeHeaderEnterTypeVoice = 2,   ///<语音
    GCHomeHeaderEnterTypeVisiteMe = 3,  ///<谁看过我
    GCHomeHeaderEnterTypeShare = 4,       ///<分享
    GCHomeHeaderEnterTypeFreeChat = 5, ///< 免费聊天
    GCHomeHeaderEnterTypeTask = 6, ///< 任务入口
    GCHomeHeaderEnterActiveData = 7, ///< 活跃数据
    GCHomeHeaderEnterIncomeData = 8, ///< 我的收益
};


@interface GCGlobalConfigModel : NSObject

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL    isUpdateSuccess;

/** 金币兑换积分比例 */
@property (nonatomic, assign) int     coinToPointRatio;

/** 展示亲密度阈值 */
@property (nonatomic, assign) int     showIntimacy;

@property (nonatomic, assign) int     triggerTopNum;

/** 展示亲密度N */
@property (nonatomic, assign) int32_t showIntimacyN;

/** 视频通话开关 */
@property (nonatomic, assign) BOOL    videoRtcSwitch;

/** 收益入口开关 */
@property (nonatomic, assign) BOOL    incomeSwitch;

/** 小助手 */
@property (nonatomic, strong) GCUserModel   *helper;

/** 小秘书 */
@property (nonatomic, strong) GCUserModel   *secretary;

/// 是否可提现
@property (nonatomic, assign) BOOL withdrawal;

/// 首页顶部入口配置
@property (nonatomic, strong) GCGlobalConfigIndex *indexCfg;

/// 群配置
@property (nonatomic, strong) GCGlobalConfigFamily *familyCfg;

/// 贵族相关配置
@property (nonatomic, strong) GCGlobalConfigNoble *nobleCfg;

/// 首页搜索开关
@property (nonatomic, assign) BOOL search;

///家族、聊天广场开关
@property (nonatomic, assign) BOOL hideFamily;

//wish
@property (nonatomic, assign) BOOL wishOpen;

@end


@interface GCGlobalConfigFamily : NSObject

/// 是创建家族的土豪等级门槛
@property (nonatomic, assign) int32_t value;

@property (nonatomic, strong) GCGlobalConfigFamilyFMT *fmt;
///创建语聊房威望
@property (nonatomic, assign) int32_t createVoiceRoomLevelThreshold;

@end


@interface GCGlobalConfigIndexItem : NSObject

/// 1:语音速配 2:视频速配 3:排行榜
@property (nonatomic, assign) int32_t itemId;
/// 按照后端返回数组顺序，不用rank
@property (nonatomic, assign) int32_t rank;
/// 客户端不用此字段，本地根据id写死
@property(nonatomic,strong)NSString *name;

@property (nonatomic, strong)NSString *iconName;
/// 本地自定义字段(显示的名字)
@property(nonatomic,strong)NSString *customDiaplayName;
@end

@interface GCGlobalConfigIndex : NSObject

/// 首页入口列表
@property (nonatomic, copy) NSArray<GCGlobalConfigIndexItem *> *items;

@end


@interface GCGlobalConfigFamilyFMT : NSObject

/// 置顶每条消息花费
@property (nonatomic, assign) int64_t coin;

/// 有效时长单位
@property (nonatomic, assign) int64_t duration;

@end

@interface GCGlobalConfigNoble : NSObject
//贵族列表
@property (nonatomic, copy) NSArray<GCNobleModel *> *nobleList;
//贵族权益表
@property (nonatomic, copy) NSArray<GCNobleAuthorityModel *> *authorities;

/// 获取对应的贵族信息
/// @param nobleId 贵族id
- (GCNobleModel *)getNobleWtihId:(int64_t)nobleId;

@end
