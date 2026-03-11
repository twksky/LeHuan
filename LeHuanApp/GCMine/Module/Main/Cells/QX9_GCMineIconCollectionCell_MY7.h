//
//  QX9_GCMineIconCollectionCell_MY7.h
//  GCMine
//
//  Created by Apple on 2024/1/23.
//

#import <UIKit/UIKit.h>

@class QX9_GCMineOperationItem_MY7;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineIconCollectionCell_MY7 : UICollectionViewCell
+ (CGFloat)itemHeight;


- (void)updateCellWithData:(QX9_GCMineOperationItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
