//
//  QX9_GCPermissionPhotos_MY7.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import <Foundation/Foundation.h>
#import "GCPermissionDef.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPermissionPhotos_MY7 : NSObject


+ (BOOL)authorized;


/// 写入权限
+ (BOOL)authorizedWritePermission;

///读写权限
+ (BOOL)authorizedReadWritePermission;


/**
 相册权限状态
 
 @return GCPermissionPhotoAuthStatus 同系统 PHAuthorizationStatus
 */
+ (GCPermissionPhotoAuthStatus)authorizationStatus;


/**
 相册权限状态，只写入

 @return GCPermissionPhotoAuthStatus 同系统 PHAuthorizationStatus
 */
+ (GCPermissionPhotoAuthStatus)authorizationStatus_OnlyWrite;




/// 获取读，写权限
/// @param completion 返回结果
+ (void)authorizeWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion;


/// 仅仅获取写权限,iOS14+有效,<iOS14,获取的还是写和读权限
/// @param completion 返回结果
+ (void)authorizeOnlyWriteWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion;

@end

NS_ASSUME_NONNULL_END
