//
//  GCUserInfoAblumViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/17.
//

#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import <GCPublic/LxGridViewFlowLayout.h>
#import <GCPublic/QX9_GCPhotoItemCell_MY7.h>

#import "HXCollectionView.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"
#import "QX9_GCPhotoListModel_MY7.h"

#import <GCPublic/UIScrollView+GCRefresh.h>
#import "QX9_GCBrowserViewController_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCAlbumVideoRecommendView_MY7.h"
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"


@interface QX9_GCUserInfoAblumViewController_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout,AFBrowserDelegate>

/// 图片选择
@property (nonatomic, strong) HXCollectionView * photoSelectView;

/// 上传按钮
@property (nonatomic, strong) UIButton * uploadBtn;


/// 是否更新了
@property (nonatomic, assign) BOOL isUpdate;

/// 视频推荐显示区域
@property (nonatomic, strong) QX9_GCAlbumVideoRecommendView_MY7 *videoContainView;
/// 相册标题
@property (nonatomic, strong) UILabel *photosTitleLab;
/// 描述
@property (nonatomic, strong) YYLabel *descLab;
@end

@implementation QX9_GCUserInfoAblumViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [self setupDataIsNext:NO];
    [self getVideoRecommendInfo];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    if (self.isUpdate) {
        !self.updateBlk?:self.updateBlk();
    }
}

#pragma mark- Data
/// 获取数据
- (void)setupDataIsNext:(BOOL)next {
    
    if (!next) {
        [self.photoSelectView.selectedPhotos removeAllObjects];
        [self.photoSelectView.collectionV reloadData];
    }
    WeakSelf(self);
    
    [[[self.api makeDataClass:[QX9_GCPhotoListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (response.isSuccess) {
                QX9_GCPhotoListModel_MY7 * model = response.data;
                [self.photoSelectView.collectionV refreshSuccessWithNextPosition:model.nextPos];
                [self.photoSelectView.collectionV refreshSuccessWithHasNextPage:model.hasNext];
                
                [self.photoSelectView.selectedPhotos addObjectsFromArray:model.list];
                [self.photoSelectView.collectionV reloadData];
                
            } else {
                [self.photoSelectView.collectionV refreshFailure];
                MWToast.showMsg(response.msg);
            }
    }] getPhotoListWithPos:self.photoSelectView.collectionV.nextPosition size:50 userId:MWCache.user.userId];
}

/// 获取视频推荐信息
- (void)getVideoRecommendInfo {
    WeakSelf(self);
    [[[[self.api makeDataClass:GCRecommendApplyModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        GCRecommendApplyModel *model = response.data;
        [weakself reloadViewWithVideoRecommendInfo:model];
    }] makeFailureHandler:^(MWResponseModel *response) {
        [weakself reloadViewWithVideoRecommendInfo:MWCache.videoRecommendApplyInfo];
    }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:NO];
}

/// 视频推荐信息刷新
- (void)reloadViewWithVideoRecommendInfo:(GCRecommendApplyModel *)model {
    if (model.passVideo.url.length) {
        [self.photosTitleLab mas_updateConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.descLab.mas_bottom).offset(152);
        }];
        [self.view addSubview:self.videoContainView];
        [self.videoContainView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(98);
            make.top.equalTo(self.descLab.mas_bottom).offset(28);
        }];
        BOOL underReview = GCApplyVideoRecommendStatusReview == model.latestApplyStatus;
        [self.videoContainView reloadWithCover:model.passVideo.cover videoFirstFrame:model.passVideo.firstFrame underReview:underReview];
    }
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    self.title = @"我的相册";
    self.view.backgroundColor = UIColor.whiteColor;
    
    YYLabel * desLab = [YYLabel new];
    desLab.backgroundColor = [UIColor whiteColor];
    desLab.numberOfLines = 0;
    desLab.font = GCFont_Regular(12);
    desLab.textColor = GCColor_Text4;
    desLab.textContainerInset = UIEdgeInsetsMake(0, 10, 0, 10);
    
    NSString * str = @"1.拖拽照片可以更改排序\n2.本人的清晰正面照才会被展示在个人资料中";
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    
    NSMutableParagraphStyle * paragraph = [[NSMutableParagraphStyle alloc] init];
    paragraph.lineSpacing = 5;
    paragraph.alignment = NSTextAlignmentLeft;
    
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text4,NSParagraphStyleAttributeName:paragraph} range:NSMakeRange(0, str.length)];
    
    desLab.attributedText = attStr;
    self.descLab = desLab;
    [self.view addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.offset(10 + NaviBar_H);
        make.height.mas_equalTo(64);
    }];
    
    [desLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    [self.view addSubview:self.uploadBtn];
    [_uploadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(50);
        make.bottom.offset(-10 - SafeArea_H);
    }];
    
    UILabel *titleLab = [[UILabel alloc] init];
    titleLab.font = GCFont_Semibold(14);
    titleLab.textColor = GCColor_Text1;
    titleLab.textAlignment = NSTextAlignmentLeft;
    titleLab.text = @"图片相册";
    self.photosTitleLab = titleLab;
    [self.view addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLab.mas_bottom).offset(28);
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(18);
    }];
    
    [self.view addSubview:self.photoSelectView];
    [self.photoSelectView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.equalTo(titleLab.mas_bottom).offset(0);
        make.bottom.equalTo(self.uploadBtn.mas_top).offset(-10);
    }];
    
    __weak typeof(self) weakSelf = self;
    [self.photoSelectView.collectionV attachRefreshHeaderBlock:^{
        [weakSelf setupDataIsNext:NO];
    }];
    [self.photoSelectView.collectionV attachRefreshFooterBlock:^{
        [weakSelf setupDataIsNext:YES];
    }];
    
    
}

#pragma mark- Event

/// 上传图片
- (void)uploadAction {
    
   
    
    //第一次操作 给alert提示
    if (MWCache.isFirstUploadAlbum) {
        NSDictionary* infoDict =[[NSBundle mainBundle] infoDictionary];
        NSString*appName =[infoDict objectForKey:@"CFBundleDisplayName"];
    
        NSString * msg =  [NSString stringWithFormat:@"%@提倡真实交友，请上传本人照片。\n上传4张以上照片,还可以获得系统奖励红包哦~",appName];
        WeakSelf(self);
        [MWAlerter alertTitle: [NSString stringWithFormat:@"%@小秘书",appName] msg:msg leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
            
            MWCache.isFirstUploadAlbum = NO;
            [weakself uploadAction];
            
        } hideWhenTouchOutside:YES];
        return;
    }
        
    if (![GCRtcModuleService tipRtcIfHasCall:YES])  {

        //打开相册
        WeakSelf(self);
        [self.photoSelectView pushImagePickerControllerWithHandle:^(UIImage *img) {
            //选中图片 直接上传
            StrongSelf(self);
            WeakSelf(self);
           [[self.api makeHudOption:MWProgressHudOptionAll] uploadImage:img progress:^(float progress) {
                
            } completion:^(NSString *url) {
                StrongSelf(self);
                WeakSelf(self);
                [[[[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeDataKeyPath:@"data.photo"] makeDataClass:[QX9_GCAlbumPhotoModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(self);
                    if (response.isSuccess) {
                        QX9_GCAlbumPhotoModel_MY7 * model = response.data;
                        [self.photoSelectView addImgItem:model];
                        self.isUpdate = YES;
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                    
                }] addPhotoWithSrc:url];
                
            }];
        }];
        
    }
    
   
}


#pragma mark- Getting
- (HXCollectionView *)photoSelectView {
    if (!_photoSelectView) {
        _photoSelectView = [[HXCollectionView alloc] initWithFrame:CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width, 100) numOfItemInRow:5 margin:16 maxPicNum:INT_MAX];
        _photoSelectView.itemMargin = 7;
        _photoSelectView.showView = self;
        //是否显示删除
        _photoSelectView.needShowDeleteBtn = NO;
        //添加是否在第一个
        _photoSelectView.addBtnShowFirst = YES;
        
        WeakSelf(self);
        
        [_photoSelectView frameChange:^(CGRect frame) {
            StrongSelf(self);
            [self->_photoSelectView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(@(frame.size.height));
            }];
        }];
    
        [_photoSelectView setCallAlbumBlk:^{
            StrongSelf(self);
            //打开相册
            [self uploadAction];
        }];
        
//        [_photoSelectView setNewItemClickBlk:^(UIView *indexView, QX9_GCAlbumPhotoModel_MY7 *item, NSInteger currIndex, NSMutableArray<QX9_GCAlbumPhotoModel_MY7 *> *selectedPhotos) {
//
//        }];
        
        [_photoSelectView setItemClickBlk:^(QX9_GCAlbumPhotoModel_MY7 *item, NSInteger currIndex, NSMutableArray<QX9_GCAlbumPhotoModel_MY7 *> *selectedPhotos) {
            StrongSelf(self);
           //浏览图片
            QX9_GCBrowserViewController_MY7 * browser = [QX9_GCBrowserViewController_MY7 browseCusModels:selectedPhotos imgKey:@"src" index:currIndex type:AFBrowserTypeDelete];
          
            WeakSelf(browser);
            [browser setDeleteBlk:^(id  _Nonnull item, NSInteger index, void (^ _Nonnull completeUpdateUI)(void)) {
                StrongSelf(self);
                //删除
                WeakSelf(self);
                [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(browser);
                    StrongSelf(self);
                    if (response.isSuccess) {
                        [self.photoSelectView.selectedPhotos removeObjectAtIndex:index];
                        [self.photoSelectView.collectionV reloadData];
                        
                        [browser removeIndexItem:index];
                        self.isUpdate = YES;
                        !completeUpdateUI?:completeUpdateUI();
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }] deletePhotoWithPosition:index];

            }];
            
            browser.imageForDeleteBtnHandler = ^UIImage * _Nonnull(NSInteger index, UIImage * _Nonnull defaultImage) {
                QX9_GCAlbumPhotoModel_MY7 *modelsub = selectedPhotos[index];
                if (modelsub.status == 0) {
                    return nil;
                }
                return defaultImage;
            };
        
            
        }];
        
        [_photoSelectView setExchangeCellBlk:^(QX9_GCAlbumPhotoModel_MY7 *sourceItem, NSIndexPath *desinnationIndexPath, void (^updateUIBlk)(void)) {
            StrongSelf(self);
            WeakSelf(self);
            [[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    //更新UI
                    self.isUpdate = YES;
                    !updateUIBlk?:updateUIBlk();
                } else {
                    MWToast.showMsg(response.msg);
                }
            }] changePhotoPosWithChangeId:sourceItem.albumId position:(int32_t)desinnationIndexPath.row];
        }];
//        _photoSelectView.backgroundColor = [UIColor redColor];
    }
    return _photoSelectView;
}

- (UIButton *)uploadBtn {
    if (!_uploadBtn) {
        _uploadBtn = [UIButton new];
        [_uploadBtn addTarget:self action:@selector(uploadAction)  forControlEvents:UIControlEventTouchUpInside];
        [_uploadBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_uploadBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        _uploadBtn.titleLabel.font = GCFont_Regular(16);
        
        [_uploadBtn setTitle:@"上传靓照" forState:UIControlStateNormal];
        
        _uploadBtn.layer.cornerRadius = 10;
        _uploadBtn.clipsToBounds = YES;
        
        
    }
    return _uploadBtn;
}

- (QX9_GCAlbumVideoRecommendView_MY7 *)videoContainView {
    if (!_videoContainView) {
        _videoContainView = [[QX9_GCAlbumVideoRecommendView_MY7 alloc] init];
        WeakSelf(self);
        _videoContainView.didClickHandler = ^(GCAlbumVideoRecommendViewActionType actionType) {
            switch (actionType) {
                case GCAlbumVideoRecommendViewActionTypeReSubmit:{
                    UIViewController *vc = [GCInteractionModuleService getVideoRecommendViewController:YES];
                    [weakself.navigationController pushViewController:vc animated:YES];
                }
                    break;
                case GCAlbumVideoRecommendViewActionTypeCover:
                case GCAlbumVideoRecommendViewActionTypeVideo:{
                    NSInteger index = actionType == GCAlbumVideoRecommendViewActionTypeCover ? 0 : 1;
                    GCRecommendVideoInfo *videoInfo = MWCache.videoRecommendApplyInfo.passVideo;
                    NSMutableArray *items = [NSMutableArray array];
                    
                    QX9_GCBrowserItemModel_MY7 *coverItem = QX9_GCBrowserItemModel_MY7.new;
                    coverItem.type = GCBrowserTypePhoto;
                    coverItem.imgUrl = videoInfo.cover;
                    [items addObject:coverItem];
                    
                    QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
                    item.type = GCBrowserTypeVideo;
                    item.src = videoInfo.url;
                    item.coverUrl = videoInfo.firstFrame;
                    item.width = videoInfo.width;
                    item.height = videoInfo.height;
                    item.duration = videoInfo.duration;
                    [items addObject:item];
                    [MWAudioPlayer stop];
                    [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
                }
                    break;
                    
                default:
                    break;
            }
        };
    }
    return _videoContainView;
}


@end
