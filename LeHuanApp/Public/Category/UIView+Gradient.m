//
//  UIView+Gradient.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/20.
//

#import "UIView+Gradient.h"
#import <objc/runtime.h>

@implementation UIView (Gradient)


+ (Class)layerClass {
    return [CAGradientLayer class];
}

+ (UIView *)gradientViewWithColors:(NSArray<UIColor *> *)colors locations:(NSArray<NSNumber *> *)locations startPoint:(CGPoint)startPoint endPoint:(CGPoint)endPoint {
    UIView *view = [[self alloc] init];
    [view setGradientBackgroundWithColors:colors locations:locations startPoint:startPoint endPoint:endPoint];
    return view;
}
 
- (void)setGradientBackgroundWithColors:(NSArray<UIColor *> *)colors locations:(NSArray<NSNumber *> *)locations startPoint:(CGPoint)startPoint endPoint:(CGPoint)endPoint {
    NSMutableArray *colorsM = [NSMutableArray array];
    for (UIColor *color in colors) {
        [colorsM addObject:(__bridge id)color.CGColor];
    }
    self.colors = [colorsM copy];
    self.locations = locations;
    self.startPoint = startPoint;
    self.endPoint = endPoint;
}




/// 设置左右渐变
/// - Parameter colors: 颜色
- (void)setupGradientViewLeftRightWithColors:(NSArray *)colors
{
    if (colors == nil || [colors count] <= 0) {
        [self setGradientBackgroundWithColors:@[[UIColor clearColor],[UIColor clearColor]]
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 0)];
    }
    else {
        [self setGradientBackgroundWithColors:colors
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 0)];
    }
}


/**
 对角渐变渐变 传入nil ,清空
 
 @param gView UIView
 @param colors 渐变颜色
 */
- (void)setupGradientViewDiagonalWithColors:(NSArray *)colors
{
    if (colors == nil || [colors count] <= 0) {
        [self setGradientBackgroundWithColors:@[[UIColor clearColor],[UIColor clearColor]]
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 1)];
    }
    else {
        [self setGradientBackgroundWithColors:colors
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 1)];
    }
}


/**
上下渐变 传入nil ,清空
 
 @param gView UIView
 @param colors 渐变颜色
 */
- (void)setupGradientViewUpDownWithColors:(NSArray *)colors
{
    if (colors == nil || [colors count] <= 0) {
        [self setGradientBackgroundWithColors:@[[UIColor clearColor],[UIColor clearColor]]
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(0, 1)];
    }
    else {
        [self setGradientBackgroundWithColors:colors
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(0, 1)];
    }
}

- (void)setupGradientViewDiagonalLocationsWithColors:(NSArray *)colors
{
    if (colors == nil || [colors count] <= 0) {
        [self setGradientBackgroundWithColors:@[[UIColor clearColor],[UIColor clearColor]]
                                     locations:nil
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 1)];
    }
    else {
        [self setGradientBackgroundWithColors:colors
                                    locations:@[@(0.0),@(1.0f)]
                                    startPoint:CGPointMake(0, 0)
                                      endPoint:CGPointMake(1, 1)];
    }
}


#pragma mark- Getter&Setter

- (NSArray *)colors {
    return objc_getAssociatedObject(self, _cmd);
}

- (void)setColors:(NSArray *)colors {
    
    dispatch_async(dispatch_get_main_queue(), ^{
        objc_setAssociatedObject(self, @selector(colors), colors, OBJC_ASSOCIATION_COPY_NONATOMIC);
           if ([self.layer isKindOfClass:[CAGradientLayer class]]) {
               [((CAGradientLayer *)self.layer) setColors:self.colors];
           }
    });
    
   
}

- (NSArray<NSNumber *> *)locations {
    return objc_getAssociatedObject(self, _cmd);
}

- (void)setLocations:(NSArray<NSNumber *> *)locations {
    objc_setAssociatedObject(self, @selector(locations), locations, OBJC_ASSOCIATION_COPY_NONATOMIC);
    if ([self.layer isKindOfClass:[CAGradientLayer class]]) {
        [((CAGradientLayer *)self.layer) setLocations:self.locations];
    }
}

- (CGPoint)startPoint {
    return [objc_getAssociatedObject(self, _cmd) CGPointValue];
}

- (void)setStartPoint:(CGPoint)startPoint {
    objc_setAssociatedObject(self, @selector(startPoint), [NSValue valueWithCGPoint:startPoint], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if ([self.layer isKindOfClass:[CAGradientLayer class]]) {
        [((CAGradientLayer *)self.layer) setStartPoint:self.startPoint];
    }
}

- (CGPoint)endPoint {
    return [objc_getAssociatedObject(self, _cmd) CGPointValue];
}

- (void)setEndPoint:(CGPoint)endPoint {
    objc_setAssociatedObject(self, @selector(endPoint), [NSValue valueWithCGPoint:endPoint], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if ([self.layer isKindOfClass:[CAGradientLayer class]]) {
        [((CAGradientLayer *)self.layer) setEndPoint:self.endPoint];
    }
}


@end

@implementation UILabel (Gradient)

+ (Class)layerClass {
    return [CAGradientLayer class];
}

@end
