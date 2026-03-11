//
//  QX9_GCHomeEnterCollectionCell_MY7.h
//  GCHome
//
//  Created by Apple on 2023/12/4.
//

#import <UIKit/UIKit.h>


NS_ASSUME_NONNULL_BEGIN
@class GCGlobalConfigIndexItem;

@interface QX9_GCHomeEnterCollectionCell_MY7 : UICollectionViewCell
-(void)updateWithModel:(GCGlobalConfigIndexItem *)model;
- (void)updateVisiteView:(NSArray *)array;
@end

NS_ASSUME_NONNULL_END
