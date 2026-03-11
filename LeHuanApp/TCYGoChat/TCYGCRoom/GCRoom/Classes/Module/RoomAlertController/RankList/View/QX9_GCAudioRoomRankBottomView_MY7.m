//
//  GCAudioRoomRankBottomView.m
//  GCRoom
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRoomRankBottomView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCAudioRoomRankBottomView_MY7 ()
//第一名图标
@property (nonatomic, strong) UIImageView *champView;
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名次
@property (nonatomic, strong) UILabel *numberLabel;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//数值
@property (nonatomic, strong) UILabel *valueLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmView;
//贵族
@property (nonatomic, strong) UIImageView *nobleView;
//分割线
@property (nonatomic, strong) UIView *lineView;

@end

@implementation QX9_GCAudioRoomRankBottomView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        [self addSubview:self.champView];
        [self.champView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(22);
            make.size.mas_equalTo(CGSizeMake(22, 16));
            make.left.mas_equalTo(16);
        }];
        [self addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(48);
            make.size.mas_equalTo(CGSizeMake(32, 32));
            make.top.mas_equalTo(14);
        }];
        [self addSubview:self.numberLabel];
        [self.numberLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(17);
            make.left.mas_equalTo(5);
            make.width.mas_equalTo(38);
            make.height.mas_equalTo(22);
        }];
        [self addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarView.mas_right).offset(10);
            make.top.mas_equalTo(14);
            make.right.mas_lessThanOrEqualTo(-70);
            make.height.mas_equalTo(18);
        }];
        [self addSubview:self.valueLabel];
        [self.valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(18);
            make.top.mas_equalTo(21);
        }];
        [self addSubview:self.sexAgeView];
        [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLabel.mas_left);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
        }];
        [self addSubview:self.charmView];
        [self.charmView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).offset(4);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        [self addSubview:self.nobleView];
        [self.nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(14, 14));
            make.left.equalTo(self.charmView.mas_right).offset(4);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        [self addSubview:self.lineView];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.mas_equalTo(0);
            make.height.mas_equalTo(0.5);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 刷新cell
- (void)refreshWtihViewModel:(QX9_GCAudioRoomRankTableViewCellItem_MY7 *)viewModel {
    _viewModel = viewModel;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(viewModel.avatarUrl)] placeholderImage:PlaceholderImage_UserAvatar];
    self.champView.hidden = viewModel.rank != 1;
    self.numberLabel.hidden = viewModel.rank == 1;
    self.numberLabel.text = viewModel.rank == 0 ? @"-" : @(viewModel.rank).stringValue;
    self.nameLabel.text = viewModel.nickName;
    if (![viewModel.value containsString:@"万"] && viewModel.value.intValue == 0) {
        self.valueLabel.text = @"暂未上榜";
        self.valueLabel.textColor = GCColor_Text4;
    } else {
        self.valueLabel.text = viewModel.value;
        self.valueLabel.textColor = GCColor_Text1;
    }
    [self.sexAgeView setDataWithType:viewModel.isMan ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale level:viewModel.age iconUrl:@""];
    [self.nobleView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(viewModel.nobleIconUrl)] placeholderImage:nil];
    [self.charmView setDataWithType:viewModel.isMan ?  GCSignViewTypeRich : GCSignViewTypeFavorite level:viewModel.level iconUrl:@""];
    if (viewModel.rank == 2) {
        self.numberLabel.textColor = [UIColor colorWithHexString:@"#ACCDFF"];
    } else if (viewModel.rank == 3) {
        self.numberLabel.textColor = [UIColor colorWithHexString:@"#C3B2A9"];
    } else {
        self.numberLabel.textColor = GCColor_Text4;
    }
}

/// 刷新cell
- (void)refreshWithRank:(int32_t)rank coin:(int64_t)coin {
    _viewModel.rank = rank;
    [_viewModel setupValue:coin];
    [self refreshWtihViewModel:self.viewModel];
}

/// 点击事件
- (void)tapAction {
    !self.viewModel ?: self.viewModel.didSelectHandler(self.viewModel.userId);
}

#pragma mark - Getter

- (UIImageView *)champView {
    if (!_champView) {
        _champView = [[UIImageView alloc] init];
        _champView.image = [GCRoomModuleService imageNamed:@"room_rank_number_one"];
        _champView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _champView;
}

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 16;
    }
    return _avatarView;
}

- (UILabel *)numberLabel {
    if (!_numberLabel) {
        _numberLabel = [[UILabel alloc] init];
        _numberLabel.font = GCFont_GilroyExtraBoldItalic(14);
        _numberLabel.textColor = GCColor_Text4;
        _numberLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _numberLabel;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(12);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (UILabel *)valueLabel {
    if (!_valueLabel) {
        _valueLabel = [[UILabel alloc] init];
        _valueLabel.font = GCFont_GilroyRegular(14);
        _valueLabel.textColor = GCColor_Text1;
        _valueLabel.textAlignment = NSTextAlignmentRight;
    }
    return _valueLabel;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _sexAgeView;
}

- (QX9_GCSignView_MY7 *)charmView {
    if (!_charmView) {
        _charmView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _charmView;
}

- (UIImageView *)nobleView {
    if (!_nobleView) {
        _nobleView = [[UIImageView alloc] init];
        _nobleView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _nobleView;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] init];
        _lineView.backgroundColor = GCColor_Line;
    }
    return _lineView;
}

@end
