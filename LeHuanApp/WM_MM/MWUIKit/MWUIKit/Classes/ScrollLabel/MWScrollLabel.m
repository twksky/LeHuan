//
//  MWScrollLabel.m
//  MWUIKit
//
//  Created by apple on 2022/6/30.
//

#import "MWScrollLabel.h"

@interface MWScrollLabel ()

/** 背景 */
@property (nonatomic, strong) UIImageView *backgroundImgView;

/** 容器 */
@property (nonatomic, strong) UIView      *contentView;

/** 当前滚动的最左边文本 */
@property (nonatomic, strong) UILabel     *scrollLb;

/** 下一个滚动的文本 */
@property (nonatomic, strong) UILabel     *nextLb;

/** displayLink */
@property (strong, nonatomic) CADisplayLink      *displayLink;


/** 轮播数据 */
@property (nonatomic, strong) NSArray            *data;

/** 剩余轮播数据 */
@property (nonatomic, strong) NSMutableArray     *playData;

/** index */
@property (nonatomic, assign) NSInteger          index;

@end


@implementation MWScrollLabel

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.space = 40;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _backgroundImgView.frame = self.bounds;
    self.contentView.frame = CGRectMake(self.insets.left, self.insets.top, self.frame.size.width - self.insets.left - self.insets.right, self.frame.size.height - self.insets.top - self.insets.bottom);
}

- (void)removeFromSuperview {
    [super removeFromSuperview];
    [self endScroll];
}


#pragma mark - Getter
/// 轮播数据
- (NSMutableArray *)playData {
    if (!_playData) {
        _playData = NSMutableArray.array;
    }
    return _playData;
}

/// 容器
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = UIView.new;
        _contentView.clipsToBounds = YES;
        [self addSubview:_contentView];
    }
    return _contentView;
}

/// 文本
- (UILabel *)scrollLb {
    if (!_scrollLb) {
        _scrollLb = [UILabel new];
        [self.contentView addSubview:_scrollLb];
    }
    return _scrollLb;
}

/// 文本
- (UILabel *)nextLb {
    if (!_nextLb) {
        _nextLb = [UILabel new];
        [self.contentView addSubview:_nextLb];
    }
    return _nextLb;
}

/// 背景
- (UIImageView *)backgroundImgView {
    if (!_backgroundImgView) {
        _backgroundImgView = UIImageView.new;
        [self insertSubview:_backgroundImgView atIndex:0];
    }
    return _backgroundImgView;
}



#pragma mark - Setter
/// 背景图片
- (void)setImage:(UIImage *)image {
    self.backgroundImgView.image = image;
    _backgroundImgView.frame = self.bounds;
}


#pragma mark - 轮播
/// 开始轮播文字
- (void)scrollTexts:(NSArray <NSString *> *)texts {
    if (!texts.count) return;
    self.data = texts;
    self.playData = self.data.mutableCopy;
    [self startScroll];
}

/// 开始播放
- (void)startScroll {
    self.index = -1;
    [self layoutIfNeeded];
    [self updateText:self.scrollLb];
    [self updateText:self.nextLb];
    CGFloat scroll_W = [self.scrollLb.text boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT)
                                                  options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                                     attributes:@{NSFontAttributeName : self.scrollLb.font} context:nil].size.width;
    CGFloat next_W = [self.nextLb.text boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT)
                                                  options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                                     attributes:@{NSFontAttributeName : self.scrollLb.font} context:nil].size.width;
    CGRect frame = CGRectMake(0, 0, scroll_W, self.contentView.frame.size.height);
    self.scrollLb.frame = frame;
    frame.origin.x = CGRectGetMaxX(self.scrollLb.frame) + self.space;
    frame.size.width = next_W;
    self.nextLb.frame = frame;
    
    if (self.displayLink) {
        [self.displayLink invalidate];
        self.displayLink = nil;
    }
    self.displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(timerAction)];
    self.displayLink.frameInterval = 1;
    [self.displayLink addToRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
    
    
}

/// 停止播放
- (void)endScroll {
    
    if(_displayLink){
        [_displayLink invalidate];
        _displayLink = nil;
    }

}


#pragma mark - 定时器
- (void)timerAction {
    BOOL exchange = NO;
    //CGFloat distance = self.frame.size.width/120;
    CGFloat distance = 0.5;

    CGRect nextFrame = self.nextLb.frame;
    nextFrame.origin.x -= distance;
    self.nextLb.frame = nextFrame;
    
    CGRect frame = self.scrollLb.frame;
    frame.origin.x -= distance;
    if (frame.origin.x + frame.size.width < 0) {
        exchange = YES;
        frame.origin.x = CGRectGetMaxX(self.nextLb.frame) + self.space;
    }
    self.scrollLb.frame = frame;

    // 交换
    if (exchange) {
        [self updateText:self.scrollLb];
        CGFloat scroll_W = [self.scrollLb.text boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT)
                                                      options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                                         attributes:@{NSFontAttributeName : self.scrollLb.font} context:nil].size.width;
        frame.size.width = scroll_W;
        self.scrollLb.frame = frame;
        UILabel *label = self.scrollLb;
        self.scrollLb = self.nextLb;
        self.nextLb = label;
    }
}


#pragma mark - 更新文字
- (void)updateText:(UILabel *)label {
    self.index ++;
    if ([self.delegate respondsToSelector:@selector(numberOfItemsInScrollLabel:)]) {
        NSInteger number = [self.delegate numberOfItemsInScrollLabel:self];
        if (self.index >= number) {
            self.index = 0;
        }
    }
    MWScrollLabelItem *item;
    if ([self.delegate respondsToSelector:@selector(scrollLabel:itemForScrollAtIndex:)]) {
        item = [self.delegate scrollLabel:self itemForScrollAtIndex:self.index];
    } else {
        item = MWScrollLabelItem.new;
        item.font = self.font;
        item.textColor = self.textColor;
        if (self.data.count == 1) {
            item.text = self.data.firstObject;
        } else {
            if (!self.playData.count) {
                self.playData = self.data.mutableCopy;
            }
            item.text = self.playData.firstObject;
            [self.playData removeObjectAtIndex:0];
        }
    }
    if(item.asText){
        label.attributedText = item.asText;
        
    }else{
       // label.attributedText = nil;
        label.text = item.text;
        label.textColor = item.textColor ?: self.textColor;
        label.font = item.font ?: self.font;
    }
    
}

@end


@implementation MWScrollLabelItem

@end



