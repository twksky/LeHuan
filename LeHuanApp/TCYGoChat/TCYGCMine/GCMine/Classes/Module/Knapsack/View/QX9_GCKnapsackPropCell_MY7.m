//
//  QX9_KnapsackPropCell_MY7.m
//  GCMine
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCKnapsackPropCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCKnapsackCommonModel_MY7.h"
#import "AttributedStringCommon.h"
#import "QX9_GCCommonProtocolView_MY7.h"
#import "NSDate+Extension.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCKnapsackPropCell_MY7 ()

@property (nonatomic, strong)UIImageView *iconView;
@property (nonatomic, strong)UILabel *numberLabel;

@property (nonatomic, strong)UILabel *unitLabel;

@property (nonatomic, strong)UIButton *openBtn;

@property (nonatomic, strong)UIView *container;
@property (nonatomic ,strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *desLablel;

@property (nonatomic, strong)UIImageView *numberImg;
@property (nonatomic, strong)UIImageView *helpImgV;

@property (nonatomic, strong)QX9_GCKnapsackPropModel_MY7 *model;

@end

@implementation QX9_GCKnapsackPropCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews
{
    [self.contentView addSubview:self.container];
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.numberImg];
    
    [self.contentView addSubview:self.numberLabel];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.desLablel];
    
    [self.contentView addSubview:self.openBtn];
    [self.container addSubview:self.helpImgV];
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top);
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.height.equalTo(@(100));
    }];
    
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(10);
        make.left.equalTo(self.container.mas_left).offset(20);
        make.width.equalTo(@(80));
        make.height.equalTo(@(80));
    }];
    
    [self.numberImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.iconView.mas_right);
        make.centerY.equalTo(self.iconView.mas_top);
        make.width.height.equalTo(@(28));
    }];
    
    [self.numberLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.edges.equalTo(self.numberImg);
        make.centerX.equalTo(self.iconView.mas_right).offset(-2);
        make.centerY.equalTo(self.iconView.mas_top).offset(2);
        make.width.height.equalTo(@(28));
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconView.mas_right).offset(20);
        make.bottom.equalTo(self.iconView.mas_centerY).offset(-2);
        make.height.equalTo(@(14));
    }];
    
    self.desLablel.hidden = MWCache.user.isFemale;
    
    [self.desLablel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLabel.mas_left);
        make.top.equalTo(self.iconView.mas_centerY).offset(2);
        make.height.equalTo(@(14));
    }];

    [self.openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.container.mas_centerY);
        make.right.equalTo(self.container.mas_right).offset(-10);
        make.width.equalTo(@(90));
        make.height.equalTo(@(30));
    }];
    

    [self.helpImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.right.offset(-10);
        make.width.height.equalTo(@(12));
    }];
}


- (void)updateItem:(QX9_GCKnapsackPropModel_MY7 *)model
{
    _model = model;
    self.helpImgV.hidden = (model.desp.length <=0);

    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@"x" font:GCFont(8) textColor:UIColor.whiteColor scale:NO];
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@(model.count).stringValue font:GCFont(10) textColor:UIColor.whiteColor scale:NO];
    [as appendAttributedString:as1];
    [AttributedStringCommon  qh_attributeTextAligment:as aligment:NSTextAlignmentCenter];
    self.numberLabel.attributedText = as;
    
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:[model.icon gc_imageUrlWithQuality:40]] placeholderImage:[GCMineModuleService imageNamed:@"knapsack_box"] completed:nil];
    
    NSString *time = [NSDate stringFromTimeInterval:model.expireTime formatString:@"yyyy年MM月dd日HH时"];
    self.desLablel.text = [NSString stringWithFormat:@"%@到期",time];
    
    [self configCellText:model];
    
}

- (void)configCellText:(QX9_GCKnapsackPropModel_MY7 *)model
{
    switch (model.kind) {
        case GCKnapsackPropType_ChatCard:
        {
            self.desLablel.text = @"免费信息一条";
            [self.openBtn setTitle:@"去免费聊天" forState:UIControlStateNormal];
            self.openBtn.hidden = NO;
        }
            break;
            
        case GCKnapsackPropType_VideoCard:
        {
            self.desLablel.text = @"免费视频一分钟";
            [self.openBtn setTitle:@"去免费视频" forState:UIControlStateNormal];
            self.openBtn.hidden = NO;
        }
            break;
            
        case GCKnapsackPropType_VoiceCard:
        {
            self.desLablel.text = @"免费语音一分钟";
            [self.openBtn setTitle:@"去免费语音" forState:UIControlStateNormal];
            self.openBtn.hidden = NO;
        }
            break;
            
        case GCKnapsackPropType_Box:
        {
            self.desLablel.text = @"打开宝箱，收获惊喜";
            [self.openBtn setTitle:@"立即打开" forState:UIControlStateNormal];
            self.openBtn.hidden = NO;
            self.titleLabel.text = @"免费语音一分钟";
            [self.openBtn setTitle:@"去免费语音" forState:UIControlStateNormal];
        }
            break;
        default:
        {
            self.openBtn.hidden = YES;
            self.desLablel.text = model.function ?: @"";
            self.titleLabel.text = @"打开宝箱，收获惊喜";
            [self.openBtn setTitle:@"立即打开" forState:UIControlStateNormal];
        }
            break;
    }
}

#pragma mark - Getter



- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.backgroundColor = UIColor.whiteColor;
        _container.layer.cornerRadius = 10;
    }
    return _container;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}


- (UIImageView *)numberImg {
    if (!_numberImg) {
        _numberImg = [[UIImageView alloc] init];
        _numberImg.image = [GCMineModuleService imageNamed:@"knapsack_number"];
       // _iconView.image = [GCMineModuleService imageNamed:@"knapsack_box"];
    }
    return _numberImg;
}

- (UILabel *)numberLabel {
    if (!_numberLabel) {
        _numberLabel = [[UILabel alloc] init];
       // _numberLabel.font = GCFont_Bold(16);
       // _numberLabel.textColor = GCColor_Text1;
    }
    return _numberLabel;
}



- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Bold(12);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#03081B"];
        //_desLablel.textColor = [UIColor colorWithRed:246/255.0f green:187/255.0f blue:91/255.0f alpha:1.0f];
       // _desLablel.text = @"打开宝箱，收获惊喜";
    }
    return _titleLabel;
}


- (UILabel *)desLablel {
    if (!_desLablel) {
        _desLablel = [[UILabel alloc] init];
        _desLablel.font = GCFont(8);
        _desLablel.textColor = [UIColor colorWithHexString:@"#707070"];
        //_desLablel.textColor = [UIColor colorWithRed:246/255.0f green:187/255.0f blue:91/255.0f alpha:1.0f];
       // _desLablel.text = @"打开宝箱，收获惊喜";
    }
    return _desLablel;
}




- (UIButton *)openBtn
{
    if(!_openBtn){
        _openBtn = UIButton.new;
        [_openBtn addTarget:self action:@selector(openActions) forControlEvents:UIControlEventTouchUpInside];
        _openBtn.backgroundColor = [UIColor colorWithHexString:@"#F44185"];
        _openBtn.titleLabel.font = GCFont_Bold(12);
       // [_openBtn setTitle:@"立即打开" forState:UIControlStateNormal];
        [_openBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _openBtn.layer.cornerRadius = 6.0f;
        //_openBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    }
    return _openBtn;
}

#pragma mark - action

- (void)openActions
{
    if(self.rightBtnHandler) self.rightBtnHandler(_model);

    if(self.openHandler) self.openHandler(self.model);
}

- (UIImageView *)helpImgV
{
    if (!_helpImgV) {
        _helpImgV = UIImageView.new;
        _helpImgV.image = [GCMineModuleService imageNamed:@"bags_help"];
        _helpImgV.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(helpActions:)];
        [_helpImgV addGestureRecognizer:tap];
    }
    return _helpImgV;
}



- (void)helpActions:(UITapGestureRecognizer *)tap
{
    
    [QX9_GCCommonProtocolView_MY7 showBagsProtocolWithTitle:@"道具说明" des:self.model.desp];
}


@end
