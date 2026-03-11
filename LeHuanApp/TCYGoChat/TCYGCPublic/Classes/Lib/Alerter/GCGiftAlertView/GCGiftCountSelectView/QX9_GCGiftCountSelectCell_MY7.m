//
//  GCGiftCountSelectCell.m
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//

#import "QX9_GCGiftCountSelectCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCGiftCountSelectCell_MY7 ()
//个数
@property (nonatomic, strong) UILabel *countLabel;
//描述
@property (nonatomic, strong) UILabel *descLabel;
//分割线
@property (nonatomic, strong) UIView *lineView;
//居中标题
@property (nonatomic, strong) UILabel *centerTitleLabel;
@end

@implementation QX9_GCGiftCountSelectCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.countLabel];
        [self.contentView addSubview:self.descLabel];
        [self.contentView addSubview:self.lineView];
        [self.contentView addSubview:self.centerTitleLabel];
        
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(8);
            make.centerY.mas_equalTo(0);
            make.width.mas_equalTo(28);
        }];
        [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(42);
            make.centerY.mas_equalTo(0);
            make.right.mas_lessThanOrEqualTo(10);
        }];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0.5);
            make.left.mas_equalTo(8);
            make.right.mas_equalTo(-8);
            make.bottom.mas_equalTo(0);
        }];
        [self.centerTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.right.mas_equalTo(-10);
            make.centerY.mas_equalTo(0);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 刷新cell数据
/// @param count 个数
/// @param desc 描述
/// @param showLine 是否显示分割线
- (void)reloadWithCount:(NSUInteger)count desc:(NSString *)desc showLine:(BOOL)showLine {
    if (count > 0) {
        self.countLabel.text = @(count).stringValue;
        self.descLabel.text = desc;
        self.centerTitleLabel.hidden = YES;
        self.countLabel.hidden = NO;
        self.descLabel.hidden = NO;
    } else {
        self.centerTitleLabel.hidden = NO;
        self.countLabel.hidden = YES;
        self.descLabel.hidden = YES;
        self.centerTitleLabel.text = desc;
    }
    self.lineView.hidden = !showLine;
}

- (void)tapAction {
    !self.didSelectHandler ?: self.didSelectHandler();
}

#pragma mark - Getter

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_GilroyBold(12);
        _countLabel.textColor = [UIColor colorWithHexString:@"#F53A67"];
        _countLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _countLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = GCFont_Regular(12);
        _descLabel.textColor = GCColor_Text3;
        _descLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _descLabel;
}

- (UILabel *)centerTitleLabel {
    if (!_centerTitleLabel) {
        _centerTitleLabel = [[UILabel alloc] init];
        _centerTitleLabel.font = GCFont_Regular(12);
        _centerTitleLabel.textColor = GCColor_Text3;
        _centerTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _centerTitleLabel;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] init];
        _lineView.backgroundColor = GCColor_Line;
    }
    return _lineView;
}

@end
