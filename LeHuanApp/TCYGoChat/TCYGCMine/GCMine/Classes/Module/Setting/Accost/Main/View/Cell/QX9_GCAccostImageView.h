//
//  QX9_GCAccostImageView.h
//  GCMine
//
//  Created by twksky on 2025/3/21.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class GCAccostItemModel;

@interface QX9_GCAccostImageView : UIView

- (void)updateCellWithModel:(GCAccostItemModel *)model;

@end

NS_ASSUME_NONNULL_END
