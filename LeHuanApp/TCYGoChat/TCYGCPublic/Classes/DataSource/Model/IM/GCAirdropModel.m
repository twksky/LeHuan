//
//  GCAirdropModel.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/3/25.
//

#import "GCAirdropModel.h"

#pragma mark - 🌺🌺 空投列表模型
@implementation GCAirdropModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"items" : [GCAirdropItem class],
    };
}

@end


#pragma mark - 🌺🌺 空投Item模型
@implementation GCAirdropItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"airdropId" : @"id",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"items" : [GCAirdropGiftItem class],
    };
}

@end


#pragma mark - 🌺🌺 空投礼物模型
@implementation GCAirdropGiftItem



@end



#pragma mark - 🌺🌺 空投队列模型
@implementation GCAirDropQueueModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"eventId" : @"id",
        @"airDropId" : @"airdropId",
    };
}

@end
