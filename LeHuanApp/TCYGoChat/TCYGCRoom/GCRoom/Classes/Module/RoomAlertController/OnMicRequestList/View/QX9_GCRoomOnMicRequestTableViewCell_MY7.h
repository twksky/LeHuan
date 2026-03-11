//
//  GCRoomOnMicRequestTableViewCell.h
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//
// 申请上麦列表cell

#import <UIKit/UIKit.h>
#import "QX9_GCRoomOnMicRequestTableViewCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomOnMicRequestTableViewCell_MY7 : UITableViewCell
// item
@property (nonatomic, strong) QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item;

/// 刷新
- (void)reloadCellWithItem:(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *)item;
@end

NS_ASSUME_NONNULL_END
