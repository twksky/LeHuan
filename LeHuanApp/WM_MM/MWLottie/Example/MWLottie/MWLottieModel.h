//
//  MWLottieModel.h
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/7.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <MWLottie/MWAnimationView.h>

@interface MWLottieModel : NSObject

#pragma mark - 气泡拉伸模型属性
/** cell高度 */
@property (nonatomic, assign) CGFloat           cell_H;

/** 气泡宽度 */
@property (nonatomic, assign) CGFloat           bubble_W;

/** json动画文件 */
@property (nonatomic, copy) NSString            *animationFile;

/** json动画背景图 */
@property (nonatomic, copy) NSString            *animationBackground;

/** 自定义布局类 */
@property (nonatomic, strong) MWLottieLayout    *lottieLayout;


@end



