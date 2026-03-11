//
//  QX9_GCPermissionCamera_MY7.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPermissionCamera_MY7 : NSObject


+ (BOOL)authorized;


/// 相机权限状态
+ (AVAuthorizationStatus)authorizationStatus;


/// 获取相机权限
/// @param completion com
+ (void)authorizeWithCompletion:(void(^)(BOOL granted ,BOOL firstTime ))completion;

@end

NS_ASSUME_NONNULL_END
