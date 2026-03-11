//
//  GCKnapsackCell.m
//  AFBrowser
//
//  Created by Apple on 2023/3/22.
//

#import "QX9_GCKnapsackCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AttributedStringCommon.h"
#import "NSDate+Extension.h"
#import "QX9_GCFileTool_MY7.h"
#import "UIView+Gradient.h"

@interface QX9_GCKnapsackCell_MY7 ()

/*
@property (nonatomic, strong) UIView *bgView;
@property (nonatomic, strong) UIImageView *iconImgView;
@property (nonatomic, strong) UILabel *titleLable;
@property (nonatomic, strong) UILabel *subTitleLabel;
@property (nonatomic, strong) UIButton *useBtn;
*/

@property (nonatomic, strong) UIView *bgView;

@property (nonatomic, strong) UIImageView *iconImgV;

@property (nonatomic, strong)QX9_GCKnapsackCommonModel_MY7 *commonModel;

@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UILabel *contentLb;

@property (nonatomic, strong)UILabel *countLabel;
@property (nonatomic, strong)UIView *boarderView;
@property (nonatomic, strong)UIButton *rightBtn;

@property (nonatomic, strong)UIButton *helpBtn;

@property (nonatomic, strong)QX9_GCKnapsackPropModel_MY7 *proModel;

@property (nonatomic, strong)QX9_GCKnapsackDecorationModel_MY7 *decoratioModel;

@end

@implementation QX9_GCKnapsackCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data


#pragma mark -- UI

-(void)configSubviews{
   
    CGFloat containerH = 86;
    CGFloat offsetX = 10;
    CGFloat containerW = Screen_W - offsetX*2;
    
    [self.contentView addSubview:self.bgView];
    self.bgView.frame = CGRectMake(offsetX, 0,containerW , containerH);
    self.bgView.backgroundColor = [UIColor whiteColor];
    /*
    self.bgView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:162/255.0 blue:197/255.0 alpha:0.3].CGColor;
    self.bgView.layer.shadowOffset = CGSizeMake(0,0);
    self.bgView.layer.shadowOpacity = 1;
    self.bgView.layer.shadowRadius = 3;
   */
    self.bgView.layer.borderColor = [UIColor colorWithHexString:@"#FF6699"].CGColor;
    self.bgView.layer.borderWidth = 1.0f;
    
    self.bgView.layer.cornerRadius = 6.7;
    
    
    CGFloat boarderH = 66;
    UIView *boarderView = UIView.new;
    self.boarderView = boarderView;
    [self.bgView addSubview:boarderView];
    [boarderView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.centerY.offset(0);
        make.width.height.equalTo(@(boarderH));
    }];
    GCViewRadius(boarderView, 10);
   // boarderView.layer.borderColor = [UIColor colorWithHexString:@"#F44185"].CGColor;
   // boarderView.layer.borderWidth = 1.0f;
    [boarderView addSubview:self.iconImgV];
    CGFloat iconH = boarderH - 16;
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.edges.equalTo(boarderView).insets(UIEdgeInsetsMake(8, 8, 8, 8));
        make.centerX.offset(0);
        make.centerY.offset(0);
        make.width.height.equalTo(@(iconH));
    }];
    
    
    [self.bgView addSubview:self.titleLb];
    [self.bgView addSubview:self.contentLb];
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(boarderView.mas_centerY).offset(-6);
        make.left.equalTo(boarderView.mas_right).offset(10);
    }];
    
    [self.contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(boarderView.mas_centerY).offset(6);
        make.left.equalTo(self.titleLb.mas_left);
       
    }];
    
    [self.bgView addSubview:self.helpBtn];
    self.helpBtn.hidden = YES;
    [self.helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLb.mas_centerY);
        make.left.equalTo(self.titleLb.mas_right).offset(5);
        make.width.height.equalTo(@(25));
    }];
    
    [self.bgView addSubview:self.countLabel];
    /*
    [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(boarderView.mas_top);
        make.right.equalTo(boarderView.mas_right);
    }];*/
    
    self.countLabel.hidden = YES;
    
    
    [self.bgView addSubview:self.rightBtn];
    
    [self.rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.centerY.offset(0);
        make.width.equalTo(@(86));
        make.height.equalTo(@(26));
    }];
    GCViewRadius(_rightBtn, 13);
    
   
    
}



#pragma mark -- lazy

- (UIButton *)helpBtn
{
    if (!_helpBtn) {
        _helpBtn = UIButton.new;
        [_helpBtn addTarget:self action:@selector(helpActions:) forControlEvents:UIControlEventTouchUpInside];
        [_helpBtn setImage:[GCMineModuleService imageNamed:@"bags_help"] forState:UIControlStateNormal];
    }
    return _helpBtn;
}


- (UIView *)bgView
{
    if(!_bgView){
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = [UIColor whiteColor];
    }
    return _bgView;
}


- (UIImageView *)iconImgV
{
    if (!_iconImgV) {
        _iconImgV = UIImageView.new;
        //_iconImgV.contentMode = UIViewContentModeScaleAspectFill;
        _iconImgV.contentMode = UIViewContentModeScaleAspectFit;

    }
    return _iconImgV;
}

- (UILabel *)titleLb
{
    if (!_titleLb) {
        _titleLb = UILabel.new;
        _titleLb.font = GCFont_Bold(12);
        _titleLb.textColor = [UIColor colorWithHexString:@"#03081B"];
    }
    return _titleLb;
}

- (UILabel *)contentLb
{
    if (!_contentLb) {
        _contentLb = UILabel.new;
        _contentLb.font = GCFont(8);
        _contentLb.textColor = [UIColor colorWithHexString:@"#707070"];
    }
    return _contentLb;
}


- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_GilroyBold(11);
        _countLabel.textColor = [UIColor colorWithHexString:@"#FF6699"];
        _countLabel.layer.borderColor = [UIColor colorWithHexString:@"#FF6699"].CGColor;
        _countLabel.layer.borderWidth = 1.0f;
        
        _countLabel.textAlignment = NSTextAlignmentCenter;
       // _countLabel.backgroundColor = [UIColor colorWithHexString:@"#F44185"];
        _countLabel.clipsToBounds = YES;
        GCViewRadius(_countLabel, 7);
    }
    return _countLabel;
}


- (UIButton *)rightBtn
{
    if (!_rightBtn) {
        _rightBtn = UIButton.new;
        [_rightBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _rightBtn.titleLabel.font = GCFont(10);
        [_rightBtn addTarget:self action:@selector(rightActions) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return _rightBtn;
}


- (void)updateCommonItem:(QX9_GCKnapsackCommonModel_MY7 *)model
{
    _commonModel = model;
    switch (model.type) {
        case GCKnapsackType_Gift:
        {
            [self updateGiftItem:model.gift];
        }
            break;
            
        case GCKnapsackType_Prop:{
            [self updatePropItem:model.item];
        }
            break;
        case GCKnapsackType_Vip:{
            [self updateVipItem:model.vip];
        }
            break;
        case GCKnapsackType_Decoration:{
            [self updateDecorationItem:model.decoration];
        }
            break;
            
        default:
            break;
    }
}


- (void)updatePropItem:(QX9_GCKnapsackPropModel_MY7 *)prop
{
    [self.iconImgV sd_setImageWithURL:[NSURL URLWithString:[prop.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
   // self.titleLb.text =  @"打开有惊喜";
    self.countLabel.hidden = NO;
    
    NSString *time =  [NSDate timeWithTimestamp:prop.expireTime formate:@"MM月dd日HH时"];
    self.contentLb.text = [NSString stringWithFormat:@"%@到期",time];
   
    self.countLabel.text = [NSString stringWithFormat:@"x%@", @(prop.count)];
    self.countLabel.hidden = NO;
    [self.countLabel sizeToFit];
    CGFloat width = self.countLabel.size.width;
    [self.countLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.boarderView.mas_top);
        make.right.equalTo(self.boarderView.mas_right);
        make.height.equalTo(@(14));
        make.width.equalTo(@(width +10));
    }];
    
    UIColor *color1 = [UIColor colorWithHexString:@"#FF8AB1"];
    UIColor *color2 = [UIColor colorWithHexString:@"#FF6699"];
    [self.rightBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    
    self.rightBtn.userInteractionEnabled = YES;
    [self.rightBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.rightBtn.hidden = NO;
   
    [self configPropBtn:prop];
}



- (void)configPropBtn:(QX9_GCKnapsackPropModel_MY7 *)model
{
    _proModel = model;
    switch (model.kind) {
        case GCKnapsackPropType_ChatCard:
        {
            self.titleLb.text = @"免费信息一条";
            [self.rightBtn setTitle:@"去免费聊天" forState:UIControlStateNormal];
            self.helpBtn.hidden = NO;
        }
            break;
            
        case GCKnapsackPropType_VideoCard:
        {
            self.titleLb.text = @"免费视频一分钟";
            [self.rightBtn setTitle:@"去免费视频" forState:UIControlStateNormal];
            self.helpBtn.hidden = NO;
        }
            break;
            
        case GCKnapsackPropType_VoiceCard:
        {
            self.titleLb.text = @"免费语音一分钟";
            [self.rightBtn setTitle:@"去免费语音" forState:UIControlStateNormal];
            self.helpBtn.hidden = NO;
        }
            break;
        default:
        {
            self.titleLb.text = @"打开宝箱，收获惊喜";
            [self.rightBtn setTitle:@"立即打开" forState:UIControlStateNormal];
            self.helpBtn.hidden = YES;
        }
            break;
    }
}

- (void)updateGiftItem:(QX9_GCKnapsackGiftModel_MY7 *)gift
{
    self.titleLb.text = gift.name;
    NSMutableAttributedString *as = [AttributedStringCommon imageAttributedString:[NSString stringWithFormat:@" %@",@(gift.coin/100).stringValue] fontSize:8 textColor:[UIColor colorWithHexString:@"#707070"] imageHeader:[GCMineModuleService imageNamed:@"icon_coin_14x14"]];
    self.contentLb.attributedText = as;
    self.countLabel.text = [NSString stringWithFormat:@"x%@", @(gift.num)];
    self.countLabel.hidden = NO;
    [self.countLabel sizeToFit];
    CGFloat width = self.countLabel.size.width;
    [self.countLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.boarderView.mas_top);
        make.right.equalTo(self.boarderView.mas_right);
        make.height.equalTo(@(14));
        make.width.equalTo(@(width +10));
    }];
    [self.iconImgV sd_setImageWithURL:[NSURL URLWithString:[gift.static_src gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
    self.rightBtn.hidden = YES;
    self.helpBtn.hidden = YES;
    if (gift.coin<=0) {
        self.contentLb.hidden = YES;
    }else{
        self.contentLb.hidden = NO;
    }
}

- (void)updateVipItem:(QX9_GCKnapsackVipModel_MY7 *)vip
{
    self.rightBtn.hidden = YES;
    [self.iconImgV sd_setImageWithURL:[NSURL URLWithString:[vip.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
    self.titleLb.text = [NSString stringWithFormat:@"%@天会员",@(vip.days)];
    self.countLabel.hidden = YES;
    self.helpBtn.hidden = YES;
    
    NSString *banDate = [[NSDate dateWithTimeIntervalSince1970:vip.vip_expire] stringWithDateFormat:@"yyyy.MM.dd"];
    //NSString *time =
    
    self.contentLb.text = [NSString stringWithFormat:@"有效期至%@",banDate];
}

- (void)updateDecorationItem:(QX9_GCKnapsackDecorationModel_MY7 *)decoration
{
    _decoratioModel = decoration;
    self.helpBtn.hidden = YES;
    self.rightBtn.hidden = NO;

    [self.iconImgV sd_setImageWithURL:[NSURL URLWithString:[decoration.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
    
    self.countLabel.hidden = YES;
    
    NSString *time =  [NSDate timeWithTimestamp:decoration.expireTime formate:@"MM月dd日HH时"];
    self.contentLb.text = [NSString stringWithFormat:@"%@到期",time];
    
    if (decoration.kind == 10) {
        
        self.titleLb.text = @"头像框";
    }else if(decoration.kind == 11){
        self.titleLb.text = @"气泡框";
    }
    
    if (decoration.inUse) {
        self.rightBtn.userInteractionEnabled = NO;
        [self.rightBtn setTitle:@"已使用" forState:UIControlStateNormal];
        
        UIColor *color1 = [UIColor colorWithHexString:@"#F6F7FA"];
        UIColor *color2 = [UIColor colorWithHexString:@"#F6F7FA"];
        [self.rightBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
        [self.rightBtn setTitleColor:[UIColor colorWithHexString:@"#FF679B"] forState:UIControlStateNormal];
       
        
    }else{
        [self.rightBtn setTitle:@"去使用" forState:UIControlStateNormal];
        self.rightBtn.userInteractionEnabled = YES;
        
        UIColor *color1 = [UIColor colorWithHexString:@"#FF8AB1"];
        UIColor *color2 = [UIColor colorWithHexString:@"#FF8AB1"];
        [self.rightBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
        [self.rightBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    }
    
}


#pragma mark - actions

- (void)rightActions
{
    if (_commonModel) {
        if (_commonModel.type == GCKnapsackType_Prop) {
            !_rightBtnHandler ?: _rightBtnHandler(_commonModel.item);
        }else if (_commonModel.type == GCKnapsackType_Decoration){
            !_rightBtnHandler ?: _rightBtnHandler(_commonModel.decoration);
        }
        return;
    }
    
    if (_proModel) {
        !_rightBtnHandler ?: _rightBtnHandler(_proModel);
        return;
    }
    
    if (_decoratioModel) {
        !_rightBtnHandler ?: _rightBtnHandler(_decoratioModel);
    }
}


- (void)helpActions:(UIButton *)btn
{
    !_helpHandler ?: _helpHandler(_commonModel.item);
}




@end
