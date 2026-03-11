//
//  QX9_GCRollChatCell_MY7.m
//  GCHome
//
//  Created by Apple on 2023/4/1.
//

#import "QX9_GCRollChatCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRollChatCell_MY7 ()

@property (nonatomic, strong)UIImageView *iconImg;

@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UILabel *subTitleLabel;



@end

@implementation QX9_GCRollChatCell_MY7


- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI
{
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    

    
    
    [self.contentView addSubview:self.iconImg];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.subTitleLabel];
    
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.left.equalTo(self.contentView.mas_left).offset(5);
        make.height.width.equalTo(@(40));
    }];
    
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconImg.mas_top);
        make.left.equalTo(self.iconImg.mas_right).offset(5);
        make.right.equalTo(self.contentView.mas_right).offset(-8);
        make.height.equalTo(@(20));
    }];
    
    [self.subTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.iconImg.mas_bottom);
        make.left.equalTo(self.iconImg.mas_right).offset(5);
        make.right.equalTo(self.contentView.mas_right).offset(-5);
        make.height.equalTo(@(20));
    }];
    
  
    
}




- (void)updateItem:(GCUserRollChatItem *)item
{
    _titleLabel.text = item.nickName;
    _subTitleLabel.text = item.content ?: @"";
    [_iconImg sd_setImageWithURL:[NSURL URLWithString:item.iconUrl]];
}

#pragma mark - getter

- (UIImageView *)iconImg
{
    if(!_iconImg){
        _iconImg = UIImageView.new;
        _iconImg.layer.cornerRadius = 20;
        _iconImg.clipsToBounds = YES;
        _iconImg.userInteractionEnabled = YES;
        _iconImg.contentMode = UIViewContentModeScaleAspectFill;
        _iconImg.backgroundColor = [UIColor whiteColor];
    }
    
    return _iconImg;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        //_titleLabel.textColor = GCColor_Text1;
        _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.font = GCFont_Bold(12);
    }
    return _titleLabel;
}

- (UILabel *)subTitleLabel
{
    if(!_subTitleLabel){
        _subTitleLabel = UILabel.new;
       // _subTitleLabel.textColor = GCColor_Text2;
        _subTitleLabel.font = GCFont(12);
        _subTitleLabel.textColor = [UIColor colorWithWhite:1 alpha:0.8];
        
    }
    return _subTitleLabel;
}



@end
