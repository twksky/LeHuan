//
//  GCAuctionModel.m
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//

#import "QX9_GCAuctionModel_MY7.h"
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCDataSource.h>

@implementation QX9_GCAuctionModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"reserve" : @"basePriceGift",};
}


+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"bidders" : [GCAuctionBidderModel class],
        @"reserve" : [GCAuctionReserveModel class],
    };
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"gift"];
}

- (GCGiftModel *)gift {
    if (!_gift && self.reserve.giftId) {
       _gift = [GCCommonDatabase getGiftWithGid:self.reserve.giftId];
    }
    return _gift;
}

+ (QX9_GCAuctionModel_MY7 *)modelWithReserve:(GCAuctionReserveModel *)reserve {
    QX9_GCAuctionModel_MY7 *model = [QX9_GCAuctionModel_MY7 new];
    model.reserve = reserve;
    return model;
}

@end


@implementation GCAuctionBidderModel

@end


@implementation GCAuctionReserveModel

@end
