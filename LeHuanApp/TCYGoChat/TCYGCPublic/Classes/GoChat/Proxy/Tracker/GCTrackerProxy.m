//
//  GCTrackerProxy.m
//  GCPublic
//
//  Created by xqh on 2022/2/19.
//

#import "GCTrackerProxy.h"
#import "GCDefines_Main.h"

@implementation GCTrackerProxy

#pragma mark - 单例
+ (instancetype)defaultProxy {
    static GCTrackerProxy *proxy;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        proxy = GCTrackerProxy.new;

    });
    return proxy;
}


+ (void)registTrackerLaunchOptions:(NSDictionary *)launchOptions {
    // SensorsAnalyticsSDK 已移除
}



@end
