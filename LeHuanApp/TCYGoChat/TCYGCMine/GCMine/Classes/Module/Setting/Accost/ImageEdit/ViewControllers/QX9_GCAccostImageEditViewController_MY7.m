//
//  GCAccostImageEditViewController.m
//  GCMine
//
//  Created by Apple on 2023/3/28.
//

#import "QX9_GCAccostImageEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TZImagePickerController.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAccostImageEditViewController_MY7 ()<TZImagePickerControllerDelegate>

@property (nonatomic, strong)UIImageView *selectImageView;
@property (nonatomic, strong)UILabel *selectLabel;

@property (nonatomic, assign)BOOL hasSelectImage;
@property (nonatomic, strong)UIImage *aImage;


@end

@implementation QX9_GCAccostImageEditViewController_MY7

#pragma mark- cycle life

- (void)dealloc
{
    GCLog(@"------GCAccostImageEditViewController dealloc------")
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Do any additional setup after loading the view, typically from a nib.
    [self configSubview];
}


- (void)configSubview {
    
    self.view.backgroundColor = [UIColor whiteColor];
    [self initNavigationItemWithTitle:@"图片搭讪编辑" backgroundColor:nil showLine:NO];
    // 返回按钮
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(cusBackAction)];
    [self setNavBtn];
    
    [self selectImageView];
    [self selectLabel];
    
}


#pragma mark- getter

#pragma mark - lazy
// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"保存" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
   // self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;
}

- (UIImageView *)selectImageView
{
    if(!_selectImageView){
        _selectImageView = UIImageView.new;
        _selectImageView.userInteractionEnabled = YES;
        GCViewRadius(_selectImageView, 6);
        _selectImageView.contentMode = UIViewContentModeScaleAspectFill;
        
        [self.view addSubview:_selectImageView];
        [_selectImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.view);
            make.height.width.equalTo(@(120));
        }];
        _selectImageView.image = [GCMomentModuleService imageNamed:@"moment_icon_photo_add"];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectImageTap)];
        
        [_selectImageView addGestureRecognizer:tap];
       // [_selectImageView ]
        //[_selectImageView sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    }
    return _selectImageView;
}

- (UILabel *)selectLabel
{
    if(!_selectLabel){
        _selectLabel = [[UILabel alloc] init];
        _selectLabel.textColor = GCColor_Text4;
        _selectLabel.font = GCFont_Regular(14);
        _selectLabel.textAlignment = NSTextAlignmentCenter;
        _selectLabel.text = @"点击选择图片吧~";
        [self.view addSubview:_selectLabel];
        [_selectLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.selectImageView.mas_top).offset(-10);
            make.centerX.equalTo(self.view.mas_centerX);
            make.height.equalTo(@(20));
        }];
        
    }
    return _selectLabel;
}


#pragma mark - actions
/// 自定义返回
- (void)cusBackAction {
    
    [self.navigationController popViewControllerAnimated:YES];
    
}

- (void)rightClicked
{
    if(!_hasSelectImage){
        MWToast.priority(MWToastPriorityConcurrence).showMsg(@"请选择搭讪图片");
        return;
    }
    
    [self requestUploadImageWithFileData];
}

- (void)selectImageTap
{
    WeakSelf(self);
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        imagePickerController.didFinishPickingPhotosHandle = ^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
            if (photos.count > 0) {
                //[weakself uploadImage:photos[0]];
                weakself.hasSelectImage = YES;
                weakself.aImage =  photos.firstObject;
                weakself.selectImageView.image = weakself.aImage;
            }
        };
        [self presentViewController:imagePickerController animated:YES completion:nil];
    }];
}


#pragma mark -- 接口
// 上传语音文件
-(void)requestUploadImageWithFileData {
    
    WeakSelf(self);
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadAccostImage:self.aImage progress:^(float progress) {
    } completion:^(NSString *url) {
        StrongSelf(self);
        
        [self requestUploadAccostImageWithUrl:url];
    }];
}
// 更新语音搭讪语
-(void)requestUploadAccostImageWithUrl:(NSString *)imageUrl {
    WeakSelf(self);
    
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self.navigationController popViewControllerAnimated:YES];
            MWToast.priority(MWToastPriorityConcurrence).showMsg(@"自定义搭讪图片已上传，等待审核中");
        }
    }]updateAccostWithOperateType:self.model.content.length ? GCOperateTypeUpdate : GCOperateTypeInsert accostType:GCAccostTypePicture content:imageUrl rid:self.model.rId duration:0];
}

@end
