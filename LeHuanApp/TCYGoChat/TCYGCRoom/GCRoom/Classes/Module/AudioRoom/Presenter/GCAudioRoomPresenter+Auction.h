//
//  GCAudioRoomPresenter+Auction.h
//  GCRoom
//
//  Created by alfie on 2022/6/21.
//
//  拍拍逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Auction)<GCAudioRoomAuctionDelegate>

/// 收到出价消息
- (void)didReceivedRoomAuctionBid:(GCMessage *)msg;

/// 拍拍房流程发生变更
- (void)didUpdateAuctionStatus:(GCMessage *)msg;

@end



