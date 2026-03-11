//
//  QX9_GCMineVipCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineVipCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"
#import "GCUserModel.h"

@interface QX9_GCMineVipCell_MY7 ()
@property (nonatomic, strong)UIImageView *bgImgView;
@property (nonatomic, strong)UIImageView *titleImageView;
@property (nonatomic, strong)UILabel *desLabel;
@property (nonatomic, strong)UIButton *openBtn;
@property (nonatomic, strong)UIImageView *arcImgView;
@end

@implementation QX9_GCMineVipCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor whiteColor];
        [self _setupUI];
    }
    return self;
}




- (void)_setupUI
{
    CGFloat offsetX = 16;
    CGFloat offsetY = 0;
    CGFloat vipH = 70;
    [self.contentView addSubview:self.bgImgView];
    [self.bgImgView addSubview:self.titleImageView];
    [self.bgImgView addSubview:self.desLabel];
    [self.bgImgView addSubview:self.openBtn];
    
    [self.bgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top).offset(offsetY);
        make.left.equalTo(self.mas_left).offset(offsetX);
        make.right.equalTo(self.mas_right).offset(-offsetX);
        make.height.equalTo(@(vipH));
    }];
    

    CGFloat imgRate = 8.3;
    CGFloat imgH = 14;
    CGFloat imgW = imgRate * imgH;
    [self.titleImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgImgView.mas_top).offset(10);
        make.left.equalTo(self.bgImgView.mas_left).offset(12);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgW));
    }];
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleImageView.mas_bottom).offset(10);
        make.left.equalTo(self.bgImgView.mas_left).offset(12);
        make.height.equalTo(@(10));
    }];
    
    [self.openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgImgView.mas_top).offset(10);
        make.right.equalTo(self.bgImgView.mas_right).offset(-12);
        make.width.equalTo(@(70));
        make.height.equalTo(@(25));
    }];
    
    [self.contentView addSubview:self.arcImgView];
    
    [self.arcImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.contentView);
        make.height.equalTo(@(24));
        make.bottom.equalTo(self.contentView.mas_bottom);
    }];
    
}

#pragma mark- getter

- (UIImageView *)bgImgView
{
    if(!_bgImgView){
        _bgImgView = UIImageView.new;
        _bgImgView.image = [GCMineModuleService imageNamed:@"open_noble_bg"];
        _bgImgView.userInteractionEnabled = YES;
    }
    return _bgImgView;
}

- (UIImageView *)titleImageView
{
    if(!_titleImageView){
        _titleImageView = UIImageView.new;
        _titleImageView.image = [GCMineModuleService imageNamed:@"mine_vip_tips"];
    }
    return _titleImageView;
}

- (UIButton *)openBtn
{
    if(!_openBtn){
        _openBtn = UIButton.new;
       
        [_openBtn setupGradientViewLeftRightWithColors:@[[UIColor colorWithHexString:@"#FFF2D6"],[UIColor colorWithHexString:@"#FFD8A1"]]];
        _openBtn.titleLabel.font = GCFont(12);
        [_openBtn setTitleColor:[UIColor colorWithHexString:@"#662A0C"] forState:UIControlStateNormal];
        [_openBtn setTitle:@"立即开通" forState:UIControlStateNormal];
        [_openBtn addTarget:self action:@selector(openAction) forControlEvents:UIControlEventTouchUpInside];
        _openBtn.layer.cornerRadius = 25/2.0f;
        
    }
    return _openBtn;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.textColor = [UIColor colorWithHexString:@"#ab9c94"];
        _desLabel.font = GCFont(10);
        _desLabel.text = @"聊天5折、视频8折等8项权限";
    }
    return _desLabel;
}


- (void)updateCell:(GCUserModel *)user
{
    if([user.vip isVip]){
        [self.openBtn setTitle:@"续费" forState:UIControlStateNormal];
    }else{
        [self.openBtn setTitle:@"立即开通" forState:UIControlStateNormal];
    }
}


- (UIImageView *)arcImgView
{
    if(!_arcImgView){
        _arcImgView = UIImageView.new;
       // _arcImgView.backgroundColor = [UIColor redColor];
        _arcImgView.image = [GCMineModuleService imageNamed:@"mine_white_arc"];
        _arcImgView.userInteractionEnabled = YES;
        
    }
    return _arcImgView;
}

#pragma mark - actions

- (void)openAction
{
    !self.operationHandler ?: self.operationHandler(GCMineOption_OpenVip);
}

@end
