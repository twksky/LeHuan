//
//  MWCache+AppGroup.m
//  GCPublic
//
//  Created by apple on 2022/3/9.
//

#import "MWCache+AppGroup.h"


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (AppGroup)

/// app应用角标
//MWCACHE_VALUE_IMPLEMENTATION(int64_t, appBadge, @"u://gochat.appBadge?group=group.com.mostone")
MWCACHE_VALUE_IMPLEMENTATION(int64_t, appBadge, @"u://LH.appBadge?group=group.com.oversea")

@end

#pragma clang diagnostic pop
