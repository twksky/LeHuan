//
//  UIView+MWAssets.h
//  MWAssets
//
//  Created by alfie on 2022/7/16.
//

#import <UIKit/UIKit.h>

/// 镜像方式
typedef NS_ENUM(NSUInteger, MWAssetsMirrorOption) {
    MWAssetsMirrorOptionNone, ///< 不镜像
    MWAssetsMirrorOptionWhenLeftToRight, ///< 当MWAssets使用LeftToRight时镜像，否则不镜像
    MWAssetsMirrorOptionWhenRightToLeft, ///< 当MWAssets使用RightToLeft时镜像，否则不镜像
    MWAssetsMirrorOptionAlways, ///< 总是镜像
};


@interface UIView (MWAssets)

/** 多语言的镜像布局方式 */
@property (nonatomic, assign) MWAssetsMirrorOption  mirrorOption;

/*!
 * @brief 控制文本类型自动对齐镜像开关
 *
 * @discussion
 * 前提：当前App处于镜像环境，且当前视图为文本类型才有效
 * 默认true：打开开关，每次UILabel等文本控件在设置文本对齐时，都会自动进行镜像翻转设置
 * 一些特殊的系统文本如UITextFieldLabel，默认值为false
 */
@property (nonatomic, assign) BOOL            mirrorTextAlignment;

/*!
 * @brief 控制文本自动国际化开关
 *
 * @discussion
 * 前提：MWAssets.localizedTextEnable的开关必须打开才有效
 * 开关基于UIView的响应链传递，如果没有设置过localizedTextEnable，localizedTextEnable默认会跟随父视图的取值
 * true：打开开关，每次UILabel等文本控件在设置文本时，都会自动对text进行国际化后再展示
 */
@property (nonatomic, assign) BOOL            localizedTextEnable;

@end


@interface UIImage (MWAssets)

/// 获取指定镜像方式后的图片
- (UIImage *)mirrorImage:(MWAssetsMirrorOption)option;

/// 获取RightToLeft镜像方式后的图片
- (UIImage *)rtlMirrorImage;

@end


@interface UINavigationItem (MWAssets)

/// 控制文本自动国际化开关
@property (nonatomic, assign) BOOL            localizedTextEnable;

@end


@interface UILabel (MWAssets) @end
@interface UIButton (MWAssets) @end
@interface UITextField (MWAssets) @end
@interface UIViewController (MWAssets) @end
