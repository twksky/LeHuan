//
//  GCTaskListModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/22.
//

#import "QX9_GCTaskListModel_MY7.h"

@implementation QX9_GCTaskListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"newbie" : [QX9_GCTaskItemModel_MY7 class],
             @"daily" : [QX9_GCTaskItemModel_MY7 class],
    };
}

@end

@implementation QX9_GCTaskItemModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"taskId" : @"id",
        @"showPoint" : @"newPoint" ,
    };
}

@end
