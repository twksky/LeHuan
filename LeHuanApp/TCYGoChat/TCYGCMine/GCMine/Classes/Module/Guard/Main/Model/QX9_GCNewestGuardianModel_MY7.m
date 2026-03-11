//
//  GCNewestGuardianModel.m
//  GCMine
//
//  Created by pst on 2022/3/10.
//

#import "QX9_GCNewestGuardianModel_MY7.h"
#import <GCPublic/GCUserModel.h>

@implementation QX9_GCNewestGuardianModel_MY7
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"guardian" : @"newGuardian",
    };
}
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"guardian": [GCGuardianModel class],
    };
}
@end
