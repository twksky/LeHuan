//
//  QX9_GCPermissionMicro_MY7.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import <Foundation/Foundation.h>
#import "GCPermissionDef.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPermissionMicro_MY7 : NSObject

+ (BOOL)authorized;

/**
 permission status
 @return status
 */
+ (GCPermissionAudioRecordStatus)authorizationStatus;

///获取麦克风权限
+ (void)authorizeWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion;

@end

NS_ASSUME_NONNULL_END
