//
//  MWAnimationView.m
//  Pods
//
//  Created by apple on 2022/4/11.
//

#import "MWAnimationView.h"
#import "MWLottie-Swift.h"
#import <objc/runtime.h>

static const char *MWLottieLayoutKey = "MWLottieLayoutKey";

#pragma mark - 🌺🌺MWAnimationView
@interface MWAnimationView ()

/** AnimationView */
@property (nonatomic, strong) AnimationView            *animationView;

@end

@implementation MWAnimationView

#pragma mark - 生命周期
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        _animationView = AnimationView.new;
        [self addSubview:_animationView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
//    _animationView.subviews.firstObject.frame = self.bounds;
    _animationView.frame = self.bounds;
}


#pragma mark - 消息转发
- (void)setLayout:(MWLottieLayout *)layout {
    objc_setAssociatedObject(_animationView, MWLottieLayoutKey, layout, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (MWLottieLayout *)layout {
    return objc_getAssociatedObject(_animationView, MWLottieLayoutKey);;
}
- (void)attachFileName:(NSString *)fileName bundle:(NSBundle *)bundle {
    [self.animationView attachFileWithFileName:fileName bundle:bundle];
//    self.animationView.compatibleAnimation = [[CompatibleAnimation alloc] initWithName:fileName bundle:bundle];
}
- (void)setContentMode:(UIViewContentMode)contentMode {_animationView.contentMode = contentMode;}
- (UIViewContentMode)contentMode {return _animationView.contentMode;}
- (void)setBackgroundBehavior:(MWLottieBackgroundBehavior)backgroundBehavior {
    _backgroundBehavior = backgroundBehavior;
    [_animationView attachBackgroundBehaviorWithBehavior:backgroundBehavior];
}
- (void)setRenderEngine:(MWLottieRenderEngine)renderEngine {
    _renderEngine = renderEngine;
    [_animationView attachRenderEngineWithEngine:renderEngine];
}
- (void)setLoopAnimationCount:(CGFloat)loopAnimationCount {[_animationView setLoopAnimationCount:loopAnimationCount];}
- (CGFloat)loopAnimationCount {return _animationView.loopAnimationCount;}
- (BOOL)isAnimationPlaying {return _animationView.isAnimationPlaying;}
- (BOOL)isAnimationQueued {return _animationView.isAnimationQueued;}
- (BOOL)shouldRasterizeWhenIdle {return _animationView.shouldRasterizeWhenIdle;}
- (void)setShouldRasterizeWhenIdle:(BOOL)shouldRasterizeWhenIdle {[_animationView setShouldRasterizeWhenIdle:shouldRasterizeWhenIdle];}
- (CGFloat)currentProgress {return _animationView.currentProgress;}
- (void)setCurrentProgress:(CGFloat)currentProgress{[_animationView setCurrentProgress:currentProgress];}
- (NSTimeInterval)currentTime {return _animationView.currentTime;}
- (void)setCurrentTime:(NSTimeInterval)currentTime {[_animationView setCurrentTime:currentTime];}
- (CGFloat)currentFrame {return _animationView.currentFrame;}
- (void)setCurrentFrame:(CGFloat)currentFrame {_animationView.currentFrame = currentFrame;}
- (CGFloat)realtimeAnimationFrame {return _animationView.realtimeAnimationFrame;}
- (CGFloat)realtimeAnimationProgress {return _animationView.realtimeAnimationProgress;}
- (CGFloat)animationSpeed {return _animationView.animationSpeed;}
- (void)setAnimationSpeed:(CGFloat)animationSpeed { _animationView.animationSpeed = animationSpeed;}
- (BOOL)respectAnimationFrameRate {return _animationView.respectAnimationFrameRate;}
- (void)setRespectAnimationFrameRate:(BOOL)respectAnimationFrameRate {_animationView.respectAnimationFrameRate = respectAnimationFrameRate;}
- (CGSize)intrinsicContentSize {return _animationView.intrinsicContentSize;}
- (void)stop {[_animationView stop];}
- (void)pause {[_animationView pause];}
- (void)reloadImages {[_animationView reloadImages];}
- (void)forceDisplayUpdate {[_animationView forceDisplayUpdate];}
- (void)logHierarchyKeypaths {[_animationView logHierarchyKeypaths];}
- (void)playWithCompletion:(void (^ _Nullable)(BOOL))completion {[_animationView playWithCompletion:completion];}
- (void)playFromFrame:(CGFloat)fromFrame toFrame:(CGFloat)toFrame completion:(void (^)(BOOL))completion {
    [_animationView playFrameFromFrame:fromFrame toFrame:toFrame completion:completion];
}
- (void)playFromProgress:(CGFloat)fromProgress toProgress:(CGFloat)toProgress completion:(void (^)(BOOL))completion {
    [_animationView playProgressFromProgress:fromProgress toProgress:toProgress completion:completion];
}

@end


#pragma mark - 🌺🌺AnimationView
@interface AnimationView (MWExtension)
@end


@implementation AnimationView (MWExtension)

#pragma mark - 交换方法
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
            Method original = class_getInstanceMethod(AnimationView.class, @selector(layoutAnimation));
            Method swizzled = class_getInstanceMethod(AnimationView.class, @selector(mw_layoutAnimation));
            method_exchangeImplementations(original, swizzled);
        }
#pragma clang diagnostic pop
    });
}


#pragma mark - 布局
- (void)mw_layoutAnimation {
    MWLottieLayout *layout = objc_getAssociatedObject(self, MWLottieLayoutKey);
    // 如果不存在layout，直接调用原始方法
    if (!layout) {
        [self mw_layoutAnimation];
        return;
    }
    BOOL isCustomLayout = [[layout valueForKey:@"isCustomLayout"] boolValue];
    AnimationContainer *container = self.layer.sublayers.firstObject;
    NSArray *allLayers = layout.allLayers;
    // 不使用自定义布局，先调用原始方法，再检查是否有替换资源
    if (!isCustomLayout) {
        [self mw_layoutAnimation];
        for (NSString *layerName in allLayers) {
            CompositionLayer *layer = [self getLayerForKey:layerName fromContainer:container];
            if (!layer) continue;
            // 替换资源
            [self replaceItem:[layout layoutItemForLayer:layerName] layer:layer];
        }
        return;
    }
    
    // 存在自定义布局，调用自定义方法
    CGPoint centerPoint = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    // 镜像翻转
    if (layout.isMirror) {
        self.transform = CGAffineTransformMakeScale(-1, 1);
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    container.transform = CATransform3DIdentity;
    container.frame = self.bounds;
//    LHLog(@"-------------------------- self:%@ animation:%@ contanin:%@ super:%@ SSuper:%@--------------------------", NSStringFromCGRect(self.frame), NSStringFromCGSize(self.intrinsicContentSize), NSStringFromCGRect(container.bounds), self.superview, self.superview.superview);
    for (NSString *layerName in allLayers) {
        CompositionLayer *layer = [self getLayerForKey:layerName fromContainer:container];
        if (!layer) continue;
        MWLottieLayoutItem *item = [layout layoutItemForLayer:layerName];
        layer.transform = CATransform3DIdentity;
        // 计算偏移量
        layer.position = [self getLayerPositionForCenter:centerPoint item:item layerSize:layer.bounds.size scale:layout.scale];
        // 设置缩放
        if (layout.scale != 1) {
            layer.transform = CATransform3DMakeScale(layout.scale, layout.scale, 1);
        }
        // 替换资源
        [self replaceItem:item layer:layer];
    }
    [CATransaction commit];
}


#pragma mark - 获取layer
- (CompositionLayer *)getLayerForKey:(NSString *)key fromContainer:(AnimationContainer *)container {
    for (PreCompositionLayer *layer in container.sublayers) {
        CompositionLayer *result = [self getLayerForKey:key fromLayer:layer];
        if (result) return result;
    }
    return nil;
}

- (CompositionLayer *)getLayerForKey:(NSString *)key fromLayer:(PreCompositionLayer *)layer {
    if (!layer.name.length || !key.length) return nil;
    if ([key isEqualToString:layer.name]) return layer;
    NSMutableArray *keys = [[key componentsSeparatedByString:@"."] mutableCopy];
    if (keys.count < 2) return nil;
    CompositionLayer *result = layer;
    for (int i = 1; i < keys.count; i++) {
        NSString *key = keys[i];
        CALayer *contentsLayer = result.contentsLayer;
        result = nil;
        for (CompositionLayer *subLayer in contentsLayer.sublayers) {
            if ([subLayer.name isEqualToString:key]) {
                result = subLayer;
                break;
            }
        }
        if (!result) return nil;
    }
    return result;
}


#pragma mark - 计算偏移量
- (CGPoint)getLayerPositionForCenter:(CGPoint)centerPoint item:(MWLottieLayoutItem *)item layerSize:(CGSize)layerSize scale:(CGFloat)scale {
    
    CGPoint offset = item.offset;
    MWLottieLayoutPosition position = item.position;
    CGPoint center = centerPoint;
    center.x += offset.x;
    center.y += offset.y;
    // 原点在中间的计算规则
    if (item.anchor == MWLottieLayoutAnchorCenter) {
        switch (position) {
                // 左上角
            case MWLottieLayoutPositionLeftTop: {
                center.x -= (self.bounds.size.width/2);
                center.y -= (self.bounds.size.height/2);
            }
                break;
                // 左下角
            case MWLottieLayoutPositionLeftBottom: {
                center.x -= (self.bounds.size.width/2);
                center.y += (self.bounds.size.height/2 - layerSize.height*scale);
            }
                break;
                // 右上角
            case MWLottieLayoutPositionRightTop: {
                center.x += (self.bounds.size.width/2 - layerSize.width*scale);
                center.y -= (self.bounds.size.height/2);
            }
                break;
                // 右下角
            case MWLottieLayoutPositionRightBottom: {
                center.x += (self.bounds.size.width/2 - layerSize.width*scale);
                center.y += (self.bounds.size.height/2 - layerSize.height*scale);
            }
                break;
            default:
                break;
        }
    }
    
    // 原点在左上角的计算规则
    else {
        switch (position) {
                // 左下角
            case MWLottieLayoutPositionLeftBottom: {
                center.y += (self.bounds.size.height - layerSize.height*scale);
            }
                break;
                // 右上角
            case MWLottieLayoutPositionRightTop: {
                center.x += (self.bounds.size.width - layerSize.width*scale);
            }
                break;
                // 右下角
            case MWLottieLayoutPositionRightBottom: {
                center.x += (self.bounds.size.width - layerSize.width*scale);
                center.y += (self.bounds.size.height - layerSize.height*scale);
            }
                break;
            default:
                break;
        }
    }
    return center;
}


#pragma mark - 替换资源
- (void)replaceItem:(MWLottieLayoutItem *)item layer:(CompositionLayer *)layer {
    // 替换文本
    if (item.text && [layer isKindOfClass:TextCompositionLayer.class]) {
        TextCompositionLayer *textLayer = (TextCompositionLayer *)layer;
        if (![layer isKindOfClass:TextCompositionLayer.class]) {
            layer = layer.sublayers.firstObject;
            for (id subLayer in layer.sublayers) {
                if ([subLayer isKindOfClass:TextCompositionLayer.class]) {
                    layer = subLayer;
                    break;
                }
            }
        }
        if (![layer isKindOfClass:TextCompositionLayer.class]) {
            NSLog(@"-------------------------- 替换文本错误：%@ --------------------------", layer.name);
            return;
        }
        if (item.font) textLayer.replaceFont = item.font;
        if (item.textColor) textLayer.replaceTextColor = item.textColor;
        if (item.size.width > 0) textLayer.replaceSize = item.size;
        if (item.maxLength > 0 && item.text.length > item.maxLength) {
            if (item.lineBreakMode == NSLineBreakByTruncatingTail) {
                // 超出省略号
                textLayer.replaceText = [NSString stringWithFormat:@"%@...", [item.text substringToIndex:item.maxLength - 2]];
            } else {
                // 超出裁剪
                textLayer.replaceText = [item.text substringToIndex:item.maxLength];
            }
        } else {
            textLayer.replaceText = item.text;
        }
    }
    // 替换图片
    if (item.image ) {
        if (![layer isKindOfClass:ImageCompositionLayer.class]) {
            layer = layer.sublayers.firstObject;
            for (id subLayer in layer.sublayers) {
                if ([subLayer isKindOfClass:ImageCompositionLayer.class]) {
                    layer = subLayer;
                    break;
                }
            }
        }
        if (![layer isKindOfClass:ImageCompositionLayer.class]) {
            NSLog(@"-------------------------- 替换图片错误：%@ --------------------------", layer.name);
            return;
        }
        ImageCompositionLayer *imageLayer = (ImageCompositionLayer *)layer;
        [imageLayer performSelector:@selector(setImage:) withObject:(__bridge id)item.image.CGImage];
    }
}

@end


//    for (PreCompositionLayer *layer in container.sublayers) {
//        MWLottieLayoutItem *item = [layout layoutItemForLayer:layer.name];
//        LHLog(@"-------------------------- layer:%@ frame:%@--------------------------", layer.name, NSStringFromCGRect(layer.bounds));
//        layer.transform = CATransform3DIdentity;
//        // 计算偏移量
//        layer.position = [self getLayerPositionForCenter:centerPoint offset:item.offset type:item.type layerSize:layer.bounds.size scale:layout.scale];
//        // 设置缩放
//        if (layout.scale != 1) {
//            layer.transform = CATransform3DMakeScale(layout.scale, layout.scale, 1);
//        }
//    }
