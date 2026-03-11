//
//  GCHotChatEnergyRecordTableViewCell.m
//  GCIM
//
//  Created by pst on 2022/4/13.
//

#import "QX9_GCHotChatEnergyRecordTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatEnergyRecordModel_MY7.h"

@interface QX9_GCHotChatEnergyRecordTableViewCell_MY7()
/* name */
@property(nonatomic,strong)UILabel *nameLab;
/* 价格 */
@property(nonatomic,strong)UILabel *priceLab;
/* 日期时间 */
@property(nonatomic,strong)UILabel *dateLab;
/* 分割线 */
@property(nonatomic,strong)UIView *lineView;
@end

@implementation QX9_GCHotChatEnergyRecordTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data

// data
-(void)setDataWithModel:(QX9_GCHotChatEnergyRecordModel_MY7 *)model{
    /*
     合成能量
     给(12323144)送出守护消耗能量
     给(12323144)拨打999:99语音消耗能量
     给(12323144)拨打999:99视频消耗能量
     */
    // 消费名称
    switch (model.energyChangeType) {
        case GCEnergyChangeTypeSynthesis:
        {
            self.nameLab.text = @"合成能量";
        }
            break;
        case GCEnergyChangeTypeGuard:
        {
            self.nameLab.text = [NSString stringWithFormat:@"给(%@)送出守护消耗能量",model.targetAccount];
        }
            break;
        case GCEnergyChangeTypeVoiceCall:
        {
            self.nameLab.text = [NSString stringWithFormat:@"给(%@)拨打%lld分钟语音消耗能量",model.targetAccount,model.duration];
        }
            break;
        case GCEnergyChangeTypeVideoCall:
        {
            self.nameLab.text = [NSString stringWithFormat:@"给(%@)拨打%lld分钟视频消耗能量",model.targetAccount,model.duration];
        }
            break;
        default:
            break;
    }
    // 消费金额
    self.priceLab.textColor = model.energyChangeType == GCEnergyChangeTypeSynthesis ? GCColorFromString(@"FFDF6F") : GCColorFromStringA(@"FFFFFF", 0.4);
    self.priceLab.text = [NSString stringWithFormat:@"%@%lld",model.energyChangeType == GCEnergyChangeTypeSynthesis ? @"+" : @"",model.energy/100];
    // 消费时间
    self.dateLab.text = [NSDate stringYYMDHMSFromTimeInterval:model.creatTime];
}

#pragma mark - UI

-(void)configSubview{
    
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    // 消费的名称
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(26);
        make.top.mas_equalTo(13);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(208);
    }];
    // 消费价值
    [self.contentView addSubview:self.priceLab];
    [self.priceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-26);
        make.centerY.equalTo(self.nameLab.mas_centerY);
        make.height.mas_equalTo(22);
        make.left.greaterThanOrEqualTo(self.nameLab.mas_right).mas_offset(6);
    }];
    // 消费时间
    [self.contentView addSubview:self.dateLab];
    [self.dateLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_left);
        make.top.equalTo(self.nameLab.mas_bottom).mas_offset(6);
        make.height.mas_equalTo(16);
        make.right.mas_equalTo(-26);
    }];
    // 分割线
    [self.contentView addSubview:self.lineView];
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(26);
        make.right.mas_equalTo(-26);
        make.top.equalTo(self.dateLab.mas_bottom).mas_offset(12);
        make.height.mas_equalTo(0.5);
    }];
}

#pragma mark - lazy

-(UILabel *)nameLab{
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.textColor = UIColor.whiteColor;
        _nameLab.font = GCFont_Regular(12);
    }
    return _nameLab;
}
-(UILabel *)priceLab{
    if (!_priceLab) {
        _priceLab = [UILabel new];
        _priceLab.textColor = GCColorFromStringA(@"FFFFFF", 0.4);// 加：FFDF6F
        _priceLab.font = GCFont_GilroyBold(14);
        _priceLab.textAlignment = 2;
    }
    return _priceLab;
}
-(UILabel *)dateLab{
    if (!_dateLab) {
        _dateLab = [UILabel new];
        _dateLab.textColor = GCColorFromStringA(@"FFFFFF", 0.4);
        _dateLab.font = GCFont_Regular(12);
    }
    return _dateLab;
}
-(UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColorFromStringA(@"FFFFFF", 0.05);
    }
    return _lineView;
}
@end
