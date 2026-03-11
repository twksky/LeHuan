//
//  GCIntroduceEditImageCollectionViewCell.h
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol GCIntroduceEditImageCollectionViewCellDelegate <NSObject>

// 删除图片
-(void)didClearImageWithImageUrl:(NSString *)imageUrl;
@end

@interface QX9_GCIntroduceEditImageCollectionViewCell_MY7 : UICollectionViewCell
/** imageUrl,空字符代表添加图片 */
@property (nonatomic, strong) NSString *imageUrl;

/** picImg */
@property (nonatomic, strong) UIImageView *picImg;

/** delegate */
@property (nonatomic, weak) id <GCIntroduceEditImageCollectionViewCellDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
