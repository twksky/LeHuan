//
//  MWCache+Memory.h
//  GCPublic
//
//  Created by apple on 2022/1/6.
//
//  内存缓存

#import <MWCache/MWCache.h>

@class GCMessage,QX9_GCSafeMutableDictionary_MY7, FUBeauty,QX9_GCSignInTaskListModel_MY7;
@interface MWCache (Memory)

/// 记录上次离线时间（每次登录和Token验证服务端都会返回），用于拉取离线逻辑
MWCACHE_PROPERTY(int64_t, offlineTime)

/// 记录上次下拉刷新首页 推荐 列表的时间
MWCACHE_PROPERTY(int64_t, lastRecommendRefresHeaderTime)

/// 记录上次下拉刷新首页 附近 列表的时间
MWCACHE_PROPERTY(int64_t, lastNearbyRefresHeaderTime)

///需要延时刷新的conversation
MWCACHE_PROPERTY(NSMutableArray <GCMessage *>*, delayUpdateConversations)
///需要延时刷新的conversation badge {conversationid_type : badge}
MWCACHE_PROPERTY(QX9_GCSafeMutableDictionary_MY7 *, delayUpdateConversationsBadge)

/// 相芯美颜参数模型
MWCACHE_PROPERTY(FUBeauty *, fuBeauty)

@end


