//
//  GCApplicationProxy+Push.h
//  GCPublic
//
//  Created by alfie on 2022/3/7.
//
//  处理推送逻辑

#import "GCApplicationProxy.h"
#import "JPUSHService.h"

@interface GCApplicationProxy (Push)<JPUSHRegisterDelegate>

/// 启动MOPushSDK
- (void)registerPushSDK;

- (void)setAlias:(NSString *)alias;

- (void)deleteAlias;

- (void)setRegistrationId;

@end



