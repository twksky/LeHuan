//
//  GCAudioRoomAuctionBidderBgView.h
//  GCRoom
//
//  Created by xqh on 2022/6/23.
//
// 拍拍房 - 出价位

#import <UIKit/UIKit.h>
#import "GCAudioRoomPaipaiBidderView.h"

@class QX9_GCAuctionModel_MY7,QX9_GCAudioRoomAuctionBidderBgView_MY7;


@protocol QX9_GCAudioRoomAuctionBidderBgViewDelegate_MY7 <NSObject>

- (void)bidderBgView:(QX9_GCAudioRoomAuctionBidderBgView_MY7 *)auctionView didShowUserInfoView:(int64_t)userId;

@end

@interface QX9_GCAudioRoomAuctionBidderBgView_MY7 : UIView

@property (nonatomic, weak) id<QX9_GCAudioRoomAuctionBidderBgViewDelegate_MY7> delegate;

///前三名竞拍位
@property (nonatomic, strong) GCAudioRoomPaipaiBidderView *biderView1;
@property (nonatomic, strong) GCAudioRoomPaipaiBidderView *biderView2;
@property (nonatomic, strong) GCAudioRoomPaipaiBidderView *biderView3;

///我出价背景
@property (nonatomic, strong) UIView *myPriceBgView;
///我出的价格
@property (nonatomic, strong) UILabel *myPriceLab;

@property (nonatomic, strong) QX9_GCAuctionModel_MY7 *auctionModel;

@property (nonatomic, strong,readonly) GCAuctionBidderModel *firstBidder;

@property (nonatomic, strong,readonly) UIImage *firstBiddersAvatar;

@end

