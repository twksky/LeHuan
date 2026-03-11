//
//  GCUserDetailModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/25.
//

#import "GCUserDetailModel.h"
#import "TAUserModel.h"

@implementation GCUserDetailModel

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"user":[TAUserModel class],
        @"privacy" : [GCPrivacySetting class],
        @"intiLevel":[GCUserLevelModel class],
    };
}

@end
