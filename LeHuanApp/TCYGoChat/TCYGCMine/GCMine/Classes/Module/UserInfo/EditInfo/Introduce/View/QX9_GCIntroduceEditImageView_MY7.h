//
//  GCIntroduceEditImageView.h
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol QX9_GCIntroduceEditImageViewDelegate_MY7 <NSObject>
/** 选中的图片 */
-(void)didSelectItemAtIndexPath:(NSIndexPath *)indexPath imageUrl:(NSString *)imageUrl;

/** 删除的图片 */
-(void)didDeleteWithImageUrl:(NSString *)imageUrl;
@end

@interface QX9_GCIntroduceEditImageView_MY7 : UIView

/** delegate */
@property (nonatomic, weak) id <QX9_GCIntroduceEditImageViewDelegate_MY7> delegate;

/** 图片数组 */
@property (nonatomic, strong) NSMutableArray *imageArr;

/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index;
@end

NS_ASSUME_NONNULL_END
