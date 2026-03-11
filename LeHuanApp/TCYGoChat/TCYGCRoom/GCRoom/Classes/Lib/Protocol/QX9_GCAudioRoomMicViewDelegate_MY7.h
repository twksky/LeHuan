//
//  GCAudioRoomMicViewDelegate.h
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//

#import <Foundation/Foundation.h>

@protocol GCAudioRoomMicViewProtocol;
@class QX9_GCAudioRoomPaipaiView_MY7, QX9_GCRoomMatchMakingMicView_MY7, GCUserModel, GCRoomMicModel;

#pragma mark - 拍拍房麦位视图代理，Presenter实现
@protocol GCAudioRoomAuctionDelegate <NSObject>
@optional;
/// 出价
/// @param auctionView GCAudioRoomPaipaiView
/// @param bidNum 出价数
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectBidNum:(NSInteger)bidNum;

///设置底价
- (void)auctionViewDidSelectSetBasePrice:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView;

///下个环节
- (void)auctionViewDidSelectNextStatus:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView;

///送礼
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView sendGiftWithReceiveUserId:(int64_t)userId;

///结束拍拍
- (void)auctionViewDidSelectEnd:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView;

///拍拍房问号
- (void)auctionViewDidSelectHelp:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView;

///// 点击麦位
//- (void)auctionView:(GCAudioRoomPaipaiView *)auctionView didSelectedMicUserItemAtIndex:(NSInteger)index;
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedItemOnMic:(GCRoomMicModel *)mic;

///点击嘉宾位置 (guest 可能为空)
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedGuest:(GCUserModel *)guest;

///点击主持人位 （host 可能为空）
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedHost:(GCUserModel *)host;

- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didShowUserInfoView:(int64_t)userId;
@end


#pragma mark - 相亲房麦位视图代理，Presenter实现
@protocol GCAudioRoomMatchMakingDelegate <NSObject>
@optional;

/// 点击问号按钮
- (void)questionActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView;

/// 点击操作按钮
- (void)operationActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView;

/// 点击结束游戏按钮
- (void)endActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView;

/// 点击主持人位 （host 可能为空）
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedHost:(GCUserModel *)host;

/// 点击麦位
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedItemOnMic:(GCRoomMicModel *)mic;

/// 点击未配对成功的麦位
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedUnmatchedMicAtIndex:(NSInteger)index;

/// 点击选择按钮
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedMatchBtnToMic:(GCRoomMicModel *)mic;


@end


#pragma mark - 麦位视图代理，Presenter实现
/// 麦位视图代理，Presenter实现
@protocol QX9_GCAudioRoomMicViewDelegate_MY7 <GCAudioRoomAuctionDelegate, GCAudioRoomMatchMakingDelegate>
@optional;

/// 点击麦位
- (void)micView:(UIView <GCAudioRoomMicViewProtocol> *)micView didSelectedItemAtIndex:(NSInteger)index;

@end
