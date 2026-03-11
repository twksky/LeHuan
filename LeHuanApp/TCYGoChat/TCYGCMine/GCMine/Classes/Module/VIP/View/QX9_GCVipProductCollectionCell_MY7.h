//
//  GCVipProductCollectionCell.h
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import <UIKit/UIKit.h>

#import "QX9_GCVipProductModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipProductCollectionCell_MY7 : UICollectionViewCell

- (void)updateItems:(QX9_GCVipProductModel_MY7 *)model;

+ (CGFloat)cellHeight;


@end

NS_ASSUME_NONNULL_END
