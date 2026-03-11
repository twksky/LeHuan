//
//  MWCache+Memory.h
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//
//  内存缓存

#import <MWCache/MWCache.h>

@class GCMessage,QX9_GCSafeMutableDictionary_MY7, FUBeauty,QX9_GCSignInTaskListModel_MY7;
@interface MWCache (Memory)

/// 记录当前设备指纹是否已认证
MWCACHE_PROPERTY(BOOL, isAuthDevice)

/// 记录当前的Socket认证成功时间
MWCACHE_PROPERTY(int64_t, onlineTime)

/// 记录上次离线时间（每次登录和Token验证服务端都会返回），用于拉取离线逻辑
MWCACHE_PROPERTY(int64_t, offlineTime)

/// 记录打开APP期间，当前用户是否首次登录或认证，服务端需要这个数据，true：代表非首次
MWCACHE_PROPERTY(BOOL, isReconnect)

/// 记录上次下拉刷新首页 推荐 列表的时间
MWCACHE_PROPERTY(int64_t, lastRecommendRefresHeaderTime)

/// 记录上次下拉刷新首页 附近 列表的时间
MWCACHE_PROPERTY(int64_t, lastNearbyRefresHeaderTime)

/// 记录当前是否有展示聊天页面
MWCACHE_PROPERTY(BOOL, isInChatVc)

/// 当前版本是否在审核中  1 ：不是。2 ： 是
MWCACHE_PROPERTY(int, curVersionStatus)

///需要延时刷新的conversation
MWCACHE_PROPERTY(NSMutableArray <GCMessage *>*, delayUpdateConversations)
///需要延时刷新的conversation badge {conversationid_type : badge}
MWCACHE_PROPERTY(QX9_GCSafeMutableDictionary_MY7 *, delayUpdateConversationsBadge)

///进入对应 target id 聊天后拨打音频通话
MWCACHE_PROPERTY(int64_t, callAudioEnterChat)

#if DEBUG
/// 创建语聊房的 int
MWCACHE_PROPERTY(int, GCRoomListCreateInt)
/// 销毁语聊房的 int
MWCACHE_PROPERTY(int, GCRoomListDeallocInt)
#endif

/// 相芯美颜参数模型
MWCACHE_PROPERTY(FUBeauty *, fuBeauty)

///进娱乐房前置页埋点 front_source
MWCACHE_PROPERTY(NSString *, roomFrontSource)

///点击分享消息进入娱乐房token 临时用
MWCACHE_PROPERTY(NSString *, shareRoomToken)

/// 记录签到弹窗是否已经弹出且关闭，用于视频推荐弹窗的条件判断
MWCACHE_PROPERTY(BOOL, signAlerterClosed)

/// 记录签到任务列表数据
MWCACHE_PROPERTY(QX9_GCSignInTaskListModel_MY7 *, signInTaskList)

/// 记录视频推荐弹窗是否已弹出过
//MWCACHE_PROPERTY(BOOL, isAlerted)

/// 记录当前新用户今天是否已发送过3条消息，用于视频推荐弹窗的条件判断
MWCACHE_PROPERTY(BOOL, hasSendThreeMsgsInOneConversationToday)

///极光推送registrationId
MWCACHE_PROPERTY(NSString *, registrationId);

///记录首页免费搭讪是否倒计时
MWCACHE_PROPERTY(BOOL, isFreeChatCountDown);

@end


