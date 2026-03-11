//
//  GCConversationViewController.m
//  GCIM
//
//  Created by 轻风 on 2022/1/12.
//
//  消息-消息列表

#import "QX9_GCConversationViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCApi+IM.h>
#import <GCPublic/QX9_GCIAPManager_MY7.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/GCUnreadService.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
//#import <GCPublic/QX9_GCSafeMutableArray_MY7.h>

#import "QX9_GCChatViewController_MY7.h"
#import "QX9_GCConversationOtherCell_MY7.h"
#import "QX9_GCConversationCell_MY7.h"
#import "QX9_GCChatSquareViewController_MY7.h"
#import "QX9_GCFamilyViewController_MY7.h"
#import "QX9_GCPushTipView_MY7.h"
#import <GCPublic/QX9_GCBannerView_MY7.h>
#import "QX9_GCNoResponseConversationVC_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCYtdIncomeItem.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "GCApplicationProxy.h"

NSMutableDictionary<NSString *,NSNumber *>        *user153Map;
NSMutableDictionary<NSString *,GCUserModel *>        *userModel153Map;

@interface QX9_GCConversationViewController_MY7 ()<GCConversationCellDelegate>

@property (nonatomic,strong)QX9_GCSafeMutableArray_MY7 *allDatas;

/// 数据源
@property (nonatomic, strong) QX9_GCSafeMutableArray_MY7 *dataArray;

/// 陌生的未读的消息
@property (nonatomic, strong)QX9_GCSafeMutableArray_MY7 *unreadDataArray;

/// 开启推送提示视图
@property (nonatomic, strong) QX9_GCPushTipView_MY7      *pushTipView;

/** banner */
@property (nonatomic, strong) QX9_GCBannerView_MY7       *bannerView;

//上次刷新时间
@property (nonatomic, assign) NSTimeInterval lastRequestTime;
//重新刷新间隔
@property (nonatomic, assign) int32_t refreshInterval;

// 未回复
@property (nonatomic, weak)GCConversation *noResponseConversion;
@property (nonatomic, strong)GCConversation *ystConversion;

@property (nonatomic, assign)BOOL fromNoResponseVC;
@property (strong, nonatomic) NSMutableDictionary<NSString *,NSNumber *>        *online5401Map;
@property (nonatomic, assign) NSInteger online5401Count;
@property (nonatomic, assign) NSInteger online5401Page;
//@property (nonatomic, strong) NSMutableArray<NSNumber *> *online5401PageArr;
@property (nonatomic, assign) BOOL requstYstIncomeDataBool;

@end

@implementation QX9_GCConversationViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.refreshInterval = 15;
    self.online5401Map = [NSMutableDictionary dictionary];
    user153Map = [NSMutableDictionary dictionary];
    userModel153Map = [NSMutableDictionary dictionary];
//    self.online5401PageArr = [NSMutableArray array];
    [self configSubViews];
    [self updatePushTipView];
    [self loadData];
    //    [self requestBannerData];
    [self addObserverNotifications];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.dataArray.count) {
//        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:YES];
    }
    if (self.bannerView.model.banners.count<=0){
        [self requestBannerData];
    }
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
//    if (self.lastRequestTime > 0 &&
//        (ServerTimestamp - self.lastRequestTime)/1000 > self.refreshInterval) {
        [self queryAllUserOnline];
//        [self pageQueryUserOnlineStatus:self.online5401PageArr];
//        NSLog(@"online5401-viewDidAppear%@",self.online5401PageArr);
//    }
    
    [self calculateNoResponseUnReadCount];
}


#pragma mark - Getter
/// 推送提示
- (QX9_GCPushTipView_MY7 *)pushTipView {
    if (!_pushTipView) {
        _pushTipView = [[QX9_GCPushTipView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 40)];
    }
    return _pushTipView;
}

/// banner
- (QX9_GCBannerView_MY7 *)bannerView {
    if (!_bannerView) {
        //_bannerView = GCBannerView.new;
        _bannerView = [[QX9_GCBannerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, GCScaleFloat(kAppBannerHeight))];
        _bannerView.layer.cornerRadius = 8;
        _bannerView.clipsToBounds = YES;
    }
    return _bannerView;
}


#pragma mark - UI
/// 配置UI
- (void)configSubViews {
    self.view.backgroundColor = UIColor.clearColor;

    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10);
        make.left.right.mas_equalTo(0);
        make.bottom.equalTo(self.view.mas_bottom).offset(-TabBar_H);
    }];
    
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = YES;

    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).backgroundColor(UIColor.clearColor).image([GCModuleService imageNamed:@"pagestate_emptyGray"]);
}

/// 更新约束
//- (void)updateConstraints {
//    UIView *dependencyView = _bannerView;
//    if (_pushTipView) {
//        [self.pushTipView mas_remakeConstraints:^(MASConstraintMaker *make) {
//
//            make.left.right.offset(0);
//            make.height.offset(40);
//            if (dependencyView) {
//                make.top.equalTo(dependencyView.mas_bottom).offset(10);
//            } else {
//                make.top.offset(0);
//            }
//        }];
//        dependencyView = _pushTipView;
//    }
//    [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        if (dependencyView) {
//            make.top.equalTo(dependencyView.mas_bottom).offset(10);
//        } else {
//            make.top.offset(10);
//        }
//        make.left.right.mas_equalTo(0);
//        make.bottom.equalTo(self.view.mas_bottom).offset(-TabBar_H);
//    }];
//}

- (void)updateConstraints {
   // UIView *dependencyView = _bannerView;
    CGFloat offsetY = 10;
    if (_pushTipView) {
        CGFloat pushTipsHeight = 40;
        [self.pushTipView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.offset(0);
            make.height.offset(pushTipsHeight);
        }];
        
        offsetY += (pushTipsHeight +10);
    }
    if(_bannerView){
        [self.bannerView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.height.offset(GCScaleFloat(kAppBannerHeight));
            make.top.offset(offsetY);
        }];
        offsetY += (GCScaleFloat(kAppBannerHeight)+10);
    }
    [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        if (dependencyView) {
//            make.top.equalTo(dependencyView.mas_bottom).offset(10);
//        } else {
//            make.top.offset(10);
//        }
        make.top.offset(offsetY);
        make.left.right.mas_equalTo(0);
        make.bottom.equalTo(self.view.mas_bottom).offset(-TabBar_H);
    }];
}


/// 更新推送提示
- (void)updatePushTipView {
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Push];
    if (!permission) {
        if (!_pushTipView) {
            [self.view addSubview:self.pushTipView];
            [self updateConstraints];
        }
    } else {
        if (_pushTipView) {
            [_pushTipView removeFromSuperview];
            _pushTipView = nil;
            [self updateConstraints];
        }
    }
}

/// 展示banner
- (void)updateBanner:(GCBannerListModel *)bannerList {
    [self.view addSubview:self.bannerView];
    self.bannerView.model = bannerList;
    
    CGFloat topOffsetY =  _pushTipView ? 60 : 10;
    
    [self.bannerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.offset(GCScaleFloat(kAppBannerHeight));
        make.top.offset(topOffsetY);
    }];
    [self updateConstraints];
}


#pragma mark - 数据
/// 加载会话数据
- (void)loadData {
    __weak typeof(self) weakSelf = self;
    
    // 获取所有单聊会话
    Global_F_alreadyTopNum = 0;
    [GCDatabase getAllConversations:^(MWResponseModel *response) {
        //weakSelf.dataArray =  [response.data mutableCopy];
        
        weakSelf.allDatas =  [response.data mutableCopy];
        
        for (GCConversation *conversation in weakSelf.allDatas) {
            if (conversation.isTop>0) {
                Global_F_alreadyTopNum ++;
            }
        }
        // 排序
        [weakSelf sortDataArrayCompletion:^{
            [weakSelf queryAllUserOnline];
        }];
       // [weakSelf queryUserOnlineStatus:weakSelf.dataArray];
    }];
}

/// 请求Banner数据
- (void)requestBannerData {
    // 女神入口
    __weak typeof(self) weakSelf = self;
    [[[self.api makeDataClass:GCBannerListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        GCBannerListModel *list = response.data;
        if (list.banners.count) [weakSelf updateBanner:list];
    }] getBannerListWithType:(GCBannerType_Conversation)];
   
}


/// 构造家族广场会话
- (GCConversation *)makeFamilySquareConversation {
    GCConversation *conversation = GCConversation.new;
    conversation.conversationId = GCConversationId_FamilySquare;
    return conversation;
}

/// 构造聊天广场会话
- (GCConversation *)makeChatSquareConversation {
    GCConversation *conversation = GCConversation.new;
    conversation.conversationId = GCConversationId_ChatSquare;
    return conversation;
}

// 构造未回复消息会话
- (GCConversation *)makeNoReplyMessageConversion
{
    GCConversation *conversation = GCConversation.new;
    conversation.conversationId = GCConversationId_NoReplyMessageId;
    conversation.isTop = 8888;
    return conversation;
}


- (GCConversation *)ystConversion
{
    if(!_ystConversion){
        _ystConversion = GCConversation.new;
        _ystConversion.conversationId = GCConversationId_YstIncomeId;
        _ystConversion.isTop = 9999;
        _ystConversion.timestamp = 9999999999;
        //_ystConversion.attachData = item;
    }
    return _ystConversion;
}




/// 排序
- (void)sortDataArrayCompletion:(void(^)(void))completion{
    // ascending:YES 代表升序 如果为NO 代表降序
    NSSortDescriptor *sortTop = [NSSortDescriptor sortDescriptorWithKey:@"isTop" ascending:NO];
    NSSortDescriptor *sortTime = [NSSortDescriptor sortDescriptorWithKey:@"timestamp" ascending:NO];
    
    // 过滤处理
    NSMutableArray *readDataArray = [NSMutableArray array];
    NSMutableArray *unReadDataArray = [NSMutableArray array];
    [self.allDatas enumerateObjectsUsingBlock:^(GCConversation * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if(obj.satisfyUnreadMsg){
            [unReadDataArray addObject:obj];
        }else{
            [readDataArray addObject:obj];
        }
    }];
    
    // 女性用户添加
    if(MWCache.user.isFemale){
       // self.ystConversion = [self makeYstIncomeConversion:nil];
        [readDataArray addObject:self.ystConversion];
        if(!self.ystConversion.attachData && !self.requstYstIncomeDataBool){
            self.requstYstIncomeDataBool = YES;
            [self requstYstIncomeData];
        }
    }
    

    // 添加未回复消息对话
    if(unReadDataArray.count){
        NSArray *unReadSortArray =  [[unReadDataArray sortedArrayUsingDescriptors:@[sortTime]] mutableCopy];
        self.unreadDataArray = [QX9_GCSafeMutableArray_MY7 arrayWithArray:unReadSortArray];
        GCConversation *unreadConversion = self.unreadDataArray.firstObject;
        GCConversation *noResponseMessage = [self makeNoReplyMessageConversion];
        
        self.noResponseConversion = noResponseMessage;
        
        int64_t unreadCount = 0;
        for (GCConversation *con in unReadSortArray) {
            unreadCount += con.unreadMessagesCount;
        }
        noResponseMessage.unreadMessagesCount = unreadCount;
        noResponseMessage.latestMessage = unreadConversion.latestMessage;
        noResponseMessage.timestamp = unreadConversion.latestMessage.timestamp;
        [readDataArray addObject:noResponseMessage];
    }
    
    NSArray *sortArray = [[readDataArray sortedArrayUsingDescriptors:@[sortTop,sortTime]] mutableCopy];
    self.dataArray = [QX9_GCSafeMutableArray_MY7 arrayWithArray:sortArray];
    [self.tableView reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        //一键打招呼
        completion();
    });
    
    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_RefreshNoRresponsePageList object:self.unreadDataArray];
    
}

/// 删除会话
- (void)deleteConversation:(GCConversation *)conversation {
    if (conversation.type == GCConversationTypeGroupChat) {
        [self loadData];
        return;
    }
    [self.dataArray enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCConversation *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (conversation.conversationId == obj.conversationId &&
            conversation.type == obj.type) {
            *stop = YES;
            [self.dataArray removeObject:obj];
        }
    }];
}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    [self queryAllUserOnline];
}

#pragma mark - TableviewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    self.online5401Page = indexPath.row/20+1;
//    NSLog(@"online5401-XXXXXXXXXX第%zd页",self.online5401Page);
//    [self.online5401PageArr removeAllObjects];
    
    GCConversation *conversation = self.dataArray[indexPath.row];
    // 家族广场 || 聊天广场 || 谁看过我 || 未回复消息
    if (conversation.conversationId == GCConversationId_NoReplyMessageId || conversation.conversationId == GCConversationId_YstIncomeId) {
        QX9_GCConversationOtherCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCConversationOtherCell"];
        if (!cell) {
            cell = [[QX9_GCConversationOtherCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCConversationOtherCell"];
        }
        [cell attachData:self.dataArray[indexPath.row]];
//        [self.online5401PageArr addObject:@(((GCConversation *)self.dataArray[indexPath.row]).user.userId)];
        return cell;
    }
    // 其他会话
    QX9_GCConversationCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCConversationCell"];
    if (!cell) {
        cell = [[QX9_GCConversationCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCConversationCell"];
        cell.delegate = self;
    }
    [cell attachData:self.dataArray[indexPath.row]];
//    [self.online5401PageArr addObject:@(((GCConversation *)self.dataArray[indexPath.row]).user.userId)];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68.0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    GCConversation *conversation = self.dataArray[indexPath.row];
    switch (conversation.conversationId) {
        case GCConversationId_NoReplyMessageId:{
            
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Noresponse_Message_Click];
            
            QX9_GCNoResponseConversationVC_MY7 *vc = [QX9_GCNoResponseConversationVC_MY7 new];
            self.fromNoResponseVC = YES;
            vc.unreadDataArray = self.unreadDataArray;
            [self.navigationController pushViewController:vc animated:YES];
            
            /*
            WeakSelf(self);
            vc.backHandler = ^{
                StrongSelf(self);
                [self calculateNoResponseUnReadCount];
            };*/
        }
            break;
            
        case GCConversationId_YstIncomeId:{
            UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeIncomeData]];
            [self.navigationController pushViewController:ctl animated:YES];
        }
            break;
            
            
            // 其他会话
        default: {
            
            if (conversation.user.status == GCAccountStatusActiveAllBan) {
                MWToast.showMsg(@"该用户因违反平台规则已被封禁，请注意甄别信息真假&保护财产安全");
                return;
            }
            
            GCChatViewModel *vm = [GCChatViewModel modelWithConversation:conversation];
            QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
            chatVc.chatVm = vm;
            [self.navigationController pushViewController:chatVc animated:YES];
        }
            break;
    }
}


#pragma mark - GCConversationCellDelegate
- (void)pressCell:(QX9_GCConversationCell_MY7 *)cell stickConversation:(GCConversation *)conversation {
    if (!conversation.isTop) {
        //置顶操作 +1 ,防止level = 0
        conversation.isTop = conversation.user.intiLevel.level + 1;
    }else{
        conversation.manualCancelTop = YES;
        conversation.isTop = 0;
        
    }
    [GCDatabase updateTopConversation:conversation postNotifcaion:YES];
}

- (void)pressCell:(QX9_GCConversationCell_MY7 *)cell deleteConversation:(GCConversation *)conversation {

    [GCDatabase deleteConversation:conversation.conversationId type:conversation.type isDeleteMessages:YES];
    [self.dataArray removeObject:conversation];
    [self.tableView reloadData];
}


#pragma mark - 事件
/// 跳转到家族

/// 跳转到聊天广场
- (void)jumpToSquare {
//    MWCache.squareBadge = YES;
    MWSafePerformOnMainThead(^{
        [self.tableView reloadData];
//        [GCUnreadService.shareInstance updateWithBusinessType:GCUnreadBusinessTypeIMSquare badgeType:MWCache.squareBadge ? GCBadgeTypeNone : GCBadgeTypeRedDot num:0];
    });
    QX9_GCChatSquareViewController_MY7 * vc = [[QX9_GCChatSquareViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}


#pragma mark - 通知
/// 添加通知
- (void)addObserverNotifications {
    // 更新推送提示
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updatePushTipView) name:UIApplicationDidBecomeActiveNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(deleteAllConversation:) name:GCNotification_DeleteAllConversation object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(deleteAllConversationBadge:) name:GCNotification_DeleteAllConversationBadge object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(finishFetchOffLine:) name:GCNotification_FinishedFetchOfflineConversations object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedNewConversation:) name:GCNotification_DidReceivedNewConversation object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(conversationLatestMsgDidChange:) name:GCNotification_ConversationLatestMsgDidChange object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedDeleteConversation:) name:GCNotification_DidReceivedDeleteConversation object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadData) name:GCNotification_ConversationisTopDidChange object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadData) name:GCNotification_DidPayOrCancelAttention object:nil];
}

/// 删除所有会话通知
- (void)deleteAllConversation:(NSNotification *)notifi {
    //选择删除全部消息则本地删除所有不包含以下4钟的会话以及聊天记录。 ①好友会话；  ②亲密的人会话； ③今日未读消息会话；  ④家族会话。
    for (GCConversation *conversation in self.dataArray.reverseObjectEnumerator) {
        // 过滤非单聊
        if (conversation.type != GCConversationTypeChat) continue;
        if (conversation.user.isFriend ||
            conversation.user.intiLevel.exp > MWCache.globalConfig.showIntimacyN) continue;
        if (conversation.unreadMessagesCount > 0 && [NSDate isToday:conversation.timestamp]) continue;
        [GCDatabase deleteConversation:conversation.conversationId type:conversation.type isDeleteMessages:YES];
    }
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    [self loadData];
    MWToast.show(@"删除成功");
}

/// 删除会话通知
- (void)didReceivedDeleteConversation:(NSNotification *)noti {
    id obj = noti.object;
    if (!obj) return;
    if ([obj isKindOfClass:GCConversation.class]) {
        [self deleteConversation:obj];
        [self sortDataArrayCompletion:^{
            
        }];
        
    } else if ([obj isKindOfClass:NSArray.class]) {
        NSArray *array = obj;
        [array enumerateObjectsUsingBlock:^(GCConversation *conversation, NSUInteger idx, BOOL * _Nonnull stop) {
            [self deleteConversation:conversation];
        }];
        [self sortDataArrayCompletion:^{
            
        }];
    }
}

/// 移除全部角标
- (void)deleteAllConversationBadge:(NSNotification *)notifi {
    for (GCConversation *con in self.dataArray) {
        GCLog(@"------------- clear badge 00 conv id:%lld --- badge : %lld",con.conversationId,con.unreadMessagesCount);
        [GCBadgeService clearBadgeForConversation:con completion:nil];
    }
    MWSafePerformOnMainThead(^{
        [self.tableView reloadData];
    });
}

/// conversation最后条消息变化
- (void)conversationLatestMsgDidChange:(NSNotification *)notifi {
    GCConversation *conversation = notifi.object;
    if (!conversation) return;
    // 必须要这个判断，否则会死循环
    if(conversation.conversationId == GCConversationId_NoReplyMessageId) return;
    
    [self conversationIndexChange:conversation];
}

/// 有新的conversation
- (void)didReceivedNewConversation:(NSNotification *)noti {
    GCConversation *conversation = noti.object;
    if (!conversation) return;
    // 谁看我过我不再列表显示
    if (conversation.type == GCConversationTypeGroupChat) {
        [self loadData]; ///家族需要重新load
        return;
    }
    [self conversationIndexChange:conversation completion:^{
        [self queryNewMessageUserOnline:conversation];
    }];
    
}

- (void)didReceivedConversationIsTop:(NSNotification *)noti {
    GCConversation *conversation = noti.object;
    if (!conversation) return;
    [self conversationIndexChange:conversation];
}

/// 解决一键打招呼绿点问题
- (void)conversationIndexChange:(GCConversation *)conversation completion:(void(^)(void))completion{
    
    __block GCConversation *conversationInData;
    [self.allDatas enumerateObjectsUsingBlock:^(GCConversation *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (conversation.conversationId == obj.conversationId && conversation.type == obj.type) {
            conversationInData = obj;
            *stop = YES;
        }
    }];
    
    if(!conversationInData){
        [self.allDatas addObject:conversation];
    }
    [self sortDataArrayCompletion:^{
        completion();
    }];
}

/// conversation位置变化
- (void)conversationIndexChange:(GCConversation *)conversation {
    
    __block GCConversation *conversationInData;
    [self.allDatas enumerateObjectsUsingBlock:^(GCConversation *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (conversation.conversationId == obj.conversationId && conversation.type == obj.type) {
            conversationInData = obj;
            *stop = YES;
        }
    }];
    
    if(!conversationInData){
        [self.allDatas addObject:conversation];
    }
    [self sortDataArrayCompletion:^{
        
    }];
}

/// 拉完离线通知
- (void)finishFetchOffLine:(NSNotification *)noti {
    MWResponseModel *respone = noti.object;
    if ([respone.data isKindOfClass:NSArray.class] && [respone.data count]) {
        [self loadData];
    }
}

- (void)reloadConversationCellIndex:(NSInteger)idx {
    NSInteger secNum = [self.tableView numberOfSections];
    GCLog(@"sec num = %ld",secNum);
    [self sortDataArrayCompletion:^{
        
    }];
    return;
}

- (void)exchangeConversationCellIdx:(NSInteger)oldIdx toIdx:(NSInteger)toIdx {
    NSInteger secNum = [self.tableView numberOfSections];
    GCLog(@"sec num = %ld",secNum);
    [self sortDataArrayCompletion:^{
        
    }];
    return;
}


#pragma mark - 埋点
/// 埋点-点击会话
- (void)trackConversationTapAction:(GCConversation *)conversation {
    if (conversation.conversationId == MWCache.globalConfig.secretary.userId) {
    } else  if (conversation.conversationId == MWCache.globalConfig.helper.userId) {
    }

    if (conversation.type == GCConversationTypeChat) {
        NSString *strMsgType =  @"普通消息";
        if (conversation.latestMessage.contentType == GCSystemContentType_Cupid || conversation.latestMessage.source == GCMessageSource_Cupid) {
            strMsgType = @"爱神消息";
        }
        NSString *strRelation = conversation.user.isFriend ? @"好友" : @"普通";
        NSString *strTagName = conversation.user.isNew ? @"新人标志" : @"无标志";
        BOOL isUnread = conversation.unreadMessagesCount > 0;
    }
}

#pragma mark - 更新用户状态

//查询新增加的单条消息
- (void)queryNewMessageUserOnline:(GCConversation *)conversation
{
    if(conversation.user.userId <= 0){
        return;
    }
    
    NSArray *allIds = @[@(conversation.user.userId)];
    
    [self pageQueryUserOnlineStatus:allIds];
    
}

- (void)queryAllUserOnline
{
    // 每次只能查询20条数据
    __block  NSMutableDictionary *users =  [NSMutableDictionary dictionary];
    NSMutableArray *allIds = [NSMutableArray array];
//    [self.dataArray enumerateObjectsUsingBlock:^(GCConversation*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        if(obj.user.userId >0){
//            users[@(obj.user.userId)] = @"1";
//        }
//    }];
    for (GCConversation*  _Nonnull obj in self.dataArray) {
        if(obj.user.userId >0){
            [allIds addObject:@(obj.user.userId)];
        }
    }
    
    NSInteger page = 20;
    
    if(allIds.count == 0){
        return;
    }
    NSInteger count = allIds.count/page + 1;
    NSInteger lastIndexCount = allIds.count - (count-1)*page;
    for (NSInteger i = 0; i < count; i++) {
        NSArray *indexIds = nil;
        if(i == count-1){
            // 如果是最后
            indexIds = [allIds subarrayWithRange:NSMakeRange(i*page, lastIndexCount)];
        }else{
            indexIds = [allIds subarrayWithRange:NSMakeRange(i*page, page)];
        }
        if (i == self.online5401Page-1) {
//            NSLog(@"online5401-查第%zd页",self.online5401Page);
            [self pageQueryUserOnlineStatus:indexIds];
        }
        if (i == self.online5401Page) {
//            NSLog(@"online5401-查第%zd页",self.online5401Page);
            [self pageQueryUserOnlineStatus:indexIds];
        }
    }
    self.lastRequestTime = ServerTimestamp;

}



- (void)pageCommonQueryUserOnlineStatus:(NSArray *)item
{
    NSMutableArray *itemmmmm = [NSMutableArray array];
    
    for (NSNumber *obj in item) {
//        if ([obj intValue] == 2134751) {
//            NSLog(@"!@#$-----3333-%@",item);
//        }
        
        NSNumber *timekey = [self.online5401Map valueForKey:[obj stringValue]];
        NSTimeInterval timeValue = [timekey intValue];
        NSTimeInterval currentTimestamp = [[NSDate date] timeIntervalSince1970];
        if (timeValue == 0) {
            NSLog(@"online5401-无人");
            [self.online5401Map setValue:[NSNumber numberWithInt:currentTimestamp] forKey:[obj stringValue]];
            [itemmmmm addObject:obj];
        }else if (currentTimestamp - timeValue >= 60) {
            NSLog(@"online5401-超过一分钟，%f",(currentTimestamp - timeValue));
            [self.online5401Map setValue:[NSNumber numberWithInt:currentTimestamp] forKey:[obj stringValue]];
            [itemmmmm addObject:obj];
        }else {
            NSLog(@"online5401-太频繁不能请求");
            return;
        }
        
    }
    if(itemmmmm.count == 0){
        NSLog(@"online5401-没数据");
        return;
    }
    self.online5401Count += 1;
//    NSLog(@"online5401-请求%zd次",self.online5401Count);
    [[GCApi.api makeCompletionHandler:^(MWResponseModel *response) {
        
        NSLog(@"onlinedata5401-%@",response.data[@"online"]);
        
        if(!response.isSuccess){
            return;
        }
        if(![response.data isKindOfClass:[NSDictionary class]]){
            return;
        }
        NSDictionary *online = response.data[@"online"];
        if(![online isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        int64_t stimestamp = [response.data[@"timestamp"] longLongValue];
        
        NSInteger iii = 0;
        for (GCConversation *obj in self.dataArray) {
            NSDictionary *obDict = online[@(obj.user.userId).stringValue];
            GCUserOnlineItem *onlineItem = [GCUserOnlineItem generateOnlineItem:obj.user.userId map:obDict stimestamp:stimestamp];
            if(onlineItem){
                obj.onlineItem = onlineItem;
                iii ++;
                if (iii == item.count) {
                    break;
                }
            }
        }
        
        [self.tableView reloadData];
        
    }]queryUserOnline2:itemmmmm] ;
    NSLog(@"在线状态--%@-%@",self,item);
}


- (void)pageQueryUserOnlineStatus:(NSArray *)item
{
    //之前这儿有延时
    [self pageCommonQueryUserOnlineStatus:item];
}


#pragma mark - 重新计算未回复消息中（未读消息数量）
- (void)calculateNoResponseUnReadCount
{
    if(!self.noResponseConversion) return;
    
    if(!self.fromNoResponseVC) return;
    
    self.fromNoResponseVC = NO;
    
    int64_t unreadCount = 0;
    for (GCConversation *con in self.unreadDataArray) {
        unreadCount += con.unreadMessagesCount;
    }
    self.noResponseConversion.unreadMessagesCount =unreadCount;
    
}

#pragma mark - 获取女性用户收益数据

- (void)requstYstIncomeData
{
    WeakSelf(self);
    [[[self.api makeDataClass:GCYtdIncomeItem.class] makeCompletionHandler:^(MWResponseModel *response) {
       
        if(response.isSuccess){
            GCYtdIncomeItem *item = (GCYtdIncomeItem *)response.data;
            weakself.ystConversion.attachData = item;
            [weakself.tableView reloadData];
            self.requstYstIncomeDataBool = YES;
        }else{
            self.requstYstIncomeDataBool = NO;
        }
        
    }]getYesterdayIncome];
}


@end
