//
//  GCMomentPublishViewController.m
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCMomentPublishViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentLocationView_MY7.h"
#import "UITextView+AFModule.h"
#import "AFTextModule.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCLocationListViewController_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCReqPublishMomentModel_MY7.h"
#import "QX9_GCMomentPublishManager_MY7.h"
#import <IQKeyboardManager/IQKeyboardManager.h>

#import <GCPublic/LxGridViewFlowLayout.h>
#import <GCPublic/QX9_GCPhotoItemCell_MY7.h>
#import "QX9_GCPublishPhotoView_MY7.h"
#import "QX9_GCMomentPublishBrowser_MY7.h"
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import "TZImageManager.h"

@interface QX9_GCMomentPublishViewController_MY7 ()
//关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
//发送按钮
@property (nonatomic, strong) UIButton *sendBtn;
//输入文本框
@property (nonatomic, strong) UITextView *inputTextView;
//图片
@property (nonatomic, strong) QX9_GCPublishPhotoView_MY7 *photoListView;
//位置
@property (nonatomic, strong) QX9_GCMomentLocationView_MY7 *locationView;
//视频
@property (nonatomic, strong) UIImageView *videoView;
//发送数据
@property (nonatomic, strong) QX9_GCReqPublishMomentModel_MY7 *reqModel;
//图片视频预览
@property (nonatomic, strong) QX9_GCMomentPublishBrowser_MY7 *browser;
@end

@implementation QX9_GCMomentPublishViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// View的初始化和布局
- (void)setupViews {

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.closeBtn];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.sendBtn];
    [self.view addSubview:self.inputTextView];
    [self.view addSubview:self.photoListView];
    [self.view addSubview:self.locationView];
    [self.view addSubview:self.videoView];
    [self.inputTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(36);
        make.right.mas_equalTo(-36);
        make.top.mas_equalTo(NaviBar_H + 11);
        make.height.mas_equalTo(80);
    }];
    CGSize centerContentSize;
    if (self.selectedPhotos.count) {
        self.photoListView.hidden = NO;
        self.videoView.hidden = YES;
        centerContentSize = [self photoContentSizeWithCount:self.selectedPhotos.count];
        [self.photoListView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(36);
            make.right.mas_equalTo(-36);
            make.top.equalTo(self.inputTextView.mas_bottom).offset(20);
        }];
    } else {
        self.photoListView.hidden = YES;
        self.videoView.hidden = NO;
        centerContentSize = [self videoContentSize];
        [self.videoView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(36);
            make.top.equalTo(self.inputTextView.mas_bottom).offset(20);
            make.size.mas_equalTo(centerContentSize);
        }];
    }
    [self.locationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(36);
        make.top.equalTo(self.inputTextView.mas_bottom).offset(40 + centerContentSize.height);
        make.height.mas_equalTo(32);
    }];

}

/// 数据初始化和绑定
- (void)bindData {
    if (self.selectedPhotos.count) {
        NSMutableArray<GCPhotoListCellItem *> *items = [NSMutableArray array];
        [self.selectedPhotos enumerateObjectsUsingBlock:^(UIImage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            GCPhotoListCellItem *item = [GCPhotoListCellItem new];
            item.localImage = obj;
            item.cornerRadius = 6.f;
            item.asset = self.selectedAssets[idx];
            [items addObject:item];
        }];
        [self.photoListView reloadWithDataArr:items];
    } else {
        self.videoView.image = self.videoCover;
    }
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    [IQKeyboardManager sharedManager].shouldResignOnTouchOutside = YES;
}

/// 返回图片显示区域大小
- (CGSize)photoContentSizeWithCount:(NSUInteger)count {
    CGFloat maxWidth = Screen_W - 72;
    CGFloat height = (maxWidth - 12) / 3;
    if (count < 3) {
        return CGSizeMake(maxWidth, height);
    } else if (count >= 3 && count < 6) {
        return CGSizeMake(maxWidth, 2*height+6);
    } else if (count >= 6 && count <= 9) {
        return CGSizeMake(maxWidth, 3*height+12);
    }
    return CGSizeZero;
}

/// 返回视频显示区域大小
- (CGSize)videoContentSize {
    CGFloat radio = self.videoCover.size.width / self.videoCover.size.height;
    if (radio > 1) {
        return CGSizeMake(182, 182 / radio);
    } else if (radio < 1) {
        return CGSizeMake(182 * radio, 182);
    } else {
        return CGSizeMake(182, 182);
    }
    return CGSizeZero;
}

/// 跳转到位置选择
- (void)jump2LocationSelectController {
    QX9_GCLocationListViewController_MY7 *ctl = [QX9_GCLocationListViewController_MY7 new];
    @weakify(self);
    ctl.didSelectLocationHandler = ^(GCLocationModel * _Nonnull model) {
        @strongify(self);
        self.reqModel.location = model;
        [self.locationView updateViewWithText:[NSString stringWithFormat:@"%@ . %@", model.city, model.detail] isSelected:YES];
    };
    [self.navigationController pushViewController:ctl animated:YES];
}

#pragma mark - Action

/// 返回按钮
- (void)closeAction {
    [self.inputTextView resignFirstResponder];
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"是否确认退出编辑？" msg:@"退出后，动态内撰写的内容将不会保存" leftTitle:@"否" leftAction:^(MWAlerter *alerter) {
        
    } rightTitle:@"是" rightAction:^(MWAlerter *alerter) {
        [self dismissViewControllerAnimated:YES completion:nil];
    } hideWhenTouchOutside:NO];
    maker.superView = self.view;
    [MWAlerter alertMaker:maker];
}

/// 发送动态
- (void)sendAction {
    void(^delayDismissBlock)(void) = ^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self dismissViewControllerAnimated:YES completion:nil];
        });
    };
    [self.inputTextView resignFirstResponder];
    MWToast.showHud().duration(0);
    self.reqModel.text = self.inputTextView.text;
    if (self.photoListView.selectedPhotos.count) {
        self.reqModel.contentType = self.reqModel.text.length ? GCMomentContentTypeTextPhoto : GCMomentContentTypePhoto;
        //取出可能重新排列的图片数据
        NSMutableArray *photosArray = [NSMutableArray array];
        [self.photoListView.selectedPhotos enumerateObjectsUsingBlock:^(GCPhotoListCellItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.isAddType) {
                return;
            }
            [photosArray addObject:obj.localImage];
        }];
        self.selectedPhotos = [photosArray mutableCopy];
        [[QX9_GCMomentPublishManager_MY7 shareInstance] publishMomentWithModel:self.reqModel photos:self.selectedPhotos completion:^(BOOL isSuccess, NSString *errStr) {
            if (!isSuccess) {
                MWToast.showMsg(errStr);
                return;
            }
            MWToast.showMsg(@"动态发布成功");
            delayDismissBlock();
        }];
    } else {
        self.reqModel.contentType = self.reqModel.text.length ? GCMomentContentTypeTextVideo : GCMomentContentTypeVideo;
        GCVideoModel *videoModel = [GCVideoModel new];
        videoModel.width = self.videoCover.size.width;
        videoModel.height = self.videoCover.size.height;
        videoModel.duration = self.videoAsset.duration;
        self.reqModel.video = videoModel;
        [[QX9_GCMomentPublishManager_MY7 shareInstance] publishMomentWithModel:self.reqModel video:self.videoAsset cover:self.videoCover completion:^(BOOL isSuccess, NSString *errStr) {
            if (!isSuccess) {
                MWToast.showMsg(errStr);
                return;
            }
            MWToast.showMsg(@"动态发布成功");
            delayDismissBlock();
        }];
    }
}

/// 视频点击
- (void)videoTapAction {
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) {
        return;
    }
    @weakify(self);
    void(^browserBlock)(NSString *) = ^(NSString *url) {
        @strongify(self);
        self.videoView.userInteractionEnabled = YES;
        GCVideoModel *model = [GCVideoModel new];
        model.cover = (id)self.videoCover;
        model.src = url;
        model.width = (int32_t)self.videoAsset.pixelWidth;
        model.height = (int32_t)self.videoAsset.pixelHeight;
        model.duration = self.videoAsset.duration;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.browser browseWithDataSource:[NSMutableArray arrayWithObject:model] currentIndex:0 type:GCMomentBrowserTypeVideo];
        });
    };
    
    NSString *videoPath = [QX9_GCMomentPublishManager_MY7 getVideoOutputCacheWithAsset:self.videoAsset];
    if (videoPath.length) {
        browserBlock(videoPath);
        return;
    }
    MWToast *toast = MWToast.duration(0).showHud();
    self.videoView.userInteractionEnabled = NO;
    [[TZImageManager manager] getVideoOutputPathWithAsset:self.videoAsset success:^(NSString *outputPath) {
        [toast hide];
        browserBlock(outputPath);
        [QX9_GCMomentPublishManager_MY7 setVideoOutputCache:self.videoAsset localPath:outputPath];
    } failure:^(NSString *errorMessage, NSError *error) {
        [toast hide];
        MWToast.showMsg(@"获取视频失败");
    }];
}

#pragma mark - Getter

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        _closeBtn.frame = CGRectMake(0, 0, 30, 30);
        [_closeBtn setImage:[GCModuleService imageNamed:@"icon_nav_close_black"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_sendBtn setTitle:@"发布" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _sendBtn.titleLabel.font = GCFont_Regular(14);
        _sendBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _sendBtn.layer.cornerRadius = 8.0f;
        _sendBtn.frame = CGRectMake(0, 0, 50, 30);
        [_sendBtn addTarget:self action:@selector(sendAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}


- (UITextView *)inputTextView {
    if (!_inputTextView) {
        _inputTextView = [[UITextView alloc] init];
        _inputTextView.font = GCFont_Regular(14);
        _inputTextView.module.maxLenght = 200;
        _inputTextView.module.placeholderLb.text = @"记录这一刻，给懂你的人";
        _inputTextView.module.placeholderLb.textColor = GCColor_Text4;
        _inputTextView.module.placeholderLb.font = GCFont_Regular(14);
        [_inputTextView removeConstraints:_inputTextView.constraints];
        [_inputTextView.module.placeholderLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(8);
            make.left.mas_equalTo(7);
        }];
    }
    return _inputTextView;
}

- (QX9_GCPublishPhotoView_MY7 *)photoListView {
    if (!_photoListView) {
        _photoListView = [[QX9_GCPublishPhotoView_MY7 alloc] initWithFrame:CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width - 36*2, 100) numOfItemInRow:3 margin:0 maxPicNum:9];
        _photoListView.itemMargin = 6;
        _photoListView.showView = self;
        //是否显示删除
        _photoListView.needShowDeleteBtn = YES;
        
        @weakify(self);
        [_photoListView setItemClickBlk:^(GCPhotoListCellItem *item, NSInteger currIndex, NSMutableArray<GCPhotoListCellItem *> *selectedPhotos) {
            @strongify(self);
            [self.browser browseWithDataSource:self.photoListView.selectedPhotos currentIndex:currIndex type:GCMomentBrowserTypePhoto];
        }];
        [_photoListView frameChange:^(CGRect frame) {
            @strongify(self);
            self.videoView.hidden = YES;
            self.photoListView.hidden = NO;
            [self.photoListView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(frame.size.height);
                make.left.mas_equalTo(36);
                make.right.mas_equalTo(-36);
                make.top.equalTo(self.inputTextView.mas_bottom).offset(20);
            }];
            [self.locationView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.inputTextView.mas_bottom).offset(40 + frame.size.height);
            }];
        }];
        _photoListView.didPickVideoHandler = ^(UIImage * _Nonnull cover, PHAsset * _Nonnull videoAsset) {
            @strongify(self);
            self.videoCover = cover;
            self.videoAsset = videoAsset;
            self.selectedPhotos = nil;
            self.selectedAssets = nil;
            self.videoView.hidden = NO;
            self.photoListView.hidden = YES;
            CGSize centerContentSize = [self videoContentSize];
            self.videoView.image = cover;
            self.sendBtn.enabled = YES;
            self.sendBtn.alpha = 1;
            [self.videoView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.mas_equalTo(36);
                make.top.equalTo(self.inputTextView.mas_bottom).offset(20);
                make.size.mas_equalTo(centerContentSize);
            }];
            [self.locationView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.inputTextView.mas_bottom).offset(40 + centerContentSize.height);
            }];
        };
        _photoListView.selectPhotosChangeHandler = ^(NSInteger count) {
            @strongify(self);
            self.sendBtn.enabled = count > 0;
            self.sendBtn.alpha = count > 0 ? 1 : 0.3;
        };
    }
    return _photoListView;
}

- (QX9_GCMomentLocationView_MY7 *)locationView {
    if (!_locationView) {
        _locationView = [[QX9_GCMomentLocationView_MY7 alloc] init];
        @weakify(self);
        _locationView.didClickHandler = ^{
            @strongify(self);
            BOOL permiss =  [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
            if (!permiss) {
                @weakify(self);
               [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
                   @strongify(self);
                   if (granted) {
                       [self jump2LocationSelectController];
                   } else {
                       [MWAlerter alertLocation];
                   }
               }];
            } else {
                [self jump2LocationSelectController];
            }
        };
        _locationView.didCleanHandler = ^{
            @strongify(self);
            self.reqModel.location = nil;
        };
    }
    return _locationView;
}

- (UIImageView *)videoView {
    if (!_videoView) {
        _videoView = [[UIImageView alloc] init];
        _videoView.userInteractionEnabled = YES;
        UIImageView *indicator = [[UIImageView alloc] initWithImage:[GCMomentModuleService imageNamed:@"moment_icon_video_indicator"]];
        [_videoView addSubview:indicator];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoTapAction)];
        [_videoView addGestureRecognizer:tapGesture];
        [indicator mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(44, 44));
            make.center.mas_equalTo(0);
        }];
        _videoView.layer.masksToBounds = YES;
        _videoView.layer.cornerRadius = 6.f;
    }
    return _videoView;
}

- (QX9_GCReqPublishMomentModel_MY7 *)reqModel {
    if (!_reqModel) {
        _reqModel = [QX9_GCReqPublishMomentModel_MY7 new];
    }
    return _reqModel;
}

- (QX9_GCMomentPublishBrowser_MY7 *)browser {
    if (!_browser) {
        _browser = [[QX9_GCMomentPublishBrowser_MY7 alloc] init];
        @weakify(self);
        _browser.deleteHandler = ^(NSInteger index) {
            @strongify(self);
            if (self.browser.type == GCMomentBrowserTypePhoto) {
                [self.photoListView reloadData];
                self.sendBtn.enabled = self.photoListView.selectedPhotos.count > 0;
                self.sendBtn.alpha = self.photoListView.selectedPhotos.count > 0 ? 1 : 0.3;
            } else {
                [self.photoListView reloadWithDataArr:[NSMutableArray array]];
                self.videoAsset = nil;
                self.videoCover = nil;
                self.sendBtn.enabled = NO;
                self.sendBtn.alpha = 0.3;
            }
        };
        _browser.getTransitionViewHandler = ^UIView * _Nonnull(NSInteger index) {
            @strongify(self);
            if (self.browser.type == GCMomentBrowserTypePhoto) {
                return [self.photoListView getImageViewWithIndex:index];
            }
            if (self.videoAsset) {
                return self.videoView;
            }
            return nil;
        };
    }
    return _browser;
}

@end
