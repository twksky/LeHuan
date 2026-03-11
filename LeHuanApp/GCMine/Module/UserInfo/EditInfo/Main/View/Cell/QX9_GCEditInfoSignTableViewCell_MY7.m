//
//  GCEditInfoSignTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoSignTableViewCell_MY7.h"
@interface QX9_GCEditInfoSignTableViewCell_MY7 ()
/** 签名 */
@property (nonatomic, strong) UILabel *signLab;
@end

@implementation QX9_GCEditInfoSignTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI




-(void)configSubviews
{
    UIView *cornerView = self.cornerView;
    GCViewRadius(cornerView, 6);
   // CGFloat lineOffsetX = 10;
    CGFloat cornerOffsetX = 10;
    
    
    
    // 主标题
    self.mainLab.font = Fnt(16);
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        make.height.mas_equalTo(20);
        make.width.mas_lessThanOrEqualTo(100);
    }];

    [self.contentView addSubview:self.lineImgV];
    [self.contentView sendSubviewToBack:self.lineImgV];
    [self.lineImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mainLab.mas_bottom);
        make.centerX.equalTo(self.mainLab.mas_centerX);
        make.width.equalTo(@(68));
        make.height.equalTo(@(5));
    }];
    
    [self.contentView addSubview:self.awardLab];
    
    self.awardLab.backgroundColor = [UIColor clearColor];
    self.awardLab.layer.borderColor = Color(@"#9F3AFF").CGColor;
    self.awardLab.layer.borderWidth = 1.0f;
    GCViewRadius(self.awardLab, 10);
    
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(10);
        //make.right.offset(-16);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    
    [cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainLab.mas_bottom).offset(5);
        make.left.offset(cornerOffsetX);
        make.right.offset(-cornerOffsetX);
        make.height.mas_greaterThanOrEqualTo(@(40));
        make.bottom.offset(0);
    }];
    
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(40);
        make.top.offset(0);
       // make.centerY.equalTo(.mas_centerY);
    }];
    
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.subLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    
    [cornerView addSubview:self.placeLb];
    
    [self.placeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.centerY.equalTo(self.subLab.mas_centerY);
    }];
    
    self.placeLb.text = @"添加标签让对方更快了解你~";
    
    [cornerView addSubview:self.signLab];
    // 个性签名
    [self.signLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(13);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-30);
        make.height.mas_greaterThanOrEqualTo(14);
        make.bottom.mas_equalTo(-13);
    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    self.signLab.text = itemModel.desc;
   // self.subLab.text = @"123";
   
   
    self.placeLb.hidden = self.signLab.text.length>0;
    self.awardLab.text = [NSString stringWithFormat:@"  %@  ",itemModel.award?:@""];
}

/** signLab */
-(UILabel *)signLab{
    if (!_signLab) {
        _signLab = [UILabel new];
        _signLab.textColor = GCColor_Text4;
        _signLab.font = Fnt(12);
        _signLab.numberOfLines = 0;
        //[self.contentView addSubview:_signLab];
    }
    return _signLab;
}

@end
