//
//  GCEditInfoViewController.m
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCEditInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCPickerView_MY7.h>
#import <GCPublic/GCUserInfoModel.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCPermission_MY7.h>

#import "QX9_GCEditInfoItemModel_MY7.h"
#import "QX9_GCEditInfoDataTool_MY7.h"
#import "QX9_GCEditInfoCellFactory_MY7.h"
#import "QX9_GCSignatureEditViewController_MY7.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "QX9_GCNicknameEditViewController_MY7.h"
#import "QX9_GCQRCodeEditViewController_MY7.h"
#import "QX9_GCTagEditViewController_MY7.h"
#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import <GCPublic/MWAlerter+GCExtension.h>
#import "QX9_GCSchoolEditViewController_MY7.h"
#import "QX9_GCEditInfoHeaderView_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCEditInfoViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,TZImagePickerControllerDelegate>
/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSMutableArray *> * dataArr;
/** hud */
@property (nonatomic, strong) MWToast *mwtost;
/* 用户信息 */
@property(nonatomic,strong)GCUserInfoModel *userInfoModel;

@end

@implementation QX9_GCEditInfoViewController_MY7

#pragma mark -- 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubviews];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self requestUserInfoWithOption:MWProgressHudOptionAll];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
}


#pragma mark -- UI
-(void)configSubviews{
    // 配置导航栏按钮
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;
    [self initNavigationItemWithTitle:@"我的资料" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(leftClicked:)];

    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
//    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 17 + SafeArea_H, 0);
}


#pragma mark-  lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    // 数据
    NSMutableArray *tempArr = self.dataArr[indexPath.section];
    QX9_GCEditInfoItemModel_MY7 *model = tempArr[indexPath.row];
    QX9_GCEditInfoBaseTableViewCell_MY7 *cell = [QX9_GCEditInfoCellFactory_MY7 tableView:tableView itemModel:model];
    cell.itemModel = model;
    return cell;
}
#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 54;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSMutableArray *tempArr = self.dataArr[indexPath.section];
    QX9_GCEditInfoItemModel_MY7 *model = tempArr[indexPath.row];
    switch (model.itemType) {
        case GCEditInfoItemTypeHeaderImage:
        {
            // 审核中
            if (self.userInfoModel.avatarStatus == GCEditAvatarStatusTypeTypeReview) {
                MWToast.showMsg(@"头像审核中，暂无法上传");
            }
            else{
                [self showHeaderView];
            }
        }
            break;
        case GCEditInfoItemTypeVoiceSign:
        {
            // 审核中
            if (self.userInfoModel.voiceStatus == GCEditVoiceSignStatusTypeReview) {
                MWToast.showMsg(@"语音签名审核中，暂无法录制");
            }
            else{
                if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
                    QX9_GCVoiceSignatureViewController_MY7 *vc = [QX9_GCVoiceSignatureViewController_MY7 new];
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        }
            break;
        case GCEditInfoItemTypeNickname:
        {
            QX9_GCNicknameEditViewController_MY7 *vc = [QX9_GCNicknameEditViewController_MY7 new];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCEditInfoItemTypeQRCode:
        {
            QX9_GCQRCodeEditViewController_MY7 *vc = [QX9_GCQRCodeEditViewController_MY7 new];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCEditInfoItemTypeHeight:
        {
            [self showHeightView];
        }
            break;
        case GCEditInfoItemTypeEmotionalStatus:
        {
            [self showEmotionView];
        }
            break;
        case GCEditInfoItemTypeEducation:
        {
            [self showEducationView];
        }
            break;
        case GCEditInfoItemTypeIncome:
        {
            [self showIncomeView];
        }
            break;
        case GCEditInfoItemTypeProfession:
        {
            [self showProfessionView];
        }
            break;
        case GCEditInfoItemTypeSign:
        {
            GCUserModel *userModel = self.userInfoModel.user;
            if (!userModel.realAuth) {
                NSString *msg = [NSString stringWithFormat:@"%@提倡真实社交，个性签名需完成真人认证后才可填写哦~",kAppName];
                
                [MWAlerter alertCommonTitle:@"温馨提示" msg:msg leftTitle:@"取消" leftAction:^{
                    GCLog(@"取消");
                } rightTitle:@"确认" rightAction:^{
                    GCLog(@"确认");
                    QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                } hideWhenTouchOutside:YES];
            }
            else{
                QX9_GCSignatureEditViewController_MY7 *vc = [QX9_GCSignatureEditViewController_MY7 new];
                [self.navigationController pushViewController:vc animated:YES];
            }
           
        }
            break;
        case GCEditInfoItemTypeSchool:
        {
            QX9_GCSchoolEditViewController_MY7 *vc = [QX9_GCSchoolEditViewController_MY7 new];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCEditInfoItemTypeWeight:
        {
            [self showWeightView];
        }
            break;
        case GCEditInfoItemTypeHometown:
        {
            [self showHometownView];
        }
            break;
        case GCEditInfoItemTypeHousingStatus:
        {
            [self showHousingView];
        }
            break;
        case GCEditInfoItemTypeBuyHouse:
        {
            [self showBuyHouseView];
        }
            break;
        case GCEditInfoItemTypeBuyCar:
        {
            [self showBuyCarView];
        }
            break;
        case GCEditInfoItemTypeIntroduce:
        {
            GCUserModel *userModel = self.userInfoModel.user;
            if (!userModel.realAuth) {
                NSString *msg = [NSString stringWithFormat:@"%@提倡真实社交，自我介绍需完成真人认证后才可填写哦~",kAppName];
                
                [MWAlerter alertCommonTitle:@"温馨提示" msg:msg leftTitle:@"取消" leftAction:^{
                    GCLog(@"取消");
                } rightTitle:@"确认" rightAction:^{
                    GCLog(@"确认");
                    QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                } hideWhenTouchOutside:YES];
            }
            else{
                if (self.userInfoModel.introStatus == GCEditIntroduceStatusTypeReview) {
                    MWToast.showMsg(@"自我介绍审核中，暂无法编辑");
                }
                else{
                    QX9_GCIntroduceEditViewController_MY7 *vc = [QX9_GCIntroduceEditViewController_MY7 new];
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        }
            break;
        case GCEditInfoItemTypeLabel:
        {
            QX9_GCTagEditViewController_MY7 *vc = [QX9_GCTagEditViewController_MY7 new];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
            // 生日（陪聊 和 主播 这两种角色可以修改）
        case GCEditInfoItemTypeBirthday:
        {
            /*
            if (self.userInfoModel.user.ut == GCUserTypeMember || self.userInfoModel.user.ut == GCUserTypeAnchor) {
                [self showBirthdayView];
            }*/
            if(self.userInfoModel.user.isFemale){
                [self showBirthdayView];
            }
           
            
        }
            break;
            
        default:
            break;
    }
}
- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    UIView *footerView = [[UIView alloc] init];
    if (self.dataArr.count - 1 == section) {
        footerView.backgroundColor = [UIColor whiteColor];
    }
    else{
        footerView.backgroundColor = GCColorFromString(@"F7F7F8");
    }
    return footerView;
}
-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    if (self.dataArr.count - 1 == section) {
        return 17 + SafeArea_H;
    }
    return 6;
}

// 显示日期选择弹窗
-(void)showBirthdayView{
    WeakSelf(self);
    QX9_GCPickerView_MY7 * picker = [QX9_GCPickerView_MY7 showInViewC:nil withType:GCPickerViewTypeDate];
    [picker setMaxDate:[NSDate gc_getMaxDate] minDate:[NSDate gc_getMinDate]];
    [picker setTitle:@"生日"];
    [picker setFinishBtnTitle:@"确定"];
    if (self.userInfoModel.user.birthDay > 0) {
        NSString *selectDateString = [NSDate stringYMDFromTimeInterval:self.userInfoModel.user.birthDay];
        [picker setCurrDateStr:selectDateString formatter:@"yyyy-MM-dd"];
    }
    else{
        [picker setCurrDateStr:@"1990-01-01" formatter:@"yyyy-MM-dd"];
    }
    [picker setDateCompleteBlk:^(NSDate * _Nonnull date, NSString * _Nonnull dateStr) {
        StrongSelf(self);
//        self.infoModel.birthDay = [date timeIntervalSince1970] * 1000;
        NSDateFormatter *birthdayDateFormatter = [[NSDateFormatter alloc] init];
        birthdayDateFormatter.dateFormat = @"yyyy-MM-dd";
        NSString *selDateString = [birthdayDateFormatter stringFromDate:date];
        NSString *dateStringMS = [NSString stringWithFormat:@"%.0f",[date timeIntervalSince1970] * 1000];
        // 更新生日（陪聊、主播）
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Birthday content:dateStringMS];
              
    }];
}

#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    WeakSelf(self);
    if (![QX9_GCEditInfoDataTool_MY7 isAllFinishInfoWithUserInfoModel:self.userInfoModel]) {
        [MWAlerter alertCommonTitle:@"你还有红包未领取" msg:@"继续完善未填资料，可获得更多奖励哦~" leftTitle:@"放弃奖励" leftAction:^{
            StrongSelf(self);
            [self.navigationController popViewControllerAnimated:YES];
        } rightTitle:@"继续编辑" rightAction:^{
            
        } hideWhenTouchOutside:YES];
    }
    else{
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}

// 刷新列表
-(void)reloadListData{
    self.dataArr = [QX9_GCEditInfoDataTool_MY7 getEditInfoListArrWithUserInfoModel:self.userInfoModel];
    [self.tableView reloadData];
}

// 展示头像上传弹窗view
-(void)showHeaderView{
    WeakSelf(self);
    QX9_GCEditInfoHeaderView_MY7 *view = [[QX9_GCEditInfoHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 126, Screen_W, (120 + 48))];
   [MWAlerter alertEditInfoHeaderWithCustomView:view alertBottomAction:^(MWAlerter *alerter) {
       StrongSelf(self);
        GCLog(@"上传");
       [self uploadHeader];
    }];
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
// 展示身高
-(void)showHeightView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getHeigthDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"身高" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        GCLog(@"%@",selectString);// 150cm
        StrongSelf(self);
        NSString *heightStr = selectString;
        if ([heightStr containsString:@"cm"]) {
            heightStr = [heightStr stringByReplacingOccurrencesOfString:@"cm" withString:@""];
            [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Height content:heightStr];
        }
    }];
}
// 展示情感状态
-(void)showEmotionView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getEmotionDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"情感状态" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
        GCLog(@"%@",selectString);// 例如：单身
        NSString *emotionStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCEmotionStatus emotionStatus = [userModel getEmotionTypeWithString:emotionStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Emotion content:[NSString stringWithFormat:@"%lu",(unsigned long)emotionStatus]];
    }];
}
// 展示学历
-(void)showEducationView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getEducationDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"学历" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        GCLog(@"%@",selectString);// 例如：初中
        StrongSelf(self);
        NSString *eduStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCEducationType eduStatus = [userModel getEduTypeWithString:eduStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Education content:[NSString stringWithFormat:@"%lu",(unsigned long)eduStatus]];
    }];
}
// 展示年收入
-(void)showIncomeView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getIncomeDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"年收入" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
        GCLog(@"%@",selectString);// 例如：5万以下
        NSString *incomeStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCIncomeLevel incomeStatus = [userModel getIncomeTypeWithString:incomeStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Income content:[NSString stringWithFormat:@"%lu",(unsigned long)incomeStatus]];
    }];
}
// 展示体重
-(void)showWeightView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getWeightDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"体重" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        GCLog(@"%@",selectString);// 例如：30kg以下，100kg以上
        StrongSelf(self);
        NSString *weightStr = selectString;
        if ([weightStr containsString:@"kg"]) {
            if ([weightStr isEqualToString:@"30kg以下"]) {
                weightStr = @"29";
            }
            if ([weightStr isEqualToString:@"100kg以上"]) {
                weightStr = @"101";
            }
            weightStr = [weightStr stringByReplacingOccurrencesOfString:@"kg" withString:@""];
            [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Weight content:weightStr];
        }
    }];
}
// 展示住房情况
-(void)showHousingView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getHousingDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"居住情况" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
        GCLog(@"%@",selectString);// 例如： 住自己的房
        NSString *housingStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCHousingType housingStatus = [userModel getHousingTypeWithString:housingStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Housing content:[NSString stringWithFormat:@"%lu",(unsigned long)housingStatus]];
    }];
}
// 展示购房情况
-(void)showBuyHouseView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getBuyHouseDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"是否购房" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
        GCLog(@"%@",selectString);// 例如：已购房
        NSString *houseStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCOwnHouseType houseStatus = [userModel getHouseTypeWithString:houseStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_House content:[NSString stringWithFormat:@"%lu",(unsigned long)houseStatus]];
    }];
}
// 展示购车情况
-(void)showBuyCarView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getBuyCardDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoSinglePickerTitle:@"是否购车" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        GCLog(@"%@",selectString);// 例如：已购车（豪华型）
        StrongSelf(self);
        NSString *carStr = selectString;
        GCUserModel *userModel = self.userInfoModel.user;
        GCPersonCarType carStatus = [userModel getCarTypeWithString:carStr];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Car content:[NSString stringWithFormat:@"%lu",(unsigned long)carStatus]];
    }];
}
// 职业弹窗view
-(void)showProfessionView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getProfessionDataWithUser:self.userInfoModel.user];
    [MWAlerter alertEditInfoProfessionPickerTitle:@"职业" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        GCLog(@"%@",selectString);// 例如：不限-不限
        StrongSelf(self);
        // 规则为：优先取表格中岗位的值，若岗位为不限，则取职业类型的值
        NSString *profession = selectString;
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Profession content:profession];
    }];
}
// 展示家乡选择器view
-(void)showHometownView{
    QX9_GCPickerView_MY7 *picker = [QX9_GCPickerView_MY7 showInViewC:self withType:GCPickerViewTypeCityLevel2];
    [picker setTitle:@"家乡"];
    [picker setFinishBtnTitle:@"完成"];
    // 设置默认选中的城市
    GCUserModel *userModel = self.userInfoModel.user;
    NSString *selectString = userModel.hometown;
    NSArray *tempArr = [selectString componentsSeparatedByString:@"-"];
    NSString *provice = @"";
    NSString *city = @"";
    if (tempArr.count > 0) {
        provice = tempArr[0];
    }
    if (tempArr.count > 1) {
        city = tempArr[1];
    }
    [picker setCityWithProvice:provice city:city area:@""];
    WeakSelf(self);
    picker.cityCompleteBlk = ^(NSString * _Nonnull provice, NSString * _Nonnull city, NSString * _Nonnull area) {
        StrongSelf(self);
        NSString *hometown = [NSString stringWithFormat:@"%@-%@",provice,city];
        [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Hometown content:hometown];
    };
}

#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    // 请求上传头像
    [self requestUploadWithImage:photos.firstObject];
}

#pragma mark -- 接口

// 更新用户信息
-(void)requestUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            // 修改用户头像（需要审核）
            if (type == GCUpdateUserInfoType_Avatar) {
                // 真人认证
                if (self.userInfoModel.user.realAuth) {
                    MWToast.showMsg(@"上传成功，等待审核");
                }
                else{
                    MWToast.showMsg(@"上传成功");
                }
                // 请求用户信息
                [self requestUserInfoWithOption:MWProgressHudOptionNone];
            }
            else{
                // 请求用户信息
                [self requestUserInfoWithOption:MWProgressHudOptionAll];
            }
            
        }
    }]setUpdateUserInfoWithType:type content:content];
}

// 上传头像
-(void)requestUploadWithImage:(UIImage *)image{
    WeakSelf(self);
    [self.api uploadHeaderImage:image progress:^(float progress) {
        GCLog(@"%f",progress);
    } completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            NSString *url = [NSString stringWithFormat:@"%@",response.data];
            // 请求更新用户信息
            if (url.length) {
                [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Avatar content:url];
            }
        }
    }];
}

// 查看用户基础信息(接口内部同步本地user信息)
-(void)requestUserInfoWithOption:(MWProgressHudOption)opTion{
    [[[[self.api makeHudOption:opTion] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCUserInfoModel *model = response.data;
            self.userInfoModel = model;
            [self reloadListData];// 刷新列表
        }
    }] getUserInfo:MWCache.user.userId];
}
@end
