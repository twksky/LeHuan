//
//  QX9_GCNoResponseConversationViewController_MY7.m
//  GCIM
//
//  Created by Apple on 2023/10/25.
//

#import "QX9_GCNoResponseConversationVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCConversationCell_MY7.h"
#import "QX9_GCChatViewController_MY7.h"
#import <GCPublic/GCDatabase.h>

@interface QX9_GCNoResponseConversationVC_MY7 ()<GCConversationCellDelegate>

@end

@implementation QX9_GCNoResponseConversationVC_MY7

#pragma mark - life-cycle
- (void)viewDidLoad {
    [super viewDidLoad];
    [self setUI];
    [self addNotificationObserver];
}

- (void)setUI
{
    self.title = @"未回复消息";
    
    /*
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(cusBackAction)];*/
    
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.mas_equalTo(0);
        make.bottom.equalTo(self.view.mas_bottom).offset(-0);
    }];
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = YES;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).title(@"暂无消息").backgroundColor(UIColor.clearColor).image([GCModuleService imageNamed:@"pagestate_emptyGray"]);
    
    
}

- (void)addNotificationObserver
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshPage:) name:GCNotification_RefreshNoRresponsePageList object:nil];
}

#pragma mark - notifcation

- (void)refreshPage:(NSNotification *)note
{
    if([note.object isKindOfClass:[NSArray class]]){
        self.unreadDataArray = note.object;
    }
    
    [self.tableView reloadData];
}

#pragma mark - actions
// 自定义返回
- (void)cusBackAction
{
    [self.navigationController popViewControllerAnimated:YES];
    if(self.backHandler){
        self.backHandler();
    }
}

#pragma mark - TableviewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.unreadDataArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
        
   // GCConversation *conversation = self.unreadDataArray[indexPath.row];
   
    QX9_GCConversationCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCConversationCell"];
    if (!cell) {
        cell = [[QX9_GCConversationCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCConversationCell"];
        cell.delegate = self;
    }
    [cell attachData:self.unreadDataArray[indexPath.row]];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68.0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    GCConversation *conversation = self.unreadDataArray[indexPath.row];
    
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:conversation];
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    [self.navigationController pushViewController:chatVc animated:YES];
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
    
   // [self.unreadDataArray removeObject:conversation];
    //[self.tableView reloadData];
}



@end
