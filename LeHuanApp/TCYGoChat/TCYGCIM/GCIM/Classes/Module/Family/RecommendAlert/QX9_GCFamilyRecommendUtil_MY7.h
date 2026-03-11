//
//  GCFamilyRecommendUtil.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//
// 推荐家族工具

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRecommendUtil_MY7 : NSObject

/// 推荐家族 弹窗
+ (void)showFamilyRecAlertNoDataBlk:(void(^)(void))noDataBlk title:(NSString *)title des:(NSString *)des;

@end

NS_ASSUME_NONNULL_END
