//
//  QX9_GCKnapsackCommonModel_MY7.m
//  GCMine
//
//  Created by Apple on 2023/7/12.
//

#import "QX9_GCKnapsackCommonModel_MY7.h"

@implementation QX9_GCKnapsackCommonModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"vip" : [QX9_GCKnapsackVipModel_MY7 class],
        @"item": [QX9_GCKnapsackPropModel_MY7 class],
        @"gift":[QX9_GCKnapsackGiftModel_MY7 class],
        @"decoration": [QX9_GCKnapsackDecorationModel_MY7 class],
    };
}

@end



@implementation QX9_GCKnapsackVipModel_MY7



@end

@implementation QX9_GCKnapsackPropModel_MY7



@end


@implementation QX9_GCKnapsackGiftModel_MY7



@end


@implementation QX9_GCKnapsackDecorationModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"decorationId" : @"id"};
}

@end

@implementation QX9_GCKnapsackResponseData_MY7


+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"item" :[QX9_GCKnapsackCommonModel_MY7 class],
    };
}


@end
