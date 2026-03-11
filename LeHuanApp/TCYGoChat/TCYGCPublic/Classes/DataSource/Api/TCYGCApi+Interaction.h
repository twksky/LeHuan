//
//  GCApi+Interaction.h
//  GCPublic
//
//  Created by HuanZheng on 2022/7/7.
//
//  互动交友模块接口

#import "TCYGCApi.h"

@interface TCYGCApi (Interaction)

/// 获取视频推荐列表
- (void)getRecommendVideoListWithPosition:(int64_t)position;

/// 视频推荐申请
- (void)applyVideoRecommendWithParam:(NSDictionary *)param;

/// 获取个人视频推荐信息
/// @param userId 用户id
/// @param useCache 是否使用缓存(只会缓存自己的信息)
- (void)getVideoRecommendInfoWithUserId:(int64_t)userId useCache:(BOOL)useCache;

/// 获取一个视频推荐用户（弹窗）
- (void)getVideoRecommendAlerterInfo:(int64_t)userId;

@end



