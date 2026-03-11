//
//  GCAudioRoomAuctionGuestView.h
//  GCRoom
//
//  Created by xqh on 2022/6/22.
//
// 拍拍房-嘉宾位


#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserAvatarView.h>



@class QX9_GCAudioRoomAuctionGuestView_MY7,GCRoomMicModel,QX9_GCAuctionModel_MY7;
@protocol GCAudioRoomAuctionGuestViewDelegate <NSObject>

/// 点击嘉宾位
/// @param view view
/// @param guest 嘉宾 可能为空
- (void)auctionGuestView:(QX9_GCAudioRoomAuctionGuestView_MY7 *)view didSelectGuest:(GCUserModel *)guest;

@end


@interface QX9_GCAudioRoomAuctionGuestView_MY7 : UIView

@property (nonatomic, weak) id<GCAudioRoomAuctionGuestViewDelegate> delegate;

@property (nonatomic, strong) GCRoomMicModel *guest;

@property (nonatomic, strong) QX9_GCAuctionModel_MY7 *auctionModel;

@property (nonatomic, strong,readonly) UIImage *guestAvatarImg;



@end

