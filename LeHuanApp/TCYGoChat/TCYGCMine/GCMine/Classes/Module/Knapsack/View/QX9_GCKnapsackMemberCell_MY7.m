//
//  QX9_KnapsackMemberCell_MY7.m
//  GCMine
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCKnapsackMemberCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCKnapsackCommonModel_MY7.h"

@interface QX9_GCKnapsackMemberCell_MY7 ()

@property (nonatomic, strong)UIImageView *iconView;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIView  *container;
@property (nonatomic, strong)UILabel *timeLabel;

@property (nonatomic, strong) QX9_GCKnapsackVipModel_MY7 *propModel;

@end

@implementation QX9_GCKnapsackMemberCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews
{
    [self.contentView addSubview:self.container];
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.timeLabel];
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top);
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.height.equalTo(@(80));
    }];
    
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(10);
        make.left.equalTo(self.container.mas_left).offset(20);
        make.width.equalTo(@(60));
        make.height.equalTo(@(60));
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconView.mas_top);
        make.left.equalTo(self.iconView.mas_right).offset(15);
        make.right.equalTo(self.container.mas_right).offset(-10);
        make.height.equalTo(@(30));
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.iconView.mas_bottom);
        make.left.equalTo(self.titleLabel.mas_left);
        make.right.equalTo(self.titleLabel.mas_right);
        make.height.equalTo(@(30));
    }];
    
}

- (void)updateItem:(QX9_GCKnapsackVipModel_MY7 *)model
{
    
    _propModel = model;
    
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:[_propModel.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
    self.titleLabel.text = [NSString stringWithFormat:@"%@天会员",@(_propModel.days)];
    
    
    NSString *banDate = [[NSDate dateWithTimeIntervalSince1970:_propModel.vip_expire] stringWithDateFormat:@"yyyy.MM.dd"];
    //NSString *time = 
    
    self.timeLabel.text = [NSString stringWithFormat:@"有效期至%@",banDate];
}

#pragma mark - Getter

- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.backgroundColor = UIColor.whiteColor;
        _container.layer.cornerRadius = 10;
    }
    return _container;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}


- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = GCColor_Text1;
        
    }
    return _titleLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = GCFont_Regular(12);
        _timeLabel.textColor = GCColor_Text3;
    }
    return _timeLabel;
}

@end
