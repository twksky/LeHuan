//
//  QX9_GCPermissionMediaLibrary_MY7.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import <Foundation/Foundation.h>
#import "GCPermissionDef.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPermissionMediaLibrary_MY7 : NSObject


+ (BOOL)authorized;

/**
 MediaLibrary permission status

 */
+ (GCPermissionMediaStatus)authorizationStatus;

+ (void)authorizeWithCompletion:(void(^)(BOOL granted, BOOL firstTime))complection;


@end

NS_ASSUME_NONNULL_END
