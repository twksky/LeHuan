//
//  GCAlertHeaderView.m
//  GCPublic-GCPublic
//
//  Created by alfie on 2022/6/8.
//

#import "QX9_GCAlertHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAlertHeaderView_MY7 ()

/** 背景图片 */
@property (nonatomic, strong) UIImageView         *imageView;

/** 按钮 */
@property (nonatomic, strong) UIButton            *btn;

/** 按钮点击回调 */
@property (nonatomic, copy) GCAlertHeaderViewBlock  btnAction;
@end



@implementation QX9_GCAlertHeaderView_MY7

/// 构造方法
- (instancetype)initWithBackgroundImage:(UIImage *)backgroundImage btnImae:(UIImage *)btnImage btnAction:(GCAlertHeaderViewBlock)btnAction {
    QX9_GCAlertHeaderView_MY7 *headerView = QX9_GCAlertHeaderView_MY7.new;
    headerView.frame = CGRectMake(0, 0, Screen_W, 60);
    headerView.btnAction = btnAction;
    if (backgroundImage) headerView.imageView.image = backgroundImage;
    if (btnImage) [headerView.btn makeImage:btnImage];    
    return headerView;
}


#pragma mark - Getter
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = UIImageView.new;
        [self addSubview:_imageView];
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.edges.offset(0);
        }];
    }
    return _imageView;
}

- (UIButton *)btn {
    if (!_btn) {
        _btn = UIButton.new;
        [_btn addTarget:self action:@selector(btnClickAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_btn];
        [_btn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-10);
            make.width.offset(69);
            make.centerY.offset(0);
            make.height.offset(40);
        }];
    }
    return _btn;
}

- (void)btnClickAction {
    if (self.btnAction) self.btnAction(self);
}

@end
