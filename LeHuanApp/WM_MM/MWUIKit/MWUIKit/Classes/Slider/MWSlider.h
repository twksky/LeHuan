//
//  MWSlider.h
//  MWUIKit
//
//  Created by apple on 2022/2/28.
//

#import <UIKit/UIKit.h>


@class MWSlider;

/// 原点位置
typedef NS_ENUM(NSUInteger, MWSliderPosition) {
    MWSliderPositionLeft, ///< 默认，原点在左边
    MWSliderPositionCenter, ///< 原点在中间
};


@protocol MWSliderDelegate <NSObject>

@optional;
/// 值发生变化回调
- (void)slider:(MWSlider *)slider valueDidChange:(float)value;

/// 开始拖拽回调
- (void)slider:(MWSlider *)slider beginTouchWithValue:(float)value;

/// 结束拖拽回调
- (void)endTouchSlider:(MWSlider *)slider;

@end


@interface MWSlider : UISlider

/** 代理 */
@property (weak, nonatomic) id <MWSliderDelegate> delegate;

/** 原点位置 */
@property (nonatomic, assign) MWSliderPosition    position;

/** 是否展示提示标签，默认NO */
@property (nonatomic, assign) BOOL                tipEnable;

/// 当前值提示标签
@property (nonatomic, strong) UILabel             *tipLabel;

/** 提示背景 */
@property (nonatomic, strong) UIImage             *tipBackgroundImage;

@end
