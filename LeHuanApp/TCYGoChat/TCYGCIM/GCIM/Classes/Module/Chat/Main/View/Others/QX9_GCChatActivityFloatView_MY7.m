//
//  GCChatActivityFloatView.m
//  GCIM
//
//  Created by 桓征 on 2022/3/29.
//

#import "QX9_GCChatActivityFloatView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCPageControl_MY7.h>
#import "AFTimer.h"

@interface QX9_GCChatActivityFloatView_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource>
//banner
@property (nonatomic, strong) UICollectionView *collectionView;
//页指示器
@property (nonatomic, strong) QX9_GCPageControl_MY7 *pageController;
//关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
//定时器
@property (nonatomic, strong) AFTimer *timer;
//是否处在拖拽状态
@property (nonatomic, assign) BOOL isDragging;
@end

@implementation QX9_GCChatActivityFloatView_MY7

- (void)dealloc {
    [self.timer invalidate];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.pageDotSize = CGSizeMake(3, 3);
        self.pageDotSpacing = 2;
        self.backgroundColor = UIColor.clearColor;
        [self addSubview:self.collectionView];
        [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.mas_equalTo(0);
            make.bottom.mas_equalTo(-6);
        }];
        [self addSubview:self.pageController];
        [self.pageController mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.bottom.right.mas_equalTo(0);
            make.top.equalTo(self.collectionView.mas_bottom).offset(0);
        }];
        [self addSubview:self.closeBtn];
        [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(14);
            make.right.mas_equalTo(-2);
            make.size.mas_equalTo(CGSizeMake(20, 20));
        }];
    }
    return self;
}

- (void)closeAction {
    [self removeFromSuperview];
}

- (void)scrollToNext {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.isDragging) {
            return;
        }
        NSInteger index = 0;
        if (self.pageController.currentPage < self.dataSource.count-1) {
            index = self.pageController.currentPage + 1;
        }
        if (index > self.dataSource.count-1 || !self.timer.isValid) {
            return;
        }
        @try {
            [self.collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0] atScrollPosition:UICollectionViewScrollPositionLeft animated:index != 0];
        } @catch (NSException *exception) {
            
        }
    });
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    if (self.showCloseBtn) {
        CGPoint p = [self convertPoint:point toView:self];
        if (p.x >= (self.bounds.size.width-10) &&
            p.x <= (self.bounds.size.width+10) &&
            p.y >= -10 &&
            p.y <= 10) {
            return self.closeBtn;
        }
    }
    return [super hitTest:point withEvent:event];
}

#pragma mark - UICollectionViewDelegate && UICollectionViewDataSource
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return GCChatActivityFloatCell.new;
    }
    NSString *imgUrl = self.dataSource[indexPath.row];
    GCChatActivityFloatCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(GCChatActivityFloatCell.class) forIndexPath:indexPath];
    [cell reloadCellWithImgUrl:imgUrl];
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return CGSizeMake(self.bounds.size.width, self.bounds.size.height-6);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (self.delegate && [self.delegate respondsToSelector:@selector(floatView:didSelectedActivityAtIndex:)]) {
        [self.delegate floatView:self didSelectedActivityAtIndex:indexPath.row];
    }
}

- (void)collectionView:(UICollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    self.pageController.currentPage = indexPath.row;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    self.isDragging = YES;
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    self.isDragging = NO;
}

#pragma mark - Setter

- (void)setDataSource:(NSMutableArray<NSString *> *)dataSource {
    _dataSource = dataSource;
    self.pageController.numberOfPages = dataSource.count;
    self.pageController.currentPage = 0;
    [self.collectionView reloadData];
    [self.timer invalidate];
    if (dataSource.count > 1) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.timer fire];
        });
    }
}

- (void)setBottomSpacing:(CGFloat)bottomSpacing {
    _bottomSpacing = bottomSpacing;
    [self.collectionView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(-bottomSpacing);
    }];
}

- (void)setShowCloseBtn:(BOOL)showCloseBtn {
    _showCloseBtn = showCloseBtn;
    self.closeBtn.hidden = !showCloseBtn;
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 0;
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 70, 100) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.pagingEnabled = YES;
        _collectionView.backgroundColor = [UIColor clearColor];
        [_collectionView registerClass:[GCChatActivityFloatCell class] forCellWithReuseIdentifier:NSStringFromClass([GCChatActivityFloatCell class])];
    }
    return _collectionView;
}

- (QX9_GCPageControl_MY7 *)pageController {
    if (!_pageController) {
        _pageController = [[QX9_GCPageControl_MY7 alloc] initWithFrame:CGRectZero];
        _pageController.pageIndicatorTintColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.1];
        _pageController.currentPageIndicatorTintColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.5];
        _pageController.hidesForSinglePage = YES;
        _pageController.dotSize = self.pageDotSize;
        _pageController.padding = self.pageDotSpacing;
    }
    return _pageController;
}

- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer GCDTimerWithInterval:2 target:self selector:@selector(scrollToNext) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _timer;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeBtn setImage:[GCIMModuleService imageNamed:@"im_chat_activity_close"] forState:UIControlStateNormal];
        [_closeBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
        _closeBtn.hidden = YES;
    }
    return _closeBtn;
}

@end


@interface GCChatActivityFloatCell ()
//图片
@property (nonatomic, strong) UIImageView *imgView;
@end

@implementation GCChatActivityFloatCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.imgView];
        [self.imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithImgUrl:(NSString *)imgUrl {
    [self.imgView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(imgUrl)] placeholderImage:PlaceholderImage_Default];
}

#pragma mark - Getter

- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = [[UIImageView alloc] init];
        _imgView.backgroundColor = UIColor.clearColor;
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        _imgView.layer.masksToBounds = YES;
    }
    return _imgView;
}

@end
