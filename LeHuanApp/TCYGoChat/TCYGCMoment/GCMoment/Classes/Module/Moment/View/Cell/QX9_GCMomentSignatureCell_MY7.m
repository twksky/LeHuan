//
//  GCMomentSignatureCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentSignatureCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMomentModuleService.h>
#import "QX9_GCMomentSignatureCellItem_MY7.h"
#import <YYText/NSAttributedString+YYText.h>

@interface QX9_GCMomentSignatureCell_MY7 ()
@property (nonatomic, strong) UILabel *signatureTextLabel;
@property (nonatomic, strong) UILabel *signatureTimeLabel;
@property (nonatomic, strong) UIImageView *signatureBgView;
@property (nonatomic, strong) CAGradientLayer *bgLayer;
@end

@implementation QX9_GCMomentSignatureCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        CAGradientLayer *bgLayer = [CAGradientLayer layer];
        bgLayer.startPoint = CGPointMake(0, 0);
        bgLayer.endPoint = CGPointMake(1, 0);
        UIColor *startColor = [UIColor colorWithHexString:@"#FFF1F5"];
        UIColor *endColor = [UIColor colorWithHexString:@"#FFFAFB"];
        bgLayer.colors = @[(__bridge id)startColor.CGColor, (__bridge id)endColor.CGColor];
        bgLayer.frame = CGRectMake(0, 0, Screen_W-100, Screen_H);
        self.bgLayer = bgLayer;
        [self.bodyView.layer addSublayer:bgLayer];
        
        self.bodyView.layer.cornerRadius = 6;
        self.bodyView.layer.masksToBounds = YES;
        
        [self.bodyView addSubview:self.signatureBgView];
        [self.bodyView addSubview:self.signatureTextLabel];
        [self.bodyView addSubview:self.signatureTimeLabel];
        [self.signatureTextLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.bottom.mas_equalTo(-34);
        }];
        [self.signatureBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(72, 63));
        }];
        [self.signatureTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.mas_equalTo(-16);
        }];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.bodyView.frame.size.width > 0) {
        self.bgLayer.frame = self.bodyView.bounds;
    }
}

/// 通过item加载cell
- (void)reloadWithItem:(GCMomentBaseCellItem *)item {
    [super reloadWithItem:item];
    if (![item isKindOfClass:QX9_GCMomentSignatureCellItem_MY7.class]) {
        return;
    }
    QX9_GCMomentSignatureCellItem_MY7 *sItem = (QX9_GCMomentSignatureCellItem_MY7 *)item;
    self.signatureTextLabel.text = sItem.signatureContent;
    self.signatureTimeLabel.text = sItem.signatureTime;
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:sItem.signatureContent];
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.lineHeightMultiple = 1.23;
    attr.yy_paragraphStyle = style;
    self.signatureTextLabel.attributedText = attr;
}

#pragma mark - Getter

- (UILabel *)signatureTextLabel {
    if (!_signatureTextLabel) {
        _signatureTextLabel = [[UILabel alloc] init];
        _signatureTextLabel.font = GCFont_Regular(14);
        _signatureTextLabel.textColor = [UIColor colorWithHexString:@"#A0485D"];
        _signatureTextLabel.textAlignment = NSTextAlignmentLeft;
        _signatureTextLabel.numberOfLines = 0;
    }
    return _signatureTextLabel;
}

- (UILabel *)signatureTimeLabel {
    if (!_signatureTimeLabel) {
        _signatureTimeLabel = [[UILabel alloc] init];
        _signatureTimeLabel.font = GCFont_Regular(10);
        _signatureTimeLabel.textColor = [UIColor colorWithHexString:@"#DD94A6"];
        _signatureTimeLabel.textAlignment = NSTextAlignmentRight;
    }
    return _signatureTimeLabel;
}

- (UIImageView *)signatureBgView {
    if (!_signatureBgView) {
        _signatureBgView = [[UIImageView alloc] init];
        _signatureBgView.image = [GCMomentModuleService imageNamed:@"moment_bg_signature"];
    }
    return _signatureBgView;
}

@end
