//
//  GCApi+Moment.m
//  GCPublic
//
//  Created by apple on 2022/1/12.
//

#import "GCApi+Moment.h"
#import "LeHuanApp-Swift.h"

@implementation GCApi (Moment)

/// 获取用户详情动态
/// @param userId 用户id
/// @param pos 位置
/// @param size 分页大小
- (void)getUserInfoNewestMomentWithUserId:(int64_t)userId
                                      pos:(int64_t)pos
                                     size:(int64_t)size {
    NSDictionary * param = @{
        @"userId" : @(userId),
        @"pos" : @(pos),
        @"size" : @(size),
    };
    [[[self makeParameters:param]
      makeReqOp:(GCReqOp_GetUserInfoMoment)] SOCKET];
}

/// 获取同城动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getTheSameCityMomentWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentSameCityList] SOCKET];
}

/// 获取推荐动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getRecommentMomentWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentRecommendList] SOCKET];
}

/// 获取关注动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getAttentionMomentWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentAttentionList] SOCKET];
}

/// 获取最新动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getLatestMomentWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentLatestList] SOCKET];
}

/// 获取个人最新动态列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param userId 用户id
- (void)getPersonalMomentWithPos:(int64_t)pos size:(int32_t)size userId:(int64_t)userId {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
        @"targetId":@(userId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentPersonalList] SOCKET];
}

/// 点赞动态
/// @param momentId 动态id
- (void)praiseMomentWithMomentId:(int64_t)momentId {
    NSDictionary *param = @{
        @"momentId": @(momentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentLike] SOCKET];
}

/// 获取动态点赞列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param momentId 动态id
- (void)getMomentPraiseListWithPos:(int64_t)pos size:(int32_t)size momentId:(int64_t)momentId {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
        @"momentId":@(momentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentLikeUserList] SOCKET];
}

/// 获取动态评论列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param momentId 动态id
- (void)getMomentCommentListWithPos:(int64_t)pos size:(int32_t)size momentId:(int64_t)momentId {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size),
        @"momentId":@(momentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentCommentList] SOCKET];
}

/// 获取动态详情
/// @param momentId 动态id
- (void)getMomentDetailWithMomentId:(int64_t)momentId {
    NSDictionary *param = @{
        @"momentId":@(momentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentDetail] SOCKET];
}

/// 发布动态
/// @param param 动态内容（GCReqPublishMomentModel）
- (void)publishMomentWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentPublish] SOCKET];
}

/// 删除动态
/// @param momentId 动态id
- (void)deleteMomentWithMomentId:(int64_t)momentId {
    NSDictionary *param = @{
        @"momentId":@(momentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentDelete] SOCKET];
}

/// 发布动态评论
/// @param param 评论内容（GCMomentAddCommentModel）
- (void)addMomentCommentWithParam:(NSDictionary *)param {
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentAddComment] SOCKET];
}

/// 删除动态评论
/// @param commentId 评论id
- (void)deleteMomentCommentWithCommentId:(int64_t)commentId {
    NSDictionary *param = @{
        @"commentId":@(commentId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentDeleteComment] SOCKET];
}

/// 获取通知个数相关信息
/// @param userId 用户id
- (void)getMomentNotifyInfoWithUserId:(int64_t)userId {
    NSDictionary *param = @{
        @"userId":@(userId)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentMessageMark] SOCKET];
}

/// 获取通知列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getMomentNotifyListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentMessageList] SOCKET];
}

/// 清除关注动态红点
- (void)clearAttentionMomentRedDot {
    [[self makeReqOp:GCReqOp_MomentRedDotClear] SOCKET];
}

/// 获取屏蔽列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getMomentBlockListWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary *param = @{
        @"pos": @(pos),
        @"size": @(size)
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_MomentBlockList] SOCKET];
}

@end
