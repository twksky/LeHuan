//
//  GCUserInfoModel.m
//  GCMine
//
//  Created by pst on 2022/3/4.
//

#import "GCUserInfoModel.h"

@implementation GCUserInfoFinishModel

@end

@implementation GCUserInfoModel
+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"user":[TAUserModel class],
        @"complete":[GCUserInfoFinishModel class],
        @"intro":[GCUserInfoFinishModel class],
        @"avatar":[GCUserInfoFinishModel class],
        @"voice":[GCUserInfoFinishModel class],
    };
}
@end
