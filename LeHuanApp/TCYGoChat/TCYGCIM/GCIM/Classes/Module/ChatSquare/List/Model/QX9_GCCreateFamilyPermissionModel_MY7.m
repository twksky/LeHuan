//
//  GCCreateFamilyPermissionModel.m
//  GCIM
//
//  Created by Yufei on 2022/2/12.
//

#import "QX9_GCCreateFamilyPermissionModel_MY7.h"

@implementation QX9_GCCreateFamilyPermissionModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"wealth" : [GCFamilyLevelModel class],
             @"charm" : [GCFamilyLevelModel class],
    };
}
@end
