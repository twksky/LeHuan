//
//  GCHistoryListModel.m
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//

#import "QX9_GCHistoryListModel_MY7.h"

@implementation QX9_GCHistoryListItemModel_MY7
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"user": [GCUserModel class],
    };
}
@end

@implementation QX9_GCHistoryListModel_MY7
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items": [QX9_GCHistoryListItemModel_MY7 class],
    };
}
@end
