//
//  GCCallHistoryViewController.m
//  AFBrowser
//
//  Created by pst on 2022/5/10.
//

#import "QX9_GCCallHistoryViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCallHistoryTableViewCell_MY7.h"
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCMessage.h>

@interface QX9_GCCallHistoryViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,GCCallHistoryTableViewCellDelegate,MWPageStateDelegate>
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;
@end

@implementation QX9_GCCallHistoryViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self configSubview];
    
    
    // 通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didNotiWithUpdateList) name:GCNotification_UpdateRtcCallList object:nil];
    // 通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didNotiWithUpdateList) name:GCNotification_FinishedFetchOfflineMsgs object:nil];
}


- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = UIColor.clearColor;
    [self setupTableview];
    [self requestCallHistory];// 获取通话数据
}

// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10);
        make.left.right.mas_equalTo(0);
        make.bottom.equalTo(self.view.mas_bottom).offset(-TabBar_H);
    }];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = [UIColor clearColor];
    // 无数据页面
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).backgroundColor(UIColor.clearColor).image([GCModuleService imageNamed:@"pagestate_emptyGray"]);
}
#pragma mark- lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

#pragma mark -TableView DataSource Delegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCCallHistoryTableViewCell";
    QX9_GCCallHistoryTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[QX9_GCCallHistoryTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.delegate = self;
    cell.msgModel = self.dataArr[indexPath.row];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    GCMessage *msgModel = self.dataArr[indexPath.row];
    GCRtcMessageContent *content = msgModel.content;
    
    NSString *listType = [content isCaller] == YES ? @"发起通话" : @"接收通话";
    NSString *contentType;
    switch (content.event) {
        case GCRtcEventHangup:
        case GCRtcEventArrearages:
        case GCRtcEventIllegally: {
            contentType = @"接听成功";
        }
            break;
            
        case GCRtcEventFailed:
        case GCRtcEventCancel:
        case GCRtcEventNoResponse:
            contentType = @"超时未接听";
            break;

        case GCRtcEventReject:
            contentType = @"拒绝来电";
            break;

        case GCRtcEventBusy:
            contentType = @"忙线未接听";
            break;
        default:
            break;
    }
    // 跳转聊天详情页
//    UIViewController *vc = [GCIMModuleService getChatViewControllerWithUser:msgModel.remoteUser];
//    [self.navigationController pushViewController:vc animated:YES];
    UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:msgModel.conversationId type:msgModel.conversationType];
    [self.navigationController pushViewController:vc animated:YES];
    
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 68;
}

#pragma mark - 获取通话列表数据
-(void)requestCallHistory{
    [self.dataArr removeAllObjects];// 先清空
   // MWResponseModel *response = [GCDatabase getRtcMsgWithOutMatch];
    MWResponseModel *response = [GCDatabase getRtcMsg];
    NSMutableArray *tempArr = (NSMutableArray *)response.data;// GCMessage
    [self.dataArr addObjectsFromArray:tempArr];
    [self.tableView reloadData];
}

#pragma mark - action
// 长按删除通话记录
-(void)deleteCallRecordWithModel:(GCMessage *)model{
    WeakSelf(self);
    [MWAlerter alertSheetTitle:@"更多" items:@[@"删除该条记录"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        // 删除
        StrongSelf(self);
        if ([self.dataArr containsObject:model]) {
            [GCDatabase deleteMessage:model updateConversation:YES];
            [self.dataArr removeObject:model];
            MWSafePerformOnMainThead(^{
                [self.tableView reloadData];
            });
        }

        
    }];
}

#pragma mark - 接收通知，实时更新通话记录
-(void)didNotiWithUpdateList{
    [self requestCallHistory];
}

#pragma mark - cell长按代理 GCCallHistoryTableViewCellDelegate
-(void)cell_longPressWithModel:(GCMessage *)msgModel{
    [self deleteCallRecordWithModel:msgModel];
}

/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            make.backgroundColor(UIColor.clearColor);
            break;
            
        default:
            break;
    }
}

#pragma mark - MWPageStateDelegate 无网络/空页面点击代理
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            // 请求网络数据
            [self requestCallHistory];
            break;
            
        default:
            break;
    }
}
@end
