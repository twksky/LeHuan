//
//  GCLoginModuleService.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  登录组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@interface GCLoginModuleService : NSObject <MWAssetsProtocol>

/// 获取登录控制器
+ (UIViewController *)getLoginViewController;

/// 获取登录控制器
+(UIViewController *)getFinishVCWithUserModel:(GCUserModel *)userModel;
@end

