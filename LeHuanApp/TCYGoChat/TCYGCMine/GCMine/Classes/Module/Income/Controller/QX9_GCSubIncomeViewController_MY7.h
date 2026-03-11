//
//  QX9_GCSubIncomeViewController_MY7.h
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSUInteger, GCSubIncomeType) {
    GCSubIncomeType_ChatData = 0,              ///< 女神魅力值
    GCSubIncomeType_ActiveData = 1,      ///< 今日活跃
    GCSubIncomeType_ProtoData = 2, ///<
    
};
@interface QX9_GCSubIncomeViewController_MY7 : GCBaseViewController
@property (nonatomic, assign)GCSubIncomeType type;

@end

NS_ASSUME_NONNULL_END
