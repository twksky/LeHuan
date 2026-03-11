//
//  GCUserDetailModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/25.
//

#import "GCUserDetailModel.h"
#import "GCUserModel.h"

@implementation GCUserDetailModel

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"user":[GCUserModel class],
        @"family":[GCFamilyModel class],
        @"guardian" : [GCGuardianModel class],
        @"privacy" : [GCPrivacySetting class],
        @"intiLevel":[GCUserLevelModel class],
        @"angel":[GCGuardAngelModel class],
    };
}

@end




@implementation GCGuardianModel

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{@"level":[GCGuardianLevelModel class]};
}




@end

@implementation GCGuardianLevelModel



@end

@implementation GCGuardianBecomeConditionModel

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{@"lv":[GCGuardianLevelModel class]};
}

@end


@implementation GCGuardAngelModel



@end
