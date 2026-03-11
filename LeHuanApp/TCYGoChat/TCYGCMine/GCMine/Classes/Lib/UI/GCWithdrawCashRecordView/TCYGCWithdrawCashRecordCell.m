//
//  GCWithdrawCashRecordCell.m
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//

#import "TCYGCWithdrawCashRecordCell.h"
#import <GCPublic/GCPublic.h>

@interface TCYGCWithdrawCashRecordCell()
//背景内容
@property (nonatomic, strong) UIView *bgView;
//订单号
@property (nonatomic, strong) UILabel *orderNumLabel;
//金额
@property (nonatomic, strong) UILabel *valueLabel;
//时间
@property (nonatomic, strong) UILabel *timeLabel;
//竖线1
@property (nonatomic, strong) UIView *vLine1;
//竖线2
@property (nonatomic, strong) UIView *vLine2;
//横线
@property (nonatomic, strong) UIView *hLine;

@end

@implementation TCYGCWithdrawCashRecordCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.top.bottom.mas_equalTo(0);
        }];
        [self.bgView addSubview:self.vLine1];
        [self.vLine1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(1);
            make.left.mas_equalTo(146);
            make.right.mas_equalTo(-136);
            make.top.bottom.mas_equalTo(0);
        }];
        
        [self.bgView addSubview:self.vLine2];
        [self.vLine2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(1);
            make.left.mas_equalTo(203);
            make.right.mas_equalTo(-79);
            make.top.bottom.mas_equalTo(0);
        }];
        [self.bgView addSubview:self.hLine];
        [self.hLine mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(1);
            make.left.mas_equalTo(5);
            make.right.mas_equalTo(-5);
            make.bottom.mas_equalTo(0);
        }];
        
        [self.bgView addSubview:self.orderNumLabel];
        [self.orderNumLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(15);
            make.top.mas_equalTo(10);
            make.bottom.mas_equalTo(-10);
            make.right.equalTo(self.vLine1.mas_left).offset(-15);
        }];
        [self.contentView addSubview:self.valueLabel];
        [self.valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.vLine1.mas_right).offset(10);
            make.right.equalTo(self.vLine2.mas_left).offset(-10);
            make.top.mas_equalTo(10);
            make.bottom.mas_lessThanOrEqualTo(-10);
        }];
        [self.contentView addSubview:self.timeLabel];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(10);
            make.bottom.mas_lessThanOrEqualTo(-10);
            make.left.equalTo(self.vLine2.mas_right).offset(10);
            make.right.mas_equalTo(-10);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithOrderNum:(NSString *)orderNum
                         value:(NSString *)value
                          time:(NSString *)time
                        isLast:(BOOL)isLast {
    self.orderNumLabel.text = orderNum;
    self.valueLabel.text = value;
    self.timeLabel.text = time;
    self.hLine.hidden = isLast;
    if (isLast) {
        [self.bgView roundCornerRadius:@[@0,@10,@10,@0]];
    } else {
        [self.bgView roundCornerRadius:@[@0,@0,@0,@0]];
    }
}

#pragma mark - Getter

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 283, 56)];
        _bgView.backgroundColor = UIColor.whiteColor;
    }
    return _bgView;
}

- (UILabel *)orderNumLabel {
    if (!_orderNumLabel) {
        _orderNumLabel = [[UILabel alloc] init];
        _orderNumLabel.font = GCFont_Regular(11);
        _orderNumLabel.textColor = GCColor_Text1;
        _orderNumLabel.numberOfLines = 2;
        _orderNumLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _orderNumLabel;
}

- (UILabel *)valueLabel {
    if (!_valueLabel) {
        _valueLabel = [[UILabel alloc] init];
        _valueLabel.font =  GCFont_Regular(11);
        _valueLabel.textColor = GCColor_Text1;
        _valueLabel.numberOfLines = 2;
        _valueLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _valueLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = GCFont_Regular(11);
        _timeLabel.textColor = GCColor_Text1;
        _timeLabel.textAlignment = NSTextAlignmentLeft;
        _timeLabel.numberOfLines = 2;
    }
    return _timeLabel;
}

- (UIView *)vLine1 {
    if (!_vLine1) {
        _vLine1 = [[UIView alloc] init];
        _vLine1.backgroundColor = GCColorFromString(@"#F4F5F7");
    }
    return _vLine1;
}

- (UIView *)vLine2 {
    if (!_vLine2) {
        _vLine2 = [[UIView alloc] init];
        _vLine2.backgroundColor = GCColorFromString(@"#F4F5F7");
    }
    return _vLine2;
}

- (UIView *)hLine {
    if (!_hLine) {
        _hLine = [[UIView alloc] init];
        _hLine.backgroundColor = GCColorFromString(@"#F4F5F7");
    }
    return _hLine;
}

@end
