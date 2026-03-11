//
//  GCShieldMomentListModel.h
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/28.
//
// 动态屏蔽model

#import <Foundation/Foundation.h>
#import "QX9_GCMomentModel_MY7.h"
@class GCShieldMomentItem;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCShieldMomentListModel_MY7 : NSObject

@property (nonatomic, assign) BOOL hasNext;
@property (nonatomic, assign) int64_t nextPos;

/// 屏蔽列表
@property (nonatomic, strong) NSMutableArray <GCShieldMomentItem *> * items;

@end

@interface TCYGCShieldMomentItem : NSObject

/// 动态数据
@property (nonatomic, strong) QX9_GCMomentModel_MY7 * moment;

/// 屏蔽时间
@property (nonatomic, assign) int64_t blockTime;


@end

NS_ASSUME_NONNULL_END
