//
//  GCHomeListModel.m
//  GCPublic
//
//  Created by pst on 2022/2/14.
//

#import "GCHomeListModel.h"
//#import "AFBrowserItem.h"

@implementation GCHomeListItemModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"user": [GCUserModel class],
    };
}


@end

@implementation GCHomeListModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items": [GCHomeListItemModel class],
    };
}

@end
