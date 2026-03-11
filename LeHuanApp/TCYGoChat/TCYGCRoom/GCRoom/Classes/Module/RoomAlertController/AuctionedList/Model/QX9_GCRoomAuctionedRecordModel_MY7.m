//
//  GCRoomAuctionedRecordModel.m
//  GCRoom
//
//  Created by pst on 2022/6/23.
//

#import "QX9_GCRoomAuctionedRecordModel_MY7.h"

@implementation QX9_GCRoomAuctionedRecordListModel_MY7
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"user": [GCUserModel class],
    };
}
@end

@implementation QX9_GCRoomAuctionedRecordModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"record": [QX9_GCRoomAuctionedRecordListModel_MY7 class],
    };
}

@end
