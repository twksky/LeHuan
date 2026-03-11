//
//  GCVoiceControlView.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/28.
//

#import "QX9_GCVoiceControlView_MY7.h"

@interface QX9_GCVoiceControlView_MY7 ()

@property (nonatomic, assign) CGFloat progress;
@property (nonatomic, assign) NSTimer * timer;

@property (assign, nonatomic) CGFloat durationTime;// 动画播放时长




@end

@implementation QX9_GCVoiceControlView_MY7

#pragma mark- Public
/// 播放动画
- (void)beginAnimation {
    [self reset];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:self.timerSpace target:self selector:@selector(timerRepeat:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
    self.selected = YES;
}
/// 停止动画
- (void)stopAnimation {
    [self reset];
    self.selected = NO;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    //调整为内环位置
    if (self = [super initWithFrame:frame]) {
        [self defaultSetting];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self defaultSetting];
    }
    return self;
}
#pragma mark- Default Setting
- (void)defaultSetting {
    self.cycleWidth = 3;
    self.maxTime = 1.5;
    self.timerSpace = 0.05;
    self.cycleColor = [UIColor redColor];
}

#pragma mark- Timer
- (void)reset {
    _progress = 0;
    self.durationTime = 0;
    if ([self.timer isValid]) {
        [self.timer invalidate];
        self.timer = nil;
    }
    [self setNeedsDisplay];
}

- (void)timerRepeat:(NSTimer *)timer {
    self.durationTime += self.timerSpace;
    if (self.durationTime <= self.maxTime + self.timerSpace) { //+ 0.02 不会有结束没 达到环封闭
        [UIView animateWithDuration:0
                         animations:^{
            self->_progress = self.durationTime/self.maxTime;
            [self setNeedsDisplay];
        }];
        return;
    }
    
    if (self.durationTime > self.maxTime) {
        // 结束
//        CGFloat durTime = self.durationTime;
        [self reset];
        
//        //长按完成
//        if (self.completeBlk) {
//            self.completeBlk(durTime);
//        }
        
    }
}




#pragma mark- drawRect
- (void)drawRect:(CGRect)rect {
    
    
    CGContextRef ctx = UIGraphicsGetCurrentContext();//获取上下文
    UIGraphicsPushContext(ctx);
    
    CGPoint center = CGPointMake(self.bounds.size.width/2.0, self.bounds.size.height/2.0);  //设置圆心位置
    CGFloat radius = (CGRectGetWidth(self.frame) - self.cycleWidth)/2;  //设置半径
    CGFloat startA = - M_PI_2;  //圆起点位置
    CGFloat endA = -M_PI_2 + M_PI * 2 * _progress;  //圆终点位置
    
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:startA endAngle:endA clockwise:YES];
    
    CGContextSetLineWidth(ctx, self.cycleWidth); //设置线条宽度
    CGContextSetLineCap(ctx, kCGLineCapRound); //线头样式
    [self.cycleColor setStroke]; //设置描边颜色
    CGContextAddPath(ctx, path.CGPath); //把路径添加到上下文
    
    CGContextStrokePath(ctx);  //渲染
    
}

@end
