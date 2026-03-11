//
//  GCRoomFloatView.m
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//

#import "QX9_GCRoomFloatView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRoomFloatView_MY7 () <UIGestureRecognizerDelegate>

/** 容器 */
@property (nonatomic, strong) UIView             *contentView;

/** 退出按钮 */
@property (nonatomic, strong) UIButton           *exitBtn;

/** 房间封面按钮 */
@property (nonatomic, strong) UIButton           *roomCoverBtn;
@property (nonatomic, strong) UIImageView        *roomCoverImgView;

/** json动画 */
@property (nonatomic, strong) MWAnimationView     *animationView;

/** vm */
//@property (nonatomic, weak) GCRtcViewModel       *vm;

@end


@implementation QX9_GCRoomFloatView_MY7

//static CGFloat space = 26.f;
//static CGFloat btn_W = 58.f;
//static CGFloat btn_H = 38.f;
static BOOL _isKeyBoardShow;
static CGFloat _maxY;

#pragma mark - 构造
- (instancetype)initWithFrame:(CGRect)frame  {

    if (self = [super initWithFrame:(CGRectMake(Screen_W - 58, Screen_H * 2/3, 66, 38))]) {
        
        self.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:0.2];
        // 通知
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];

        // 圆角
//        UIBezierPath *bezier = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 58, 38) byRoundingCorners:UIRectCornerTopLeft|UIRectCornerBottomLeft cornerRadii:CGSizeMake(6, 6)];
//        CAShapeLayer *shaperLayer = CAShapeLayer.layer;
//        shaperLayer.path = bezier.CGPath;
//        self.layer.mask = shaperLayer;
//        self.contentView.layer.mask = shaperLayer;
        [self roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.contentView roundCornerRadius:6 borderWidth:0 borderColor:nil];

        // 添加拖拽手势
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panAction:)];
        pan.delegate = self;
        [self addGestureRecognizer:pan];
        
        // 退出按钮
        _exitBtn = UIButton.new;
        [_exitBtn setImage:[GCModuleService imageNamed:@"icon_x_black_grayBg_14"] forState:(UIControlStateNormal)];
        [_exitBtn addTarget:self action:@selector(exitBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_exitBtn];
        [_exitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.bottom.offset(0);
            make.right.offset(-8);
            make.width.offset(24);
        }];
    }
    return self;
}


#pragma mark - Getter
/// 容器
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = UIView.new;
        _contentView.backgroundColor = UIColor.whiteColor;
        [self addSubview:_contentView];
        [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.offset(2);
            make.width.offset(self.width - 4);
            make.height.offset(self.height - 4);
        }];
    }
    return _contentView;
}

- (UIImageView *)roomCoverImgView {
    if (!_roomCoverImgView) {
        _roomCoverImgView = UIImageView.new;
        _roomCoverImgView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:_roomCoverImgView];
        [_roomCoverImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(4);
            make.width.height.offset(30);
        }];
    }
    return _roomCoverImgView;
}
/// 房间封面按钮
- (UIButton *)roomCoverBtn {
    if (!_roomCoverBtn) {
        _roomCoverBtn = UIButton.new;
        _roomCoverBtn.adjustsImageWhenHighlighted = NO;
        [_roomCoverBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [_roomCoverBtn addTarget:self action:@selector(roomCoverBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_roomCoverBtn];
        [_roomCoverBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(4);
            make.width.height.offset(30);
        }];
    }
    return _roomCoverBtn;
}

/// 气泡json
- (MWAnimationView *)animationView {
    if (!_animationView) {
        UIImageView *bgView = UIImageView.new;
        bgView.image = [GCRoomModuleService imageNamed:@"room_float_jsonBg"];
        [self addSubview:bgView];
        [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.offset(15);
            make.width.bottom.left.equalTo(self.roomCoverBtn);
        }];
        
        _animationView = MWAnimationView.new;
        _animationView.userInteractionEnabled = NO;
        _animationView.loopAnimationCount = -1;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        [_animationView attachFileName:@"soundWave" bundle:GCRoomModuleService.assetsBundle];
        [self addSubview:_animationView];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.offset(15);
            make.width.bottom.left.equalTo(self.roomCoverBtn);
        }];
    }
    return _animationView;
}


#pragma mark - 更新布局
- (void)layoutConstraints {
    CGFloat leftMargin = self.center.x;
    CGFloat rightMargin = UIScreen.mainScreen.bounds.size.width - leftMargin;
    [UIView animateWithDuration:0.25 animations:^{
        if (leftMargin < rightMargin) {
            //回弹到左边
            self.x = -8;
            [self.exitBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                
                make.top.bottom.offset(0);
                make.left.offset(8);
                make.width.offset(24);
            }];
            [self.roomCoverBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                
                make.right.bottom.offset(-4);
                make.width.height.offset(30);
            }];
        } else {
            //回弹到右边
            self.x = UIScreen.mainScreen.bounds.size.width - self.width + 8;
            [self.exitBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                
                make.top.bottom.offset(0);
                make.right.offset(-8);
                make.width.offset(24);
            }];
            [self.roomCoverBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                
                make.left.top.offset(4);
                make.width.height.offset(30);
            }];
        }

        if (self.y < StatusBar_H) {
            self.y = StatusBar_H;
        } else {
            CGFloat maxY = [UIScreen mainScreen].bounds.size.height - self.height - SafeArea_H - 15;
            if (_isKeyBoardShow && _maxY > 0) maxY = _maxY;
            if (self.y > maxY) self.y = maxY;
        }
        UIInterfaceOrientation orientation = UIApplication.sharedApplication.statusBarOrientation;
        if (orientation == UIInterfaceOrientationLandscapeRight) {
            // 横屏
            CGFloat x = StatusBar_H;
            if (self.x < x) {
                self.x = x;
            }
        } else if (orientation == UIInterfaceOrientationLandscapeLeft) {
            // 横屏
            CGFloat x = UIScreen.mainScreen.bounds.size.width - StatusBar_H - self.frame.size.width;
            if (self.x > x) {
                self.x = x;
            }
        }
    }];
}


#pragma mark - 交互事件
/// 点击退出按钮
- (void)exitBtnAction {
    if ([self.delegate respondsToSelector:@selector(exitActionOnFloatView:)]) {
        [self.delegate exitActionOnFloatView:self];
    } else {
        if (self.superview) [self removeFromSuperview];
    }
}

/// 点击房间封面
- (void)roomCoverBtnAction {
    if ([self.delegate respondsToSelector:@selector(roomCoverActionOnFloatView:)]) {
        [self.delegate roomCoverActionOnFloatView:self];
    } else {
        if (self.superview) [self removeFromSuperview];
    }
}

/// 拖拽 位移
- (void)panAction:(UIPanGestureRecognizer *)pan {
    
    switch (pan.state) {
        
        //开始移动
        case UIGestureRecognizerStateBegan: {
            
        }
            break;
            
        //移动中
        case UIGestureRecognizerStateChanged: {
            self.center = [pan locationInView:self.superview];
        }
            break;
            
        case UIGestureRecognizerStateEnded: {
            [self layoutConstraints];
        }
            break;
            
        default:
            break;
    }
}


#pragma mark - UIGestureRecognizerDelegate 手势共存
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}


#pragma mark - 键盘监听
/// 弹出键盘
- (void)keyboardWillShow:(NSNotification *)notification {
    _isKeyBoardShow = YES;
    double animationTimes = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    CGRect keyboardFrame = [notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat offset = 60.f;
    _maxY = UIScreen.mainScreen.bounds.size.height - self.frame.size.height - keyboardFrame.size.height - offset + SafeArea_H;
    if (self.frame.origin.y > _maxY) {
        CGRect frame = self.frame;
        frame.origin.y = _maxY;
        [UIView animateWithDuration:animationTimes animations:^{
            self.frame = frame;
        }];
    }
}

/// 收起键盘
- (void)keyboardWillHide:(NSNotification *)notification {
    _isKeyBoardShow = NO;
    _maxY = 0.f;
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    [self.roomCoverBtn sd_setImageWithURL:MWURL(data.coverUrl) forState:UIControlStateNormal placeholderImage:PlaceholderImage_UserAvatar];
    self.roomCoverBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.animationView playWithCompletion:nil];
}



@end
