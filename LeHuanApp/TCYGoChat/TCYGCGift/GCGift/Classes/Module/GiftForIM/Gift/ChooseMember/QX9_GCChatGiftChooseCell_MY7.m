//
//  GCChatGiftChooseCell.m
//  GCGift
//
//  Created by xqh on 2022/3/1.
//

#import "QX9_GCChatGiftChooseCell_MY7.h"
#import <GCPublic/GCPublic.h>


@implementation QX9_GCChatGiftChooseCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews {
    
    self.nobleSign = [UIImageView new];
    [self.contentView addSubview:self.nobleSign];

    [self.nobleSign mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(14);
        make.centerY.equalTo(self.nicknameLab.mas_centerY);
        make.right.lessThanOrEqualTo(self.mas_right).offset(-8);
    }];
    
    [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(44);
        make.height.width.mas_equalTo(50);
    }];
    
    [self.checkBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.width.mas_equalTo(22);
        make.centerY.equalTo(self.avatarImgV.mas_centerY);
        make.right.equalTo(self.avatarImgV.mas_left).offset(-6);
    }];
    

    [self.nicknameLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(12);
        make.left.equalTo(self.avatarImgV.mas_right).offset(8);
        make.height.mas_equalTo(20);
        make.right.equalTo(self.nobleSign.mas_left).offset(-5);
    }];
    
    
    [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nicknameLab.mas_left);
        make.top.equalTo(self.nicknameLab.mas_bottom).offset(2);
    }];
    
    [self.charmLevelView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.sexAgeView.mas_right).offset(2);
        make.top.equalTo(self.nicknameLab.mas_bottom).offset(2);
    }];
}


- (void)attachData:(QX9_GCChatGiftChooseModel_MY7 *)model {
    _model = model;
    [self addObserverWithModel:model];
    
    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:model.member.info.avatar]];
    self.nicknameLab.text = model.member.info.nickname;
    self.nicknameLab.textColor = model.member.info.getRedNameRights ? GCColor_Red : GCColor_Text1;
    if (model.member.info.noble.nobleId > 0) {
        [self.nobleSign sd_setImageWithURL:[NSURL URLWithString:model.member.info.noble.icon]];
    } else {
        [self.nobleSign setImage:nil];
    }
    
    GCSignViewType ageType = model.member.info.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    NSString *age = [NSDate getAgeWithTimeStap:model.member.info.birthDay];
    [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];
    
    GCSignViewType charmType = model.member.info.gender == GCGenderTypeMale ? GCSignViewTypeRich : GCSignViewTypeFavorite;
    NSString *level = [NSString stringWithFormat:@"%d",model.member.info.gender == GCGenderTypeMale ? model.member.info.wealth.level : model.member.info.charm.level];
    [self.charmLevelView setDataWithType:charmType level:level iconUrl:@""];
    
    self.checkBtn.selected = model.isSelect;
}


- (void)addObserverWithModel:(QX9_GCChatGiftChooseModel_MY7 *)model {
    WeakSelf(self);
    [self.KVOController unobserve:model keyPath:@"select"];
    [self.KVOController observe:model keyPath:@"select" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCChatGiftChooseModel_MY7 *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakself.model.member.info.userId == object.member.info.userId) {
            weakself.checkBtn.selected = object.isSelect;
        }
    }];
}

#pragma mark - lazy

- (UIButton *)checkBtn {
    if (!_checkBtn) {
        _checkBtn = [UIButton new];
        [_checkBtn setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
        [_checkBtn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
        _checkBtn.userInteractionEnabled = NO;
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

//        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapUserInfo)];
//        [_avatarImgV addGestureRecognizer:tap];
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
//        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapUserInfo)];
//        [_nicknameLab addGestureRecognizer:tap];


    }
    return _nicknameLab;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
        [self.contentView addSubview:_sexAgeView];
    }
    return _sexAgeView;
}
- (QX9_GCSignView_MY7 *)charmLevelView {
    if (!_charmLevelView) {
        _charmLevelView = [[QX9_GCSignView_MY7 alloc] init];
        [self.contentView addSubview:_charmLevelView];

    }
    return _charmLevelView;
}

@end
