//
//  GCTakeVideoView.m
//  GCIM
//
//  Created by xqh on 2022/1/26.
//

#import "QX9_GCTakeVideoView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCTakeVideoButton_MY7.h"
#import <AVFoundation/AVFoundation.h>


@interface QX9_GCTakeVideoView_MY7 ()<UIGestureRecognizerDelegate>

@property (strong, nonatomic) QX9_GCTakeVideoButton_MY7 *cameraButton;     //拍摄按钮
@property (nonatomic, strong) UIButton *rotateCameraButton;//旋转
@property (nonatomic, strong) UIButton *closeButton; //左下角关闭
@property (nonatomic, strong) UILabel *tipLabel; //提示
@property (nonatomic, strong) UIButton *navBackBtn;//导航栏返回

@property (nonatomic, strong) UIImageView *focusImageView;//focus 图片

//@property (nonatomic, strong) UIButton *cancelButton; //
@property (nonatomic, strong) UIButton *confirmButton;

@property (nonatomic, strong) UIView *retryView;//重播，暂时无用

@property (strong, nonatomic) UIView *photoPreviewContainerView;                         //相片预览ContainerView
@property (strong, nonatomic) UIImageView *photoPreviewImageView;                        //相片预览ImageView
@property (strong, nonatomic) UIView *videoPreviewContainerView;                         //视频预览View

@property (strong, nonatomic) AVPlayerLayer *playerLayer; //播放
@property (strong, nonatomic) AVPlayer *player;
@property (strong, nonatomic) AVPlayerItem *playerItem;
@end

@implementation QX9_GCTakeVideoView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor blackColor];

        [self configUI];
        [self configStartUI];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcStart:) name:GCNotification_RtcCallStart object:nil];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)configUI {
    

    [self.closeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(65);
        make.width.height.mas_equalTo(44);
        make.centerY.equalTo(self.cameraButton.mas_centerY);
    }];
    
    [self.rotateCameraButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.width.height.mas_equalTo(46);
        make.bottom.equalTo(self.viewContainer.mas_top);
    }];
    
    [self.tipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.bottom.equalTo(self.cameraButton.mas_top).offset(-9);
    }];
    
    [self.focusImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.width.height.mas_equalTo(60);
    }];
    
    [self.cameraButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.viewContainer.mas_bottom).offset(-15);
        make.centerX.equalTo(self.viewContainer.mas_centerX);
        make.width.height.mas_equalTo(70);
    }];
}

- (void)setProgressPercentage:(CGFloat)progressPercentage {
    self.cameraButton.progressPercentage = progressPercentage;
    if (progressPercentage >= 1.0) {
        [self.cameraButton stopShootAnimation];
    }
}

- (void)configStartUI {
    [self bringSubviewToFront:self.rotateCameraButton];
    [self bringSubviewToFront:self.closeButton];
    [self.rotateCameraButton setHidden:NO];
    [self.closeButton setHidden:NO];
    
    [self bringSubviewToFront:self.tipLabel];
    [self.tipLabel setAlpha:1];
    
//    [self.cancelButton setHidden:YES];
    [_confirmButton setHidden:YES];
    [_navBackBtn setHidden:YES];
    // 设置拍照按钮

    
    // 对焦imageView
    [self bringSubviewToFront:self.focusImageView];
    [self.focusImageView setAlpha:0];

    
    [self configDefaultUIDisplay];
}

/**
 *  配置默认UI信息
 */
- (void)configDefaultUIDisplay
{
    if (self.photoPreviewImageView)
    {
        [self.photoPreviewImageView removeFromSuperview];
        [self.photoPreviewContainerView removeFromSuperview];
        self.photoPreviewImageView = nil;
        self.photoPreviewContainerView = nil;
    }
    if (self.videoPreviewContainerView)
    {
        [self.player pause];
        self.player = nil;
        self.playerItem = nil;
        [self.playerLayer removeFromSuperlayer];
        self.playerLayer = nil;
        [self.videoPreviewContainerView removeFromSuperview];
        self.videoPreviewContainerView = nil;
    }
}


/**
 *  提示语动画
 */
- (void)tipLabelAnimation
{
    [self bringSubviewToFront:self.tipLabel];
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:1.0f delay:0.5f options:UIViewAnimationOptionCurveEaseInOut animations:^{
        
        [weakSelf.tipLabel setAlpha:1];
    } completion:^(BOOL finished) {
        
        [UIView animateWithDuration:1.0f delay:3.0f options:UIViewAnimationOptionCurveEaseInOut animations:^{
            
            [weakSelf.tipLabel setAlpha:0];
            
        } completion:nil];
        
    }];
}

- (void)previewPhotoWithImage:(UIImage *)image andOrientation:(UIDeviceOrientation)orientation {
    [self.cameraButton setHidden:YES];
    [self.closeButton setHidden:YES];
    [self.rotateCameraButton setHidden:YES];
    
    UIImage *finalImage = nil;
    if (orientation == UIDeviceOrientationLandscapeRight) {
        finalImage = [UIImage mwui_rotateImage:image withOrientation:UIImageOrientationDown];
    } else if (orientation == UIDeviceOrientationLandscapeLeft) {
        finalImage = [UIImage mwui_rotateImage:image withOrientation:UIImageOrientationUp];
    } else if (orientation == UIDeviceOrientationPortraitUpsideDown) {
        finalImage = [UIImage mwui_rotateImage:image withOrientation:UIImageOrientationLeft];
    } else {
        finalImage = [UIImage mwui_rotateImage:image withOrientation:UIImageOrientationRight];
    }
    self.photoPreviewImageView = [[UIImageView alloc] init];
    float videoRatio = finalImage.size.width / finalImage.size.height; //得到的图片 高/宽
    if (orientation == UIDeviceOrientationLandscapeRight || orientation == UIDeviceOrientationLandscapeLeft) {
        CGFloat height = Screen_W * videoRatio;
        CGFloat y = (Screen_H - height) / 2;
        [self.photoPreviewImageView setFrame:CGRectMake(0, y, Screen_W, height)];
    } else {
        [self.photoPreviewImageView setFrame:CGRectMake(0, 0, Screen_W, Screen_W*videoRatio)];
    }
    self.photoPreviewImageView.image = finalImage;
    
    self.photoPreviewContainerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
    self.photoPreviewContainerView.backgroundColor = [UIColor blackColor];
    [self.photoPreviewContainerView addSubview:self.photoPreviewImageView];
    [self addSubview:self.photoPreviewContainerView];
    self.photoPreviewImageView.center = self.center;
    [self bringSubviewToFront:self.photoPreviewImageView];
//    [self bringSubviewToFront:self.cancelButton];
    [self bringSubviewToFront:self.confirmButton];
//    [self.cancelButton setHidden:NO];
    [self.confirmButton setHidden:NO];
    [self bringSubviewToFront:self.navBackBtn];
    [self.navBackBtn setHidden:NO];
    
}

- (void)previewVideoUIConfigWithPlayerLayer:(AVPlayerLayer *)playerLayer {
    self.videoPreviewContainerView = [[UIView alloc] init];
    self.videoPreviewContainerView.frame = CGRectMake(0, 0, Screen_W, Screen_H);
    self.videoPreviewContainerView.backgroundColor = [UIColor blackColor];
    
    [self.videoPreviewContainerView.layer addSublayer:playerLayer];
    
    // 其余UI布局设置
    [self addSubview:self.videoPreviewContainerView];
    [self bringSubviewToFront:self.videoPreviewContainerView];
//    [self bringSubviewToFront:self.cancelButton];
    [self bringSubviewToFront:self.confirmButton];
    [self.cameraButton setHidden:YES];
    [self.closeButton setHidden:YES];
    [self.rotateCameraButton setHidden:YES];
//    [self.cancelButton setHidden:NO];
    [self.confirmButton setHidden:NO];
    [self bringSubviewToFront:self.navBackBtn];
    [self.navBackBtn setHidden:NO];

}

- (void)screenRotateChangeUIWithOrientation:(UIDeviceOrientation *)orientation {
    
}


#pragma mark --- cameraButton block  (take photo / video)

- (void)takePhotos:(UITapGestureRecognizer *)tapGestureRecognizer {
    //delegate --->
    if ([self.delegate respondsToSelector:@selector(takePhotoWithTakePhotoView:)]) {
        [self.delegate takePhotoWithTakePhotoView:self];
    }
}

- (void)longPressCameraButtonFunc:(UILongPressGestureRecognizer *)longPressGestureRecognizer {

    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (authStatus == AVAuthorizationStatusRestricted || authStatus ==AVAuthorizationStatusDenied) return;
    
    //判断用户是否允许访问麦克风权限
    authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
    if (authStatus == AVAuthorizationStatusRestricted || authStatus ==AVAuthorizationStatusDenied) return;
    
    switch (longPressGestureRecognizer.state) {
        case UIGestureRecognizerStateBegan:
            [self startBtnAnimation];
            self.tipLabel.hidden = YES;
            self.closeButton.hidden = YES;
            if ([self.delegate respondsToSelector:@selector(takeVideoStart)]) {
                [self.delegate takeVideoStart];
            }
            break;
        case UIGestureRecognizerStateCancelled:
        case UIGestureRecognizerStateEnded:
        case UIGestureRecognizerStateFailed: {
            [self.cameraButton stopShootAnimation];
            self.tipLabel.hidden = NO;
            if ([self.delegate respondsToSelector:@selector(takeVideoStop)]) {
                [self.delegate takeVideoStop];
            }
        }
            break;
        default:
            break;
    }
}

#pragma mark --- pinch

- (void)handlePinchGesture:(UIPinchGestureRecognizer *)recognizer {
     //delegate --->
    if ([self.delegate respondsToSelector:@selector(handlePinchWithTakePhotoView:gesture:)]) {
        [self.delegate handlePinchWithTakePhotoView:self gesture:recognizer];
    }
}

#pragma mark - action

- (void)startBtnAnimation {
    [self.cameraButton startShootAnimationWithDuration:.15];
}

- (void)reverTakeView {
    [self.cameraButton stopShootAnimation];
    self.tipLabel.hidden = NO;
    self.closeButton.hidden = NO;

}

///关闭
- (void)closeBtnAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(closeActionWithTakePhotoView)]) {
        [self.delegate closeActionWithTakePhotoView];
    }
}

///切换前后摄像头
- (void)rotateCameraBtnFunc:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    if ([self.delegate respondsToSelector:@selector(rotateCamera:)]) {
        [self.delegate rotateCamera:sender.isSelected];
    }
}

///取消
- (void)cancelBtnfunc:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(cancelWithTakePhotoView)]) {
        [self.delegate cancelWithTakePhotoView];
    }
}

/// 确认按钮并返回
- (void)confirmBtnFunc:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(confirmWithTakePhotoView)]) {
        [self.delegate confirmWithTakePhotoView];
    }
}

///点击重播
- (void)clickItemReplay {
    self.retryView.hidden = YES;
    //delegate -->
    if ([self.delegate respondsToSelector:@selector(replayWithTakePhotoView)]) {
        [self.delegate replayWithTakePhotoView];
    }
}

/**
 *  预览录制的视频
 */
- (void)previewVideoAfterShootWithUrl:(NSURL *)url {
    
    AVURLAsset *asset = [AVURLAsset assetWithURL:url];
    //获取视频总时长
//    Float64 duration = CMTimeGetSeconds(asset.duration);
    
    // 初始化AVPlayer

    self.playerItem = [AVPlayerItem playerItemWithAsset:asset];
    self.player = [[AVPlayer alloc] initWithPlayerItem:_playerItem];
    
    self.playerLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
    self.playerLayer.frame = self.viewContainer.frame;

    self.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;

    [self previewVideoUIConfigWithPlayerLayer:self.playerLayer];

    
    // 重复播放预览视频
    [self addNotificationWithPlayerItem];
    
    // 开始播放
    [self.player play];
}

#pragma mark - 预览视频通知
/**
 *  添加播放器通知
 */
-(void)addNotificationWithPlayerItem
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playVideoFinished:) name:AVPlayerItemDidPlayToEndTimeNotification object:self.playerItem];
}

-(void)removePlayerItemNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

/**
 *  播放完成通知
 *
 *  @param notification 通知对象
 */
-(void)playVideoFinished:(NSNotification *)notification
{
        NSLog(@"视频播放完成.");
    
    // 播放完成后重复播放
    // 跳到最新的时间点开始播放
    if (_player) {
        [self.player seekToTime:CMTimeMake(0, 1)];
        [self.player play];
    }
}


#pragma mark -

- (void)rtcStart:(NSNotification *)noti {
    if (_player) {
        [self.player pause];
    }
}

#pragma mark - lazy

- (UIView *)viewContainer {
    if (!_viewContainer) {
        _viewContainer = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H - SafeArea_H - 23)];
        _viewContainer.backgroundColor = GCColor_Border;
        UIPinchGestureRecognizer *pinchGesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(handlePinchGesture:)];
        pinchGesture.delegate = self;
        [_viewContainer addGestureRecognizer:pinchGesture];
        [self addSubview:_viewContainer];
    }
    return _viewContainer;
}

- (QX9_GCTakeVideoButton_MY7 *)cameraButton {
    if (!_cameraButton) {
        _cameraButton = [QX9_GCTakeVideoButton_MY7 defaultCameraButton];
        [self.viewContainer addSubview:_cameraButton];
        // 设置拍照按钮点击事件
        __weak typeof(self) weakSelf = self;
        // 配置拍照方法
        [_cameraButton configureTapCameraButtonEventWithBlock:^(UITapGestureRecognizer *tapGestureRecognizer) {
            [weakSelf takePhotos:tapGestureRecognizer];
        }];
        // 配置拍摄方法
        [_cameraButton configureLongPressCameraButtonEventWithBlock:^(UILongPressGestureRecognizer *longPressGestureRecognizer) {
            [weakSelf longPressCameraButtonFunc:longPressGestureRecognizer];
        }];
    }
    return _cameraButton;
}

- (UIButton *)rotateCameraButton {
    if (!_rotateCameraButton) {
        _rotateCameraButton = [UIButton new];
        [_rotateCameraButton setImage:[GCModuleService imageNamed:@"icon_camera_rotate"] forState:UIControlStateNormal];
        [_rotateCameraButton addTarget:self action:@selector(rotateCameraBtnFunc:) forControlEvents:UIControlEventTouchUpInside];

        [self addSubview:_rotateCameraButton];
    }
    return _rotateCameraButton;
}

- (UIButton *)closeButton {
    if (!_closeButton) {
        _closeButton = [UIButton new];
        [_closeButton setImage:[GCModuleService imageNamed:@"icon_arrow_dn_circle"] forState:UIControlStateNormal];
        [_closeButton addTarget:self action:@selector(closeBtnAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.viewContainer addSubview:_closeButton];
    }
    return _closeButton;
}

- (UILabel *)tipLabel {
    if (!_tipLabel) {
        _tipLabel = [UILabel new];
        _tipLabel.font = GCFont_Regular(14);
        _tipLabel.textColor = [UIColor whiteColor];
        _tipLabel.text = @"按住摄像";// @"轻触拍照，长按摄影";
        [self.viewContainer addSubview:_tipLabel];

    }
    return _tipLabel;
}

- (UIImageView *)focusImageView {
    if (!_focusImageView) {
        _focusImageView = [UIImageView new];
        [_focusImageView setImage:[UIImage imageNamed:@"sight_video_focus"]];
        [self.viewContainer addSubview:_focusImageView];
    }
    return _focusImageView;
}

//- (UIButton *)cancelButton {
//    if (!_cancelButton) {
//        _cancelButton = [UIButton new];
//        [_cancelButton setImage:[UIImage imageNamed:@"video_btn_return"] forState:UIControlStateNormal];
//        [_cancelButton setImage:[UIImage imageNamed:@"icon_return_p"] forState:UIControlStateHighlighted];
//        [_cancelButton addTarget:self action:@selector(cancelBtnfunc:) forControlEvents:UIControlEventTouchUpInside];
//
//        [self.viewContainer addSubview:_cancelButton];
//
//        [_cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.offset(40);
//            make.bottom.offset(-(60 + SafeArea_H));
//            make.width.height.mas_equalTo(64);
//        }];
//    }
//    return _cancelButton;
//}

- (UIButton *)navBackBtn {
    if (!_navBackBtn) {
        _navBackBtn = [UIButton new];
        [_navBackBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"] forState:UIControlStateNormal];
        [self addSubview:_navBackBtn];
        [_navBackBtn addTarget:self action:@selector(closeBtnAction:) forControlEvents:UIControlEventTouchUpInside];

        [_navBackBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(0);
            make.width.mas_equalTo(62);
            make.height.mas_equalTo(44);
            make.bottom.equalTo(self.viewContainer.mas_top);
        }];
    }
    return _navBackBtn;
}

- (UIButton *)confirmButton {
    if (!_confirmButton) {
        _confirmButton = [UIButton new];
        [_confirmButton setTitle:@"完成" forState:UIControlStateNormal];
        _confirmButton.titleLabel.font = GCFont_Regular(14);
        [_confirmButton setBackgroundColor:GCColor_Red];
        [_confirmButton addTarget:self action:@selector(confirmBtnFunc:) forControlEvents:UIControlEventTouchUpInside];
        [_confirmButton roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self addSubview:_confirmButton];
        [_confirmButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.viewContainer.mas_right).offset(-20);
            make.bottom.equalTo(self.viewContainer.mas_bottom).offset(-20);
            make.width.mas_equalTo(50);
            make.height.mas_equalTo(30);
        }];

    }
    return _confirmButton;
}

- (UIView *)retryView {
    if (!_retryView) {
        _retryView = [UIView new];
        _retryView.size = CGSizeMake(100, 100);
        _retryView.center = self.center;
        _retryView.hidden = YES;
        [self.viewContainer addSubview:_retryView];
        
        UIView *viewImgBg = [UIView new];
        viewImgBg.backgroundColor = [[UIColor blackColor]colorWithAlphaComponent:0.8];
        [_retryView addSubview:viewImgBg];
        
        UIImageView *img1 = [[UIImageView alloc] init];
        [img1 setImage:[UIImage imageNamed:@"icon_video_refresh"]];
        [viewImgBg addSubview:img1];
        
        UILabel *lab1 = [[UILabel alloc] init];
        lab1.textColor = [UIColor whiteColor];
        lab1.font = [UIFont systemFontOfSize:14.0];
        lab1.text = @"重播";
        [_retryView addSubview:lab1];
        
        UIButton *btnCover = [[UIButton alloc] initWithFrame:_retryView.bounds];
        
        [btnCover addTarget:self action:@selector(clickItemReplay) forControlEvents:UIControlEventTouchUpInside];
        [_retryView addSubview:btnCover];
        
        [viewImgBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(50);
            make.height.mas_equalTo(50);
            make.top.mas_equalTo(_retryView.mas_top);
            make.centerX.equalTo(_retryView.mas_centerX);
        }];
        
        [img1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(30);
            make.height.mas_equalTo(30);
            make.centerY.equalTo(viewImgBg.mas_centerY);
            make.centerX.equalTo(viewImgBg.mas_centerX);
        }];
        
        [lab1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(viewImgBg.mas_bottom).offset(8);
            make.centerX.equalTo(_retryView.mas_centerX);
        }];
        
    }
    return _retryView;
}

@end
