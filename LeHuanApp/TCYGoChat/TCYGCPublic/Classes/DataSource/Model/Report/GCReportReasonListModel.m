//
//  GCReportReasonListModel.m
//  AFBrowser
//
//  Created by pst on 2022/2/21.
//

#import "GCReportReasonListModel.h"

@implementation GCReportReasonListItemModel
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"reasonId" : @"id",
    };
}
@end

@implementation GCReportReasonListModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items": [GCReportReasonListItemModel class],
    };
}
@end
