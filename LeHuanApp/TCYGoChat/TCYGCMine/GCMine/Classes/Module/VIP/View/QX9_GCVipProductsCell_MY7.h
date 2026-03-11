//
//  GCVipProductsCell.h
//  GCMine
//
//  Created by Apple on 2023/4/6.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipProductsCell_MY7 : UITableViewCell

- (void)updateItems:(NSMutableArray *)dataArray;

@property (nonatomic ,copy) void (^updateIndex)(NSInteger index);

+ (CGFloat)cellHeight;
@end

NS_ASSUME_NONNULL_END
