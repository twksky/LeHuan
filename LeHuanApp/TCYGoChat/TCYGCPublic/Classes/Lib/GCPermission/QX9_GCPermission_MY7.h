//
//  GCPermission.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import <Foundation/Foundation.h>
#import "GCPermissionDef.h"




/**
@brief  GCPermission
  eg.
  BOOL permiss =  [GCPermission authorizedWithType:indexPath.row];
  if (!permiss) {
     [GCPermission authorizeWithType:indexPath.row completion:^(BOOL granted, BOOL firstTime) {
                 失败->弹窗跳转到设置
     }];
  }

 */
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPermission_MY7 : NSObject

/**
 当前权限是否开启
 @param type GCPermissionType
 @return YES if Permission has been obtained,NO othersize
 */
+ (BOOL)authorizedWithType:(GCPermissionType)type;


/// 获取当前权限状态
/// @param type GCPermissionType
+ (int)authorizationStatusWithType:(GCPermissionType)type;

/**
 获取权限
 request permission and return status in main thread by block.
 execute block immediately when permission has been requested,else request permission and waiting for user to choose "Don't allow" or "Allow"

 @param type GCPermissionType
 @param completion May be called immediately if permission has been requested
 granted: YES if permission has been obtained, firstTime: YES if first time to request permission
 */
+ (void)authorizeWithType:(GCPermissionType)type completion:(void(^)(BOOL granted,BOOL firstTime))completion;

@end

NS_ASSUME_NONNULL_END
