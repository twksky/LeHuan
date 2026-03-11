//
//  GCReportImageCollectionViewCell.h
//  GCReport
//
//  Created by pst on 2022/2/21.
//
//  举报图片上传和显示cell
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol QX9_GCReportImageCollectionViewCellDelegate_MY7 <NSObject>

// 删除图片
-(void)didClearImageWithInexPath:(NSIndexPath *)indexPath;
@end

@interface QX9_GCReportImageCollectionViewCell_MY7 : UICollectionViewCell

/** 上传的图片 */
@property (nonatomic, strong) UIImageView *picImg;

/**
 *  更新图片
 *  image：图片
 *  indexPath：索引
 *  isAdd: 是否是添加图片
 */
-(void)updateWithImage:(UIImage *)image indexPath:(NSIndexPath *)indexPath isAdd:(BOOL)isAdd;


/** delegate */
@property (nonatomic, weak) id <QX9_GCReportImageCollectionViewCellDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
