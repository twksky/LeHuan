//
//  GCChatSettingCheckCell.m
//  GCIM
//
//  Created by xqh on 2022/2/22.
//

#import "QX9_GCChatSettingCheckCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCChatSettingCheckCell_MY7 ()

//cellitem
@property (nonatomic, strong) GCChatSettingSwitchCellItem *item;
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;
//开关
@property (nonatomic, strong) UIButton *circleBtn;
@end

@implementation QX9_GCChatSettingCheckCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.contentView addSubview:self.cTitleLabel];
        [self.contentView addSubview:self.circleBtn];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-50);
        }];
        [self.circleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 22));
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCChatSettingCellItem_MY7 *)item {
    _item = (GCChatSettingSwitchCellItem *)item;
    self.cTitleLabel.text = item.cTitle;
    [self.circleBtn setSelected:self.item.state];
}


#pragma mark - Getter

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.font = GCFont_Regular(16);
    }
    return _cTitleLabel;
}

- (UIButton *)circleBtn {
    if (!_circleBtn) {
        _circleBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        [_circleBtn setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
        [_circleBtn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
        _circleBtn.userInteractionEnabled = NO;
    }
    return _circleBtn;
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    if (selected) {
        if (self.circleBtn.isSelected) {
            return;
        }
        self.circleBtn.selected = !self.circleBtn.isSelected;
        !self.item.switchChangeHandler ?: self.item.switchChangeHandler(self.circleBtn.isSelected);
    }
    // Configure the view for the selected state
}

@end
