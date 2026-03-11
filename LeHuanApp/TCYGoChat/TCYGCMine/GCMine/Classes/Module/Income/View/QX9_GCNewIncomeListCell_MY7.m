//
//  QX9_GCNewIncomeListCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/5/17.
//

#import "QX9_GCNewIncomeListCell_MY7.h"
#import "GCPublic.h"

#import "QX9_GCIncomeCommonItem_MY7.h"
#import "QX9_GCCommonProtocolView_MY7.h"

@interface QX9_GCNewIncomeListCell_MY7 ()

@property (nonatomic, strong) UIImageView *iconImgV;
@property (nonatomic, strong) UILabel *titleLb;
@property (nonatomic, strong) UILabel *numberLb;
@property (nonatomic, strong) UIButton *helpButton;

@end

@implementation QX9_GCNewIncomeListCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.backgroundColor = UIColor.clearColor;
        self.contentView.backgroundColor = UIColor.clearColor;
        
        [self setupView];
    }
    return self;
}

- (void)setupView
{
    UIView *container = UIView.new;
    CGFloat offsetX = 12;
    container.backgroundColor = UIColor.whiteColor;
    
    [self.contentView addSubview:container];
    
    [container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.bottom.offset(0);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
    }];
    
    [container addSubview:self.iconImgV];
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.centerY.offset(0);
        make.width.height.equalTo(@(28));
    }];
    
    [container addSubview:self.titleLb];
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImgV.mas_right).offset(8);
        make.centerY.offset(0);
    }];

    [container addSubview:self.helpButton];
    [self.helpButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLb.mas_right).offset(4);
        make.centerY.offset(0);
        make.width.height.equalTo(@(28));
    }];

    [container addSubview:self.numberLb];
    [self.numberLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-12);
        make.centerY.offset(0);
    }];

    [self.titleLb setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [self.titleLb setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
}

- (UILabel *)titleLb
{
    if (!_titleLb) {
        _titleLb = UILabel.new;
        _titleLb.font = GCFont(12);
        _titleLb.textColor= [UIColor colorWithHexString:@"#333333"];
        
        
    }
    return _titleLb;
}


- (UILabel *)numberLb
{
    if (!_numberLb) {
        _numberLb = UILabel.new;
        _numberLb.font = GCFont(14);
        _numberLb.textColor= [UIColor colorWithHexString:@"#333333"];
        _numberLb.textAlignment = NSTextAlignmentRight;
    
    }

    return _numberLb;
}

- (UIImageView *)iconImgV
{
    if (!_iconImgV) {
        _iconImgV = UIImageView.new;
    }
    return _iconImgV;
}

- (UIButton *)helpButton
{
    if (!_helpButton) {
        _helpButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *image = [GCGiftModuleService imageNamed:@"paihangbang_icon_rule"];
        [_helpButton setImage:image forState:UIControlStateNormal];
        _helpButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _helpButton.hidden = YES;
        [_helpButton addTarget:self action:@selector(helpButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    return _helpButton;
}


- (void)updateItem:(QX9_GCIncomeCommonItem_MY7 *)model
{
    self.iconImgV.image = [GCMineModuleService imageNamed:model.imageName];
    self.numberLb.text = model.itemTitle;
    self.titleLb.text = model.itemContent;

    // 仅在“未入账收益（积分）”一行展示问号按钮
    BOOL isUnIncomeItem = [model.itemContent isEqualToString:@"未入账收益（积分）"];
    self.helpButton.hidden = !isUnIncomeItem;
}

- (void)helpButtonTapped
{
    NSString *title = @"未入账收益说明";
    NSString *msg = @"未入账收益，是指您在本平台尚未完成实物兑换的累计积分，具体说明如下：\n1. 若您选择【我要兑换】并完成全部兑换流程后：对应未入账收益的积分将即时计入您的积分余额；同时，已完成兑换部分对应的未入账收益将自动扣除。\n2. 若您选择【领取实物】，则会给您兑换实物券码，无对应的积分收益，同时已完成兑换部分对应的未入账收益将自动扣除。";

    QX9_GCCommonProtocolView_MY7 *alertV = [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:title msg:msg];
    UIView *containerView = (UIView *)[alertV viewWithTag:9999];
    containerView.layer.cornerRadius = 10;

    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    [MWAlerter alertMaker:maker];
}

@end
