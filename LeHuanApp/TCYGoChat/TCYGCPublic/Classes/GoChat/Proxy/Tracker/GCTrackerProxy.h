//
//  GCTrackerProxy.h
//  GCPublic
//
//  Created by xqh on 2022/2/19.
//

#import <Foundation/Foundation.h>

@interface GCTrackerProxy : NSObject

/// 单例
+ (instancetype)defaultProxy;


+ (void)registTrackerLaunchOptions:(NSDictionary *)launchOptions;

@end

