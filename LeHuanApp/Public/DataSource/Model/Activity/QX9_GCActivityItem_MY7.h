//
//  QX9_GCActivityItem_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/3/5.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCActivityItem_MY7 : NSObject

// 动画地址
@property (nonatomic ,strong)NSString *animation_url;

// 跳转地址，需要拼接
@property (nonatomic ,strong)NSString *jump_url;

@property (nonatomic ,assign)BOOL open;

// 活动图片地址
@property (nonatomic ,strong)NSString* url;

@end

NS_ASSUME_NONNULL_END
