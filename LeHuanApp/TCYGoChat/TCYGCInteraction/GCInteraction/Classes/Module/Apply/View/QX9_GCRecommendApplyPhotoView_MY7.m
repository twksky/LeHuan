//
//  GCRecommendApplyPhotoView.m
//  Pods
//
//  Created by HuanZheng on 2022/7/6.
//

#import "QX9_GCRecommendApplyPhotoView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRecommendApplyPhotoView_MY7 ()
//+ 图片
@property (nonatomic, strong) UIImageView *addIconView;
//文案
@property (nonatomic, strong) UILabel *textLab;
//更换标签
@property (nonatomic, strong) UILabel *tagLab;
//类型
@property (nonatomic, strong) UILabel *typeLab;
//上传中遮罩
@property (nonatomic, strong) UIView *loadingMaskView;
//进度
@property (nonatomic, strong) UIProgressView *progressView;
@end

@implementation QX9_GCRecommendApplyPhotoView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = GCColor_Text7;
        self.clipsToBounds = YES;
        self.layer.cornerRadius = 16;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
        
        [self addSubview:self.addIconView];
        [self.addIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(40);
            make.centerX.mas_equalTo(0);
            make.top.mas_equalTo(51);
        }];
        [self addSubview:self.textLab];
        [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.addIconView.mas_bottom).offset(8);
            make.centerX.mas_equalTo(0);
        }];
        [self addSubview:self.imageView];
        [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.loadingMaskView];
        [self.loadingMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.tagLab];
        [self.tagLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 20));
            make.left.top.mas_equalTo(10);
        }];
        [self addSubview:self.typeLab];
        [self.typeLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 20));
            make.top.mas_equalTo(10);
            make.right.mas_equalTo(-10);
        }];
        [self addSubview:self.progressView];
        [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.mas_equalTo(-16);
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(3);
        }];
    }
    return self;
}

/// 点击事件
- (void)tapAction {
    if (self.status == GCRecommendApplyPhotoViewStatusUploading) {
        return;
    }
    !self.didClickHandler ?: self.didClickHandler();
}

/// 设置上传进度
- (void)setUploadProgress:(CGFloat)progress {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.progressView setProgress:progress animated:NO];
    });
}

#pragma mark - Setter

- (void)setStatus:(GCRecommendApplyPhotoViewStatus)status {
    _status = status;
    switch (status) {
        case GCRecommendApplyPhotoViewStatusNone:
            self.imageView.image = nil;
            self.tagLab.hidden = YES;
            self.maskView.hidden = YES;
            self.progressView.hidden = YES;
            self.typeLab.hidden = YES;
            self.addIconView.hidden = NO;
            self.textLab.hidden = NO;
            break;
        case GCRecommendApplyPhotoViewStatusUploading:
            self.tagLab.hidden = YES;
            self.maskView.hidden = NO;
            self.progressView.hidden = NO;
            self.typeLab.hidden = NO;
            self.addIconView.hidden = YES;
            self.textLab.hidden = YES;
            break;
        case GCRecommendApplyPhotoViewStatusReady:
            self.tagLab.hidden = NO;
            self.maskView.hidden = YES;
            self.progressView.hidden = YES;
            self.typeLab.hidden = NO;
            self.addIconView.hidden = YES;
            self.textLab.hidden = YES;
            break;
        default:
            break;
    }
}

- (void)setType:(GCRecommendApplyPhotoViewType)type {
    _type = type;
    switch (type) {
        case GCRecommendApplyPhotoViewTypeImage:
            self.textLab.text = @"上传封面图";
            self.typeLab.text = @"封面";
            break;
        case GCRecommendApplyPhotoViewTypeVideo:
            self.textLab.text = @"上传视频";
            self.typeLab.text = @"视频";
            break;
        default:
            break;
    }
}

#pragma mark - Getter

- (UIImageView *)addIconView {
    if (!_addIconView) {
        _addIconView = [[UIImageView alloc] init];
        _addIconView.image = [GCInteractionModuleService imageNamed:@"interaction_icon_add_img"];
        _addIconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _addIconView;
}

- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.font = GCFont_Regular(12);
        _textLab.textColor = GCColor_Text3;
        _textLab.textAlignment = NSTextAlignmentCenter;
    }
    return _textLab;
}

- (UILabel *)tagLab {
    if (!_tagLab) {
        _tagLab = [[UILabel alloc] init];
        _tagLab.font = GCFont_Regular(12);
        _tagLab.textColor = UIColor.whiteColor;
        _tagLab.textAlignment = NSTextAlignmentCenter;
        _tagLab.backgroundColor = GCColor_Red;
        _tagLab.layer.masksToBounds = YES;
        _tagLab.layer.cornerRadius = 10.f;
        _tagLab.text = @"更换";
        _tagLab.hidden = YES;
    }
    return _tagLab;
}

- (UILabel *)typeLab {
    if (!_typeLab) {
        _typeLab = [[UILabel alloc] init];
        _typeLab.font = GCFont_Regular(12);
        _typeLab.textColor = UIColor.whiteColor;
        _typeLab.textAlignment = NSTextAlignmentCenter;
        _typeLab.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
        _typeLab.layer.masksToBounds = YES;
        _typeLab.layer.cornerRadius = 10.f;
        _typeLab.text = @"封面";
        _typeLab.hidden = YES;
    }
    return _typeLab;
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.backgroundColor = UIColor.clearColor;
    }
    return _imageView;
}

- (UIView *)loadingMaskView {
    if (!_loadingMaskView) {
        _loadingMaskView = [[UIView alloc] init];
        _loadingMaskView.backgroundColor = GCColorFromStringA(@"#FFFFFF", 0.3);
        _loadingMaskView.hidden = YES;
    }
    return _loadingMaskView;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        _progressView.hidden = YES;
        _progressView.tintColor = UIColor.whiteColor;
        _progressView.trackTintColor = GCColorFromStringA(@"#FFFFFF", 0.2);
    }
    return _progressView;
}

@end
