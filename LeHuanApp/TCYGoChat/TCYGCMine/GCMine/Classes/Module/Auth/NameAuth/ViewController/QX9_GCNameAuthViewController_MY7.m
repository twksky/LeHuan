//
//  GCNameAuthViewController.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCNameAuthViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <YYText/YYText.h>
#import "QX9_GCAuthTfView_MY7.h"
#import <GCPublic/GCDataSource.h>

#import <AliyunIdentityManager/AliyunIdentityManager.h>

#import "QX9_GCNameAuthFailViewController_MY7.h"
#import "QX9_GCLocationAuthAlertView_MY7.h"
#import "QX9_GCRoamSettingViewController_MY7.h"

@interface QX9_GCNameAuthViewController_MY7 ()

@property (nonatomic, strong) QX9_GCAuthTfView_MY7 * nameTf; //名字
@property (nonatomic, strong) QX9_GCAuthTfView_MY7 * idTf; //身份证号

@property (nonatomic, strong) UIButton * verBtn;  //提交按钮


/// 文本编辑内容改变，用于处理 发送是否可点击
@property (nonatomic, copy) void(^textFieldChangeBlk)(void);
        

@end

@implementation QX9_GCNameAuthViewController_MY7

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    
    //监听tf内容变化
    [self textFieldChangeEvent];
    [self setupView];
    
    [self.nameTf beginFirstResp];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}



#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    
    self.title = @"实名认证";
    
    UIImageView * topV = [UIImageView new];
    topV.image = [GCMineModuleService imageNamed:@"AuthIdTopBg"];
    [self.view addSubview:topV];
    [topV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
    }];
    
    [self.view addSubview:self.nameTf];
    [self.nameTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topV.mas_bottom).offset(26);
        make.left.right.offset(0);
    }];
    
    [self.view addSubview:self.idTf];
    [self.idTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameTf.mas_bottom);
        make.left.right.offset(0);
    }];
 
    [self.view addSubview:self.verBtn];
    [self.verBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.idTf.mas_bottom).offset(28);
        make.height.mas_equalTo(50);;
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(14);
    desLab.numberOfLines = 0;
    [self.view addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.verBtn.mas_bottom).offset(23);
    }];
    
    NSString * appName = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"];

    desLab.text =  [NSString stringWithFormat:@"认证信息仅用于实名认证，%@会严格保密。 \n\n证件信息绑定后不能修改，请填写本人实名信息，如非本人实名将无法提现 \n\n无法完成实名认证，请联系客服",appName];

}


#pragma mark- Event
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
}

//输入内容改变时调用
- (void)textFieldChangeEvent {
    __weak typeof(self) weakSelf = self;
    [self setTextFieldChangeBlk:^{
         
        if (!weakSelf.nameTf.text.length) {
            weakSelf.verBtn.enabled = NO;
            return;
        }
        if (!weakSelf.idTf.text.length) {
            weakSelf.verBtn.enabled = NO;
            return;
        }
        
        weakSelf.verBtn.enabled = YES;
    }];
}

/// 提交
- (void)submitAction {
    
    if (!self.nameTf.text.length) {
        MWToast.showMsg(@"请输入您的姓名");
        return;
    }
    if (!self.idTf.text.length) {
        MWToast.showMsg(@"请输入您的身份证号码");
        return;
    }
    
    if (![self validateIdentityCard:self.idTf.text]) {
        MWToast.showMsg(@"请您输入有效的身份证号码");
        return;
    }
    
    [self.view endEditing:YES];
  
    NSDictionary * metaInfo = [AliyunIdentityManager getMetaInfo];
    WeakSelf(self);
    
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            NSString * certifyId = response.data[@"certifyId"];//实人认证唯一标识。
            NSString * orderNo = response.data[@"orderNo"]; // 订单号
            
            [self faceAuthingWithCerId:certifyId orderNo:orderNo];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getRealAuthVertifyTokenWithName:self.nameTf.text idCardNum:self.idTf.text meta:metaInfo type:(GCAliyunAuthTypeReal)];
 
}


//人脸认证
- (void)faceAuthingWithCerId:(NSString *)certifyId orderNo:(NSString *)orderNo {
    NSMutableDictionary * extParams = [NSMutableDictionary dictionary];
//            通过以下代码传入当前viewController，用于展现网络加载和presentViewController。
    [extParams setValue:self forKey:@"currentCtr"];
    
//            如需设置OCR的下一步按钮的颜色，在extParams中添加按钮的正常颜色和按钮按下时的颜色。代码示例如下：
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_BOTTOM_BUTTON_COLOR];
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_BOTTOM_BUTTON_CLICKED_COLOR];
    
//            如需设置扫脸时的圆圈颜色，在extParams中添加圆圈颜色。代码示例如下：
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_FACE_CIRCLE_COLOR];

    WeakSelf(self);
    [[AliyunIdentityManager sharedInstance] verifyWith:certifyId extParams:extParams onCompletion:^(ZIMResponse *response) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *title = @"刷脸成功";
            switch (response.code) {
                case ZIMResponseSuccess: //1000。
                {
                    //认证成功获取结果
                    [[self.api makeCompletionHandler:^(MWResponseModel *responseResult) {
                        if (responseResult.isSuccess) {
                            MWToast.showMsg(@"");
                            // 实名认证成功
                           // [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_RealNameAuthenticationSuccess object:nil];
                            [weakself realNameSuccess];
                        } else {
                            MWToast.showMsg(responseResult.msg);
                        }
                    }] getIdAuthResultWithCertifyId:certifyId orderNo:orderNo];
                }
                    break;
                case ZIMInterrupt:   //1003。
                    title = @"用户退出";
                    break;
                case ZIMNetworkfail: //2002。
                    title = @"网络错误";
                    break;
                case ZIMTIMEError: //2003。
                    title = @"设备时间设置不对";
                    break;
                case ZIMResponseFail: //2006。
                {
                    title = @"刷脸失败";
     
                    QX9_GCNameAuthFailViewController_MY7 * vc = [[QX9_GCNameAuthFailViewController_MY7 alloc] initWithCertifyId:certifyId orderNo:orderNo];
                    vc.modalPresentationStyle = UIModalPresentationFullScreen;
                    [vc setRetryBlk:^{
                        [self submitAction];
                    }];
                    [self presentViewController:vc animated:YES completion:nil];
                }
                    break;
                case ZIMInternalError:   //1001。
                    title = @"初始化失败";
                    break;
                default:
                    break;
            }
            
        });
    }];
}

#pragma mark- Getting

- (QX9_GCAuthTfView_MY7 *)nameTf {
   if (!_nameTf) {
       _nameTf = [[QX9_GCAuthTfView_MY7 alloc] initWithTitle:@"真实姓名" placeHolder:@"请输入您的姓名"];
       _nameTf.textChangeBlk = self.textFieldChangeBlk;
       _nameTf.type = GCAuthTfViewInputTypeName;
       _nameTf.maxNum = 200;

   }
   return _nameTf;
}
       

- (QX9_GCAuthTfView_MY7 *)idTf {
   if (!_idTf) {
       _idTf = [[QX9_GCAuthTfView_MY7 alloc] initWithTitle:@"身份证号" placeHolder:@"请输入您的身份证号码"];
       _idTf.textChangeBlk = self.textFieldChangeBlk;
       _idTf.type = GCAuthTfViewInputTypeIdNum;
       _idTf.maxNum = 18;
   }
   return _idTf;
}

- (UIButton *)verBtn {
    if (!_verBtn) {
        _verBtn = [UIButton new];
        [_verBtn addTarget:self action:@selector(submitAction)  forControlEvents:UIControlEventTouchUpInside];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red_Disable] forState:UIControlStateDisabled];
        _verBtn.titleLabel.font = GCFont_Medium(16);
        [_verBtn setTitle:@"提交" forState:UIControlStateNormal];
        _verBtn.layer.cornerRadius = 10;
        _verBtn.clipsToBounds = YES;
        _verBtn.enabled = NO;
    }
    return _verBtn;
}

#pragma mark-
//身份证号
- (BOOL)validateIdentityCard: (NSString *)identityCard
{
    BOOL flag;
    if (identityCard.length <= 0) {
        flag = NO;
        return flag;
    }
    NSString *regex2 = @"^(\\d{14}|\\d{17})(\\d|[xX])$";
    NSPredicate *identityCardPredicate = [NSPredicate predicateWithFormat:@"SELF MATCHES %@",regex2];
    return [identityCardPredicate evaluateWithObject:identityCard];
}


- (void)realNameSuccess
{
    [self.navigationController popViewControllerAnimated:YES];
    
    [QX9_GCLocationAuthAlertView_MY7 showAlertWithHandler:^{
        [self pushToLocationVC];
    }];
    
}



- (void)pushToLocationVC
{
    QX9_GCRoamSettingViewController_MY7 * vc = [[QX9_GCRoamSettingViewController_MY7 alloc] init];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

@end
