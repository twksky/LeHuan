//
//  GCMineUserLabelModel.m
//  AFBrowser
//
//  Created by pst on 2022/2/8.
//

#import "QX9_GCMineUserLabelModel_MY7.h"

@implementation QX9_GCMineUserLabelItemModel_MY7
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"labelId" : @"id",
    };
}
@end

@implementation QX9_GCMineUserLabelModel_MY7

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{@"labels":[QX9_GCMineUserLabelItemModel_MY7 class]};
}
@end
