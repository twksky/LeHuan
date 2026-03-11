//
//  GCReportViewController.m
//  AFBrowser
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCReportViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCReportTextView_MY7.h"
#import "QX9_GCReportImageView_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCReportImageBrowser_MY7.h"
#import <GCPublic/GCUserInfoModel.h>
@interface QX9_GCReportViewController_MY7 ()<TZImagePickerControllerDelegate,QX9_GCReportImageViewDelegate_MY7>
/** 文本描述 */
@property (nonatomic, strong) QX9_GCReportTextView_MY7 *descTextView;
/** 图片上传 */
@property (nonatomic, strong) QX9_GCReportImageView_MY7 *listImgView;
/** 图片数组<UIImage *> */
@property (nonatomic, strong) NSMutableArray *imageArr;
/** tzx选择的图片assets */
@property (nonatomic, strong) NSArray *assets;
/** 图片上传 */
@property (nonatomic, strong) TZImagePickerController *tzImagePC;
/** hud */
@property (nonatomic, strong) MWToast *mwHud;
//图片视频预览
@property (nonatomic, strong) QX9_GCReportImageBrowser_MY7 *browser;
/* 登录用户是否是超级管理员身份 */
@property(nonatomic,assign)BOOL isSuperUser;
@end

@implementation QX9_GCReportViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubviews];
    // 获取登录用户角色
    [self requestUserInfo];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self.view endEditing:YES];// 关闭键盘
}


#pragma mark - lazy
/// 文本描述
- (QX9_GCReportTextView_MY7 *)descTextView {
    if (!_descTextView) {
        _descTextView = [[QX9_GCReportTextView_MY7 alloc] init];
        _descTextView.backgroundColor = UIColor.whiteColor;
        [self.view addSubview:_descTextView];
        [_descTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.view);
            make.top.mas_equalTo(NaviBar_H + 10);
            make.height.mas_equalTo(160);
        }];
    }
    return _descTextView;
}
/// 上传图片
- (QX9_GCReportImageView_MY7 *)listImgView {
    if (!_listImgView) {
        _listImgView = [[QX9_GCReportImageView_MY7 alloc] init];
        _listImgView.backgroundColor = UIColor.whiteColor;
        _listImgView.delegate = self;
        [self.view addSubview:_listImgView];
        [_listImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.view);
            make.top.equalTo(self.descTextView.mas_bottom).mas_offset(10);
        }];
    }
    return _listImgView;
}

/// 图片数组
- (NSMutableArray *)imageArr {
    if (!_imageArr) {
        _imageArr = [[NSMutableArray alloc] init];
    }
    return _imageArr;
}

/// 浏览器
- (QX9_GCReportImageBrowser_MY7 *)browser {
    if (!_browser) {
        _browser = [[QX9_GCReportImageBrowser_MY7 alloc] init];
        WeakSelf(self);
        // 删除
        _browser.deleteHandler = ^(NSInteger index) {
            StrongSelf(self);
            [self.listImgView reloadListWithImageArr:self.imageArr];
        };
        // 专场
        _browser.getTransitionViewHandler = ^UIView * _Nonnull(NSInteger index) {
            StrongSelf(self);
            return [self.listImgView getImageViewWithIndex:index];
        };
    }
    return _browser;
}


#pragma mark - UI
-(void)configSubviews{
    self.view.backgroundColor = GCColor_Background;
    [self setupNavBar];
    [self descTextView];
    [self listImgView];
}

/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    // 返回按钮
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    // 提交按钮
    UIButton *navRightBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [navRightBtn setTitle:@"提交" forState:UIControlStateNormal];
    [navRightBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    navRightBtn.titleLabel.font = GCFont_Regular(16);
    [navRightBtn addTarget:self action:@selector(rightClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navRightBtn];
    [navRightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.mas_equalTo(32);
        make.height.mas_equalTo(22);
        make.centerY.offset(StatusBar_H/2);
    }];
    // 标题
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    titleLab.text = @"举报描述";
}


#pragma mark - 数据
// 获取用户信息，查看是否是超管角色
-(void)requestUserInfo{
    WeakSelf(self);
    [[[[self.api makeDataClass:GCUserInfoModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        GCUserInfoModel *model = response.data;
        self.isSuperUser = model.isSuperUser;
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getUserInfo:MWCache.user.userId];
}
// 上传图片接口
-(void)requestUploadImages{
    NSMutableArray *arr = [NSMutableArray new];
    for (UIImage *image in self.imageArr) {
        NSData *imgData = UIImageJPEGRepresentation(image, 1.0);
        [arr addObject:imgData];
    }
    self.mwHud = MWToast.showHud();
    WeakSelf(self);
    [GCApi uploadFilesWithDataArray:arr filePathArray:@[] fileType:GCFileTypeImage bucketType:GCOssBucketType_Album progress:^(float progress) {
        
    } completion:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCLog(@"上传图片成功");
            NSArray *imgArr = response.data;
            NSMutableArray *tempArr = [NSMutableArray new];
            for (MWResponseModel *model in imgArr) {
                [tempArr addObject:model.data];
            }
            [self requestReportWithImageUrlArr:tempArr];
        }
        else{
            [self.mwHud hide];
        }
    }];
}

// 举报接口
-(void)requestReportWithImageUrlArr:(NSMutableArray *)imageUrlArr{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                StrongSelf(self);
                MWToast.showMsg(@"举报成功");
                [self.navigationController popViewControllerAnimated:YES];
                !self.reportResultBlock ?: self.reportResultBlock(YES);
            }
    }]setReportWithReasonId:self.reasonId targetType:self.targetType targetId:self.targetId beReportedUserId:self.beReportedUserId desc:self.descTextView.reportText images:imageUrlArr message:self.message];
}


#pragma mark - 事件
/// 提交
-(void)rightClicked:(UIButton *)button{
    [self.view endEditing:YES];
    // 超级管理员：（原因必填，图片可不填）其他用户：（原因必填，图片可不填）
    if (self.isSuperUser) {
        if (self.descTextView.reportText.length <= 0) {
            MWToast.showMsg(@"请填写举报描述");
            return;
        }
    }
    else{
        
        if(self.descTextView.reportText.length <= 0 && !self.imageArr.count){
            MWToast.showMsg(@"请输入文字描述或者上传图片");
            return;
        }
        
//        if (!self.imageArr.count) {
//            MWToast.showMsg(@"请选择举报图片");
//            return;
//        }
    }
    if (!self.imageArr.count) {
        [self requestReportWithImageUrlArr:NSMutableArray.new];
    }
    else{
        [self requestUploadImages];
    }
}

/// 返回
-(void)leftClicked{
    [self.navigationController popViewControllerAnimated:YES];
    !self.reportResultBlock ?: self.reportResultBlock(NO);
}

/// 打开相册
-(void)openImagePC{
    [self.view endEditing:YES];
    if (self.imageArr.count == 3) {
        MWToast.showMsg(@"至多可传三张");
        return;
    }
    [GCModuleService getImagePickerWithSelectMaxCount:3 delegate:self completion:^(TZImagePickerController * _Nullable tzVC) {
        if (!tzVC) {
            return;
        }
        tzVC.allowPickingVideo = NO;
        tzVC.allowTakePicture = YES;
        tzVC.allowTakeVideo = NO;
        tzVC.maxImagesCount = 3 - self.imageArr.count;
        tzVC.showSelectedIndex = YES;
        self.tzImagePC = tzVC;
        self.tzImagePC.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:self.tzImagePC animated:YES completion:nil];
    }];
}


#pragma mark -- GCReportImageViewDelegate
/**
 *  点击列表
 *  indexPath：索引
 *  image：图片
 *  isDidClearBtn：点击删除
 *  isDidAdd：点击添加
 */
-(void)didSelectItemAtIndexPath:(NSIndexPath *)indexPath image:(UIImage *)image isDidClearBtn:(BOOL)isDidClearBtn isDidAdd:(BOOL)isDidAdd{
    if (isDidClearBtn) {
        WeakSelf(self);
        [MWAlerter alertCommonTitle:@"温馨提示" msg:@"确定删除这张图片吗" leftTitle:@"取消" leftAction:^{
                } rightTitle:@"确定" rightAction:^{
                    StrongSelf(self);
                    [self.imageArr removeObject:image];
                    [self.listImgView reloadListWithImageArr:self.imageArr];
                } hideWhenTouchOutside:YES];
        
    }
    else{
        if (isDidAdd) {
            [self openImagePC];
        }
        else{
            // 查看图片
            [self.browser browseWithDataSource:self.imageArr currentIndex:indexPath.row];
        }
        
    }
}


#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    [self.imageArr addObjectsFromArray:photos];
    [self.listImgView reloadListWithImageArr:self.imageArr];
}


@end
