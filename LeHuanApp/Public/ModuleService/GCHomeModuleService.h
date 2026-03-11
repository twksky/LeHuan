//
//  GCHomeModuleService.h
//  AFBrowser
//
//  Created by apple on 2022/1/6.
//
//  首页组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>
#import "GCPublic.h"

@interface GCHomeModuleService : NSObject <MWAssetsProtocol>

/// 获取首页控制器
+ (UIViewController *)getHomeViewController;

+ (void)selectAppHomeVc;
@end

