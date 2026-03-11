//
//  GCPhotoPickerNavigationView.h
//
//  Created by HuanZheng on 2022/3/23.
//
//  图片选择自定义导航栏

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCPhotoPickerNavigationView : UIView
//返回点击
@property (nonatomic, copy) void(^backActionHandler)(void);
//选择视频tab
@property (nonatomic, copy) void(^videoItemSelectHandler)(void);
/// 选中图片tab , needExpandList 为是否需要弹窗相册列表
@property (nonatomic, copy) void(^photoItemSelectHandler)(BOOL needExpandList, BOOL needRefresh);

/// 初始化
- (instancetype)initWithFrame:(CGRect)frame showPhotoItem:(BOOL)showPhotoItem showVideoItem:(BOOL)showVideoItem;

/// 关闭展开状态
- (void)closeExpand;
@end

NS_ASSUME_NONNULL_END
