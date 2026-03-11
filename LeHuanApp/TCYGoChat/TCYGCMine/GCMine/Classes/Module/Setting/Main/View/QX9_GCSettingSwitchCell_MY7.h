//
//  GCSettingSwitchCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/19.
//

#import <UIKit/UIKit.h>
#import "GCSettingCellOfInterface.h"
#import "QX9_GCCommonSwitchView_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSettingSwitchCell_MY7 : UITableViewCell<GCSettingCellOfInterface>

/// 开关按钮
@property (nonatomic, strong,readonly) QX9_GCCommonSwitchView_MY7 * openView;

@end

NS_ASSUME_NONNULL_END
