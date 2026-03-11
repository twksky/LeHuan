//
//  GCAirDropDetailTableViewCell.h
//  AFBrowser
//
//  Created by pst on 2022/3/23.
//
//  空投详情cell
#import <UIKit/UIKit.h>
#import "QX9_GCAirdropDetailModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

/** protocol */
@protocol GCAirDropDetailTableViewCellDelegate <NSObject>

@optional

/** 跳转用户详情 */
- (void)didJumpUserDetailWithUserId:(int64_t)userId;

@end

@interface QX9_GCAirDropDetailTableViewCell_MY7 : UITableViewCell

/* data */
@property(nonatomic,strong)QX9_GCAirdropDetailReceiversModel_MY7 *model;

/** delegate */
@property (nonatomic, weak) id <GCAirDropDetailTableViewCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
