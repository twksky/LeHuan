//
//  QX9_GCFreezeCashOut_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/11/24.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFreezeCashOut_MY7 : NSObject

// 是否冻结
@property (nonatomic, assign)BOOL IsFreeze;

// 冻结时间
@property (nonatomic, assign)BOOL freezeTime;

// 提示语句
@property (nonatomic, strong)NSString* tips;

@end

NS_ASSUME_NONNULL_END
