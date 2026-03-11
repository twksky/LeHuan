//
//  MWCache+MemoryAndDisk.h
//  GCPublic
//
//  Created by apple on 2022/1/6.
//
//  内存+磁盘存储

#import <MWCache/MWCache.h>
#import "TAUserModel.h"
#import "GCSettingModel.h"

@class GCGlobalConfigModel, GCOssModel, GCSettingModel, QX9_GCAudioPlayRoomInfoModel_MY7, QX9_GCMatchMakingLevelModel_MY7, GCRecommendApplyModel;

@interface MWCache (MemoryAndDisk)

/// 全局配置信息
MWCACHE_PROPERTY(GCGlobalConfigModel *, globalConfig) 

/// Oss配置信息
MWCACHE_PROPERTY(GCOssModel *, ossConfig)

/// 设备Id，不是推送Token!
MWCACHE_PROPERTY(NSString *, deviceId)

/// Socket authKey
MWCACHE_PROPERTY(NSNumber *, authKey)

/// 记录上次拉取离线成功的时间
//MWCACHE_PROPERTY(int64_t, lastFetchOfflineTime)

/// 当前登录用户
MWCACHE_PROPERTY(TAUserModel *, user)

/// 当前登录用户的配置信息
MWCACHE_PROPERTY(GCSettingModel *, userSetting)

/// 隐私政策/用户协议 授权同意弹窗
MWCACHE_PROPERTY(BOOL, userPrivacyAndProtocolAgreeKey)

/// 解析过的礼物路径
MWCACHE_PROPERTY(NSMutableArray *, parsedGiftPath)

/// 常用语
MWCACHE_PROPERTY(NSMutableArray *, usefulExpressions)

/// 经度
MWCACHE_PROPERTY(NSNumber *, longitude)

/// 纬度
MWCACHE_PROPERTY(NSNumber *, latitude)

/// 省份
MWCACHE_PROPERTY(NSString *, province)

/// 城市
MWCACHE_PROPERTY(NSString *, city)

/// 未读情况缓存信息
MWCACHE_PROPERTY(NSMutableDictionary *, unreadInfos)

///不展示在亲密的人列表 ids
MWCACHE_PROPERTY(NSMutableArray *, unshowInIntimacy)

///拉黑的用户ids
MWCACHE_PROPERTY(NSMutableArray *, blockUserIds)
///封禁的视频链接
MWCACHE_PROPERTY(NSMutableArray *, blockVideoUrls)

/// 上一次 男用户新人弹窗时间
MWCACHE_PROPERTY(int64_t, lastMaleNewerAlertTime);
MWCACHE_PROPERTY(int32_t, lastMaleTimeIndex);


@end


