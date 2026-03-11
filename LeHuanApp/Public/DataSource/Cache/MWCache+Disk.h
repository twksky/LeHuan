//
//  MWCache+Disk.h
//  GCPublic
//
//  Created by apple on 2022/1/6.
//
//  磁盘存储

#import <MWCache/MWCache.h>

@class GCGiftGroupModel, GCConversation, AgoraBeautyOptions,GCBeautyModel;
@class GCGiftCountConfigModel;
@class QX9_GCMomentModel_MY7;

@class GCHomeListItemModel;
@class QX9_GCTaskListModel_MY7;
@class QX9_GCTaskItemModel_MY7;
@class GCAirdropItem;
@class QX9_GCRoomTabListItemModel_MY7;
@class GCHomeTVFileModel;

@interface MWCache (Disk)

/// 设备token
MWCACHE_PROPERTY(NSString *, deviceToken)

/// 记录上一次视频弹窗弹出的时间
MWCACHE_PROPERTY(int64_t, alertRecommendVideoTime)

/// 系统离线通知消息会话
MWCACHE_PROPERTY(GCConversation *, systemConversation)

/// 音视频通话提醒
MWCACHE_PROPERTY(BOOL, rtcRemindSwitch)

/// 声网美颜设置
MWCACHE_PROPERTY(NSMutableArray <AgoraBeautyOptions *> *, agoraBeautyOptions)

/// 相芯美颜设置
MWCACHE_PROPERTY(GCBeautyModel *, beauty)

/// 礼物同步时间
MWCACHE_PROPERTY(NSNumber *, giftSyncTime)

/// 礼物分组表
MWCACHE_PROPERTY(NSArray<GCGiftGroupModel *> *, giftGroupList)

/// 礼物发送个数配置
MWCACHE_PROPERTY(NSArray<GCGiftCountConfigModel *> *, giftSendCountList)

/// 动态同城列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCMomentModel_MY7 *> *, theSameCityMomentList)

/// 动态全部列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCMomentModel_MY7 *> *, latestMomentList)

/// 动态关注列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCMomentModel_MY7 *> *, attentionMomentList)

#pragma mark - 首页
/// 首页推荐列表缓存
MWCACHE_PROPERTY(NSMutableArray<GCHomeListItemModel *> *, homeRecommendList)

/// 首页在线列表缓存
MWCACHE_PROPERTY(NSMutableArray<GCHomeListItemModel *> *, homeNearbyList)

// 是否已经清理缓存
MWCACHE_PROPERTY(BOOL, clearSplash);


/// 最后一次显示亲密度时间
MWCACHE_PROPERTY(NSString *, lastIntimacyToastTime)

@end


