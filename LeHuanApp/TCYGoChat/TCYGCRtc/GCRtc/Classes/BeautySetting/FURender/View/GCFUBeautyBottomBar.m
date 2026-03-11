//
//  GCFUBeautyBottomBar.m
//  GCRtc
//
//  Created by alfie on 2022/5/27.
//

#import "GCFUBeautyBottomBar.h"
#import <GCPublic/GCPublic.h>

@implementation GCFUBeautyCollectionViewCell
//- (instancetype)initWithFrame:(CGRect)frame {
//    if (self = [super initWithFrame:frame]) {
//
//    }
//    return self;
//}

- (UILabel *)textLb {
    if (!_textLb) {
        _textLb = [[[UILabel.new makeTextColor:GCColor_Text4] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentCenter)];
        [self.contentView addSubview:_textLb];
    }
    return _textLb;
}

- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = UIImageView.new;
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        [_imgView roundCornerRadius:22 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_imgView];
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.top.offset(0);
            make.width.height.offset(44);
        }];
    }
    return _imgView;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = UIView.new;
        [_bgView roundCornerRadius:22 borderWidth:0 borderColor:nil];
        [self.contentView insertSubview:_bgView atIndex:0];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.top.offset(0);
            make.width.height.offset(44);
        }];
    }
    return _bgView;
}

- (UIImageView *)coverView {
    if (!_coverView) {
        _coverView = UIImageView.new;
        [_coverView roundCornerRadius:22 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_coverView];
        [_coverView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.top.offset(0);
            make.width.height.offset(44);
        }];
    }
    return _coverView;
}
@end


@interface GCFUBeautyBottomBar () <UICollectionViewDelegate, UICollectionViewDataSource>

/** 容器 */
@property (nonatomic, strong) UIView             *contentView;

/** 毛玻璃背景 */
@property (nonatomic, strong) UIVisualEffectView *effectView;

/** 美颜类型 */
@property (nonatomic, strong) UICollectionView   *segmentView;

/** 美颜子类型 */
@property (nonatomic, strong) UICollectionView   *itemView;

/** 重置按钮 */
@property (nonatomic, strong) UIButton         *resetBtn;

/** 保存按钮 */
@property (nonatomic, strong) UIButton         *saveBtn;

/** 数据源 */
@property (nonatomic, strong) GCBeautyModel    *data;

@end

@implementation GCFUBeautyBottomBar

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        // 容器
        _contentView = [UIView.new makeBackgroundColor:nil];
        [self addSubview:_contentView];
        UIBezierPath *bezier = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height) byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight cornerRadii:CGSizeMake(8, 8)];
        CAShapeLayer *shaperLayer = CAShapeLayer.layer;
        shaperLayer.path = bezier.CGPath;
        _contentView.layer.mask = shaperLayer;
        [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.bottom.offset(0);
            make.height.offset(144 + SafeArea_H);
        }];
        
        // slider
        _slider = MWSlider.new;
        _slider.minimumTrackTintColor = GCColor_Main;
        _slider.maximumTrackTintColor = [UIColor colorWithWhite:1 alpha:0.3];
        _slider.tipEnable = YES;
        _slider.tipLabel.font = GCFont_GilroyBold(22);
        [_slider setThumbImage:[GCRtcModuleService imageNamed:@"rtc_beautySetting_slider"] forState:UIControlStateNormal];
        _slider.frame = CGRectMake(99, 0, self.frame.size.width - 115, 18);
        [self addSubview:_slider];
        [_slider mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(99);
            make.right.offset(-16);
            make.height.offset(18);
            make.bottom.equalTo(self.contentView.mas_top).offset(-16);
        }];
        
        // 毛玻璃
        UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
        _effectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
        [self.contentView addSubview:_effectView];
        [_effectView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];

        // 美颜类型
        {
            UICollectionViewFlowLayout *layout = UICollectionViewFlowLayout.new;
            layout.itemSize = CGSizeMake(44, 54);
            layout.sectionInset = UIEdgeInsetsMake(0, 12, 0, 0);            layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
            _segmentView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, Screen_W - 100, layout.itemSize.height) collectionViewLayout:layout];
            [_segmentView registerClass:GCFUBeautyCollectionViewCell.class forCellWithReuseIdentifier:@"GCFUBeautySegmentCollectionViewCell"];
            _segmentView.delegate = self;
            _segmentView.dataSource = self;
            _segmentView.showsHorizontalScrollIndicator = NO;
            _segmentView.backgroundColor = UIColor.clearColor;
            [self.contentView addSubview:_segmentView];
        }
        
        // 美颜子类型
        {
            UICollectionViewFlowLayout *layout = UICollectionViewFlowLayout.new;
            layout.itemSize = CGSizeMake(60, 70);
            layout.sectionInset = UIEdgeInsetsMake(0, 12, 0, 0);
            layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
            _itemView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 58, Screen_W, layout.itemSize.height) collectionViewLayout:layout];
            [_itemView registerClass:GCFUBeautyCollectionViewCell.class forCellWithReuseIdentifier:@"GCFUBeautyItemCollectionViewCell"];
            _itemView.delegate = self;
            _itemView.dataSource = self;
            _itemView.backgroundColor = UIColor.clearColor;
            _itemView.showsHorizontalScrollIndicator = NO;
            [self.contentView addSubview:_itemView];
        }
        
        // 开关按钮
        _switchBtn = [[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_beautySetting_switch_off"]] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_beautySetting_switch_on"]];
        [_switchBtn addTarget:self action:@selector(switchBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_switchBtn];
        [_switchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(71);
            make.height.offset(30);
            make.left.offset(16);
            make.bottom.equalTo(self.contentView.mas_top).offset(-10);
        }];
        
        // 保存按钮
        _saveBtn = [[[UIButton.new makeTitle:@"保存"] makeTitleColor:UIColor.whiteColor] makeTitleFont:GCFont_Regular(12)];
        _saveBtn.backgroundColor = GCColor_Main;
        [_saveBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [_saveBtn addTarget:self action:@selector(saveBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self.contentView addSubview:_saveBtn];
        [_saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(36);
            make.height.offset(26);
            make.right.offset(-16);
            make.top.offset(13);
        }];
        
        // 重置按钮
        _resetBtn = [[[UIButton.new makeTitle:@"重置"] makeTitleColor:GCColor_Text5] makeTitleFont:GCFont_Regular(12)];
        _resetBtn.backgroundColor = [GCColor_Background colorWithAlphaComponent:0.1];
        [_resetBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [_resetBtn addTarget:self action:@selector(resetBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self.contentView addSubview:_resetBtn];
        [_resetBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.width.top.height.equalTo(self.saveBtn);
            make.right.equalTo(self.saveBtn.mas_left).offset(-10);
        }];
        
    }
    return self;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return collectionView == _segmentView ? 3 : self.data.selectedItems.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    // 美颜类型
    if (collectionView == _segmentView) {
        GCFUBeautyCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCFUBeautySegmentCollectionViewCell" forIndexPath:indexPath];
        cell.textLb.text = @[@"美肤", @"美型", @"滤镜", @"妆容"][indexPath.item];
        cell.textLb.textColor = (indexPath.item == self.data.selectedSegmentIndex) ? GCColor_Main : GCColor_Text4;
        [cell.textLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
        return cell;
    }
    // 美颜子类型
    GCFUBeautyCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCFUBeautyItemCollectionViewCell" forIndexPath:indexPath];
    GCBeautyItemModel *item = self.data.selectedItems[indexPath.item];
    cell.textLb.text = item.title;
    cell.textLb.textColor = (item.isSelected && self.data.beautyEnable) ? GCColor_Main : GCColor_Text4;
    cell.imgView.image = [GCRtcModuleService imageNamed:item.icon];
    if (self.data.isSpecial) {
        // 妆容、滤镜背景
        cell.imgView.alpha = 1;
        if (self.data.beautyEnable) {
            // 开关打开
            if (indexPath.item == 0) {
                // 第一个无，不使用遮罩，使用背景
                if (item.isSelected) {
                    cell.imgView.image = [GCRtcModuleService imageNamed:@"beauty_none_selected"];
                }
                cell.coverView.image = nil;
            } else {
                cell.coverView.image = item.isSelected ? [GCRtcModuleService imageNamed:@"beauty_cover"] : nil;
            }
        } else {
            // 开关关闭
            if (indexPath.item == 0) {
                // 第一个无，不使用遮罩，使用背景
                cell.imgView.image = [GCRtcModuleService imageNamed:@"beauty_none_selected"];
            }
            cell.coverView.image = nil;
        }
        cell.bgView.backgroundColor = nil;
    } else {
        // 美肤、美型背景
        if (self.data.beautyEnable) {
            // 开关打开
            cell.bgView.backgroundColor = item.isSelected ? [UIColor colorWithHexString:@"#D30033"] : nil;
            cell.imgView.alpha = 1;
        } else {
            // 开关关闭
            cell.bgView.backgroundColor = nil;
            cell.imgView.alpha = 0.3;
        }
        cell.coverView.image = nil;
    }
    [cell.textLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.bottom.offset(0);
    }];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (collectionView == _segmentView) {
        if ([self.delegate respondsToSelector:@selector(bottomBar:didSelectedSegmentAtIndex:)]) {
            [self.delegate bottomBar:self didSelectedSegmentAtIndex:indexPath.item];
        }
        return;
    }
    if ([self.delegate respondsToSelector:@selector(bottomBar:didSelectedItemAtIndex:)]) {
        [self.delegate bottomBar:self didSelectedItemAtIndex:indexPath.item];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCBeautyModel *)data {
    self.data = data;
    if (self.data.beautyEnable) {
        self.switchBtn.selected = YES;
        GCBeautyItemModel *item = self.data.selectedItems[self.data.selectedItemIndex];
        self.slider.position = item.isBidirection ? MWSliderPositionCenter : MWSliderPositionLeft;
        self.slider.value = item.value / item.ratio;
        if (self.data.isSpecial) {
            // 妆容和滤镜特殊类型，选中第一个时（无）隐藏slider
            self.slider.hidden = !self.data.selectedItemIndex;
        } else {
            self.slider.hidden = NO;
        }
    } else {
        self.switchBtn.selected = NO;
        self.slider.hidden = YES;
    }
    [self.segmentView reloadData];
    [self.itemView reloadData];
}

/// 滚动到选中位置
- (void)scrollToSelectedItem {
    [self.itemView scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:self.data.selectedItemIndex inSection:0] atScrollPosition:(UICollectionViewScrollPositionCenteredHorizontally) animated:NO];
}


#pragma mark - 事件
/// 重置
- (void)resetBtnAction {
    if ([self.delegate respondsToSelector:@selector(resetActionOnBottomBar:)]) {
        [self.delegate resetActionOnBottomBar:self];
    }
}

/// 保存
- (void)saveBtnAction {
    if ([self.delegate respondsToSelector:@selector(saveActionOnBottomBar:)]) {
        [self.delegate saveActionOnBottomBar:self];
    }
}

/// 开关
- (void)switchBtnAction {
    self.switchBtn.selected = !self.switchBtn.selected;
    if ([self.delegate respondsToSelector:@selector(switchActionOnBottomBar:)]) {
        [self.delegate switchActionOnBottomBar:self];
    }
}


#pragma mark - 设置选中
//- (void)attachSelectedPlan:(NSInteger)index selectedBeautySettingoption:(GCBeautySettingOption)beautySettingOption {
//
//    // 选中方案按钮
//    UIButton *btn = self.plansView.arrangedSubviews[index];
//    btn.selected = YES;
//    btn.backgroundColor = UIColor.whiteColor;
//    btn.layer.cornerRadius = 19;
//    self.selectedPlanBtn = btn;
//
//    // 选中配置参数
//    UIButton *beautyBtn = self.beautyStackView.arrangedSubviews[beautySettingOption];
//    [self selectBeautyBtn:beautyBtn];
//}
 
@end
