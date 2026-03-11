//
//  GCMessageExt.m
//  GCPublic
//
//  Created by alfie on 2022/5/5.
//

#import "TCYGCMessageExt.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCModuleService.h"
#import "GCGlobalConfigModel.h"

@implementation TCYGCMessageExt

/// 构造方法
+ (instancetype)extWithUser:(GCUserModel *)user {
    GCMessageExt *ext = GCMessageExt.new;
    ext.avatar = user.avatar;
    ext.nickname = user.nickname;
    ext.gender = user.gender;
    ext.familyRole = user.family.role;
    ext.wealthLevel = user.wealth.level;
    ext.charmLevel = user.charm.level;
    ext.nobleLevel = user.noble.nobleId;
    ext.nobleIcon = user.noble.icon;
    return ext;
}


#pragma mark - Getter
/// 获取贵族icon
- (NSString *)nobleIcon {
    if (!_nobleIcon && self.nobleLevel > 0) {
        GCNobleModel *model = [MWCache.globalConfig.nobleCfg getNobleWtihId:self.nobleLevel];
        _nobleIcon = model.icon;
    }
    return _nobleIcon;
}

/// 获取财富魅力等级Icon图片
- (UIImage *)levelIconImage {

    int level; NSString *levelIcon;
    if (self.gender == GCGenderTypeMale) {
        level = self.wealthLevel;
        levelIcon = @"wealthLevel";
    } else {
        level = self.charmLevel;
        levelIcon = @"charmLevel";
    }
    if (level < 1) return nil;
    if (level < 4) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@1", levelIcon]];
    if (level < 10) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@2", levelIcon]];
    if (level < 16) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@3", levelIcon]];
    if (level < 22) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@4", levelIcon]];
    if (level < 28) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@5", levelIcon]];
    if (level < 37) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@6", levelIcon]];
    if (level < 46) return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@7", levelIcon]];
    return [GCModuleService imageNamed:[NSString stringWithFormat:@"%@8", levelIcon]];
}

@end
