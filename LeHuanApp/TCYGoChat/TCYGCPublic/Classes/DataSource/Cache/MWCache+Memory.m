//
//  MWCache+Memory.m
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//

#import "MWCache+Memory.h"
#import <GCPublic/QX9_GCSafeMutableDictionary_MY7.h>


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (Memory)

/// 记录当前的Socket认证成功时间
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isAuthDevice, @"m://isAuthDevice")

/// 记录当前的Socket认证成功时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, onlineTime, @"m://onlineTime")

/// 记录上次拉取离线成功的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, offlineTime, @"m://offlineTime")

/// 记录打开APP期间，当前用户是否首次登录或认证，服务端需要这个数据，true：代表非首次
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isReconnect, @"m://isReconnect?user=1")

/// 记录上次下拉刷新首页 推荐 列表的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastRecommendRefresHeaderTime, @"m://lastRecommendRefresHeaderTime")
/// 记录上次下拉刷新首页 附近 列表的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastNearbyRefresHeaderTime, @"m://lastNearbyRefresHeaderTime")

/// 记录当前是否有展示聊天页面
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isInChatVc, @"m://isInChatVc")

/// 当前版本是否在审核中  1 ：不是。2 ： 是
MWCACHE_VALUE_IMPLEMENTATION(int, curVersionStatus, @"m://curVersionStatus")

MWCACHE_IMPLEMENTATION(NSMutableArray <GCMessage *>*, delayUpdateConversations, @"m://delayUpdateConversations?class=GCMessage&default=NSMutableArray.new")

MWCACHE_IMPLEMENTATION(QX9_GCSafeMutableDictionary_MY7 *, delayUpdateConversationsBadge, @"m://delayUpdateConversationsBadge?default=QX9_GCSafeMutableDictionary_MY7.new")

MWCACHE_VALUE_IMPLEMENTATION(int64_t, callAudioEnterChat, @"m://callAudioEnterChat")

/// 记录签到弹窗是否已经弹出且关闭，用户视频推荐弹窗的条件判断
MWCACHE_VALUE_IMPLEMENTATION(BOOL, signAlerterClosed, @"m://signAlerterClosed")
/// 记录签到任务列表数据
//MWCACHE_IMPLEMENTATION(QX9_GCSignInTaskListModel_MY7 *, signInTaskList,@"m://signInTaskList?class=QX9_GCSignInTaskListModel_MY7&user=1")
MWCACHE_IMPLEMENTATION(QX9_GCSignInTaskListModel_MY7 *, signInTaskList,@"m://signInTaskList?class=QX9_GCSignInTaskListModel_MY7")
/// 记录视频推荐弹窗是否已弹出过
//MWCACHE_VALUE_IMPLEMENTATION(BOOL, isAlerted, @"m://isAlerted")ƒ√

/// 记录当前新用户今天是否已发送过3条消息，用于视频推荐弹窗的条件判断
MWCACHE_VALUE_IMPLEMENTATION(BOOL, hasSendThreeMsgsInOneConversationToday, @"m://hasSendThreeMsgsInOneConversationToday")

#if DEBUG
/// 创建语聊房的 int
MWCACHE_VALUE_IMPLEMENTATION(int, GCRoomListCreateInt, @"m://GCRoomListCreateInt")
/// 销毁语聊房的 int
MWCACHE_VALUE_IMPLEMENTATION(int, GCRoomListDeallocInt, @"m://GCRoomListDeallocInt")
#endif

/// 相芯美颜参数模型
//MWCACHE_IMPLEMENTATION(FUBeauty *, fuBeauty, @"m://fuBeauty?default=GCBeautyModel.beauty")

///
MWCACHE_IMPLEMENTATION(NSString *, roomFrontSource, @"m://roomFrontSource")

MWCACHE_IMPLEMENTATION(NSString *, shareRoomToken, @"m://shareRoomToken")

MWCACHE_IMPLEMENTATION(NSString *, registrationId, @"m://registrationId")

/// 记录首页免费搭讪是否倒计时
MWCACHE_VALUE_IMPLEMENTATION(BOOL, isFreeChatCountDown, @"m://isFreeChatCountDown")

@end

#pragma clang diagnostic pop
