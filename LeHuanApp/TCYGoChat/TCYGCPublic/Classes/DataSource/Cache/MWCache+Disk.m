//
//  MWCache+Disk.m
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//

#import "MWCache+Disk.h"


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (Disk)

#pragma mark - 通用

/// 设备Token
MWCACHE_IMPLEMENTATION(NSString *, deviceToken, @"u://deviceToken?default=NSString.new")

/// 当前环境
MWCACHE_VALUE_IMPLEMENTATION(GCEnvironment, environment, @"u://environment")

/// 请求域名配置的地址数组
MWCACHE_IMPLEMENTATION(NSArray *, defaultConfigUrl, @"u://defaultConfigUrl?default=GCUrlConfigModel.defaultConfigUrl")

/// 当前是否debug环境
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isDebug, @"u://isDebug?default=1")

/// 统计用户当天的在线时长
MWCACHE_VALUE_IMPLEMENTATION(int64_t, todayOnlineDuration, @"u://todayOnlineDuration?user=1")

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

/// 首页电视墙json缓存
MWCACHE_IMPLEMENTATION(NSMutableArray<GCHomeTVFileModel *> *, tVFileItemsModel, @"u://tVFileItemsModel?user=1&class=GCHomeTVFileModel")

/// 是否第一次上传相册
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isFirstUploadAlbum, @"u://isFirstUploadAlbum?user=1&default=true")

/// 最后一次 自动弹出 签到弹窗时间
MWCACHE_VALUE_IMPLEMENTATION(NSString *, lastAutoSignInTime, @"u://lastAutoSignInTime")
/// 最后一次 签到时间
MWCACHE_VALUE_IMPLEMENTATION(NSString *, lastSignInTime, @"u://lastSignInTime")
MWCACHE_VALUE_IMPLEMENTATION(NSString *, lastShitiTime, @"u://lastShitiTime")

/// 推荐家族
MWCACHE_IMPLEMENTATION(QX9_GCFamilyRecListModel_MY7 *, recFamilys, @"u://recFamilys?class=QX9_GCFamilyRecListModel_MY7&user=1")

/// 贵族权限列表缓存
MWCACHE_IMPLEMENTATION(NSArray<GCNobleAuthorityModel *> *, nobleRightList, @"u://nobleRightList?class=GCNobleAuthorityModel")

/// 事件上报缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCEventUploadModel_MY7 *> *, eventUploadList, @"u://eventUploadList?user=1&class=QX9_GCEventUploadModel_MY7")

/// 用户任务
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCTaskItemModel_MY7 *> *, taskList, @"u://taskList?user=1&class=QX9_GCTaskItemModel_MY7")

/// 记录上次获取空投的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastAirdropSyncTime, @"u://lastAirdropSyncTime?user=1")

/// 空投数据
MWCACHE_IMPLEMENTATION(NSArray<GCAirdropItem *> *, airdropArr, @"u://airdropArr?user=1&class=GCAirdropItem")

#pragma mark - 娱乐房
/// 娱乐房热门列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabHotList, @"u://roomTabHotList?user=1&class=QX9_GCRoomTabListItemModel_MY7")
/// 娱乐房拍拍列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabAuctionList, @"u://roomTabAuctionList?user=1&class=QX9_GCRoomTabListItemModel_MY7")
/// 娱乐房相亲交友列表缓存
MWCACHE_IMPLEMENTATION(NSArray<QX9_GCRoomTabListItemModel_MY7 *> *, roomTabMatchMakingList, @"u://roomTabMatchMakingList?user=1&class=QX9_GCRoomTabListItemModel_MY7")


#pragma mark - 其他
/// 记录视频推荐弹窗优先弹的用户Id（新用户男性与推广用户聊天超过3条时会记录该推广用户）
MWCACHE_VALUE_IMPLEMENTATION(int64_t, videoRecommendAlerterUserId, @"u://videoRecommendAlerterUserId?user=1")

/// 记录视频推荐弹窗老用户在线时长条件，默认3分钟
MWCACHE_VALUE_IMPLEMENTATION(int64_t, videoRecommendOldUserOnlineDuration, @"u://videoRecommendOldUserOnlineDuration?default=180000")


// 是否已经清理splash缓存 默认为false
MWCACHE_VALUE_IMPLEMENTATION(BOOL, clearSplash, @"u://clearSplash?default=0")



/// 最后一次显示亲密度时间 ，一天显示一次
MWCACHE_VALUE_IMPLEMENTATION(NSString *, lastIntimacyToastTime, @"u://lastIntimacyToastTime")




@end

#pragma clang diagnostic pop
