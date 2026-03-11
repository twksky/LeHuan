//
//  GCQRCodeEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/1/29.
//

#import "QX9_GCQRCodeEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <GCPublic/UIImage+Extension.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCQRCodeEditViewController_MY7 ()
/* 白色底图 */
@property(nonatomic,strong)UIView *bgView;
/* 保存到相册 */
@property(nonatomic,strong)UIButton *savePicBtn;
/* 二维码图片 */
@property(nonatomic,strong)UIImageView *qrCodeImg;
/* 二维码上面的头像 */
@property(nonatomic,strong)UIImageView *qrCodeheaderImg;
/* 头像 */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称 */
@property(nonatomic,strong)UILabel *nicknameLab;
/* 性别 */
@property(nonatomic,strong)UIImageView *sexImg;
/* 所在地 */
@property(nonatomic,strong)UILabel *locationLab;
/* 账号 */
@property(nonatomic,strong)UILabel *accountLab;

/* hud */
@property(nonatomic,strong)MWToast *mwToast;
@end

@implementation QX9_GCQRCodeEditViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubview];
    [self updateWithUserInfo];
}

#pragma mark - data
// 更新数据
-(void)updateWithUserInfo{
    GCUserModel *userModel = MWCache.user;
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
    }];
    // 昵称贵族红名
    self.nicknameLab.text = userModel.disPlayName;
    if ([userModel getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    // 性别
    if (userModel.gender == GCGenderTypeFemale) {
        self.sexImg.image = [GCMineModuleService imageNamed:@"mine_editinfo_female"];
    }
    else{
        self.sexImg.image = [GCMineModuleService imageNamed:@"mine_editinfo_male"];
    }
    // 所在地（（规则：优先取取定位数据，在拿用户loc字段））
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    if (permission && MWCache.province.length && MWCache.city.length) {
        self.locationLab.text = [NSString stringWithFormat:@"%@·%@",MWCache.province,MWCache.city];
    }
    else{
        
        NSString *text = @"";
        if(MWCache.user.loc.province.length){
            text = MWCache.user.loc.province;
        }
        if(text.length && MWCache.user.loc.city.length){
            text = [NSString stringWithFormat:@"%@·%@",text,MWCache.user.loc.city];
        }else{
            if(MWCache.user.loc.city.length){
                text = MWCache.user.loc.city;
            }
        }
        self.locationLab.text = text;
    }
    
    // 账号
    self.accountLab.text = [NSString stringWithFormat:@"扫一扫，加我%@  ID:%@",kAppName,userModel.account];
    // 头像二维码
    [self.qrCodeheaderImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
    }];
}

#pragma mark - UI

-(void)configSubview{
    [self initNavigationItemWithTitle:@"二维码名片" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.view.backgroundColor = GCColor_Background;
    [self bgView];
    [self qrCodeImg];
    [self savePicBtn];
    [self headerImg];
    [self nicknameLab];
    [self sexImg];
    [self locationLab];
    [self accountLab];
    [self qrCodeheaderImg];
    [self requestShareUrl];
}
#pragma mark - lazy
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_bgView, 16);
        [self.view addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.top.mas_equalTo(NaviBar_H + 30);
            make.height.mas_equalTo(419);
        }];
    }
    return _bgView;
}
-(UIButton *)savePicBtn{
    if (!_savePicBtn) {
        _savePicBtn = [UIButton new];
        [_savePicBtn setTitle:@"保存到相册" forState:UIControlStateNormal];
        [_savePicBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_savePicBtn setBackgroundColor:GCColor_Main];
        _savePicBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_savePicBtn, 10);
        [_savePicBtn addTarget:self action:@selector(savePicClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_savePicBtn];
        [_savePicBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(50);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.top.equalTo(self.bgView.mas_bottom).mas_offset(30);
        }];
    }
    return _savePicBtn;
}
-(UIImageView *)qrCodeImg{
    if (!_qrCodeImg) {
        _qrCodeImg = [UIImageView new];
        _qrCodeImg.contentMode = UIViewContentModeScaleAspectFit;
        _qrCodeImg.backgroundColor = [UIColor lightGrayColor];
        [self.bgView addSubview:_qrCodeImg];
        [_qrCodeImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(195, 195));
            make.centerX.equalTo(self.bgView);
            make.top.mas_equalTo(124);
        }];
    }
    return _qrCodeImg;
}
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headerImg, 6);
        [self.bgView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(50, 50));
            make.left.mas_equalTo(26);
            make.top.mas_equalTo(26);
        }];
    }
    return _headerImg;
}
-(UIImageView *)qrCodeheaderImg{
    if (!_qrCodeheaderImg) {
        _qrCodeheaderImg = [UIImageView new];
        _qrCodeheaderImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewBorderRadius(_qrCodeheaderImg, 6, 2, [UIColor whiteColor]);
        [self.qrCodeImg addSubview:_qrCodeheaderImg];
        [_qrCodeheaderImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(50, 50));
            make.center.equalTo(self.qrCodeImg);
        }];
    }
    return _qrCodeheaderImg;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(18);
        [self.bgView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.headerImg.mas_right).mas_offset(10);
            make.top.mas_equalTo(26);
            make.height.mas_equalTo(26);
            make.right.mas_equalTo(-10);
        }];
    }
    return _nicknameLab;
}
-(UIImageView *)sexImg{
    if (!_sexImg) {
        _sexImg = [UIImageView new];
        [self.bgView addSubview:_sexImg];
        [_sexImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(12, 12));
            make.left.equalTo(self.headerImg.mas_right).mas_offset(10);
            make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(7);
        }];
    }
    return _sexImg;
}
-(UILabel *)locationLab{
    if (!_locationLab) {
        _locationLab = [UILabel new];
        _locationLab.textColor = GCColor_Text3;
        _locationLab.font = GCFont_Regular(12);
        [self.bgView addSubview:_locationLab];
        [_locationLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexImg.mas_right).mas_offset(4);
            make.centerY.equalTo(self.sexImg);
            make.height.mas_equalTo(22);
            make.right.mas_equalTo(-10);
        }];
    }
    return _locationLab;
}
-(UILabel *)accountLab{
    if (!_accountLab) {
        _accountLab = [UILabel new];
        _accountLab.textColor = GCColor_Text3;
        _accountLab.textAlignment = 1;
        _accountLab.font = GCFont_Regular(14);
        [self.bgView addSubview:_accountLab];
        [_accountLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.right.mas_equalTo(-10);
            make.top.equalTo(self.qrCodeImg.mas_bottom).mas_offset(18);
            make.height.mas_equalTo(26);
        }];
    }
    return _accountLab;
}
#pragma mark - action
// 保存到相册
-(void)savePicClicked:(UIButton *)button{
    self.mwToast = MWToast.showHud();
    [self imageFromView:self.bgView];
}
// 生成图片
- (UIImage *)imageFromView:(UIView *)snapView {
    
    UIGraphicsBeginImageContextWithOptions(snapView.frame.size,NO,0);// 图片质量好
//    UIGraphicsBeginImageContext(snapView.frame.size);// 图片质量差
    CGContextRef contextRef = UIGraphicsGetCurrentContext();
    [snapView.layer renderInContext:contextRef];
    UIImage *targetImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    // 保存相册
    UIImageWriteToSavedPhotosAlbum(targetImage, self, @selector(image:didFinishSavingWithError:contextInfo:), NULL);
    return targetImage;
}

// 保存到相册
- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void*) contextInfo{
    [self.mwToast hide];
    if(error){
        GCLog(@"保存到相册失败");
        MWToast.showMsg(@"保存失败");
    }else{
        MWToast.showMsg(@"保存成功");
        GCLog(@"保存到相册成功");
    }
}

#pragma mark - 接口
-(void)requestShareUrl{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            NSDictionary *dic = response.data;
            NSString *token = dic[@"token"];
            NSString *shareUrl =  [NSString stringWithFormat:@"%@/%@",[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareUser],token];
            // 二维码
            self.qrCodeImg.image = [UIImage generateWithLogoQRCodeData:shareUrl];
        }
    }] getShareTokenWithId:MWCache.user.userId shareTokenType:GCShareTokenTypeUser];
}
@end
