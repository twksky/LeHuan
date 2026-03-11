//
//  QX9_GCIncomeSectionHeaderView_MY7.m
//  GCMine
//
//  Created by Apple on 2024/5/17.
//

#import "QX9_GCIncomeSectionHeaderView_MY7.h"
#import "GCPublic.h"
#import "UIView+SDCorner.h"

@interface QX9_GCIncomeSectionHeaderView_MY7 ()

@property (nonatomic, strong)UILabel *titleLb;


@end

@implementation QX9_GCIncomeSectionHeaderView_MY7

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.contentView.backgroundColor = UIColor.clearColor;
        [self setUpUI];
      
    }
    return self;
}


- (void)setUpUI
{
    UIView *corView = UIView.new;
    corView.backgroundColor = UIColor.whiteColor;
    CGFloat offsetX = 12;
    
    corView.frame = CGRectMake(offsetX, 12, Screen_W-offsetX*2, 44);
    [self.contentView addSubview:corView];
    
    [corView viewTopCornerRadius:16 borderColor:nil];
    
    UILabel *titleLable = UILabel.new;
    titleLable.font =GCFont(14);
    titleLable.textColor = [UIColor colorWithHexString:@"#333333"];
    [corView addSubview:titleLable];
    
    [titleLable mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.centerY.offset(0);
    }];
    self.titleLb =titleLable;
}


- (void)relaodSectionLb:(NSString *)text
{
    self.titleLb.text = text;
}

@end



@implementation QX9_GCIncomeSectionFooterView_MY7


- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.contentView.backgroundColor = UIColor.clearColor;
        
        
        UIView *corView = UIView.new;
        corView.backgroundColor = UIColor.whiteColor;
        CGFloat offsetX = 12;
        
        corView.frame = CGRectMake(offsetX, 0, Screen_W-offsetX*2, 20);
        [self.contentView addSubview:corView];
        
        [corView viewBottomCornerRadius:16 borderColor:nil];
      
    }
    return self;
}

@end
