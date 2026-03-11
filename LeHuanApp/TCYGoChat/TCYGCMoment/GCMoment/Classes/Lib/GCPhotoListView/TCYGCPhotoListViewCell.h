//
//  GCPhotoListViewCell.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//
// 动态-图片列表-图片cell

#import <UIKit/UIKit.h>

@class GCPhotoListCellItem;

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCPhotoListViewCell : UICollectionViewCell
//cellItem
@property (nonatomic, strong) GCPhotoListCellItem *item;
/// 通过item刷新cell
- (void)reloadCellWithItem:(GCPhotoListCellItem *)item;
/// 获取展示图片imageView
- (UIImageView *)imageView;

@end

NS_ASSUME_NONNULL_END
