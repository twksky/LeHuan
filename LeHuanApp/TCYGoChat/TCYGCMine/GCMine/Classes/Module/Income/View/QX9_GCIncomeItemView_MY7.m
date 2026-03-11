//
//  GCIncomeItemView.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCIncomeItemView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/UIButton+Extension.h>

@interface QX9_GCIncomeItemView_MY7 ()

/// 图标
@property (nonatomic, strong) UIImageView * iconV;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

/// 值
@property (nonatomic, strong) UILabel * valueLab;

/// 值
@property (nonatomic, strong) UILabel * value2Lab;

/// 值单位
@property (nonatomic, copy) NSString * unit;

/// 清单
//@property (nonatomic, strong) UIButton * recordBtn;
@property (nonatomic, strong) UILabel *recordLabel;
@property (nonatomic, strong) UIImageView *recordImgView;


/// 内容子标题1
@property (nonatomic, strong) UILabel *subTitleLabel1;

/// 内容子标题2
@property (nonatomic, strong) UILabel *subTitleLabel2;


@end

@implementation QX9_GCIncomeItemView_MY7

/// 初始化显示
/// @param des 描述
/// @param icon 图标
/// @param unit 单位
- (void)setDes:(NSString *)des icon:(NSString *)icon unit:(NSString *)unit {
    self.desLab.text = des;
    self.iconV.image = [GCMineModuleService imageNamed:icon];
    self.unit = unit;
}

/// 设置值
/// @param value 值
- (void)setValue:(id)value {
    
    NSString * valueStr =  @"";
    if ([value isKindOfClass:[NSString class]]) {
        valueStr =  [NSString stringWithFormat:@"%@",value];
    }
    if (!valueStr.length) valueStr = @"0";

    NSString * str = [NSString stringWithFormat:@"%@%@",valueStr,self.unit];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text1, NSFontAttributeName:GCFont_GilroyBold(30)} range:NSMakeRange(0, valueStr.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text1, NSFontAttributeName:GCFont_Regular(12)} range:NSMakeRange(valueStr.length, str.length - valueStr.length)];
    self.valueLab.attributedText = attStr;
}

/// 设置值2
/// @param value 值
- (void)setValue2:(id)value {
    NSString * valueStr =  @"";
    if ([value isKindOfClass:[NSString class]]) {
        valueStr =  [NSString stringWithFormat:@"%@",value];
    }

    NSString * str = [NSString stringWithFormat:@" 待到账: %@%@ ",valueStr,self.unit];
    self.value2Lab.text = str;
}



- (void)setRecordBtnTitle:(NSString *)text
{
   // [_recordBtn setTitle:text forState:UIControlStateNormal];
   // [_recordBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:3];
    
    self.recordLabel.text = text;
    
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithFrame:frame style:GCIncomeItemViewStyleDefault];
}

- (instancetype)initWithFrame:(CGRect)frame style:(GCIncomeItemViewStyle)style {
    self = [super initWithFrame:frame];
    if (self) {
        self.viewStyle = style;
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    [self addSubview:self.desLab];

        
    [self addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.bottom.offset(0);
        make.width.height.mas_equalTo(80);
    }];
    
    self.backgroundColor  = [UIColor whiteColor];
    self.layer.cornerRadius = 10;
    self.clipsToBounds = YES;
    
    [self addSubview:self.recordImgView];
    //[self addSubview:self.recordBtn];
    [self.recordImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-26);
        make.centerY.offset(0);
    }];
    
    [self addSubview:self.recordLabel];
    [self.recordLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.recordImgView.mas_left).offset(-5);
        make.centerY.offset(0);
    }];
    
    /*
    [self.recordBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:3];
    self.recordBtn.hidden = YES;
    __weak typeof(self) weakSelf = self;
    [self.recordBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        !weakSelf.goRecordBlk?:weakSelf.goRecordBlk();
    }];*/
    
    
    if (self.viewStyle == GCIncomeItemViewStyleDefault) {
        [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(26);
            make.left.offset(26);
        }];
        [self addSubview:self.valueLab];
        [self.valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.desLab);
            make.top.equalTo(self.desLab.mas_bottom).offset(12);
            make.height.greaterThanOrEqualTo(@40);
            make.bottom.offset(-26);
        }];
    } else {
        [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(19);
            make.left.offset(26);
        }];
        [self addSubview:self.subTitleLabel1];
        self.subTitleLabel1.text = @"当前余额";
        [self.subTitleLabel1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.top.mas_equalTo(47);
            make.height.mas_equalTo(16);
        }];
        [self addSubview:self.valueLab];
        [self.valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.top.equalTo(self.subTitleLabel1.mas_bottom);
            make.height.mas_equalTo(40);
            make.bottom.mas_equalTo(-26);
        }];
        [self addSubview:self.value2Lab];
        [self.value2Lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.subTitleLabel1.mas_right).offset(4);
            make.centerY.equalTo(self.subTitleLabel1.mas_centerY);
            make.height.mas_equalTo(16);
            make.right.mas_lessThanOrEqualTo(-90);
        }];
    }
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapActions:)];
    [self addGestureRecognizer:tap];
    
}

#pragma mark- Event

- (void)setShowRecordBtn:(BOOL)showRecordBtn
{
    self.recordLabel.hidden = !showRecordBtn;
    self.recordImgView.hidden = !showRecordBtn;
}

#pragma mark- Getting

- (UIImageView *)iconV {
   if (!_iconV) {
       _iconV = [[UIImageView alloc] init];
   }
   return _iconV;
}

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text4;
       _desLab.font = GCFont_Regular(14);
   }
   return _desLab;
}
       
- (UILabel *)valueLab {
   if (!_valueLab) {
       _valueLab = [[UILabel alloc] init];
       _valueLab.textColor = GCColor_Text1;
       _valueLab.font = GCFont_GilroyBold(30);
   }
   return _valueLab;
}

//- (UIButton *)recordBtn {
//    if (!_recordBtn) {
//        _recordBtn = [UIButton new];
//        [_recordBtn setTitle:@"清单" forState:UIControlStateNormal];
//        [_recordBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//        [_recordBtn setImage:[GCMineModuleService imageNamed:@"incomeBlackArrow"] forState:UIControlStateNormal];
//        _recordBtn.titleLabel.font = GCFont_Regular(14);
//
//    }
//    return _recordBtn;
//}

- (UILabel *)recordLabel
{
    if(!_recordLabel){
        _recordLabel = UILabel.new;
        _recordLabel.textColor = GCColor_Text1;
        _recordLabel.font =  GCFont_Regular(14);
        _recordLabel.text = @"清单";
        _recordLabel.textAlignment = NSTextAlignmentRight;
    }
    return _recordLabel;
}

- (UIImageView *)recordImgView
{
    if(!_recordImgView){
        _recordImgView = UIImageView.new;
        _recordImgView.image = [GCMineModuleService imageNamed:@"incomeBlackArrow"];
        
    }
    return _recordImgView;
}

- (UILabel *)subTitleLabel1 {
    if (!_subTitleLabel1) {
        _subTitleLabel1 = [[UILabel alloc] init];
        _subTitleLabel1.font = GCFont_Regular(11);
        _subTitleLabel1.textColor = GCColor_Text3;
        _subTitleLabel1.textAlignment = NSTextAlignmentLeft;
    }
    return _subTitleLabel1;
}

- (UILabel *)subTitleLabel2 {
    if (!_subTitleLabel2) {
        _subTitleLabel2 = [[UILabel alloc] init];
        _subTitleLabel2.font =  GCFont_Regular(11);
        _subTitleLabel2.textColor = GCColor_Text3;
        _subTitleLabel2.textAlignment = NSTextAlignmentLeft;
    }
    return _subTitleLabel2;
}

- (UILabel *)value2Lab {
   if (!_value2Lab) {
       _value2Lab = [[UILabel alloc] init];
       _value2Lab.textColor = GCColor_Text4;
       _value2Lab.font = GCFont_Regular(10);
       _value2Lab.backgroundColor = [UIColor colorWithHexString:@"#F3F3F5"];
       _value2Lab.layer.masksToBounds = YES;
       _value2Lab.layer.cornerRadius = 8.f;
   }
   return _value2Lab;
}

#pragma mark - actions

- (void)tapActions:(UITapGestureRecognizer *)tap
{
    !self.goRecordBlk?:self.goRecordBlk();
}

@end
