//
//  GCAuthListModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/21.
//

#import "TCYGCAuthListModel.h"

@implementation TCYGCAuthListModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"idCard" : @"id",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"phone" : [GCAuthItemModel class],
             @"idCard" : [GCAuthItemModel class],
             @"face" : [GCAuthItemModel class],
             @"voice" : [GCAuthItemModel class],
    };
}

@end

@implementation GCAuthItemModel



@end
