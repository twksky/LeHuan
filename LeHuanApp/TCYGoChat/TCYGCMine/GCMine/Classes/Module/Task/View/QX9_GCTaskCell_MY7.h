//
//  GCTaskCell.h
//  GCMine
//
//  Created by Yufei on 2022/2/22.
//
// 任务cell

#import <UIKit/UIKit.h>
#import "QX9_GCTaskListModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCTaskCell_MY7 : UITableViewCell

/// 前往任务
@property (nonatomic, copy) void(^goCompleteTaskBlk)(GCTaskIDType type, QX9_GCTaskItemModel_MY7 * taskItem);

/// 设置数据
/// @param model 数据
- (void)setCellData:(QX9_GCTaskItemModel_MY7 *)model;

/// 是否需要切底部圆角
- (void)setCornerCellIsCorner:(BOOL)isCorner;
@end

NS_ASSUME_NONNULL_END
