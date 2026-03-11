//
//  MWCache+MemoryAndDisk.m
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//

#import "MWCache+MemoryAndDisk.h"
#import "MWDataSync+Extension.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (MemoryAndDisk)

/// 域名配置信息
MWCACHE_IMPLEMENTATION(GCUrlConfigModel *, urlConfig, @"um://urlConfig?class=GCUrlConfigModel&default=GCUrlConfigModel.defaultConfig")

/// 全局配置信息
MWCACHE_IMPLEMENTATION(GCGlobalConfigModel *, globalConfig, @"um://globalConfig?class=GCGlobalConfigModel")

/// Oss配置信息
MWCACHE_IMPLEMENTATION(GCOssModel *, ossConfig, @"um://ossConfig?class=GCOssModel")

/// 设备Id，不是推送Token!
MWCACHE_IMPLEMENTATION(NSString *, deviceId, @"km://deviceId?default=QX9_GCDevice_MY7.deviceId")

/// 记录上次登录的设备Id（每次登录和Token验证服务端都会返回），用于判断用户是否切换过设备登录
MWCACHE_IMPLEMENTATION(NSString *, lastLoginDeviceId, @"m://lastLoginDeviceId?default=QX9_GCDevice_MY7.deviceId")

/// authKey
MWCACHE_IMPLEMENTATION(NSNumber *, authKey, @"um://authKey")

/// 记录上次拉取离线成功的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastFetchOfflineTime, @"um://lastFetchOfflineTime")

/// 当前登录用户的配置信息
MWCACHE_IMPLEMENTATION(GCSettingModel *, userSetting, @"um://userSetting?user=1&class=GCSettingModel")

/// 隐私政策/用户协议 授权同意弹窗
MWCACHE_VALUE_IMPLEMENTATION(BOOL, userPrivacyAndProtocolAgreeKey, @"um://userPrivacyAndProtocolAgreeKey")

/// 登录的用户使用的登录方式是否是手机号登录
MWCACHE_VALUE_IMPLEMENTATION(BOOL, usePhoneTypeLoginKey, @"um://usePhoneTypeLoginKey")

MWCACHE_VALUE_IMPLEMENTATION(BOOL, squareBadge, @"um://squareBadge")

MWCACHE_VALUE_IMPLEMENTATION(BOOL, sendedWelcome, @"um://sendedWelcome?user=1")

MWCACHE_VALUE_IMPLEMENTATION(BOOL, individuationSetting, @"um://individuationSetting?user=1&default=YES")

MWCACHE_VALUE_IMPLEMENTATION(BOOL, sendedManRegisterTask, @"um://sendedManRegisterTask?user=1")



/// 每日首次启动的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, launchTimePerDayKey, @"um://launchTimePerDayKey")

///不展示在亲密列表的ids
MWCACHE_IMPLEMENTATION(NSMutableArray *, unshowInIntimacy, @"um://unshowInIntimacy?user=1&default=NSMutableArray.new")

///拉黑用户的ids
MWCACHE_IMPLEMENTATION(NSMutableArray *, blockUserIds, @"um://blockUserIds?user=1&default=NSMutableArray.new")
///封禁的视频链接
MWCACHE_IMPLEMENTATION(NSMutableArray *, blockVideoUrls, @"um://blockVideoUrls?default=NSMutableArray.new")


/// 解析过的礼物路径
MWCACHE_IMPLEMENTATION(NSMutableArray *, parsedGiftPath, @"um://parsedGiftPath?default=NSMutableArray.new")

/// 经度
MWCACHE_IMPLEMENTATION(NSNumber *, longitude, @"um://longitude")

/// 纬度
MWCACHE_IMPLEMENTATION(NSNumber *, latitude, @"um://latitude")

/// 省份
MWCACHE_IMPLEMENTATION(NSString *, province, @"um://province")

/// 城市
MWCACHE_IMPLEMENTATION(NSString *, city, @"um://city")

/// 记录当前使用的美颜设置的Index
MWCACHE_VALUE_IMPLEMENTATION(int, beautyOptionSelectedIndex, @"u://beautyOptionSelectedIndex?user=1")

/// 对应的内部版本号是否弹过升级弹窗
MWCACHE_VALUE_IMPLEMENTATION(int64_t, innerVersion, @"um://innerVersion")

///是否需要进审核环境
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isAudit, @"um://isAudit")

MWCACHE_VALUE_IMPLEMENTATION(BOOL, showFamily, @"um://showFamily")



///正在登录au账号，只能进au环境
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isLogingAudit, @"m://isLogingAudit")

MWCACHE_IMPLEMENTATION(NSString *, iapModelJson, @"k://iapModelJson")
MWCACHE_IMPLEMENTATION(NSMutableDictionary *, iapTransactionInfo, @"k://iapTransactionInfo?default=NSMutableDictionary.new")

MWCACHE_IMPLEMENTATION(GCMsgQuestionModelList *, msgQuestionModelList, @"um://msgQuestionModelList?class=GCMsgQuestionModelList")

MWCACHE_VALUE_IMPLEMENTATION(int64_t, qaForbidTime, @"um://qaForbidTime?user=1")

MWCACHE_IMPLEMENTATION(NSMutableDictionary*, unreadInfos, @"km://unreadInfos?user=1&default=NSMutableDictionary.new")

/// 热聊任务获得免费礼物弹窗
MWCACHE_IMPLEMENTATION(NSMutableDictionary*, hotChatAlerts, @"u://hotChatAlerts?user=1&default=NSMutableDictionary.new")

/// 记录热聊合成能量上次填充系列id
MWCACHE_VALUE_IMPLEMENTATION(int, hotChatCompoundHistorySeriesId, @"u://hotChatCompoundHistorySeriesId?user=1")

/// 语聊房特效开关
MWCACHE_VALUE_IMPLEMENTATION(BOOL, audioRoomEffectEnable, @"mu://audioRoomEffectEnable?user=1&default=1")

/// Oss配置信息
MWCACHE_IMPLEMENTATION(QX9_GCAudioPlayRoomInfoModel_MY7 *, myAudioRoomInfo, @"um://myAudioRoomInfo?class=QX9_GCAudioPlayRoomInfoModel_MY7&user=1")

/// 相亲房档位信息
MWCACHE_IMPLEMENTATION(QX9_GCMatchMakingLevelModel_MY7 *, matchMakingLevel, @"um://matchMakingLevel?class=QX9_GCMatchMakingLevelModel_MY7")

/// 我的视频推荐申请信息
MWCACHE_IMPLEMENTATION(GCRecommendApplyModel *, videoRecommendApplyInfo, @"um://videoRecommendApplyInfo?class=GCRecommendApplyModel&user=1")

#pragma mark - 自定义Setter
/// 当前登录用户
MWCACHE_IMPLEMENTATION(GCUserModel *, user, @"um://user?class=GCUserModel")
+ (void)setUser:(GCUserModel *)user {
    [self setObject:user forKey:@"um://user?class=GCUserModel"];
    // 更新时User时，进行一次数据同步
    if (user) MWDS_SyncAllProperties(user);
}

// 是否是注册
MWCACHE_VALUE_IMPLEMENTATION(BOOL, appRegister, @"um://appRegister")



// 拓幻美颜
MWCACHE_IMPLEMENTATION(QX9_GCTUBeautySetting_MY7 *, beautySetting, @"um://beautySetting?user=1&class=QX9_GCTUBeautySetting_MY7")


// 是否是注册
//MWCACHE_VALUE_IMPLEMENTATION(BOOL, oneKeyAccostAlert, @"um://oneKeyAccostAlert?user=1")


// 默认第一次是否是首冲
MWCACHE_VALUE_IMPLEMENTATION(BOOL, firstRecharge, @"um://firstRecharge?user=1&default=true")



// 男用户是否同意用户协议
MWCACHE_VALUE_IMPLEMENTATION(BOOL, agreePayProtocol, @"um://agreePayProtocol?user=1");

// 用户是否充值过
MWCACHE_VALUE_IMPLEMENTATION(BOOL, recharegeOrNot, @"um://recharegeOrNot?user=1");

// 上一次
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastMaleNewerAlertTime, @"um://lastMaleNewerAlertTime?user=1")
MWCACHE_VALUE_IMPLEMENTATION(int32_t, lastMaleTimeIndex, @"um://lastMaleTimeIndex?user=1")




MWCACHE_IMPLEMENTATION(NSString *, openTeenagePwd, @"um://openTeenagePwd?user=1")

// 青少年弹窗是否已经弹出过
MWCACHE_VALUE_IMPLEMENTATION(BOOL, teenageAlerted, @"um://teenageAlerted?user=1");

// 是否已经显示过shitinew
MWCACHE_VALUE_IMPLEMENTATION(BOOL, hasShowShitiNew, @"um://hasShowShitiNew");
MWCACHE_VALUE_IMPLEMENTATION(BOOL, hasShowShitiRedDot, @"um://hasShowShitiRedDot?user=1");


// 是否显示分享
MWCACHE_VALUE_IMPLEMENTATION(BOOL, showShare, @"um://showShare?user=1")

/// 保存通话记录，没有服务器时间
MWCACHE_IMPLEMENTATION(NSArray*, rtcMessageList, @"u://rtcMessageList?user=1")

@end

#pragma clang diagnostic pop


