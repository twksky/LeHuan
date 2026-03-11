//
//  MWCache+Disk.m
//  GCPublic
//
//  Created by apple on 2022/1/6.
//

#import "MWCache+Disk.h"

//* @note Scheme使用说明：
//* @note 内存存储(m://)：      示例：@"m://Album"  Scheme使用 m://，Album为自定义的key
//* @note 沙盒存储(u://)：      示例：@"u://Album"  Scheme使用 u://，Album为自定义的key
//* @note keychain存储(k://)： 示例：@"k://Album"  Scheme使用 k://，Album为自定义的key
//* @note 数据库存储(db://)：      示例：@"db://Album"  Scheme使用 db://，Album为自定义的key
//* @note 存储方式可任意组合，例如内存+磁盘(mu://)：示例：@"mu://Album"   Scheme使用 mu://，Album为自定义的key

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (Disk)

#pragma mark - 通用

/// 记录上一次视频弹窗弹出的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, alertRecommendVideoTime, @"u://alertRecommendVideoTime?user=1")

/// 系统离线通知消息会话
MWCACHE_IMPLEMENTATION(GCConversation *, systemConversation, @"db://systemConversation?user=1&class=GCConversation") 

#pragma mark - 音视频

/// 音视频通话提醒
MWCACHE_VALUE_IMPLEMENTATION(BOOL, rtcRemindSwitch, @"u://rtcRemindSwitch?default=1")

/// 声网美颜设置
MWCACHE_IMPLEMENTATION(NSMutableArray <AgoraBeautyOptions *> *, agoraBeautyOptions, @"u://agoraBeautyOptions?class=AgoraBeautyOptions&user=1&default=GCRtcModuleService.defaultBeautyOptions")

/// 相芯美颜设置
MWCACHE_IMPLEMENTATION(GCBeautyModel *, beauty, @"u://beauty?class=GCBeautyModel&user=1&default=GCBeautyModel.new")

#pragma mark - 礼物

///礼物同步时间戳
MWCACHE_IMPLEMENTATION(NSNumber *, giftSyncTime, @"u://giftSyncTime1")

///礼物分组表
MWCACHE_IMPLEMENTATION(NSArray<GCGiftGroupModel *> *, giftGroupList, @"u://giftGroupList1?class=GCGiftGroupModel")

///礼物发送个数表
MWCACHE_IMPLEMENTATION(NSArray<GCGiftCountConfigModel *> *, giftSendCountList, @"u://giftSendCountList?class=GCGiftCountConfigModel")

#pragma mark - 动态
/// 动态同城列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCMomentModel_MY7 *> *, theSameCityMomentList, @"u://theSameCityMomentList?user=1&class=QX9_GCMomentModel_MY7")

/// 动态全部列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCMomentModel_MY7 *> *, latestMomentList, @"u://latestMomentList?user=1&class=QX9_GCMomentModel_MY7")

/// 动态关注列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCMomentModel_MY7 *> *, attentionMomentList, @"u://attentionMomentList?user=1&class=QX9_GCMomentModel_MY7")


#pragma mark - 首页
/// 首页推荐列表缓存
MWCACHE_IMPLEMENTATION(NSMutableArray<GCHomeListItemModel *> *, homeRecommendList, @"u://homeRecommendList?user=1&class=GCHomeListItemModel")

/// 首页在线列表缓存
MWCACHE_IMPLEMENTATION(NSMutableArray<GCHomeListItemModel *> *, homeNearbyList, @"u://homeNearbyList?user=1&class=GCHomeListItemModel")

// 是否已经清理splash缓存 默认为false
MWCACHE_VALUE_IMPLEMENTATION(BOOL, clearSplash, @"u://clearSplash?default=0")


/// 最后一次显示亲密度时间 ，一天显示一次
MWCACHE_VALUE_IMPLEMENTATION(NSString *, lastIntimacyToastTime, @"u://lastIntimacyToastTime")

@end

#pragma clang diagnostic pop
