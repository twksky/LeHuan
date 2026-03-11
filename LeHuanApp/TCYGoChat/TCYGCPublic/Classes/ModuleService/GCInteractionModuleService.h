//
//  GCInteractionModuleService.h
//  GCPublic
//
//  Created by alfie on 2022/7/5.
//
//  互动交友模块 组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

@interface GCInteractionModuleService : NSObject <MWAssetsProtocol>

/// 获取互动交友控制器
+ (UIViewController *)getInteractionViewController;

/// 视频推荐申请流程调整
+ (void)jump2ApplyVideoRecommendController:(UIViewController *)fromCtl;

/// 获取申请视频推荐页面
/// @param isReSubmitMode 是否为重新提交模式
+ (UIViewController *)getVideoRecommendViewController:(BOOL)isReSubmitMode;

@end

