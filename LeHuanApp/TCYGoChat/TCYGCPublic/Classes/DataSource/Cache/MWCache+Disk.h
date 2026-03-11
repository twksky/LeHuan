//
//  MWCache+Disk.h
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//
//  磁盘存储

#import <MWCache/MWCache.h>

@class GCGiftGroupModel, GCConversation, AgoraBeautyOptions, GCBeautyModel;
@class GCGiftCountConfigModel;
@class QX9_GCMomentModel_MY7;
@class GCNobleAuthorityModel;
@class QX9_GCFamilyRecListModel_MY7;
@class QX9_GCEventUploadModel_MY7;
@class GCHomeListItemModel;
@class QX9_GCTaskListModel_MY7;
@class QX9_GCTaskItemModel_MY7;
@class GCAirdropItem;
@class QX9_GCRoomTabListItemModel_MY7;
@class GCHomeTVFileModel;
@class GCMessage;


typedef NS_ENUM(NSUInteger, GCEnvironment) {
    GCEnvironmentDev, ///<  开发环境：测试服
    GCEnvironmentRelease, ///< 线上环境
};

@interface MWCache (Disk)

/// 当前环境
MWCACHE_PROPERTY(GCEnvironment, environment)

/// 当前是否debug环境
MWCACHE_PROPERTY(BOOL, isDebug)

/// 请求域名配置的地址数组
MWCACHE_PROPERTY(NSArray *, defaultConfigUrl)

/// 设备token
MWCACHE_PROPERTY(NSString *, deviceToken)

/// 统计用户当天的在线时长
MWCACHE_PROPERTY(int64_t, todayOnlineDuration)

/// 记录上一次视频弹窗弹出的时间
MWCACHE_PROPERTY(int64_t, alertRecommendVideoTime)

/// 系统离线通知消息会话
MWCACHE_PROPERTY(GCConversation *, systemConversation)

/// 音视频通话提醒
MWCACHE_PROPERTY(BOOL, rtcRemindSwitch)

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

/// 首页电视墙json缓存
MWCACHE_PROPERTY(NSMutableArray<GCHomeTVFileModel *> *, tVFileItemsModel)

/// 是否第一次上传相册
MWCACHE_PROPERTY(BOOL, isFirstUploadAlbum)

/// 最后一次 自动弹出 签到弹窗时间
MWCACHE_PROPERTY(NSString *, lastAutoSignInTime)
/// 最后一次 签到时间
MWCACHE_PROPERTY(NSString *, lastSignInTime)
MWCACHE_PROPERTY(NSString *, lastShitiTime)

/// 推荐家族
MWCACHE_PROPERTY(QX9_GCFamilyRecListModel_MY7 *, recFamilys)

/// 贵族权限列表缓存
MWCACHE_PROPERTY(NSArray<GCNobleAuthorityModel *> *, nobleRightList)

/// 事件上报缓存
MWCACHE_PROPERTY(NSArray<QX9_GCEventUploadModel_MY7 *> *, eventUploadList)

/// 用户任务
MWCACHE_PROPERTY(NSArray<QX9_GCTaskItemModel_MY7 *> *, taskList)


/// 记录上次获取空投的时间
MWCACHE_PROPERTY(int64_t, lastAirdropSyncTime)

/// 空投数据
MWCACHE_PROPERTY(NSArray<GCAirdropItem *> *, airdropArr)

/// 声网美颜设置
MWCACHE_PROPERTY(NSMutableArray <AgoraBeautyOptions *> *, agoraBeautyOptions)
/// 相芯美颜设置
MWCACHE_PROPERTY(GCBeautyModel *, beauty)

#pragma mark - 娱乐房
/// 娱乐房热门列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabHotList);
/// 娱乐房拍拍列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabAuctionList);
/// 娱乐房相亲交友列表缓存
MWCACHE_PROPERTY(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabMatchMakingList);


#pragma mark - 其他
/// 记录视频推荐弹窗优先弹的用户Id（新用户男性与推广用户聊天超过3条时会记录该推广用户）
MWCACHE_PROPERTY(int64_t, videoRecommendAlerterUserId);

/// 记录视频推荐弹窗老用户在线时长条件，默认3分钟
MWCACHE_PROPERTY(int64_t, videoRecommendOldUserOnlineDuration);

// 是否已经清理缓存
MWCACHE_PROPERTY(BOOL, clearSplash);


/// 最后一次显示亲密度时间
MWCACHE_PROPERTY(NSString *, lastIntimacyToastTime)




@end


