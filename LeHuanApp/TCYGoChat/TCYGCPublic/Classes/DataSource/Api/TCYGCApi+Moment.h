//
//  GCApi+Moment.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  动态模块接口

#import "TCYGCApi.h"

@interface TCYGCApi (Moment)


/// 获取用户详情动态
/// @param userId 用户id
/// @param pos 位置
/// @param size 分页大小
- (void)getUserInfoNewestMomentWithUserId:(int64_t)userId
                                      pos:(int64_t)pos
                                     size:(int64_t)size;

/// 获取同城动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getTheSameCityMomentWithPos:(int64_t)pos size:(int32_t)size;

/// 获取推荐动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getRecommentMomentWithPos:(int64_t)pos size:(int32_t)size;

/// 获取关注动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getAttentionMomentWithPos:(int64_t)pos size:(int32_t)size;

/// 获取最新动态列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getLatestMomentWithPos:(int64_t)pos size:(int32_t)size;

/// 获取个人最新动态列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param userId 用户id
- (void)getPersonalMomentWithPos:(int64_t)pos size:(int32_t)size userId:(int64_t)userId;

/// 点赞动态
/// @param momentId 动态id
- (void)praiseMomentWithMomentId:(int64_t)momentId;

/// 获取动态点赞列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param momentId 动态id
- (void)getMomentPraiseListWithPos:(int64_t)pos size:(int32_t)size momentId:(int64_t)momentId;

/// 获取动态评论列表
/// @param pos 分页位置
/// @param size 分页大小
/// @param momentId 动态id
- (void)getMomentCommentListWithPos:(int64_t)pos size:(int32_t)size momentId:(int64_t)momentId;

/// 获取动态详情
/// @param momentId 动态id
- (void)getMomentDetailWithMomentId:(int64_t)momentId;

/// 发布动态
/// @param param 动态内容（GCReqPublishMomentModel）
- (void)publishMomentWithParam:(NSDictionary *)param;

/// 删除动态
/// @param momentId 动态id
- (void)deleteMomentWithMomentId:(int64_t)momentId;

/// 发布动态评论
/// @param param 评论内容（GCMomentAddCommentModel）
- (void)addMomentCommentWithParam:(NSDictionary *)param;

/// 删除动态评论
/// @param commentId 评论id
- (void)deleteMomentCommentWithCommentId:(int64_t)commentId;

/// 获取通知个数相关信息
/// @param userId 用户id
- (void)getMomentNotifyInfoWithUserId:(int64_t)userId;

/// 获取通知列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getMomentNotifyListWithPos:(int64_t)pos size:(int32_t)size;

/// 清除关注动态红点
- (void)clearAttentionMomentRedDot;

/// 获取屏蔽列表
/// @param pos 分页位置
/// @param size 分页大小
- (void)getMomentBlockListWithPos:(int64_t)pos size:(int32_t)size;

@end



