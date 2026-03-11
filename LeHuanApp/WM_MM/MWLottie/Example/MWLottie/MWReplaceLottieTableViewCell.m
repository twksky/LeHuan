//
//  MWReplaceLottieTableViewCell.m
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/8.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import "MWReplaceLottieTableViewCell.h"
#import <Masonry/Masonry.h>
#import "MWLottieModel.h"

@implementation MWReplaceLottieTableViewCell

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // json动画
        _animationView =  MWAnimationView.new;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        _animationView.loopAnimationCount = -1;
        [self.contentView addSubview:_animationView];
        
    }
    return self;
}


/// 绑定数据
- (void)attachData:(MWLottieModel *)data atIndexPath:(NSIndexPath *)indexPath {
    
    // 设置json动画
    [_animationView attachFileName:data.animationFile bundle:NSBundle.mainBundle];
    _animationView.layout = data.lottieLayout;
    [_animationView playWithCompletion:nil];
    
    // 更新布局
    [_animationView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.top.bottom.left.offset(0);
        make.right.offset(0);
    }];
}

@end
