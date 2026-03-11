//
//  GCAudioRommOnlineTableViewCell.h
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import <UIKit/UIKit.h>
#import "QX9_GCAudioRoomOnlineTableViewCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRommOnlineTableViewCell_MY7 : UITableViewCell
//item
@property (nonatomic, strong) QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *item;

/// 刷新
- (void)reloadCellWithItem:(QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *)item;
@end

NS_ASSUME_NONNULL_END
