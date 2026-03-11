//
//  GCAudioRoomPaipaiBidderView.h
//  GCRoom
//
//  Created by xqh on 2022/6/21.
//
// 拍拍房 -前三名 单个头像 举牌数

#import <UIKit/UIKit.h>
#import "QX9_GCAuctionModel_MY7.h"

@interface GCAudioRoomPaipaiBidderView : UIView

@property (nonatomic, strong ,readonly) GCAuctionBidderModel *bidder;

@property (nonatomic, strong ,readonly) UIImage *bidderAvatarImg;

- (void)attachDataWithUser:(GCAuctionBidderModel *)bidder;

@end

