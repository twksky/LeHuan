//
//  GCAccostTableViewCell.h
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//
//  文字/语音搭讪语cell
#import <UIKit/UIKit.h>
@class GCAccostItemModel;
NS_ASSUME_NONNULL_BEGIN

/** protocol */
@protocol GCAccostTableViewCellDelegate <NSObject>

@optional

/** 点击气泡背景 */
- (void)didTipBgViewActionWithModel:(GCAccostItemModel *)model;

@end

@interface TCYGCAccostTableViewCell : UITableViewCell

/* model */
@property(nonatomic,strong)GCAccostItemModel *model;

/** delegate */
@property (nonatomic, weak) id <GCAccostTableViewCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
