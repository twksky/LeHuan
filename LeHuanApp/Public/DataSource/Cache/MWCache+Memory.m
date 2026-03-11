//
//  MWCache+Memory.m
//  GCPublic
//
//  Created by apple on 2022/1/6.
//

#import "MWCache+Memory.h"
#import "QX9_GCSafeMutableDictionary_MY7.h"


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (Memory)

/// 记录上次拉取离线成功的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, offlineTime, @"m://offlineTime")

/// 记录上次下拉刷新首页 推荐 列表的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastRecommendRefresHeaderTime, @"m://lastRecommendRefresHeaderTime")
/// 记录上次下拉刷新首页 附近 列表的时间
MWCACHE_VALUE_IMPLEMENTATION(int64_t, lastNearbyRefresHeaderTime, @"m://lastNearbyRefresHeaderTime")

MWCACHE_IMPLEMENTATION(NSMutableArray <GCMessage *>*, delayUpdateConversations, @"m://delayUpdateConversations?class=GCMessage&default=NSMutableArray.new")

MWCACHE_IMPLEMENTATION(QX9_GCSafeMutableDictionary_MY7 *, delayUpdateConversationsBadge, @"m://delayUpdateConversationsBadge?default=QX9_GCSafeMutableDictionary_MY7.new")

/// 相芯美颜参数模型
//MWCACHE_IMPLEMENTATION(FUBeauty *, fuBeauty, @"m://fuBeauty?default=GCBeautyModel.beauty")

@end

#pragma clang diagnostic pop
