//
//  GCChatViewController.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "QX9_GCChatViewController_MY7.h"
#import "GCChatPresenter+Message.h"
#import "GCChatPresenter+User.h"
#import "GCChatPresenter+Cell.h"
#import "GCChatPresenter+AirDrop.h"
#import "GCChatPresenter+Activity.h"
#import "QX9_GCHomeViewController_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "QX9_GCMomentViewController_MY7.h"
#import "QX9_GCIMViewController_MY7.h"
#import "QX9_GCMomentDetailViewController_MY7.h"
#import "QX9_GCOtherUserInfoViewController_MY7.h"
#import "TCYGCGiftModel.h"
#import "GCShitiGiftPiaoPingView.h"
#import "GCShitiGiftReceiveTostViewQueueManager.h"
#import "GCShitiGiftReceiveTostView.h"
#import "GCShitiGiftView.h"

@interface QX9_GCChatViewController_MY7 ()

/** presenter */
@property (nonatomic, strong) GCChatPresenter  *presenter;

@end

@implementation QX9_GCChatViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.removeOtherSameControllers = YES;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionaEdge;
    self.hidesNavigationBar = YES;
    self.statusBarStyle = MWStatusBarStyleLightContent;
    
    // 配置presenter
    [self configPresenter];
    
    // 配置UI
    [self configSubViews];
    
    // 加载数据
    [self requestData];
    
    // 收到线上消息的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedMessage:) name:GCNotification_DidReceivedChatMessage object:nil];
    // 收到飘屏消息的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedGlobalNoticeMsg:) name:GCNotification_DidReceivedGlobalNoticeMsg object:nil];
    // 拉完离线消息的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(finishedFetchOffline:) name:GCNotification_FinishedFetchOfflineConversationMsgs object:nil];
    // 收到某条消息变化
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedMessageChange:) name:GCNotification_DidReceivedMessageChange object:nil];
    // 收到撤回消息的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedRecallMessage:) name:GCNotification_DidReceivedRecallMessage object:nil];
    // 收到删除所有消息通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(deleteAllConversationMessage:) name:GCNotification_DeleteAllConversationMessage object:nil];
    // Socket重连的通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedSocketLoggedIn:) name:GCNotification_SocketLoggedIn object:nil];
    // APP 活跃的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(checkShowPushTips) name:UIApplicationDidBecomeActiveNotification object:nil];
    // APP不活跃的通知，更新角标
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillResignActiveNotification) name:UIApplicationWillResignActiveNotification object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(receiveStartSendGiftCombo:) name:GCNotification_StartSendGiftCombo object:nil];
    
    // 收到线上消息的通知
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedServerRtcCallTime:) name:GCNotification_ServerRtcCallTime object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(reloadTableView:) name:GCNotification_MessagereloadTableView object:nil];
    
    //[NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(receiveVideoChatRechargeSuccess:) name:GCNotification_VideoChatRechargeSuccess object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(fenLookUpdateExpired:) name:GCNotification_NeedsUpdateExpiredStatus object:nil];
    
    
    // 群聊通知
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        // 收到家族信息变化
        [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedMessageFamilyChange:) name:GCNotification_DidReceivedMessageFamilyChange object:nil];
        // 收到家族成员变化
        [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedMemberChange:) name:GCNotification_DidReceivedMemberChange object:nil];
        
        
        
        // 空投被领取完的通知
        [NSNotificationCenter.defaultCenter addObserver:self.presenter selector:@selector(didReceivedAirDropDone:) name:GCNotification_DidReceivedAirDropDone object:nil];
        
        if (self.chatVm.conversation.family.familyId != MWCache.user.family.familyId) {
            ///游客能进入 就已经调用过 进入群聊接口，直接加监听
            ///登录成功。当前游客需要重新调用进入房间接口
            [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(visitorEnterFamily) name:GCNotification_SocketLoggedIn object:nil];
        }
    }
    
    [[GCShitiGiftReceiveTostViewQueueManager sharedManager] clearQueue];
    [self piaoping5447];
    
#if DEBUG
    // [self testSend];
#endif
    // 事件上传
    [self appEvent];
    
    if (self.shiti) {
        
        NSDictionary *ext = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_panel_click rtcExt:ext targetId:self.chatVm.conversation.user.userId];
        
        // 创建实物好礼视图
        GCShitiGiftView *shitiGiftView = [[GCShitiGiftView alloc] init];
        
        // 展示视图
        [shitiGiftView showInView:self.view];
    }
    
}

- (void)piaoping5447{
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    // 过滤小助手小秘书
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) return ;
    
    NSDictionary * param = @{

    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSMutableArray<GCGiftModel *> *arr = [NSMutableArray array];
            for (NSDictionary *dic in response.data[@"items"]) {
                [arr addObject:[GCGiftModel yy_modelWithJSON:dic]];;
            }
//            if (arr.count == 0) {
//                [arr addObject:[GCGiftModel new]];
//                [arr addObject:[GCGiftModel new]];
//                [arr addObject:[GCGiftModel new]];
//            }
            if (arr.count>0) {
                //是GCGiftModel对象的数组
                [GCShitiGiftPiaoPingView showPiaoPingWithModels:arr inView:self.view];
            }
        }else{
            
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_piaoping)] SOCKET];
    
    NSMutableArray *dataArray = [Glob_ShititostDic valueForKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]];
    if (dataArray.count > 0) {
        // 将 NSData 数组转换为 GCGiftModel 数组
        NSMutableArray<GCGiftModel *> *arr = [NSMutableArray array];
        for (NSData *modelData in dataArray) {
            if ([modelData isKindOfClass:[NSData class]]) {
                // 使用旧版本的 unarchiveObjectWithData: 方法，因为存储时使用了 requiringSecureCoding:NO
                @try {
                    GCGiftModel *model = [NSKeyedUnarchiver unarchiveObjectWithData:modelData];
                    if (model && [model isKindOfClass:[GCGiftModel class]]) {
                        [arr addObject:model];
                    }
                } @catch (NSException *exception) {
                    NSLog(@"反序列化 GCGiftModel 失败: %@", exception);
                }
            } else if ([modelData isKindOfClass:[GCGiftModel class]]) {
                // 兼容旧数据格式（如果还有未转换的数据）
                [arr addObject:(GCGiftModel *)modelData];
            }
        }
        
        if (arr.count > 0) {
            for (GCGiftModel *mmmm in arr) {
                //实物
                WeakSelf(self);
                NSDictionary * param = @{
                };
                [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(self);
                    if (response.isSuccess) {
                        
                        NSMutableArray<NSString *> *thanks = [NSMutableArray array];
                        
                        for (NSString *str in response.data[@"thanks"]) {
                            [thanks addObject:str];
                        }
                        
                        //这里打开弹出GCShitiGiftSentTostView
                        GCShitiGiftReceiveTostView *toastView = [[GCShitiGiftReceiveTostView alloc] init];
                        
                        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
                        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_receive rtcExt:ext targetId:MWCache.user.userId];
                        
                        toastView.thanks = thanks;
                        
                        toastView.model = mmmm;
                        WeakSelf(toastView);
                        toastView.okBlock = ^{
//                            toastView.model.thanks;
                            [self.presenter sendTextMessage:weaktoastView.model.thanks];
                            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
                            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_receive rtcExt:ext targetId:MWCache.user.userId];
                        };
                        
                        // 使用队列管理器来显示，确保不叠加
                        [[GCShitiGiftReceiveTostViewQueueManager sharedManager] enqueueAndShowToastView:toastView inView:self.view];
                        
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_realGiftList)] SOCKET];
            }
            // 清空已处理的数据
            [Glob_ShititostDic setValue:[NSMutableArray array] forKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]];
            [[NSUserDefaults standardUserDefaults] setObject:Glob_ShititostDic forKey:@"Glob_ShititostDic_Key"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
        
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    MWCache.isInChatVc = YES;
    [self.presenter checkCallAudioEnter];
    
    [self.presenter alertAuthentication];
    [self.presenter playerVideo];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_BackRealGiftPicture object:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.presenter clearBadge:nil];
    [self.view endEditing:YES];
    
    if (self.chatVm.playVoiceMsg) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
        return;
    }

#if DEBUG
    [self inviTimer];
#endif
    
//    [IQKeyboardManager sharedManager].enable = YES;
//    [IQKeyboardManager sharedManager].enableAutoToolbar = YES;
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    MWCache.isInChatVc = NO;
    [self.presenter pauseVideo];

}

- (void)dealloc {
    [self.presenter visitorLeaveFamily];
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)applicationWillResignActiveNotification {
    [self.presenter clearBadge:nil];
}

- (void)didReceivedSocketLoggedIn:(NSNotification *)noti {
    [self requestData];
//    [self.presenter visitorEnterFamily];
}

#pragma mark - 配置Presenter
- (void)configPresenter { 
    
    // presenter
    _presenter = GCChatPresenter.new;
    _presenter.viewController = self;
    _presenter.chatVm = self.chatVm;
    _presenter.tableView = self.tableView;
}

#pragma mark - 配置UI
- (void)configSubViews {

    self.chatVm.chat_navi_H = NaviBar_H;
    [self.presenter configSubViews];
}


#pragma mark - 加载数据
- (void)requestData {

    WeakSelf(self);
    // 清空角标
    [self.presenter clearBadge:^(MWResponseModel *response) {
        // 消息标记为已读，因为已读是多会话同时标记，取的数据是已经清空角标且未读的消息，所以必须先清空角标再置为已读！
        [weakself.presenter markAllMessagesAsRead];
    }];
    
    // 加载消息
    [_presenter getLocalMessageWithDirection:GCSearchDirectionTimeDown];

    // 根据会话类型加载数据
    switch (self.chatVm.conversation.type) {
            // 单聊类型，拉取用户信息
        case GCConversationTypeChat: {
            // 更新用户信息
            [self.presenter requestUserInfo];
            // 过滤小助手小秘书
            if ((self.chatVm.conversation.type == GCConversationTypeChat) && (self.chatVm.conversation.conversationId != MWCache.globalConfig.helper.userId) && (self.chatVm.conversation.conversationId != MWCache.globalConfig.secretary.userId)){
                [self.presenter configShitiView];
            }
        }
            break;
            
            // 群聊，拉取群详情？
        case GCConversationTypeGroupChat: {
            [self.presenter requestFamilyInfo];
            [self.presenter requestFamilyTopMsg];
            [self.presenter requestFamilyUnreceiveRedPacket];
            // 获取空投队列
            [self.presenter getUnreceivedAirDrops];
            // 获取活动数据
            [self.presenter getActivityData];
            [self.presenter getChatBarActivities];
        }
            break;

            // 其他，不处理...
        default:
            break;
    }
}


#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _chatVm.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= _chatVm.data.count) {
        return UITableViewCell.new;
    }
    GCMessage *data = _chatVm.data[indexPath.row];
    GCMessageTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:data.style.cellClassName];
    if (!cell) {
        cell = [[NSClassFromString(data.style.cellClassName) alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:data.style.cellClassName];
        cell.delegate = self.presenter;
        cell.chatVm = self.chatVm; 
    }
    [cell attachData:data atIndexPath:indexPath];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= _chatVm.data.count) {
        return 0.0;
    }
    GCMessage *data = _chatVm.data[indexPath.row];
    return data.style.cell_H;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath  {
    [self.presenter endEditing];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.presenter endEditing];
}

#if DEBUG

#pragma mark - 测试发送
- (void)testSend {
    self.testCount = 0;
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W - 110 , 120, 100, 40)];
    [btn setBackgroundColor:[GCColor_Red colorWithAlphaComponent:.7]];
    [btn setTitle:@"测试发送" forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:15];
    btn.layer.cornerRadius = 8;
    btn.layer.masksToBounds = YES;
    [btn addTarget:self action:@selector(textBtnAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    [self.view bringSubviewToFront:btn];

}


- (void)textBtnAction:(UIButton *)sender {

    
    if (_testTimer) {
        [sender setTitle:@"测试发送" forState:UIControlStateNormal];
        [self inviTimer];
    } else {
        __weak typeof(self) weakSelf = self;
        [self.view endEditing:YES];
        [MWAlerter alertTitle:@"发送测试？" msg:@"发送间隔时长可在 Doraemon - IM测试页面 设置" leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            NSInteger time = [[[NSUserDefaults standardUserDefaults] valueForKey:@"debug_IMTestSendMsgDura"] integerValue];
            if (time == 0) time = 800;
            [sender setTitle:@"停止" forState:UIControlStateNormal];
            weakSelf.testTimer = [NSTimer timerWithTimeInterval:time/1000.0 target:weakSelf selector:@selector(testSendText) userInfo:nil repeats:YES];
            [[NSRunLoop currentRunLoop] addTimer:weakSelf.testTimer forMode:NSRunLoopCommonModes];
        } hideWhenTouchOutside:YES];
    }
}


- (void)inviTimer {
    if (_testTimer) {
        [_testTimer invalidate];
        _testTimer = nil;
    }
}


- (void)testSendText {
    self.testCount ++;
    [_presenter sendTextMessage:[NSString stringWithFormat:@"测试消息：%d",self.testCount]];
}


#else

#endif


#pragma mark -  埋点上传

- (void)appEvent
{
    NSArray *viewControllers = self.navigationController.viewControllers;
    UIViewController *vc = viewControllers.firstObject;
    
    if(viewControllers.count >2 && [vc isKindOfClass:[QX9_GCHomeViewController_MY7 class]]){
        // 点击头像进入
        QX9_GCHomeViewController_MY7 *homeVc = (QX9_GCHomeViewController_MY7*)vc;
        GCEvent event = (homeVc.currentIndex == 0) ? UEvent_Recommend_Home :UEvent_Nearby_Home;
        [QX9_GCDataUtils_MY7 reportEvent:event targetId:self.chatVm.conversation.conversationId];
    }else if(viewControllers.count>1 && [vc isKindOfClass:[QX9_GCMomentViewController_MY7 class]]){
        //动态
        UIViewController *secondVc = viewControllers[1];
        
        if([secondVc isKindOfClass:[QX9_GCMomentDetailViewController_MY7 class]]){
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Dynamic_Details targetId:self.chatVm.conversation.conversationId];
        }else if([secondVc isKindOfClass:[QX9_GCOtherUserInfoViewController_MY7 class]]){
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Dynamic_Home targetId:self.chatVm.conversation.conversationId];
        }
        
    }else if ([vc isKindOfClass:[QX9_GCIMViewController_MY7 class]]){
        // 消息
        QX9_GCIMViewController_MY7 *imVc = (QX9_GCIMViewController_MY7 *)vc;
        
        if(imVc.currentIndex == 0){
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Love_Message targetId:self.chatVm.conversation.conversationId];
        }
        
    }
    
}


@end
