//
//  QX9_GCVideoShowUploadViewController_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/29.
//

#import "QX9_GCVideoShowUploadViewController_MY7.h"
#import <GCPublic/GCPublic.h>

#import "QX9_GCVideoTitleHeaderView_MY7.h"
#import "QX9_GCUploadVideoShowCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCReqPublishVideoModelModel_MY7.h"
#import "TCYGCApi+Mine.h"
#import <GCPublic/GCApi+Public.h>
#import "TZImageManager.h"
#import "QX9_GCExampleVideoShowAlertView_MY7.h"
#import <GCPublic/QX9_GCCommonProtocolView_MY7.h>
#import "QX9_GCBrowserViewController_MY7.h"


@interface QX9_GCVideoShowUploadViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)QX9_GCReqPublishVideoModelModel_MY7 *model;
@property (nonatomic,weak)UIButton *submitBtn;
@property (nonatomic, strong) PHAsset *videoAsset;

@end

@implementation QX9_GCVideoShowUploadViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.

    
    [self setupView];
    
    [self requestVideoInfo];
    
    
}




- (void)setupView
{
    [self initNavigationItemWithTitle:@"推荐专区申请" backgroundColor:UIColor.whiteColor showLine:NO];
    
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setImage:[GCMineModuleService imageNamed:@"mine_help"] forState:UIControlStateNormal];
    rightBtn.frame = CGRectMake(0, 0, 30, 30);
    [rightBtn addTarget:self action:@selector(navRightAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    self.navigationItem.rightBarButtonItem = rightItem;
    
    [self.view addSubview:self.tableView];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.mas_equalTo(0);
        make.top.equalTo(self.view.mas_top).offset(NaviBar_H);
    }];
}


- (void)navRightAction
{
    [QX9_GCCommonProtocolView_MY7 showVideoProtocolView];
}

#pragma mark - getter
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.showsVerticalScrollIndicator = NO;
        
        [_tableView registerClass:QX9_GCUploadVideoShowCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCUploadVideoShowCell_MY7.class)];
        [_tableView registerClass:UITableViewCell.class forCellReuseIdentifier:NSStringFromClass(UITableViewCell.class)];
        [_tableView registerClass:QX9_GCVideoTitleHeaderView_MY7.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(QX9_GCVideoTitleHeaderView_MY7.class)];
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if(@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        
        UIView *footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 150)];
        footerView.backgroundColor = UIColor.whiteColor;
        
        _tableView.tableFooterView = footerView;
        
        UIButton *showBtn = UIButton.new;
        [showBtn addTarget:self action:@selector(showAction) forControlEvents:UIControlEventTouchUpInside];
        [showBtn setTitle:@"展示效果 >" forState:UIControlStateNormal];
        showBtn.titleLabel.font = GCFont_Regular(14);
        [showBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        showBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        [footerView addSubview:showBtn];
        [showBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(footerView.mas_top);
            make.height.equalTo(@(44));
            make.right.equalTo(footerView.mas_right).offset(-16);
        }];
        
        
        UIButton *submitBtn = UIButton.new;
        submitBtn.layer.cornerRadius = 5.0f;
        [submitBtn setTitle:@"提交" forState:UIControlStateNormal];
        [footerView addSubview:submitBtn];
        submitBtn.titleLabel.font = GCFont_Semibold(16);
        submitBtn.backgroundColor = GCColor_Main_Disable;
        [submitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(footerView.mas_bottom);
            make.height.equalTo(@(44));
            make.left.equalTo(footerView.mas_left).offset(50);
            make.right.equalTo(footerView.mas_right).offset(-50);
        }];
        [submitBtn addTarget:self action:@selector(submitActions) forControlEvents:UIControlEventTouchUpInside];
        _submitBtn = submitBtn;
        
        [footerView addSubview:submitBtn];
        
       // submitBtn.backgroundColor =  GCColorFromStringA(@"F53A67", 0.3);
    }
    return _tableView;
}

- (QX9_GCReqPublishVideoModelModel_MY7 *)model
{
    if(!_model){
        _model = [[QX9_GCReqPublishVideoModelModel_MY7 alloc] init];
    }
    return _model;
}


#pragma mark - 接口请求
- (void)requestVideoInfo
{
    @weakify(self);
    [[[self.api makeDataClass:QX9_GCVideoShowModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(!response.isSuccess){
            [self configSubmitBtnStatus];
            self.model.videoInfo = QX9_GCVideoShowModel_MY7.new;
            return;
        }
       @strongify(self)
        
        self.model.videoInfo = response.data;
        
        
        [self.tableView reloadData];
        [self configSubmitBtnStatus];
        
        
    }]getVideoShowInfo];
}

- (void)uploadVideoInfo:(void (^)(BOOL success))completion
{
    @weakify(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self)
        if(response.isSuccess){
            MWToast.showMsg(@"上传成功");
            [self.navigationController popViewControllerAnimated:YES];
            if(completion) completion(YES);
        }else{
            MWToast.showMsg(response.msg ?: @"上传失败");
            if(completion) completion(NO);
        }
    }]uploadVideoInfo:self.model.videoInfo.videoUrl coverUrl:self.model.videoInfo.videoPic];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSInteger section = indexPath.section;
    
    QX9_GCUploadVideoShowCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCUploadVideoShowCell_MY7.class) forIndexPath:indexPath];
    NSInteger type =( section == 0)? GCUploadVideoShowCellType_Video:GCUploadVideoShowCellType_Image;
    [cell reloadCell:type withModel:self.model];
    
    @weakify(self);
    cell.didPickPhotoHandler = ^(UIImage * _Nonnull image) {
        @strongify(self);
        self.model.customCoverImage = image;
        [self.tableView reloadData];
        [self configSubmitBtnStatus];
    };
    
    cell.didPickVideoHandler = ^(UIImage * _Nonnull cover, PHAsset * _Nonnull videoAsset) {
        @strongify(self);
        self.model.coverImage = cover;
        self.videoAsset = videoAsset;
        
        [self.tableView reloadData];
        [self configSubmitBtnStatus];
    };
    return cell;
    
   
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [QX9_GCUploadVideoShowCell_MY7 height];
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    QX9_GCVideoTitleHeaderView_MY7 *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(QX9_GCVideoTitleHeaderView_MY7.class)];
    //header.contentView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    NSString *title = (section == 0)? @"本人视频" : @"本人照片";
    [header reloadSection:title];
    header.checkExmpleHandler = ^{
        
        if(section == 0){
            [QX9_GCExampleVideoShowAlertView_MY7 showExmpleVideo:self.model.videoInfo.videoCase pic:self.model.videoInfo.photoCase];
        }else{
            [QX9_GCExampleVideoShowAlertView_MY7 showExmplePic:self.model.videoInfo.photoCase];
        }
    };
   
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 40;
}

#pragma mark - actions

- (void)showAction
{
    NSMutableArray *items = [NSMutableArray array];
    
    QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
    item.type = GCBrowserTypePhoto;
    item.imgUrl = self.model.videoInfo.effectCase;
    [items addObject:item];
    
    QX9_GCBrowserViewController_MY7 *ctl = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:0 type:AFBrowserTypeDefault];
}

- (void)configSubmitBtnStatus
{
    BOOL hasVideo = (self.model.coverImage || self.model.videoInfo.videoUrl);
    BOOL hasCover = (self.model.customCoverImage || self.model.videoInfo.videoPic);
    BOOL enable = (hasVideo && hasCover);
    self.submitBtn.enabled = enable;
    if(enable){
        self.submitBtn.backgroundColor = GCColor_Main;
    }else{
        self.submitBtn.backgroundColor = GCColor_Main_Disable;
    }
}

- (void)submitActions
{
    if(!self.model.coverImage && !self.model.customCoverImage){
        MWToast.showMsg(@"视频和封面没有修改");
        return;
    }
    //选择了视频
    if(self.model.coverImage && !self.model.customCoverImage){
        MWToast *toast = MWToast.showHud();
        [self uploadOnlyVideo:^(BOOL success) {
            [toast hide];
        }];
        return;
        
    }
    // 选择了封面
    if(!self.model.coverImage && self.model.customCoverImage){
        // 重新定义了视频封面
        MWToast *toast = MWToast.showHud();
        [self uploadOnlyCoverImage:^(BOOL success) {
            [toast hide];
        }];
        
        return;
    }
    
    // 视频和封面
    if(self.model.coverImage && self.model.customCoverImage){
        MWToast *toast = MWToast.showHud();
        [self uploadVideoAndImage:^(BOOL success) {
            [toast hide];
        }];
    }
    
}



#pragma mark -图片视频上传逻辑

- (void)uploadOnlyCoverImage:(void (^)(BOOL success))completion
{
    __block BOOL isSuccess = YES;
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    
    // 上传封面图片
    [self uploadSingleImage:self.model.customCoverImage completion:^(BOOL success) {
       
        if(!success){
            isSuccess = NO;
        }
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (!isSuccess) {
            //MWToast.showMsg(@"当前网络异常，请检查网络后重试");
            if(completion) completion(NO);
            return;
        }
        
        // 调用接口
        [self uploadVideoInfo:^(BOOL success) {
            if(!success){
                isSuccess = NO;
                if(completion) completion(NO);
                
            }else{
                if(completion) completion(YES);
            }

        }];
    });
}


- (void)uploadOnlyVideo:(void (^)(BOOL success))completion
{
    __block BOOL isSuccess = YES;
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    
    [self uploadVideoWithCompletion:^(BOOL success) {
       // @strongify(self);
        if(!success){
            isSuccess = NO;
        }
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (!isSuccess) {
            //MWToast.showMsg(@"当前网络异常，请检查网络后重试");
            if(completion) completion(NO);
            return;
        }
        
        // 调用接口
        [self uploadVideoInfo:^(BOOL success) {
            if(!success){
                isSuccess = NO;
                if(completion) completion(NO);
                
            }else{
                if(completion) completion(YES);
            }

        }];
    });
}

- (void)uploadVideoAndImage:(void (^)(BOOL success))completion
{
    __block BOOL isSuccess = YES;
    dispatch_group_t group = dispatch_group_create();
   
    // 上传封面图片
    dispatch_group_enter(group);
    [self uploadSingleImage:self.model.customCoverImage completion:^(BOOL success) {
       
        if(!success){
            isSuccess = NO;
        }
        dispatch_group_leave(group);
    }];

    // 上传视频
    dispatch_group_enter(group);
    [self uploadVideoWithCompletion:^(BOOL success) {
        
         if(!success){
             isSuccess = NO;
         }
        dispatch_group_leave(group);
    }];

    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (!isSuccess) {
            if(completion) completion(NO);
            return;
        }
        
        // 调用接口
        [self uploadVideoInfo:^(BOOL success) {
            if(!success){
                isSuccess = NO;
                if(completion) completion(NO);
                
            }else{
                if(completion) completion(YES);
            }

        }];
        
       
    });
}

- (void)uploadVideoWithCompletion:(void (^)(BOOL success))completion
{
    if(!self.videoAsset){
        if(completion) completion(NO);
        return;
    }
    
    [[TZImageManager manager] getVideoOutputPathWithAsset:self.videoAsset success:^(NSString *outputPath) {
        
        if (outputPath.length == 0) {
            MWToast.show(@"获取视频失败");
            if(completion) completion(NO);
            return;
        }
        // 判断视频大小todo
        CGFloat fileSize = [NSData dataWithContentsOfFile:outputPath].length / 1024.0 / 1024.0;
        if (fileSize > 30.0) {
            MWToast.show(@"视频不可超过30M哦~");
            if(completion) completion(NO);
            return;
        }
        [self uploadSingleVideoWithPath:outputPath completion:completion];
       
        
    } failure:^(NSString *errorMessage, NSError *error) {
        if(completion) completion(NO);
    }];
    
}


- (void)uploadSingleImage:(UIImage *)coverImg completion:(void (^)(BOOL success))completion
{
    NSData *imgData = UIImagePNGRepresentation(coverImg);
    @weakify(self);
    [GCApi uploadFileWithData:imgData filePath:nil fileType:GCFileTypeImage bucketType:GCOssBucketType_VideoShow progress:^(float progress) {
       // @strongify(self);
       // [self.videoView setUploadProgress:progress * 0.9 + 0.1];
    } completion:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            NSString *url = response.data;
            self.model.videoInfo.videoPic = url;
            if(completion) completion(YES);
        } else {
            if(completion) completion(NO);
        }
    }];
    
}

- (void)uploadSingleVideoWithPath:(NSString *)path completion:(void (^)(BOOL success))completion
{
    @weakify(self);
    [GCApi uploadFileWithData:nil filePath:path fileType:GCFileTypeVideo bucketType:GCOssBucketType_VideoShow progress:^(float progress) {
       // @strongify(self);
       // [self.videoView setUploadProgress:progress * 0.9 + 0.1];
    } completion:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            NSString *url = response.data;
            self.model.videoInfo.videoUrl = url;
            if(completion) completion(YES);
        } else {
            if(completion) completion(NO);
        }
    }];
}




@end
