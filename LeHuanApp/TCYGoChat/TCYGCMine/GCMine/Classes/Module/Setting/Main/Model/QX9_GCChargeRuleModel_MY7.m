//
//  GCChargeRuleModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/7.
//

#import "QX9_GCChargeRuleModel_MY7.h"


@implementation QX9_GCChargeRuleModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"msg" : [GCChargeRuleItem class],
        @"voice" : [GCChargeRuleItem class],
        @"video" : [GCChargeRuleItem class],
        @"intim" : [ChargeIntimRule class],
        
    };
}


@end

@implementation GCChargeRuleItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"ruleId" : @"id",
        @"defaultItem" : @"default",
    };
}

@end


@implementation ChargeIntimRule

@end
