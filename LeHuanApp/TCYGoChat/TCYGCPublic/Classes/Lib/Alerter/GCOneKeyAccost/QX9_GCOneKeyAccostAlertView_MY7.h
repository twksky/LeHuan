//
//  QX9_GCOneKeyAccostAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/7/11.
//

#import <UIKit/UIKit.h>

#import "QX9_GCOneKeyAccostModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCOneKeyAccostAlertView_MY7 : UIView

- (instancetype)initWithModel:(QX9_GCOneKeyAccostModel_MY7 *)model;


@end

@interface QX9_OneKeyUserCell_MY7 : UICollectionViewCell

- (void)updateItemsCell:(id)model;
@end


NS_ASSUME_NONNULL_END


