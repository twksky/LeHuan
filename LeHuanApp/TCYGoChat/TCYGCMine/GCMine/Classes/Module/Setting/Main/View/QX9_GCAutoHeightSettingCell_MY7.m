//
//  QX9_GCAutoHeightSettingCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/4/28.
//

#import "QX9_GCAutoHeightSettingCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>



@interface QX9_GCAutoHeightSettingCell_MY7 ()

@property (nonatomic, strong)UIView *cornerView;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 右侧描述
@property (nonatomic, strong) UILabel * desLab;

/// 右侧图标
@property (nonatomic, strong) UIImageView * rightArrIcon;

/// 小红点
@property (nonatomic, strong) UIView * redPointV;

@property (nonatomic, strong) QX9_GCSettingCellItemModel_MY7 * item;
/// 红色标签
@property (nonatomic, strong) UIImageView *tagView;
/// 标签文案
@property (nonatomic, strong) UILabel *tagLabel;
@end
@implementation QX9_GCAutoHeightSettingCell_MY7

#pragma mark- Setting
- (void)loadCellDate:(QX9_GCSettingCellItemModel_MY7 *)item {
    
    self.item = item;

    self.redPointV.hidden = !item.titleShowRedPoint;
    self.titleLab.text = item.title;
    self.desLab.text = item.content;
    self.tagView.hidden = item.tagStr.length == 0;
    self.tagLabel.text = item.tagStr;
}

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setupView];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellClickAction)];
        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

//布局
- (void)setupView {
    
    [self.contentView addSubview:self.cornerView];
    CGFloat topSapceX = 13;
    
    
    UIView *cornerView = self.cornerView;
    
    [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(10);
        make.right.offset(-10);
        //make.height.equalTo(@(40));
        make.bottom.offset(-10);
    }];
    
    
    [cornerView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topSapceX);
        make.left.offset(16);
      //  make.bottom.offset(-topSapceX);
        make.centerY.offset(0);
        make.bottom.offset(-13);
    }];
    
    [cornerView addSubview:self.redPointV];
    [self.redPointV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab.mas_right);
        make.top.equalTo(self.titleLab.mas_top).offset(4);
        make.width.height.mas_equalTo(8);
    }];
    self.redPointV.layer.cornerRadius = 4/2;
    self.redPointV.clipsToBounds = YES;
    
    [cornerView addSubview:self.tagView];
    [self.tagView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab.mas_right).offset(4);
        make.centerY.equalTo(self.titleLab.mas_centerY).offset(0);
        make.height.mas_equalTo(18);
        make.width.mas_greaterThanOrEqualTo(30);
    }];
    
    [cornerView addSubview:self.rightArrIcon];
    [self.rightArrIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(22);
    }];
    
    [cornerView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrIcon.mas_left).offset(-2);
        make.centerY.equalTo(self.titleLab.mas_centerY);
    }];
}

#pragma mark- Ges Action
/// cell点击回调
- (void)cellClickAction {
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}

- (void)updateFirstCell
{
    
}

#pragma mark- Getting


- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_cornerView, 10);
        
    }
    return _cornerView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = [UIColor colorWithHexString:@"#03081B"];
        _titleLab.font = GCFont_Regular(16);
    }
    return _titleLab;
}


- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
    }
    return _desLab;
}


- (UIImageView *)rightArrIcon {
    if (!_rightArrIcon) {
        _rightArrIcon = [[UIImageView alloc] init];
        _rightArrIcon.userInteractionEnabled = YES;
        _rightArrIcon.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    }
    return _rightArrIcon;
}

- (UIView *)redPointV {
    if (!_redPointV) {
        _redPointV = [[UIView alloc] init];
        _redPointV.backgroundColor = GCColor_Red;
        _redPointV.hidden = YES;
    }
    return _redPointV;
}

- (UIImageView *)tagView {
    if (!_tagView) {
        _tagView = [[UIImageView alloc] init];
        UIImage *bgImg = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#F53A67"), GCColorFromString(@"#FF773D")] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(30, 18) cornerRadiusArray:nil];
        _tagView.image = bgImg;
        _tagView.layer.masksToBounds = YES;
        _tagView.layer.cornerRadius = 9.f;
        _tagView.hidden = YES;
        [_tagView addSubview:self.tagLabel];
        [self.tagLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(4);
            make.right.mas_equalTo(-4);
        }];
    }
    return _tagView;
}

- (UILabel *)tagLabel {
    if (!_tagLabel) {
        _tagLabel = [[UILabel alloc] init];
        _tagLabel.textColor = UIColor.whiteColor;
        _tagLabel.font = GCFont_Regular(11);
    }
    return _tagLabel;
}


@end
