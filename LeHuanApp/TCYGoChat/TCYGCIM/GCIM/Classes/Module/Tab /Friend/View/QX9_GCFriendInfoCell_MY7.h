//
//  GCFriendInfoCell.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/14.
//
//  消息-好友-好友cell

#import <UIKit/UIKit.h>
#import "QX9_GCFriendInfoCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFriendInfoCell_MY7 : UITableViewCell

@property (nonatomic, strong) QX9_GCFriendInfoCellItem_MY7 *item;
/// 通过item刷新cell
/// @param item item
- (void)reloadCellWithItem:(QX9_GCFriendInfoCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
