//
//  GCCoinRecordCell.m
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//

#import "QX9_GCCoinRecordCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import "TCYGCCommonDatabase.h"

@interface QX9_GCCoinRecordCell_MY7 ()

/// 标题
@property (nonatomic, strong) QX9_GCLinkLabel_MY7 * titleLab;

/// 时间
@property (nonatomic, strong) UILabel * timeLab;

/// 金币数
@property (nonatomic, strong) UILabel * coinNumLab;

/// 余额
@property (nonatomic, strong) UILabel * balanceLab;

        

@end


@implementation QX9_GCCoinRecordCell_MY7

- (void)setCellData:(GCCoinRecordItem *)data {

    [self titleLabShowWithData:data];
    self.timeLab.text = [NSDate timeWithTimestamp:data.time/1000 formate:@"HH:mm:ss"];
    
    if (data.coin>0) {
        self.coinNumLab.textColor = GCColor_Red;
    } else {
        self.coinNumLab.textColor = GCColorFromString(@"#56DA8B");
    }
    
    self.coinNumLab.text =  [NSString stringWithFormat:@"%@%lld金币",data.coin>0?@"+":@"",data.coin/100];
    
    self.balanceLab.text =  [NSString stringWithFormat:@"总余额:%lld金币",data.balance/100];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    
    [self.contentView addSubview:self.titleLab];
    self.titleLab.yyLabel.preferredMaxLayoutWidth = Screen_W - 110 - 16;
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(13);
        make.height.greaterThanOrEqualTo(@22);
        make.width.mas_equalTo(self.titleLab.yyLabel.preferredMaxLayoutWidth);
    }];
   
    
    [self.contentView addSubview:self.timeLab];
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab);
        make.top.equalTo(self.titleLab.mas_bottom).offset(6);
        make.bottom.offset(-13);
    }];
    
    [self.contentView addSubview:self.coinNumLab];
    [self.coinNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.bottom.equalTo(self.titleLab);
    }];
    
    [self.contentView addSubview:self.balanceLab];
    [self.balanceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.bottom.equalTo(self.timeLab);
    }];
   
    
    
    
}

/// 设置标题显示
/// @param data 数据
- (void)titleLabShowWithData:(GCCoinRecordItem *)data {
//    self.titleLab.text = data.receiverName?:@"这是显示来源内容";
    WeakSelf(self);
    
    switch (data.ct) {
        
        case GCCoinChangeType_getRedEnvelope: // 领取红包 增加
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"抢到%@%@的红包",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_task: // 完成任务 增加
        {
            [self.titleLab setText: [NSString stringWithFormat:@"%@奖励红包",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
        case GCCoinChangeType_recharge: // 充值 增加
        {
            [self.titleLab setText: [NSString stringWithFormat:@"充值%lld金币",data.coin/100] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
        case GCCoinChangeType_redEnvelopeRefund: // 红包退款 增加
        {
            [self.titleLab setText: [NSString stringWithFormat:@"红包剩余金币退回"] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
        case GCCoinChangeType_msgRefund: // 回复消息退款 增加
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"%@%@回复消息过期返还金币",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_airdropRefund: // 空头退款 增加
        {
            [self.titleLab setText: [NSString stringWithFormat:@"%@空投金币退回",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
            
        case GCCoinChangeType_nobleGive: // 购买贵族赠送 增加
        {
            [self.titleLab setText: [NSString stringWithFormat:@"购买%@贵族赠送%lld金币",data.extName,data.coin/100] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
        case GCCoinChangeType_sysGive: // 系统赠送
        {
            [self.titleLab setText: [NSString stringWithFormat:@"系统赠送"] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
            
           
            
        case GCCoinChangeType_sendMsg: // 发消息 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"给%@%@发消息扣金币",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_voice: // 语音 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"与%@%@语音通话%d分钟扣费",data.receiver.nickname,linkStr,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_video: // 视频 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"与%@%@视频通话%d分钟扣费",data.receiver.nickname,linkStr,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_giveSingleGift: // 单聊送礼 减少
        {
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"给%@%@赠送%@x%d",data.receiver.nickname,linkStr,giftModel.name,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_singleRedEnvelope: // 私聊红包 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"给%@%@发红包",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_groupTopMsg: // 群聊发置顶消息 减少
        {
            [self.titleLab setText: [NSString stringWithFormat:@"在%@发置顶消息扣费",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               
            }];
        }
            break;
        case GCCoinChangeType_giveGroupGift: // 群聊发礼物  减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"在聊天室给%@%@赠送%@x%d",data.receiver.nickname,linkStr,data.extName,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_groupRedEnvelope: // 群聊发红包 减少
        {
            [self.titleLab setText: [NSString stringWithFormat:@"在聊天室发红包"] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               
            }];
        }
            break;
        case GCCoinChangeType_groupAirdrop: // 群聊发空投 减少
        {
            [self.titleLab setText: [NSString stringWithFormat:@"在家族召唤了%@",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               
            }];
        }
            break;
        case GCCoinChangeType_guard: // 一键购买守护 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"一键守护%@%@扣除金币",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
            
        case GCCoinChangeType_like: //心动 减少
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"对%@%@心动 扣除%d金币",data.receiver.nickname,linkStr,abs(data.coin)/100] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_point2Coin: //积分兑换成金币 增加
        {
            [self.titleLab setText:[NSString stringWithFormat:@"积分兑换成金币"] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        case GCCoinChangeType_activity: //参与活动
        {
            [self.titleLab setText:[NSString stringWithFormat:@"在%@内参与活动扣费",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
            
        case GCCoinChangeType_energyGift:
        {
            [self.titleLab setText:@"金币购买礼物" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        
        case GCCoinChangeType_receiveJoinFamilyRedPack:
        {
            [self.titleLab setText:@"获得加入家族红包" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
            
        case GCCoinChangeType_fullJoinFamilyRedPack:
        {
            [self.titleLab setText:@"添加加入家族红包" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        case GCCoinChangeType_audioRoomSendGift: {
            
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"在语聊房给%@%@赠送%@x%d",data.receiver.nickname,linkStr,data.extName,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_playRoomAuction: {
//            在关系拍拍中 拍下了  用户昵称app id 的 拍拍内容 拍拍时效 付出礼物名 x礼物数量
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            NSString *linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            NSString *title = [NSString stringWithFormat:@"在关系拍拍中拍下了%@%@的%@付出%@x%d", data.receiver.nickname, linkStr, data.extName, giftModel.name,data.num];
            [self.titleLab setText:title linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
            
        case GCCoinChangeType_wct_giveWishGift: {
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            //给xxxx（xxx）赠送心愿单礼物xxx*1
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"给%@%@赠送心愿单礼物%@x%d",data.receiver.nickname,linkStr,giftModel.name,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_wct_refundWishGift: {
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            //给xxxx（xxx）赠送心愿单礼物xxx*1退回金币
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            if (giftModel.name == nil) {
                [self.titleLab setText: [NSString stringWithFormat:@"给%@%@赠送心愿单礼物x%d退回金币",data.receiver.nickname,linkStr,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                   //到用户详情
                    StrongSelf(self);
                    [self goUserDetailWithUserId:data.receiver.userId];
                }];
            }else{
                [self.titleLab setText: [NSString stringWithFormat:@"给%@%@赠送心愿单礼物%@x%d退回金币",data.receiver.nickname,linkStr,giftModel.name,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                   //到用户详情
                    StrongSelf(self);
                    [self goUserDetailWithUserId:data.receiver.userId];
                }];
            }
        }
            break;
        case GCCoinChangeType_wct_giveRealGift: {
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            //给xxxx（xxx）赠送实物礼物xxx*1
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"给%@%@赠送实物礼物%@x%d",data.receiver.nickname,linkStr,giftModel.name,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCCoinChangeType_wct_manualReduce: {
            [self.titleLab setText: [NSString stringWithFormat:@"%@",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
        case GCCoinChangeType_wct_manualInsert: {
            [self.titleLab setText: [NSString stringWithFormat:@"%@",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                
            }];
        }
            break;
            
        default: {
            [self.titleLab setText:@"其他" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
        
            }];
        }
            break;
    }
   
}
#pragma mark- Event
// 到用户详情
- (void)goUserDetailWithUserId:(int64_t)userId {
    
    !self.goUserInfoBlk?:self.goUserInfoBlk(userId);
    
}

#pragma mark- Getting


- (QX9_GCLinkLabel_MY7 *)titleLab {
    if (!_titleLab) {
        _titleLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(14) linkFont:GCFont_Regular(14) textColor:GCColor_Text1 textLinkColor:GCColor_Red];

    }
    return _titleLab;
}
        
 
- (UILabel *)timeLab {
    if (!_timeLab) {
        _timeLab = [[UILabel alloc] init];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(12);
    }
    return _timeLab;
}
        
 
- (UILabel *)coinNumLab {
    if (!_coinNumLab) {
        _coinNumLab = [[UILabel alloc] init];
        _coinNumLab.textColor = GCColor_Red;
        _coinNumLab.font = GCFont_GilroyBold(14);
    }
    return _coinNumLab;
}
        
 
- (UILabel *)balanceLab {
    if (!_balanceLab) {
        _balanceLab = [[UILabel alloc] init];
        _balanceLab.textColor = GCColor_Text4;
        _balanceLab.font = GCFont_Regular(12);
    }
    return _balanceLab;
}


@end
