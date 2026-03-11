//
//  QX9_GCIncomeItemCollectionCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "QX9_GCIncomeItemCollectionCell_MY7.h"
#import "GCPublic.h"

@interface QX9_GCIncomeItemCollectionCell_MY7 ()

@property (nonatomic,strong)UIView *corView;
@property (nonatomic,strong)UILabel *titleLb;
@property (nonatomic,strong)UILabel *desLb;

@end

@implementation QX9_GCIncomeItemCollectionCell_MY7

-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    [self.contentView addSubview:self.corView];
    [self.corView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    GCViewRadius(_corView, 10);
    
    
    [self.corView addSubview:self.titleLb];
    [self.corView addSubview:self.desLb];
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.corView.mas_centerY).offset(-4);
        make.centerX.offset(0);
    }];
    
    [self.desLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.corView.mas_centerY).offset(4);
        make.centerX.offset(0);
    }];
}

#pragma mark - getter
- (UIView *)corView
{
    if (!_corView) {
        _corView = UIView.new;
        _corView.backgroundColor = [UIColor whiteColor];
    }
    return _corView;
}

- (UILabel *)titleLb
{
    if (!_titleLb) {
        _titleLb = UILabel.new;
        _titleLb.font = GCFont(18);
        _titleLb.textColor = [UIColor colorWithHexString:@"#333333"];
        _titleLb.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLb;
}

- (UILabel *)desLb
{
    if (!_desLb) {
        _desLb = UILabel.new;
        _desLb.font = GCFont(12);
        _desLb.textColor = [UIColor colorWithHexString:@"#666666"];
        _desLb.textAlignment = NSTextAlignmentCenter;
    }
    return _desLb;
}


- (void)updateCell:(NSString *)title des:(NSString *)des
{
    self.titleLb.text = title;
    self.desLb.text = des;
}


@end
