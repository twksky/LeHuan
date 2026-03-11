//
//  GCGiftCountSelectView.m
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//

#import "QX9_GCGiftCountSelectView_MY7.h"
#import "QX9_GCGiftCountSelectCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "GCGiftAlertViewModel.h"
#import <YYText/YYText.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCGiftCountInputView_MY7.h"
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "MWCache+Disk.h"
#import "GCGiftModel.h"

@interface QX9_GCGiftCountSelectView_MY7 ()<UITableViewDelegate, UITableViewDataSource, YYTextKeyboardObserver>
//个数显示
@property (nonatomic, strong) UILabel *countLabel;
//右箭头icon
@property (nonatomic, strong) UIImageView *iconView;
//列表
@property (nonatomic, strong) UITableView *tableView;
//显示区
@property (nonatomic, strong) UIView *contentView;
//数字输入view
@property (nonatomic, strong) QX9_GCGiftCountInputView_MY7 *countInputView;
@end

@implementation QX9_GCGiftCountSelectView_MY7

- (void)dealloc {
    [[YYTextKeyboardManager defaultManager] removeObserver:self];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.contentView];
        [self.contentView addSubview:self.countLabel];
        [self.contentView addSubview:self.iconView];
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.mas_top).offset(8);
            make.bottom.equalTo(self.mas_bottom).offset(-8);
            make.left.equalTo(self.mas_left).offset(7);
            make.right.equalTo(self.mas_right).offset(-7);
            make.height.mas_equalTo(16);
            make.width.mas_greaterThanOrEqualTo(50);
        }];
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.mas_equalTo(0);
            make.width.mas_greaterThanOrEqualTo(30);
            make.right.equalTo(self.iconView.mas_left).offset(-4);
        }];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(12, 12));
            make.right.mas_equalTo(0);
            make.centerY.mas_equalTo(0);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

- (void)setEnsureBtnName:(NSString *)ensureBtnName {
    _ensureBtnName = ensureBtnName;
    [self.countInputView setEnsureBtnName:ensureBtnName];
}

/// 点击事件
- (void)tapAction {
    if (self.tableView.superview) {
        [self hideTableView];
    } else {
        [self showTableView];
    }
}

/// 隐藏tableView
- (void)hideTableView {
    if ([self.delegate respondsToSelector:@selector(listViewDidHidden)]) {
        [self.delegate listViewDidHidden];
    }
    [UIView animateWithDuration:0.3 animations:^{
        self.tableView.alpha = 0.f;
    } completion:^(BOOL finished) {
        [self.tableView removeFromSuperview];
    }];
}

/// 显示tabelView
- (void)showTableView {
 
    CGFloat y = 6 + 32 * self.selectDataSource.count;
    CGRect frame = CGRectMake(0, -y, MAX(self.bounds.size.width, 100) , 32 * self.selectDataSource.count);
    CGRect targetFrame = [self.superview.superview convertRect:frame fromView:self];
    
    self.tableView.frame = targetFrame;
    [self.superview.superview addSubview:self.tableView];
    [self.tableView reloadData];
    self.tableView.alpha = 0.f;
    
    if ([self.delegate respondsToSelector:@selector(listViewDidShow)]) {
        [self.delegate listViewDidShow];
    }

    [UIView animateWithDuration:0.3 animations:^{
        self.tableView.alpha = 1.f;
    }];
}

- (void)showInputView {
    if ([self.delegate respondsToSelector:@selector(inputViewWillShow)]) {
        [self.delegate inputViewWillShow];
    }

    [[YYTextKeyboardManager defaultManager] removeObserver:self];
    [[YYTextKeyboardManager defaultManager] addObserver:self];
    [self.window addSubview:self.countInputView];
    [self.countInputView becomeFirstResponder];
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
}

#pragma mark - data

- (void)setUseAutoData:(BOOL)useAutoData {
    _useAutoData = useAutoData;
    if (useAutoData) {
        self.selectDataSource = [self items];
    }
}

- (NSArray<QX9_GCGiftAlertCountSelectItem_MY7 *> *)items {
    NSMutableArray *array = [NSMutableArray array];
    [MWCache.giftSendCountList enumerateObjectsUsingBlock:^(GCGiftCountConfigModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCGiftAlertCountSelectItem_MY7 *item = [QX9_GCGiftAlertCountSelectItem_MY7 new];
        item.count = obj.num;
        item.title = obj.name;
        [array addObject:item];
    }];
    [array sortUsingComparator:^NSComparisonResult(QX9_GCGiftAlertCountSelectItem_MY7*  _Nonnull obj1, QX9_GCGiftAlertCountSelectItem_MY7*  _Nonnull obj2) {
        return obj1.count < obj2.count;
    }];
    QX9_GCGiftAlertCountSelectItem_MY7 *item = [QX9_GCGiftAlertCountSelectItem_MY7 new];
    item.count = 0;
    item.title = @"其他数量";
    [array addObject:item];
    return array.copy;
}



#pragma mark - YYTextKeyboardObserver

- (void)keyboardChangedWithTransition:(YYTextKeyboardTransition)transition {
    float inputViewY = Screen_H;
    if (transition.toVisible) {
        inputViewY = transition.toFrame.origin.y-49;
    } else {
        if ([self.delegate respondsToSelector:@selector(inputViewWillHidden)]) {
            [self.delegate inputViewWillHidden];
        }
    }
    [UIView animateWithDuration:transition.animationDuration animations:^{
        self.countInputView.frame = CGRectMake(0, inputViewY, Screen_W, 49);
    }];
}

#pragma mark - UITableViewDelegate, UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.selectDataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCGiftAlertCountSelectItem_MY7 *item = [self.selectDataSource objectAtIndex:indexPath.row];
    QX9_GCGiftCountSelectCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCGiftCountSelectCell_MY7.class) forIndexPath:indexPath];
    [cell reloadWithCount:item.count desc:item.title showLine:self.selectDataSource.count-1 != indexPath.row];
    @weakify(self);
    cell.didSelectHandler = ^{
        @strongify(self);
        if (item.count == 0) {
            [self showInputView];
            [self hideTableView];
            return;
        }
        self.count = item.count;
        [self hideTableView];
    };
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 32.f;
}

#pragma mark - Getter

- (void)setGiftType:(int)giftType {
    _giftType = giftType;
    if (giftType == GCGiftTypeBindBox && self.count > 1) {
        self.count = 1;
    }
    if (giftType == GCGiftTypeShiti) {
        self.count = 1;
        self.hidden = YES;
    }else{
        self.hidden = NO;
    }
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_Bold(12);
        _countLabel.textColor = GCColor_Text3;
        _countLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _countLabel;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCGiftModuleService imageNamed:@"gift_alert_spread"];
    }
    return _iconView;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] init];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.layer.cornerRadius = 10.f;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.userInteractionEnabled = YES;
        [_tableView registerClass:[QX9_GCGiftCountSelectCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCGiftCountSelectCell_MY7.class)];
    }
    return _tableView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] initWithFrame:CGRectZero];
    }
    return _contentView;
}

- (void)setCount:(NSUInteger)count {
    _count = count;
    if (self.giftType == GCGiftTypeBindBox && count > 1) {
        _count = 1;
        MWToast.showMsg(@"盲盒礼物单次只能送一个哦~");
    }

    NSString *text = [NSString stringWithFormat:@"送 %lu 个", _count];
    NSRange range = [text rangeOfString:@(_count).stringValue];
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:text];
    [attr yy_setColor:[UIColor colorWithHexString:@"#F53A67"] range:range];
    self.countLabel.attributedText = attr;
    CGFloat width = ceilf([self.countLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, self.countLabel.height)].width);
    [self.countLabel mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_greaterThanOrEqualTo(width);
    }];
}

- (QX9_GCGiftCountInputView_MY7 *)countInputView {
    if (!_countInputView) {
        _countInputView = [[QX9_GCGiftCountInputView_MY7 alloc] initWithFrame:CGRectMake(0, Screen_H, Screen_W, 49)];
        @weakify(self);
        _countInputView.textDidInputHandler = ^(NSString * _Nonnull text) {
            @strongify(self);
            if (self.giftType == GCGiftTypeBindBox && text.integerValue > 1) {
                MWToast.showMsg(@"盲盒礼物单次只能送一个哦~");
                return;
            }
            self.count = text.integerValue;
            if (self.delegate && [self.delegate respondsToSelector:@selector(didInputCustomNum:)]) {
                [self.delegate didInputCustomNum:text];
            }
        };
    }
    return _countInputView;
}

@end
