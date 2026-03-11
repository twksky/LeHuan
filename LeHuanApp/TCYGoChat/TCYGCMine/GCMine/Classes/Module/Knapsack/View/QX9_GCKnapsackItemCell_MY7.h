//
//  QX9_KnapsackItemCell_MY7.h
//  GCMine
//
//  Created by Apple on 2023/7/11.
//

#import <UIKit/UIKit.h>



NS_ASSUME_NONNULL_BEGIN
@class QX9_GCKnapsackCommonModel_MY7 , QX9_GCKnapsackGiftModel_MY7;

@interface QX9_GCKnapsackItemCell_MY7 : UICollectionViewCell

- (void)updateItems:(QX9_GCKnapsackCommonModel_MY7 *)model;

- (void)updateGiftItems:(QX9_GCKnapsackGiftModel_MY7 *)model;

@end

NS_ASSUME_NONNULL_END
