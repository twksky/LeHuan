//
//  GCTaskViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCTaskViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>

#import "GYRollingNoticeView.h"
#import "QX9_GCTaskNotiCell_MY7.h"

#import "QX9_GCTaskListModel_MY7.h"
#import "QX9_GCTaskCell_MY7.h"

#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import "QX9_GCEditInfoViewController_MY7.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"

#import "QX9_GCPhoneAuthViewController_MY7.h"
#import "QX9_GCNameAuthViewController_MY7.h"

#import "MWAlerter+Mine.h"
#import "QX9_GCSignInTaskListModel_MY7.h"

#import <GCPublic/QX9_GCBannerView_MY7.h>

#import "TCYGCUserInfoModel.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "QX9_GCRoamSettingViewController_MY7.h"

@interface QX9_GCTaskViewController_MY7 ()<GYRollingNoticeViewDataSource,GYRollingNoticeViewDelegate, UITableViewDelegate, UITableViewDataSource>

/// 数据源
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

//列表
@property (nonatomic, strong) UITableView * tableView;

/// 滚动lab 任务
@property (nonatomic, strong) GYRollingNoticeView * scrLab;
/// 滚动视图数据
@property (nonatomic, strong) NSArray * scrLabArr;

/// 运营位
@property (nonatomic, strong) QX9_GCBannerView_MY7 * adV;


@end

@implementation QX9_GCTaskViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self setupData];
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- Data

/// 设置数据
- (void)setupData {

    self.title = @"任务中心";
  
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCTaskListModel_MY7 class] ] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCTaskListModel_MY7 * model = response.data;
            [self.dataArr removeAllObjects];
            if (model.newbie.count) {
                //新手任务隐藏已完成的
                NSPredicate * pre = [NSPredicate predicateWithFormat:@"finished=NO"];
                NSArray * undoNewbieTask = [model.newbie filteredArrayUsingPredicate:pre];
                
                if(undoNewbieTask.count > 0){
                    [self.dataArr addObject:undoNewbieTask];
                }
            }
            if (model.daily.count) {
                [self.dataArr addObject:model.daily];
            }
            [self.tableView reloadData];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getTaskList];
    
    //获取banner
    [[[self.api  makeDataClass:[GCBannerListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.adV.model =  response.data;
        }
        if (!self.adV.model.banners.count) {
            self.tableView.tableHeaderView = nil;
        }
    }] getBannerListWithType:GCBannerType_task];
    
}


#pragma mark- initUI
//ui设置
- (void)setupView {

    self.view.backgroundColor = GCColor_Background;
    [self.view addSubview:self.tableView];
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    WeakSelf(self);
   
    
    self.tableView.tableHeaderView = ({
        StrongSelf(self);
        UIView * headerV = [UIView new];
//        [headerV addSubview:self.scrLab];
//        [self.scrLab mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.offset(16);
//            make.right.offset(-16);
//            make.top.offset(8);
//            make.height.mas_equalTo(28);
//        }];
        
        [headerV addSubview:self.adV];
        self.adV.layer.cornerRadius = 5;
        self.adV.clipsToBounds = YES;
        [self.adV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(0);
            make.right.offset(-0);
            make.height.mas_equalTo(GCScaleFloat(61));
//            make.top.equalTo(self.scrLab.mas_bottom).offset(16);
            make.top.offset(8);
            make.bottom.offset(-16);
        }];
        
        CGFloat height = [headerV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
        CGFloat width = Screen_W;
        CGRect frame = headerV.frame;
        frame.size.height = height;
        frame.size.width = width;
        headerV.frame = frame;
        
        headerV;
    });
    
    
//    self.scrLabArr = @[@"333",@"444"];
//    [self.scrLab reloadDataAndStartRoll];
    
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).title(@"暂时没有任务哦~").titleColor(GCColorFromString(@"#DBDBDD")).font(GCFont_Regular(14));
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCTaskCell";
    
    QX9_GCTaskCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        
        cell = [[QX9_GCTaskCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    [cell setCellData:self.dataArr[indexPath.section][indexPath.row]];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if ((self.dataArr[indexPath.section].count - 1) == indexPath.row) {
            [cell setCornerCellIsCorner:YES];
        }
        else{
            [cell setCornerCellIsCorner:NO];
        }
    });
    
    WeakSelf(self);
    //去完成任务
    [cell setGoCompleteTaskBlk:^(GCTaskIDType type,QX9_GCTaskItemModel_MY7 * taskItem) {
        StrongSelf(self);
        
        //完成不跳转
        if (taskItem.finished) {
            return;
        }
        
        //金币->积分兑换 1 : 0.8
        NSNumber * point = (MWCache.user.gender == GCGenderTypeMale)?[NSNumber numberWithFloat:taskItem.coin/100.0*0.8]:[NSNumber numberWithFloat:taskItem.point/100.0];
        
        
        switch (type) {
#pragma mark- 女的任务
            case GCTaskIDType_female_follow:  // 关注
            {
                [self goHomeVC];
            }
                break;
            case GCTaskIDType_female_greet:   // 点赞
            {
                [self goHomeVC];
            }
                break;
            case GCTaskIDType_female_squareAc:   // 广场互动
            {
                [self goChatSquareVC];
            }
                break;
            case GCTaskIDType_female_momentAc:  // 动态评论
            {
                [self goMomentHomeVC];
            }
                break;
            case GCTaskIDType_female_joinFm:  // 加入家族
            {
                [self showRecommendFamilyAlert];
            }
                break;
            case GCTaskIDType_female_avatar:  // 上传头像
            {
                [self goEditInfoVC];
            }
                break;
            case GCTaskIDType_female_completePhoto:  // 完善相册
            {
                [self goMyAlbumVC];
            }
                break;
                
            case GCTaskIDType_female_completeInfo:  // 完善资料
            {
                [self goEditInfoVC];
            }
                break;
            case GCTaskIDType_female_voiceSign:  // 语音签名
            {
                [self goVoiceSignatureVC];
            }
                break;
            case GCTaskIDType_female_face: // 真人认证
            {
                [self goAuthRealVC];
            }
                break;
            case GCTaskIDType_female_introduce:  // 完善介绍
            {
                [self goIntroductionVC];
            }
                break;
                
            case GCTaskIDType_female_dailySignUp:  // 每日签到
            {
                [self showSignInAlert];
            }
                break;
                
            case GCTaskIDType_female_dailyPubAc:  // 每日发布动态奖励
            {
                [self goMyMomentVC];
            }
                break;
                
            case GCTaskIDType_female_dailyVoiceMatch:  // 每日语音速配
            {
                [self goHomeAndVoiceMath];
            }
                break;
                
            case GCTaskIDType_female_dailyVideoMatch: // 每日视频速配
            {
                [self goVideoMathVC];
            }
                break;
              
#pragma mark- 男的任务
            case GCTaskIDType_male_follow:  // 关注
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_greet: // 点赞
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_squareAc:   // 广场互动
            {
                [self goChatSquareVC];
            }
                break;
                
            case GCTaskIDType_male_momentAc: // 动态评论
            {
                [self goMomentHomeVC];
            }
                break;
                
            case GCTaskIDType_male_joinFm:  // 加入家族
            {
                [self showRecommendFamilyAlert];
            }
                break;
                
            case GCTaskIDType_male_avatar: // 上传头像
            {
                [self goEditInfoVC];
            }
                break;
            case GCTaskIDType_male_completePhoto: // 完善相册
            {
                [self goMyAlbumVC];
            }
                break;
                
            case GCTaskIDType_male_completeInfo: // 完善资料
            {
                [self goEditInfoVC];
            }
                break;
                
            case GCTaskIDType_male_voiceSign: // 录语音签名
            {
                [self goVoiceSignatureVC];
            }
                break;
                
            case GCTaskIDType_male_face: // 真人认证
            {
                [self goAuthRealVC];
            }
                break;
                
            case GCTaskIDType_male_voiceMatch: // 语音速配
            {
                [self goHomeAndVoiceMath];
            }
                break;
                
            case GCTaskIDType_male_videoMatch: // 视频速配
            {
                [self goVideoMathVC];
            }
                break;
                
            case GCTaskIDType_male_guardFemale: // 守护女生
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_completeIntroduce: // 完善自我介绍
            {
                [self goIntroductionVC];
            }
                break;
                
            case GCTaskIDType_male_daily_signUp: // 每日签到
            {
                [self showSignInAlert];
            }
                break;
                
            case GCTaskIDType_male_daily_pubAc: // 每日发布动态奖励
            {
                [self goMyMomentVC];
            }
                break;
                
            case GCTaskIDType_male_daily_accosted: // 每日搭讪美女
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_daily_singleChat:  // 每日私信聊天
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_daily_voice: // 每日语音通话
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_male_daily_video: // 每日视频通话
            {
                [self goHomeVC];
            }
                break;
                
            case GCTaskIDType_female_nameAuth: // 实名认证
            {
                [self goNameAuthVC];
            }
                break;
                
            case GCTaskIDType_female_phoneAuth: // 手机号认证
            {
                [self goPhoneAuthVC];
            }
                break;
                
            case GCTaskIDType_male_nameAuth: // 实名认证
            {
                [self goNameAuthVC];
            }
                break;
                
            case GCTaskIDType_male_phoneAuth: // 手机号认证
            {
                [self goPhoneAuthVC];
            }
                break;
              
                // 位置跳转
            case GCTaskIDType_male_female_location:{
                [self goToLoaction];
            }
                break;
                
            default:
                break;
        }
        
        
    }];
    

    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    if(self.dataArr.count == 0) return UIView.new;
    
    UIView * headView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.width, 44)];
    UIView * cornerRadioView = headView;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(8, 8)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    
    UIImageView * bgIconV = [UIImageView new];
    bgIconV.image = [GCMineModuleService imageNamed:@"taskSecBg"];
    [headView addSubview:bgIconV];
    [bgIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(14);
        make.bottom.offset(-10);
    }];
    
    UILabel * desLab = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, Screen_W - 20, 25)];
    
    
    QX9_GCTaskItemModel_MY7 * item = [self.dataArr[section] firstObject];
    desLab.text = item.t == GCTaskTypeNewbie?@"新手任务":@"每日任务";
    desLab.textColor = GCColor_Text1;
    desLab.font = GCFont_Semibold(16);
    [headView addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.bottom.offset(-10);
    }];
    
    headView.backgroundColor = [UIColor whiteColor];
    return headView;
    
    
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    
    if(self.dataArr.count == 0) return 0.01;
    
    return 44;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [UIView new];
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 16;
}



#pragma mark- GYRollingNoticeViewDataSource
- (NSInteger)numberOfRowsForRollingNoticeView:(GYRollingNoticeView *)rollingView
{
    return self.scrLabArr.count;
}
- (__kindof GYNoticeViewCell *)rollingNoticeView:(GYRollingNoticeView *)rollingView cellAtIndex:(NSUInteger)index
{
    
    QX9_GCTaskNotiCell_MY7 *cell = [rollingView dequeueReusableCellWithIdentifier:@"GCTaskNotiCell"];
    cell.content = self.scrLabArr[index];
    return cell;
}
#pragma mark- GYRollingNoticeViewDelegate
- (void)didClickRollingNoticeView:(GYRollingNoticeView *)rollingView forIndex:(NSUInteger)index
{
    //    NSLog(@"点击的index: %lu", (unsigned long)index);
}


#pragma mark- 页面跳转

/// 首页
- (void)goHomeVC {

    UIViewController * tabItemVc = [self.navigationController.viewControllers firstObject];
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeHome;
    [self.navigationController popToRootViewControllerAnimated:NO];
  
}

/// 语音速配
- (void)goHomeAndVoiceMath {
//    UIViewController * tabItemVc = [self.navigationController.viewControllers firstObject];
//    [tabItemVc.tabBarController.tabBar setHidden:NO];
//    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeHome;
    [GCRtcModuleService startAudioMatch];
}

/// 去聊天广场首页
- (void)goChatSquareVC {
    
    UIViewController * tabItemVc = [self.navigationController.viewControllers firstObject];
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeChat;

    [self.navigationController popToRootViewControllerAnimated:NO];
    
    GCNavigationController * chatTabItemNav =(GCNavigationController *)[tabItemVc.tabBarController selectedViewController];
    UIViewController * chatTabItemVc = [chatTabItemNav.viewControllers firstObject];
    
    UIViewController * chatSquareVc = [GCIMModuleService getChatSquareViewController];
    [chatTabItemVc.navigationController pushViewController:chatSquareVc animated:YES];
}

/// 动态首页
- (void)goMomentHomeVC {
    UIViewController * tabItemVc = [self.navigationController.viewControllers firstObject];
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeMoment;
    [self.navigationController popToRootViewControllerAnimated:NO];
    
}

/// 我的动态首页
- (void)goMyMomentVC {
    
    UIViewController * commentVc =  [GCMomentModuleService getUserMomentListWithUserInfo:MWCache.user];
    [self.navigationController pushViewController:commentVc animated:YES];
    
}

/// 到我的相册界面
- (void)goMyAlbumVC {
    QX9_GCUserInfoAblumViewController_MY7 * vc = [[QX9_GCUserInfoAblumViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}


/// 真人认证
- (void)goAuthRealVC {
    QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 实名认证
- (void)goNameAuthVC {
   
    [GCMineModuleService idAuthPush];
   
}
/// 手机认证
- (void)goPhoneAuthVC {
    QX9_GCPhoneAuthViewController_MY7 * vc = [[QX9_GCPhoneAuthViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 语音认证界面
- (void)goVoiceSignatureVC {
    [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
       
        if (!isReview) {
            //语音
            QX9_GCVoiceSignatureViewController_MY7 * vc = [[QX9_GCVoiceSignatureViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
        
    }];
    
}

/// 编辑信息
- (void)goEditInfoVC {
    QX9_GCEditInfoViewController_MY7 * vc = [[QX9_GCEditInfoViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 自我介绍页面
- (void)goIntroductionVC {
    
    if (MWCache.user.realAuth) {
        
        
        [[[[self.api makeHudOption:MWProgressHudOptionNone] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                GCUserInfoModel *model = response.data;
            
                if (model.introStatus == GCEditIntroduceStatusTypeReview) {
                    MWToast.showMsg(@"自我介绍审核中，暂无法编辑");
                } else {
                    
                    QX9_GCIntroduceEditViewController_MY7 * vc = [[QX9_GCIntroduceEditViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                }
                
            }
        }] getUserInfo:MWCache.user.userId];
       
        
    } else {

        NSString *msg = [NSString stringWithFormat:@"%@提倡真实社交，自我介绍需完成真人认证后才可填写哦~",kAppName];
        
        [MWAlerter alertCommonTitle:@"温馨提示" msg:msg leftTitle:@"取消" leftAction:^{
            GCLog(@"取消");
        } rightTitle:@"确认" rightAction:^{
            GCLog(@"确认");
            [self goAuthRealVC];
        } hideWhenTouchOutside:YES];
    }
  
}



- (void)goToLoaction
{
    QX9_GCRoamSettingViewController_MY7 *vc = QX9_GCRoamSettingViewController_MY7.new;
    [self.navigationController pushViewController:vc animated:YES];
}

/// 视频速配
- (void)goVideoMathVC {
    [GCRtcModuleService startVideoMatch];
}

/// 加入家族推荐弹窗
- (void)showRecommendFamilyAlert {

    [GCIMModuleService alertFamilyRecommendNoDataBlk:^{
        
        MWToast.showMsg(@"暂无推荐的家族，去广场或家族列表逛逛吧");
        
    } title:@"家族推荐" des:@"有家族不孤单，一键申请加入吧~"];
    
}

/// 签到alert
- (void)showSignInAlert {

    [GCMineModuleService showSignInAlertIsAuto:NO isShowHud:YES successBlk:^{
        [self setupData];
    }];

}

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (GYRollingNoticeView *)scrLab {
    if (!_scrLab) {
        _scrLab = [[GYRollingNoticeView alloc] init];
        _scrLab.backgroundColor = [UIColor whiteColor];
        _scrLab.dataSource = self;
        _scrLab.delegate = self;
        _scrLab.stayInterval = 2;
        _scrLab.animationInterval = 1;
        [_scrLab registerClass:[QX9_GCTaskNotiCell_MY7 class] forCellReuseIdentifier:@"GCTaskNotiCell"];
        _scrLab.layer.cornerRadius = 5;
        _scrLab.clipsToBounds = YES;
    }
    return _scrLab;
}

- (NSArray *)scrLabArr {
    if (!_scrLabArr) {
        _scrLabArr = [[NSArray alloc] init];
    }
    return _scrLabArr;
}



- (QX9_GCBannerView_MY7 *)adV {
    if (!_adV) {
        _adV = [QX9_GCBannerView_MY7 new];
    }
    return _adV;
   
}

- (UITableView *)tableView {
    if (!_tableView) {
        
        _tableView = [[UITableView alloc] initWithFrame:self.view.frame style:UITableViewStyleGrouped];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        [self setExtraCellLineHidden:_tableView];
        
        _tableView.estimatedRowHeight = 60;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        _tableView.showsVerticalScrollIndicator = NO;
    }
    return _tableView;
}

@end
