//
//  GCHomeFilterTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import "QX9_GCHomeFilterTableViewCell_MY7.h"
#import "GCPublic.h"


@interface QX9_GCHomeFilterTableViewCell_MY7 ()

@property (nonatomic, strong)UIView *cornerView;

/** 主标题 */
@property (nonatomic, strong) UILabel *mainLab;
/** 副标题 */
@property (nonatomic, strong) UILabel *subLab;
/** 箭头 */
@property (nonatomic, strong) UIImageView *arrowImg;
/** 分割线 */
@property (nonatomic, strong) UIView *lineView;
@end

@implementation QX9_GCHomeFilterTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setItemModel:(QX9_GCHomeFilterItemModel_MY7 *)itemModel{
    _itemModel = itemModel;
    self.mainLab.text = itemModel.mainTitle;
    self.subLab.text = itemModel.subTitle;
}

#pragma mark -- UI

-(void)configSubviews{
    
    UIView *cornView = self.cornerView;
    [self.contentView addSubview:self.cornerView];
    
    CGFloat offsetX = 16;
    [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.bottom.offset(0);
    }];
    
    [cornView addSubview:self.mainLab];
    
    
    [_mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
       // make.top.mas_equalTo(16);
        make.centerY.equalTo(cornView.mas_centerY);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    
    [cornView addSubview:self.subLab];
    
    [_subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
   // [self mainLab];
   
    //[self arrowImg];
   // [self lineView];
    
    [cornView addSubview:self.arrowImg];
    [_arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
}
#pragma mark -- lazy


- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = Color(@"#F3F4F9");
        GCViewRadius(_cornerView, 6.0f);
    }
    return _cornerView;
}

/** mainLab */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = Color(@"#333333");
        _mainLab.font = Fnt(14);
    }
    return _mainLab;
}
/** subLab */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textAlignment = 2;
        _subLab.textColor = Color(@"#999999");
        _subLab.font = Fnt(12);
        
    }
    return _subLab;
}

- (UIImageView *)arrowImg {
    if (!_arrowImg) {
        _arrowImg = [[UIImageView alloc] init];
        _arrowImg.image = [UIImage imageNamed:@"icon_arrow_list"];
        
    }
    return _arrowImg;
}
/** lineView */
- (UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColor_Cell_Line;
        [self.contentView addSubview:_lineView];
        [_lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(0.5);
            make.bottom.right.mas_equalTo(self.contentView);
        }];
    }
    return _lineView;
}
@end
