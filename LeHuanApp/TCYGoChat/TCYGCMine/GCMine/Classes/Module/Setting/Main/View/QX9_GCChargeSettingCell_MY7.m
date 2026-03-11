//
//  QX9_GCChargeSettingCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/15.
//

#import "QX9_GCChargeSettingCell_MY7.h"
#import "GCPublic.h"
#import "QX9_GCSettingCellItemModel_MY7.h"

@interface QX9_GCChargeSettingCell_MY7 ()

@property (nonatomic,strong)UIView *corView;
@property (nonatomic,strong)UIImageView *iconImgV;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 右侧描述
@property (nonatomic, strong) UILabel * desLab;

@property (nonatomic, strong) UIImageView *rightArrIcon;


/// 开关按钮
@property (nonatomic, strong) UISwitch * switchV;

@property (nonatomic, strong)QX9_GCSettingCellItemModel_MY7 *item;

@end

@implementation QX9_GCChargeSettingCell_MY7

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor =  [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setupView];
        
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellClickAction)];
        [self.contentView addGestureRecognizer:tap];
        
        
    }
    return self;
}


- (void)setupView
{
    [self.contentView addSubview:self.corView];
    CGFloat offsetX = 10;
   // CGFloat corViewH = 66;
    [self.corView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
       // make.height.equalTo(@(corViewH));
       // make.bottom.offset(@(-10));
        make.bottom.offset(-10);
    }];
    /*
    [self.corView addSubview:self.iconImgV];
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(14);
        make.width.height.equalTo(@(40));
    }];*/
    
    [self.corView addSubview:self.rightArrIcon];
    [self.rightArrIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.offset(-14);
        make.width.height.mas_equalTo(22);
    }];
    
    [self.corView addSubview:self.titleLab];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
       // make.left.equalTo(self.iconImgV.mas_right).offset(10);
        make.left.offset(14);
    }];
    
    [self.corView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.equalTo(self.rightArrIcon.mas_left).offset(-10);
    }];
    
    [self.corView addSubview:self.switchV];
    
    [self.switchV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrIcon.mas_left).offset(-10);
        make.centerY.offset(0);
    }];
    
}


#pragma mark - getter


- (UISwitch *)switchV {
    if (!_switchV) {
        _switchV = [[UISwitch alloc] init];
//        _switchV.tintColor = GCColor_Background;
        _switchV.onTintColor = GCColor_Main;
        [_switchV addTarget:self action:@selector(switchChange:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _switchV;
}

- (UIView *)corView
{
    if (!_corView) {
        _corView = UIView.new;
        _corView.backgroundColor = UIColor.whiteColor;
        GCViewRadius(_corView, 6);
        
    }
    return _corView;
}

- (UIImageView *)rightArrIcon {
    if (!_rightArrIcon) {
        _rightArrIcon = [[UIImageView alloc] init];
        _rightArrIcon.userInteractionEnabled = YES;
        _rightArrIcon.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    }
    return _rightArrIcon;
}


- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = [UIColor colorWithHexString:@"#03081B"];
        _titleLab.font = GCFont_Regular(14);
    }
    return _titleLab;
}


- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = [UIColor colorWithHexString:@"#F44185"];
        _desLab.font = GCFont_Regular(12);
        _desLab.textAlignment = NSTextAlignmentRight;
    }
    return _desLab;
}

- (UIImageView *)iconImgV
{
    if (!_iconImgV) {
        _iconImgV = UIImageView.new;
    }
    return _iconImgV;
}


#pragma mark- Event
/// cell点击回调
- (void)cellClickAction {
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}
/// 开关状态改变
/// @param sender 开关
- (void)switchChange:(UISwitch *)sender {
 
    if ([_item isKindOfClass:[QX9_GCSettingCellSwitchItemModel_MY7 class]]) {
        QX9_GCSettingCellSwitchItemModel_MY7 *switchItem = (QX9_GCSettingCellSwitchItemModel_MY7 *)_item;
        !switchItem.switchChangeHandler ?:switchItem.switchChangeHandler(sender.isOn,sender);
    }

}


#pragma mark- Setting
- (void)loadCellDate:(QX9_GCSettingCellItemModel_MY7 *)item {
    
    self.item = item;
    if ([item isKindOfClass:QX9_GCSettingCellSwitchItemModel_MY7.class]) {
        self.desLab.hidden = YES;
        self.switchV.hidden = NO;
        QX9_GCSettingCellSwitchItemModel_MY7 *switchItem = (QX9_GCSettingCellSwitchItemModel_MY7 *)item;
        
        [self.switchV setOn:switchItem.isOn];
    }else{
        self.desLab.hidden = NO;
        self.switchV.hidden = YES;
    }
    
  //  self.iconImgV.image = [GCMineModuleService imageNamed:item.imageName];
    
    
    self.titleLab.text = item.title;
    self.desLab.text = item.content;

}

@end
