//
//  GCHotChatEnergyRecordModel.m
//  GCIM
//
//  Created by pst on 2022/4/15.
//

#import "QX9_GCHotChatEnergyRecordModel_MY7.h"


@implementation QX9_GCHotChatEnergyRecordModel_MY7


//+ (NSDictionary *)modelCustomPropertyMapper {
//    return @{
//        @"energyChangeType" : @"EnergyChangeType",
//        @"targetId" : @"TargetId",
//        @"targetNickname" : @"TargetNickname",
//        @"energy" : @"Energy",
//        @"creatTime" : @"CreatTime",
//    };
//}


@end

@implementation GCHotChatEnergyRecordListModel

//
//+ (NSDictionary *)GCHotChatEnergyRecordListModel {
//    return @{
//        @"energyRecord" : @"EnergyRecord",
//    };
//}
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{@"energyRecord" : [QX9_GCHotChatEnergyRecordModel_MY7 class],
    };
}

@end

