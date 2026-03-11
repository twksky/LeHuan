//
//  GCVersionCheckModel.m
//  GCPublic
//
//  Created by pst on 2022/3/3.
//

#import "GCVersionCheckModel.h"

@implementation GCVersionModel

@end

@implementation GCVersionCheckModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"version": [GCVersionModel class],
    };
}

@end
