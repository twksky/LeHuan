//
//  QX9_GCWithdrawRecordCell_MY7.m
//  GCMine
//
//  Created by Apple on 2023/6/8.
//

#import "QX9_GCWithdrawRecordCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCWithdrawRecordCell_MY7 ()

@property (nonatomic, strong)UILabel *moneyLb;

// 创建时间
@property (nonatomic, strong)UILabel *createTimeLb;

// 到账时间
@property (nonatomic, strong)UILabel *onAccountTimeLb;

@property (nonatomic, strong)UILabel *statusLb;




@end

@implementation QX9_GCWithdrawRecordCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.backgroundColor = UIColor.whiteColor;
        self.contentView.backgroundColor = UIColor.whiteColor;
        
        [self setupView];
    }
    return self;
}

- (void)setupView
{
    [self.contentView addSubview:self.moneyLb];
    [self.contentView addSubview:self.createTimeLb];
    [self.contentView addSubview:self.onAccountTimeLb];
    [self.contentView addSubview:self.statusLb];
    
    [self.moneyLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.width.equalTo(@(80));
        make.height.equalTo(@(30));
    }];
    
    
    [self.statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.width.equalTo(@(60));
        make.height.equalTo(@(30));
    }];
    
    [self.createTimeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(15);
        make.left.equalTo(self.moneyLb.mas_right);
        make.right.equalTo(self.statusLb.mas_left).offset(-10);
        make.height.equalTo(@(15));
    }];
    
    [self.onAccountTimeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.createTimeLb.mas_bottom).offset(5);
        make.left.equalTo(self.createTimeLb.mas_left);
        make.right.equalTo(self.createTimeLb.mas_right);
        make.height.equalTo(@(15));
    }];
    
    UIView *line = UIView.new;
    line.backgroundColor = GCColor_Line;
    [self.contentView addSubview:line];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView.mas_bottom);
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.height.equalTo(@(1));
    }];
}

#pragma mark - getter

- (UILabel *)moneyLb
{
    if(!_moneyLb){
        _moneyLb = UILabel.new;
        _moneyLb.textColor = GCColor_Red;
        _moneyLb.font = GCFont_GilroyBold(26);
    }
    return _moneyLb;
}

- (UILabel *)createTimeLb
{
    if(!_createTimeLb){
        _createTimeLb = UILabel.new;
        _createTimeLb.textColor = GCColor_Text1;
        _createTimeLb.font = GCFont_Regular(12);
    }
    return _createTimeLb;
}

- (UILabel *)onAccountTimeLb
{
    if(!_onAccountTimeLb){
        _onAccountTimeLb = UILabel.new;
        _onAccountTimeLb.textColor = GCColor_Text1;
        _onAccountTimeLb.font = GCFont_Regular(12);
    }
    return _onAccountTimeLb;
}


- (UILabel *)statusLb
{
    if(!_statusLb){
        _statusLb = UILabel.new;
        _statusLb.font = GCFont_Regular(14);
        _statusLb.textColor = [UIColor colorWithHexString:@"00c6ab"];
        
        _statusLb.textAlignment = NSTextAlignmentRight;
    }
    return _statusLb;
}

- (void)updateItem:(QX9_GCWithdrawRecordModel_MY7 *)model
{
    self.moneyLb.text = [NSString stringWithFormat:@"%@元",model.price];
    //self.moneyLb.text = [NSString stringWithFormat:@"%@元",@([model.price integerValue])];
    
    self.createTimeLb.text = [NSString stringWithFormat:@"提现时间: %@",model.createTime ?: @""];
    self.onAccountTimeLb.text = [NSString stringWithFormat:@"到账时间: %@",model.finishTime ?: @""];
    self.onAccountTimeLb.hidden = !(model.status == 21);
    //self.statusLb.text = [self recordStatus:model.status];
    self.statusLb.text = [model recordStatus];
}



@end
