//
//  GCMineItemCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/14.
//
// 我的 cell

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineItemCell_MY7 : UITableViewCell


/// 普通显示
/// @param iconImg 图片
/// @param title 文字
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title;

/// 右侧带滚动的显示
/// @param iconImg 图片
/// @param title 文字
/// @param scrArr 滚动内容数据
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title scrArr:(NSArray <NSString *> *)scrArr;


/// 新增数据的显示
/// @param iconImg 图片
/// @param title 文字
/// @param num 新增数据
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title num:(int)num;

/// 新增数
- (void)setUpNum:(int64_t)upNum;

/// 第一个cell
- (void)isTop;

/// 中间cell
- (void)isCenter;

/// 最后一个cell
- (void)isBottom;

/// 是第一个cel也是最后一个cell
- (void)isTopAndBottom;

/// 任务 滚动显示开始滚动
- (void)reloadDataAndStartRoll;
/// 任务 滚动显示结束显示
- (void)stopScrView;

@end

NS_ASSUME_NONNULL_END
