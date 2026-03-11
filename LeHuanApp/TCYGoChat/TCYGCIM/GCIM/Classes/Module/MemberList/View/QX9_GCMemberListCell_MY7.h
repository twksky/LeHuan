//
//  GCMemberListCell.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//
// 成员列表cell

#import <UIKit/UIKit.h>
#import "QX9_GCMemberListCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMemberListCell_MY7 : UITableViewCell
//cellItem
@property (nonatomic, strong) QX9_GCMemberListCellItem_MY7 *item;

/// 根据item刷新cell
/// @param item item
- (void)reloadWithItem:(QX9_GCMemberListCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
