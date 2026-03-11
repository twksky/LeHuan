//
//  GCChatPresenter+Card.m
//  GCIM
//
//  Created by HuanZheng on 2022/3/15.
//

#import "GCChatPresenter+Card.h"
#import "GCChatPresenter+Browser.h"

@implementation GCChatPresenter (Card)

#pragma mark - GCChatCardViewDelegate

- (void)didSelectedCardView:(QX9_GCChatCardView_MY7 *)cardView {
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
        return ;
    }

    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:self.chatVm.conversation.user.userId withFromType:GCUserDetailFromTypeSingleChat];
    [self.viewController.navigationController pushViewController:ctl animated:YES];
}

- (void)didSelectedImageIndex:(NSUInteger)index srcArray:(NSArray *)srcArry cardView:(QX9_GCChatCardView_MY7 *)cardView {
    [self browseCardImages:srcArry selectIndex:index];
}

- (void)didUpdate {
    self.tableView.tableHeaderView = self.cardView;
}

@end
