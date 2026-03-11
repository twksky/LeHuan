//
//  GCVipBtnCell.h
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import <UIKit/UIKit.h>
#import "QX9_GCVipProductModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipBtnCell_MY7 : UITableViewCell

@property (nonatomic, copy) void (^purchaseAction)(void);
- (void)updateItems:(QX9_GCVipProductModel_MY7 *)model;




@end

NS_ASSUME_NONNULL_END
