//
//  GCPhotoItemCell.m
//  TZImagePickerController
//
//  Created by 谭真 on 16/1/3.
//  Copyright © 2016年 谭真. All rights reserved.
//

#import "QX9_GCPhotoItemCell_MY7.h"
#import "UIView+TZLayout.h"
#import <Photos/Photos.h>
#import <AssetsLibrary/AssetsLibrary.h>
#import "TZImagePickerController.h"

#import <Masonry/Masonry.h>
#import <GCPublic/GCModuleService.h>

@implementation QX9_GCPhotoItemCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        _imageView = [[UIImageView alloc] init];
        _imageView.layer.cornerRadius = 10;

        _imageView.backgroundColor = [UIColor groupTableViewBackgroundColor];//[UIColor colorWithWhite:1.000 alpha:0.500];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.clipsToBounds = YES;
        [self addSubview:_imageView];

        self.layer.cornerRadius = 10;
        self.clipsToBounds = YES;
        
        _videoImageView = [[UIImageView alloc] init];
//        _videoImageView.image = [UIImage imageNamedFromMyBundle:@"MMVideoPreviewPlay"];
        _videoImageView.contentMode = UIViewContentModeScaleAspectFill;
        _videoImageView.hidden = YES;
        [self addSubview:_videoImageView];
        
        _deleteBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_deleteBtn setImage:[GCModuleService imageNamed:@"moment_icon_photo_delete"] forState:UIControlStateNormal];
        _deleteBtn.frame = CGRectMake(self.tz_width - 36, 0, 36, 36);
        _deleteBtn.imageEdgeInsets = UIEdgeInsetsMake(-20, 0, 0, -20);
        _deleteBtn.alpha = 0.6;
        [self addSubview:_deleteBtn];
        
        _statusLb = [[UILabel alloc] initWithFrame:CGRectMake(self.tz_width - 42, 0, 42, 16)];
        _statusLb.text = @"审核中";
        _statusLb.textColor = GCColor_White;
        _statusLb.backgroundColor = GCColor_Main;
        _statusLb.textAlignment = NSTextAlignmentCenter;
        _statusLb.font = GCFont_Regular(10);
        [_statusLb roundCornerRadius:@[@0,@8,@0,@8]];
        _statusLb.hidden = YES;
        [self addSubview:_statusLb];
        
        _statusLb = [[UILabel alloc] initWithFrame:CGRectMake(self.tz_width - 42, 0, 42, 16)];
        _statusLb.text = @"审核中";
        _statusLb.textColor = GCColor_White;
        _statusLb.backgroundColor = GCColor_Main;
        _statusLb.textAlignment = NSTextAlignmentCenter;
        _statusLb.font = GCFont_Regular(10);
        [_statusLb roundCornerRadius:@[@0,@8,@0,@8]];
        _statusLb.hidden = YES;
        [self addSubview:_statusLb];
        
        _failLb = [[UILabel alloc] initWithFrame:self.contentView.bounds];
        _failLb.text = @"未通过";
        _failLb.textColor = GCColor_White;
        _failLb.backgroundColor = [UIColor colorWithHexString:@"000000" alpha:0.6];
        _failLb.textAlignment = NSTextAlignmentCenter;
        _failLb.font = GCFont_Regular(11);
        _failLb.hidden = YES;
//        _failLb.userInteractionEnabled = NO;
        [self addSubview:_failLb];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _imageView.frame = self.bounds;
    CGFloat width = self.tz_width / 3.0;
    _videoImageView.frame = CGRectMake(width, width, width, width);
}

- (void)setAsset:(id)asset {
    _asset = asset;
    if ([asset isKindOfClass:[PHAsset class]]) {
        PHAsset *phAsset = asset;
        _videoImageView.hidden = phAsset.mediaType != PHAssetMediaTypeVideo;
    } else if ([asset isKindOfClass:[ALAsset class]]) {
        ALAsset *alAsset = asset;
        _videoImageView.hidden = ![[alAsset valueForProperty:ALAssetPropertyType] isEqualToString:ALAssetTypeVideo];
    }
 }

- (void)setRow:(NSInteger)row {
    _row = row;
    _deleteBtn.tag = row;
}

- (UIView *)snapshotView {
    UIView *snapshotView = [[UIView alloc]init];
    
    UIView *cellSnapshotView = nil;
    
    if ([self respondsToSelector:@selector(snapshotViewAfterScreenUpdates:)]) {
        cellSnapshotView = [self snapshotViewAfterScreenUpdates:NO];
    } else {
        CGSize size = CGSizeMake(self.bounds.size.width + 20, self.bounds.size.height + 20);
        UIGraphicsBeginImageContextWithOptions(size, self.opaque, 0);
        [self.layer renderInContext:UIGraphicsGetCurrentContext()];
        UIImage * cellSnapshotImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        cellSnapshotView = [[UIImageView alloc]initWithImage:cellSnapshotImage];
    }
    
    snapshotView.frame = CGRectMake(0, 0, cellSnapshotView.frame.size.width, cellSnapshotView.frame.size.height);
    cellSnapshotView.frame = CGRectMake(0, 0, cellSnapshotView.frame.size.width, cellSnapshotView.frame.size.height);
    
    [snapshotView addSubview:cellSnapshotView];
    [cellSnapshotView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(snapshotView);
    }];
    return snapshotView;
}

@end
