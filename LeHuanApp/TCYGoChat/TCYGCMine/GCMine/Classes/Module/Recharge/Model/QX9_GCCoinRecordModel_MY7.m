//
//  GCCoinRecordModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//

#import "QX9_GCCoinRecordModel_MY7.h"

@implementation QX9_GCCoinRecordModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"records" : [GCCoinRecordItem class],
    };
}

@end


@implementation GCCoinRecordItem


@end

@implementation GCRecordUserInfoModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"userId" : @"id",
    };
}

@end
