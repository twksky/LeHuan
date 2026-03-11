//
//  GCVipPrivilegeCollectionViewCell.h
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import <UIKit/UIKit.h>
#import "QX9_GCVipPrivilegeModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipPrivilegeCollectionViewCell_MY7 : UICollectionViewCell
- (void)updateItem:(QX9_GCVipPrivilegeModel_MY7 *)model;
+ (CGFloat)itemHeight;

@end

NS_ASSUME_NONNULL_END
