//
//  GCRoomAdminListTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/6/23.
//

#import "QX9_GCRoomAdminListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomAdminListModel_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCRoomAdminListTableViewCell_MY7()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmView;
//贵族
@property (nonatomic, strong) UIImageView *nobleView;
//取消管理员
@property (nonatomic, strong) UIButton *cancelBtn;
@end

@implementation QX9_GCRoomAdminListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
- (void)setModel:(QX9_GCRoomAdminListModel_MY7 *)model{
    _model = model;
    // 头像
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    // 昵称贵族红名
    self.nameLabel.text = model.user.disPlayName;
    if ([model.user getRedNameRights]) {
        self.nameLabel.textColor = GCColor_Main;
    }
    else{
        self.nameLabel.textColor = GCColor_Text1;
    }
    // 性别 + 年龄
    GCSignViewType sexType = model.user.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    [self.sexAgeView setDataWithType:sexType level:[NSDate getAgeWithTimeStap:model.user.birthDay] iconUrl:@""];
    //  魅力
    GCSignViewType charmType = model.user.gender == GCGenderTypeMale ? GCSignViewTypeRich : GCSignViewTypeFavorite;
    NSString *charmLevel = @(model.user.gender == GCGenderTypeMale ? model.user.wealth.level : model.user.charm.level).stringValue;
    [self.charmView setDataWithType:charmType level:charmLevel iconUrl:@""];
    // 贵族
    [self.nobleView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(model.user.noble.icon)] placeholderImage:nil];
}
#pragma mark - UI

-(void)configSubview{
    self.contentView.backgroundColor = UIColor.clearColor;
    // 头像
    [self.contentView addSubview:self.avatarView];
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.size.mas_equalTo(CGSizeMake(32, 32));
        make.centerY.mas_equalTo(0);
    }];
    // 昵称
    [self.contentView addSubview:self.nameLabel];
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarView.mas_right).offset(10);
        make.top.mas_equalTo(6);
        make.right.mas_lessThanOrEqualTo(-90);
        make.height.mas_equalTo(18);
    }];
    // 性别 + 年龄
    [self.contentView addSubview:self.sexAgeView];
    [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel.mas_left);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
    }];
    // 土豪/魅力等级
    [self.contentView addSubview:self.charmView];
    [self.charmView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.sexAgeView.mas_right).offset(2);
        make.centerY.equalTo(self.sexAgeView.mas_centerY);
    }];
    // 贵族等级
    [self.contentView addSubview:self.nobleView];
    [self.nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(14, 14));
        make.left.equalTo(self.charmView.mas_right).offset(2);
        make.centerY.equalTo(self.sexAgeView.mas_centerY);
    }];
    // 取消管理员
    [self.contentView addSubview:self.cancelBtn];
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(76, 26));
        make.centerY.mas_equalTo(0);
        make.right.mas_equalTo(-12);
    }];
}

#pragma mark - lazy

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 16;
        _avatarView.userInteractionEnabled = YES;
//        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
//        [_avatarView addGestureRecognizer:tapGesture];
    }
    return _avatarView;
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

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelBtn setTitle:@"取消管理员" forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _cancelBtn.titleLabel.font = GCFont_Regular(12);
        _cancelBtn.backgroundColor = GCColor_Text7;
        _cancelBtn.layer.cornerRadius = 6.0f;
        [_cancelBtn addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelBtn;
}

#pragma mark - event

// 取消管理员
-(void)cancelAction{
    !self.cancelAdminActionHandler ?: self.cancelAdminActionHandler(self.model);
}
@end
