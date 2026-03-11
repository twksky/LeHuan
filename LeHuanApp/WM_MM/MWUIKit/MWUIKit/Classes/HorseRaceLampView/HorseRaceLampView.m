//
//  HorseRaceLampView.m
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import "HorseRaceLampView.h"
#import "UIView+LampExtension.h"
#import "HorseRaceLampItemView.h"


@interface HorseRaceLampView ()

@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSMutableArray *viewList;
@property (nonatomic, strong) NSArray *models;

@end



@implementation HorseRaceLampView


-(void)dealloc{
    
    if(_timer){
        [_timer  invalidate];
        _timer = nil;
    }
}

-(NSMutableArray *)viewList{
    if (!_viewList) {
        _viewList = [NSMutableArray array];
    }
    return _viewList;
}

-(NSTimer *)timer{
    if (!_timer) {
        _timer = [NSTimer timerWithTimeInterval:0.008f target:self selector:@selector(refreshProgress) userInfo:nil repeats:YES];
        [[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

-(instancetype)initWithFrame:(CGRect)frame{
    
    if (self = [super initWithFrame:frame]) {
        
        [self setupUI];
    }
    return self;
}

-(void)setupUI{
    self.scrollView = [[UIScrollView alloc] initWithFrame:self.bounds];
    self.scrollView.scrollEnabled = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    [self addSubview:self.scrollView];
}


-(void)setItems:(NSArray *)items{
    
    _models = items;
    //移除动画
    [self.scrollView.layer removeAllAnimations];
    
    //先移除之前的item
    for (UIView *v in self.scrollView.subviews) {
        if ([v isKindOfClass:[HorseRaceLampItemView class]]) {
            [v removeFromSuperview];
        }
    }
    [self.viewList removeAllObjects];
    
    CGFloat viewHeight = self.size.height;
    
    if(viewHeight <= 0) viewHeight = 44;
    
    //创建新的item
    HorseRaceLampItemView *last = nil;
    __weak typeof(self) weakself = self;
    CGFloat margin = 20;
    for (int i = 0; i < items.count; i++) {
        HorseRaceLampModel *model = items[i];
        HorseRaceLampItemView *lb = [[HorseRaceLampItemView alloc] initWithFrame:CGRectMake(last.frame.origin.x + last.bounds.size.width + margin, 0, model.width, viewHeight) model:model];
        
        lb.boardItemClick = ^(NSInteger index) {
            if (weakself.linkBlock) {
                weakself.linkBlock(index);
            }
        };
        
        lb.tag = i;
        [self.scrollView addSubview:lb];
        [self.viewList addObject:lb];
        last = lb;
       // lb.reportClick= ^
    }
    //设置scrollView的contentSize
    self.scrollView.contentSize = CGSizeMake(last.frame.origin.x+last.bounds.size.width, 0);
    CGSize contetnsize = self.scrollView.contentSize;
    self.scrollView.frame = CGRectMake(self.bounds.size.width,0,contetnsize.width+self.bounds.size.width, 44);
    self.clipsToBounds = YES;
    
    
}



-(void)refreshProgress{
    
    self.scrollView.x -=0.5;
    if (self.scrollView.x <= -self.scrollView.contentSize.width) {
        self.scrollView.x = self.bounds.size.width;
    }
}

- (void)startAnimation {
    if (!self.timer.isValid) {
        [self.timer fire];
    }
}

-(void) stopAnimation{  //结束动画
    if (self.timer.isValid) {
        [self.timer invalidate];
        self.timer = nil;
    }
}

@end
