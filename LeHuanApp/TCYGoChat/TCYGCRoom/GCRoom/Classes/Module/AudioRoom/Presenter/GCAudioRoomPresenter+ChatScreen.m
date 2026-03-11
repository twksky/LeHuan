//
//  GCAudioRoomPresenter+ChatScreen.m
//  GCRoom
//
//  Created by alfie on 2022/4/25.
//

#import "GCAudioRoomPresenter+ChatScreen.h"
#import "GCAudioRoomPresenter+Cell.h"

@implementation GCAudioRoomPresenter (ChatScreen)

#pragma mark - GCAudioRoomChatScreenDelegate
/// 点击新消息按钮
- (void)newMsgActionOnChatScreen:(QX9_GCAudioRoomChatScreen_MY7 *)chatScreen {
    // 滚动到最新一条消息
    [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.roomVm.msgs.count - 1 inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];
    [self.chatScreenView showNewMsgBtn:NO];
}


#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.roomVm.msgs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.row >= self.roomVm.msgs.count) {
        return UITableViewCell.new;
    }
    GCMessage *msg = self.roomVm.msgs[indexPath.row];
    if (!msg) {
        return UITableViewCell.new;
    }
    
    if (msg.contentType == GCSystemContentType_Room_TV) {
        QX9_GCAudioRoomTVTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCAudioRoomTVTableViewCell"];
        if (!cell) {
            cell = [[QX9_GCAudioRoomTVTableViewCell_MY7 alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"GCAudioRoomTVTableViewCell"];
            cell.delegate = self;
        }
        [cell attachData:msg atIndexPath:indexPath];
        return cell;

    } else {
        QX9_GCAudioRoomMessageTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCAudioRoomMessageTableViewCell"];
        if (!cell) {
            cell = [[QX9_GCAudioRoomMessageTableViewCell_MY7 alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"GCAudioRoomMessageTableViewCell"];
            cell.delegate = self;
        }
        [cell attachData:msg atIndexPath:indexPath];
        return cell;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self endEditing];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.roomVm.msgs[indexPath.row].style.roomCell_H;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self endEditing];
}


@end
