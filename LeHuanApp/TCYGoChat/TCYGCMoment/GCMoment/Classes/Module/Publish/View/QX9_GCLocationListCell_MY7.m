//
//  GCLocationListCell.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/14.
//

#import "QX9_GCLocationListCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCLocationListCell_MY7 ()
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;
//父标题
@property (nonatomic, strong) UILabel *subTitleLabel;
//分割线
@property (nonatomic, strong) UIView *lineView;
@end

@implementation QX9_GCLocationListCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.cTitleLabel];
        [self.contentView addSubview:self.subTitleLabel];
        [self.contentView addSubview:self.lineView];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.mas_equalTo(16);
            make.height.mas_equalTo(22);
            make.right.mas_equalTo(-16);
        }];
        [self.subTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.equalTo(self.cTitleLabel.mas_bottom).offset(13);
            make.height.mas_equalTo(14);
            make.right.mas_equalTo(-16);
        }];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(0.5);
            make.bottom.right.mas_equalTo(0);
        }];
    }
    return self;
}

/// 刷新cell数据
- (void)reloadCellWithTitle:(NSString *)title subTitle:(NSString *)subTitle showLine:(BOOL)showLine {
    self.cTitleLabel.text = title;
    self.subTitleLabel.text = subTitle;
    self.lineView.hidden = !showLine;
}

#pragma mark - Getter

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.font = GCFont_Regular(16);
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _cTitleLabel;
}

- (UILabel *)subTitleLabel {
    if (!_subTitleLabel) {
        _subTitleLabel = [[UILabel alloc] init];
        _subTitleLabel.font = GCFont_Regular(12);
        _subTitleLabel.textColor = GCColor_Text4;
        _subTitleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _subTitleLabel;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] init];
        _lineView.backgroundColor = [UIColor colorWithHexString:@"#0C101B" alpha:0.05];
    }
    return _lineView;
}

@end
