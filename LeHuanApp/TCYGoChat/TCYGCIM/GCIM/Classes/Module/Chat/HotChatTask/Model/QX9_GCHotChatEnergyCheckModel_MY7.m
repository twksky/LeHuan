//
//  GCHotChatEnergyCheckModel.m
//  GCIM
//
//  Created by pst on 2022/4/19.
//

#import "QX9_GCHotChatEnergyCheckModel_MY7.h"

@implementation QX9_GCHotChatEnergyCheckModel_MY7
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"audioMute" : @"audioIsDnd",
        @"videoMute" : @"videoIsDnd",
        @"localEnergy" : @"energyAsset",
        @"audioEnergy" : @"audioCallPerMinuteCostEnergy",
        @"videoEnergy" : @"videoCallPerMinuteCostEnergy",
        @"isGuardEachOther" : @"isTogetherGuard",
    };
}
@end
