//
//  GCIntimacyModel.m
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//

#import "QX9_GCIntimacyModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCIntimacyModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{@"intimacyLevelConfigs": [QX9_GCIntimacyItemModel_MY7 class]};
}

@end

@implementation QX9_GCIntimacyItemModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"desc" : @"describe"};
}

@end

