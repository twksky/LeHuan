//
//  GCFUBeautyBottomBar.h
//  GCRtc
//
//  Created by alfie on 2022/5/27.
//
//  美颜底部工具栏

#import <UIKit/UIKit.h>
#import <MWUIKit/MWSlider.h>
#import <GCPublic/GCBeautyModel.h>

@class GCFUBeautyBottomBar;

@protocol GCFUBeautyBottomBarDelegate <NSObject>

/// 切换segment
- (void)bottomBar:(GCFUBeautyBottomBar *)bottomBar didSelectedSegmentAtIndex:(NSInteger)index;

/// 切换item
- (void)bottomBar:(GCFUBeautyBottomBar *)bottomBar didSelectedItemAtIndex:(NSInteger)index;

/// 重置
- (void)resetActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar;

/// 保存
- (void)saveActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar;

/// 开关
- (void)switchActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar;

@end


@interface GCFUBeautyBottomBar : UIView

/** 代理 */
@property (nonatomic, weak) id <GCFUBeautyBottomBarDelegate> delegate;

/** 滑动条 */
@property (nonatomic, strong) MWSlider  *slider;

/** 美颜开关按钮 */
@property (nonatomic, strong) UIButton  *switchBtn;

/// 绑定数据
- (void)attachData:(GCBeautyModel *)data;

/// 滚动到选中位置
- (void)scrollToSelectedItem;

@end


@interface GCFUBeautyCollectionViewCell : UICollectionViewCell

/** 文本 */
@property (nonatomic, strong) UILabel            *textLb;

/** icon */
@property (nonatomic, strong) UIImageView        *imgView;

/** 美肤、美型选中背景，在下层 */
@property (nonatomic, strong) UIView             *bgView;

/** 妆容、滤镜选中背景，在上层 */
@property (nonatomic, strong) UIImageView        *coverView;

@end

