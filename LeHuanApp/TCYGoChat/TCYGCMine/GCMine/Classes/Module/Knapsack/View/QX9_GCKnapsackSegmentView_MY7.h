//
//  QX9_KnapsackSegmentVIew_MY7.h
//  GCMine
//
//  Created by Apple on 2023/7/10.
//

#import <UIKit/UIKit.h>

#define knapsackSegmentViewHeight 80

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCKnapsackSegmentModel_MY7;

@interface QX9_GCKnapsackSegmentView_MY7 : UIView

@property (nonatomic, copy) void(^itemClickBlk)(NSInteger index);

- (void)setSegmentIndex:(NSInteger)index;

@end


#pragma mark -segmentCell

@interface QX9_KnapsackSegmentCell_MY7 : UICollectionViewCell

- (void)updateItemsCell:(QX9_GCKnapsackSegmentModel_MY7 *)model;
@end
NS_ASSUME_NONNULL_END
