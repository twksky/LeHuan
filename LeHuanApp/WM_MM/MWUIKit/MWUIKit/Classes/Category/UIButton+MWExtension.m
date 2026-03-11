//
//  UIButton+MWExtension.m
//  MWUIKit
//
//  Created by apple on 2022/2/2.
//

#import "UIButton+MWExtension.h"
#import <objc/runtime.h>


static char mwui_btnTopNameKey;
static char mwui_btnRightNameKey;
static char mwui_btnBottomNameKey;
static char mwui_btnLeftNameKey;

@implementation UIButton (MWExtension)

- (instancetype)makeTitle:(NSString *)title {
    [self setTitle:title forState:(UIControlStateNormal)];
    return self;
}

- (instancetype)makeSelectedTitle:(NSString *)title {
    [self setTitle:title forState:(UIControlStateSelected)];
    return self;
}

- (instancetype)makeDisableTitle:(NSString *)title {
    [self setTitle:title forState:(UIControlStateDisabled)];
    return self;
}

- (instancetype)makeTitleColor:(UIColor *)color {
    [self setTitleColor:color forState:UIControlStateNormal];
    return self;
}

- (instancetype)makeSelectedTitleColor:(UIColor *)color {
    [self setTitleColor:color forState:UIControlStateSelected];
    return self;
}

- (instancetype)makeDisableTitleColor:(UIColor *)color {
    [self setTitleColor:color forState:UIControlStateDisabled];
    return self;
}

- (instancetype)makeTitleFont:(UIFont *)font {
    if (!self.titleLabel) {
        [self setTitle:@"" forState:(UIControlStateNormal)];
    }
    self.titleLabel.font = font;
    return self;
}

- (instancetype)makeBackgroundImage:(UIImage *)image {
    [self setBackgroundImage:image forState:UIControlStateNormal];
    return self;
}
- (instancetype)makeSelectedBackgroundImage:(UIImage *)image {
    [self setBackgroundImage:image forState:UIControlStateSelected];
    return self;
}
- (instancetype)makeDisableBackgroundImage:(UIImage *)image {
    [self setBackgroundImage:image forState:UIControlStateDisabled];
    return self;
}

- (instancetype)makeImage:(UIImage *)image {
    [self setImage:image forState:UIControlStateNormal];
    return self;
}

- (instancetype)makeSelectedImage:(UIImage *)image {
    [self setImage:image forState:UIControlStateSelected];
    return self;
}

- (instancetype)makeDisableImage:(UIImage *)image {
    [self setImage:image forState:UIControlStateDisabled];
    return self;
}

@end




@implementation UIButton (EnlargeEdge)

-(void)mwui_setEnlargeEdgeWithLen:(CGFloat)size
{
    objc_setAssociatedObject(self, &mwui_btnTopNameKey, [NSNumber numberWithFloat:size], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnRightNameKey, [NSNumber numberWithFloat:size], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnBottomNameKey, [NSNumber numberWithFloat:size], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnLeftNameKey, [NSNumber numberWithFloat:size], OBJC_ASSOCIATION_COPY_NONATOMIC);

}

// 设置可点击范围到按钮上、右、下、左的距离
-(void)mwui_setEnlargeEdge:(UIEdgeInsets)edge {
    
    objc_setAssociatedObject(self, &mwui_btnTopNameKey, [NSNumber numberWithFloat:edge.top], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnRightNameKey, [NSNumber numberWithFloat:edge.right], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnBottomNameKey, [NSNumber numberWithFloat:edge.bottom], OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(self, &mwui_btnLeftNameKey, [NSNumber numberWithFloat:edge.left], OBJC_ASSOCIATION_COPY_NONATOMIC);

}

-(CGRect)enlargedRect
{
    NSNumber *topEdge=objc_getAssociatedObject(self, &mwui_btnTopNameKey);
    NSNumber *rightEdge=objc_getAssociatedObject(self, &mwui_btnRightNameKey);
    NSNumber *bottomEdge=objc_getAssociatedObject(self, &mwui_btnBottomNameKey);
    NSNumber *leftEdge=objc_getAssociatedObject(self, &mwui_btnLeftNameKey);
    
    if(topEdge && rightEdge && bottomEdge && leftEdge){
        return CGRectMake(self.bounds.origin.x-leftEdge.floatValue,
                          self.bounds.origin.y-topEdge.floatValue,
                          self.bounds.size.width+leftEdge.floatValue+rightEdge.floatValue,
                          self.bounds.size.height+topEdge.floatValue+bottomEdge.floatValue);
    
    }else{
        return self.bounds;
    }

}

-(BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event
{
    CGRect rect=[self enlargedRect];
    if(CGRectEqualToRect(rect, self.bounds))
    {
        return [super pointInside:point withEvent:event];
    }
    return CGRectContainsPoint(rect, point)?YES:NO;

}

@end
