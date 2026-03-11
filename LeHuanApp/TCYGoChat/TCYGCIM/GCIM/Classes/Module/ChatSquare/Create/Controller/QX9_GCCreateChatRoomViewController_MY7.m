//
//  GCCreateChatRoomViewController.m
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCCreateChatRoomViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>
 

#import "TZImagePickerController.h"


@interface QX9_GCCreateChatRoomViewController_MY7 ()<UITextFieldDelegate,TZImagePickerControllerDelegate>

/// 上传头像
@property (nonatomic, strong) UIButton * uploadHeaderBtn;

/// 名称输入
@property (nonatomic, strong) UITextField  * nameTf;

/// 创建按钮
@property (nonatomic, strong) UIButton * createBtn;


/// 选中的图片
@property (nonatomic, strong) UIImage * selImg;

@property (nonatomic, strong) MWToast * toast;
  

@end

@implementation QX9_GCCreateChatRoomViewController_MY7
 
#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    [self initNavigationItemWithTitle:@"创建聊天室" backgroundColor:nil showLine:NO];
    
    self.view.backgroundColor = GCColor_Background;
    
    [self.view addSubview:self.uploadHeaderBtn];
    [self.uploadHeaderBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(100);
        make.centerX.offset(0);
        make.top.offset(NaviBar_H + 48);
    }];
    self.uploadHeaderBtn.layer.cornerRadius = 8;
    self.uploadHeaderBtn.clipsToBounds = YES;
    
    [self.view addSubview:self.nameTf];
    [self.nameTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.uploadHeaderBtn.mas_bottom).offset(30);
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(50);
    }];
    self.nameTf.layer.cornerRadius = 10;
    self.nameTf.clipsToBounds = YES;
    
    [self.view addSubview:self.createBtn];
    [self.createBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameTf.mas_bottom).offset(30);
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(50);
    }];
    self.createBtn.layer.cornerRadius = 10;
    self.createBtn.clipsToBounds = YES;
    
    [_uploadHeaderBtn setImage:[GCIMModuleService imageNamed:@"im_room_empty_img"] forState:UIControlStateNormal];
    [_uploadHeaderBtn setTitle:@"上传聊天室图标" forState:UIControlStateNormal];
    [_uploadHeaderBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:8];
    
    [_createBtn setTitle:@"创建聊天室" forState:UIControlStateNormal];
    
    _nameTf.placeholder = @"输入聊天室名称";
    
}

/// 选中图片显示到按钮中
/// @param img 图片
- (void)setHeaderVImg:(UIImage *)img {
    [self.uploadHeaderBtn setTitle:nil forState:UIControlStateNormal];
    [self.uploadHeaderBtn setImage:nil forState:UIControlStateNormal];
    [self.uploadHeaderBtn setBackgroundImage:self.selImg forState:UIControlStateNormal];
    self.uploadHeaderBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    self.uploadHeaderBtn.contentHorizontalAlignment= UIControlContentHorizontalAlignmentFill;
    self.uploadHeaderBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;
    
    [self.uploadHeaderBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:0];
}


#pragma mark- Tf delegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{

    //敲删除键
    if ([string length]==0) {
        return YES;
    }
    

    //字数限制
    int limitNum = 10;
    
    if ([NSString getStringLengthWithString:textField.text]>=limitNum) {
        MWToast.showMsg(@"家族名称只可1~10字");
        return NO;
    }
        
    
    //获得当前输入框内的字符串
    NSMutableString *fieldText=[NSMutableString stringWithString:textField.text];
    [fieldText replaceCharactersInRange:range withString:string];
     //黏贴 截图内容
    NSString *finalText=[fieldText copy];
    if ([NSString getStringLengthWithString:finalText]>=limitNum) {
        
        textField.text = [NSString subStringWithEmoji:finalText limitLength:limitNum];
        return NO;
    }
    return YES;
}

#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
 
    self.selImg = [photos firstObject];
    [self setHeaderVImg:self.selImg];
    [self changedTextField:self.nameTf];
   
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
}

#pragma mark -给每个cell中的textfield添加事件，只要值改变就调用此函数
-(void)changedTextField:(UITextField *)textField
{
    if (textField.text.length && self.selImg) {
        self.createBtn.enabled = YES;
    } else {
        self.createBtn.enabled = NO;
    }
}


#pragma mark- Event

/// 照片选择
- (void)selImgAction {
    [self.nameTf resignFirstResponder];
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
        imagePickerController.showSelectBtn = NO;
        imagePickerController.showSelectedIndex = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

/// 创建响应
- (void)createAction {
 
    //上传图片
    WeakSelf(self);
      self.toast = MWToast.showHud();
      [self.api uploadImage:self.selImg progress:^(float progress) {
          GCLog(@"%f",progress);
      } completion:^(NSString *url) {
          StrongSelf(self);
          [self.toast hide];
          WeakSelf(self);
          [[self.api makeCompletionHandler:^(MWResponseModel *response) {
              StrongSelf(self);
              if (response.isSuccess) {
                  //跳转到聊天详情页
                  GCFamilyModel * model = [GCFamilyModel yy_modelWithJSON:response.data[@"info"]];
                  GCUserModel * user = MWCache.user;
                  user.family = model;
                  MWCache.user = user;
                  
                  MWToast.showMsg(@"创建成功");
                  [self.navigationController popViewControllerAnimated:NO];
                  
                  !self.completeBlk?:self.completeBlk(model.familyId);
                 
                  
              } else {
                  
                  MWToast.showMsg(response.msg);
                  
              }
              
          }] createFamilyWithName:self.nameTf.text avatar:url t:2] ;
          
      }];

    
}

#pragma mark- Getting
- (UIButton *)uploadHeaderBtn {
    if (!_uploadHeaderBtn) {
        _uploadHeaderBtn = [UIButton new];
        _uploadHeaderBtn.backgroundColor = [UIColor whiteColor];
        [_uploadHeaderBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_uploadHeaderBtn addTarget:self action:@selector(selImgAction)  forControlEvents:UIControlEventTouchUpInside];
        
        _uploadHeaderBtn.titleLabel.font = GCFont_Regular(12);
        [_uploadHeaderBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
     
    }
    return _uploadHeaderBtn;
}
        
 
- (UITextField *)nameTf {
    if (!_nameTf) {
        _nameTf = [[UITextField alloc] init];
        _nameTf.delegate = self;
        _nameTf.backgroundColor = [UIColor whiteColor];
        _nameTf.textAlignment = NSTextAlignmentCenter;
        
        [_nameTf addTarget:self action:@selector(changedTextField:) forControlEvents:UIControlEventEditingChanged];
    }
    return _nameTf;
}
        
 
- (UIButton *)createBtn {
    if (!_createBtn) {
        _createBtn = [UIButton new];
        [_createBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_createBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red_Disable] forState:UIControlStateDisabled];
        [_createBtn addTarget:self action:@selector(createAction)  forControlEvents:UIControlEventTouchUpInside];
        
        _createBtn.titleLabel.font = GCFont_Regular(16);
        [_createBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    
        [_createBtn setTitle:@"创建聊天室" forState:UIControlStateNormal];
        _createBtn.enabled = NO;
    }
    return _createBtn;
}

@end
