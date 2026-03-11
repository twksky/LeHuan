//
//  GCIMViewController.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "QX9_GCIMViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCConversationViewController_MY7.h"
#import "QX9_GCFriendViewController_MY7.h"
#import "QX9_GCChatSearchViewController_MY7.h"
#import "QX9_GCCallHistoryViewController_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCApi+Mine.h"
#import "TCYGCApi+Home.h"
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"
#import "TCYGCApi+Public.h"
#import "GCSetChatUpAlertView.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"
#import "TCYGCDatabase.h"

@interface QX9_GCIMSimpleToastView : UIView

- (instancetype)initWithName:(NSString *)name;

@property (nonatomic, strong) GCUserModel *model;

@end

@interface QX9_GCIMViewController_MY7 ()<AFPageClientDelegate>
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
///导航右侧更多按钮
@property (nonatomic, strong) UIButton *rightBtn;
//好友controller
@property (nonatomic, strong) QX9_GCFriendViewController_MY7 *friendCtl;
///头部渐变色背景
@property (nonatomic, strong) UIImageView *topBgView;
///视频推荐
//@property (nonatomic, strong) UIButton *videoRecommendBtn;
///右上角菜单
@property (nonatomic, strong) UIView *pageClientRightView;

@property (nonatomic, strong) UIButton *oneKeyAccostBtn;

@property (nonatomic, assign) NSTimeInterval tanTime;

@end

@implementation QX9_GCIMViewController_MY7

- (void)dealloc{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.pageClient.selectedIndex == 1) {
        [self.friendCtl reloadAllData];
    }
   // [self refreshVideoRecommendBtn];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    // 检查视频推荐弹窗
    [GoChat.globalService alertFateVideoRecommendIfNeeded];
    
    if ((Global_F_triggerTopNum>=1) && (MWCache.user.gender == GCGenderTypeMale)) {
        NSArray *keyarr = [Global_F_TriggerTopDic allKeys];
        NSArray *valuearr = [Global_F_TriggerTopDic allValues];
    //    Global_F_TriggerTopDic  key:uid value 次数
        NSLog(@"置顶-%@",keyarr);
        NSLog(@"置顶-%@",valuearr);
        NSString *tanuid = @"";
        BOOL tan = NO;
        for (NSNumber *nnn in valuearr) {
            tan = YES;
            if ([nnn intValue] >= Global_F_triggerTopNum) {
                NSLog(@"置顶-Global_F_TriggerTopDic%@",Global_F_TriggerTopDic);
                for (NSString *uid in keyarr) {
                    if ([[Global_F_TriggerTopDic valueForKey:uid] intValue] >= [nnn intValue]) {
                        //uid
                        NSLog(@"置顶-nnn = %d",[nnn intValue]);
                        NSLog(@"置顶-[[Global_F_TriggerTopDic valueForKey:uid] intValue] = %d",[[Global_F_TriggerTopDic valueForKey:uid] intValue]);
                        tan = YES;
                        NSLog(@"置顶-tan = YES");
                        tanuid = uid;
                        for (NSString *haveUid in Global_F_TriggerTopArr) {
                            if (haveUid == uid) {
                                tan = NO;
                                tanuid = @"";
                                NSLog(@"置顶-tan = NO");
                                break;
                            }
                        }
                        //第一个弹的uid
                        if (tan == YES) {
                            NSLog(@"置顶-tanuid = %@",tanuid);
                            [Global_F_TriggerTopArr addObject:tanuid];
                            [[NSUserDefaults standardUserDefaults] setObject:Global_F_TriggerTopArr forKey:@"Glob_toparr_Key"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                        }
                        if (tan == YES) {
                            break;
                        }
                    }else{
                        tan = NO;
                    }
                    if (tan == YES) {
                        break;
                    }
                }
                if (tan == YES) {
                    break;
                }
            }else{
                tan = NO;
            }
        }
        //
        if (Global_F_alreadyTopNum<3 && (tan && (tanuid.length>0))) {
            NSLog(@"置顶-自动");
            GCUserModel *model = [GCDatabase getUserWithId:[tanuid intValue]];
            [GCDatabase getAllConversations:^(MWResponseModel *response) {
                //weakSelf.dataArray =  [response.data mutableCopy];
                NSArray *allDatas =  [response.data mutableCopy];
                for (GCConversation *conversation in allDatas) {
                    if (conversation.user.userId == model.userId) {
                        conversation.isTop = conversation.user.intiLevel.level + 1;
                        [GCDatabase updateTopConversation:conversation postNotifcaion:YES];
                    }
                }
            }];
        }else{
            NSLog(@"置顶-准备弹框");
            //弹框
            if (tan && (tanuid.length>0)) {
                NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
                if (time - self.tanTime <= 120) {
                    NSLog(@"置顶-不弹框时间问题");
                    
                    NSLog(@"置顶-tanuid = %@",tanuid);
                    [Global_F_TriggerTopArr removeObject:tanuid];
                    [[NSUserDefaults standardUserDefaults] setObject:Global_F_TriggerTopArr forKey:@"Glob_toparr_Key"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    
                    [Global_F_TriggerTopDic setValue:@(0) forKey:tanuid];
                    
                    tan = NO;
                }
            }
            if (tan && (tanuid.length>0)) {
                NSLog(@"置顶-弹框");
                NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
                self.tanTime = time;
                
                GCUserModel *model = [GCDatabase getUserWithId:[tanuid intValue]];
                
                [self showIMSimpleToastWithName:model];
            }
        }
    }
}

- (void)setSelectIndex:(NSInteger)selectIndex {
    _selectIndex = selectIndex;
    [self.pageClient setSelectedIndex:selectIndex animated:YES];
    self.pageClientRightView.hidden = (selectIndex != 0);
}

/// 获取好友item
- (QX9_GCFriendViewController_MY7 *)getFriendVc {
    return self.friendCtl;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.view.backgroundColor = UIColor.whiteColor;
    
    [self configPageClient];
    
    self.topBgView  = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 162)];
    self.topBgView.image = [GCIMModuleService imageNamed:@"im_chat_imTop"];
    [self.view insertSubview:self.topBgView atIndex:0];
    if([MWCache.user isFemale]){
        self.oneKeyAccostBtn.hidden = NO;
    }
    
    
    // 注册通知（注销页面跳转默认选中第一个tab）
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(selectFirstTabNotifyAction) name:GCNotification_SelectMessageTabFirstTab object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(videoRecommendApplyAgree) name:GCNotification_DidReceivedVideoRecommendAgreeMsg object:nil];
    
    
}

#pragma mark - Toast

- (void)showIMSimpleToastWithName:(GCUserModel *)model {
    //一天最多弹三次，超过三次就return
    NSString *key = @"IMSimpleToast_Count_Key";
    NSString *dateKey = @"IMSimpleToast_Date_Key";
    
    // 获取当前日期字符串（格式：yyyy-MM-dd）
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd";
    NSString *today = [formatter stringFromDate:[NSDate date]];
    
    // 获取上次记录的日期
    NSString *lastDate = [[NSUserDefaults standardUserDefaults] stringForKey:dateKey];
    
    NSInteger count = 0;
    // 如果是新的一天，重置计数
    if (!lastDate || ![lastDate isEqualToString:today]) {
        count = 0;
        [[NSUserDefaults standardUserDefaults] setObject:today forKey:dateKey];
        [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:key];
        [[NSUserDefaults standardUserDefaults] synchronize];
    } else {
        // 获取今天的执行次数
        count = [[NSUserDefaults standardUserDefaults] integerForKey:key];
    }
    
    // 如果今天已经执行了3次或以上，直接返回
    if (count >= 3) {
        return;
    }
    
    // 增加执行次数并保存
    count++;
    [[NSUserDefaults standardUserDefaults] setInteger:count forKey:key];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    UIWindow *keyWindow = UIApplication.sharedApplication.keyWindow;
    if (!keyWindow) {
        keyWindow = UIApplication.sharedApplication.windows.firstObject;
    }
    if (!keyWindow) return;
    
    QX9_GCIMSimpleToastView *toastView = [[QX9_GCIMSimpleToastView alloc] initWithName:model.nickname];
    toastView.model = model;
    [keyWindow addSubview:toastView];
    [toastView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(keyWindow);
    }];
}

///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.clearColor;
    configuration.insets = UIEdgeInsetsMake(0, 10, 0, 90);
    configuration.itemSpace = 20;
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    self.pageClient.backgroundColor = [UIColor clearColor];
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
    tableView.scrollEnabled = NO;
    tableView.allowsSelection = NO;
    tableView.backgroundColor = [UIColor clearColor];
    [self.pageClient reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UICollectionView *collectionView = [self.pageClient performSelector:@selector(collectionView)];
        collectionView.allowsSelection = NO;;
    });

}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return 3;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    
    switch (index) {
        case 0: {
            item.childViewController = QX9_GCConversationViewController_MY7.new;
            item.content = @"消息";
        }
            break;
        case 1: {
            self.friendCtl = QX9_GCFriendViewController_MY7.new;
            item.childViewController = self.friendCtl;
            item.content = @"好友";
        }
            break;
        case 2: {
            item.childViewController = QX9_GCCallHistoryViewController_MY7.new;
            item.content = @"通话";
        }
            break;
        default: {
            
        }
            break;
    }
    return item;
}

- (UIView *)rightViewForSegmentInPageClient:(AFPageClient *)pageClient {

    return self.pageClientRightView;
}

- (void)pageClient:(AFPageClient *)pageClient didScrollHorizontal:(UIScrollView *)scrollView {
    float offsetX = scrollView.contentOffset.x;
    self.rightBtn.enabled = offsetX == 0;//一滑动就不能点击
//    self.videoRecommendBtn.enabled = offsetX == 0;

}

int notrackfirsttime = 0;
/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    self.pageClientRightView.hidden = (index != 0);//除了消息page，其他都隐藏
    if (index == 1) {
        [self.friendCtl reloadAllData];
    }
    if (notrackfirsttime != 0) {
    }
    notrackfirsttime ++;
    [MWAudioPlayer stop];
}

//- (AFPageItemBadge *)pageClient:(AFPageClient *)pageClient badgeForItemAtIndex:(NSInteger)index {
//
//    AFPageItemBadge *badgeItem = [AFPageItemBadge new];
//    badgeItem.backgroundColor = [UIColor colorWithHexString:@"FF56A7"];
//    badgeItem.content = AFPageItemBadgeRedDot;
//    badgeItem.offset = CGPointMake(-2, 10);
//    return badgeItem;
//}

#pragma mark - lazy

- (UIButton *)rightBtn {
    if (!_rightBtn) {
        _rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _rightBtn.frame = CGRectMake(108, 0, 32, 44);
        [_rightBtn setImage:[GCModuleService imageNamed:@"icon_more_black_22"] forState:UIControlStateNormal];
        [_rightBtn addTarget:self action:@selector(more:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rightBtn;
}

//- (UIButton *)videoRecommendBtn {
//    if (!_videoRecommendBtn) {
//        _videoRecommendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//        _videoRecommendBtn.frame = CGRectMake(0, 11, 103, 22);
//        _videoRecommendBtn.backgroundColor = [UIColor clearColor];
//        _videoRecommendBtn.titleLabel.font = GCFont_Regular(11);
//            _videoRecommendBtn.layer.masksToBounds = YES;
//        _videoRecommendBtn.layer.cornerRadius = 11.f;
//        _videoRecommendBtn.hidden = (MWCache.user.gender == GCGenderTypeFemale) ? NO : YES;
//        
//        _videoRecommendBtn.layer.borderColor = [UIColor colorWithHexString:@"#3871FF"].CGColor;
//        _videoRecommendBtn.layer.borderWidth = 1.0f;
//       
//        [_videoRecommendBtn setImage:[GCModuleService imageNamed:@"icon_arrow_down_14"] forState:UIControlStateNormal];
//        [_videoRecommendBtn setTitle:@"已开启视频推荐" forState:UIControlStateNormal];
//        [_videoRecommendBtn setTitleColor:[UIColor colorWithHexString:@"#3871FF"] forState:UIControlStateNormal];
//        [_videoRecommendBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:0];
//        [_videoRecommendBtn addTarget:self action:@selector(videoRecommendAction) forControlEvents:UIControlEventTouchUpInside];
//    }
//    return _videoRecommendBtn;
//}

- (UIView *)pageClientRightView {
    if (!_pageClientRightView) {
        _pageClientRightView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 155, 44)];
        [_pageClientRightView addSubview:self.rightBtn];
        if (MWCache.user.gender == GCGenderTypeFemale) {
//            [_pageClientRightView addSubview:self.videoRecommendBtn];
           // [self getVideoRecommendSetting];
        }
//        if (MWCache.user.ut == GCUserTypeMember || MWCache.user.ut == GCUserTypeLeader) {
//            [_pageClientRightView addSubview:self.videoRecommendBtn];
//           // [self getVideoRecommendSetting];
//        }
    }
    return _pageClientRightView;
}

#pragma mark - more action
//更多
- (void)more:(UIButton *)sender {
    WeakSelf(self);
    [MWAlerter alertSheetTitle:@"更多" items:@[@"新消息通知",@"搜索消息",@"删除全部消息",@"清除全部未读"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        switch (index) {
            case 0:
                [weakself goNewMsgSetting];
                break;
            case 1:
                [weakself searchMessage];
                break;
            case 2:
                [weakself delAllConversateion];
                break;
            case 3:
                [weakself clearAllConversateionBadge];
                break;
                
            default:
                break;
        }
    }];
}

///// 视频推荐开关按钮
//- (void)videoRecommendAction {
//    [MWAlerter alertSheetTitle:@"视频推荐" items:@[@"开启",@"关闭"] itemAction:^(MWAlerter *alerter, NSInteger index) {
//        BOOL isOpen = index == 0;
//        if (MWCache.userSetting.common.videoRecommend == isOpen) {
//            return;
//        }
//        [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
//            if (response.isSuccess) {
//                NSString *title = isOpen ? @"已开启视频推荐" : @"已关闭视频推荐";
//                [self.videoRecommendBtn setTitle:title forState:UIControlStateNormal];
//                MWToast.show(title);
//            }
//        }] setCommontWithType:GCSettingCommonTypeVideoRecommend value:isOpen];
//    }];
//}

- (void)goNewMsgSetting {
   [self.navigationController pushViewController:[GCMineModuleService getNewMsgSettingViewController] animated:YES];
}

//- (void)getVideoRecommendSetting {
//    /// 获取当前设置
//    WeakSelf(self);
//    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
//        if (response.isSuccess) {
//            GCSettingModel * setting = response.data;
//            NSString *title = setting.common.videoRecommend ? @"已开启视频推荐" : @"已关闭视频推荐";
//            [weakself.videoRecommendBtn setTitle:title forState:UIControlStateNormal];
//        }
//    }] getUserSetting];
//    /// 获取是否已经在推荐池了
//    [[[[self.api makeDataClass:GCRecommendApplyModel.class] makeSuccessHandler:^(MWResponseModel *response) {
//        GCRecommendApplyModel *model = response.data;
//        weakself.videoRecommendBtn.hidden = model.passVideo.url.length == 0;
//    }] makeFailureHandler:^(MWResponseModel *response) {
//
//    }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:MWCache.videoRecommendApplyInfo.isUpdateSuccess];
//}

///搜索消息
- (void)searchMessage {
        [self.navigationController pushViewController:QX9_GCChatSearchViewController_MY7.new animated:YES];
}

///删除全部消息
- (void)delAllConversateion {
    [MWAlerter alertTitle:@"确定删除全部消息吗？" msg:@"删除后数据无法恢复，请谨慎操作" leftTitle:@"再考虑下" leftAction:nil rightTitle:@"确认删除" rightAction:^(MWAlerter *alerter) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DeleteAllConversation object:nil];
    } hideWhenTouchOutside:YES];
}

///清除全部未读
- (void)clearAllConversateionBadge {
    [MWAlerter alertTitle:@"确定清除全部未读吗？" msg:@"消息气泡会清除，但消息不会丢失" leftTitle:@"再考虑下" leftAction:nil rightTitle:@"清除未读" rightAction:^(MWAlerter *alerter) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DeleteAllConversationBadge object:nil];
    } hideWhenTouchOutside:YES];

}

/// 刷新视频推荐开关状态
//- (void)refreshVideoRecommendBtn {
//    if ((MWCache.user.ut == GCUserTypeMember || MWCache.user.ut == GCUserTypeLeader) &&
//        MWCache.videoRecommendApplyInfo.passVideo.url.length) {
//        self.videoRecommendBtn.hidden = NO;
//        NSString *title = MWCache.userSetting.common.videoRecommend ? @"已开启视频推荐" : @"已关闭视频推荐";
//        [self.videoRecommendBtn setTitle:title forState:UIControlStateNormal];
//    }
//}

// 通知
-(void)selectFirstTabNotifyAction{
    [self.pageClient setSelectedIndex:0 animated:NO];
}

/// 视频推荐审核通过
- (void)videoRecommendApplyAgree {
   // [self refreshVideoRecommendBtn];
}


#pragma mark 设置视频推荐开关
//- (void)refreshVideoRecommendBtn

- (void)setVideoRecommendOp:(BOOL)open
{
    NSString *msg = open ? @"开启视频推荐" :  @"关闭视频推荐";
    
    GCLog(@"==========setVideoRecommendOp : %@ =============",msg);
    [[self.api makeDidSuccessHandler:^(MWResponseModel *response) {
        
    }] setFateRecommendSwitch:open];
    
    
}

- (void)oneKeyActions
{
   // WeakSelf(self);
    
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_Chat_Up_Click];
    [[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            MWToast.showMsg(@"发送成功");
            // 通知刷新首页数据
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RefreshHomeData object:nil];
            return;
        }
        
        if(response.code == 1301){
            // 前往设置搭讪语
            [GCSetChatUpAlertView showAlertView];
            return;
        }
        
        MWToast.showMsg(response.msg);
        
    }]requestOneKeyAccostInIM];
    
}

#pragma mark - getter

- (UIButton *)oneKeyAccostBtn
{
    if(!_oneKeyAccostBtn){
        _oneKeyAccostBtn = UIButton.new;
        [_oneKeyAccostBtn setImage:[GCIMModuleService imageNamed:@"im_onekey_float_bg"] forState:UIControlStateNormal];
        [_oneKeyAccostBtn addTarget:self action:@selector(oneKeyActions) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_oneKeyAccostBtn];
        [_oneKeyAccostBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.view.mas_right);
            make.bottom.equalTo(self.view.mas_bottom).offset(-30);
        }];
    }
    return _oneKeyAccostBtn;
}

#pragma mark - public

- (NSInteger)currentIndex
{
    return self.pageClient.selectedIndex;
}


@end


#pragma mark - 简单Toast视图

@interface QX9_GCIMSimpleToastView ()

@property (nonatomic, strong) UIView *overlayView;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *contentLabel;
@property (nonatomic, strong) UIButton *cancelButton;
@property (nonatomic, strong) UIButton *confirmButton;

@end

@implementation QX9_GCIMSimpleToastView

- (instancetype)initWithName:(NSString *)name {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        [self setupSubviewsWithName:name];
    }
    return self;
}

- (void)setupSubviewsWithName:(NSString *)name {
    self.backgroundColor = [UIColor clearColor];
    
    // 半透明背景
    self.overlayView = [[UIView alloc] init];
    self.overlayView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self addSubview:self.overlayView];
    [self.overlayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismiss)];
    [self.overlayView addGestureRecognizer:tap];
    
    // 卡片
    self.cardView = [[UIView alloc] init];
    self.cardView.backgroundColor = UIColor.whiteColor;
    self.cardView.layer.cornerRadius = 12.0;
    self.cardView.clipsToBounds = YES;
    [self addSubview:self.cardView];
    [self.cardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.centerY.equalTo(self);
        make.width.mas_equalTo(246);
        make.height.mas_equalTo(190);
    }];
    
    // 标题
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.textColor = [UIColor colorWithHexString:@"#242933"];
    self.titleLabel.font = GCFont_Medium(16);
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.text = @"消息置顶提示";
    [self.cardView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(18);
        make.left.equalTo(self.cardView).offset(16);
        make.right.equalTo(self.cardView).offset(-16);
    }];
    
    // 内容
    self.contentLabel = [[UILabel alloc] init];
    self.contentLabel.textColor = [UIColor colorWithHexString:@"#999999"];
    self.contentLabel.font = GCFont_Regular(14);
    self.contentLabel.numberOfLines = 0;
    self.contentLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.contentLabel];
    [self.contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.cardView).offset(20);
        make.right.equalTo(self.cardView).offset(-20);
    }];
    
    NSString *content = [NSString stringWithFormat:@"检测到您与%@用户高频互动，是否为您消息置顶沟通？[长按列表用户可取消置顶]", name ?: @""];
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content attributes:@{
        NSFontAttributeName : GCFont_Regular(14),
        NSForegroundColorAttributeName : [UIColor colorWithHexString:@"#999999"]
    }];
    if (name.length > 0) {
        NSRange nameRange = [content rangeOfString:name];
        if (nameRange.location != NSNotFound) {
            [attr addAttribute:NSForegroundColorAttributeName
                         value:[UIColor colorWithHexString:@"#F53A67"]
                         range:nameRange];
        }
    }
    self.contentLabel.attributedText = attr;
    
    // 按钮
    self.cancelButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.cancelButton setTitle:@"取消" forState:UIControlStateNormal];
    [self.cancelButton setTitleColor:[UIColor colorWithHexString:@"#999999"] forState:UIControlStateNormal];
    self.cancelButton.titleLabel.font = GCFont_Regular(14);
    self.cancelButton.backgroundColor = [UIColor colorWithHexString:@"#F5F5F5"];
    self.cancelButton.layer.cornerRadius = 20;
    [self.cancelButton addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.cancelButton];
    
    self.confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.confirmButton setTitle:@"确定" forState:UIControlStateNormal];
    [self.confirmButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.confirmButton.titleLabel.font = GCFont_Regular(14);
    self.confirmButton.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
    self.confirmButton.layer.cornerRadius = 20;
    [self.confirmButton addTarget:self action:@selector(okTop) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.confirmButton];
    
    CGFloat buttonHeight = 40.0;
    CGFloat buttonBottom = 20.0;
    CGFloat buttonSpacing = 12.0;
    
    [self.cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.cardView).offset(20);
        make.bottom.equalTo(self.cardView).offset(-buttonBottom);
        make.height.mas_equalTo(buttonHeight);
    }];
    
    [self.confirmButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.cardView).offset(-20);
        make.bottom.equalTo(self.cardView).offset(-buttonBottom);
        make.height.mas_equalTo(buttonHeight);
        make.width.equalTo(self.cancelButton);
        make.left.equalTo(self.cancelButton.mas_right).offset(buttonSpacing);
    }];
}

- (void)dismiss {
    [self removeFromSuperview];
}

- (void)okTop {
    [self removeFromSuperview];
    [GCDatabase getAllConversations:^(MWResponseModel *response) {
        //weakSelf.dataArray =  [response.data mutableCopy];
        NSArray *allDatas =  [response.data mutableCopy];
        for (GCConversation *conversation in allDatas) {
            if (conversation.user.userId == self.model.userId) {
                conversation.isTop = conversation.user.intiLevel.level + 1;
                [GCDatabase updateTopConversation:conversation postNotifcaion:YES];
            }
        }
        
    }];
}

@end
