//
//  GCMomentCommentCell.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/16.
//

#import <UIKit/UIKit.h>

@class QX9_GCMomentCommentModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentCommentCell_MY7 : UITableViewCell
/// 长按手势回调
@property (nonatomic, copy) void(^longPressHandler)(void);
/// 头像点击回调
@property (nonatomic, copy) void(^avatarClickHandler)(void);
/// 高亮文字点击回调
@property (nonatomic, copy) void(^highlightTextClickHandler)(void);

- (void)reloadCellWithModel:(QX9_GCMomentCommentModel_MY7 *)model;

@end

NS_ASSUME_NONNULL_END
