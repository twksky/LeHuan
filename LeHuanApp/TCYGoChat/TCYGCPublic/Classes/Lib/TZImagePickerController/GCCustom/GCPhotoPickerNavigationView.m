//
//  GCPhotoPickerNavigationView.m
//
//  Created by HuanZheng on 2022/3/23.
//

#import "GCPhotoPickerNavigationView.h"
#import "TZImagePickerController.h"
#import <Accelerate/Accelerate.h>

@interface GCPhotoPickerNavigationView ()
@property (nonatomic, strong) UIButton *backBtn;
@property (nonatomic, strong) UIButton *photoItemBtn;
@property (nonatomic, strong) UIButton *videoItemBtn;
@property (nonatomic, assign) BOOL listExpand;
@end

@implementation GCPhotoPickerNavigationView

- (instancetype)initWithFrame:(CGRect)frame showPhotoItem:(BOOL)showPhotoItem showVideoItem:(BOOL)showVideoItem {
    self = [super initWithFrame:frame];
    if (self) {
        CGFloat screenW = UIScreen.mainScreen.bounds.size.width;
        CGFloat statustBarH = UIApplication.sharedApplication.statusBarFrame.size.height;
        self.backgroundColor = UIColor.clearColor;
        CAGradientLayer *gradientLayer = [CAGradientLayer layer];
        gradientLayer.startPoint = CGPointMake(0, 0);
        gradientLayer.endPoint = CGPointMake(0, 1);
        gradientLayer.frame = CGRectMake(0, 0, screenW, 150);
        gradientLayer.colors = @[(__bridge id)UIColor.blackColor.CGColor, (__bridge  id)[UIColor colorWithRed:0 green:0 blue:0 alpha:0].CGColor];
        [self.layer addSublayer:gradientLayer];
        
        [self addSubview:self.backBtn];
        self.backBtn.frame = CGRectMake(16, statustBarH + 7, 30, 30);
        if (showPhotoItem) {
            [self addSubview:self.photoItemBtn];
            if (showVideoItem) {
                self.photoItemBtn.frame = CGRectMake((screenW-112)/2, statustBarH + 7, 60, 22);
            } else {
                self.photoItemBtn.frame = CGRectMake((screenW-60)/2, statustBarH + 7, 60, 22);
            }
            self.photoItemBtn.selected = YES;
        }
        if (showVideoItem) {
            [self addSubview:self.videoItemBtn];
            if (showPhotoItem) {
                self.videoItemBtn.frame = CGRectMake((screenW-112)/2 + 60 + 16, statustBarH+7, 38, 22);
            } else {
                self.videoItemBtn.selected = YES;
                self.videoItemBtn.frame = CGRectMake((screenW-38)/2, statustBarH+7, 38, 22);
            }
        }
    }
    return self;
}

//返回事件
- (void)backAcion {
    !self.backActionHandler ?: self.backActionHandler();
}

/// 选择照片tab事件
- (void)selectPhotoAction {
    BOOL needRefresh = YES;
    if (self.photoItemBtn.selected) {
        needRefresh = NO;
        self.listExpand = !self.listExpand;
        UIImage *image = [UIImage tz_imageNamedFromMyBundle:@"icon_arrow_down_small"];
        if (self.listExpand) {
            image = [self flipImage:image horizontal:YES vertical:YES];
        }
        [self.photoItemBtn setImage:image forState:UIControlStateNormal];
    }
    self.photoItemBtn.selected = YES;
    self.photoItemBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.videoItemBtn.selected = NO;
    self.videoItemBtn.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
    !self.photoItemSelectHandler ?: self.photoItemSelectHandler(self.listExpand, needRefresh);
}

/// 选择视频tab事件
- (void)selectVideoAction {
    if (self.videoItemBtn.selected) {
        return;
    }
    if (self.listExpand) {
        self.listExpand = NO;
        UIImage *image = [UIImage tz_imageNamedFromMyBundle:@"icon_arrow_down_small"];
        [self.photoItemBtn setImage:image forState:UIControlStateNormal];
        !self.photoItemSelectHandler ?: self.photoItemSelectHandler(self.listExpand, NO);
    }
    self.photoItemBtn.selected = NO;
    self.photoItemBtn.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
    self.videoItemBtn.selected = YES;
    self.videoItemBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    !self.videoItemSelectHandler ?: self.videoItemSelectHandler();
}

/// 关闭展开状态
- (void)closeExpand {
    self.listExpand = !self.listExpand;
    UIImage *image = [UIImage tz_imageNamedFromMyBundle:@"icon_arrow_down_small"];
    if (self.listExpand) {
        image = [self flipImage:image horizontal:YES vertical:YES];
    }
    [self.photoItemBtn setImage:image forState:UIControlStateNormal];
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    CGFloat navH = UIApplication.sharedApplication.statusBarFrame.size.height + 44;
    if (point.y < navH) {
        return [super hitTest:point withEvent:event];
    }
    return nil;
}

/// 图片翻转
- (UIImage *)flipImage:(UIImage *)image horizontal:(BOOL)horizontal vertical:(BOOL)vertical {
    if (!image.CGImage) return nil;
    size_t width = (size_t)CGImageGetWidth(image.CGImage);
    size_t height = (size_t)CGImageGetHeight(image.CGImage);
    size_t bytesPerRow = width * 4;
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, width, height, 8, bytesPerRow, colorSpace, kCGBitmapByteOrderDefault | kCGImageAlphaPremultipliedFirst);
    CGColorSpaceRelease(colorSpace);
    if (!context) return nil;
    
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), image.CGImage);
    UInt8 *data = (UInt8 *)CGBitmapContextGetData(context);
    if (!data) {
        CGContextRelease(context);
        return nil;
    }
    vImage_Buffer src = { data, height, width, bytesPerRow };
    vImage_Buffer dest = { data, height, width, bytesPerRow };
    if (vertical) {
        vImageVerticalReflect_ARGB8888(&src, &dest, kvImageBackgroundColorFill);
    }
    if (horizontal) {
        vImageHorizontalReflect_ARGB8888(&src, &dest, kvImageBackgroundColorFill);
    }
    CGImageRef imgRef = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    UIImage *img = [UIImage imageWithCGImage:imgRef scale:image.scale orientation:image.imageOrientation];
    CGImageRelease(imgRef);
    return img;
}

/// 对button的文字和图片重新布局
- (void)relayoutButton:(UIButton *)button imageTitleSpace:(CGFloat)space {
    CGFloat imageWith = button.imageView.image.size.width;
    
    CGFloat labelWidth = 0.0;
    CGFloat labelHeight = 0.0;
    if ([UIDevice currentDevice].systemVersion.floatValue >= 8.0) {
        labelWidth = button.titleLabel.intrinsicContentSize.width;
        labelHeight = button.titleLabel.intrinsicContentSize.height;
    } else {
        labelWidth = button.titleLabel.frame.size.width;
        labelHeight = button.titleLabel.frame.size.height;
    }
    UIEdgeInsets imageEdgeInsets = UIEdgeInsetsMake(0, labelWidth+space/2.0, 0, -labelWidth-space/2.0);
    UIEdgeInsets labelEdgeInsets = UIEdgeInsetsMake(0, -imageWith-space/2.0, 0, imageWith+space/2.0);
    
    button.titleEdgeInsets = labelEdgeInsets;
    button.imageEdgeInsets = imageEdgeInsets;
}

#pragma mark - Getter

- (UIButton *)backBtn {
    if (!_backBtn) {
        _backBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_backBtn setImage:[UIImage tz_imageNamedFromMyBundle:@"icon_close"] forState:UIControlStateNormal];
        [_backBtn addTarget:self action:@selector(backAcion) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backBtn;
}

- (UIButton *)photoItemBtn {
    if (!_photoItemBtn) {
        _photoItemBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_photoItemBtn setTitle:@"照片" forState:UIControlStateNormal];
        [_photoItemBtn setImage:[UIImage tz_imageNamedFromMyBundle:@"icon_arrow_down_small"] forState:UIControlStateNormal];
        [self relayoutButton:_photoItemBtn imageTitleSpace:0];
        [_photoItemBtn setTitleColor:[UIColor colorWithRed:(182)/255.0 green:(183)/255.0 blue:(186)/255.0 alpha:(1)] forState:UIControlStateNormal];
        [_photoItemBtn setTitleColor:UIColor.whiteColor forState:UIControlStateSelected];
        _photoItemBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
        _photoItemBtn.backgroundColor = UIColor.clearColor;
        [_photoItemBtn addTarget:self action:@selector(selectPhotoAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _photoItemBtn;
}

- (UIButton *)videoItemBtn {
    if (!_videoItemBtn) {
        _videoItemBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_videoItemBtn setTitle:@"视频" forState:UIControlStateNormal];
        [_videoItemBtn setTitleColor:[UIColor colorWithRed:(182)/255.0 green:(183)/255.0 blue:(186)/255.0 alpha:(1)] forState:UIControlStateNormal];
        [_videoItemBtn setTitleColor:UIColor.whiteColor forState:UIControlStateSelected];
        _videoItemBtn.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _videoItemBtn.backgroundColor = UIColor.clearColor;
        [_videoItemBtn addTarget:self action:@selector(selectVideoAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _videoItemBtn;
}

@end
