//
//  GCRedPacketReceiveInfoCell.h
//  GCGift
//
//  Created by xqh on 2022/3/2.
//
// 查看大家手气界面 cell



#import <UIKit/UIKit.h>
#import "QX9_GCRedPacket_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRedPacketReceiveInfoCell_MY7 : UITableViewCell

@property (nonatomic, strong) UIImageView *avatar;
@property (nonatomic, strong) UILabel *nameLab;
@property (nonatomic, strong) UILabel *goldLab;
@property (nonatomic, strong) UIButton *luckBtn;

@property (nonatomic, strong) GCRedPacketReciver *reciver;

- (void)attachData:(GCRedPacketReciver *)reciver;


@end

NS_ASSUME_NONNULL_END
