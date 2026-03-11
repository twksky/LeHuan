//
//  GCAirdropDataManager.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/25.
//
// 空投列表数据管理

#import <Foundation/Foundation.h>
#import "GCAirdropModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAirdropDataManager_MY7 : NSObject

/// 更新缓存数据 【增量】
/// @param arr 更新的数据
+ (void)updateWithArr:(NSArray <GCAirdropItem *> *)arr;

/// 获取空投列表数据
+ (NSArray <GCAirdropItem *> *)getAirdropList;

@end

NS_ASSUME_NONNULL_END
