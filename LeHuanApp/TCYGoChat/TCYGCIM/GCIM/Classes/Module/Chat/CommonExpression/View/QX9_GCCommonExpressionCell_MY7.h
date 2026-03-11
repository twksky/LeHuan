//
//  GCCommonExpressionCell.h
//  GCIM
//
//  Created by xqh on 2022/2/12.
//

#import <UIKit/UIKit.h>
#import <MGSwipeTableCell/MGSwipeTableCell.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCCommonExpressionCell_MY7;
@protocol GCCommonExpressionCellDelegate <NSObject>

@optional;
- (void)commonExpressionCell:(QX9_GCCommonExpressionCell_MY7 *)cell deleteActionAtIndexPath:(NSIndexPath *)indexPath;

@end

@interface QX9_GCCommonExpressionCell_MY7 : MGSwipeTableCell

@property (nonatomic, weak) id<GCCommonExpressionCellDelegate> delegate;

- (void)updateWithContent:(NSString *)content indexPath:(NSIndexPath *)indexPath isReview:(BOOL)isReview;

@end

NS_ASSUME_NONNULL_END
