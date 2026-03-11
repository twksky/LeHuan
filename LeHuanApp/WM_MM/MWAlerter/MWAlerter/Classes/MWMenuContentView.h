//
//  MWMenuContentView.h
//  MWAlerter
//
//  Created by apple on 2020/12/24.
//
//  菜单容器

#import <UIKit/UIKit.h>
#import "MWMenuItem.h"

@interface MWMenuContentView : UIView


- (void)attachItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorPoint:(CGPoint)anchorPoint;


- (void)attachItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorView:(UIView *)anchorView;


@end


