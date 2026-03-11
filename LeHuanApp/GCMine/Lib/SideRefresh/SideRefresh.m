//
//  SideRefresh.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import "SideRefresh.h"

@implementation SideRefresh

- (void)willMoveToSuperview:(UIView *)newSuperview {
    [super willMoveToSuperview:newSuperview];
    [self removeObserver];
    if ([newSuperview isKindOfClass:[UICollectionView class]]) {
        self.collectionView = (UICollectionView *)newSuperview;
        self.collectionView.alwaysBounceHorizontal = YES;
        self.originalContentInset = self.collectionView.side_inset;
        self.collectionViewPageEnabel = self.collectionView.pagingEnabled;
        [self addObserver];
    }
}

- (void)startLoadingAction {
    if(self.loadActionBlock && self.superview) {
        self.loadActionBlock();
    }
}

- (void)beginLoading {
    self.refreshStatus = SideRefreshStatusLoading;
}

- (void)endLoading {
    self.refreshStatus = SideRefreshStatusNormal;
    [self.collectionView hideEmptyFooter];
}

- (void)removeObserver {
    [self.superview removeObserver:self forKeyPath:@"contentOffset"];
    [self.superview removeObserver:self forKeyPath:@"contentSize"];
}

- (void)addObserver {
    NSKeyValueObservingOptions options = NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld;
    [self.collectionView addObserver:self forKeyPath:@"contentOffset" options:options context:nil];
    [self.collectionView addObserver:self forKeyPath:@"contentSize" options:options context:nil];
}

#pragma mark - ContentOffset Observer
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if(![self.superview isEqual:self.collectionView]) {
        return;
    }
    if([keyPath isEqualToString:@"contentOffset"]) {
        [self handleContentOffsetChanged];
    }
    else if([keyPath isEqualToString:@"contentSize"]) {
        [self handleContentSizeChanged];
    }
}

- (void)handleContentOffsetChanged {
    if(self.collectionView.dragging) {
        if([self pullToReadyRefresh]) {
            if(self.refreshStatus == SideRefreshStatusNormal) {
                self.refreshStatus = SideRefreshStatusPulling;
            }
        } else {
            if(self.refreshStatus == SideRefreshStatusPulling) {
                self.refreshStatus = SideRefreshStatusNormal;
            } else if(self.refreshStatus == SideRefreshStatusLoading) {
//                self.collectionView.pagingEnabled = NO;
                self.refreshStatus = SideRefreshStatusNormal;
            }
        }
    } else {
        if(self.refreshStatus == SideRefreshStatusPulling) {
            self.refreshStatus = SideRefreshStatusLoading;
        }
        else if(self.refreshStatus == SideRefreshStatusLoading) {
            [self keepRefreshingOffset];
        }
    }
    [self updateRefreshFrame];
}

- (void)handleContentSizeChanged {
    [self resetRefreshFrame];
}

- (void)updateRefreshFrame {
    if(!self.hidden) {
        return;
    }
    [self resetRefreshFrame];
    [self updateRefreshContentFrame];
}

- (void)updateRefreshContentFrame {
    CGFloat indicatorWidth = 20.0;
    self.backgroundColor = self.collectionView.backgroundColor;
    
    CGFloat imgFitY = (self.frame.size.height / 2) - (indicatorWidth / 2);
    if(self.hideMessage) {
        self.messageLabel.hidden = YES;
    } else {
        self.messageLabel.frame = CGRectMake(15, 0, 15, self.collectionView.frame.size.height);
        NSString *maxLengthMessage = self.normalMessage;
        if(self.pullingMessage.length > maxLengthMessage.length) {
            maxLengthMessage = self.pullingMessage;
        }
        if(self.loadingMessage.length > maxLengthMessage.length) {
            maxLengthMessage = self.loadingMessage;
        }
        CGSize messageSize = [maxLengthMessage boundingRectWithSize:CGSizeMake(15, CGFLOAT_MAX)
                                                            options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin
                                                         attributes:@{NSFontAttributeName:self.messageLabel.font}
                                                            context:nil].size;
        imgFitY = (self.collectionView.frame.size.height - messageSize.height)/2 - indicatorWidth - 20;
    }
    
    if(self.hideIndicator) {
        self.loadingImageView.hidden = YES;
        [self.defaultIndicator removeFromSuperview];
    } else {
        self.loadingImageView.hidden = NO;
        if([self.loadingImages count] > 0) {
            [self.defaultIndicator removeFromSuperview];
            self.loadingImageView.frame = CGRectMake(12, imgFitY, indicatorWidth, indicatorWidth);
            self.loadingImageView.animationImages = self.loadingImages;
            self.loadingImageView.animationDuration = 0.5;
            self.loadingImageView.animationRepeatCount = NSIntegerMax;
            self.loadingImageView.image = self.loadingImages.firstObject;
        } else {
            self.loadingImageView.hidden = YES;
            self.defaultIndicator.frame = CGRectMake(12, imgFitY, indicatorWidth, indicatorWidth);
            self.defaultIndicator.hidesWhenStopped = NO;
        }
    }
}


#pragma mark - Child Recognize
+ (instancetype)refreshWithLoadAction:(loadAction)loadActionBlock {
    [self doesNotRecognizeSelector:_cmd];
    return nil;
}

- (void)updateContentOffsetToNormal {
    [self doesNotRecognizeSelector:_cmd];
}


- (void)updateContentOffsetToLoading {
    [self doesNotRecognizeSelector:_cmd];
}

- (BOOL)pullToReadyRefresh {
    [self doesNotRecognizeSelector:_cmd];
    return NO;
}

- (void)resetRefreshFrame {
    [self doesNotRecognizeSelector:_cmd];
}

- (void)keepRefreshingOffset {
    [self doesNotRecognizeSelector:_cmd];
}

#pragma mark - setter & getter
- (void)setRefreshStatus:(SideRefreshStatus)refreshStatus {
    _refreshStatus = refreshStatus;
    switch (refreshStatus) {
        case SideRefreshStatusNormal:
            self.messageLabel.text = self.normalMessage;
            if(self.oldRefreshStatus == SideRefreshStatusLoading) {
                [self updateContentOffsetToNormal];
                [self.loadingImageView stopAnimating];
                [self.defaultIndicator stopAnimating];
            }
            break;
        case SideRefreshStatusPulling:
            self.messageLabel.text = self.pullingMessage;
            break;
        case SideRefreshStatusLoading:
            self.messageLabel.text = self.loadingMessage;
            [self updateContentOffsetToLoading];
            [self startLoadingAction];
            [self.loadingImageView startAnimating];
            [self.defaultIndicator startAnimating];
            break;
    }
    self.oldRefreshStatus = refreshStatus;
}

- (UIImageView *)loadingImageView {
    if(!_loadingImageView) {
        _loadingImageView = [[UIImageView alloc] init];
        [self addSubview:_loadingImageView];
    }
    return _loadingImageView;
}

- (UILabel *)messageLabel {
    if(!_messageLabel) {
        _messageLabel = [[UILabel alloc] init];
        _messageLabel.numberOfLines = 0;
        _messageLabel.font = [UIFont systemFontOfSize:12];
        _messageLabel.textColor =  [UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1/1.0];
        _messageLabel.textAlignment = NSTextAlignmentCenter;
        _messageLabel.text = self.normalMessage;
        [self addSubview:_messageLabel];
    }
    return _messageLabel;
}

- (UIActivityIndicatorView *)defaultIndicator {
    if(!_defaultIndicator) {
        _defaultIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
        [self addSubview:_defaultIndicator];
    }
    return _defaultIndicator;
}

@end

@class SideRefreshEmptyFooter;

@interface SideRefreshEmptyFooter()

@property (nonatomic, strong) UILabel *messageLabel;

@property (nonatomic, weak) UICollectionView *collectionView;

@end

@implementation SideRefreshEmptyFooter

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if(self) {
        [self setupMessageLabel];
    }
    return self;
}

- (void)willMoveToSuperview:(UIView *)newSuperview {
    [super willMoveToSuperview:newSuperview];
    [self.superview removeObserver:self forKeyPath:@"contentSize"];
    if([newSuperview isKindOfClass:[UICollectionView class]]) {
        self.collectionView = (UICollectionView *)newSuperview;
        NSKeyValueObservingOptions options = NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld;
        [self.collectionView addObserver:self forKeyPath:@"contentSize" options:options context:nil];
        self.backgroundColor = self.collectionView.backgroundColor;
    }
}

- (void)setMessage:(NSString *)message {
    _message = message;
    self.messageLabel.text = message;
}

- (void)setupMessageLabel {
    CGFloat labelWidth = 15;
    CGFloat labelX = (self.frame.size.width - labelWidth) * 0.5;
    _messageLabel = [[UILabel alloc] initWithFrame:CGRectMake(labelX, 0, labelWidth, self.frame.size.height)];
    _messageLabel.numberOfLines = 0;
    _messageLabel.font = [UIFont systemFontOfSize:12];
    _messageLabel.textColor =  [UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1/1.0];
    _messageLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:_messageLabel];
}

#pragma mark - ContentOffset Observer
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if([keyPath isEqualToString:@"contentSize"]) {
        CGFloat frameX = self.collectionView.contentSize.width + self.collectionView.contentInset.right;
        self.frame = CGRectMake(frameX, self.frame.origin.y, self.frame.size.width, self.frame.size.height);
    }
}
@end

@class SideRefreshFooter;

@implementation SideRefreshFooter

+ (instancetype)refreshWithLoadAction:(loadAction)loadActionBlock {
    SideRefreshFooter *freshFooter = [[SideRefreshFooter alloc] init];
    freshFooter.loadActionBlock = loadActionBlock;
    return freshFooter;
}

- (instancetype)init {
    self = [super init];
    if(self) {
        self.normalMessage = @"左拉加载更多...";
        self.pullingMessage = @"松开加载...";
        self.loadingMessage = @"加载中...";
        self.hidden = YES;
    }
    return self;
}

- (void)updateContentOffsetToNormal {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if(!strongSelf)return;
        [strongSelf.collectionView setSide_insetR:strongSelf.originalContentInset.right];
    });
    if(self.collectionViewPageEnabel) {
        [UIView animateWithDuration:0.3 animations:^{
            [self.collectionView setSide_insetR:self.originalContentInset.right];
        }];
    }
}

- (void)updateContentOffsetToLoading {
    if(self.collectionView.isShowEmptyFooter) {
        [self resetRefreshFrame];
        return;
    }
    CGFloat targetRight = self.originalContentInset.right + SideRefreshWidth;
    CGFloat showWidth = self.collectionView.frame.size.width - self.originalContentInset.right;
    CGFloat spaceWidth = showWidth - self.collectionView.contentSize.width;
    [UIView animateWithDuration:0.3 animations:^{
        if(spaceWidth > 0) {//应当考虑content显示不完整个CollectionView的情况
            [self.collectionView setSide_insetR:(targetRight + spaceWidth)];
        } else {
            [self.collectionView setSide_insetR:targetRight];
        }
    }];
}

- (BOOL)pullToReadyRefresh {
    CGFloat offsetX = self.collectionView.contentOffset.x;
    CGFloat mostRightOffset = self.collectionView.contentSize.width - self.collectionView.frame.size.width;
    if(mostRightOffset < 0) {//考虑Content显示不完整个CollectionView的情况
        mostRightOffset = 0;
    }
    CGFloat targetX = SideRefreshWidth + mostRightOffset;
    return offsetX > targetX;
}

- (void)resetRefreshFrame {
    CGFloat frameX = self.collectionView.contentSize.width + self.originalContentInset.right;
    self.frame = CGRectMake(frameX, 0, SideRefreshWidth, self.collectionView.frame.size.height);
    if(!(self.collectionView.contentSize.width > self.collectionView.frame.size.width)) {
        self.frame = CGRectMake(self.collectionView.frame.size.width, 0, SideRefreshWidth, self.collectionView.frame.size.height);
    }
    self.hidden = NO;
}

- (void)keepRefreshingOffset {
    if(!self.collectionView.pagingEnabled) {
        return;
    }
    CGFloat targetX = SideRefreshWidth + self.originalContentInset.right + self.collectionView.contentSize.width - self.collectionView.frame.size.width;
    [self.collectionView setContentOffset:CGPointMake(targetX, self.collectionView.contentOffset.y) animated:NO];
}

@end

@class SideRefreshHeader;

@implementation SideRefreshHeader

+ (instancetype)refreshWithLoadAction:(loadAction)loadActionBlock {
    SideRefreshHeader *freshHeader = [[SideRefreshHeader alloc] init];
    freshHeader.loadActionBlock = loadActionBlock;
    return freshHeader;
}

- (instancetype)init {
    self = [super init];
    if(self) {
        self.normalMessage = @"右拉刷新...";
        self.pullingMessage = @"松开刷新...";
        self.loadingMessage = @"刷新中...";
        self.hidden = YES;
    }
    return self;
}

- (void)updateContentOffsetToNormal {
    self.collectionView.pagingEnabled = self.collectionViewPageEnabel;
    [UIView animateWithDuration:0.3 animations:^{
        [self.collectionView setContentInset:self.originalContentInset];
    }];
}

- (void)updateContentOffsetToLoading {
    self.collectionView.pagingEnabled = NO;
    CGFloat targetLeft = (SideRefreshWidth + self.originalContentInset.left);
    [UIView animateWithDuration:0.3 animations:^{
        [self.collectionView setSide_insetL:targetLeft];
    }];
}

- (BOOL)pullToReadyRefresh {
    CGFloat offsetX = self.collectionView.contentOffset.x * -1;
    offsetX = offsetX - self.collectionView.contentInset.left;
    return offsetX > SideRefreshWidth;
}

- (void)resetRefreshFrame {
    CGFloat frameX = (SideRefreshWidth + self.originalContentInset.left) * - 1;
    self.frame = CGRectMake(frameX, 0, SideRefreshWidth, self.collectionView.frame.size.height);
    self.hidden = NO;
}

- (void)keepRefreshingOffset {
    if(!self.collectionViewPageEnabel) {
        return;
    }
    CGFloat targetX = (SideRefreshWidth + self.originalContentInset.left) * - 1;
    [self.collectionView setContentOffset:CGPointMake(targetX, self.collectionView.contentOffset.y) animated:NO];
}

@end

@implementation UICollectionView (SideExtension)
static BOOL respondsToAdjustedContentInset_;

+ (void)initialize
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        respondsToAdjustedContentInset_ = [self instancesRespondToSelector:@selector(adjustedContentInset)];
    });
}

- (UIEdgeInsets)side_inset
{
#ifdef __IPHONE_11_0
    if (respondsToAdjustedContentInset_) {
        return self.adjustedContentInset;
    }
#endif
    return self.contentInset;
}

- (CGFloat)side_insetL
{
    return self.side_inset.left;
}

- (void)setSide_insetL:(CGFloat)side_insetL
{
    UIEdgeInsets inset = self.contentInset;
    inset.left = side_insetL;
#ifdef __IPHONE_11_0
    if (respondsToAdjustedContentInset_) {
        inset.left -= (self.adjustedContentInset.left - self.contentInset.left);
    }
#endif
    self.contentInset = inset;
}

- (CGFloat)side_insetR {
    return self.side_inset.right;
}

- (void)setSide_insetR:(CGFloat)side_insetR {
    UIEdgeInsets inset = self.contentInset;
    inset.right = side_insetR;
#ifdef __IPHONE_11_0
    if (respondsToAdjustedContentInset_) {
        inset.right -= (self.adjustedContentInset.right - self.contentInset.right);
    }
#endif
    self.contentInset = inset;
}

@end

#import <objc/runtime.h>

@interface UICollectionView ()
@property (nonatomic, strong) SideRefreshEmptyFooter *sideRefreshEmptyFooter;
@end

@implementation UICollectionView (SideRefresh)

static const NSString *SideRefreshHeaderKey = @"SideRefreshHeaderKey";
static const NSString *SideRefreshFooterKey = @"SideRefreshFooterKey";
static const NSString *SideRefreshEmptyFooterKey = @"SideRefreshEmptyFooterKey";
static const NSString *SideRefreshIsShowEmptyFooterKey = @"SideRefreshIsShowEmptyFooterKey";

- (void)setSideRefreshFooter:(SideRefreshFooter *)sideRefreshFooter {
    if(self.sideRefreshFooter != sideRefreshFooter) {
        [self.sideRefreshFooter removeFromSuperview];
        [self willChangeValueForKey:@"sideRefreshFooter"];
        objc_setAssociatedObject(self, &SideRefreshFooterKey, sideRefreshFooter, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self didChangeValueForKey:@"sideRefreshFooter"];
        [self addSubview:sideRefreshFooter];
    }
    if(self.sideRefreshEmptyFooter) {
        [self.sideRefreshEmptyFooter removeFromSuperview];
    }
    self.isShowEmptyFooter = NO;
}

- (SideRefreshFooter *)sideRefreshFooter {
   return objc_getAssociatedObject(self, &SideRefreshFooterKey);
}

- (void)setSideRefreshHeader:(SideRefreshHeader *)sideRefreshHeader {
    if(self.sideRefreshHeader != sideRefreshHeader) {
        [self.sideRefreshHeader removeFromSuperview];
        [self willChangeValueForKey:@"sideRefreshHeader"];
        objc_setAssociatedObject(self, &SideRefreshHeaderKey, sideRefreshHeader, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self didChangeValueForKey:@"sideRefreshHeader"];
        [self insertSubview:sideRefreshHeader atIndex:0];
    }
}

- (SideRefreshHeader *)sideRefreshHeader {
    return objc_getAssociatedObject(self, &SideRefreshHeaderKey);
}

- (void)setSideRefreshEmptyFooter:(SideRefreshEmptyFooter *)sideRefreshEmptyFooter {
    if(self.sideRefreshEmptyFooter != sideRefreshEmptyFooter) {
        [self.sideRefreshEmptyFooter removeFromSuperview];
        [self willChangeValueForKey:@"sideRefreshEmptyFooter"];
        objc_setAssociatedObject(self, &SideRefreshEmptyFooterKey, sideRefreshEmptyFooter, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self didChangeValueForKey:@"sideRefreshEmptyFooter"];
        [self addSubview:sideRefreshEmptyFooter];
    }
}

- (SideRefreshEmptyFooter *)sideRefreshEmptyFooter {
    return objc_getAssociatedObject(self, &SideRefreshEmptyFooterKey);
}

- (void)setIsShowEmptyFooter:(BOOL)isShowEmptyFooter {
    if(self.isShowEmptyFooter != isShowEmptyFooter) {
        objc_setAssociatedObject(self, &SideRefreshIsShowEmptyFooterKey, [NSNumber numberWithBool:isShowEmptyFooter], OBJC_ASSOCIATION_ASSIGN);
    }
}

- (BOOL)isShowEmptyFooter {
    return [objc_getAssociatedObject(self, &SideRefreshIsShowEmptyFooterKey) boolValue];
}

- (void)showEmptyFooter {
    [self showEmptyFooterWithMessage:nil];
}

- (void)showEmptyFooterWithMessage:(NSString *)message {
    if(!message) {
        message = @"没有更多数据了";
    }
    [self.sideRefreshFooter removeFromSuperview];
    CGFloat frameX = self.contentSize.width + self.contentInset.right;
    self.sideRefreshEmptyFooter = [[SideRefreshEmptyFooter alloc] initWithFrame:CGRectMake(frameX, 0, SideRefreshEmptyFooterWidth, self.frame.size.height)];
    self.sideRefreshEmptyFooter.message = message;
    self.isShowEmptyFooter = YES;
}

- (void)hideEmptyFooter {
    [self.sideRefreshEmptyFooter removeFromSuperview];
    self.isShowEmptyFooter = NO;
    if(self.sideRefreshFooter) {
        [self addSubview:self.sideRefreshFooter];
    }
}

@end
