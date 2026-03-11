//
//  MWProgressView.h
//  MWUIKit
//
//  Created by apple on 2022/1/28.
//

#import <UIKit/UIKit.h>


@interface MWProgressView : UIView

#pragma mark - 转圈样式
/// 构造转圈动画样式
+ (instancetype)animationView:(UIImage *)image;

/// 开始转圈动画
- (void)startAnimating;

/// 停止转圈动画
- (void)stopAnimating;



@end



