//
//  QX9_GCImproveInfoBaseView_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCImproveInfoBaseView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCImproveInfoBaseView_MY7 ()

@property (nonatomic,strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic,strong)UIView *lineView;

@end

@implementation QX9_GCImproveInfoBaseView_MY7


- (instancetype)init
{
    self = [super init];
    if(self){
        
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    self.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.container];
   
    
    CGFloat offsetX = 32;
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self).insets(UIEdgeInsetsMake(0, offsetX, 0, offsetX));
    }];
    self.container.layer.cornerRadius = 25;
    
    
    
    /*
    [self.container addSubview:self.titleLabel];
    [self.container addSubview:self.lineView];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(self.container);
        make.width.equalTo(@(70));
    }];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(self.container);
        make.width.equalTo(@(70));
    }];
    self.lineView.layer.cornerRadius = 1.5;
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.container.mas_centerY);
        make.left.equalTo(self.titleLabel.mas_right);
        make.width.equalTo(@(3));
        make.height.equalTo(@(22));
    }];*/
    
}


- (void)setTitleText:(NSString *)text
{
   // self.titleLabel.text = text;
}


#pragma mark - getter

- (UIView *)container
{
    if(!_container){
        _container = [UIView new];
        _container.backgroundColor = [UIColor colorWithHexString:@"#F3F3F7"];
        //_container.backgroundColor = [UIColor req];
    }
    return _container;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = UIColor.blackColor;
    }
    return _titleLabel;
}

- (UIView *)lineView
{
    if(!_lineView){
        _lineView = UIView.new;
        _lineView.backgroundColor = [UIColor colorWithRed:212/255.0f green:212/255.0f blue:212/255.0f alpha:1.0f];
    }
    return _lineView;
}

@end
