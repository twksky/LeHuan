//
//  GCRoomTabListModel.m
//  Pods
//
//  Created by HuanZheng on 2022/6/21.
//

#import "QX9_GCRoomTabListModel_MY7.h"

@implementation QX9_GCRoomTabListItemModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCRoomTabListItemModel_MY7 new], roomId): @"id",
    };
}

@end

@implementation QX9_GCRoomTabListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCRoomTabListModel_MY7 new], roomList): QX9_GCRoomTabListItemModel_MY7.class,
    };
}

@end
