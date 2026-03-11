//
//  GCFamilyModel.m
//  GCIM
//
//  Created by Yufei on 2022/2/9.
//

#import "GCFamilyModel.h"
//#import <GCPublic/GCDefines_Notification.h>
#import <GCPublic/GCPublic.h>

@implementation GCFamilyModel

- (instancetype)init
{
    self = [super init];
    if (self) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(reciveFamilyUpdate:) name:GCNotification_DidReceivedFamilyUpdate object:nil];
    }
    return self;
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"familyId" : @"id",};
}

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{@"level":[GCFamilyLevelModel class]};
}


- (void)reciveFamilyUpdate:(NSNotification *)noti {
    GCFamilyModel *model = noti.object;
    if (model && model.familyId == self.familyId) {
      [self yy_modelSetWithJSON:model.yy_modelToJSONString];
    }
}

@end

@implementation GCFamilyLevelModel



@end

@implementation GCFamilyJoinReward


@end
