//
//  MWCache+MemoryAndDisk.h
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//
//  内存+磁盘存储

#import <MWCache/MWCache.h>
#import "GCUserModel.h"
#import "GCSettingModel.h"
#import "GCUrlConfigModel.h"

@class GCUrlConfigModel, GCGlobalConfigModel, GCOssModel,GCMsgQuestionModelList, GCSettingModel, QX9_GCAudioPlayRoomInfoModel_MY7, QX9_GCMatchMakingLevelModel_MY7, GCRecommendApplyModel;

@class QX9_GCTUBeautySetting_MY7;

@class GCMessage;

@interface MWCache (MemoryAndDisk)

/// 域名配置信息
MWCACHE_PROPERTY(GCUrlConfigModel *, urlConfig)

/// 全局配置信息
MWCACHE_PROPERTY(GCGlobalConfigModel *, globalConfig)

/// Oss配置信息
MWCACHE_PROPERTY(GCOssModel *, ossConfig)

/// 设备Id，不是推送Token!
MWCACHE_PROPERTY(NSString *, deviceId)

/// Socket authKey
MWCACHE_PROPERTY(NSNumber *, authKey)

/// 记录上次拉取离线成功的时间
MWCACHE_PROPERTY(int64_t, lastFetchOfflineTime)

/// 记录上次登录的设备（每次登录和Token验证服务端都会返回），用于判断用户是否切换过设备登录
MWCACHE_PROPERTY(NSString *, lastLoginDeviceId)

/// 当前登录用户
MWCACHE_PROPERTY(GCUserModel *, user)

/// 当前登录用户的配置信息
MWCACHE_PROPERTY(GCSettingModel *, userSetting)

/// 隐私政策/用户协议 授权同意弹窗
MWCACHE_PROPERTY(BOOL, userPrivacyAndProtocolAgreeKey)

/// 登录的用户使用的登录方式是否是手机号登录
MWCACHE_PROPERTY(BOOL, usePhoneTypeLoginKey)

/// 每日首次启动的时间
MWCACHE_PROPERTY(int64_t, launchTimePerDayKey)

MWCACHE_PROPERTY(NSString *, iapModelJson)
MWCACHE_PROPERTY(NSMutableDictionary *, iapTransactionInfo)

/// 解析过的礼物路径
MWCACHE_PROPERTY(NSMutableArray *, parsedGiftPath)

/// 经度
MWCACHE_PROPERTY(NSNumber *, longitude)

/// 纬度
MWCACHE_PROPERTY(NSNumber *, latitude)

/// 省份
MWCACHE_PROPERTY(NSString *, province)

/// 城市
MWCACHE_PROPERTY(NSString *, city)

/// 记录当前使用的美颜设置的Index
MWCACHE_PROPERTY(int, beautyOptionSelectedIndex)


MWCACHE_PROPERTY(GCMsgQuestionModelList *, msgQuestionModelList)
///问答禁止时间
MWCACHE_PROPERTY(int64_t, qaForbidTime)


/// 对应的内部版本号是否弹过升级弹窗
MWCACHE_PROPERTY(int64_t, innerVersion)

/// 未读情况缓存信息
MWCACHE_PROPERTY(NSMutableDictionary *, unreadInfos)

MWCACHE_PROPERTY(NSMutableDictionary *, hotChatAlerts)

/// 记录热聊合成能量上次填充系列id
MWCACHE_PROPERTY(int, hotChatCompoundHistorySeriesId);

///不展示在亲密的人列表 ids
MWCACHE_PROPERTY(NSMutableArray *, unshowInIntimacy)

///拉黑的用户ids
MWCACHE_PROPERTY(NSMutableArray *, blockUserIds)
///封禁的视频链接
MWCACHE_PROPERTY(NSMutableArray *, blockVideoUrls)


/// 聊天广场红点是否点击过
MWCACHE_PROPERTY(BOOL, squareBadge)
///发送过欢迎语
MWCACHE_PROPERTY(BOOL, sendedWelcome)
///个性化推荐
MWCACHE_PROPERTY(BOOL, individuationSetting)
///男性注册成功任务
MWCACHE_PROPERTY(BOOL, sendedManRegisterTask)


///是否需要进au环境
MWCACHE_PROPERTY(BOOL, isAudit)
///正在登录au账号，只能进au环境
MWCACHE_PROPERTY(BOOL, isLogingAudit)


/// 语聊房特效开关
MWCACHE_PROPERTY(BOOL, audioRoomEffectEnable)

///家族开关
MWCACHE_PROPERTY(BOOL, showFamily)

/// 我的娱乐房信息
MWCACHE_PROPERTY(QX9_GCAudioPlayRoomInfoModel_MY7 *, myAudioRoomInfo)

/// 相亲房档位信息
MWCACHE_PROPERTY(QX9_GCMatchMakingLevelModel_MY7 *, matchMakingLevel)

/// 我的视频推荐申请信息
MWCACHE_PROPERTY(GCRecommendApplyModel *, videoRecommendApplyInfo)

// 判断是否是注册or登陆
MWCACHE_PROPERTY(BOOL, appRegister)


// 拓幻美颜设置
MWCACHE_PROPERTY(QX9_GCTUBeautySetting_MY7*, beautySetting);


// 是否显示一件搭讪弹窗
//MWCACHE_PROPERTY(BOOL, oneKeyAccostAlert)


// 是否是首充值
MWCACHE_PROPERTY(BOOL, firstRecharge);


// 男用户是否同意支付协议
MWCACHE_PROPERTY(BOOL, agreePayProtocol);

// 男用户是否充值过
MWCACHE_PROPERTY(BOOL, recharegeOrNot);

/// 上一次 男用户新人弹窗时间
MWCACHE_PROPERTY(int64_t, lastMaleNewerAlertTime);
MWCACHE_PROPERTY(int32_t, lastMaleTimeIndex);

// 是否开启青少年模式
MWCACHE_PROPERTY(NSString *, openTeenagePwd)

// 青少年弹窗是否已经弹出过
MWCACHE_PROPERTY(BOOL ,teenageAlerted)

// shiti弹出过
MWCACHE_PROPERTY(BOOL ,hasShowShitiNew)
// shiti弹出过
MWCACHE_PROPERTY(BOOL ,hasShowShitiRedDot)

/// 保存通话记录，没有服务器时间
MWCACHE_PROPERTY(NSArray *, rtcMessageList);

@end


