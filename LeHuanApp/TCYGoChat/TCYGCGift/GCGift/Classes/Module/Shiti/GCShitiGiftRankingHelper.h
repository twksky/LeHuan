//
//  GCShitiGiftRankingHelper.h
//  GCGift
//
//  Created on 2024.
//  排行榜辅助类
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "GCShitiGiftRankModel.h"

NS_ASSUME_NONNULL_BEGIN

/// 排行榜辅助类
@interface GCShitiGiftRankingHelper : NSObject

/// 设置前三名排行榜视图
/// @param container 容器视图
/// @param firstRank 第一名
/// @param secondRank 第二名
/// @param thirdRank 第三名
+ (void)setupTopThreeRankingViewInContainer:(UIView *)container
                                  firstRank:(GCShitiGiftRankModel *)firstRank
                                 secondRank:(GCShitiGiftRankModel *)secondRank
                                  thirdRank:(GCShitiGiftRankModel *)thirdRank;

/// 创建排名头像视图（带模糊处理）
/// @param rankModel 排名数据
/// @param rank 排名（1, 2, 3）
/// @return 头像视图
+ (UIImageView *)createRankingAvatarViewWithModel:(GCShitiGiftRankModel *)rankModel rank:(NSInteger)rank;

/// 创建排名列表Cell视图
/// @param rankModel 排名数据
/// @param rank 排名
/// @return 视图
+ (UIView *)createRankingListItemViewWithModel:(GCShitiGiftRankModel *)rankModel rank:(NSInteger)rank;

/// 创建当前用户排名视图
/// @param rankModel 当前用户排名数据
/// @return 视图
+ (UIView *)createMyRankingViewWithModel:(GCShitiGiftRankModel *)rankModel;

@end

NS_ASSUME_NONNULL_END








