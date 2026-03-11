//
//  QX9_GCBindPhoneGenderCell_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCBindPhoneGenderCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import "UIButton+Extension.h"
#import "UIView+SDCorner.h"

@interface QX9_GCBindPhoneGenderCell_MY7 ()
@property (nonatomic, strong)UIButton *maleBtn;
@property (nonatomic, strong)UIButton *femaleBtn;
@property (nonatomic, strong)UILabel *tipsLabel;
@property (nonatomic, strong)QX9_GCLoginFinishInfoModel_MY7 *infoModel;

@end

@implementation QX9_GCBindPhoneGenderCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubViews];
    }
    return self;
}


- (void)configSubViews
{
    [self.contentView addSubview:self.maleBtn];
    [self.contentView addSubview:self.femaleBtn];
    [self.contentView addSubview:self.tipsLabel];
    
    [self.maleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(10);
        make.right.equalTo(self.contentView.mas_centerX).offset(-13);
        make.width.equalTo(@(130));
        make.height.equalTo(@(46));
    }];
    
    [self.femaleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.maleBtn.mas_top);
        make.left.equalTo(self.contentView.mas_centerX).offset(13);
        make.width.equalTo(@(130));
        make.height.equalTo(@(46));
    }];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.maleBtn.mas_bottom).offset(20);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.equalTo(@(14));
    }];
    
    UIView *lineLeftView = UIView.new;
    lineLeftView.backgroundColor = [UIColor colorWithHexString:@"#A9A8AD" alpha:0.6];
    [self.contentView addSubview:lineLeftView];
    [lineLeftView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.tipsLabel.mas_centerY);
        make.left.equalTo(self.maleBtn.mas_left);
        make.right.equalTo(self.tipsLabel.mas_left).offset(-16);
        make.height.equalTo(@(0.5));
    }];
    
    UIView *lineRightView = UIView.new;
    lineRightView.backgroundColor = [UIColor colorWithHexString:@"#A9A8AD" alpha:0.6];
    [self.contentView addSubview:lineRightView];
    [lineRightView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.tipsLabel.mas_centerY);
        make.right.equalTo(self.femaleBtn.mas_right);
        make.left.equalTo(self.tipsLabel.mas_right).offset(16);
        make.height.equalTo(@(0.5));
    }];
    
    
   // CGFloat height = 10 + 63+12+14+3;
}


- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
{
    _infoModel = model;
    /*
    if(model.gender == GCGenderTypeMale){
        self.maleBtn.selected = YES;
        self.femaleBtn.selected = NO;
    }else{
        self.maleBtn.selected = NO;
        self.femaleBtn.selected = YES;
    }*/
    
    [self configBtnStatus];
}
#pragma mark - getter

- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.text = @"注册后不可更改性别";
        _tipsLabel.textAlignment = NSTextAlignmentCenter;
        _tipsLabel.font = GCFont(10);
        _tipsLabel.textColor = GCColor_Text4;
    }
    return _tipsLabel;
}

- (UIButton *)maleBtn
{
    if(!_maleBtn){
        _maleBtn = UIButton.new;
        _maleBtn.frame = CGRectMake(0, 0, 130, 46);
        [_maleBtn addTarget:self action:@selector(switchGender:) forControlEvents:UIControlEventTouchUpInside];
        [_maleBtn setImage:[GCLoginModuleService imageNamed:@"improve_male_select"] forState:UIControlStateSelected];
        [_maleBtn setImage:[GCLoginModuleService imageNamed:@"improve_male_normal"] forState:UIControlStateNormal];
        [_maleBtn setTitleColor:[UIColor colorWithHexString:@"#AEADB2"] forState:UIControlStateNormal];
        [_maleBtn setTitleColor:[UIColor colorWithHexString:@"#FFFFFF"] forState:UIControlStateSelected];
        [_maleBtn setTitle:@"男生" forState:UIControlStateNormal];
        [_maleBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:10];
        [_maleBtn viewAnyCorner:UIRectCornerTopLeft |  UIRectCornerBottomLeft Radius:46/2.0f borderColor:nil];
        _maleBtn.titleLabel.font = GCFont(14);
        
    }
    return _maleBtn;
}


- (UIButton *)femaleBtn
{
    if(!_femaleBtn){
        _femaleBtn = UIButton.new;
        _femaleBtn.frame = CGRectMake(0, 0, 130, 46);
        [_femaleBtn addTarget:self action:@selector(switchGender:) forControlEvents:UIControlEventTouchUpInside];
        [_femaleBtn setImage:[GCLoginModuleService imageNamed:@"improve_female_select"] forState:UIControlStateSelected];
        [_femaleBtn setImage:[GCLoginModuleService imageNamed:@"improve_female_normal"] forState:UIControlStateNormal];
        _femaleBtn.titleLabel.font = GCFont(14);
        
        [_femaleBtn setTitleColor:[UIColor colorWithHexString:@"#AEADB2"] forState:UIControlStateNormal];
        [_femaleBtn setTitleColor:[UIColor colorWithHexString:@"#FFFFFF"] forState:UIControlStateSelected];
        [_femaleBtn setTitle:@"女生" forState:UIControlStateNormal];
        [_femaleBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:10];
        [_femaleBtn viewAnyCorner:UIRectCornerTopRight |  UIRectCornerBottomRight Radius:46/2.0f borderColor:nil];
    }
    return _femaleBtn;
}

- (void)configBtnStatus
{
    if(self.infoModel.gender == GCGenderTypeMale){
        self.femaleBtn.selected = NO;
        self.maleBtn.selected = YES;
        
        self.maleBtn.backgroundColor = [UIColor colorWithHexString:@"#017AFF"];
        self.femaleBtn.backgroundColor = [UIColor colorWithHexString:@"#F3F3F7"];
    }else{
        self.femaleBtn.selected = YES;
        self.maleBtn.selected = NO;
        self.maleBtn.backgroundColor = [UIColor colorWithHexString:@"#F3F3F7"];
        self.femaleBtn.backgroundColor = [UIColor colorWithHexString:@"#FF4D94"];
    }
}

#pragma mark - actions

- (void)switchGender:(UIButton *)button
{
    if(button == self.femaleBtn &&
       self.infoModel.gender != GCGenderTypeFemale){
        self.infoModel.gender = GCGenderTypeFemale;
       
        if(self.updateGenderHandler){
            self.updateGenderHandler();
        }
        
        return;
    }
    
    if(button == self.maleBtn &&
       self.infoModel.gender != GCGenderTypeMale){
        self.infoModel.gender = GCGenderTypeMale;

        if(self.updateGenderHandler){
            self.updateGenderHandler();
        }
        return;
    }
    
    
}

@end
