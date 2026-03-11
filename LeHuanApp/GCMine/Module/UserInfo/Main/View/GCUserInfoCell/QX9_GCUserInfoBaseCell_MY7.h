//
//  GCUserInfoBaseCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
//  个人资料 基础cell

#import <UIKit/UIKit.h>


NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCUserInfoBaseCell_MY7 : UITableViewCell

/// 标题
@property (nonatomic, strong, readonly) UILabel * titleLab;
/// 右侧方向图标
@property (nonatomic, strong, readonly) UIImageView * rightArrowImgV;

/// 可编辑 显示右侧方向图标
@property (nonatomic, assign) BOOL canEdit;


@property (nonatomic ,strong)UIView *cornerView;

@property (nonatomic, strong)UIView *shadowView;


/// 设置 未设置的显示
/// @param str 未设置
/// @param title 标题
- (void)setDesText:(NSString *)str title:(NSString *)title;


@end

NS_ASSUME_NONNULL_END
