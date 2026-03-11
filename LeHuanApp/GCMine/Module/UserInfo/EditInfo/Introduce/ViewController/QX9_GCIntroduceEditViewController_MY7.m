//
//  GCIntroduceEditViewController.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/24.
//

#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "GCPublic.h"

#import "GCMineEditInfoTextView.h"
#import "QX9_GCOtherIntroduceViewController_MY7.h"
#import "QX9_GCIntroduceEditImageView_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import "QX9_GCIntroduceImageBrowser_MY7.h"

#import "UIView+Gradient.h"
//#import <IQKeyboardManager/IQKeyboardManager.h>

@interface QX9_GCIntroduceEditViewController_MY7 ()<QX9_GCIntroduceEditImageViewDelegate_MY7,TZImagePickerControllerDelegate>
/** 提交按钮 */
@property (nonatomic, strong) UIButton *rightBtn;
/** 文本view */
@property (nonatomic, strong) GCMineEditInfoTextView *editView;
/** 看看别人怎么写 */
@property (nonatomic, strong) UILabel *otherLab;
/** 图片上传 */
@property (nonatomic, strong) QX9_GCIntroduceEditImageView_MY7 *editImageView;
/** 真实形象会有更多青睐哦~ */
@property (nonatomic, strong) UILabel *markLab;

/** 图片数组 */
@property (nonatomic, strong) NSMutableArray *imageArr;
/** 自我介绍文本 */
@property (nonatomic, strong) NSString *introduceStr;

//图片视频预览
@property (nonatomic, strong) QX9_GCIntroduceImageBrowser_MY7 *browser;
       
@end

@implementation QX9_GCIntroduceEditViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self resetData];
    [self configSubview];
    //[IQKeyboardManager sharedManager].shouldShowToolbarPlaceholder = NO;
}

#pragma mark -- data
// 重置数据
-(void)resetData{
    TAUserModel *userModel = MWCache.user;
    if (userModel.introduction.length) {
        NSDictionary *introduce = [NSDictionary dictionaryWithJson:userModel.introduction deleteSpecialChar:YES];
        NSString * content;
        NSString * pic1Url;
        NSString * pic2Url;
        if (introduce[@"text"]) {
            content = introduce[@"text"];
            self.introduceStr = content;
        }
        if (introduce[@"pic1"]) {
            pic1Url = introduce[@"pic1"];
            if (pic1Url.length) {
                [self.imageArr addObject:pic1Url];
            }
        }
        if (introduce[@"pic2"]) {
            pic2Url = introduce[@"pic2"];
            if (pic2Url.length) {
                [self.imageArr addObject:pic2Url];
            }
        }
    }
    
}

#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = GCColor_Background;
    [self fmakeTfunc:@"自我介绍"];
    [self setNavBtn];
    [self editView];
    [self otherLab];
    [self markLab];
    [self editImageView];
    
    UIView *corView = UIView.new;
    corView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:corView];
    GCViewRadius(corView, 10);
    
    CGFloat offsetX = 10;
    
    [corView mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.top.equalTo(self.markLab.mas_top).offset(-5);
        make.bottom.equalTo(self.editImageView.mas_bottom).offset(20);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
    }];
    
    [self.view sendSubviewToBack:corView];
    
    // 图片数据
    self.editImageView.imageArr = self.imageArr;
    self.otherLab.hidden = YES;
    
//    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addTapAction)];
//    [self.view addGestureRecognizer:singleTap];
}
#pragma mark - lazy

- (QX9_GCIntroduceImageBrowser_MY7 *)browser {
    if (!_browser) {
        _browser = [[QX9_GCIntroduceImageBrowser_MY7 alloc] init];
        WeakSelf(self);
        // 删除
        _browser.deleteHandler = ^(NSInteger index) {
            StrongSelf(self);
            self.editImageView.imageArr = self.imageArr;
        };
        // 转场
        _browser.getTransitionViewHandler = ^UIView * _Nonnull(NSInteger index) {
            StrongSelf(self);
            return [self.editImageView getImageViewWithIndex:index];
        };
    }
    return _browser;
}

// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"立即提交" forState:UIControlStateNormal];
    [btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    btn.titleLabel.font = Fnt(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    
    /*UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;*/
    
    [self.view addSubview:btn];
    
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-SafeArea_H-50);
        make.left.offset(30);
        make.right.offset(-30);
        make.height.equalTo(@(54));
    }];
    GCViewRadius(btn, 27);
    UIColor *color1 = Color(@"#FF4868");
    UIColor *color2 = Color(@"#FE53B0");
    [btn setupGradientViewUpDownWithColors:@[color1,color2]];
    
}
// 文本view
-(GCMineEditInfoTextView *)editView{
    if (!_editView) {
        _editView = [[GCMineEditInfoTextView alloc] initWithFrame:CGRectZero text:self.introduceStr placeholdString:@"做个自我介绍吧，可以讲讲你的兴趣爱好、性格、成长经历、家庭背景等。请如实填写，不真实不走心的资料审核时会被拒绝，请勿填写联系方式哦~" maxTextLength:200];
        [self.view addSubview:_editView];
        CGFloat offsetX = 10;
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.height.mas_equalTo(140);
        }];
        
        _editView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_editView, 10);
    }
    return _editView;
}
/** otherLab */
-(UILabel *)otherLab{
    if (!_otherLab) {
        _otherLab = [UILabel new];
        _otherLab.textColor = GCColor_Text1;
        _otherLab.font = Fnt(16);
        _otherLab.text = @"看看别人怎么写";
        _otherLab.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(singleTapAction)];
        [_otherLab addGestureRecognizer:singleTap];
        [self.view addSubview:_otherLab];
        [_otherLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(20);
            make.bottom.mas_equalTo(self.editView);
        }];
    }
    return _otherLab;
}
/** 图片上传 */
- (QX9_GCIntroduceEditImageView_MY7 *)editImageView {
    if (!_editImageView) {
        _editImageView = [[QX9_GCIntroduceEditImageView_MY7 alloc] init];
        _editImageView.delegate = self;
        [self.view addSubview:_editImageView];
        CGFloat offsetX = 10;
        [_editImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
           // make.top.mas_equalTo(self.otherLab.mas_bottom).mas_offset(30);
            make.top.mas_equalTo(self.markLab.mas_bottom).mas_offset(10);
            make.height.mas_equalTo(94);
        }];
        
        _editImageView.backgroundColor = [UIColor whiteColor];
       // GCViewRadius(_editImageView, 10);
        
    }
    return _editImageView;
}
/** markLab */
-(UILabel *)markLab{
    if (!_markLab) {
        _markLab = [UILabel new];
        _markLab.textColor = Color(@"#333333");
        _markLab.font = Fnt(10);
        _markLab.text = @"真实形象会有更多青睐哦~";
        [self.view addSubview:_markLab];
        [_markLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(20);
           // make.top.mas_equalTo(self.editImageView.mas_bottom).mas_offset(10);
            make.top.mas_equalTo(self.otherLab.mas_bottom).mas_offset(30);
        }];
    }
    return _markLab;
}
- (NSMutableArray *)imageArr {
    if (!_imageArr) {
        _imageArr = [[NSMutableArray alloc] init];
    }
    return _imageArr;
}
#pragma mark - action

// 点击空白，关闭键盘
-(void)addTapAction{
    [self.view endEditing:YES];
}
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        [Global_lh_Current_VC.view showmsg:(@"请输入自我介绍内容")];
        return;
    }
    if (self.imageArr.count <= 0) {
        [Global_lh_Current_VC.view showmsg:(@"请上传展现自我的照片")];
        return;
    }
    // 更新用户数据
    NSMutableDictionary *mulDic = [NSMutableDictionary dictionary];
    [mulDic setValue:text forKey:@"text"];
    if (self.imageArr.count > 0) {
        NSString *url = [self.imageArr firstObject];
        [mulDic setValue:url.length ? url : @"" forKey:@"pic1"];
    }
    if (self.imageArr.count > 1) {
        NSString *url = self.imageArr[1];
        [mulDic setValue:url.length ? url : @"" forKey:@"pic2"];
    }
    NSString *introduceStr = [mulDic dictionaryToJsonString];
    [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Introduction content:introduceStr];
}
// 看看别人怎么写
-(void)singleTapAction{
    QX9_GCOtherIntroduceViewController_MY7 *vc = [QX9_GCOtherIntroduceViewController_MY7 new];
    [self.navigationController pushViewController:vc animated:YES];
}

// 上传图片
-(void)uploadImage{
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
// 图片数据
-(void)reloadImageList{
    self.editImageView.imageArr = self.imageArr;
}
#pragma mark -- GCIntroduceEditImageViewDelegate

-(void)didSelectItemAtIndexPath:(NSIndexPath *)indexPath imageUrl:(NSString *)imageUrl{
    // 关闭键盘
    [self.view endEditing:YES];
    // 上传图片
    if (!imageUrl.length) {
        [self uploadImage];
    }
    // 查看图片
    else{
        // 查看图片
        [self.browser browseWithDataSource:self.imageArr currentIndex:indexPath.row];
    }
}
/** 删除的图片 */
-(void)didDeleteWithImageUrl:(NSString *)imageUrl{
    // 关闭键盘
    [self.view endEditing:YES];
//    WeakSelf(self);
//    StrongSelf(self);
    [self.imageArr removeObject:imageUrl];
    self.editImageView.imageArr = self.imageArr;

}
#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    // 请求上传头像
    [self requestUploadImage:photos.firstObject];
}

#pragma mark -- 接口
// 请求上传自我介绍图片
-(void)requestUploadImage:(UIImage *)image{
    WeakSelf(self);
//    self.mwtost = MWToast.showHud();
    [self.api uploadIntroduceImage:image progress:^(float progress) {
        LHLog(@"%f",progress);
    } completion:^(NSString *url) {
        StrongSelf(self);
//        [self.mwtost hide];
        if (url.length) {
            [self.imageArr addObject:url];
            [self reloadImageList];
        }
        
    }];
}
// 更新用户信息
-(void)requestUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    WeakSelf(self);
    self.rightBtn.enabled = NO;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [Global_lh_Current_VC.view showmsg:(@"设置成功")];
            // 1、更新本地数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:type content:content];
            [self.navigationController popViewControllerAnimated:YES];
        }
        self.rightBtn.enabled = YES;
    }]setUpdateUserInfoWithType:type content:content];
}

@end
