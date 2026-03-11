//
//  QX9_GCMineSecondOperationCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineListOpCell_MY7.h"
#import "GCPublic.h"



@interface QX9_GCMineListOpCell_MY7 ()

@property (nonatomic,strong)UIView *containerV;

@property (nonatomic, strong)UIImageView *iconImgV;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UIImageView *arrowImgV;
@property (nonatomic, strong)UIView *lineView;

@end

@implementation QX9_GCMineListOpCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];
        
    }
    return self;
}

- (void)setUpUI
{
    CGFloat offsetX = 10;
    [self.contentView addSubview:self.containerV];
    self.containerV.frame = CGRectMake(offsetX, 0, Screen_W-offsetX*2, 54);
    
    
    [self.containerV addSubview:self.iconImgV];
    [self.containerV addSubview:self.titleLb];
    [self.containerV addSubview:self.arrowImgV];
    
    
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.containerV.mas_centerY);
        make.left.equalTo(self.containerV.mas_left).offset(16);
        make.width.height.equalTo(@(33));
    }];
    
    [self.arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.containerV.mas_centerY);
        make.right.equalTo(self.containerV.mas_right).offset(-16);
        make.width.height.equalTo(@(16));
    }];
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.containerV.mas_centerY);
        make.left.equalTo(self.iconImgV.mas_right).offset(10);
        make.height.equalTo(@(20));
    }];
    
    [self.containerV addSubview:self.lineView];
    
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.containerV.mas_bottom);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.equalTo(@(0.5));
    }];
    
}


- (void)updateCell:(QX9_GCMineOperationItem_MY7 *)op
{
    self.lineView.hidden = op.lastIndex;
    
    if(op.firstIndex){
        [self.containerV roundCornerRadius:@[@16,@0,@0,@16]];
    }else{
        [self.containerV roundCornerRadius:@[@0,@0,@0,@0]];
    }
    
    if(op.lastIndex){
        [self.containerV roundCornerRadius:@[@0,@16,@16,@0]];
    }
    
    self.iconImgV.image = [UIImage imageNamed:op.imgName];
    self.titleLb.text = op.opName;
}



#pragma mark - getter




- (UIView *)containerV
{
    if(!_containerV){
        _containerV = UIView.new;
        _containerV.backgroundColor = Color(@"#F8F9FB");
    }
    return _containerV;
}

- (UIImageView *)iconImgV
{
    if(!_iconImgV){
        _iconImgV = UIImageView.new;
        //_iconImgV.image = [UIImage imageNamed:<#(NSString *)#>]
    }
    return _iconImgV;
}

- (UIImageView *)arrowImgV
{
    if(!_arrowImgV){
        _arrowImgV = UIImageView.new;
        _arrowImgV.image = [UIImage imageNamed:@"incomeBlackArrow"];
    }
    return _arrowImgV;
}

- (UILabel *)titleLb
{
    if(!_titleLb){
        _titleLb = UILabel.new;
        _titleLb.font = Fnt(14);
        _titleLb.textColor = Color(@"#1B1B1B");
    }
    return _titleLb;
}

- (UIView *)lineView
{
    if(!_lineView){
        _lineView = UIView.new;
        _lineView.backgroundColor = Color(@"#000000,0.2");
        
    }
    return _lineView;
}

@end
