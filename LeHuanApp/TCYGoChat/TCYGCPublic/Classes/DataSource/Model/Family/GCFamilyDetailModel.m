//
//  GCFamilyDetailModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//

#import "GCFamilyDetailModel.h"

@implementation GCFamilyDetailModel
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"inFamily" : @"in",
    };
}
+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        
        @"info" : [GCFamilyModel class],
        @"leader" : [GCFamilyMemberModel class],
        @"members" : [GCFamilyMemberModel class],
    };
}


@end


@implementation GCFamilyMemberModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"memberId" : @"id",};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"info" : [GCUserModel class],
        @"noble" : [GCNobleModel class],
        @"wealth" : [GCUserLevelModel class],
        @"charm" : [GCUserLevelModel class],
        @"permission" : [GCFamilyPermission class]
    };
}

@end

@implementation GCFamilyPermission

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"isPublic" : @"public",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"joinCondition" : [GCFamilyJoinCondition class],
      
    };
}


@end

@implementation GCFamilyJoinCondition



@end

