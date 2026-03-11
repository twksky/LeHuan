//
//  GCHomeModuleService.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  首页组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@interface GCHomeModuleService : NSObject <MWAssetsProtocol>

/// 获取首页控制器
+ (UIViewController *)getHomeViewController;

+ (UIViewController *)getGCHomeDebugViewController;

+ (void)selectAppHomeVc;
@end

