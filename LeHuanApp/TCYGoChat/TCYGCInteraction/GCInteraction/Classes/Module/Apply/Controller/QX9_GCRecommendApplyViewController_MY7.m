//
//  GCRecommendApplyViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/7/6.
//

#import "QX9_GCRecommendApplyViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRecommendApplyPhotoView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "TZImagePickerController.h"
#import <GCPublic/GCApi+Public.h>
#import "QX9_GCRecommendApplyWaitingViewController_MY7.h"
#import "QX9_GCVideoStyleSelectViewController_MY7.h"
#import "TCYGCApi+Interaction.h"
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCVideoRecommendModel.h"
#import "QX9_GCGetImageColorTool_MY7.h"

@interface QX9_GCRecommendApplyViewController_MY7 ()<TZImagePickerControllerDelegate>
//图片选择区域
@property (nonatomic, strong) QX9_GCRecommendApplyPhotoView_MY7 *imgView;
//视频选择区域
@property (nonatomic, strong) QX9_GCRecommendApplyPhotoView_MY7 *videoView;
//说明文本
@property (nonatomic, strong) UILabel *textLab;
//下一步按钮
@property (nonatomic, strong) UIButton *nextBtn;
//请求参数
@property (nonatomic, strong) GCRecommendVideoInfo *reqModel;
@end

@implementation QX9_GCRecommendApplyViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view 初始化和布局
- (void)setupViews {
    CGFloat width = (Screen_W - 42) / 2;
    [self.view addSubview:self.imgView];
    [self.imgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.width.height.mas_equalTo(width);
        make.top.mas_equalTo(NaviBar_H+10);
    }];
    [self.view addSubview:self.videoView];
    [self.videoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.width.height.mas_equalTo(width);
        make.top.mas_equalTo(NaviBar_H+10);
    }];
    [self.view addSubview:self.textLab];
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.videoView.mas_bottom).offset(16);
        make.leading.mas_equalTo(16);
        make.trailing.mas_equalTo(-16);
    }];
    [self.view addSubview:self.nextBtn];
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.mas_equalTo(16);
        make.trailing.mas_equalTo(-16);
        make.height.mas_equalTo(44);
        make.bottom.mas_equalTo(-(SafeArea_H+10));
    }];
}

/// 数据初始化
- (void)bindData {
    self.title = @"申请上推荐";
    self.reqModel = GCRecommendVideoInfo.new;
    self.reqModel.clipStyle = GCVideoClipStyleScaleAspectFit;
    if (self.isReSubmitMode) {
        GCRecommendVideoInfo *model = MWCache.videoRecommendApplyInfo.passVideo;
        [self.imgView.imageView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(model.cover)] placeholderImage:PlaceholderImage_Default];
        [self.videoView.imageView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(model.firstFrame)] placeholderImage:PlaceholderImage_Default];
        self.imgView.status = GCRecommendApplyPhotoViewStatusReady;
        self.videoView.status = GCRecommendApplyPhotoViewStatusReady;
        self.nextBtn.enabled = YES;
        self.reqModel = model;
//        self.videoView.imageView.contentMode = model.clipStyle == GCVideoClipStyleScaleAspectFill ? UIViewContentModeScaleAspectFill : UIViewContentModeScaleAspectFit;
    }
}

/// 下一步事件
- (void)nextAction {
    @weakify(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCRecommendApplyWaitingViewController_MY7 *ctl = QX9_GCRecommendApplyWaitingViewController_MY7.new;
        [self.navigationController pushViewController:ctl animated:YES];
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] applyVideoRecommendWithParam:[self.reqModel yy_modelToJSONObject]];

}

/// 图片或者视频选择
- (void)selectAction:(BOOL)isVideo {
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (imagePickerController == nil) {
            return;
        }
        imagePickerController.allowPickingVideo = isVideo;
        imagePickerController.allowPickingImage = !isVideo;
        imagePickerController.videoMaximumDuration = 15;
        imagePickerController.allowPickingMultipleVideo = NO;
        imagePickerController.autoDismiss = NO;
        imagePickerController.allowTakeVideo = NO;
        imagePickerController.allowTakePicture = NO;
//        imagePickerController.ignorePreViewVideo = YES;
        imagePickerController.allowCrop = YES;
        imagePickerController.cropRect = CGRectMake(0, (Screen_H - Screen_W)/2, Screen_W, Screen_W);

        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

/// 上传视频
- (void)uploadVideo:(UIImage *)coverImg asset:(PHAsset *)asset {
    self.nextBtn.enabled = NO;
    self.videoView.status = GCRecommendApplyPhotoViewStatusUploading;
    [self.videoView setUploadProgress:0];
    @weakify(self);
    [[TZImageManager manager] getVideoOutputPathWithAsset:asset success:^(NSString *outputPath) {
        @strongify(self);
        if (outputPath.length == 0) {
            MWToast.show(@"获取视频失败");
            return;
        }
        // 判断视频大小todo
        CGFloat fileSize = [NSData dataWithContentsOfFile:outputPath].length / 1024.0 / 1024.0;
        if (fileSize > 30.0) {
            MWToast.show(@"视频不可超过30M哦~");
            return;
        }
        self.videoView.imageView.image = coverImg;
        NSData *imgData = UIImagePNGRepresentation(coverImg);
        [QX9_GCGetImageColorTool_MY7 getImageColorWithImage:coverImg completion:^(NSString * _Nonnull colorHex) {
            self.reqModel.color = colorHex;
            @weakify(self);
            [GCApi uploadFileWithData:imgData filePath:nil fileType:GCFileTypeImage bucketType:GCOssBucketType_Album progress:^(float progress) {
                @strongify(self);
                [self.videoView setUploadProgress:progress * 0.1];
            } completion:^(MWResponseModel *response) {
                @strongify(self);
                if (response.isSuccess) {
                    NSString *url = response.data;
                    self.reqModel.firstFrame = url;
                    self.reqModel.duration = asset.duration;
                    self.reqModel.width = coverImg.size.width;
                    self.reqModel.height = coverImg.size.height;
                    [self uploadVideoWithPath:outputPath];
                } else {
                    MWToast.show(@"上传失败");
                    self.videoView.status = GCRecommendApplyPhotoViewStatusNone;
                    self.nextBtn.enabled = NO;
                }
            }];
        }];

    } failure:^(NSString *errorMessage, NSError *error) {
        @strongify(self);
        MWToast.show(@"上传失败");
        self.videoView.status = GCRecommendApplyPhotoViewStatusNone;
        self.nextBtn.enabled = NO;
    }];
}

/// 上传视频
- (void)uploadVideoWithPath:(NSString *)path {
    @weakify(self);
    [GCApi uploadFileWithData:nil filePath:path fileType:GCFileTypeVideo bucketType:GCOssBucketType_Album progress:^(float progress) {
        @strongify(self);
        [self.videoView setUploadProgress:progress * 0.9 + 0.1];
    } completion:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            NSString *url = response.data;
            self.videoView.status = GCRecommendApplyPhotoViewStatusReady;
            if (self.imgView.status == GCRecommendApplyPhotoViewStatusReady) {
                self.nextBtn.enabled = YES;
            }
            self.reqModel.url = url;
        } else {
            self.videoView.status = GCRecommendApplyPhotoViewStatusNone;
            self.nextBtn.enabled = NO;
        }
    }];
}

/// 上传图片
- (void)uploadImage:(UIImage *)image {
    self.nextBtn.enabled = NO;
    self.imgView.imageView.image = image;
    self.imgView.status = GCRecommendApplyPhotoViewStatusUploading;
    [self.imgView setUploadProgress:0];
    NSData *imgData = UIImagePNGRepresentation(image);
    @weakify(self);
    [GCApi uploadFileWithData:imgData filePath:nil fileType:GCFileTypeImage bucketType:GCOssBucketType_Album progress:^(float progress) {
        @strongify(self);
        [self.imgView setUploadProgress:progress];
    } completion:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            NSString *url = response.data;
            self.imgView.status = GCRecommendApplyPhotoViewStatusReady;
            if (self.videoView.status == GCRecommendApplyPhotoViewStatusReady) {
                self.nextBtn.enabled = YES;
            }
            self.reqModel.cover = url;
        } else {
            MWToast.show(@"上传失败");
            self.imgView.status = GCRecommendApplyPhotoViewStatusNone;
            self.nextBtn.enabled = NO;
        }
    }];
}

#pragma mark - TZImagePickerControllerDelegate

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self uploadImage:photos.firstObject];
}

- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    if (asset.duration > 15.5) {
        MWToast.showMsg(@"最大只能选择15s以内的视频");
        return;
    }
    if (asset.duration < 5) {
        MWToast.showMsg(@"不能选择低于5s内的视频");
        return;
    }
    QX9_GCVideoStyleSelectViewController_MY7 *ctl = QX9_GCVideoStyleSelectViewController_MY7.new;
    ctl.coverImg = coverImage;
    @weakify(ctl);
    ctl.backHandler = ^{
        @strongify(ctl);
        [ctl.navigationController popViewControllerAnimated:YES];
    };
    @weakify(self);
    ctl.doneHandler = ^(BOOL selectSquareOp) {
        @strongify(self);
        [self uploadVideo:coverImage asset:asset];
        self.reqModel.clipStyle = selectSquareOp ? GCVideoClipStyleScaleAspectFill : GCVideoClipStyleScaleAspectFit;
//        self.videoView.imageView.contentMode = selectSquareOp ? UIViewContentModeScaleAspectFill : UIViewContentModeScaleAspectFit;
        [picker dismissViewControllerAnimated:YES completion:nil];
    };
    [picker pushViewController:ctl animated:YES];
}

- (BOOL)allowDisplayGif {
    return NO;
}

#pragma mark - Getter

- (QX9_GCRecommendApplyPhotoView_MY7 *)imgView {
    if (!_imgView) {
        _imgView = [[QX9_GCRecommendApplyPhotoView_MY7 alloc] init];
        _imgView.type = GCRecommendApplyPhotoViewTypeImage;
        @weakify(self);
        _imgView.didClickHandler = ^{
            @strongify(self);
            [self selectAction:NO];
        };
    }
    return _imgView;
}

- (QX9_GCRecommendApplyPhotoView_MY7 *)videoView {
    if (!_videoView) {
        _videoView = [[QX9_GCRecommendApplyPhotoView_MY7 alloc] init];
        _videoView.type = GCRecommendApplyPhotoViewTypeVideo;
        @weakify(self);
        _videoView.didClickHandler = ^{
            @strongify(self);
            [self selectAction:YES];
        };
    }
    return _videoView;
}

- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.text = @"上传照片/视频\n1、请露出正脸和上半身或全身，展现更美的自己；\n2、可以展示自己的颜值、身材、才艺等；\n3、上传照片/视频宽高比为1:1;\n4、视频时长应为5~15秒，且大小不超过30MB；\n5、封面和视频必须是本人，否则审核将会无法通过。";
        _textLab.font = GCFont_Regular(14);
        _textLab.textColor = GCColor_Text4;
        _textLab.textAlignment = NSTextAlignmentLeft;
        _textLab.numberOfLines = 0;
    }
    return _textLab;
}

- (UIButton *)nextBtn {
    if (!_nextBtn) {
        _nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_nextBtn setTitle:@"下一步" forState:UIControlStateNormal];
        [_nextBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _nextBtn.titleLabel.font = GCFont_Regular(16);
        _nextBtn.layer.cornerRadius = 10.0f;
        _nextBtn.layer.masksToBounds = YES;
        UIImage *normalImg = [UIImage imageWithColor:GCColor_Red size:CGSizeMake(Screen_W-32, 44)];
        UIImage *disableImg = [UIImage imageWithColor:GCColorFromStringA(@"#F53A67", 0.3) size:CGSizeMake(Screen_W-32, 44)];
        [_nextBtn setBackgroundImage:normalImg forState:UIControlStateNormal];
        [_nextBtn setBackgroundImage:disableImg forState:UIControlStateDisabled];
        [_nextBtn addTarget:self action:@selector(nextAction) forControlEvents:UIControlEventTouchUpInside];
        _nextBtn.enabled = NO;
    }
    return _nextBtn;
}

@end
