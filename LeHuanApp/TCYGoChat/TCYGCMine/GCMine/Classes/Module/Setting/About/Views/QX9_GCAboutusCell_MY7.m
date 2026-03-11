//
//  QX9_GCAboutusCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/30.
//

#import "QX9_GCAboutusCell_MY7.h"
#import "GCPublic.h"
#import "QX9_GCSettingCellItemModel_MY7.h"

@interface QX9_GCAboutusCell_MY7 ()

@property (nonatomic, strong)UIView *cornerView;

@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UIImageView* rightArrIcon;

@end

@implementation QX9_GCAboutusCell_MY7

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setupView];
        
    }
    return self;
}

- (void)setupView
{
    [self.contentView addSubview:self.cornerView];
    [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(10);
        make.right.offset(-10);
        make.height.equalTo(@(40));
        make.bottom.offset(-10);
    }];
    
    UIView *cornerView = self.cornerView;
    [cornerView addSubview:self.titleLabel];
    [cornerView addSubview:self.rightArrIcon];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(13);
    }];
    
    [self.rightArrIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.offset(-13);
        make.width.height.mas_equalTo(22);
    }];
    
}

- (void)updateCell:(QX9_GCSettingCellItemModel_MY7*)model
{
    self.titleLabel.text = model.title;
}
#pragma mark - getter
- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_cornerView, 10);
    }
    return _cornerView;
}

- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont(14);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#03081B"];
    }
    return _titleLabel;
}

- (UIImageView *)rightArrIcon {
    if (!_rightArrIcon) {
        _rightArrIcon = [[UIImageView alloc] init];
        _rightArrIcon.userInteractionEnabled = YES;
        _rightArrIcon.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    }
    return _rightArrIcon;
}

@end
