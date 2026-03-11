//
//  GCWithdrawCashRecordHeader.m
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//

#import "TCYGCWithdrawCashRecordHeader.h"
#import <GCPublic/GCPublic.h>

@interface TCYGCWithdrawCashRecordHeader()
//图标
@property (nonatomic, strong) UIImageView *iconView;
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//表头悬接部分
@property (nonatomic, strong) UIView *bottomView;
//订单
@property (nonatomic, strong) UILabel *orderLabel;
//金额
@property (nonatomic, strong) UILabel *valueLabel;
//时间
@property (nonatomic, strong) UILabel *timeLabel;
//灰色背景
@property (nonatomic, strong) UIView *titleContentView;
@end

@implementation TCYGCWithdrawCashRecordHeader

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(34);
            make.top.mas_equalTo(10);
        }];
        [self.contentView addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.centerY.equalTo(self.titleLabel.mas_centerY);
            make.left.mas_equalTo(17);
        }];
        [self.contentView addSubview:self.bottomView];
        [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLabel.mas_bottom).offset(4);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(38);
        }];
        [self.bottomView addSubview:self.titleContentView];
        [self.titleContentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.mas_equalTo(5);
            make.right.mas_equalTo(-5);
            make.bottom.mas_equalTo(-1);
        }];
        [self.titleContentView addSubview:self.orderLabel];
        [self.orderLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(10);
        }];
        [self.titleContentView addSubview:self.valueLabel];
        [self.valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(158);
            make.centerY.mas_equalTo(0);
        }];
        [self.titleContentView addSubview:self.timeLabel];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(211);
            make.centerY.mas_equalTo(0);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadWithType:(GCWithdrawCashHeaderType)type {
    if (type == GCWithdrawCashHeaderTypeSuccess) {
        self.iconView.image = [GCMineModuleService imageNamed:@"income_withdraw_success"];
        self.titleLabel.text = @"兑换成功";
        self.titleLabel.textColor = GCColorFromString(@"#56DA8B");
    } else if (type == GCWithdrawCashHeaderTypeFail) {
        self.iconView.image = [GCMineModuleService imageNamed:@"income_withdraw_fail"];
        self.titleLabel.text = @"兑换失败";
        self.titleLabel.textColor = GCColor_Red;
    }
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(14);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 283, 38)];
        _bottomView.backgroundColor = UIColor.whiteColor;
        [_bottomView roundCornerRadius:@[@10,@0,@0,@10]];
    }
    return _bottomView;
}

- (UILabel *)orderLabel {
    if (!_orderLabel) {
        _orderLabel = [[UILabel alloc] init];
        _orderLabel.font = GCFont_Regular(12);
        _orderLabel.textColor = GCColor_Text1;
        _orderLabel.textAlignment = NSTextAlignmentLeft;
        _orderLabel.text = @"单号";
    }
    return _orderLabel;
}

- (UILabel *)valueLabel {
    if (!_valueLabel) {
        _valueLabel = [[UILabel alloc] init];
        _valueLabel.font =  GCFont_Regular(12);
        _valueLabel.textColor = GCColor_Text1;
        _valueLabel.textAlignment = NSTextAlignmentLeft;
        _valueLabel.text = @"金额";
    }
    return _valueLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font =  GCFont_Regular(12);
        _timeLabel.textColor = GCColor_Text1;
        _timeLabel.textAlignment = NSTextAlignmentLeft;
        _timeLabel.text = @"时间";
    }
    return _timeLabel;
}

- (UIView *)titleContentView {
    if (!_titleContentView) {
        _titleContentView = [[UIView alloc] init];
        _titleContentView.backgroundColor = GCColorFromString(@"#F4F5F7");
        _titleContentView.layer.masksToBounds = YES;
        _titleContentView.layer.cornerRadius = 6;
    }
    return _titleContentView;
}

@end
