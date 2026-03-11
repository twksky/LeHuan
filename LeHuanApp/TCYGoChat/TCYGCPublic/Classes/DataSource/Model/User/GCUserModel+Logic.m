//
//  GCUserModel+Logic.m
//  GCPublic
//
//  Created by alfie on 2022/4/20.
//

#import "GCUserModel+Logic.h"
#import "GCModuleService.h"

@implementation GCUserModel (Logic)

#pragma mark - 获取财富魅力等级Icon图片
- (UIImage *)levelIconImage {

    int level; NSString *levelIcon;
    if (self.gender == GCGenderTypeMale) {
        level = self.wealth.level;
        levelIcon = @"wealthLevel";
    } else {
        level = self.charm.level;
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
