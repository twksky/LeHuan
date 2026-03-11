//
//  GCAirdropDetailModel.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/3/25.
//

#import "QX9_GCAirdropDetailModel_MY7.h"
#import "GCAirdropModel.h"

@implementation QX9_GCAirdropDetailRecordModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"recordId" : @"id",
    };
}


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"sender" : [GCUserModel class],
    };
}

@end


@implementation QX9_GCAirdropDetailReceiversModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"user" : [GCUserModel class],
    };
}

@end



@implementation QX9_GCAirdropDetailModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"info" : [GCAirdropItem class],
        @"record" : [QX9_GCAirdropDetailRecordModel_MY7 class],
        @"receivers" : [QX9_GCAirdropDetailReceiversModel_MY7 class],
    };
}

@end
