//
//  GCChatPresenter+Cell.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理Cell操作相关业务逻辑

#import "GCChatPresenter.h"
#import "QX9_GCFamilyUserInfoPopViewController_MY7.h"

@interface GCChatPresenter (Cell) <GCMessageTableViewCellDelegate,GCFamilyUserInfoPopDelegate>


- (void)addCircleOpenRedPackets:(NSArray *)redPackets;

@end



