//
//  GCLocationManager.h
//  AFBrowser
//
//  Created by pst on 2022/2/18.
//
//  高德定位管理类
#import <Foundation/Foundation.h>
#import <AMapLocationKit/AMapLocationKit.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLocationManager_MY7 : NSObject
- (instancetype)new __attribute__((unavailable("new not available, call shareInstance instead")));
- (instancetype)init __attribute__((unavailable("new not available, call shareInstance instead")));

+ (instancetype)shareInstance;

// 停止定位
- (void)stopLocation;

/**
 *  开始单次定位
 *  isUpdate: 是否需要更新定位信息到服务器（目前需要更新的点：1、首次获取权限时；2、启动app时；3、个人中心点击资料预览时）
 */
-(void)startSingleLocationWithIsUpdateServer:(BOOL)isUpdate completionBlock:(AMapLocatingCompletionBlock)completionBlock;
@end

NS_ASSUME_NONNULL_END
