//
//  GCUserInfoAblumViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/17.
//

#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "GCPublic.h"


#import "HXCollectionView.h"




#import "QX9_GCBrowserViewController_MY7.h"

#import "QX9_GCAlbumVideoRecommendView_MY7.h"


#import "UIView+Gradient.h"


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
                QX9_GCPhotoListModel_MY7 * model = [QX9_GCPhotoListModel_MY7 yy_modelWithJSON:response.responseObject];
                [self.photoSelectView.collectionV refreshSuccessWithNextPosition:model.nextPos];
                [self.photoSelectView.collectionV refreshSuccessWithHasNextPage:model.hasNext];
                
                [self.photoSelectView.selectedPhotos addObjectsFromArray:model.list];
                [self.photoSelectView.collectionV reloadData];
                
            } else {
                [self.photoSelectView.collectionV refreshFailure];
                [Global_lh_Current_VC.view showmsg:(response.msg)];
            }
    }] getPhotoListWithPos:self.photoSelectView.collectionV.nextPosition size:50 userId:MWCache.user.userId];
}

/// 获取视频推荐信息
- (void)getVideoRecommendInfo {
   
}

/// 视频推荐信息刷新
- (void)reloadViewWithVideoRecommendInfo:(GCRecommendApplyModel *)model {
   
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    [self fmakeTfunc:@"我的相册"];
    self.view.backgroundColor = UIColor.whiteColor;
    
    YYLabel * desLab = [YYLabel new];
    desLab.backgroundColor = Color(@"#F6F7FA");
    desLab.numberOfLines = 0;
    desLab.font = Fnt(12);
    desLab.textColor = GCColor_Text4;
    desLab.textContainerInset = UIEdgeInsetsMake(0, 16, 0, 16);
    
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
        make.left.offset(0);
        make.right.offset(-0);
        make.top.offset(NaviBar_H);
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
    titleLab.font = Fnt(14);
    titleLab.textColor = GCColor_Text1;
    titleLab.textAlignment = NSTextAlignmentLeft;
    titleLab.text = @"图片相册";
    titleLab.hidden = YES;
    self.photosTitleLab = titleLab;
    [self.view addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(desLab.mas_bottom).offset(28);
        make.top.equalTo(desLab.mas_bottom).offset(0);
        make.left.mas_equalTo(16);
       // make.height.mas_equalTo(18);
        make.height.mas_equalTo(0);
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
        
    if (![GCRtcModuleService tipRtcIfHasCall:YES])  {

        //打开相册
        WeakSelf(self);
        [self.photoSelectView pushImagePickerControllerWithHandle:^(UIImage *img) {
            //选中图片 直接上传
            StrongSelf(self);
            WeakSelf(self);
           [self.api uploadImage:img progress:^(float progress) {
                
            } completion:^(NSString *url) {
                StrongSelf(self);
                WeakSelf(self);
                [[[[self.api makeDataKeyPath:@"data.photo"] makeDataClass:[QX9_GCAlbumPhotoModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(self);
                    if (response.isSuccess) {
                        QX9_GCAlbumPhotoModel_MY7 * model = [QX9_GCPhotoListModel_MY7 yy_modelWithJSON:response.responseObject];
                        [self.photoSelectView addImgItem:model];
                        self.isUpdate = YES;
                    } else {
                        [Global_lh_Current_VC.view showmsg:(response.msg)];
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
                        [Global_lh_Current_VC.view showmsg:(response.msg)];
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
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    //更新UI
                    self.isUpdate = YES;
                    !updateUIBlk?:updateUIBlk();
                } else {
                    [Global_lh_Current_VC.view showmsg:(response.msg)];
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
        //[_uploadBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        _uploadBtn.titleLabel.font = Fnt(16);
        
        [_uploadBtn setTitle:@"上传照片" forState:UIControlStateNormal];
        
        _uploadBtn.layer.cornerRadius = 10;
        _uploadBtn.clipsToBounds = YES;
        
        UIColor *color1 = Color(@"#FF4868");
        UIColor *color2 = Color(@"#FE53B0");
        [_uploadBtn setupGradientViewUpDownWithColors:@[KMainColor,KMainColor]];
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
                    
                }
                    break;
                case GCAlbumVideoRecommendViewActionTypeCover:{
                    
                }
                    break;
                case GCAlbumVideoRecommendViewActionTypeVideo:{
                    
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
