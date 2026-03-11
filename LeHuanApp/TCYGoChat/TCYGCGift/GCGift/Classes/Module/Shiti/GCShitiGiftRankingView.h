//
//  GCShitiGiftRankingView.h
//  GCGift
//
//  Created on 2024.
//  排行榜视图
//

#import <UIKit/UIKit.h>
#import "GCShitiGiftRankModel.h"

NS_ASSUME_NONNULL_BEGIN

/// 排行榜类型
typedef NS_ENUM(NSInteger, GCShitiGiftRankingType) {
    GCShitiGiftRankingTypeDay = 1,   // 周榜
    GCShitiGiftRankingTypeMonth = 2  // 月榜
};

@class GCShitiGiftRankingView;

/// 排行榜视图代理
@protocol GCShitiGiftRankingViewDelegate <NSObject>

@optional
/// 点击规则按钮
- (void)rankingViewDidTapRules:(GCShitiGiftRankingView *)rankingView;

@end

/// 排行榜视图
@interface GCShitiGiftRankingView : UIView

/// 代理
@property (nonatomic, weak) id<GCShitiGiftRankingViewDelegate> delegate;

/// 当前排行榜类型
@property (nonatomic, assign) GCShitiGiftRankingType currentRankingType;

/// 周榜数据
@property (nonatomic, strong) NSArray<GCShitiGiftRankModel *> *weekRankList;
@property (nonatomic, strong) GCShitiGiftRankModel *myWeekRank;

/// 月榜数据
@property (nonatomic, strong) NSArray<GCShitiGiftRankModel *> *monthRankList;
@property (nonatomic, strong) GCShitiGiftRankModel *myMonthRank;

/// 刷新数据
- (void)reloadData;

@end

NS_ASSUME_NONNULL_END








