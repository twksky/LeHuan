//
//  GCSettingModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/7.
//

#import "GCSettingModel.h"
#import <GCPublic/QX9_GCPermission_MY7.h>

@implementation GCSettingModel


+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"charge" : [GCChargeSettingModel class],
        @"beauty" : [GCBeautySettingModel class],
        @"noble" : [GCNobleSettingModel class],
        @"privacy" : [GCPrivacySettingModel class],
        @"common" : [GCCommonSettingModel class],
        @"nty" : [GCNotiSettingModel class],
    };
}

- (GCNotiSettingModel *)nty {
    if (!_nty) {
        _nty = GCNotiSettingModel.new;
    }
    return _nty;
}

@end

@implementation GCChargeSettingModel

@end

@implementation GCBeautySettingModel

@end

@implementation GCNobleSettingModel

@end

@implementation GCPrivacySettingModel

@end

@implementation GCCommonSettingModel

@end

@implementation GCNotiSettingModel


/// 获取是否打开系统通知
- (BOOL)getNewMsgSwitch {
    static int newMsgSwitch = -1;
    if (newMsgSwitch == -1) {
        newMsgSwitch = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Push];
    }
    return newMsgSwitch;
}

@end


// 缘分状态获取

@implementation GCFateVideoSettingModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"isOpen" : @"switch",
    };
}



@end
