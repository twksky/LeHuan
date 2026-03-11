//
//  GCWithdrawListModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCWithdrawListModel_MY7.h"

@implementation QX9_GCWithdrawListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"items" : [QX9_GCWithdrawItemModel_MY7 class],
    };
}

@end

@implementation QX9_GCWithdrawItemModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"productId" : @"id"};
}

@end
