//
//  MWReplaceLottieTableViewCell.h
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/8.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MWLottie/MWAnimationView.h>

@interface MWReplaceLottieTableViewCell : UITableViewCell

/** json动画 */ 
@property (nonatomic, strong) MWAnimationView       *animationView;

/// 绑定数据
- (void)attachData:(id)data atIndexPath:(NSIndexPath *)indexPath;

@end
