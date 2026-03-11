//
//  GCHistoryListTableViewCell.h
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//
//  谁看过我/我看过谁 cell
#import <UIKit/UIKit.h>
#import "QX9_GCHistoryListModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@protocol QX9_GCHistoryListTableViewCellDelegate_MY7 <NSObject>
// 点击搭讪/私信
-(void)didLikeOrChatWithModel:(QX9_GCHistoryListItemModel_MY7 *)model;
@end
@interface QX9_GCHistoryListTableViewCell_MY7 : UITableViewCell

/** 数据 */
@property (nonatomic, strong) QX9_GCHistoryListItemModel_MY7 *model;
/** delegate */
@property (nonatomic, weak) id <QX9_GCHistoryListTableViewCellDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
