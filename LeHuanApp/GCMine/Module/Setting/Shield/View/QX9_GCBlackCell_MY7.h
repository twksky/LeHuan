//
//  GCBlackCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/29.
//
// 黑名单cell

#import <UIKit/UIKit.h>
#import "QX9_GCBlackUserListModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBlackCell_MY7 : UITableViewCell


/// 设置数据
/// @param item 数据
- (void)setCellData:(GCBlackUserItem *)item;

@end

NS_ASSUME_NONNULL_END
