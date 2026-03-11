//
//  GCRedpacketMessageTableViewCell.m
//  GCIM
//
//  Created by 轻风 on 2022/1/28.
//

#import "QX9_GCRedpacketMessageTableViewCell_MY7.h"
#import <GCPublic/MWDataSync+Extension.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCRedpacketMessageTableViewCell_MY7 ()
///红包icon
@property (nonatomic, strong) UIImageView *iconImgV;
///标题
@property (nonatomic, strong) UILabel *titleLab;
///状态描述
@property (nonatomic, strong) UILabel *statusLab;
///左下角lab
@property (nonatomic, strong) UILabel *bottomLeftLab;

@end

typedef NS_ENUM(NSUInteger, GCBoxViewRedPacketImageType) {
    GCBoxViewRedPacketImageTypeSenderNomal, ///<发送者，正常
    GCBoxViewRedPacketImageTypeSenderRecived,///<发送者，已经领取
    GCBoxViewRedPacketImageTypeReciverNomal,
    GCBoxViewRedPacketImageTypeReciverRecived,
};
@implementation QX9_GCRedpacketMessageTableViewCell_MY7


static UIImage *redPacketImageSenderNomal;
static UIImage *redPacketImageSenderRecived;
static UIImage *redPacketImageReciverNomal;
static UIImage *redPacketImageReciverRecived;

/// 红包气泡背景图片
+ (UIImage *)boxViewRedPacketImageType:(GCBoxViewRedPacketImageType)type {

    NSArray *cornerRadius = @[@8,@8,@8,@8];
//    if (type == GCBoxViewRedPacketImageTypeReciverNomal || type == GCBoxViewRedPacketImageTypeReciverRecived) {
//        cornerRadius = @[@4,@8,@8,@8];
//    }
    UIColor *bgColor = GCColorFromString(@"#FFA547");
    if (type == GCBoxViewRedPacketImageTypeSenderRecived || type == GCBoxViewRedPacketImageTypeReciverRecived) {
        bgColor = GCColorFromString(@"#F2BA7E");
    }
    switch (type) {
        case GCBoxViewRedPacketImageTypeSenderNomal:
            if (redPacketImageSenderNomal) return redPacketImageSenderNomal;
            break;
        case GCBoxViewRedPacketImageTypeSenderRecived:
            if (redPacketImageSenderRecived) return redPacketImageSenderRecived;
            break;
        case GCBoxViewRedPacketImageTypeReciverNomal:
            if (redPacketImageReciverNomal) return redPacketImageReciverNomal;
            break;
        case GCBoxViewRedPacketImageTypeReciverRecived:
            if (redPacketImageReciverRecived) return redPacketImageReciverRecived;
            break;
    }
    
    UIImage * _boxImg;
    _boxImg = [UIImage mwui_imageWithColor:bgColor size:CGSizeMake(46, 46) cornerRadius:cornerRadius];
    _boxImg = [_boxImg resizableImageWithCapInsets:UIEdgeInsetsMake(18, 18, 18, 18)];
    switch (type) {
        case GCBoxViewRedPacketImageTypeSenderNomal:
            redPacketImageSenderNomal = _boxImg;
            break;
        case GCBoxViewRedPacketImageTypeSenderRecived:
            redPacketImageSenderRecived = _boxImg;
            break;
        case GCBoxViewRedPacketImageTypeReciverNomal:
            redPacketImageReciverNomal = _boxImg;
            break;
        case GCBoxViewRedPacketImageTypeReciverRecived:
            redPacketImageReciverRecived = _boxImg;
            break;
    }
    return _boxImg;
}


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {

        UIView *line = [UIView new];
        line.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:.2];
        [self.boxView addSubview:line];
        
        [line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(12);
            make.right.offset(-12);
            make.bottom.offset(-24);
            make.width.mas_equalTo(202.0);
            make.height.mas_equalTo(.5);
        }];
            
        
        _iconImgV = [UIImageView new];
        _iconImgV.image = [GCIMModuleService imageNamed:@"im_chat_message_redpacket"];
        [self.boxView addSubview:_iconImgV];
        
        _titleLab = [UILabel new];
        _titleLab.font = GCFont_Regular(16);
        _titleLab.textColor = UIColor.whiteColor;
        _titleLab.text = @"恭喜发财，大吉大利";
        [self.boxView addSubview:_titleLab];
        
        _bottomLeftLab = [UILabel new];
        _bottomLeftLab.text = [NSString stringWithFormat:@"%@红包",kAppName];
        _bottomLeftLab.textColor = [UIColor.whiteColor colorWithAlphaComponent:.6];
        _bottomLeftLab.font = GCFont_Regular(12);
        [self.boxView addSubview:_bottomLeftLab];
        
        [self.boxView bringSubviewToFront:line];
        
        [_iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(12);
            make.top.offset(12);
            make.width.mas_equalTo(27);
            make.height.mas_equalTo(36);
        }];
        
        [_titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(_iconImgV.mas_right).offset(17);
            make.top.offset(12);
            make.right.offset(-6);
            make.height.mas_equalTo(22);
        }];
        
        [_bottomLeftLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(12);
            make.top.equalTo(line.mas_bottom);
            make.height.mas_equalTo(22);
        }];
        
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    // 更新状态
    [self updateStatusWithContent:data.content];
    
    // 监听
    [self addObserves];

}

- (void)updateStatusWithContent:(GCRedPacketMessageContent *)content {
    if (!content) content = self.data.content;

    if (content.reciveCoin > 0) {
        content.status = GCRedPacketStatus_Recived;
    }
    
    GCBoxViewRedPacketImageType imgType = GCBoxViewRedPacketImageTypeSenderNomal;
    if (self.data.isSender) {
        if (content.status == GCRedPacketStatus_Normal || content.status == GCRedPacketStatus_None) {
            imgType = GCBoxViewRedPacketImageTypeSenderNomal;
        } else {
            imgType = GCBoxViewRedPacketImageTypeSenderRecived;
        }
    } else {
        if (content.status == GCRedPacketStatus_Normal || content.status == GCRedPacketStatus_None) {
            imgType = GCBoxViewRedPacketImageTypeReciverNomal;
        } else {
            imgType = GCBoxViewRedPacketImageTypeReciverRecived;
        }
    }
    self.boxView.image = [QX9_GCRedpacketMessageTableViewCell_MY7 boxViewRedPacketImageType:imgType];

    self.titleLab.text = content.attach;
    switch (content.status) {
        case GCRedPacketStatus_Normal:
        case GCRedPacketStatus_None:
            self.statusLab.text = nil;
            break;
        case GCRedPacketStatus_Done:
            self.statusLab.text = @"已抢光";
            break;
        case GCRedPacketStatus_Recived:
            self.statusLab.text = @"已领取";
            break;
        case GCRedPacketStatus_Expired:
            self.statusLab.text = @"已过期";
            break;
        default:
            break;
    }
}

- (void)addObserves {
    [super addObserves];
    GCRedPacketMessageContent *content = self.data.content;
    __weak typeof(self) weakSelf = self;
    [MWDataSync removeSyncObject:content];
    [MWDataSync addObserver:self object:content syncBlock:^(id object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf updateStatusWithContent:object];
        });
    }];

}

#pragma mark - lazy

- (UILabel *)statusLab {
    if (!_statusLab) {
        _statusLab = [UILabel new];
        _statusLab.textColor = [UIColor.whiteColor colorWithAlphaComponent:.6];
        _statusLab.font = GCFont_Regular(12);
        [self.boxView addSubview:_statusLab];
        [_statusLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.titleLab.mas_left);
            make.top.equalTo(self.titleLab.mas_bottom);
        }];
    }
    return _statusLab;
}

@end
