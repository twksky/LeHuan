//
//  GCRechargeOrderPreModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//

#import "GCRechargeOrderPreModel.h"

@implementation GCRechargeOrderPreModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"wechatParam" : [GCRCWechatResult class],
    };
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"alpResult" : @"alipayResult",};
}


@end


@implementation GCRCWechatResult



@end
