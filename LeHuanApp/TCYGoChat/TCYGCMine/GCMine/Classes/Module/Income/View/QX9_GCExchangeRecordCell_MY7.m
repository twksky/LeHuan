//
//  GCExchangeRecordCell.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCExchangeRecordCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import "TCYGCCommonDatabase.h"

@interface QX9_GCExchangeRecordCell_MY7 ()

/// 标题
@property (nonatomic, strong) QX9_GCLinkLabel_MY7 * titleLab;

/// 时间
@property (nonatomic, strong) UILabel * timeLab;

/// 金币数
@property (nonatomic, strong) UILabel * coinNumLab;

/// 余额
@property (nonatomic, strong) UILabel * balanceLab;

        

@end


@implementation QX9_GCExchangeRecordCell_MY7

- (void)setCellData:(QX9_GCPointRecordItem_MY7 *)data {
    [self titleLabShowWithData:data];
    self.timeLab.text = [NSDate timeWithTimestamp:data.time/1000 formate:@"HH:mm:ss"];
    
//    if (data.point>0) {
//        self.coinNumLab.textColor = GCColor_Red;
//    } else {
//        self.coinNumLab.textColor = GCColorFromString(@"#56DA8B");
//    }
//
//    self.coinNumLab.text =  [NSString stringWithFormat:@"%@%@积分",data.point>0?@"+":@"",[NSString gc_pointStringWithPoint:data.point]];
//
//    self.balanceLab.text =  [NSString stringWithFormat:@"余额:%@积分",[NSString gc_pointStringWithPoint:data.balance]];
    
    
    if ([data.showPoint floatValue]>0) {
        self.coinNumLab.textColor = GCColor_Red;
    } else {
        self.coinNumLab.textColor = GCColorFromString(@"#56DA8B");
    }
    self.coinNumLab.text =  [NSString stringWithFormat:@"%@%@积分",([data.showPoint floatValue] > 0)?@"+":@"",data.showPoint];
    
    self.balanceLab.text =  [NSString stringWithFormat:@"余额:%@积分",data.showBalance];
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
- (void)titleLabShowWithData:(QX9_GCPointRecordItem_MY7 *)data {
//    self.titleLab.text = data.receiverName?:@"这是显示来源内容";
    WeakSelf(self);
    
  
    switch (data.pt) {
        
        case GCPointChangeType_singleMsg: // 单聊消息
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"回复%@%@的消息获得积分",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_singleVoiceCall: // 语音通话
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"与%@%@语音通话%d分钟奖励",data.receiver.nickname,linkStr,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_singleVideoCall: // 视频通话
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"与%@%@视频通话%d分钟奖励",data.receiver.nickname,linkStr,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_singleGift: // 单聊礼物
        {
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获%@%@赠送的%@x%d",data.receiver.nickname,linkStr,NoneNullString(giftModel.name),data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_groupGift: // 群礼物
        case GCPointChangeType_audioRoomRecGift:
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获%@%@赠送的%@x%d",data.receiver.nickname,linkStr,NoneNullString(data.extName),data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_groupAirdrop: // 空投
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获%@%@赠送的空投礼物%@x%d",data.receiver.nickname,linkStr,NoneNullString(data.extName),data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_guard: // 守护收益
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"获得%@%@的一键守护",data.receiver.nickname,linkStr] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_cupid: // 爱神连线的系统礼物
        {
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获爱神牵线%@%@赠送的%@x%d",data.receiver.nickname,linkStr,data.extName,data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_femaleTask: //女性任务
        {
            [self.titleLab setText: [NSString stringWithFormat:@"%@奖励红包",data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
              
            }];
        }
            break;
        case GCPointChangeType_withdrawalsFail: // 提现 失败退回
        {
            [self.titleLab setText: [NSString stringWithFormat:@"提现失败，积分退回"] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
              
            }];
        }
            break;
        case GCPointChangeType_withdrawals: // 提现 减少
        {
            NSString *linkStr = @"";
            NSString *text = @"";
            if (data.recordStatus == GCWithdrawStatusSuccessPayment) {
                linkStr = @"兑换详情";
                text = [NSString stringWithFormat:@"兑换%@元扣除积分，兑换详情",data.extName];
            } else {
                text = [NSString stringWithFormat:@"兑换%@元扣除积分",data.extName];
            }
            [self.titleLab setText:text linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                !weakself.showRecordDetailHandler ?: weakself.showRecordDetailHandler(data.recordId);
            }];
        }
            break;
        case GCPointChangeType_point2Coin: // 积分兑换金币 减少
        {
            
            [self.titleLab setText: [NSString stringWithFormat:@"花费%.2f积分兑换%@",fabsf([data.showPoint floatValue]),data.extName] linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
              
            }];
        }
            break;
        case GCPointChangeType_memberConsume: {
            [self.titleLab setText:@"团队成员消费提成" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        case GCPointChangeType_playRoomAuction:
        {
            //在关系拍拍中被 用户昵称app id 拍下 拍拍内容 拍拍时效 获得 礼物名称x礼物数量
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            NSString *linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            NSString *title = [NSString stringWithFormat:@"在关系拍拍中被%@%@拍下%@获得%@x%d", data.receiver.nickname, linkStr, data.extName, giftModel.name, data.num];
            [self.titleLab setText:title linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
            
        case GCPointChangeType_SystemSend:{
            
            NSString *title = data.extName ?: @"系统赠送";
            [self.titleLab setText:title linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
            
        case GCPointChangeType_ViolationPoint:{
            
            NSString *title = data.extName ?: @"违规积分扣除";
            [self.titleLab setText:title linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        case GCPointChangeType_pct_activity:{
            
            NSString *title = data.extName ?: @"";
            [self.titleLab setText:title linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            }];
        }
            break;
        case GCPointChangeType_pct_wishGiftPoint:{
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            //收获xxxx（xxx）赠送的心愿单礼物xxx*1
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获%@%@赠送的心愿单礼物%@x%d",data.receiver.nickname,linkStr,NoneNullString(giftModel.name),data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
        case GCPointChangeType_pct_realGiftPoint:{
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:data.recordId.longLongValue];
            //积分清单：收获xxxx（xxx）赠送的实物礼物xxx*1
            NSString * linkStr =  [NSString stringWithFormat:@"(%@)",data.receiver.account];
            [self.titleLab setText: [NSString stringWithFormat:@"收获%@%@赠送的实物礼物%@x%d",data.receiver.nickname,linkStr,NoneNullString(giftModel.name),data.num] linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
               //到用户详情
                StrongSelf(self);
                [self goUserDetailWithUserId:data.receiver.userId];
            }];
        }
            break;
                   
        default: {
            [self.titleLab setText:@"其他" linkStr:@"" hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
        
            }];
        }
            break;
    }
    
    NSString *cont = self.titleLab.yyLabel.text;
    [self.titleLab.yyLabel setText:[NSString stringWithFormat:@"%@%@",data.servName,cont]];
   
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

