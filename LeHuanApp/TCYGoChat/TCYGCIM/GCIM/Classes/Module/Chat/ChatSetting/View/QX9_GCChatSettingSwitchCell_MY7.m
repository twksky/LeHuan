//
//  GCChatSettingSwitchCell.m
//  GCIM-GCIM
//
//  Created by HuanZheng on 2022/1/17.
//

#import "QX9_GCChatSettingSwitchCell_MY7.h"
#import "QX9_GCChatSettingCellInterface_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCChatSettingSwitchCell_MY7 ()
//cellitem
@property (nonatomic, strong) GCChatSettingSwitchCellItem *item;
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;
///描述
@property (nonatomic, strong) UILabel *desLab;
//开关
@property (nonatomic, strong) UISwitch *cSwitch;
@end

@implementation QX9_GCChatSettingSwitchCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-50);
        }];
        [self.cSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(56, 25));
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCChatSettingCellItem_MY7 *)item {
    _item = (GCChatSettingSwitchCellItem *)item;
    self.cTitleLabel.text = item.cTitle;
    [self.cSwitch setOn:self.item.state];
    if (item.desc.length) {
        self.desLab.text = item.desc;
        _desLab.hidden = NO;
    } else {
        if (_desLab) {
            _desLab.hidden = YES;
        }
    }
}

//开关状态改变事件
- (void)stateChange:(UISwitch *)sender {
    !self.item.switchChangeHandler ?: self.item.switchChangeHandler(sender.on);
}

#pragma mark - Getter

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.font = GCFont_Regular(16);
        [self.contentView addSubview:_cTitleLabel];
    }
    return _cTitleLabel;
}

- (UISwitch *)cSwitch {
    if (!_cSwitch) {
        _cSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
        _cSwitch.tintColor = [UIColor colorWithHexString:@"#787880" alpha:0.16];
        _cSwitch.onTintColor = [UIColor colorWithHexString:@"#F53A67"];
        [_cSwitch addTarget:self action:@selector(stateChange:) forControlEvents:UIControlEventValueChanged];
        [self.contentView addSubview:_cSwitch];
    }
    return _cSwitch;
}

- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [UILabel new];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
        [self.contentView addSubview:_desLab];
        
        [_desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.cSwitch.mas_left).offset(-10);
            make.centerY.equalTo(self.cSwitch.mas_centerY);
        }];
    }
    return _desLab;
}

@end
