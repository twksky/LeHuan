//
//  MWCache+MemoryAndDisk.m
//  GCPublic
//
//  Created by apple on 2022/1/6.
//

#import "MWCache+MemoryAndDisk.h"
#import "MWDataSync+Extension.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (MemoryAndDisk)

/// 全局配置信息
MWCACHE_IMPLEMENTATION(GCGlobalConfigModel *, globalConfig, @"um://globalConfig?class=GCGlobalConfigModel")

/// Oss配置信息
MWCACHE_IMPLEMENTATION(GCOssModel *, ossConfig, @"um://ossConfig?class=GCOssModel")

/// 设备Id，不是推送Token!
MWCACHE_IMPLEMENTATION(NSString *, deviceId, @"km://deviceId?default=QX9_GCDevice_MY7.deviceId")

/// authKey
MWCACHE_IMPLEMENTATION(NSNumber *, authKey, @"um://authKey")

/// 记录上次拉取离线成功的时间
//MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastFetchOfflineTime, @"um://lastFetchOfflineTime")

/// 当前登录用户的配置信息
MWCACHE_IMPLEMENTATION(GCSettingModel *, userSetting, @"um://userSetting?user=1&class=GCSettingModel")

/// 隐私政策/用户协议 授权同意弹窗
MWCACHE_VALUE_IMPLEMENTATION(BOOL, userPrivacyAndProtocolAgreeKey, @"um://userPrivacyAndProtocolAgreeKey")

/// 常用语
MWCACHE_IMPLEMENTATION(NSMutableArray *, usefulExpressions, @"um://usefulExpressions?user=1&default=NSMutableArray.new")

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

MWCACHE_IMPLEMENTATION(NSMutableDictionary*, unreadInfos, @"km://unreadInfos?user=1&default=NSMutableDictionary.new")

#pragma mark - 自定义Setter
/// 当前登录用户
MWCACHE_IMPLEMENTATION(TAUserModel *, user, @"um://user?class=TAUserModel")
//+ (void)setUser:(TAUserModel *)user {
//    [self setObject:user forKey:@"um://user?class=TAUserModel"];
//    // 更新时User时，进行一次数据同步
//    if (user) MWDS_SyncAllProperties(user);
//}
// 上一次
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastMaleNewerAlertTime, @"um://lastMaleNewerAlertTime?user=1")
MWCACHE_VALUE_IMPLEMENTATION(int32_t, lastMaleTimeIndex, @"um://lastMaleTimeIndex?user=1")

@end

#pragma clang diagnostic pop


