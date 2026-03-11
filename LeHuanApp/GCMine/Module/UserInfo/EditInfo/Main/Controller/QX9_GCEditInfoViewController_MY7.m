//
//  GCEditInfoViewController.m
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCEditInfoViewController_MY7.h"
#import "GCPublic.h"


#import "QX9_GCEditInfoDataTool_MY7.h"
#import "QX9_GCEditInfoCellFactory_MY7.h"
#import "QX9_GCSignatureEditViewController_MY7.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "QX9_GCNicknameEditViewController_MY7.h"

#import "QX9_GCVoiceSignatureViewController_MY7.h"

#import "QX9_GCSchoolEditViewController_MY7.h"
#import "QX9_GCEditInfoHeaderView_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

@interface QX9_GCEditInfoViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,TZImagePickerControllerDelegate>
/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSMutableArray *> * dataArr;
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
    [self fmakeTfunc:@"我的资料"];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(leftClicked:)];

    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = GCColor_Background;
    
    
//    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 17 + SafeArea_H, 0);
}


#pragma mark-  lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (void)showSecondAlert
{
   
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
   // return 2;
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
                [Global_lh_Current_VC.view showmsg:(@"头像审核中，暂无法上传")];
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
                [Global_lh_Current_VC.view showmsg:(@"语音签名审核中，暂无法录制")];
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
            TAUserModel *userModel = self.userInfoModel.user;
            if (!userModel.realAuth) {
                
                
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
            TAUserModel *userModel = self.userInfoModel.user;
            if (!userModel.realAuth) {
                
            }
            else{
                if (self.userInfoModel.introStatus == GCEditIntroduceStatusTypeReview) {
                    [Global_lh_Current_VC.view showmsg:(@"自我介绍审核中，暂无法编辑")];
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

        }
            break;
            // 生日（XXXXXXX可以修改）
        case GCEditInfoItemTypeBirthday:
        {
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
        footerView.backgroundColor = GCColor_Background;
    }
    else{
        footerView.backgroundColor = GCColor_Background;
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
    
}

#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    WeakSelf(self);
    if (![QX9_GCEditInfoDataTool_MY7 isAllFinishInfoWithUserInfoModel:self.userInfoModel]) {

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
    
    
    [QX9_GCEditInfoHeaderView_MY7 showAlertWithHandler:^{
        StrongSelf(self);
         LHLog(@"上传");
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
}
// 展示情感状态
-(void)showEmotionView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getEmotionDataWithUser:self.userInfoModel.user];
   
}
// 展示学历
-(void)showEducationView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getEducationDataWithUser:self.userInfoModel.user];
    
}
// 展示年收入
-(void)showIncomeView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getIncomeDataWithUser:self.userInfoModel.user];
   
}
// 展示体重
-(void)showWeightView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getWeightDataWithUser:self.userInfoModel.user];
    
}
// 展示住房情况
-(void)showHousingView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getHousingDataWithUser:self.userInfoModel.user];
    
}
// 展示购房情况
-(void)showBuyHouseView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getBuyHouseDataWithUser:self.userInfoModel.user];
    
}
// 展示购车情况
-(void)showBuyCarView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getBuyCardDataWithUser:self.userInfoModel.user];
    
}
// 职业弹窗view
-(void)showProfessionView{
    WeakSelf(self);
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoDataTool_MY7 getProfessionDataWithUser:self.userInfoModel.user];
    
}
// 展示家乡选择器view
-(void)showHometownView{
    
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
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            // 修改用户头像（需要审核）
            if (type == GCUpdateUserInfoType_Avatar) {
                // 真人认证
                if (self.userInfoModel.user.realAuth) {
                    [Global_lh_Current_VC.view showmsg:(@"上传成功，等待审核")];
                }
                else{
                    [Global_lh_Current_VC.view showmsg:(@"上传成功")];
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
        LHLog(@"%f",progress);
    } completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            NSString *url = [NSString stringWithFormat:@"%@",response.responseObject];
            // 请求更新用户信息
            if (url.length) {
                [self requestUpdateUserInfoWithType:GCUpdateUserInfoType_Avatar content:url];
            }
        }
    }];
}

// 查看用户基础信息(接口内部同步本地user信息)
-(void)requestUserInfoWithOption:(MWProgressHudOption)opTion{
    [[[self.api makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCUserInfoModel *model = [GCUserInfoModel yy_modelWithJSON:response.responseObject];
            self.userInfoModel = model;
            [self reloadListData];// 刷新列表
        }
    }] getUserInfo:MWCache.user.userId];
}
@end
