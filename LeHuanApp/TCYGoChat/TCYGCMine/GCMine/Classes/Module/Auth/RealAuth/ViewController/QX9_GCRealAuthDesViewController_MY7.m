//
//  GCRealAuthDesViewController.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCRealAuthDesViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCRealAuthingViewController_MY7.h"

#import "QX9_GCAuthRealResultModel_MY7.h"
#import "QX9_GCRealAuthResultViewController_MY7.h"

#import "QX9_GCEditInfoHeaderView_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCRealAuthDesViewController_MY7 ()<TZImagePickerControllerDelegate>

/// 比对中view
@property (nonatomic, strong) UILabel * opingView;

/// 认证图片
@property (nonatomic, strong) UIImage * authImg;
        

@end

@implementation QX9_GCRealAuthDesViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
    // 添加音视频开始的通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcCallStart) name:GCNotification_RtcCallStart object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [self removeOpView];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)setupView {
    
    self.title = @"真人认证";
    self.view.backgroundColor = GCColorFromString(@"#F7F7F8");
    [self initNavigationItemWithTitle:@"真人认证" backgroundColor:UIColor.whiteColor showLine:NO];
    
    UIScrollView * bgScrV = [UIScrollView new];
    [self.view addSubview:bgScrV];
    [bgScrV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
        make.width.mas_equalTo(Screen_W);
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Red;
    desLab.font = GCFont_Regular(14);
    desLab.text = @"因为真实，所以你更受欢迎";
    [bgScrV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    
    UILabel * des2Lab = [UILabel new];
    des2Lab.textColor = GCColor_Text1;
    des2Lab.font = GCFont_Regular(14);
    des2Lab.numberOfLines = 0;
    des2Lab.text =
@"认证要求： \
\n1、请漏出正脸和上半身，并保持猫手姿势拍照 \
\n2、请保证头像与真人认证为同一人 \
\n3、拍摄照片仅用作认证，官方将对照片保密";
    [bgScrV addSubview:des2Lab];
    [des2Lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLab.mas_bottom).offset(12);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    
    UIImageView * imgV = [UIImageView new];
    imgV.image = [GCMineModuleService imageNamed:@"AuthImgW"];
    [bgScrV addSubview:imgV];
    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(des2Lab.mas_bottom).offset(10);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    imgV.layer.cornerRadius = 6;
    imgV.clipsToBounds = YES;
    
    UILabel * imgDesLab = [UILabel new];
    imgDesLab.textColor = GCColor_Text1;
    imgDesLab.font = GCFont_Regular(12);
    imgDesLab.text = @"清晰居中正脸照";
    [bgScrV addSubview:imgDesLab];
    [imgDesLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgV.mas_bottom).offset(6);
        make.centerX.equalTo(imgV);
    }];
    UIImageView * rightIconV = [UIImageView new];
    rightIconV.image = [GCMineModuleService imageNamed:@"AuthRight"];
    [bgScrV addSubview:rightIconV];
    [rightIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgDesLab.mas_bottom).offset(7);
        make.centerX.equalTo(imgDesLab);
        make.width.height.mas_equalTo(18);
    }];
    
    //错误的三个
    NSArray * titleArr  = @[@"不露正脸",@"没有猫手姿势",@"姿势错误"];
    NSMutableArray * itemVArr = [NSMutableArray array];
    UIView * lastItemV = nil;
    for (NSString * str in  titleArr) {
        UIView * itemV  = [self falseItemView:str des:str];
        [bgScrV addSubview:itemV];
        
        [itemV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(rightIconV.mas_bottom).offset(13);
        }];
        [itemVArr addObject:itemV];
        
        lastItemV = itemV;
    }
    
    [itemVArr mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedSpacing:21 leadSpacing:16 tailSpacing:16];
    
    //添加按钮
    UIButton * goAuthBtn = [UIButton new];
    [goAuthBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [goAuthBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    goAuthBtn.titleLabel.font = GCFont_Regular(16);
    
    [goAuthBtn setTitle:@"马上认证" forState:UIControlStateNormal];
    
    goAuthBtn.layer.cornerRadius = 10;
    goAuthBtn.clipsToBounds = YES;
    
    [bgScrV addSubview:goAuthBtn];
    [goAuthBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
        make.top.equalTo(lastItemV.mas_bottom).offset(28);
        make.bottom.lessThanOrEqualTo(@(-20));
    }];

    
    WeakSelf(self);
    [goAuthBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(self);
        if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
            //去认证
             [self goAuthAction];
        }
      
    }];
    
 
    
}

/// 错误的view
/// @param icon 图标
/// @param des 描述
- (UIView *)falseItemView:(NSString *)icon des:(NSString *)des {

    int itemNum = 3;
    CGFloat itemW = floor((Screen_W - 2*16 - (itemNum - 1)*21)/itemNum);
    
    UIView * itemV = [UIView new];
    
    UIImageView * imgV = [UIImageView new];
    imgV.image = [GCMineModuleService imageNamed:icon];
    [itemV addSubview:imgV];
    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.width.height.mas_equalTo(itemW);
    }];
    imgV.layer.cornerRadius = 6;
    imgV.clipsToBounds = YES;
    
    UILabel * imgDesLab = [UILabel new];
    imgDesLab.textColor = GCColor_Text1;
    imgDesLab.textAlignment = NSTextAlignmentCenter;
    imgDesLab.font = GCFont_Regular(12);
    imgDesLab.text = des;
    [itemV addSubview:imgDesLab];
    [imgDesLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgV.mas_bottom).offset(5);
        make.centerX.equalTo(imgV);
        make.left.right.offset(0);
    }];
    
    UIImageView * falseImgV = [UIImageView new];
    falseImgV.image = [GCMineModuleService imageNamed:@"AuthFail"];
    [itemV addSubview:falseImgV];
    [falseImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgDesLab.mas_bottom).offset(7);
        make.centerX.equalTo(imgV);
        make.width.height.mas_equalTo(18);
        make.bottom.offset(0);
    }];

    return itemV;
}


#pragma mark- Event
//去认证
- (void)goAuthAction {
    
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Camera];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Camera completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相机。点击“设置”前往系统设置允许%@访问您的相机",kAppName,kAppName];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
        }];
        return;
    }
    
    QX9_GCRealAuthingViewController_MY7 * vc = [[QX9_GCRealAuthingViewController_MY7 alloc] init];
    UIImage * img = [GCMineModuleService imageNamed:@"cameraSampleFemale"];
    [vc setSampleImg:img];
    
    WeakSelf(self);
    vc.shot = ^(UIImage *image) {
        //上传到oss 验证
        weakself.authImg = image;
        [weakself authOperationWithImg:image];
    };
    [self presentViewController:vc animated:NO completion:nil];
}

- (void)authOperationWithImg:(UIImage *)image {
    WeakSelf(self);
    [self addOpView];
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadHeaderImage:image progress:^(float progress) {
         GCLog(@"%f",progress);
     } completion:^(MWResponseModel *response) {
         StrongSelf(self);
         WeakSelf(self);
         NSString *url = response.data;
         
         [[[self.api makeDataClass:[QX9_GCAuthRealResultModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
             StrongSelf(self);
             [self removeOpView];
             QX9_GCAuthRealResultModel_MY7 * model = response.data;
             if (response.isSuccess) {
                 
                 //跳转到结果页面
                 QX9_GCRealAuthResultViewController_MY7 * authResult = [[QX9_GCRealAuthResultViewController_MY7 alloc] initWithResult:model authImg:image];
                 [self authResultAction:authResult];
                 [self.navigationController pushViewController:authResult animated:YES];

             } else {

                 MWToast.showMsg(response.msg);
             }

             
         }] getRealfaceWithPhotoUrl:url];

     }];
}

/// 结果回调
/// @param vc 结果页面
- (void)authResultAction:(QX9_GCRealAuthResultViewController_MY7 *)vc {
    WeakSelf(vc);
    WeakSelf(self);
    [vc setRedoBlk:^{
        StrongSelf(vc);
        [vc.navigationController popViewControllerAnimated:NO];
        //重新拍照
        [weakself goAuthAction];
    }];
    
    [vc setEditAvatarBlk:^{
        StrongSelf(vc);
        [vc.navigationController popViewControllerAnimated:NO];
        //重新编辑头像
        [weakself showHeaderView];
    }];
    
    [vc setWaiteAuditBlk:^{
        StrongSelf(vc);
        [vc.navigationController popViewControllerAnimated:YES];
       //等待审核
        [weakself.navigationController popViewControllerAnimated:YES];
    }];
   
}

// 展示头像上传弹窗view
-(void)showHeaderView{
    
    [self uploadHeader];
    
    
//    WeakSelf(self);
//    GCEditInfoHeaderView *view = [[GCEditInfoHeaderView alloc] initWithFrame:CGRectMake(0, 126, Screen_W, (120 + 48))];
//   [MWAlerter alertEditInfoHeaderWithCustomView:view alertBottomAction:^(MWAlerter *alerter) {
//       StrongSelf(self);
//        GCLog(@"上传");
//       [self uploadHeader];
//    }];
}
// 上传头像
-(void)uploadHeader{
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.allowTakePicture = YES;
        imagePickerController.allowTakeVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowCrop = YES;
        imagePickerController.cropRect = CGRectMake(0, (Screen_H - Screen_W)/2, Screen_W, Screen_W);
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    
    [self addOpView];
    // 请求上传头像
    [self requestUploadWithImage:photos.firstObject];
}

#pragma mark -- 接口
// 更新用户信息
-(void)requestUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            // 1、更新本地数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:type content:content];
            [self authOperationWithImg:self.authImg];
            
        }
    }]setUpdateUserInfoWithType:type content:content];
}

// 上传头像
-(void)requestUploadWithImage:(UIImage *)image{
    WeakSelf(self);
    
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadHeaderImage:image progress:^(float progress) {
        GCLog(@"%f",progress);
    } completion:^(MWResponseModel *response) {
        StrongSelf(self);
        NSString *url = response.data;
        // 请求更新用户信息
        if ([url isKindOfClass:NSString.class] && url.length) {
            [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Avatar content:url];
        }
    }];
}


#pragma mark - 音视频开始的停止，退出页面
- (void)rtcCallStart {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.navigationController popViewControllerAnimated:NO];
    });
}

#pragma mark-

/// 添加 对比view
- (void)addOpView {
    
    if (self.opingView.superview) {
        return;
    }
    
    UIWindow *window = [GCModuleService getKeyWindow];;
    [window addSubview:self.opingView];
    [self.opingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(0);
        make.top.mas_equalTo(0);
        make.width.mas_equalTo(Screen_W);
        make.height.mas_equalTo(Screen_H);
    }];
}

/// 移除 对比view
- (void)removeOpView {
    if (self.opingView.superview) {
        [self.opingView removeFromSuperview];
    }
}

#pragma mark- Geting
- (UILabel *)opingView {
    if (!_opingView) {
        _opingView = [[UILabel alloc] init];
        _opingView.backgroundColor = [UIColor whiteColor];
        _opingView.textColor = GCColor_Text1;
        _opingView.font = GCFont_Semibold(16);
        _opingView.textAlignment = NSTextAlignmentCenter;
        _opingView.text = @"正在比对中...";
    }
    return _opingView;
}

@end
