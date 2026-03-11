//
//  GCApi+Interaction.m
//  GCPublic
//
//  Created by HuanZheng on 2022/7/7.
//

#import "GCApi+Interaction.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCVideoRecommendModel.h"

@implementation TCYGCApi (Interaction)

/// 获取视频推荐列表
- (void)getRecommendVideoListWithPosition:(int64_t)position {
    NSDictionary *param = @{
        @"pos" : @(position),
        @"size" : @(20),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetVideoRecommendList] SOCKET];
}


/// 视频推荐申请
- (void)applyVideoRecommendWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_ApplyVideoRecommend] SOCKET];
}

/// 获取个人视频推荐信息
/// @param userId 用户id
/// @param useCache 是否使用缓存(只会缓存自己的信息)
- (void)getVideoRecommendInfoWithUserId:(int64_t)userId useCache:(BOOL)useCache {
    if (useCache && userId == MWCache.user.userId) {
        MWResponseModel *model = MWResponseModel.new;
        model.code = GCResponseCodeSuccess;
        model.data = MWCache.videoRecommendApplyInfo;
        !self.success ?: self.success(model);
        !self.completion ?: self.completion(model);
        return;
    }
    NSDictionary *param = @{
        @"userId": @(userId)
    };
    [[[[[self makeParameters:param] makeDataClass:GCRecommendApplyModel.class] makeWillSuccessHandler:^(MWResponseModel *response) {
        if (userId == MWCache.user.userId) {
            GCRecommendApplyModel *model = response.data;
            model.isUpdateSuccess = YES;
            MWCache.videoRecommendApplyInfo = model;
        }
    }] makeReqOp:GCReqOp_GetVideoRecommendInfo] SOCKET];
}

/// 获取一个视频推荐用户（弹窗）
- (void)getVideoRecommendAlerterInfo:(int64_t)userId {
    [[[self makeParameters:@{@"userId" : @(userId)}] makeReqOp:GCReqOp_GetVideoRecommendUser] SOCKET];
}




@end
