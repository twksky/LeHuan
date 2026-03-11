//
//  GCGLVideoView.m
//  GCRtc
//
//  Created by alfie on 2022/6/9.
//

#import "GCGLVideoView.h"

@implementation GCGLVideoView

- (void)layoutSubviews {
    [super layoutSubviews];
    
    for (UIView *subView in self.subviews) {
        if ([subView isKindOfClass:NSClassFromString(@"GLKView")]) {
            subView.frame = self.bounds;
            return;
        }
    }
}

@end
