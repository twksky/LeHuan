//
//  GCShitiGiftRankModel.h
//  GCGift
//
//  Created on 2024.
//  排行榜数据模型
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 排行榜数据模型
@interface GCShitiGiftRankModel : NSObject

/// 头像URL
@property (nonatomic, strong) NSString *avatar;

/// 账号
@property (nonatomic, strong) NSString *account;

/// 礼物值
@property (nonatomic, assign) int64_t value;

/// 排行
@property (nonatomic, assign) int64_t rank;

/// 差值（与上一名的差值）
@property (nonatomic, assign) int64_t diff;

/// 是否需要打码
@property (nonatomic, assign) BOOL mask;

/// 是否是机器人
@property (nonatomic, assign) BOOL robot;

@end

NS_ASSUME_NONNULL_END








