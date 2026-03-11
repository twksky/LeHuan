//
//  GCCoinRecordCell.h
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//
// 收支cell

#import <UIKit/UIKit.h>
#import "QX9_GCCoinRecordModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCoinRecordCell_MY7 : UITableViewCell

- (void)setCellData:(GCCoinRecordItem *)data;

/// 去用户详情页面
@property (nonatomic, copy) void(^goUserInfoBlk)(int64_t userId);

@end

NS_ASSUME_NONNULL_END
