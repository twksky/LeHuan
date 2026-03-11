//
//  GCShitiGiftRankingMockData.h
//  GCGift
//
//  Created on 2024.
//  排行榜Mock数据（临时，用于测试，之后要删除）
//

#import <Foundation/Foundation.h>
#import "GCShitiGiftRankModel.h"

NS_ASSUME_NONNULL_BEGIN

/// 排行榜Mock数据（临时，用于测试，之后要删除）
@interface GCShitiGiftRankingMockData : NSObject

/// 获取Mock的周榜数据
+ (NSArray<GCShitiGiftRankModel *> *)mockWeekRankList;

/// 获取Mock的我的周榜排名
+ (GCShitiGiftRankModel *)mockMyWeekRank;

/// 获取Mock的月榜数据
+ (NSArray<GCShitiGiftRankModel *> *)mockMonthRankList;

/// 获取Mock的我的月榜排名
+ (GCShitiGiftRankModel *)mockMyMonthRank;

@end

NS_ASSUME_NONNULL_END








