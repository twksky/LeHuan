//
//  QX9_GCMineListTitleCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/28.
//

#import "QX9_GCMineListTitleCell_MY7.h"
#import "GCPublic.h"


@interface QX9_GCMineListTitleCell_MY7 ()

@end

@implementation QX9_GCMineListTitleCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
       // self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setUpUI];
        
    }
    return self;
}

- (void)setUpUI
{
    UIView *contanerView = UIView.new;
    CGFloat offsetX = 10;
    CGFloat containerH = 30;
    CGFloat containerW = Screen_W - offsetX*2;
    contanerView.frame = CGRectMake(offsetX, 0,containerW,containerH);
    contanerView.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:contanerView];
    
    contanerView.cornerTop = 10;
    

    UILabel *titleLb = UILabel.new;
    titleLb.font = Fnt(16);
    [contanerView addSubview:titleLb];
    titleLb.textColor = Color(@"#333333");
    titleLb.text = @"其他设置";
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(13);
        make.left.offset(16);
        make.height.equalTo(@(16));
    }];
    
}
@end
