//
//  GCChatSettingFamilyApplyCell.m
//  GCIM
//
//  Created by xqh on 2022/2/23.
//

#import "QX9_GCChatSettingFamilyApplyCell_MY7.h"
#import <GCPublic/GCPublic.h>


@implementation QX9_GCChatSettingFamilyApplyCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    
    [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(44);
        make.height.width.mas_equalTo(50);
    }];
    
    [self.checkBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.width.mas_equalTo(22);
        make.top.equalTo(self.avatarImgV.mas_top);
        make.right.equalTo(self.avatarImgV.mas_left).offset(-6);
    }];
    
    [self.applyStatusBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.right.offset(-16);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(24);
    }];
    
    [self.nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(12);
        make.left.equalTo(self.avatarImgV.mas_right).offset(8);
        make.height.mas_equalTo(20);
    }];
    
    [self.rewordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.nicknameLab.mas_centerY);
        make.height.mas_equalTo(16);
        make.left.equalTo(self.nicknameLab.mas_right).offset(2);
        make.right.lessThanOrEqualTo(self.applyStatusBtn.mas_left).offset(-5);
    }];
    
    [self.rewordBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.rewordBtn setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    [self.reasonLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImgV.mas_right).offset(8);
        make.top.equalTo(self.nicknameLab.mas_bottom).offset(2);
        make.right.equalTo(self.applyStatusBtn.mas_left).offset(-5);
        make.height.mas_greaterThanOrEqualTo(28);
        make.bottom.offset(-11);
    }];
    
    UIView *line = [UIView new];
    line.backgroundColor = GCColorFromStringA(@"#0C101B", 0.05);
    [self.contentView addSubview:line];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(0);
        make.height.mas_equalTo(0.5);
        make.left.offset(16);
        make.right.offset(-16);
    }];
}

- (void)addObserverWithModel:(QX9_GCChatSettingFamilyApplyModel_MY7 *)model {
    WeakSelf(self);
    [self.KVOController unobserve:model keyPath:@"isSelect"];
    [self.KVOController unobserve:model keyPath:@"applyStatus"];

    [self.KVOController observe:model keyPath:@"isSelect" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCChatSettingFamilyApplyModel_MY7 *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (object.applyId == model.applyId) {
            weakself.checkBtn.selected = object.isSelect;
        }
    }];
    
    [self.KVOController observe:model keyPath:@"applyStatus" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCChatSettingFamilyApplyModel_MY7 *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (object.applyId == model.applyId) {
            [weakself changeStatusWithModel:object];
        }
    }];
}

- (void)changeStatusWithModel:(QX9_GCChatSettingFamilyApplyModel_MY7 *)model {
    self.checkBtn.hidden = YES;
    if (model.exitTime > 0) {///退出家族都已接受
        self.applyStatusBtn.enabled = NO;
        self.rewordBtn.hidden = YES;
        [self.applyStatusBtn setTitle:@"已接受" forState:UIControlStateNormal];
        return;
    }
    switch (model.applyStatus) {
        case GCFamilyApplyStatusApply:
            self.checkBtn.hidden = NO;
            self.checkBtn.selected = model.isSelect;
            self.applyStatusBtn.enabled = YES;
            [self.applyStatusBtn setTitle:@"接受" forState:UIControlStateNormal];
            break;
        case GCFamilyApplyStatusAccept:
            self.applyStatusBtn.enabled = NO;
            [self.applyStatusBtn setTitle:@"已接受" forState:UIControlStateNormal];
            break;
        case GCFamilyApplyStatusRefuse:
            self.applyStatusBtn.enabled = NO;
            [self.applyStatusBtn setTitle:@"已忽略" forState:UIControlStateNormal];
            break;
        default:
            break;
    }
    if (model.rewardCoinNum > 0) {
        self.rewordBtn.hidden = model.applyStatus == GCFamilyApplyStatusApply ? NO : YES;
        [self.rewordBtn setTitle:[NSString stringWithFormat:@"%lld金币",model.rewardCoinNum/100] forState:UIControlStateNormal];
    } else {
        self.rewordBtn.hidden = YES;
    }
}

- (void)updateCellWithModel:(QX9_GCChatSettingFamilyApplyModel_MY7 *)model {
    _model = model;
    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]]];
    self.nicknameLab.text = model.user.disPlayName;
    self.nicknameLab.textColor = model.user.getRedNameRights ? GCColor_Red : GCColor_Text1;

    self.reasonLab.text = model.reason;
    
    if (model.rewardCoinNum > 0) {
        self.rewordBtn.hidden = model.applyStatus == GCFamilyApplyStatusApply ? NO : YES;
        [self.rewordBtn setTitle:[NSString stringWithFormat:@"%lld金币",model.rewardCoinNum/100] forState:UIControlStateNormal];
    } else {
        self.rewordBtn.hidden = YES;
    }
    
    [self addObserverWithModel:model];
    [self changeStatusWithModel:model];
}

#pragma mark - lazy

- (UIButton *)checkBtn {
    if (!_checkBtn) {
        _checkBtn = [UIButton new];
        [_checkBtn setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
        [_checkBtn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
        _checkBtn.userInteractionEnabled = NO;
        _checkBtn.hidden = YES;
        [self.contentView addSubview:_checkBtn];
    }
    return _checkBtn;
}

- (UIImageView *)avatarImgV {
    if (!_avatarImgV) {
        _avatarImgV = [UIImageView new];
        [_avatarImgV roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_avatarImgV];
        _avatarImgV.userInteractionEnabled = YES;

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapUserInfo)];
        [_avatarImgV addGestureRecognizer:tap];
    }
    return _avatarImgV;
}

- (UILabel *)nicknameLab {
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.font = GCFont_Regular(14);
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.userInteractionEnabled = YES;
        [self.contentView addSubview:_nicknameLab];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapUserInfo)];
        [_nicknameLab addGestureRecognizer:tap];


    }
    return _nicknameLab;
}

- (UIButton *)rewordBtn {
    if (!_rewordBtn) {
        _rewordBtn = [UIButton new];
        _rewordBtn.contentEdgeInsets = UIEdgeInsetsMake(1, 4, 1, 4);
        _rewordBtn.backgroundColor = GCColorFromString(@"#F3F3F5");
        [_rewordBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [_rewordBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [_rewordBtn setImage:[GCIMModuleService imageNamed:@"im_setting_redpact"] forState:UIControlStateNormal];
        _rewordBtn.titleLabel.font = GCFont_Regular(9);
        [self.contentView addSubview:_rewordBtn];
    }
    return _rewordBtn;
}

- (UILabel *)reasonLab {
    if (!_reasonLab) {
        _reasonLab = [UILabel new];
        _reasonLab.numberOfLines = 0;
        _reasonLab.font = GCFont_Regular(12);
        _reasonLab.textColor = GCColor_Text4;
        [self.contentView addSubview:_reasonLab];

    }
    return _reasonLab;
}


- (UIButton *)applyStatusBtn {
    if (!_applyStatusBtn) {
        _applyStatusBtn = [UIButton new];
        [_applyStatusBtn setBackgroundImage:[UIImage imageWithColor:[GCColor_Red colorWithAlphaComponent:0.05]] forState:UIControlStateNormal];
        [_applyStatusBtn setBackgroundImage:[UIImage imageWithColor:UIColor.clearColor] forState:UIControlStateDisabled];
        [_applyStatusBtn setTitle:@"接受" forState:UIControlStateNormal];
        [_applyStatusBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [_applyStatusBtn setTitleColor:GCColor_Text3 forState:UIControlStateDisabled];
        _applyStatusBtn.titleLabel.font = GCFont_Regular(12);
        [_applyStatusBtn addTarget:self action:@selector(statusChangeAction:) forControlEvents:UIControlEventTouchUpInside];
        [_applyStatusBtn mwui_setEnlargeEdge:UIEdgeInsetsMake(5, 5, 30, 5)];
        [_applyStatusBtn roundCornerRadius:12 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_applyStatusBtn];

    }
    return _applyStatusBtn;
}

#pragma mark -

- (void)tapUserInfo {
    if (self.goToUserDetail) {
        self.goToUserDetail(self.model);
    }
}

- (void)statusChangeAction:(UIButton *)sender {
    if (self.statusBtnClickAction) {
        self.statusBtnClickAction(self.model);
    }
}


#pragma mark -
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
