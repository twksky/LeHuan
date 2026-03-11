//
//  GCAccostListModel.m
//  AFBrowser
//
//  Created by pst on 2022/5/13.
//

#import "TCYGCAccostListModel.h"


@implementation TCYGCAccostItemModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"rId" : @"id"};
}


@end


@implementation GCAccostListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"pickup": [GCAccostItemModel class],
    };
}

@end
