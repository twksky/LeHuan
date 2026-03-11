//
//  QX9_GCAccostTextView.h
//  GCMine
//
//  Created by twksky on 2025/3/21.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class GCAccostItemModel;

@interface QX9_GCAccostTextView : UIView

- (void)updateCellWithModel:(GCAccostItemModel *)model;

@end

NS_ASSUME_NONNULL_END
