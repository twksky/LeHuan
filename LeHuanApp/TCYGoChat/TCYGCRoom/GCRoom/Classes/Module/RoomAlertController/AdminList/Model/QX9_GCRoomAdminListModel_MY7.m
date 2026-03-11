//
//  GCRoomAdminListModel.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/24.
//

#import "QX9_GCRoomAdminListModel_MY7.h"

@implementation QX9_GCRoomAdminListModel_MY7
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"user": [GCUserModel class],
    };
}
@end


@implementation GCRoomAdminListItemsModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items": [QX9_GCRoomAdminListModel_MY7 class],
    };
}
@end


