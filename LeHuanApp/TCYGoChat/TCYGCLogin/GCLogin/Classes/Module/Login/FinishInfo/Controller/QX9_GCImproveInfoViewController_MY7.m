//
//  QX9_GCImproveInfoViewController_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCImproveInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCBindPhoneAvatarCell_MY7.h"
#import "QX9_GCBindPhoneBirthDayCell_MY7.h"
#import "QX9_GCBindPhoneGenderCell_MY7.h"
#import "QX9_GCBindPhoneInviteCodeCell_MY7.h"
#import "QX9_GCBindPhoneNickNameCell_MY7.h"
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import "UIView+Gradient.h"
#import <GCPublic/QX9_GCPickerView_MY7.h>
#import <SharetraceSDK/SharetraceSDK.h>
#import "QX9_GCLoginBindPhoneViewController_MY7.h"


@interface QX9_GCImproveInfoViewController_MY7 ()
@property (nonatomic, strong) QX9_GCLoginFinishInfoModel_MY7 *infoModel;
@property (nonatomic, weak)UIButton *enterBtn;
/** 中科人卫客服 */
@property (nonatomic, strong) UILabel *kefuBtn;
@property (nonatomic, strong) UIView *kefuline;
@end

@implementation QX9_GCImproveInfoViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self initUI];
    [self configData];
    [self getNewInvitationCode];
}

- (void)initUI
{
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor whiteColor];
    
    self.tableView.backgroundColor = [UIColor whiteColor];
    [self.tableView registerClass:UITableViewCell.class forCellReuseIdentifier:NSStringFromClass(UITableView.class)];
    [self.tableView registerClass:QX9_GCBindPhoneAvatarCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCBindPhoneAvatarCell_MY7.class)];
    [self.tableView registerClass:QX9_GCBindPhoneBirthDayCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCBindPhoneBirthDayCell_MY7.class)];
    [self.tableView registerClass:QX9_GCBindPhoneGenderCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCBindPhoneGenderCell_MY7.class)];
    [self.tableView registerClass:QX9_GCBindPhoneInviteCodeCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCBindPhoneInviteCodeCell_MY7.class)];
    [self.tableView registerClass:QX9_GCBindPhoneNickNameCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCBindPhoneNickNameCell_MY7.class)];
    
    UIView *footerView = UIView.new;
    footerView.frame = CGRectMake(0, 0, Screen_W, 50+50+30);

    UIButton *enterBtn = UIButton.new;
    [footerView addSubview:enterBtn];
    
    enterBtn.frame = CGRectMake(32, 0, Screen_W-64, 50);
    enterBtn.layer.cornerRadius = 25;
    [enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
   // enterBtn.backgroundColor = [UIColor colorWithRed:190/255.0f green:121/255.0f blue:247/255.0f alpha:1.0];
    UIColor *color1= GCColor_Main;
    UIColor *color2 = GCColor_Main;
    
    
    
    [enterBtn setTitle:@"开启缘分" forState:UIControlStateNormal];
    enterBtn.titleLabel.font = GCFont(16);
    [enterBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [enterBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    
    _enterBtn = enterBtn;
    self.tableView.tableFooterView = footerView;
    
    [footerView addSubview:self.kefuBtn];
    [footerView addSubview:self.kefuline];
}

- (void)configData
{
    if (self.userModel.nickname) {
        self.infoModel.nickname = self.userModel.nickname;
    }else{
        self.infoModel.nickname = [self getRandomNickname];
    }
}

- (void)getNewInvitationCode
{
    self.view.pageState = MWPageStateLoading;
    [Sharetrace getInstallTrace:^(AppData * _Nullable appdata) {
        self.view.pageState = MWPageStateHidden;
        //NSLog(@"ShareTrace success:  paramsData：%@", [appdata paramsData]);
       // NSString *text = [NSString stringWithFormat:@"默认参数:%@",[appdata paramsData]];
       // NSString *parames = @"code=78T7FQ1";
        NSString *parames = [appdata paramsData];
        NSDictionary *json = [NSString getUrlParamesWithNoHttp:parames];
        NSString *code = json[@"code"];
        if(code.length){
            self.infoModel.inviteCode = code;
           
        }else{
            UIPasteboard *p = [UIPasteboard generalPasteboard];
            NSString *codeStr = p.string;
            if(codeStr.length){
                self.infoModel.inviteCode = codeStr;
            }

        }
        
        [self.tableView reloadData];
        GCLog(@"ShareTrace success:  paramsData：%@", json);
       // MWToast.showMsg(text);
    } :^(NSInteger code, NSString * _Nonnull message) {
        self.view.pageState = MWPageStateHidden;
        GCLog(@"ShareTrace fail: code：%ld; message：%@", code, message);
    
        [self.tableView reloadData];
    }];
}

#pragma mark - getter

-(QX9_GCLoginFinishInfoModel_MY7 *)infoModel{
    if (!_infoModel) {
        _infoModel = [QX9_GCLoginFinishInfoModel_MY7 new];
        _infoModel.gender = GCGenderTypeMale;
    }
    return _infoModel;
}

- (NSString *)getAvatarUrl
{
    if(self.infoModel.gender == GCGenderTypeMale){
        return AppDefaultMaleAvatarUrl;
    }else{
        return AppDefaultFeMaleAvatarUrl;
    }
}


// 获取随机昵称
-(NSString *)getRandomNickname{
    NSString *resultString  = @"";
    NSBundle *bundle = [GCLoginModuleService assetsBundle];
    NSString *urlA = [bundle pathForResource:@"nicknameA" ofType:@"json"];
    NSString *urlB = [bundle pathForResource:@"nicknameB" ofType:@"json"];
    //加载JSON文件
    NSData *dataA = [NSData dataWithContentsOfFile:urlA];
    NSData *dataB = [NSData dataWithContentsOfFile:urlB];
    if (dataA && dataB) {
        // A:形容词
        NSArray *arrA = [NSJSONSerialization JSONObjectWithData:dataA options:0 error:nil];
        int aIndex = [NSString gc_getRandomNumber:0 to:(int)arrA.count - 1];
        NSString *aStr = arrA[aIndex];
        // B:名词
        NSArray *arrB = [NSJSONSerialization JSONObjectWithData:dataB options:0 error:nil];
        int bIndex = [NSString gc_getRandomNumber:0 to:(int)arrB.count - 1];
        NSString *bStr = arrB[bIndex];
        
        resultString = [NSString stringWithFormat:@"%@%@",aStr,bStr];
    }
    return resultString;
}

#pragma mark - <UITableViewDelegate, UITableViewDataSource>

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
   
    if(indexPath.section == 0){
        QX9_GCBindPhoneAvatarCell_MY7 *avatarCell =  [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneAvatarCell_MY7.class) forIndexPath:indexPath];
        [avatarCell updateItems:self.infoModel userModel:self.userModel];
        return avatarCell;
    }else if (indexPath.section == 1){
        
        QX9_GCBindPhoneGenderCell_MY7 *genderCell =  [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneGenderCell_MY7.class) forIndexPath:indexPath];
        [genderCell updateItems:self.infoModel];
        WeakSelf(self);
         genderCell.updateGenderHandler = ^{
             [weakself.tableView reloadData];
         };
        return genderCell;
    }else if (indexPath.section == 2){
        QX9_GCBindPhoneNickNameCell_MY7 *nickNameCell =  [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneNickNameCell_MY7.class) forIndexPath:indexPath];
        [nickNameCell updateItems:self.infoModel];
        WeakSelf(self);
        nickNameCell.textFieldHasChange = ^(NSString * _Nonnull text) {
           
        };
        nickNameCell.nickNameRefreshHandler = ^{
            weakself.infoModel.nickname = [weakself getRandomNickname];
            [weakself.tableView reloadData];
        };
        return nickNameCell;
    }else if (indexPath.section == 3){
        
        QX9_GCBindPhoneBirthDayCell_MY7 *birthDayCell =  [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneBirthDayCell_MY7.class) forIndexPath:indexPath];
        [birthDayCell updateItems:self.infoModel];
        WeakSelf(self);
        birthDayCell.pickBirthDayHandler = ^{
            [weakself showDateView];
        };
        
        return birthDayCell;
        
    }else if (indexPath.section == 4){
        QX9_GCBindPhoneInviteCodeCell_MY7 *inviteCell =  [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneInviteCodeCell_MY7.class) forIndexPath:indexPath];
        [inviteCell updateItems:self.infoModel];
        return inviteCell;
    }
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCBindPhoneInviteCodeCell_MY7.class) forIndexPath:indexPath];
   // cell.textLabel.text = [NSString stringWithFormat:@"indexRow:%@",@(indexPath.row)];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if(indexPath.section == 0){
        return 120;
    }else if(indexPath.section == 1){
        return 103;
    }else if(indexPath.section == 2){
        return 80;
    }
    else if(indexPath.section == 3){
        return 95;
    }else if(indexPath.section == 4){
        return 90;
    }
    return 54;
}


#pragma mark - actions

// 显示日期选择弹窗
-(void)showDateView{
    // 隐藏键盘
    [self.view endEditing:YES];
    WeakSelf(self);
    QX9_GCPickerView_MY7 * picker = [QX9_GCPickerView_MY7 showInViewC:nil withType:GCPickerViewTypeDate];
    [picker setMaxDate:[NSDate gc_getMaxDate] minDate:[NSDate gc_getMinDate]];
    [picker setTitle:@"生日"];
    [picker setFinishBtnTitle:@"确定"];
    if (self.infoModel.birthDay > 0) {
        NSString *selectDateString = [NSDate stringYMDFromTimeInterval:self.infoModel.birthDay];
        [picker setCurrDateStr:selectDateString formatter:@"yyyy-MM-dd"];
    }
    else{
        [picker setCurrDateStr:@"1990-01-01" formatter:@"yyyy-MM-dd"];
    }
    [picker setDateCompleteBlk:^(NSDate * _Nonnull date, NSString * _Nonnull dateStr) {
        StrongSelf(self);
        self.infoModel.birthDay = [date timeIntervalSince1970] * 1000;
        
        [self.tableView reloadData];
    }];
}


- (void)enterActions:(UIButton *)button{
    if(!self.infoModel.nickname || self.infoModel.nickname.length <= 0){
        MWToast.showMsg(@"请填写昵称");
        return;
    }
    
    if(self.infoModel.birthDay <= 0){
        MWToast.showMsg(@"请选择出生日期");
        return;
    }
    
    [self requestFinishInfo];
}


#pragma mark - 网络请求

/// 请求完善资料
-(void)requestFinishInfo{
    self.enterBtn.enabled = NO;
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCLoginCompleteInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            GCLog(@"完善资料接口");
        self.enterBtn.enabled = YES;
        if (response.isSuccess) {
            GCLoginCompleteInfoModel *infoModel = response.data;
            [self updateUserInfoWithInfoModel:infoModel];
            // 是否绑定手机号
            GCUserModel *userModel = self.userModel;
            MWCache.user = userModel;
            userModel.isPerfectInfo = YES;
            if (self.userModel.phone > 0) {
                // 进入首页
                [GCModuleService loginSuccessJumpHomeVC];
            }
            else{
                // 绑定手机
                QX9_GCLoginBindPhoneViewController_MY7 *vc = [QX9_GCLoginBindPhoneViewController_MY7 new];
                vc.userModel = userModel;
                [self.navigationController pushViewController:vc animated:YES];
            }
        }
        // 绑定失败，要重新展示邀请码填写框
        if (response.code == GCResponseCodePerfectInfoBindCodeFailed) {
           
        }
    }]lgoinCompleteInfoWithNickname:self.infoModel.nickname avatar:self.infoModel.avatar gender:self.infoModel.gender birthday:self.infoModel.birthDay inviteCode:self.infoModel.inviteCode];
}


-(void)updateUserInfoWithInfoModel:(GCLoginCompleteInfoModel *)infoModel{
    self.userModel.avatar = self.infoModel.avatar;
    self.userModel.nickname = self.infoModel.nickname;
    self.userModel.gender = self.infoModel.gender;
    self.userModel.birthDay = self.infoModel.birthDay;
    MWCache.user = self.userModel;
}

// 客服
-(UILabel *)kefuBtn{
    if (!_kefuBtn) {
        _kefuBtn = [UILabel new];
       // _otherPhoneLoginBtn.backgroundColor = GCColor_Main;
        NSString * expTitleStr = @"如果登录遇到问题，请联系客服";
        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:expTitleStr];
        [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor blackColor]} range:NSMakeRange(0, @"如果登录遇到问题，".length)];
        [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor greenColor]} range:NSMakeRange(@"如果登录遇到问题，".length, @"请联系客服".length)];
        _kefuBtn.attributedText = attStr;
        
        _kefuBtn.font = GCFont_Medium(14);
        UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(kefuClicked:)];
        [_kefuBtn addGestureRecognizer:tap1];
        _kefuBtn.textAlignment = NSTextAlignmentCenter;
        _kefuBtn.numberOfLines = 0;
        _kefuBtn.userInteractionEnabled = YES;
        [_kefuBtn sizeToFit];
        _kefuBtn.frame = CGRectMake(32, 50+8, Screen_W-64, 34*2);
        
    }
    return _kefuBtn;
}
-(UIView *)kefuline{
    if (!_kefuline) {
        _kefuline = [[UIView alloc] init];
        _kefuline.backgroundColor = [UIColor greenColor];
        _kefuline.frame = CGRectMake((Screen_W-_kefuBtn.width)/2+_kefuBtn.width-95, 50+10+28, 95, 1);
        _kefuline.hidden = YES;
    }
    return _kefuline;
}

-(void)kefuClicked:(UIButton *)button{
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    NSLog(@"kefuClicked----%lld",self.userModel.userId);
    if (self.userModel.userId == 0){
        MWToast.showMsg(@"请重试");
    }else{
        [GCMineModuleService pushCustomerServiceViewController:self.userModel];
    }
    
}

@end
