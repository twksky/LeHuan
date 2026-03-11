//
//  GCRealAuthResultViewController.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCRealAuthResultViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/UIButton+Extension.h>

@interface QX9_GCRealAuthResultViewController_MY7 ()

/// 当前头像
@property (nonatomic, strong) UIImageView * imgV1;
/// 认证照片
@property (nonatomic, strong) UIImageView * imgV2;

/// 结果
@property (nonatomic, strong) QX9_GCAuthRealResultModel_MY7 * result;
@property (nonatomic, strong) UIImage * authImg;

@end

@implementation QX9_GCRealAuthResultViewController_MY7

/// 初始化 校验结果
/// @param result 结果
- (instancetype)initWithResult:(QX9_GCAuthRealResultModel_MY7 *)result authImg:(UIImage *)authImg {
    if (self = [super init]) {
        self.result = result;
        self.authImg = authImg;
    }
    return self;
}
#pragma mark-
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

}

- (void)setupView {
    self.title = @"真人认证";
    
    CGFloat itemW = (Screen_W - 16*2 - 11)/2;
    
    UIImageView * imgV1 = [UIImageView new];
    [imgV1 sd_setImageWithURL:[NSURL URLWithString:[MWCache.user.avatar gc_imageUrlWithQuality:60]] placeholderImage:PlaceholderImage_Default];
    imgV1.contentMode = UIViewContentModeScaleAspectFill;
    [self.view addSubview:imgV1];
    [imgV1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.offset(16);
        make.width.height.mas_equalTo(itemW);
    }];
    imgV1.layer.cornerRadius = 6;
    imgV1.clipsToBounds = YES;
    
    UILabel * lab1 = [UILabel new];
    lab1.textColor = GCColor_Text1;
    lab1.font = GCFont_Regular(12);
    lab1.text = @"当前头像";
    [self.view addSubview:lab1];
    [lab1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgV1.mas_bottom).offset(10);
        make.centerX.equalTo(imgV1);
    }];
    
    UIImageView * imgV2 = [UIImageView new];
    imgV2.image = self.authImg;
    imgV2.contentMode = UIViewContentModeScaleAspectFill;
    [self.view addSubview:imgV2];
    [imgV2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.right.offset(-16);
        make.width.height.mas_equalTo(itemW);
    }];
    imgV2.layer.cornerRadius = 6;
    imgV2.clipsToBounds = YES;
    
    UILabel * lab2 = [UILabel new];
    lab2.textColor = GCColor_Text1;
    lab2.font = GCFont_Regular(12);
    lab2.text = @"认证照片";
    [self.view addSubview:lab2];
    [lab2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgV2.mas_bottom).offset(10);
        make.centerX.equalTo(imgV2);
    }];
    
    self.imgV1 = imgV1;
    self.imgV2 = imgV2;
    

    UIView * msgV  = [self msgViewWithMsg:self.result.msg isError:!self.result.pass];
    [self.view addSubview:msgV];
    [msgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lab2.mas_bottom).offset(25);
        make.centerX.offset(0);
    }];
    
    UIButton * editBtn = [UIButton new];
   
    [editBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [editBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    editBtn.titleLabel.font = GCFont_Regular(16);
    
    [editBtn setTitle:@"编辑头像" forState:UIControlStateNormal];
    
    editBtn.layer.cornerRadius = 10;
    editBtn.clipsToBounds = YES;
    
    [self.view addSubview:editBtn];
    [editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(msgV.mas_bottom).offset(36);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
    }];
    
    UIButton * retryBtn = [UIButton new];
    retryBtn.backgroundColor = [UIColor clearColor];
    [retryBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    retryBtn.titleLabel.font = GCFont_Regular(16);
    [retryBtn setTitle:@"重新拍照" forState:UIControlStateNormal];
    
    [self.view addSubview:retryBtn];
    [retryBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(50);
        make.top.equalTo(editBtn.mas_bottom).offset(10);
    }];
    
    
    
    UIButton * okBtn = [UIButton new];
   
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    
    okBtn.titleLabel.font = GCFont_Regular(16);
    [okBtn setTitle:@"我知道了" forState:UIControlStateNormal];
    
    okBtn.layer.cornerRadius = 10;
    okBtn.clipsToBounds = YES;
    
    [self.view addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(msgV.mas_bottom).offset(36);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
    }];
    okBtn.hidden = YES;
    
    
    //错误信息
    YYLabel * errorLab = [YYLabel new];
    errorLab.textColor = GCColorFromString(@"FFDF6F");
    errorLab.font = GCFont_Semibold(16);
    errorLab.layer.borderColor = errorLab.textColor.CGColor;
    errorLab.layer.borderWidth = 1;
    errorLab.textContainerInset = UIEdgeInsetsMake(5, 5, 5, 5);
    [self.view addSubview:errorLab];
    
    [errorLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.equalTo(imgV1);
    }];
//    errorLab.transform = CGAffineTransformRotate(CGAffineTransformIdentity, -M_PI_2/3);
    
    errorLab.hidden = YES;
    
    
   
    if (self.result.code == 419) {
        
        errorLab.hidden = NO;
        errorLab.text = @"未检测到人脸";
        //编辑资料 重新拍照
        editBtn.hidden = NO;
        retryBtn.hidden = NO;
        okBtn.hidden = YES;
        
    } else {
        
        if (!self.result.pass) {
            errorLab.hidden = NO;
            errorLab.text = @"非同一个人";
            //编辑资料 重新拍照
            editBtn.hidden = NO;
            retryBtn.hidden = NO;
            okBtn.hidden = YES;
        } else {
            //认证成功  知道了 修改审核状态
            editBtn.hidden = YES;
            retryBtn.hidden = YES;
            okBtn.hidden = NO;
            
            GCUserModel * user = MWCache.user;
            user.realAuth = YES;
            MWCache.user = user;
            
        }
    }
    
    [retryBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //拍照
        !self.redoBlk?:self.redoBlk();
    }];
    
    [editBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //编辑头像
        !self.editAvatarBlk?:self.editAvatarBlk();
        
    }];
    
    [okBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //我知道了
        !self.waiteAuditBlk?:self.waiteAuditBlk();
        [self.navigationController popViewControllerAnimated:YES];
    }];
}

/// 提示文字
/// @param msg 内容
/// @param isError 是否错误信息
- (UIView *)msgViewWithMsg:(NSString *)msg isError:(BOOL)isError {
    UIView * msgV = [UIView new];
    
    UIImageView * signIconV = [UIImageView new];
    signIconV.image = [GCMineModuleService imageNamed:isError?@"":@"AuthRight"];
    [msgV addSubview:signIconV];
    [signIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.bottom.offset(0);
        make.width.height.mas_equalTo(18);
    }];
    
    UILabel * lab = [UILabel new];
    lab.textColor = isError?GCColor_Red:GCColor_Text1;
    lab.font = GCFont_Semibold(14);
    lab.text = msg;
    [msgV addSubview:lab];
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(signIconV);
        make.right.offset(0);
        make.left.equalTo(signIconV.mas_right);
    }];
    
    return msgV;
}

@end
