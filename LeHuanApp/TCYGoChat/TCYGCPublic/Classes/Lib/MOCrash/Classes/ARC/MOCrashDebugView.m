//
//  MOCrashDebugView.m
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import "MOCrashDebugView.h"

#define MOCrashScreenW  [UIScreen mainScreen].bounds.size.width
#define MOCrashScreenH  [UIScreen mainScreen].bounds.size.height

@interface MOCrashDebugView ()

@property (nonatomic, strong) UIButton *bubbleView;
@property (nonatomic, strong) UIButton *dismissBtn;
@property (nonatomic, strong) NSMutableArray *errorInfos;
@property (nonatomic, strong) UITextView *textView;
@end

@implementation MOCrashDebugView

static MOCrashDebugView *_instance;

+ (id)allocWithZone:(struct _NSZone *)zone{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [super allocWithZone:zone];
    });
    return _instance;
}

+ (nonnull instancetype)sharedDebugView{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init];
    });
    return _instance;
}

- (id)copyWithZone:(NSZone *)zone{
    return _instance;
}

- (instancetype)init{
    if (self = [super init]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UIWindow *keyWindow = [self getWindow];
            [keyWindow addSubview:self.bubbleView];
            [keyWindow bringSubviewToFront:self.bubbleView];
            [keyWindow addSubview:self.textView];
            [keyWindow addSubview:self.dismissBtn];
            
            [keyWindow addObserver:self forKeyPath:@"rootViewController" options:NSKeyValueObservingOptionNew context:nil];

        });
    }
    return self;
}

- (void)dealloc {
    [[self getWindow] removeObserver:self forKeyPath:@"rootViewController"];
}


- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    [[self getWindow] bringSubviewToFront:self.bubbleView];
    
}

#pragma mark ========= Event Responses =========
- (void)showDebugView{
    if (self.errorInfos.count == 0) {
        return;
    }
    NSMutableString *text = [NSMutableString string];
    [self.errorInfos enumerateObjectsUsingBlock:^(NSDictionary *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [text appendString:[NSString stringWithFormat:@"%lu 、\n{\n",(unsigned long)idx+1]];
        [obj enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *obj, BOOL * _Nonnull stop) {
            [text appendString:key];
            [text appendString:@":"];
            [text appendString:[NSString stringWithFormat:@"%@\n\n",obj]];
        }];
        [text appendString:@"}\n\n============================\n\n"];
        
    }];
    self.textView.hidden = self.dismissBtn.hidden = NO;
    self.textView.text = [NSString stringWithFormat:@"\n\n共为您捕获%lu条异常:\n\n\n%@",(unsigned long)self.errorInfos.count,text];
    UIWindow *keywindow = [self getWindow];
    [UIView animateWithDuration:0.3 animations:^{
        self.textView.frame = CGRectMake(0, 50, MOCrashScreenW, MOCrashScreenH);
        self.dismissBtn.frame = CGRectMake(MOCrashScreenW-12-60,88 + 12, 60, 60);
        [keywindow bringSubviewToFront:self.textView];
        [keywindow bringSubviewToFront:self.dismissBtn];
    }];
}

- (void)dismissDebugView{
    [self.errorInfos removeAllObjects];
    [_bubbleView setTitle:@"MOCrash" forState:UIControlStateNormal];
    [_bubbleView setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    _bubbleView.backgroundColor = [UIColor colorWithRed:214/255.0 green:235/255.0 blue:253/255.0 alpha:1];

    [UIView animateWithDuration:0.3 animations:^{
        [self setbubbleViewAlpha:0.3];
        self.textView.frame = CGRectMake(0, MOCrashScreenH, MOCrashScreenW, MOCrashScreenH);
        self.dismissBtn.frame = CGRectMake(MOCrashScreenW-12-60, MOCrashScreenH+12, 60, 60);

    }completion:^(BOOL finished) {
        self.textView.hidden = self.dismissBtn.hidden = YES;
        [self.textView endEditing:YES];
    }];
}

- (void) handlePan:(UIPanGestureRecognizer*) recognizer{
    CGPoint translation = [recognizer translationInView:[self getWindow]];//self.window.rootViewController.view
    CGFloat centerX = recognizer.view.center.x + translation.x;
    CGFloat thecenter = 0;
    recognizer.view.center=CGPointMake(centerX,
                                       recognizer.view.center.y+ translation.y);
    [recognizer setTranslation:CGPointZero inView:[self getWindow]];//self.window.rootViewController.view
    if(recognizer.state==UIGestureRecognizerStateEnded || recognizer.state==UIGestureRecognizerStateCancelled) {
        if(centerX > MOCrashScreenW/2) {
            thecenter = MOCrashScreenW-self.bubbleView.frame.size.width/2-12;
        }else{
            thecenter = self.bubbleView.frame.size.width/2+12;
        }
        [UIView animateWithDuration:0.3 animations:^{
            [self setbubbleViewAlpha:0.3];
            recognizer.view.center=CGPointMake(thecenter,
                                               recognizer.view.center.y + translation.y);
            [NSUserDefaults.standardUserDefaults setValue:NSStringFromCGPoint(recognizer.view.center) forKey:@"MOCrashBubbleCenter"];
            [NSUserDefaults.standardUserDefaults synchronize];

        }];
    } else if (recognizer.state == UIGestureRecognizerStateBegan) {
        [self setbubbleViewAlpha:1];
    }
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.textView endEditing:YES];
}

#pragma mark ========= Private Methods =========

- (void)addErrorInfo:(NSDictionary *_Nonnull)errorInfo{
    [self.errorInfos addObject:errorInfo];
    NSString *num = [NSString stringWithFormat:@"%ld",(unsigned long)self.errorInfos.count];
    [self.bubbleView setTitle:[NSString stringWithFormat:@"+%@",num] forState:UIControlStateNormal];
    [self.bubbleView setTitleColor:[UIColor darkTextColor] forState:UIControlStateNormal];
    _bubbleView.backgroundColor = [UIColor redColor];
    [[self getWindow] bringSubviewToFront:self.bubbleView];
    [self setbubbleViewAlpha:1.0];
}

- (UIWindow *)getWindow{

    if ([[UIApplication sharedApplication].delegate respondsToSelector:@selector(window)]) {
        if ([UIApplication sharedApplication].delegate.window) {
            return [UIApplication sharedApplication].delegate.window;
        }
    }
    NSArray *windows = [UIApplication sharedApplication].windows;
    for (UIWindow *window in windows) {
        if (!window.hidden) {
            return window;
        }
    }

    return [[UIApplication sharedApplication] keyWindow];

}

#pragma mark ========= Setters && Getters =========

- (void)setHidden:(BOOL)hidden{
    self.bubbleView.hidden = hidden;
}

- (void)setbubbleViewAlpha:(float)alpha {
    if (self.errorInfos.count) {
        self.bubbleView.alpha = 1;
        return;
    }
    self.bubbleView.alpha = alpha;
}

- (UIButton *)bubbleView{
    if (!_bubbleView) {
        _bubbleView = [UIButton buttonWithType:UIButtonTypeCustom];
        _bubbleView.frame = CGRectMake(MOCrashScreenW-12- 44, 100, 44, 44);
        NSString * strCenter = [NSUserDefaults.standardUserDefaults objectForKey:@"MOCrashBubbleCenter"];
        if (strCenter) {
            _bubbleView.center = CGPointFromString(strCenter);
        }
        
        _bubbleView.titleLabel.font = [UIFont systemFontOfSize:11];
        _bubbleView.titleLabel.adjustsFontSizeToFitWidth = YES;
        [_bubbleView setTitle:@"MOCrash" forState:UIControlStateNormal];
        [_bubbleView setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
        _bubbleView.layer.cornerRadius = 22;
        _bubbleView.backgroundColor = [UIColor colorWithRed:214/255.0 green:235/255.0 blue:253/255.0 alpha:1];
        _bubbleView.alpha = 0.3;
        [_bubbleView addTarget:self action:@selector(showDebugView) forControlEvents:UIControlEventTouchUpInside];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)];
        [_bubbleView addGestureRecognizer:pan];
    }
    return _bubbleView;
}

- (UITextView *)textView{
    if (!_textView) {
        _textView = [[UITextView alloc]init];
        _textView.frame = CGRectMake(0, MOCrashScreenH, MOCrashScreenW, MOCrashScreenH);
        _textView.backgroundColor = [UIColor whiteColor];
        _textView.hidden = YES;
        _textView.textColor = [UIColor blackColor];
        _textView.editable = NO;
        _textView.font = [UIFont systemFontOfSize:14];
        
    }
    return _textView;
}

- (UIButton *)dismissBtn{
    if (!_dismissBtn) {
        _dismissBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_dismissBtn setTitleColor:[UIColor darkTextColor] forState:UIControlStateNormal];
        _dismissBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        _dismissBtn.backgroundColor = [UIColor colorWithRed:214/255.0 green:235/255.0 blue:253/255.0 alpha:1];
        _dismissBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        [_dismissBtn setTitle:@"返回" forState:UIControlStateNormal];
        _dismissBtn.layer.cornerRadius = 10;
        _dismissBtn.frame = CGRectMake(MOCrashScreenW-12-40, MOCrashScreenH+12, 40, 40);
        _dismissBtn.hidden = YES;
        [_dismissBtn addTarget:self action:@selector(dismissDebugView) forControlEvents:UIControlEventTouchUpInside];
    }
    return _dismissBtn;
}

- (NSMutableArray *)errorInfos{
    if (!_errorInfos) {
        _errorInfos = [NSMutableArray array];
    }
    return _errorInfos;
}

@end
