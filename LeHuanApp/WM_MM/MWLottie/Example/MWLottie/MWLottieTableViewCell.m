//
//  MWLottieTableViewCell.m
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/7.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import "MWLottieTableViewCell.h"
#import <Masonry/Masonry.h>
#import "MWLottieModel.h"

@implementation MWLottieTableViewCell

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // json动画背景
        _animationBackgroundView = UIImageView.new;
        [self.contentView addSubview:_animationBackgroundView];
        
        // json动画
        _animationView =  MWAnimationView.new;
        _animationView.loopAnimationCount = -1;
        [self.contentView addSubview:_animationView];
        
    }
    return self;
}


/// 绑定数据
- (void)attachData:(MWLottieModel *)data {

    // 设置json动画
    [_animationView attachFileName:data.animationFile bundle:NSBundle.mainBundle];
    _animationView.layout = data.lottieLayout;
    [_animationView playWithCompletion:nil];
    
    // 设置背景
    UIImage *image = [UIImage imageNamed:data.animationBackground];
    _animationBackgroundView.image = [image resizableImageWithCapInsets:UIEdgeInsetsMake(20, 28, 19, 27)];
    _animationBackgroundView.transform = CGAffineTransformIdentity;
    if (data.lottieLayout.isMirror) {
        _animationBackgroundView.transform = CGAffineTransformMakeScale(-1, 1);
    }
    
    // 更新布局
    [_animationBackgroundView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.top.left.offset(0);
        make.bottom.offset(0);
        make.width.offset(data.bubble_W);
    }];
    [_animationView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.top.bottom.left.offset(0);
        make.width.offset(data.bubble_W);
    }];
}

@end
