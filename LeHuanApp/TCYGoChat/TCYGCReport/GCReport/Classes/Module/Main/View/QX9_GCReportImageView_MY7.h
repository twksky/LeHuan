//
//  GCReportImageView.h
//  GCReport
//
//  Created by pst on 2022/2/21.
//
//  举报图片上传view
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol QX9_GCReportImageViewDelegate_MY7 <NSObject>

/**
 *  点击列表
 *  indexPath：索引
 *  image：图片
 *  isDidClearBtn：点击删除
 *  isDidAdd：点击添加
 */
-(void)didSelectItemAtIndexPath:(NSIndexPath *)indexPath image:(UIImage *)image isDidClearBtn:(BOOL)isDidClearBtn isDidAdd:(BOOL)isDidAdd;
@end

@interface QX9_GCReportImageView_MY7 : UIView
// 刷新数据<UIImage *>
-(void)reloadListWithImageArr:(NSMutableArray *)imageArr;

/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index;

/** delegate */
@property (nonatomic, weak) id <QX9_GCReportImageViewDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
