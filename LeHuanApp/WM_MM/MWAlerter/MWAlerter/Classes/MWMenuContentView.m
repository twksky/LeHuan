//
//  MWMenuContentView.m
//  MWAlerter
//
//  Created by apple on 2020/12/24.
//

#import "MWMenuContentView.h"

@interface MWMenuCell: UICollectionViewCell

/** 文本 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 图片 */
@property (nonatomic, strong) UIImageView        *imageView;

/** 分割线 */
@property (nonatomic, strong) UIView             *lineView;

@end

@implementation MWMenuCell

- (UILabel *)titleLb {
    if (!_titleLb) {
        _titleLb = UILabel.new;
        _titleLb.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_titleLb];
    }
    return _titleLb;
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = UIImageView.new;
        [self.contentView addSubview:_imageView];
    }
    return _imageView;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = UIView.new;
        [self.contentView addSubview:_lineView];
    }
    return _lineView;
}

@end


@interface MWMenuContentView () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

/** collectionView */
@property (nonatomic, strong) UICollectionView        *collectionView;

/** 数据源 */
@property (nonatomic, strong) NSArray <MWMenuItem *>  *items;

/** 样式 */
@property (nonatomic, strong) MWMenuStyle             *style;

/** 锚点 */
@property (nonatomic, assign) CGPoint                 anchorPoint;

/** 锚点View */
@property (nonatomic, strong) UIView                  *anchorView;

@end


@implementation MWMenuContentView

static const CGFloat lineSpacing = 0.f; //间隔

#pragma mark - 生命周期
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
//        self.backgroundColor = UIColor.clearColor;
//        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hide)]];
    }
    return self;
}

//- (void)dealloc {
//    LHLog(@"-------------------------- 释放ContentView:%@ --------------------------", self);
//}


#pragma mark - Getter
- (MWMenuStyle *)style {
    if (!_style) {
        _style = MWMenuStyle.new;
    }
    return _style;
}

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        // collectionView
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = self.style.itemSpacing;
        layout.sectionInset = self.style.contentInsets;
        layout.estimatedItemSize = CGSizeMake(20, 20);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;

        _collectionView = [[UICollectionView alloc] initWithFrame:(CGRectMake(0, 0, layout.itemSize.width, layout.itemSize.height)) collectionViewLayout:layout];
        [_collectionView registerClass:[MWMenuCell class] forCellWithReuseIdentifier:@"MWMenuCell"];
        _collectionView.pagingEnabled = YES;
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator   = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        [self addSubview:_collectionView];
    }
    return _collectionView;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.items.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    MWMenuItem *item = self.items[indexPath.row];
    MWMenuCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"MWMenuCell" forIndexPath:indexPath];
    cell.titleLb.textColor = self.style.textColor;
    cell.titleLb.font = self.style.font;
    if ([item.title isKindOfClass:NSString.class]) {
        cell.titleLb.text = item.title;
    } else if ([item.title isKindOfClass:NSAttributedString.class]) {
        cell.titleLb.attributedText = item.title;
    }
    cell.imageView.image = item.displayImage;
    
    NSString *displayTitle = [item.title isKindOfClass:NSAttributedString.class] ? [(NSAttributedString *)item.title string] : item.title;
    CGSize imageSize = CGSizeEqualToSize(self.style.imageSize, CGSizeZero) ? item.displayImage.size : self.style.imageSize;
    CGSize titleSize = [displayTitle boundingRectWithSize:(CGSizeMake(MAXFLOAT, MAXFLOAT)) options:NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:self.style.font} context:nil].size;
    switch (self.style.layoutStyle) {
        case MWMenuLayoutStyleImageTop: {
            if (cell.imageView.image) {
                cell.imageView.frame = CGRectMake((item.itemSize.width - imageSize.width)/2, self.style.itemInsets.top, imageSize.width, imageSize.height);
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, self.style.itemInsets.top + imageSize.height + self.style.image_space_title, titleSize.width, titleSize.height);
            } else {
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, (item.itemSize.height - titleSize.height)/2, titleSize.width, titleSize.height);
            }
        }
            break;
            
        case MWMenuLayoutStyleImageBottom: {
            if (cell.imageView.image) {
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, self.style.itemInsets.top, titleSize.width, titleSize.height);
                cell.imageView.frame = CGRectMake((item.itemSize.width - imageSize.width)/2, self.style.itemInsets.top + titleSize.height + self.style.image_space_title, imageSize.width, imageSize.height);
            } else {
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, (item.itemSize.height - titleSize.height)/2, titleSize.width, titleSize.height);
            }
        }
            break;
            
        case MWMenuLayoutStyleImageLeft: {
            if (cell.imageView.image) {
                cell.imageView.frame = CGRectMake(self.style.itemInsets.left, (item.itemSize.height - imageSize.height)/2, imageSize.width, imageSize.height);
                cell.titleLb.frame = CGRectMake(self.style.itemInsets.left + imageSize.width + self.style.image_space_title, (item.itemSize.height - imageSize.height)/2, titleSize.width, titleSize.height);
            } else {
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, (item.itemSize.height - titleSize.height)/2, titleSize.width, titleSize.height);
            }
        }
            break;
            
        default: {
            if (cell.imageView.image) {
                cell.titleLb.frame = CGRectMake(self.style.itemInsets.left, (item.itemSize.height - imageSize.height)/2, titleSize.width, titleSize.height);
                cell.imageView.frame = CGRectMake(self.style.itemInsets.left + titleSize.width + self.style.image_space_title, (item.itemSize.height - imageSize.height)/2, imageSize.width, imageSize.height);
            } else {
                cell.titleLb.frame = CGRectMake((item.itemSize.width - titleSize.width)/2, (item.itemSize.height - titleSize.height)/2, titleSize.width, titleSize.height);
            }
        }
            break;
    }
    cell.lineView.frame = CGRectMake(0, self.style.lineInsets, 0.5, item.itemSize.height - self.style.lineInsets * 2);
    cell.lineView.backgroundColor = self.style.lineColor;
    cell.lineView.hidden = (indexPath.item == 0);
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return self.items[indexPath.row].itemSize;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    
    MWMenuItem *item = self.items[indexPath.row];
    [item.target performSelector:item.selector withObject:item];
    [self hide];
}


#pragma mark - 展示
- (void)attachItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorPoint:(CGPoint)anchorPoint {
    
    self.items = items;
    self.style = style;
    self.anchorPoint = anchorPoint;
    [self prepare];
    [self.collectionView reloadData];
    if (self.style.cornerRadius) {
        self.collectionView.layer.cornerRadius = self.style.cornerRadius;
        self.collectionView.layer.masksToBounds = YES;
    }
    self.collectionView.layer.backgroundColor = self.style.backgroundImage ? nil : self.style.backgroundColor.CGColor;
}

- (void)attachItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorView:(UIView *)anchorView {
    
    self.items = items;
    self.style = style;
    self.anchorView = anchorView;
    [self prepare];
    [self.collectionView reloadData];
    if (self.style.cornerRadius) {
        self.collectionView.layer.cornerRadius = self.style.cornerRadius;
        self.collectionView.layer.masksToBounds = YES;
    }
    self.collectionView.layer.backgroundColor = self.style.backgroundImage ? nil : self.style.backgroundColor.CGColor;
}


#pragma mark - 准备数据，计算itemSize和frame
- (void)prepare {
    
    CGFloat width = 0.f;
    CGFloat height = 0.f;
    if (CGSizeEqualToSize(self.style.contentSize, CGSizeZero)) {
        /// 计算itemSize
        for (MWMenuItem *item in self.items) {
            CGSize itemSize = [self sizeForItem:item];
            width += itemSize.width;
            height = fmax(height, itemSize.height);
        }
        width += (self.style.contentInsets.left + self.style.contentInsets.right);
        height += (self.style.arrowSize/2 + self.style.contentInsets.top + self.style.contentInsets.bottom);
    } else {
        width = self.style.contentSize.width;
        height = self.style.contentSize.height;
    }

    /// 箭头方向
    if (self.style.arrowDirection == MWMenuArrowDirectionAutomatic) {
        if (self.anchorView) {
            CGRect frame = [self.anchorView convertRect:self.anchorView.bounds toView:((UIWindowScene *)[[UIApplication sharedApplication].connectedScenes anyObject]).keyWindow];
            if (frame.origin.y < height + self.style.anchorPointInsets.top) {
                self.style.arrowDirection = MWMenuArrowDirectionTop;
                self.anchorPoint = CGPointMake(CGRectGetMidX(frame), CGRectGetMaxY(frame));
            } else {
                self.style.arrowDirection = MWMenuArrowDirectionBottom;
                self.anchorPoint = CGPointMake(CGRectGetMidX(frame), CGRectGetMinY(frame));
            }
        } else {
            if (self.anchorPoint.y > height + self.style.anchorPointInsets.top) {
                self.style.arrowDirection = MWMenuArrowDirectionBottom;
            } else {
                self.style.arrowDirection = MWMenuArrowDirectionTop;
            }
        }
    }
    UIView *arrowView;
    UIImageView *imgView;
    if (self.style.backgroundImage) {
        // 有自定义背景，则不用添加箭头
        imgView = [[UIImageView alloc] initWithImage:self.style.backgroundImage];
        if (self.style.arrowDirection != self.style.backgroundImageDirection) {
            // 如果计算出的方向与原始方向不同，则做镜像翻转
            imgView.transform = CGAffineTransformMakeScale(1, -1);
        }
        [self addSubview:imgView];

    } else {
        // 无背景，要添加箭头视图
        arrowView = UIView.new;
        arrowView.backgroundColor = self.style.backgroundColor;
        [self addSubview:arrowView];
    }

    /// 计算frame
    CGFloat x = fmax(5, (self.anchorPoint.x - width/2 + self.style.offset.x));
    x = fmin(x,  UIScreen.mainScreen.bounds.size.width - 10 - width);
    if (self.style.arrowDirection == MWMenuArrowDirectionTop) {
        CGFloat maxY = fmin(self.anchorPoint.y + self.style.offset.y, UIScreen.mainScreen.bounds.size.height - height - self.style.anchorPointInsets.bottom);
        self.frame = CGRectMake(x, maxY, width, height);
        arrowView.frame = CGRectMake(self.anchorPoint.x - x + self.style.arrowOffset, 0, self.style.arrowSize, self.style.arrowSize);
        self.collectionView.frame = CGRectMake(0, self.style.arrowSize/2, width, height - self.style.arrowSize/2);
    } else {
        CGFloat minY = fmax(self.anchorPoint.y - height - self.style.offset.y, self.style.anchorPointInsets.top);
        self.frame = CGRectMake(x, minY, width, height);
        self.collectionView.frame = CGRectMake(0, 0, width, height - self.style.arrowSize/2);
        arrowView.frame = CGRectMake(self.anchorPoint.x - x + self.style.arrowOffset, self.collectionView.frame.size.height - self.style.arrowSize/2, self.style.arrowSize, self.style.arrowSize);
    }
    imgView.frame = self.bounds;
    arrowView.transform = CGAffineTransformMakeRotation(M_PI_4);
    [self addSubview:self.collectionView];
}

/// 计算ItemSize
- (CGSize)sizeForItem:(MWMenuItem *)item {
    if (!CGSizeEqualToSize(item.itemSize, CGSizeZero)) return item.itemSize;
    if (!CGSizeEqualToSize(self.style.itemSize, CGSizeZero)) {
        return item.itemSize = self.style.itemSize;
    }
    NSString *displayTitle = [item.title isKindOfClass:NSAttributedString.class] ? [(NSAttributedString *)item.title string] : item.title;
    CGSize imageSize = CGSizeEqualToSize(self.style.imageSize, CGSizeZero) ? item.displayImage.size : self.style.imageSize;
    CGSize titleSize = [displayTitle boundingRectWithSize:(CGSizeMake(MAXFLOAT, MAXFLOAT)) options:NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:self.style.font} context:nil].size;
    switch (self.style.layoutStyle) {
        case MWMenuLayoutStyleImageTop:
        case MWMenuLayoutStyleImageBottom: {
            /// 上下结构
            CGFloat width = fmax(imageSize.width, titleSize.width);
            width += (self.style.itemInsets.left + self.style.itemInsets.right);
            CGFloat height = imageSize.height + titleSize.height + self.style.image_space_title + self.style.itemInsets.top + self.style.itemInsets.bottom;
            return item.itemSize = CGSizeMake(width, height);
        }
            break;
            
        default: {
            /// 左右结构
            CGFloat width = imageSize.width + titleSize.width + self.style.image_space_title + self.style.itemInsets.left + self.style.itemInsets.right;
            CGFloat height = fmax(imageSize.height, titleSize.height);
            height += (self.style.itemInsets.top + self.style.itemInsets.bottom);
            return item.itemSize = CGSizeMake(width, height);
        }
            break;
    }
}


#pragma mark - 事件响应
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *view = [super hitTest:point withEvent:event];
    if (!view) {
        [self hide];
    }
    return view;
}


#pragma mark - 隐藏
- (void)hide {
    if (self.superview) {
        [UIView animateWithDuration:0.25 animations:^{
            self.alpha = 0;
        } completion:^(BOOL finished) {
            //        objc_setAssociatedObject(self, "MWAlerter", nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [self removeFromSuperview];
        }];
    }
}


@end
