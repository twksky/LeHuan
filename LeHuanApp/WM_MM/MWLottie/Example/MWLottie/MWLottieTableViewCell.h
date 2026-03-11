//
//  MWLottieTableViewCell.h
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/7.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MWLottie/MWAnimationView.h>

@interface MWLottieTableViewCell : UITableViewCell

/** json动画 */
@property (nonatomic, strong) MWAnimationView       *animationView;

/** 动画背景 */
@property (nonatomic, strong) UIImageView            *animationBackgroundView;

/// 绑定数据
- (void)attachData:(id)data;

@end



