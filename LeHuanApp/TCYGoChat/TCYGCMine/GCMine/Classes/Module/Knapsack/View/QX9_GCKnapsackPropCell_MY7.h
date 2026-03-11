//
//  QX9_KnapsackPropCell_MY7.h
//  GCMine
//
//  Created by Apple on 2023/7/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class QX9_GCKnapsackPropModel_MY7;

@interface QX9_GCKnapsackPropCell_MY7 : UITableViewCell

@property (nonatomic, copy) void (^rightBtnHandler)(id model);

@property (nonatomic, copy) void (^openHandler)(QX9_GCKnapsackPropModel_MY7 *model);

- (void)updateItem:(QX9_GCKnapsackPropModel_MY7 *)model;
@end

NS_ASSUME_NONNULL_END
