//
//  GCCallFloatView.m
//  GCRtc
//
//  Created by alfie on 2022/2/3.
//

#import "GCCallFloatView.h"
#import <GCPublic/GCPublic.h>

@interface GCCallFloatView () <UIGestureRecognizerDelegate>

/** 状态描述 */
@property (nonatomic, strong) UILabel            *statusLb;

/** 关闭摄像头的描述 */
@property (nonatomic, strong) UILabel            *closeCameraLb;

/** 通话图片 */
@property (nonatomic, strong) UIImageView        *imgView;

/** vm */
@property (nonatomic, weak) QX9_GCRtcViewModel_MY7       *vm;

/** 小浮窗：自己关闭摄像头的样式 */
@property (nonatomic, strong) UIView             *localCloseCameraView;

/** 小浮窗：对象关闭摄像头的样式 */
@property (nonatomic, strong) UIView             *remoteCloseCameraView;

/** 毛玻璃背景 */
@property (nonatomic, strong) UIView             *effectView;

@end


@implementation GCCallFloatView

//static CGFloat space = 26.f;
static CGFloat space = 0.0f;
static CGFloat btn_W = 80.f;
static CGFloat btn_H = 84.f;
static BOOL _isKeyBoardShow;
static CGFloat _maxY;

#pragma mark - 构造
- (instancetype)initWithType:(GCCallType)type  {
    CGFloat y = StatusBar_H + 10;
    BOOL isAudio = (type == GCCallTypeAudio || type == GCCallTypeAudioMatch || type == GCCallTypeAudioEnergy);
    if (isAudio) {
       // space = 16.f;
        space = 0.f;
        btn_W = 70.f;
        btn_H = 70.f;
        y = StatusBar_H + 50;
    } else {
        btn_W = 98.0;//84.f;
        btn_H = 175.f;
    }
    CGFloat x = Screen_W - btn_W - space;

    if (self = [super initWithFrame:(CGRectMake(x, y, btn_W, btn_H))]) {\
        self.viewLevel = GCViewLevel_RtcFloat;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(layoutConstraints) name:UIApplicationDidChangeStatusBarOrientationNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(orientationDidChang:) name:UIDeviceOrientationDidChangeNotification object:nil];
        self.layer.cornerRadius = 6;
        self.layer.masksToBounds = YES;
        self.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.2];

        // 添加手势
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)]];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panAction:)];
        pan.delegate = self;
        [self addGestureRecognizer:pan];
        
        // 容器
        _contentView = UIView.new;
        _contentView.backgroundColor = isAudio ? UIColor.whiteColor : UIColor.blackColor;
        _contentView.layer.cornerRadius = 6;
        _contentView.layer.masksToBounds = YES;
        [self addSubview:_contentView];
        [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.offset(6);
            make.right.bottom.offset(-6);
        }];
    
        // 状态描述
        _statusLb = [[[UILabel.new makeFont:GCFont_GilroyBold(14)] makeTextColor:GCColor_Green] makeAlignment:(NSTextAlignmentCenter)];
        [self.contentView addSubview:_statusLb];
        
        // 语音通话
        if (isAudio) {
            // 图片
            _imgView = UIImageView.new;
            _imgView.image = [GCRtcModuleService imageNamed:@"rtc_calling"];
            [self.contentView addSubview:_imgView];
            // 布局
            [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.centerX.offset(0);
                make.top.offset(2);
                make.width.height.offset(36);
            }];
            [_statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.bottom.offset(-6);
                make.centerX.offset(0);
            }];
        } else {
            [_statusLb makeTextColor:UIColor.whiteColor];
            [_statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerX.offset(0);
                make.bottom.offset(-6);
            }];
        }
    }
    return self;
}


#pragma mark - UI
// 小浮窗的关闭摄像头的容器
- (UIView *)closeCameraCoverView {
    if (!_closeCameraCoverView) {
        _closeCameraCoverView = [UIView.new makeBackgroundColor:UIColor.blackColor];
        [self updateCloseCameraTip];
    }
    return _closeCameraCoverView;
}

/// 自己关闭摄像头的样式
- (UIView *)localCloseCameraView {
    if (!_localCloseCameraView) {
        _localCloseCameraView = UIView.new;
        UIImageView *imageView = [[UIImageView alloc] initWithImage:[GCRtcModuleService imageNamed:@"rtc_closeCamera_gray"]];
        [_localCloseCameraView addSubview:imageView];
        [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
        UILabel *tipLb = [[[[[UILabel.new makeText:@"我已关闭\n摄像头"] makeTextColor:[UIColor.whiteColor colorWithAlphaComponent:0.5]] makeFont:GCFont_Regular(12)] makeAlignment:(NSTextAlignmentCenter)] makeNumberOfLines:2];
        [_localCloseCameraView addSubview:tipLb];
        [tipLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(imageView.mas_bottom).offset(1);
            make.centerX.offset(0);
        }];
    }
    return _localCloseCameraView;
}

/// 对方关闭摄像头的样式
- (UIView *)remoteCloseCameraView {
    if (!_remoteCloseCameraView) {
        _remoteCloseCameraView = UIView.new;
        // 摄像头Icon
        UIImageView *imageView = [[UIImageView alloc] initWithImage:[GCRtcModuleService imageNamed:@"rtc_closeCamera_remote"]];
        imageView.alpha = 0.7;
        [_remoteCloseCameraView addSubview:imageView];
        [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.centerY.offset(-12.5);
        }];
        // 文本
        UILabel *tipLb = [[[[[UILabel.new makeText:@"对方已关闭\n摄像头"] makeTextColor:[UIColor.whiteColor colorWithAlphaComponent:0.7]] makeFont:GCFont_Regular(12)] makeAlignment:(NSTextAlignmentCenter)] makeNumberOfLines:2];
        [_remoteCloseCameraView addSubview:tipLb];
        [tipLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(imageView.mas_bottom).offset(1);
            make.centerX.offset(0);
        }];
    }
    return _remoteCloseCameraView;
}

/// 对方头像
- (UIImageView *)removeAvatarView {
    if (!_removeAvatarView) {
        _removeAvatarView = UIImageView.new;
        _removeAvatarView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _removeAvatarView;
}

/// 高斯模糊
- (UIView *)effectView {
    if (!_effectView) {
        _effectView = UIView.new;
        [_effectView addSubview:self.removeAvatarView];
        [self.removeAvatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
        UIView *coverView = [[UIView alloc] initWithFrame:self.bounds];
        coverView.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.2];
        [_effectView addSubview:coverView];
        [coverView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
        UIBlurEffect *blurEffect = [UIBlurEffect mwui_effectWithBlurRadius:20];
//        [UIBlurEffect mwui_effectWithBlurRadius:20];
        //[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
        UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
        effectView.frame = self.bounds;
        effectView.userInteractionEnabled = NO;
        [_effectView addSubview:effectView];
        [effectView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _effectView;
}

/// 添加到父视图时，更新外部阴影
- (void)didMoveToSuperview {
    self.statusLb.hidden = !self.vm.isFloating;
    if (self.vm.isAudio) return;
    self.backgroundColor = self.vm.isFloating ? [UIColor.blackColor colorWithAlphaComponent:0.2] : nil;
}

/// 更新布局
- (void)layoutConstraints {
    CGFloat leftMargin = self.center.x;
    CGFloat rightMargin = UIScreen.mainScreen.bounds.size.width - leftMargin;
    [UIView animateWithDuration:0.25 animations:^{
        if (leftMargin < rightMargin) {
            //回弹到左边
            self.x = space;
        } else {
            //回弹到右边
            self.x = UIScreen.mainScreen.bounds.size.width - btn_W - space;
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


#pragma mark - 关闭/打开摄像头
- (void)enableCamera:(BOOL)enable {
    if (enable) {
        // 打开摄像头
        if (_closeCameraCoverView.superview) [_closeCameraCoverView removeFromSuperview];
        if (self.vm.status < GCCallStatusCalling && self.vm.localViewState == GCVideoViewStateFullScreen) {
            // 如果未接通 && 对方是小屏，需要展示对象的头像高斯模糊
            [self.contentView addSubview:self.effectView];
            [self.effectView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.offset(0);
            }];
            [self.contentView addSubview:self.statusLb];
        } else {
            MWRemoveView(_effectView);
        }
    } else {
        // 关闭摄像头
        [self.contentView addSubview:self.closeCameraCoverView];
        [self updateCloseCameraTip];
        [self.closeCameraCoverView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
}

/// 更新关闭摄像头的提示
- (void)updateCloseCameraTip {
    // floatView添加到Window
    if (self.vm.localViewState == GCVideoViewStateFullScreen) {
        if (!self.vm.remote.cameraEnable) {
            MWRemoveView(_localCloseCameraView);
            [self.closeCameraCoverView addSubview:self.remoteCloseCameraView];
            [self.remoteCloseCameraView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.edges.offset(0);
            }];
            // 毛玻璃背景
            [self.remoteCloseCameraView insertSubview:self.effectView atIndex:0];
            [self.effectView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.offset(0);
            }];
        }
//        if (!self.vm.remote.cameraEnable) self.closeCameraLb.text = @"对方已关闭\n摄像头";
    } else {
        if (!self.vm.local.cameraEnable) {
            MWRemoveView(_remoteCloseCameraView);
            [self.closeCameraCoverView addSubview:self.localCloseCameraView];
            [self.localCloseCameraView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.edges.offset(0);
            }];
        }
//        if (!self.vm.local.cameraEnable) self.closeCameraLb.text = @"我已关闭\n摄像头";
    }
}


#pragma mark - 更新状态
- (void)updateStatusWithViewModel:(QX9_GCRtcViewModel_MY7 *)vm {
    self.vm = vm;
    switch (vm.status) {
        // 拨号中
        // 邀请中
        // 连接中
        case GCCallStatusDialing:
        case GCCallStatusInviting:
        case GCCallStatusConnecting: {
            _imgView.image = [GCRtcModuleService imageNamed:@"rtc_calling"];
            self.statusLb.text = self.vm.local.isCaller ? @"呼叫中" : @"待接听";
        }
            break;
            
        // 通话中
        case GCCallStatusCalling: {
            if (self.vm.isAudio) {
                self.statusLb.text = vm.displayCallTime;
            } else {
                self.statusLb.text = @"";
            }
        }
            break;
            
        // 通话结束
        case GCCallStatusFinished: {
            _imgView.image = [GCRtcModuleService imageNamed:@"rtc_end"];
            self.statusLb.text = @"通话结束";
        }
            break;
            
        default:
            break;
    }
}


#pragma mark - 交互事件
/// 点击
- (void)tapAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(tapActionWithFloatView:)]) {
        [self.delegate tapActionWithFloatView:self];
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


#pragma mark - 屏幕旋转的通知回调
- (void)orientationDidChang:(NSNotification *)noti {
    [self layoutConstraints];
    UIInterfaceOrientation orientation = [UIApplication sharedApplication].statusBarOrientation;
}


@end
