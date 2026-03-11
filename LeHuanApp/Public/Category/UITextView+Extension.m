//
//  UITextView+Extension.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "UITextView+Extension.h"
#import <objc/runtime.h>

static const void *gc_placeHolderKey;
@interface UITextView ()

@property (nonatomic, readonly) UILabel *gc_placeHolderLabel;
@end

@implementation UITextView (Extension)
+ (void)load {
    [super load];
    method_exchangeImplementations(class_getInstanceMethod(self.class, NSSelectorFromString(@"layoutSubviews")),
                                   class_getInstanceMethod(self.class, @selector(gcPlaceHolder_swizzling_layoutSubviews)));
    method_exchangeImplementations(class_getInstanceMethod(self.class, NSSelectorFromString(@"dealloc")),
                                   class_getInstanceMethod(self.class, @selector(blPlaceHolder_swizzled_dealloc)));
    method_exchangeImplementations(class_getInstanceMethod(self.class, NSSelectorFromString(@"setText:")),
                                   class_getInstanceMethod(self.class, @selector(blPlaceHolder_swizzled_setText:)));
}

#pragma mark - Swizzled

- (void)blPlaceHolder_swizzled_dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self blPlaceHolder_swizzled_dealloc];
}

- (void)gcPlaceHolder_swizzling_layoutSubviews {
    if (self.gc_placeHolder) {
        UIEdgeInsets textContainerInset = self.textContainerInset;
        CGFloat lineFragmentPadding = self.textContainer.lineFragmentPadding;
        CGFloat x = lineFragmentPadding + textContainerInset.left + self.layer.borderWidth;
        CGFloat y = textContainerInset.top + self.layer.borderWidth;
        CGFloat width = CGRectGetWidth(self.bounds) - x - textContainerInset.right - 2 * self.layer.borderWidth;
        CGFloat height = [self.gc_placeHolderLabel sizeThatFits:CGSizeMake(width, 0)].height;
        self.gc_placeHolderLabel.frame = CGRectMake(x, y, width, height);
    }
    [self gcPlaceHolder_swizzling_layoutSubviews];
}

- (void)blPlaceHolder_swizzled_setText:(NSString *)text{
    [self blPlaceHolder_swizzled_setText:text];
    if (self.gc_placeHolder) {
        [self updatePlaceHolder];
    }
}

#pragma mark - Associated

- (NSString *)gc_placeHolder {
    return objc_getAssociatedObject(self, &gc_placeHolderKey);
}
-(void)setGc_placeHolder:(NSString *)gc_placeHolder{
    objc_setAssociatedObject(self, &gc_placeHolderKey, gc_placeHolder, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [self updatePlaceHolder];
}
- (UIColor *)gc_placeHolderColor {
    return self.gc_placeHolderLabel.textColor;
}
-(void)setGc_placeHolderColor:(UIColor *)gc_placeHolderColor{
    self.gc_placeHolderLabel.textColor = gc_placeHolderColor;
}

- (NSString *)placeholder {
    return self.gc_placeHolder;
}

- (void)setPlaceholder:(NSString *)placeholder {
    self.gc_placeHolder = placeholder;
}

#pragma mark - Update

- (void)updatePlaceHolder {
    if (self.text.length) {
        [self.gc_placeHolderLabel removeFromSuperview];
        return;
    }
    self.gc_placeHolderLabel.font = self.font?self.font:self.cacutDefaultFont;
    self.gc_placeHolderLabel.textAlignment = self.textAlignment;
    self.gc_placeHolderLabel.text = self.gc_placeHolder;
    [self insertSubview:self.gc_placeHolderLabel atIndex:0];
}

#pragma mark - Lazzing

- (UILabel *)gc_placeHolderLabel {
    UILabel *placeHolderLab = objc_getAssociatedObject(self, @selector(gc_placeHolderLabel));
    if (!placeHolderLab) {
        placeHolderLab = [[UILabel alloc] init];
        placeHolderLab.numberOfLines = 0;
        placeHolderLab.textColor = [UIColor lightGrayColor];
        objc_setAssociatedObject(self, @selector(gc_placeHolderLabel), placeHolderLab, OBJC_ASSOCIATION_RETAIN);
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updatePlaceHolder) name:UITextViewTextDidChangeNotification object:self];
    }
    return placeHolderLab;
}

- (UIFont *)cacutDefaultFont {
    static UIFont *font = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UITextView *textview = [[UITextView alloc] init];
        textview.text = @" ";
        font = textview.font;
    });
    return font;
}
@end
