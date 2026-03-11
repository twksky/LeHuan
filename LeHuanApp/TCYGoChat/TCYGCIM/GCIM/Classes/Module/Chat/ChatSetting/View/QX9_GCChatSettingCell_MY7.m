//
//  GCChatSettingCell.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/17.
//

#import "QX9_GCChatSettingCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>


@interface QX9_GCChatSettingCell_MY7 ()
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;

@property (nonatomic, strong) UILabel *descLab;

//指示图标
@property (nonatomic, strong) UIImageView *indicatorView;
//cellitem
@property (nonatomic, strong) QX9_GCChatSettingCellItem_MY7 *item;
@end
@implementation QX9_GCChatSettingCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
//        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.contentView addSubview:self.cTitleLabel];
        [self.contentView addSubview:self.indicatorView];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-50);
        }];
        [self.cTitleLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [self.indicatorView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 22));
        }];
//        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellClickAction)];
//        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

- (void)reloadCellWithItem:(QX9_GCChatSettingCellItem_MY7 *)item {
    _item = item;
    self.cTitleLabel.text = item.cTitle;
    self.cTitleLabel.textColor = item.titleColor ? item.titleColor : GCColor_Text1;
    if (item.desc.length) {
        self.descLab.text = item.desc;
    } else {
        _descLab.text = nil;
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
    if (selected) {
        !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
    }

}

- (void)cellClickAction {
    self.contentView.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.contentView.backgroundColor = UIColor.clearColor;
    });
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}

#pragma mark - Getter


- (UILabel *)descLab {
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text4;
        _descLab.font = GCFont_Regular(16);
        [self.contentView addSubview:_descLab];
        [_descLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.indicatorView.mas_left);
            make.centerY.equalTo(self.cTitleLabel.mas_centerY);
        }];
    }
    return _descLab;
}

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.font = GCFont_Regular(16);
    }
    return _cTitleLabel;
}
        
- (UIImageView *)indicatorView {
    if (!_indicatorView) {
        _indicatorView = [[UIImageView alloc] init];
        _indicatorView.image = [GCIMModuleService imageNamed:@"setting_icon_next_gray"];
    }
    return _indicatorView;
}

@end
