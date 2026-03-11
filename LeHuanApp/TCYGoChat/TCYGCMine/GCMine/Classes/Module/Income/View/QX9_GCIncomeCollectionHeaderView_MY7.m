//
//  QX9_GCIncomeCollectionHeaderView_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "QX9_GCIncomeCollectionHeaderView_MY7.h"
#import "GCPublic.h"

@interface QX9_GCIncomeCollectionHeaderView_MY7 ()
@property (nonatomic, strong)UILabel *titleLb;

@end

@implementation QX9_GCIncomeCollectionHeaderView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
    
        self.backgroundColor = [UIColor clearColor];
        //[self configUI];
        //[self setupUI];
        
        [self addSubview:self.titleLb];
        
        [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.left.offset(12);
        }];
        
    }
    return self;
}

- (UILabel *)titleLb
{
    if (!_titleLb) {
        _titleLb = UILabel.new;
        _titleLb.font = GCFont(12);
        _titleLb.textColor = [UIColor colorWithHexString:@"#333333"];
    }
    return _titleLb;
}


- (void)updateHeader:(NSString *)title
{
    self.titleLb.text = title;
}

@end
