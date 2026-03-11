//
//  GCSettingItemModel.m
//  GCMine
//
//  Created by Yufei on 2022/1/21.
//

#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCSettingCell_MY7.h"
#import "QX9_GCChargeSettingCell_MY7.h"
#import "QX9_GCAutoHeightSettingCell_MY7.h"
#import "QX9_GCTitleSettingCell_MY7.h"
@implementation QX9_GCSettingCellItemModel_MY7

- (void)setContent:(NSString *)content {
    _content = content;
    if (_chargeCell) {
        [_chargeCell loadCellDate:self];
    }
    if (_cell) {
        [self.cell loadCellDate:self];
    }
    if (_autoHeightCell) {
        [self.autoHeightCell loadCellDate:self];
    }
    if (_titleCell) {
        [self.autoHeightCell loadCellDate:self];
    }
    
}

@end

@implementation QX9_GCSettingCellSwitchItemModel_MY7


@end


