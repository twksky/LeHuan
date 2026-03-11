//
//  GCModuleService.h
//  AFBrowser
//
//  Created by apple on 2022/1/6.
//
//  全局组件服务

#import <Foundation/Foundation.h>
#import "GCGiftModuleService.h"
#import "GCHomeModuleService.h"
#import "GCIMModuleService.h"

#import "GCMineModuleService.h"
#import "GCMomentModuleService.h"
#import "GCReportModuleService.h"

#import "GCRtcModuleService.h"

@class TZImagePickerController;

@interface GCModuleService : NSObject <MWAssetsProtocol>

+ (void)lh_dele;

/// 当前登录用户Id
+ (NSString *)userId;

+ (int64_t)serverTimestamp;

/// 获取自定义UI图片选择器
/// @param maxCount 选择图片或者视频的最大数
/// @param delegate 代理必须实现 TZImagePickerControllerDelegate
/// @param completion 获取图片选择器回调，没有权限的情况下为空
+ (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id _Nonnull)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion;


@end


