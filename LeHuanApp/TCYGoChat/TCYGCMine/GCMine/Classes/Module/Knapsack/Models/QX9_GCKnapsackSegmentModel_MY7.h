//
//  QX9_KnapsackSegmentModel_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/7/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSUInteger, KnapsackType) {
    KnapsackType_All          = 0, ///全部
    KnapsackType_Member       = 1, ///< 会员
    KnapsackType_Gift         = 2, ///< 礼物
    KnapsackType_Prop         = 3, ///< 道具
};


@interface QX9_GCKnapsackSegmentModel_MY7 : NSObject

@property (nonatomic ,strong) NSString *iconImageName;

@property (nonatomic ,strong) NSString *title;

@property (nonatomic, assign) NSInteger type;

// 是否被选中
@property (nonatomic ,assign) BOOL checked;

@end

NS_ASSUME_NONNULL_END
