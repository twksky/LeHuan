//
//  GCAuctionTagCell.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCAuctionTagCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCAuctionTagCell_MY7()
//文本
@property (nonatomic, strong) UILabel *textLabel;
//背景
@property (nonatomic, strong) UIView *bgView;
@end

@implementation QX9_GCAuctionTagCell_MY7

- (void)dealloc {
    [self.item removeObserverBlocks];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.contentView addSubview:self.textLabel];
        [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCAuctionTagCellItem_MY7 *)item {
    _item = item;
    [self refreshUI];
    [self.item removeObserverBlocks];
    @weakify(self);
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isSelected) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self refreshUI];
    }];
}

- (void)refreshUI {
    self.textLabel.text = self.item.text;
    self.textLabel.font = self.item.font;
    if (self.item.isSelected) {
        self.textLabel.textColor = GCColor_Red;
        self.bgView.layer.borderColor = GCColor_Red.CGColor;
        self.bgView.layer.borderWidth = 2.f;
        self.bgView.backgroundColor = GCColorFromString(@"#FFE0E8");
    } else {
        self.textLabel.textColor = GCColor_Text1;
        self.bgView.layer.borderColor = GCColorFromString(@"#F7F7F8").CGColor;
        self.bgView.layer.borderWidth = 0.f;
        self.bgView.backgroundColor = GCColorFromString(@"#F7F7F8");
    }
}

#pragma mark - Getter

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.font = GCFont_Regular(11);
        _textLabel.textColor = GCColor_Text1;
        _textLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _textLabel;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = GCColorFromString(@"#F7F7F8");
        _bgView.layer.masksToBounds = YES;
        _bgView.layer.cornerRadius = 8.f;
    }
    return _bgView;
}

@end
