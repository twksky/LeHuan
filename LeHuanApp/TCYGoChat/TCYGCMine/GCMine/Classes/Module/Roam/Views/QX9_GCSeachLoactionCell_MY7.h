//
//  GCSeachLoactionCell.h
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCSearchLoactionModel_MY7;

@interface QX9_GCSeachLoactionCell_MY7 : UITableViewCell

- (void)updateCellData:(QX9_GCSearchLoactionModel_MY7 *)model keyword:(NSString *)keyword;

@end

NS_ASSUME_NONNULL_END
