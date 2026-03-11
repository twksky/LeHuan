//
//  GCChatCameraViewController.m
//  GCIM
//
//  Created by xqh on 2022/1/27.
//

#import "QX9_GCChatCameraViewController_MY7.h"
#import "QX9_GCTakeVideoView_MY7.h"
#import <GCPublic/QX9_GCVideoRecordManager_MY7.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import <GCPublic/QX9_GCMotionManager_MY7.h>

#define MinDuration 2

@interface QX9_GCChatCameraViewController_MY7 ()<GCTakeVideoViewDelegate,QX9_GCVideoRecordManagerDelegate_MY7>

@property (nonatomic, strong) QX9_GCTakeVideoView_MY7 *takePhotoView;
@property (nonatomic, strong) QX9_GCVideoRecordManager_MY7 *recordManger;

@property (nonatomic, strong) UIImage *thumImage;


@property (nonatomic, strong) NSURL *videoURL;
///是否正在通话
@property (nonatomic, assign) BOOL isRtcing;

@end

@implementation QX9_GCChatCameraViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    self.statusBarStyle = MWStatusBarStyleLightContent;

    self.view.backgroundColor = GCColor_Background;
        
    // 监听屏幕方向
    [[QX9_GCMotionManager_MY7 defaultManager] startDeviceMotionUpdates];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(startRtc) name:GCNotification_RtcCallStart object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(endRtc) name:GCNotification_RtcCallEnd object:nil];

}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    if (_recordManger == nil) {
        self.recordManger.videoPath = [QX9_GCFileTool_MY7 createIMPathWithType:GCFileTypeVideo];
        [self.recordManger previewLayer].frame = self.takePhotoView.viewContainer.bounds;
        [self.takePhotoView.viewContainer.layer insertSublayer:[self.recordManger previewLayer] atIndex:0];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.recordManger startUp];
    });
}


- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    if (_recordManger) {
        [[self.recordManger previewLayer] removeFromSuperlayer];
        [self.recordManger shutdown];
        _recordManger = nil;
    }
    [[QX9_GCMotionManager_MY7 defaultManager] stopDeviceMotionUpdates];
}

#pragma mark - rtc notification

- (void)startRtc {
    self.isRtcing = YES;
//    [self takeVideoStop];
    [self closeActionWithTakePhotoView];
}

- (void)endRtc {
    self.isRtcing = NO;
}

#pragma mark - GCVideoRecordManagerDelegate


- (void)recordProgress:(CGFloat)progress {
//    NSLog(@"-------progress  = %f",progress);
    self.takePhotoView.progressPercentage = progress;
    if (progress >= 1.0) {
        [self takeVideoStop];
    }
}


#pragma mark - GCTakeVideoViewDelegate

//- (void)cancelWithTakePhotoView {
//
//}

- (void)closeActionWithTakePhotoView {
    [self.navigationController dismissViewControllerAnimated:!self.isRtcing completion:nil];
}

- (void)confirmWithTakePhotoView {
    if ([self.delegate respondsToSelector:@selector(takeVideoDidSuccess:thumImg:duration:size:fileLength:)]) {
        NSInteger fileSize = [[[NSFileManager defaultManager] attributesOfItemAtPath:self.recordManger.videoPath error:nil] fileSize];
        NSString *filePath = [QX9_GCFileTool_MY7 createIMPathWithType:GCFileTypeVideoImage];
        NSString *relativePath = [QX9_GCFileTool_MY7 relativePathForUrl:filePath];
        NSData *imgData = UIImageJPEGRepresentation(self.thumImage, 1.0);
        [imgData writeToFile:filePath options:NSDataWritingAtomic error:nil];
        [SDImageCache.sharedImageCache storeImage:self.thumImage forKey:relativePath completion:nil];
        [self.delegate takeVideoDidSuccess:self.recordManger.videoPath thumImg:relativePath duration:self.recordManger.currentRecordTime size:(CGSize)self.thumImage.size fileLength:fileSize];
    }
    [self.navigationController dismissViewControllerAnimated:YES completion:nil];
}

- (void)handlePinchWithTakePhotoView:(nonnull QX9_GCTakeVideoView_MY7 *)takePhotoView gesture:(nonnull UIPinchGestureRecognizer *)gesture {
//    [self.cameraManager pinchVideoWithGesture:gesture];
}

//- (void)replayWithTakePhotoView {
//
//}

- (void)rotateCamera:(BOOL)front {
    [self.recordManger changeCameraInputDeviceisFront:front];
}

//- (void)takePhotoWithTakePhotoView:(nonnull GCTakeVideoView *)takePhotoView {
////暂时不拍照
//}

- (void)takeVideoStart {
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) {
        return;
    }
    [self.recordManger startCapture];
}

- (void)takeVideoStop {
    if (self.recordManger.isCapturing) {
        BOOL recordSuccess = YES;
        __weak typeof(self) weakSelf = self;
        if (self.isRtcing) {
            recordSuccess = NO;
        } else {
            //手势释放可能已经超过最大时间
            if (self.recordManger.currentRecordTime < MinDuration) {
                recordSuccess = NO;
                MWToast.showMsg(@"录制时间太短");
            }
        }
        
        [self.recordManger stopCaptureWithStatus:recordSuccess handler:^(UIImage * _Nonnull movieImage, NSString * _Nonnull path) {
            if (recordSuccess) {
                NSURL *url = [NSURL fileURLWithPath:path];
                weakSelf.thumImage = movieImage;
                [weakSelf.takePhotoView previewVideoAfterShootWithUrl:url];
            } else {
                [weakSelf.takePhotoView reverTakeView];
            }
        }];
    }
}


#pragma mark - lazy

- (QX9_GCVideoRecordManager_MY7 *)recordManger {
    if (!_recordManger) {
        _recordManger = [QX9_GCVideoRecordManager_MY7 new];
        _recordManger.delegate = self;
        _recordManger.maxRecordTime = 15;
    }
    return _recordManger;
}

- (QX9_GCTakeVideoView_MY7 *)takePhotoView {
    if (!_takePhotoView) {
        _takePhotoView  = [[QX9_GCTakeVideoView_MY7 alloc] initWithFrame:self.view.bounds];
        _takePhotoView.delegate = self;
        [self.view addSubview:_takePhotoView];
    }
    return _takePhotoView;
}

@end
