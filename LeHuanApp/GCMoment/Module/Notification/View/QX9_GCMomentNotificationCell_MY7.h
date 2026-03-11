//
//  GCMomentNotificationCell.h
//  Pods
//
//  Created by HuanZheng on 2022/2/22.
//
// 通知列表cell

#import <UIKit/UIKit.h>

@class QX9_GCMomentNotificationModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentNotificationCell_MY7 : UITableViewCell

/// 刷新cell数据
- (void)reloadCellWithModel:(QX9_GCMomentNotificationModel_MY7 *)model;
@end

NS_ASSUME_NONNULL_END
