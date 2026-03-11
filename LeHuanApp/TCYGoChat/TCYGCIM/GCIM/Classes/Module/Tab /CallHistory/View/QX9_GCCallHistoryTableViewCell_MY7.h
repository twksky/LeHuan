//
//  GCCallHistoryTableViewCell.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/5/10.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCMessage.h>

NS_ASSUME_NONNULL_BEGIN

/** protocol */
@protocol GCCallHistoryTableViewCellDelegate <NSObject>

@optional

/** 长按事件 */
- (void)cell_longPressWithModel:(GCMessage *)msgModel;

@end

@interface QX9_GCCallHistoryTableViewCell_MY7 : UITableViewCell

/** delegate */
@property (nonatomic, weak) id <GCCallHistoryTableViewCellDelegate> delegate;

/* model */
@property(nonatomic,strong)GCMessage *msgModel;

@end

NS_ASSUME_NONNULL_END
