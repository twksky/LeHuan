//
//  GCPointRecordModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCPointRecordModel_MY7.h"

@implementation QX9_GCPointRecordModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"records" : [QX9_GCPointRecordItem_MY7 class],
    };
}

@end


@implementation QX9_GCPointRecordItem_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"showPoint" : @"newPoint",
        @"showBalance" : @"newBalance",
    };
}
@end

@implementation QX9_GCPointRecordUserInfoModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"userId" : @"id",
    };
}
 
@end

@implementation QX9_GCWithdrawalDetailModel_MY7

@end

@implementation QX9_GCWithdrawalModel_MY7

@end
