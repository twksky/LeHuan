//
//  GCExchangeRecordCell.h
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//
// 提现清单

#import <UIKit/UIKit.h>
#import "QX9_GCPointRecordModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCExchangeRecordCell_MY7 : UITableViewCell

/// 去用户详情页面
@property (nonatomic, copy) void(^goUserInfoBlk)(int64_t userId);
/// 显示记录详情回调
@property (nonatomic, copy) void(^showRecordDetailHandler)(NSString* recordId);


- (void)setCellData:(QX9_GCPointRecordItem_MY7 *)data;

@end

NS_ASSUME_NONNULL_END
