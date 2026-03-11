//
//  GCFamilyRecListModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//

#import "QX9_GCFamilyRecListModel_MY7.h"

@implementation QX9_GCFamilyRecListModel_MY7


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"recommends" : [GCFamilyRecItem class],
    };
}

@end

@implementation GCFamilyRecItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"familyId" : @"id",
    };
}

@end
